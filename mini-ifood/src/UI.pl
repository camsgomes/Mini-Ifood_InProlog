% Arquivo responsável pela interface com o usuário e navegação entre telas;
% Concentra todos os predicados que fazem Entrada/Saída (leitura do teclado e
% escrita no terminal). As regras de negócio ficam em logic.pl; os dados,
% em types.pl/fileio.pl.
%
% Como não existem laços de repetição em Prolog (while/for), a permanência
% do usuário nos menus é feita por Recursão: uma tela chama a próxima ou a
% si mesma, exatamente como no UI.hs original.

:- module(ui, [ menu_categorias/0 ]).

:- use_module('FileIO.pl').
:- use_module('Types.pl').
:- use_module('Logic.pl').


% ------------------------- FUNÇÕES AUXILIARES DE E/S -------------------------

% PREDICADO prompt
% Escreve uma mensagem e lê uma linha inteira digitada pelo usuário;
% Uso de flush_output para garantir que a mensagem apareça antes da leitura.
prompt(Mensagem, Resposta) :-
    write(Mensagem),
    flush_output,
    read_line_to_string(user_input, Resposta).


% PREDICADO ler_opcao
% Lê e valida uma opção numérica entre 1 e Limite;
% Uso de Recursão: se a opção for inválida (não numérica ou fora do
% intervalo), exibe mensagem de erro e chama a si mesma para nova tentativa.
ler_opcao(Mensagem, Limite, Opcao) :-
    prompt(Mensagem, Resposta),
    ( number_string(Numero, Resposta), Numero >= 1, Numero =< Limite
    -> Opcao = Numero
    ;  writeln("  Opção inválida. Tente novamente."),
       ler_opcao(Mensagem, Limite, Opcao)
    ).


% PREDICADO ler_opcao_ou_zero
% Comportamento similar a ler_opcao/3, porém aceitando também o valor 0
% (usado no sistema para voltar ou sair).
ler_opcao_ou_zero(Mensagem, Limite, Opcao) :-
    prompt(Mensagem, Resposta),
    ( number_string(Numero, Resposta),
      (Numero =:= 0 ; (Numero >= 1, Numero =< Limite))
    -> Opcao = Numero
    ;  writeln("  Opção inválida. Digite um número da lista ou 0 para sair."),
       ler_opcao_ou_zero(Mensagem, Limite, Opcao)
    ).


% PREDICADO data_hoje
% Obtém a data atual do sistema formatada como "Ano-Mes-Dia" (%Y-%m-%d);
% Uso dos predicados nativos get_time/1 e format_time/3.
% Importante: o resultado é um átomo (não uma String) porque cupom/4
% (types.pl) armazena DataLimite como átomo, e a ordem padrão de termos do
% Prolog considera qualquer String menor que qualquer átomo — comparar
% tipos diferentes com (@=<) sempre daria "válido", ignorando o conteúdo.
% Mantendo os dois lados como átomo, a comparação (@=<) volta a funcionar
% como comparação alfabética de caracteres, que é cronologicamente correta
% para datas no formato ISO (AAAA-MM-DD).
data_hoje(Data) :-
    get_time(Timestamp),
    format_time(atom(Data), "%Y-%m-%d", Timestamp).


% ------------------------- TELA 1 — Categorias -------------------------

% PREDICADO menu_categorias
% Exibição do menu principal de categorias;
% Monta a lista de categorias a partir dos restaurantes cadastrados e lê a
% opção do usuário. Se for 0, encerra o programa; se for válida, direciona
% para menu_restaurantes com a categoria correspondente ao índice escolhido.
menu_categorias :-
    nl,
    writeln(" -------------------------------------------------- "),
    writeln("|                    Mini-iFood                    |"),
    writeln(" -------------------------------------------------- "),
    nl,
    writeln("  O que voce quer comer hoje?"),
    nl,
    categorias_unicas(Categorias),
    imprime_lista_indexada(Categorias, 1),
    writeln("  0. Sair do aplicativo"),
    writeln(" -------------------------------------------------- "),
    length(Categorias, Quantidade),
    ler_opcao_ou_zero("  Escolha: ", Quantidade, Opcao),
    ( Opcao =:= 0
    -> nl, writeln("  Obrigado por usar o Mini-iFood! Até logo."), nl
    ;  nth1(Opcao, Categorias, CategoriaEscolhida),
       menu_restaurantes(CategoriaEscolhida)
    ).


% PREDICADO imprime_lista_indexada
% Imprime uma lista de Strings/átomos numerada a partir de um índice inicial;
% Uso de Recursão e casamento de padrões cabeça/cauda, análogo a
% formataCategorias/formataRestaurantes do Logic.hs, porém já escrevendo
% diretamente no terminal (aqui é E/S, não formatação pura).
imprime_lista_indexada([], _Indice).
imprime_lista_indexada([Item|Resto], Indice) :-
    format("  ~w. ~w~n", [Indice, Item]),
    Proximo is Indice + 1,
    imprime_lista_indexada(Resto, Proximo).


% ------------------------- TELA 2 — Restaurantes da categoria -------------------------

% PREDICADO menu_restaurantes
% Exibição e seleção de restaurantes filtrados pela categoria escolhida;
% Se o usuário digitar 0, retorna ao menu_categorias; caso selecione um
% restaurante válido, avança para menu_cardapio com o carrinho vazio.
menu_restaurantes(CategoriaEscolhida) :-
    nl,
    format("  --- ~w ---~n", [CategoriaEscolhida]),
    nl,
    restaurantes_por_categoria(CategoriaEscolhida, Restaurantes),
    imprime_lista_indexada(Restaurantes, 1),
    writeln(" -------------------------------------------------- "),
    writeln("  0. Voltar"),
    length(Restaurantes, Quantidade),
    ler_opcao_ou_zero("  Escolha o restaurante: ", Quantidade, Opcao),
    ( Opcao =:= 0
    -> menu_categorias
    ;  nth1(Opcao, Restaurantes, RestauranteEscolhido),
       menu_cardapio(RestauranteEscolhido, [])
    ).


% ------------------------- TELA 3 — Cardápio + adição de itens -------------------------

% PREDICADO menu_cardapio
% Exibição do cardápio e controle de adição de itens ao carrinho;
% Ao digitar 0: se o carrinho estiver vazio, reinicia a tela; se houver
% itens, avança para o menu_carrinho. Caso selecione um prato válido,
% solicita a quantidade e chama adicionar_item/4 para atualizar o carrinho.
menu_cardapio(Restaurante, ItensAtuais) :-
    listar_pratos(Restaurante, Pratos),
    nl,
    format("  --- ~w ---~n~n", [Restaurante]),
    imprime_pratos(Pratos),
    writeln("  0. Fechar pedido e ir ao carrinho"),
    writeln(" -------------------------------------------------- "),
    length(Pratos, Quantidade),
    ler_opcao_ou_zero("  Escolha um prato: ", Quantidade, Opcao),
    ( Opcao =\= 0
    -> prompt("  Quantidade: ", QuantidadeStr)
    ;  QuantidadeStr = "0"
    ),
    ( Opcao =:= 0, ItensAtuais == []
    -> nl, writeln("  Carrinho vazio! Adicione pelo menos um item."),
       menu_cardapio(Restaurante, ItensAtuais)
    ; Opcao =:= 0
    -> menu_carrinho(Restaurante, ItensAtuais)
    ; number_string(Quantidade1, QuantidadeStr), Quantidade1 >= 1
    -> adicionar_item(ItensAtuais, Opcao, Quantidade1, NovosItens),
       menu_cardapio(Restaurante, NovosItens)
    ;  writeln("  Quantidade inválida."),
       menu_cardapio(Restaurante, ItensAtuais)
    ).


% PREDICADO imprime_pratos
% Imprime o cardápio numerado, com o nome do prato alinhado e o preço
% formatado em moeda; Uso de Recursão e casamento de padrões Indice-Nome-Preco.
imprime_pratos([]).
imprime_pratos([Indice-Nome-Preco|Resto]) :-
    pad_right(Nome, 30, NomeAlinhado),
    formatar_valor(Preco, PrecoFormatado),
    format("  ~w. ~w R$ ~w~n", [Indice, NomeAlinhado, PrecoFormatado]),
    imprime_pratos(Resto).


% PREDICADO adicionar_item
% Insere ou atualiza um item no carrinho;
% Caso base lista vazia cria um novo elemento Indice-Quantidade. Se a
% cabeça da lista possuir o mesmo índice procurado, soma a quantidade
% acumulada (corte para não tentar a cláusula seguinte). Caso contrário,
% mantém a cabeça intacta e segue recursivamente pela cauda.
adicionar_item([], Indice, Quantidade, [Indice-Quantidade]).
adicionar_item([Indice-QuantidadeAtual|Resto], Indice, Quantidade, [Indice-QuantidadeNova|Resto]) :-
    !,
    QuantidadeNova is QuantidadeAtual + Quantidade.
adicionar_item([Item|Resto], Indice, Quantidade, [Item|NovoResto]) :-
    adicionar_item(Resto, Indice, Quantidade, NovoResto).


% ------------------------- TELA 4 — Carrinho -------------------------

% PREDICADO menu_carrinho
% Exibição e operação das opções do carrinho de compras;
% Direciona para: (1) checkout do pedido, (2) retorno ao menu_cardapio
% para adicionar mais itens, ou (3) cancelamento total voltando à raiz.
menu_carrinho(Restaurante, Itens) :-
    calcular_subtotal(Restaurante, Itens, Subtotal),
    formatar_valor(Subtotal, SubtotalFormatado),
    nl,
    format("  --- Carrinho — ~w ---~n~n", [Restaurante]),
    imprime_itens_carrinho(Restaurante, Itens),
    writeln(" -------------------------------------------------- "),
    format("  Subtotal: R$ ~w~n", [SubtotalFormatado]),
    writeln(" -------------------------------------------------- "),
    nl,
    writeln("  1. Finalizar pedido"),
    writeln("  2. Adicionar mais itens"),
    writeln("  3. Cancelar e voltar ao inicio"),
    writeln(" -------------------------------------------------- "),
    ler_opcao("  Escolha: ", 3, Opcao),
    ( Opcao =:= 1 -> checkout(Restaurante, Itens)
    ; Opcao =:= 2 -> menu_cardapio(Restaurante, Itens)
    ; menu_categorias
    ).


% PREDICADO imprime_itens_carrinho
% Imprime cada item do carrinho com quantidade, nome, preço unitário e
% valor total da linha; Uso de Recursão sobre a lista Indice-Quantidade.
imprime_itens_carrinho(_Restaurante, []).
imprime_itens_carrinho(Restaurante, [Indice-Quantidade|Resto]) :-
    calcular_item(Restaurante, Indice, Quantidade, item(Nome, Preco, Total)),
    formatar_valor(Preco, PrecoFormatado),
    formatar_valor(Total, TotalFormatado),
    QuantidadeInteira is round(Quantidade),
    format("  ~wx ~w (~w) = R$ ~w~n", [QuantidadeInteira, Nome, PrecoFormatado, TotalFormatado]),
    imprime_itens_carrinho(Restaurante, Resto).


% ------------------------- TELA 5 — Checkout -------------------------
% (bairro -> endereço -> cupom -> pagamento -> confirmar)

% PREDICADO checkout
% Executa sequencialmente as etapas de frete por bairro, endereço, cupom
% de desconto e escolha de pagamento; Computa os totais e solicita
% confirmação do pedido.
checkout(Restaurante, Itens) :-
    calcular_subtotal(Restaurante, Itens, Subtotal),
    bairros_do_restaurante(Restaurante, Bairros),

    nl,
    writeln("  --- Entrega ---"),
    nl,
    etapa_bairro(Bairros, Frete, Bairro),
    prompt("  Digite seu endereço (rua e número): ", Endereco),
    formatar_valor(Frete, FreteFormatado),
    format("  Frete para ~w: R$ ~w~n", [Bairro, FreteFormatado]),

    nl,
    writeln("  --- Cupom ---"),
    nl,
    etapa_cupom(Subtotal, Desconto),

    nl,
    writeln("  --- Pagamento ---"),
    nl,
    etapa_pagamento(TipoPagamento),

    calcular_total(Subtotal, Frete, Desconto, TipoPagamento, Total),
    exibir_resumo_final(Restaurante, Itens, Subtotal, Frete, Desconto, TipoPagamento, Total, Bairro, Endereco),
    checkout_reconfirmar(Restaurante, Itens, Subtotal, Frete, Desconto, TipoPagamento, Bairro, Endereco).


% PREDICADO checkout_reconfirmar
% Valida a confirmação final e executa o pedido;
% Se "s"/"S", confirma o pedido e retorna ao menu principal; se "n"/"N",
% cancela e retorna ao menu principal; qualquer outra entrada exibe uma
% mensagem de opção inválida e chama a si mesma novamente.
checkout_reconfirmar(Restaurante, Itens, Subtotal, Frete, Desconto, TipoPagamento, Bairro, Endereco) :-
    prompt("\n  Confirmar pedido? (s/n): ", Resposta),
    ( (Resposta == "s" ; Resposta == "S")
    -> nl, writeln("  Pedido realizado com sucesso!"),
       writeln("  Aguarde seu delivery!"), nl,
       menu_categorias
    ; (Resposta == "n" ; Resposta == "N")
    -> nl, writeln("  Pedido cancelado."),
       menu_categorias
    ;  writeln("Opção inválida! Por favor, digite 's' para sim ou 'n' para nao."),
       checkout_reconfirmar(Restaurante, Itens, Subtotal, Frete, Desconto, TipoPagamento, Bairro, Endereco)
    ).


% Etapas do Checkout

% PREDICADO etapa_bairro
% Seleção de frete e localidade de entrega;
% Se a lista de bairros do restaurante vier vazia, assume entrega gratuita.
% Caso contrário, lista os bairros, lê a opção do usuário e devolve o
% frete e o nome do bairro escolhidos.
etapa_bairro([], 0.0, "Centro") :-
    !,
    writeln("  Entrega gratuita!").
etapa_bairro(Bairros, Frete, Bairro) :-
    writeln("  Selecione seu bairro:"),
    nl,
    imprime_bairros(Bairros, 1),
    writeln(" -------------------------------------------------- "),
    length(Bairros, Quantidade),
    ler_opcao("  Bairro: ", Quantidade, Opcao),
    nth1(Opcao, Bairros, Bairro-Frete).


% PREDICADO imprime_bairros
% Impressão recursiva dos bairros disponíveis, numerados a partir de 1.
imprime_bairros([], _Indice).
imprime_bairros([Bairro-_Frete|Resto], Indice) :-
    format("  ~w. ~w~n", [Indice, Bairro]),
    Proximo is Indice + 1,
    imprime_bairros(Resto, Proximo).


% PREDICADO etapa_cupom
% Leitura, processamento e aplicação de cupons promocionais;
% Se o código digitado for vazio, ignora e não aplica desconto. Caso
% contrário, obtém a data atual e encadeia a verificação e o cálculo
% do desconto.
etapa_cupom(Subtotal, Desconto) :-
    writeln("  Digite o codigo do cupom (ou Enter para pular):"),
    nl,
    prompt("  Cupom: ", Codigo),
    ( Codigo == ""
    -> writeln("  Sem cupom aplicado."), Desconto = 0.0
    ;  data_hoje(Hoje),
       verificar_cupom(Codigo, Subtotal, Hoje, ValorCupom),
       aplicar_desconto(ValorCupom, Subtotal, Desconto),
       imprime_desconto(Desconto)
    ).


% PREDICADO imprime_desconto
% Exibe o feedback de aplicação de cupom promocional; se o desconto for
% maior que zero, confirma o valor aplicado, caso contrário avisa que o
% cupom é inválido, expirado ou não atingiu o valor mínimo.
imprime_desconto(Desconto) :-
    Desconto > 0.0, !,
    formatar_valor(Desconto, DescontoFormatado),
    format("  Desconto aplicado: R$ ~w~n", [DescontoFormatado]).
imprime_desconto(_Desconto) :-
    writeln("  Cupom invalido, expirado ou valor mínimo não atingido.").


% PREDICADO etapa_pagamento
% Seleção da forma de pagamento; exibe as opções disponíveis no sistema
% e lê a opção escolhida, convertendo-a para o átomo correspondente.
etapa_pagamento(TipoPagamento) :-
    writeln("  Forma de pagamento:"),
    nl,
    writeln("  1. Pix (sem acrescimo)"),
    writeln("  2. Crédito a vista (+3%)"),
    writeln("  3. Débito (+1%)"),
    writeln(" -------------------------------------------------- "),
    ler_opcao("  Pagamento: ", 3, Opcao),
    converte_pagamento(Opcao, TipoPagamento).

% PREDICADO converte_pagamento
% Traduz o número escolhido para o átomo do tipo de pagamento correspondente,
% usando os mesmos átomos definidos como fatos em types.pl.
converte_pagamento(1, pix).
converte_pagamento(2, credito_vista).
converte_pagamento(3, debito).


% ------------------------- Resumo final -------------------------

% PREDICADO exibir_resumo_final
% Impressão de fechamento da compra: restaurante, itens, subtotal, frete,
% desconto (se houver), forma de pagamento, total e endereço de entrega.
exibir_resumo_final(Restaurante, Itens, Subtotal, Frete, Desconto, TipoPagamento, Total, Bairro, Endereco) :-
    nl,
    writeln(" ------------------------------ "),
    writeln("|       RESUMO DO PEDIDO       |"),
    writeln(" ------------------------------ "),
    nl,
    format("  Restaurante: ~w~n", [Restaurante]),
    nl,
    writeln("  Itens:"),
    imprime_itens_resumo(Restaurante, Itens),
    writeln(" -------------------------------------------------- "),
    formatar_valor(Subtotal, SubtotalFormatado),
    formatar_valor(Frete, FreteFormatado),
    format("  Subtotal:          R$ ~w~n", [SubtotalFormatado]),
    format("  Frete:             R$ ~w~n", [FreteFormatado]),
    ( Desconto > 0.0
    -> formatar_valor(Desconto, DescontoFormatado),
       format("  Desconto (cupom):- R$ ~w~n", [DescontoFormatado])
    ;  true
    ),
    descricao_pag(TipoPagamento, DescricaoPagamento),
    format("  Forma de pag.:     ~w~n", [DescricaoPagamento]),
    writeln(" -------------------------------------------------- "),
    formatar_valor(Total, TotalFormatado),
    format("  TOTAL:             R$ ~w~n", [TotalFormatado]),
    writeln(" -------------------------------------------------- "),
    format("  Endereço: ~w ~w~n", [Bairro, Endereco]).


% PREDICADO imprime_itens_resumo
% Iteração recursiva para impressão dos pratos selecionados no resumo final.
imprime_itens_resumo(_Restaurante, []).
imprime_itens_resumo(Restaurante, [Indice-Quantidade|Resto]) :-
    calcular_item(Restaurante, Indice, Quantidade, item(Nome, _Preco, Total)),
    QuantidadeInteira is round(Quantidade),
    formatar_valor(Total, TotalFormatado),
    format("  ~wx ~w = R$ ~w~n", [QuantidadeInteira, Nome, TotalFormatado]),
    imprime_itens_resumo(Restaurante, Resto).
