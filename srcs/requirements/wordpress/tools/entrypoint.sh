#!/bin/sh
set -e

: "${MYSQL_DATABASE:?MYSQL_DATABASE not set}"
: "${MYSQL_USER:?MYSQL_USER not set}"
: "${DOMAIN_NAME:?DOMAIN_NAME not set}"

DB_PASS=$(cat /run/secrets/db_password)
ADMIN_PASS=$(cat /run/secrets/wp_admin_password)
USER_PASS=$(cat /run/secrets/wp_user_password)

echo "[wordpress] Waiting for MariaDB..."

until mariadb -h mariadb -u"$MYSQL_USER" -p"$DB_PASS" "$MYSQL_DATABASE" -e "SELECT 1;" >/dev/null 2>&1
do
	sleep 2
done

echo "[wordpress] MariaDB ready."

cd /var/www/html

if [ ! -f wp-settings.php ]; then
	echo "[wordpress] Downloading WordPress..."
	wp core download --allow-root
fi

if [ ! -f wp-config.php ]; then
	echo "[wordpress] Creating config..."
	wp config create --allow-root \
		--dbname="$MYSQL_DATABASE" \
		--dbuser="$MYSQL_USER" \
		--dbpass="$DB_PASS" \
		--dbhost="mariadb:3306"
fi

if ! wp core is-installed --allow-root; then

	echo "[wordpress] Installing WordPress..."

	wp core install --allow-root \
		--url="https://${DOMAIN_NAME}" \
		--title="$WP_TITLE" \
		--admin_user="$WP_ADMIN_USER" \
		--admin_password="$ADMIN_PASS" \
		--admin_email="$WP_ADMIN_EMAIL"

	wp user create --allow-root \
		"$WP_USER" "$WP_USER_EMAIL" \
		--user_pass="$USER_PASS"
fi

echo "[wordpress] Starting PHP-FPM..."
exec "$@"
