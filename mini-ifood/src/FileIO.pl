% Arquivo responsável pelo carregamento dos dados do sistema (presentes em types.pl), através de predicados;

:- module(fileio, [
    carregar_dados/0,
    restaurantes_da_categoria/2,
    pratos_do_restaurante/4,
    frete_do_restaurante/3,
    dados_do_cupom/4
]).


:- use_module('Types.pl').


% PREDICADO carregar_dados
% Responsável por carregar todos os fatos do sistema a partir de types.pl;
% lê o arquivo e disponibiliza seu conteúdo para consulta por unificação;
% Deve ser chamado uma única vez no início do programa,

carregar_dados :-
    consult('Types.pl').


% PREDICADO restaurantes_da_categoria
% Responsável por consultar todos os restaurantes de uma categoria;
% O Prolog busca na base todos os fatos restaurante/2 que unificam
% com a categoria fornecida e retorna cada Nome encontrado;
% Exemplo de uso: restaurantes_da_categoria('Massas', Nome).

restaurantes_da_categoria(Categoria, Nome) :-
    restaurante(Nome, Categoria).


% PREDICADO pratos_do_restaurante
% Responsável por consultar todos os pratos disponíveis de um restaurante;
% O Prolog busca na base todos os fatos prato/4 que unificam
% com o restaurante fornecido, retornando índice, nome e preço de cada prato;
% Exemplo de uso: pratos_do_restaurante('SushiLom', Indice, NomePrato, Preco).

pratos_do_restaurante(Restaurante, Indice, NomePrato, Preco) :-
    prato(Restaurante, Indice, NomePrato, Preco).


% PREDICADO frete_do_restaurante
% Responsável por consultar o valor do frete de um restaurante para um bairro;
% Há unificação com o valor encontrado no fato taxa/3;
% Exemplo de uso: frete_do_restaurante('SushiLom', 'Centro', Frete).

frete_do_restaurante(Restaurante, Bairro, Frete) :-
    taxa(Restaurante, Bairro, Frete).


% PREDICADO dados_do_cupom
% Responsável por consultar as informações de um cupom pelo seu código;
% Há unificação com cada variável com o campo correspondente do fato cupom/4;
% Exemplo de uso: dados_do_cupom('BEMVINDO', Valor, DataLimite, ValorMinimo).

dados_do_cupom(Codigo, Valor, DataLimite, ValorMinimo) :-
    cupom(Codigo, Valor, DataLimite, ValorMinimo).