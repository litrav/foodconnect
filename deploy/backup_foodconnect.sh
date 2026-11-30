#!/usr/bin/env bash
# FoodConnect - backup e recuperação do banco foodconnect_db
#
#   ./backup_foodconnect.sh completo      dump lógico completo (tabelas, dados, views, procedures, triggers e eventos)
#   ./backup_foodconnect.sh incremental   binlogs gerados desde o último backup de qualquer tipo
#   ./backup_foodconnect.sh diferencial   binlogs gerados desde o último backup completo
#   ./backup_foodconnect.sh restaurar ARQUIVO.sql.gz [BANCO_DESTINO]
#
# Conexão: variáveis MYSQL_HOST, MYSQL_PORT, MYSQL_USER e MYSQL_PWD (senha), ou MYSQL_SOCKET.
# Incremental e diferencial usam o log binário e só existem em MySQL instalado por nós.
# No MySQL HeatWave da Oracle o log binário é gerenciado pela OCI: lá, o completo é
# este dump e o incremental/PITR vêm dos backups automáticos do serviço.
set -euo pipefail
BASE="${BACKUP_DIR:-$HOME/backups_foodconnect}"
DB="${DB_NAME:-foodconnect_db}"
BINLOG_DIR="${BINLOG_DIR:-/var/lib/mysql}"
CONN=()
[ -n "${MYSQL_SOCKET:-}" ] && CONN+=(--socket="$MYSQL_SOCKET") || CONN+=(--host="${MYSQL_HOST:-127.0.0.1}" --port="${MYSQL_PORT:-3306}")
CONN+=(--user="${MYSQL_USER:-root}")
mkdir -p "$BASE"
agora=$(date +%Y%m%d_%H%M%S)

case "${1:-}" in
  completo)
    out="$BASE/completo_$agora.sql.gz"
    mysqldump "${CONN[@]}" --single-transaction --routines --triggers --events \
              --set-gtid-purged=OFF --databases "$DB" | gzip > "$out"
    gzip -t "$out"                       # confere se o arquivo não está corrompido
    sha256sum "$out" > "$out.sha256"
    touch "$BASE/.ultimo_completo" "$BASE/.ultimo_backup"
    echo "OK completo: $out ($(du -h "$out" | cut -f1))" ;;
  incremental|diferencial)
    [ -f "$BASE/.ultimo_completo" ] || { echo "Faça um backup completo antes."; exit 1; }
    ref="$BASE/.ultimo_backup"; [ "$1" = diferencial ] && ref="$BASE/.ultimo_completo"
    mysql "${CONN[@]}" -e "FLUSH BINARY LOGS"   # fecha o binlog atual: ele passa a poder ser copiado
    dest="$BASE/${1}_$agora"; mkdir -p "$dest"
    atual=$(mysql "${CONN[@]}" -N -e "SHOW BINARY LOG STATUS" 2>/dev/null | cut -f1 || mysql "${CONN[@]}" -N -e "SHOW MASTER STATUS" | cut -f1)
    n=0
    for f in $(ls "$BINLOG_DIR"/binlog.[0-9]* 2>/dev/null); do
      [ "$(basename "$f")" = "$atual" ] && continue       # o binlog aberto ainda está sendo escrito
      if [ "$f" -nt "$ref" ]; then cp "$f" "$dest/"; n=$((n+1)); fi
    done
    touch "$BASE/.ultimo_backup"
    echo "OK $1: $n arquivo(s) de binlog em $dest" ;;
  restaurar)
    arq="${2:?informe o arquivo .sql.gz}"; alvo="${3:-}"
    [ -f "$arq.sha256" ] && sha256sum -c "$arq.sha256"
    if [ -n "$alvo" ]; then   # restaura em outro banco (teste de recuperação, sem tocar no original)
      mysql "${CONN[@]}" -e "DROP DATABASE IF EXISTS \`$alvo\`; CREATE DATABASE \`$alvo\`"
      gunzip -c "$arq" | sed -e "s/\`$DB\`/\`$alvo\`/g" | mysql "${CONN[@]}" "$alvo"
    else
      gunzip -c "$arq" | mysql "${CONN[@]}"
    fi
    echo "OK restaurado" ;;
  *) sed -n '2,13p' "$0"; exit 1 ;;
esac
