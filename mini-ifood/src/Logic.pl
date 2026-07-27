% Arquivo responsável pelas regras de negócio do sistema (o "coração" da lógica);
% Módulo 100% puro em relação a Entrada/Saída: nenhum predicado aqui escreve
% ou lê do terminal, apenas consulta fatos (via fileio/types) e calcula valores [4].

:- module(logic, [
    categorias_unicas/1,
    restaurantes_por_categoria/2,
    listar_pratos/2,
    buscar_prato/4,
    bairros_do_restaurante/2,
    formatar_valor/2,
    pad_right/3,
    calcular_item/4,
    calcular_subtotal/3,
    verificar_cupom/4,
    aplicar_desconto/3,
    fator_pagamento/2,
    calcular_total/5,
    descricao_pag/2
]).

:- use_module('FileIO.pl').
:- use_module('Types.pl').

% PREDICADO categorias_unicas
% Obtém, sem repetições, todas as categorias de restaurantes cadastradas;
% Uso de findall (estratégia de busca do Prolog) para encontrar todas, seguido de remoção de duplicatas [5];
% Estrutura: categorias_unicas(Categorias);
% Exemplo de consulta: categorias_unicas(ListaDeCategorias).
categorias_unicas(Categorias) :-
    findall(Categoria, restaurante(_, Categoria), Todas),
    unicos(Todas, Categorias).

% PREDICADO unicos
% Remove duplicatas de uma lista preservando a ordem da primeira ocorrência;
% Caso base lista vazia. Caso recursivo verifica com memberchk se a cabeça já apareceu na cauda [6];
% Estrutura: unicos(ListaComDuplicatas, ListaSemDuplicatas);
% Exemplo de consulta: unicos(['Japonesa', 'Brasileira', 'Japonesa'], Resultado).
unicos([], []).
unicos([X|Xs], Resultado) :-
    memberchk(X, Xs), !,
    unicos(Xs, Resultado).
unicos([X|Xs], [X|Ys]) :-
    unicos(Xs, Ys).

% PREDICADO restaurantes_por_categoria
% Filtra os restaurantes cadastrados que pertencem à categoria informada;
% Uso de findall sobre a regra da_categoria/2 (types.pl) por unificação [6, 7];
% Estrutura: restaurantes_por_categoria(Categoria, Nomes);
% Exemplo de consulta: restaurantes_por_categoria('Japonesa', Nomes).
restaurantes_por_categoria(Categoria, Nomes) :-
    findall(Nome, da_categoria(Nome, Categoria), Nomes).

% PREDICADO listar_pratos
% Obtém todos os pratos de um restaurante como pares Indice-Nome-Preco;
% Uso de findall sobre pratos_do_restaurante/4 (fileio.pl) [7];
% Estrutura: listar_pratos(NomeRestaurante, ListaPratos);
% Exemplo de consulta: listar_pratos('SushiLom', Pratos).
listar_pratos(Restaurante, Pratos) :-
    findall(Indice-Nome-Preco,
            pratos_do_restaurante(Restaurante, Indice, Nome, Preco),
            Pratos).

% PREDICADO buscar_prato
% Consulta o nome e o preço de um prato específico do cardápio pelo índice;
% Delegação direta para fileio unificando as variáveis de saída Nome e Preco [7, 8];
% Estrutura: buscar_prato(NomeRestaurante, IndicePrato, Nome, Preco);
% Exemplo de consulta: buscar_prato('SushiLom', 1, Nome, Preco).
buscar_prato(Restaurante, Indice, Nome, Preco) :-
    pratos_do_restaurante(Restaurante, Indice, Nome, Preco).

% PREDICADO bairros_do_restaurante
% Obtém todos os bairros e respectivos valores de frete de um restaurante;
% Agrupa os resultados como pares Bairro-Frete usando findall [8];
% Estrutura: bairros_do_restaurante(NomeRestaurante, BairrosFretes);
% Exemplo de consulta: bairros_do_restaurante('SushiLom', Bairros).
bairros_do_restaurante(Restaurante, Bairros) :-
    findall(Bairro-Frete,
            frete_do_restaurante(Restaurante, Bairro, Frete),
            Bairros).

% PREDICADO formatar_valor
% Converte um número (Float ou Int) em uma String no formato de moeda;
% Uso do predicado de formatação nativo do Prolog (~2f) [9];
% Estrutura: formatar_valor(NumeroFloat, StringFormatada);
% Exemplo de consulta: formatar_valor(24.75, StringMoeda).
formatar_valor(Valor, String) :-
    format(string(String), "~2f", [Valor]).

% PREDICADO pad_right
% Alinha um texto à direita completando com pontos até um tamanho mínimo;
% Usa guardas e recursão (em gera_pontos) para concatenar os pontos faltantes [9, 10];
% Estrutura: pad_right(TextoBase, TamanhoDesejado, TextoFinal);
% Exemplo de consulta: pad_right("Yakisoba", 30, Resultado).
pad_right(Texto, Tamanho, Texto) :-
    string_length(Texto, Tamanho0),
    Tamanho0 >= Tamanho, !.
pad_right(Texto, Tamanho, Resultado) :-
    string_length(Texto, Tamanho0),
    Faltam is Tamanho - Tamanho0,
    gera_pontos(Faltam, Pontos),
    string_concat(Texto, Pontos, Resultado).

% PREDICADO gera_pontos
% Gera recursivamente uma String composta apenas por pontos ('.');
% Estrutura: gera_pontos(Quantidade, StringDePontos);
% Exemplo de consulta: gera_pontos(5, Pontos).
gera_pontos(0, "") :- !.
gera_pontos(N, Pontos) :-
    N > 0,
    N1 is N - 1,
    gera_pontos(N1, Resto),
    string_concat(".", Resto, Pontos).

% PREDICADO calcular_item
% Calcula o valor total de um item do carrinho;
% Multiplica a quantidade solicitada pelo preço unificado do prato correspondente [11];
% Estrutura: calcular_item(Restaurante, Indice, Quantidade, item(Nome, Preco, Total));
% Exemplo de consulta: calcular_item('SushiLom', 1, 2, ItemDetalhado).
calcular_item(Restaurante, Indice, Quantidade, item(Nome, Preco, Total)) :-
    buscar_prato(Restaurante, Indice, Nome, Preco),
    Total is Quantidade * Preco.

% PREDICADO calcular_subtotal
% Soma recursivamente o valor de todos os itens do carrinho de um restaurante;
% Separa a cabeça da lista (Indice-Qtd), calcula o item e soma com o resultado da cauda [12];
% Estrutura: calcular_subtotal(Restaurante, ListaItens, Subtotal);
% Exemplo de consulta: calcular_subtotal('SushiLom', [4, 5], Subtotal).
calcular_subtotal(_Restaurante, [], 0.0).
calcular_subtotal(Restaurante, [Indice-Quantidade|Resto], Subtotal) :-
    buscar_prato(Restaurante, Indice, _Nome, Preco),
    calcular_subtotal(Restaurante, Resto, SubtotalResto),
    Subtotal is (Quantidade * Preco) + SubtotalResto.

% PREDICADO verificar_cupom
% Verifica se um código de cupom digitado é válido para um subtotal e data;
% Converte para maiúsculas e consulta a validade. Se válido, unifica o valor [13];
% Estrutura: verificar_cupom(CodigoString, Subtotal, DataHoje, ValorDesconto);
% Exemplo de consulta: verificar_cupom("PROMO10", 50.0, '2026-07-26', ValorCupom).
verificar_cupom(CodigoDigitado, Subtotal, Hoje, ValorCupom) :-
    string_upper(CodigoDigitado, CodigoMaiusculo),
    atom_string(CodigoAtom, CodigoMaiusculo),
    ( cupom(CodigoAtom, Valor, _, _),
      cupom_valido(CodigoAtom, Subtotal, Hoje)
    -> ValorCupom = Valor
    ; ValorCupom = 0.0
    ).

% PREDICADO aplicar_desconto
% Calcula o valor a ser descontado no pedido limitando-o ao valor do subtotal [14];
% Estrutura: aplicar_desconto(ValorCupom, Subtotal, ValorEfetivamenteDescontado);
% Exemplo de consulta: aplicar_desconto(15.0, 10.0, DescontoAplicado).
aplicar_desconto(ValorCupom, Subtotal, Desconto) :-
    ( ValorCupom < Subtotal -> Desconto = ValorCupom ; Desconto = Subtotal ).

% PREDICADO fator_pagamento
% Obtém o fator multiplicador de acréscimo de uma forma de pagamento [14];
% Estrutura: fator_pagamento(AtomPagamento, FatorFloat);
% Exemplo de consulta: fator_pagamento(credito_vista, Fator).
fator_pagamento(Tipo, Fator) :-
    tipo_pagamento(Tipo, Fator).

% PREDICADO calcular_total
% Calcula o valor final do pedido (subtotal, frete, desconto, acréscimo de pagamento) [15];
% Estrutura: calcular_total(Subtotal, Frete, Desconto, Pagamento, TotalGeral);
% Exemplo de consulta: calcular_total(50.0, 5.0, 10.0, pix, Total).
calcular_total(Subtotal, Frete, Desconto, TipoPagamento, Total) :-
    fator_pagamento(TipoPagamento, Fator),
    Total is (Subtotal - Desconto + Frete) * Fator.

% PREDICADO descricao_pag
% Traduz o átomo da forma de pagamento para uma String descritiva com o acréscimo [15];
% Estrutura: descricao_pag(AtomPagamento, DescricaoString);
% Exemplo de consulta: descricao_pag(pix, TextoExibicao).
descricao_pag(pix, "Pix (sem acrescimo)").
descricao_pag(credito_vista, "Crédito a vista (+3%)").
descricao_pag(debito, "Débito (+1%)").
