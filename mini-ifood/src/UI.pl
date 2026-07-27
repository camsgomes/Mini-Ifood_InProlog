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
% Efeitos colaterais e liberação do buffer de saída
% Funcionamento: Executa sequencialmente as operações de escrita no terminal via write/1
% e garante a exibição imediata com flush_output antes de aguardar a entrada do usuário
prompt(Mensagem, Resposta) :-
    write(Mensagem),
    flush_output,
    read_line_to_string(user_input, Resposta).


% PREDICADO ler_opcao
% Lê e valida uma opção numérica entre 1 e Limite;
% % Uso de recursão para repetição e verificação de condições numéricas
% Funcionamento: Lê e tenta converter a entrada do usuário. Se a opção for válida
% no intervalo [1, Limite], unifica o valor com Opcao. Caso contrário, exibe mensagem 
% de erro e chama a si mesma recursivamente para nova tentativa (substituindo laços imperativos)
ler_opcao(Mensagem, Limite, Opcao) :-
    prompt(Mensagem, Resposta),
    ( number_string(Numero, Resposta), Numero >= 1, Numero =< Limite
    -> Opcao = Numero
    ;  writeln("  Opção inválida. Tente novamente."),
       ler_opcao(Mensagem, Limite, Opcao)
    ).


% PREDICADO ler_opcao_ou_zero
% Comportamento similar a ler_opcao/3, porém aceitando também o valor 0
% Uso de recursão no lugar de laços iterativos (while/for)
% Funcionamento: Comportamento similar a ler_opcao/3, contudo aceitando também o valor 0 
% (usado no sistema para voltar ou sair). Se a entrada for inválida, invoca a si mesma recursivamente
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
% Uso de unificação e tipos nativos em Prolog
% Funcionamento: Obtém o timestamp do sistema via get_time/1 e unifica a data formatada 
% como um átomo no padrão ISO (AAAA-MM-DD), viabilizando ordenação e comparação alfabética correta
data_hoje(Data) :-
    get_time(Timestamp),
    format_time(atom(Data), "%Y-%m-%d", Timestamp).


% ------------------------- TELA 1 — Categorias -------------------------

% PREDICADO menu_categorias
% Exibição do menu principal de categorias;
% Uso de resolução, unificação de dados e inferência
% Funcionamento: Imprime o cabeçalho, unifica as categorias disponíveis via categorias_unicas/1, 
% obtém a quantidade com length/2 e lê a opção do usuário. Se for 0, encerra o programa;
% se for válida, busca o item na lista por índice via nth1/3 e direciona para menu_restaurantes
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
% Uso de Cláusulas de Horn, casamento de padrões em listas e variável anônima (_)
% Funcionamento: O caso base (fato) encerra a execução ao encontrar uma lista vazia [], 
% utilizando a variável anônima (_Indice) para ignorar o contador. O caso recursivo (regra) 
% desestrutura a lista no padrão [Cabeça|Cauda], imprime o elemento, calcula a próxima posição 
% via operador is e chama a si mesmo recursivamente
imprime_lista_indexada([], _Indice).
imprime_lista_indexada([Item|Resto], Indice) :-
    format("  ~w. ~w~n", [Indice, Item]),
    Proximo is Indice + 1,
    imprime_lista_indexada(Resto, Proximo).


% ------------------------- TELA 2 — Restaurantes da categoria -------------------------

% PREDICADO menu_restaurantes
% Exibição e seleção de restaurantes filtrados pela categoria escolhida;
% Uso de encadeamento de metas e propagação de estado por argumentos
% Funcionamento: Filtra os restaurantes da categoria selecionada através do predicado 
% restaurantes_por_categoria/2. Se o usuário escolher 0, retorna ao menu_categorias.
% Se selecionar um restaurante válido, avança para menu_cardapio inicializando o carrinho como uma lista vazia []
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
% Uso de checagem e comparação de termos
% Funcionamento: Lista os pratos do restaurante atual via listar_pratos/2. Ao digitar 0, 
% valida se o carrinho está vazio (via comparação de termos == []): se vazio, exige ao menos um item;
% se preenchido, avança para menu_carrinho. Caso selecione um prato válido, solicita a quantidade, 
% atualiza o carrinho via adicionar_item/4 e chama a si mesmo recursivamente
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
% Imprime o cardápio numerado, com o nome do prato alinhado e o preço formatado em moeda.
% Uso de casamento de padrões e desestruturação do termo composto operador hífen (-)
% Funcionamento: Varre a lista de pratos desestruturando o termo composto Indice-Nome-Preco. 
% Imprime as informações formatadas e chama a si mesmo recursivamente para a cauda da lista 
% até atingir o caso base da lista vazia
imprime_pratos([]).
imprime_pratos([Indice-Nome-Preco|Resto]) :-
    pad_right(Nome, 30, NomeAlinhado),
    formatar_valor(Preco, PrecoFormatado),
    format("  ~w. ~w R$ ~w~n", [Indice, NomeAlinhado, PrecoFormatado]),
    imprime_pratos(Resto).


% PREDICADO adicionar_item
% Insere ou atualiza um item no carrinho;
% Uso de casamento de padrões, recursão e operador de corte (!)
% Funcionamento: Se a lista estiver vazia (caso base), cria uma nova lista com o par Indice-Quantidade.
% Se a cabeça da lista contiver o mesmo índice procurado, utiliza o operador de corte (!) para podar a 
% árvore de busca e evitar retrocessos (backtracking), recalculando a quantidade acumulada via operador is.
% Caso contrário, mantém o item atual na cabeça e avança recursivamente pela cauda
adicionar_item([], Indice, Quantidade, [Indice-Quantidade]).
adicionar_item([Indice-QuantidadeAtual|Resto], Indice, Quantidade, [Indice-QuantidadeNova|Resto]) :-
    !,
    QuantidadeNova is QuantidadeAtual + Quantidade.
adicionar_item([Item|Resto], Indice, Quantidade, [Item|NovoResto]) :-
    adicionar_item(Resto, Indice, Quantidade, NovoResto).


% ------------------------- TELA 4 — Carrinho -------------------------

% PREDICADO menu_carrinho
% Exibição e operação das opções do carrinho de compras;
% Uso de resolução e avaliação de opções
% Funcionamento: Calcula o subtotal do carrinho, exibe a listagem de itens e solicita uma 
% opção numérica de 1 a 3. Direciona para: (1) Checkout do pedido, (2) Retorno ao menu_cardapio 
% para adicionar mais itens, ou (3) Cancelamento total retornando à raiz (menu_categorias)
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
% Imprime cada item do carrinho com quantidade, nome, preço unitário e valor total da linha; 
% Uso de unificação de termos compostos
% Funcionamento: Examina cada par Indice-Quantidade do carrinho, unificando os dados com o 
% resultado do predicado calcular_item/4 no termo item(Nome, Preco, Total), e prossegue 
% recursivamente até o esgotamento da lista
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
% Uso de encadeamento sequencial de regras e inferência
% Funcionamento: Executa sequencialmente as etapas de frete por bairro, endereço, 
% cupom de desconto e escolha de pagamento. Computa os totais do pedido, apresenta 
% o resumo final e invoca o predicado checkout_reconfirmar para validação do usuário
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
% Uso de recursão e bifurcação condicional
% Funcionamento: Analisa a entrada obtida no terminal. Se a resposta for "s" ou "S", confirma o 
% sucesso da compra e redireciona ao menu_categorias. Se for "n" ou "N", cancela o pedido e 
% retorna à raiz. Caso receba qualquer outro valor, exibe mensagem de erro e invoca a si mesma 
% recursivamente para reconfirmar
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
% Uso de casamento de padrões e operador de corte (!)
% Funcionamento: A primeira cláusula trata a lista vazia de bairros unificando a entrega como gratuita 
% com valor 0.0, utilizando o corte (!) para interromper a busca por outras cláusulas.
% A segunda cláusula é acionada caso a lista contenha elementos, exibindo as opções e extraindo o par Bairro-Frete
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
% Uso de recursão e casamento de padrões de pares (Bairro-_Frete)
% Funcionamento: O fato de parada cessa a execução quando a lista atinge o estado vazio [].
% A regra desestrutura a cabeça extraindo o nome do bairro e descartando a taxa com a variável anônima _Frete,
% imprime o índice formatado, calcula o próximo índice via operador is e efetua a chamada recursiva
imprime_bairros([], _Indice).
imprime_bairros([Bairro-_Frete|Resto], Indice) :-
    format("  ~w. ~w~n", [Indice, Bairro]),
    Proximo is Indice + 1,
    imprime_bairros(Resto, Proximo).


% PREDICADO etapa_cupom
% Leitura, processamento e aplicação de cupons promocionais;
% Uso de encadeamento de regras e verificação lógica
% Funcionamento: Captura o código do cupom. Se for uma string vazia "", define o Desconto como 0.0. 
% Caso contrário, consulta a data do sistema via data_hoje/1 e invoca os predicados de verificação 
% e aplicação do desconto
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
% Exibe o feedback de aplicação de cupom promocional; 
% Uso de guarda lógica, operador de corte (!) e fallback por multicláusula
% Funcionamento: A primeira cláusula avalia se Desconto > 0.0. Em caso positivo, executa o corte (!) 
% para evitar retrocesso (backtracking) e exibe a confirmação. Se o desconto for 0.0, a primeira cláusula 
% falha e a segunda cláusula é acionada como fallback exibindo o aviso de cupom inválido
imprime_desconto(Desconto) :-
    Desconto > 0.0, !,
    formatar_valor(Desconto, DescontoFormatado),
    format("  Desconto aplicado: R$ ~w~n", [DescontoFormatado]).
imprime_desconto(_Desconto) :-
    writeln("  Cupom invalido, expirado ou valor mínimo não atingido.").


% PREDICADO etapa_pagamento
% Seleção da forma de pagamento; exibe as opções disponíveis no sistema
% e lê a opção escolhida, convertendo-a para o átomo correspondente.
% Uso de composição de predicados de E/S e conversão de entrada
% Funcionamento: Apresenta o menu com as opções de pagamento, solicita uma opção válida de 1 a 3 
% via ler_opcao/3 e delega a tradução do valor para converte_pagamento/2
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
% Uso de Fatos Lógicos Puros e unificação direta
% Funcionamento: Mapeia o número recebido no primeiro argumento unificando-o diretamente 
% com o átomo correspondente no segundo argumento sem a necessidade de condicionais imperativas
converte_pagamento(1, pix).
converte_pagamento(2, credito_vista).
converte_pagamento(3, debito).


% ------------------------- Resumo final -------------------------

% PREDICADO exibir_resumo_final
% Impressão de fechamento da compra: restaurante, itens, subtotal, frete,
% desconto (se houver), forma de pagamento, total e endereço de entrega.
% Uso de estruturas lógicas e unificação de dados
% Funcionamento: Formata e imprime o resumo completo contendo restaurante, itens selecionados, 
% subtotal, frete, desconto (exibido apenas se > 0.0), descrição da forma de pagamento, total e endereço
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
% Iteração recursiva para impressão dos pratos no resumo final
% Uso de casamento de padrões e decomposição [Cabeça|Cauda]
% Funcionamento: Para cada par Indice-Quantidade da lista, calcula os dados estendidos do item 
% e imprime a linha formatada, invocando a si mesmo recursivamente até atingir o caso base da lista vazia
imprime_itens_resumo(_Restaurante, []).
imprime_itens_resumo(Restaurante, [Indice-Quantidade|Resto]) :-
    calcular_item(Restaurante, Indice, Quantidade, item(Nome, _Preco, Total)),
    QuantidadeInteira is round(Quantidade),
    formatar_valor(Total, TotalFormatado),
    format("  ~wx ~w = R$ ~w~n", [QuantidadeInteira, Nome, TotalFormatado]),
    imprime_itens_resumo(Restaurante, Resto).
