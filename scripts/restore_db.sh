#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
    echo "Использование: bash scripts/restore_db.sh backups/enterprise_db_YYYY-MM-DD_HH-MM-SS.sql" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_FILE="$1"

case "$BACKUP_FILE" in
    /*) ;;
    *) BACKUP_FILE="$PROJECT_DIR/$BACKUP_FILE" ;;
esac

if [ ! -s "$BACKUP_FILE" ]; then
    echo "Ошибка: файл резервной копии не найден или пуст: $BACKUP_FILE" >&2
    exit 1
fi

cd "$PROJECT_DIR"
docker compose exec -T db sh -c 'exec mysql -uroot -p"$MYSQL_ROOT_PASSWORD" "$MYSQL_DATABASE"' < "$BACKUP_FILE"
echo "База данных восстановлена из файла: $BACKUP_FILE"
