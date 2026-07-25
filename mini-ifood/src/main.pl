#!/usr/bin/env swipl
% Ponto de entrada único do sistema.
% Carrega os módulos de dados, regras e interface e inicia o programa.
%
% Forma mais simples de executar todo o sistema em Prolog (equivalente ao
% "cabal run" da versão em Haskell), a partir da pasta mini-ifood/src:
%
%   swipl main.pl
%
% ou, se o arquivo estiver marcado como executável (chmod +x main.pl):
%
%   ./main.pl

:- use_module('FileIO.pl').
:- use_module('UI.pl').

:- initialization(main, main).

main :-
    carregar_dados,
    menu_categorias.
