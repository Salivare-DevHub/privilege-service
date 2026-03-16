#!/bin/bash
set -e

# Ждем, пока база данных станет доступна
echo "Waiting for database at $DB_HOST:$DB_PORT..."
while ! nc -z $DB_HOST $DB_PORT; do
  sleep 0.5
done
echo "Database is up!"

# Запускаем миграции goose
# Предполагаем, что файлы миграций лежат в папке ./migrations
if [ -d "$ES_WORKDIR/migrations" ]; then
    echo "Running migrations..."
    goose -dir "$ES_WORKDIR/migrations" \
          postgres "postgres://$DB_USER:$DB_PASS@$DB_HOST:$DB_PORT/$DB_NAME?sslmode=$DB_SSLMode" \
          up
else
    echo "Migrations directory not found, skipping..."
fi

# Выполняем команду, переданную в Dockerfile (tail -f /dev/null)
exec "$@"