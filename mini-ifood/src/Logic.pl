% Arquivo responsável pelas regras de negócio do sistema (o "coração" da lógica);
% Módulo 100% puro em relação a Entrada/Saída: nenhum predicado aqui escreve
% ou lê do terminal, apenas consulta fatos (via fileio/types) e calcula valores.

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
% Uso de findall (estratégia de busca do Prolog: "encontre todos os X onde
% restaurante(_,X) é verdadeiro") equivalente à composição categoriasUnicas
% (extraiCategorias + removeDuplicatas) do Logic.hs.

categorias_unicas(Categorias) :-
    findall(Categoria, restaurante(_, Categoria), Todas),
    unicos(Todas, Categorias).

% PREDICADO unicos
% Remove duplicatas de uma lista preservando a ordem da primeira ocorrência;
% Caso base lista vazia. Caso recursivo verifica, com memberchk (casamento
% determinístico, sem retrocesso), se a cabeça já apareceu na cauda restante.
unicos([], []).
unicos([X|Xs], Resultado) :-
    memberchk(X, Xs), !,
    unicos(Xs, Resultado).
unicos([X|Xs], [X|Ys]) :-
    unicos(Xs, Ys).


% PREDICADO restaurantes_por_categoria
% Filtra os restaurantes cadastrados que pertencem à categoria informada;
% Uso de findall sobre a regra da_categoria/2 (types.pl), que já expressa
% a relação "restaurante pertence a categoria" por unificação.

restaurantes_por_categoria(Categoria, Nomes) :-
    findall(Nome, da_categoria(Nome, Categoria), Nomes).


% PREDICADO listar_pratos
% Obtém todos os pratos de um restaurante como pares Indice-Nome-Preco;
% Uso de findall sobre pratos_do_restaurante/4 (fileio.pl).

listar_pratos(Restaurante, Pratos) :-
    findall(Indice-Nome-Preco,
            pratos_do_restaurante(Restaurante, Indice, Nome, Preco),
            Pratos).


% PREDICADO buscar_prato
% Consulta o nome e o preço de um prato específico do cardápio pelo índice;
% Delegação direta para fileio, mantendo a separação entre persistência e
% regras de negócio.

buscar_prato(Restaurante, Indice, Nome, Preco) :-
    pratos_do_restaurante(Restaurante, Indice, Nome, Preco).


% PREDICADO bairros_do_restaurante
% Obtém todos os bairros e respectivos valores de frete de um restaurante,
% como pares Bairro-Frete; Uso de findall sobre frete_do_restaurante/3.

bairros_do_restaurante(Restaurante, Bairros) :-
    findall(Bairro-Frete,
            frete_do_restaurante(Restaurante, Bairro, Frete),
            Bairros).


% PREDICADO formatar_valor
% Converte um número (Float ou Int) em uma String no formato de moeda
% com duas casas decimais (ex.: 24.75, -3.5);
% Uso do predicado de formatação nativo do Prolog (~2f), que já trata
% corretamente o sinal negativo e o arredondamento de centavos.

formatar_valor(Valor, String) :-
    format(string(String), "~2f", [Valor]).


% PREDICADO pad_right
% Alinha um texto à direita completando com pontos até um tamanho mínimo;
% Uso de Guardas: se o texto já alcança o tamanho desejado, é devolvido sem
% alterações; caso contrário, é concatenado com uma sequência de pontos.

pad_right(Texto, Tamanho, Texto) :-
    string_length(Texto, Tamanho0),
    Tamanho0 >= Tamanho, !.
pad_right(Texto, Tamanho, Resultado) :-
    string_length(Texto, Tamanho0),
    Faltam is Tamanho - Tamanho0,
    gera_pontos(Faltam, Pontos),
    string_concat(Texto, Pontos, Resultado).

% PREDICADO gera_pontos
% Gera recursivamente uma String composta apenas por pontos ('.'),
% usada para completar o alinhamento de nomes de pratos/restaurantes.
gera_pontos(0, "") :- !.
gera_pontos(N, Pontos) :-
    N > 0,
    N1 is N - 1,
    gera_pontos(N1, Resto),
    string_concat(".", Resto, Pontos).


% PREDICADO calcular_item
% Calcula o valor total de um item do carrinho (Índice, Quantidade);
% Consulta o preço do prato pelo índice e multiplica pela quantidade,
% devolvendo também o nome e o preço unitário para fins de exibição.

calcular_item(Restaurante, Indice, Quantidade, item(Nome, Preco, Total)) :-
    buscar_prato(Restaurante, Indice, Nome, Preco),
    Total is Quantidade * Preco.


% PREDICADO calcular_subtotal
% Soma recursivamente o valor de todos os itens do carrinho de um restaurante;
% Caso base lista vazia soma 0.0. Caso recursivo separa cabeça (Indice-Qtd) e
% cauda, calcula o valor do item atual e soma com o resultado recursivo do resto.

calcular_subtotal(_Restaurante, [], 0.0).
calcular_subtotal(Restaurante, [Indice-Quantidade|Resto], Subtotal) :-
    buscar_prato(Restaurante, Indice, _Nome, Preco),
    calcular_subtotal(Restaurante, Resto, SubtotalResto),
    Subtotal is (Quantidade * Preco) + SubtotalResto.


% PREDICADO verificar_cupom
% Verifica se um código de cupom digitado é válido para um determinado
% subtotal e data; Converte o código para maiúsculas (evitando erros de
% digitação, tal qual o "map toUpper" do Logic.hs) e consulta cupom_valido/3
% (types.pl). Se válido, retorna o valor do cupom; caso contrário, 0.0.

verificar_cupom(CodigoDigitado, Subtotal, Hoje, ValorCupom) :-
    string_upper(CodigoDigitado, CodigoMaiusculo),
    atom_string(CodigoAtom, CodigoMaiusculo),
    ( cupom(CodigoAtom, Valor, _, _),
      cupom_valido(CodigoAtom, Subtotal, Hoje)
    -> ValorCupom = Valor
    ;  ValorCupom = 0.0
    ).


% PREDICADO aplicar_desconto
% Calcula o valor a ser descontado no pedido, garantindo que o desconto
% nunca ultrapasse o subtotal (evitando totais negativos).

aplicar_desconto(ValorCupom, Subtotal, Desconto) :-
    ( ValorCupom < Subtotal -> Desconto = ValorCupom ; Desconto = Subtotal ).


% PREDICADO fator_pagamento
% Obtém o fator multiplicador de acréscimo de uma forma de pagamento;
% Delegação direta para o fato tipo_pagamento/2 (types.pl).

fator_pagamento(Tipo, Fator) :-
    tipo_pagamento(Tipo, Fator).


% PREDICADO calcular_total
% Calcula o valor final do pedido a partir do subtotal, frete, desconto
% e fator de acréscimo da forma de pagamento escolhida.

calcular_total(Subtotal, Frete, Desconto, TipoPagamento, Total) :-
    fator_pagamento(TipoPagamento, Fator),
    Total is (Subtotal - Desconto + Frete) * Fator.


% PREDICADO descricao_pag
% Traduz o átomo da forma de pagamento para uma String descritiva com
% o respectivo acréscimo, para exibição ao usuário.

descricao_pag(pix, "Pix (sem acrescimo)").
descricao_pag(credito_vista, "Crédito a vista (+3%)").
descricao_pag(debito, "Débito (+1%)").
