% Arquivo contendo a definição de todos os dados do sistema como fatos Prolog
% (modelagem do que seria entidades em outras linguagens).

% Módulo de expprtação para uso, considerando: Tipo/quantParametros.
:- module(types, [
    restaurante/2,
    prato/4,
    taxa/3,
    cupom/4,
    tipo_pagamento/2,
    da_categoria/2,
    cupom_valido/3,
    frete_para/3
]).


% ------------------------- TIPOS - SIMULAÇÃO DE ENTIDADES ----------------------------

%  RESTAURANTES

% Representação dos restaurantes cadastrados no sistema;
% Cada fato afirma que existe um restaurante com determinado nome e categoria;
% Estrutura: restaurante(Nome, Categoria);
% Exemplo de consulta: restaurante('SushiLom', Categoria).

restaurante('SushiLom', 'Comida Japonesa').
restaurante('PastaVita', 'Massas').
restaurante('BurguerTop', 'Lanches').
restaurante('DoceVida', 'Sobremesas').
restaurante('TakoBell', 'Comida Japonesa').
restaurante('MassaCasa', 'Massas').


%  CARDAPIO 

% Representação dos pratos disponíveis de cada restaurante com seus preços;
% O índice representa a posição do prato no cardápio, apresentado ao usuário
% de forma enumerada para que ele faça sua escolha;
% Estrutura: prato(NomeRestaurante, Indice, NomePrato, Preco);
% Exemplo de consulta: prato('SushiLom', 1, Nome, Preco).

prato('SushiLom', 1, 'Temaki de salmao', 24.75).
prato('SushiLom', 2, 'Yaksoba', 37.00).
prato('SushiLom', 3, 'Sushi 8 pecas', 26.50).
prato('SushiLom', 4, 'Uramaki', 22.00).
prato('SushiLom', 5, 'Missoshiru', 8.00).

prato('PastaVita', 1, 'Espaguete ao sugo', 32.00).
prato('PastaVita', 2, 'Fettuccine Alfredo', 38.50).
prato('PastaVita', 3, 'Lasanha bolonhesa', 45.00).
prato('PastaVita', 4, 'Penne ao pesto', 34.00).

prato('BurguerTop', 1, 'Burguer classico', 28.00).
prato('BurguerTop', 2, 'Burguer duplo', 36.00).
prato('BurguerTop', 3, 'Fritas grande', 14.00).
prato('BurguerTop', 4, 'Milk shake', 16.00).

prato('DoceVida', 1, 'Bolo de chocolate', 18.00).
prato('DoceVida', 2, 'Pudim', 12.00).
prato('DoceVida', 3, 'Acai 500ml', 22.00).
prato('DoceVida', 4, 'Crepe doce', 15.00).

prato('TakoBell', 1, 'Temaki de atum', 22.00).
prato('TakoBell', 2, 'Gyoza', 19.00).
prato('TakoBell', 3, 'Lamen', 35.00).

prato('MassaCasa', 1, 'Nhoque ao sugo', 29.00).
prato('MassaCasa', 2, 'Ravioli de ricota', 42.00).



%  TAXACAO

% Representação das taxas de entrega por bairro de cada restaurante;
% Quando o usuário escolhe o restaurante e informa o bairro de entrega,
% o valor do frete é obtido consultando esses fatos por unificação;
% Estrutura: taxa(NomeRestaurante, NomeBairro, ValorFrete);
% Exemplo de consulta: taxa('SushiLom', 'Centro', Frete).

taxa('SushiLom', 'Centro', 5.00).
taxa('SushiLom', 'Prata', 7.50).
taxa('SushiLom', 'Mirante', 10.00).
taxa('SushiLom', 'Catole', 12.00).

taxa('PastaVita', 'Centro', 4.00).
taxa('PastaVita', 'Prata', 6.00).
taxa('PastaVita', 'Mirante', 9.00).
taxa('PastaVita', 'Catole', 11.00).

taxa('BurguerTop', 'Centro', 3.50).
taxa('BurguerTop', 'Prata', 5.00).
taxa('BurguerTop', 'Mirante', 8.00).
taxa('BurguerTop', 'Catole', 10.00).

taxa('DoceVida', 'Centro', 4.50).
taxa('DoceVida', 'Prata', 6.50).
taxa('DoceVida', 'Mirante', 9.00).
taxa('DoceVida', 'Catole', 11.50).

taxa('TakoBell', 'Centro', 5.00).
taxa('TakoBell', 'Prata', 7.00).
taxa('TakoBell', 'Mirante', 10.00).
taxa('TakoBell', 'Catole',  12.50).

taxa('MassaCasa', 'Centro', 4.00).
taxa('MassaCasa', 'Prata', 6.00).
taxa('MassaCasa', 'Mirante', 8.50).
taxa('MassaCasa', 'Catole', 10.00).


%  CUPONS

% Representação dos cupons de desconto disponíveis no sistema;
% Cada fato contém o código do cupom, o valor do desconto, a data limite
% de uso e o valor mínimo de compra para que o cupom possa ser aplicado;
% Estrutura: cupom(Codigo, Valor, DataLimite, ValorMinimo);
% Exemplo de consulta: cupom('BEMVINDO', Valor, _, _).

cupom('BEMVINDO', 10.0, '2026-12-31', 0.0).
cupom('FRETE0', 999.0, '2026-12-31', 50.0).
cupom('DESC5', 5.0, '2026-12-31', 30.0).
cupom('VERAO15', 15.0, '2026-08-31', 80.0).
cupom('TAXA50', 50.0, '2026-12-31', 40.0).



%  TIPO DE PAGAMENTO

% Representação das formas de pagamento aceitas e seus fatores de acréscimo;
% Cada átomo de pagamento está associado ao seu fator multiplicador,
% usado no cálculo do total final do pedido;
% Estrutura: tipo_pagamento(Tipo, Fator);
% Exemplo de consulta: tipo_pagamento(pix, Fator).

tipo_pagamento(pix, 1.0).
tipo_pagamento(credito_vista, 1.03).
tipo_pagamento(debito, 1.01).




% ------------------------- RELACOES ENTRE OS FATOS -------------------------

%  REGRA da_categoria

% Verifica se um restaurante pertence a uma determinada categoria;
% Satisfeita se existir um fato restaurante/2 que unifique com os argumentos.

da_categoria(Nome, Categoria) :-
    restaurante(Nome, Categoria).


%  REGRA cupom_valido

% Verifica se um cupom pode ser aplicado a um pedido;
% Para ser válido: o cupom deve existir, a data atual deve ser anterior
% ou igual à data limite e o valor do pedido deve atingir o valor mínimo.

cupom_valido(Codigo, ValorPedido, DataAtual) :-
    cupom(Codigo, _, DataLimite, ValorMinimo),
    ValorPedido >= ValorMinimo,
    DataAtual @=< DataLimite.


%  REGRA frete_para

% Obtém o valor do frete de um restaurante para um bairro específico;
% Satisfeita se existir um fato taxa/3 que unifique com os argumentos,
% unificando Frete com o valor correspondente.

frete_para(Restaurante, Bairro, Frete) :-
    taxa(Restaurante, Bairro, Frete).