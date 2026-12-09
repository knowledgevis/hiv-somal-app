#!/bin/sh
set -eu

mongo_container=$(docker ps \
    --filter "label=com.docker.compose.project=$COMPOSE_PROJECT_NAME" \
    --filter 'label=com.docker.compose.service=mongodb' \
    --filter 'status=running' \
    --format '{{.ID}}')

if [ -z "$mongo_container" ]; then
    printf '%s\n' 'MongoDB container is not running.' >&2
    exit 1
fi

docker exec -i --env GIRDER_MONGO_URI --env MONGO_BACKUP_COUNT \
    "$mongo_container" sh -s <<'BACKUP_SCRIPT'
set -eu

case "$MONGO_BACKUP_COUNT" in
    ''|*[!0-9]*)
        printf '%s\n' 'MONGO_BACKUP_COUNT must be a non-negative integer.' >&2
        exit 1
        ;;
esac

backup_name="hiv_somal_mongo_backup_$(date -u +%Y%m%dT%H%M%SZ).archive.gz"
temp_file="/tmp/$backup_name"
backup_file="/mongo_backups/$backup_name"
partial_file="$backup_file.partial"

trap 'rm -f -- "$temp_file" "$partial_file"' EXIT
trap 'exit 1' HUP INT TERM

mongodump --uri="$GIRDER_MONGO_URI" --archive="$temp_file" --gzip
cp -- "$temp_file" "$partial_file"
mv -- "$partial_file" "$backup_file"
rm -- "$temp_file"

for candidate in /mongo_backups/hiv_somal_mongo_backup_*.archive.gz; do
    if [ -f "$candidate" ]; then
        printf '%s\n' "$candidate"
    fi
done | LC_ALL=C sort -r | (
    backup_count=0
    while IFS= read -r candidate; do
        backup_count=$((backup_count + 1))
        if [ "$backup_count" -gt "$MONGO_BACKUP_COUNT" ]; then
            rm -- "$candidate" || exit 1
        fi
    done
)

printf 'MongoDB backup completed: %s (retention: %s)\n' "$backup_name" "$MONGO_BACKUP_COUNT"
BACKUP_SCRIPT