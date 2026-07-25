#!/usr/bin/env bash
# Forma mais simples e rápida de executar o sistema completo em Prolog,
# de qualquer diretório: carrega types.pl, fileio.pl, logic.pl e ui.pl
# (via main.pl) e inicia o Mini-iFood no terminal.
#
# Uso:
#   ./run.sh
#
# Pré-requisito: SWI-Prolog instalado (comando swipl disponível no PATH).

set -e
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR/src"
exec swipl main.pl
