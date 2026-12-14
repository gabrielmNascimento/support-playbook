#!/bin/sh
# Abre o banco do Dia 1 ja com cabecalhos e modo coluna
cd "$(dirname "$0")"
exec sqlite3 -header -column dia1.db
