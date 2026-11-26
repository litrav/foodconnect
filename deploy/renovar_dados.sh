#!/usr/bin/env bash
# =====================================================================
# FoodConnect - renova os dados de demonstração (lotes com validade nova)
# Uso (na VM, dentro da pasta foodconnect):  bash deploy/renovar_dados.sh
# Pode rodar quantas vezes quiser; no mesmo dia não duplica nada.
# =====================================================================
set -euo pipefail
cd "$(dirname "$0")/.."

echo ">> Baixando o código novo..."
git pull

DB_HOST=$(grep '^DB_HOST=' backend/.env | cut -d= -f2)
DB_ADMIN=${DB_ADMIN:-admin}
read -rsp "Senha do usuário $DB_ADMIN do HeatWave: " ADMIN_PASS; echo
export MYSQL_PWD="$ADMIN_PASS"

echo ">> Renovando os lotes de demonstração..."
mysql -h "$DB_HOST" -u "$DB_ADMIN" --default-character-set=utf8mb4 -t < db/07_renovar_demo.sql
unset MYSQL_PWD

curl -s http://localhost/api/excedentes | head -c 150; echo
echo "Pronto! Atualize o site no navegador (Ctrl+F5)."
