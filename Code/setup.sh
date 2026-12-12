#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

ENV_EXAMPLE_FILE="$PROJECT_DIR/env.example"
HOST_ENV_FILE="$PROJECT_DIR/api-src/.env"

# Load non-secret demo MYSQL_* values from env.example if present
if [ -f "$ENV_EXAMPLE_FILE" ]; then
  set -a
  # shellcheck disable=SC1090
  source "$ENV_EXAMPLE_FILE"
  set +a
fi

MYSQL_DATABASE="${MYSQL_DATABASE:-library_db}"
MYSQL_USER="${MYSQL_USER:-ase230}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-ase230pass}"
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-rootpass}"
DB_HOST="${DB_HOST:-mysql}"
DB_PORT="${DB_PORT:-3306}"

DEMO_EMAIL="${DEMO_EMAIL:-demo@example.com}"
DEMO_PASSWORD="${DEMO_PASSWORD:-password123}"
DEMO_NAME="${DEMO_NAME:-Demo User}"

set_env_var() {
  local file="$1"
  local key="$2"
  local val="$3"
  local escaped
  escaped="$(printf '%s' "$val" | sed 's/[&/\]/\\&/g')"

  if grep -qE "^${key}=" "$file" 2>/dev/null; then
    sed -i "s/^${key}=.*/${key}=${escaped}/" "$file"
  else
    printf '%s=%s\n' "$key" "$val" >> "$file"
  fi
}

echo "Creating/updating api-src/.env..."
mkdir -p "$PROJECT_DIR/api-src"
if [ ! -f "$HOST_ENV_FILE" ]; then
  cat > "$HOST_ENV_FILE" <<'EOF'
APP_NAME=Laravel
APP_ENV=local
APP_KEY=
APP_DEBUG=true
APP_URL=http://localhost:8000

LOG_CHANNEL=stack
LOG_LEVEL=debug

DB_CONNECTION=mysql
DB_HOST=mysql
DB_PORT=3306
DB_DATABASE=library_db
DB_USERNAME=ase230
DB_PASSWORD=ase230pass

SESSION_DRIVER=database
CACHE_STORE=database
QUEUE_CONNECTION=database
EOF
fi

set_env_var "$HOST_ENV_FILE" "DB_CONNECTION" "mysql"
set_env_var "$HOST_ENV_FILE" "DB_HOST" "$DB_HOST"
set_env_var "$HOST_ENV_FILE" "DB_PORT" "$DB_PORT"
set_env_var "$HOST_ENV_FILE" "DB_DATABASE" "$MYSQL_DATABASE"
set_env_var "$HOST_ENV_FILE" "DB_USERNAME" "$MYSQL_USER"
set_env_var "$HOST_ENV_FILE" "DB_PASSWORD" "$MYSQL_PASSWORD"

echo "Freeing port 8000 if any container is using it..."
PORT_8000_CONTAINERS="$(sudo docker ps -q --filter "publish=8000")"
if [ -n "$PORT_8000_CONTAINERS" ]; then
  echo "Stopping/removing containers on port 8000: $PORT_8000_CONTAINERS"
  sudo docker rm -f $PORT_8000_CONTAINERS >/dev/null
fi

echo "Starting Docker stack in $PROJECT_DIR..."
MYSQL_ROOT_PASSWORD="$MYSQL_ROOT_PASSWORD" \
MYSQL_DATABASE="$MYSQL_DATABASE" \
MYSQL_USER="$MYSQL_USER" \
MYSQL_PASSWORD="$MYSQL_PASSWORD" \
sudo docker compose up -d --build

echo "Waiting for MySQL..."
retries=30
until sudo docker compose exec -T mysql sh -c 'mysqladmin ping -h 127.0.0.1 -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" --silent || mysqladmin ping -h 127.0.0.1 -uroot -p"$MYSQL_ROOT_PASSWORD" --silent' >/dev/null 2>&1; do
  retries=$((retries - 1))
  if [ "$retries" -le 0 ]; then
    echo "MySQL did not become ready in time." >&2
    sudo docker compose logs mysql >&2 || true
    exit 1
  fi
  sleep 2
done

echo "Preparing Laravel environment..."
sudo docker compose exec -T php sh -c '
set -e
mkdir -p \
  storage/app/public \
  storage/framework/cache/data \
  storage/framework/sessions \
  storage/framework/testing \
  storage/framework/views \
  storage/logs
chmod -R 775 storage 2>/dev/null || true

if [ ! -f .env ] && [ -f .env.example ]; then
  cp .env.example .env
fi

if [ ! -f vendor/autoload.php ]; then
  composer install --no-interaction --prefer-dist --optimize-autoloader
fi

if ! grep -qE "^APP_KEY=base64:.+" .env 2>/dev/null; then
  php artisan key:generate --force
fi
php artisan migrate --force
php artisan optimize:clear
'

echo "Seeding demo user ($DEMO_EMAIL)..."
sudo docker compose exec -T php sh -c "
DEMO_EMAIL='$DEMO_EMAIL' DEMO_PASSWORD='$DEMO_PASSWORD' DEMO_NAME='$DEMO_NAME' php artisan tinker --execute='
\App\Models\User::updateOrCreate(
    [\"email\" => getenv(\"DEMO_EMAIL\")],
    [
        \"name\" => getenv(\"DEMO_NAME\"),
        \"password\" => \Illuminate\Support\Facades\Hash::make(getenv(\"DEMO_PASSWORD\")),
    ]
);
'
"

echo "Setup Complete!"
echo "-------------------------------"
echo "Base URL:    http://localhost:8000/api"
echo "Webpage:  http://localhost:8000/test_client.html"
echo "Demo account:    $DEMO_EMAIL / $DEMO_PASSWORD"
