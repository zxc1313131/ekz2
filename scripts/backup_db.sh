#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="$PROJECT_DIR/backups"
TIMESTAMP="$(date +%Y-%m-%d_%H-%M-%S)"
BACKUP_FILE="$BACKUP_DIR/enterprise_db_$TIMESTAMP.sql"
TMP_FILE="$BACKUP_FILE.tmp"

mkdir -p "$BACKUP_DIR"
cd "$PROJECT_DIR"

if ! docker compose ps --status running --services | grep -qx "db"; then
    echo "Ошибка: сервис db не запущен. Сначала выполните docker compose up -d" >&2
    exit 1
fi

docker compose exec -T db sh -c 'exec mysqldump -uroot -p"$MYSQL_ROOT_PASSWORD" --single-transaction --routines --triggers "$MYSQL_DATABASE"' > "$TMP_FILE"

if [ ! -s "$TMP_FILE" ]; then
    rm -f "$TMP_FILE"
    echo "Ошибка: дамп базы данных оказался пустым" >&2
    exit 1
fi

mv "$TMP_FILE" "$BACKUP_FILE"
find "$BACKUP_DIR" -type f -name "enterprise_db_*.sql" -mtime +14 -delete

echo "Резервная копия сохранена: $BACKUP_FILE"
