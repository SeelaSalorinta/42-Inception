#!/bin/bash
set -e

: "${MYSQL_DATABASE:?MYSQL_DATABASE not set}"
: "${MYSQL_USER:?MYSQL_USER not set}"

DATA_DIR="/var/lib/mysql"
SOCKET="/run/mysqld/mysqld.sock"

DB_PASS=$(cat /run/secrets/db_password)
ROOT_PASS=$(cat /run/secrets/db_root_password)

mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld
chown -R mysql:mysql "$DATA_DIR"

if [ ! -d "$DATA_DIR/mysql" ]; then

	echo "[mariadb] Initializing database..."

	mariadb-install-db --user=mysql --datadir="$DATA_DIR" >/dev/null

	mysqld --user=mysql --datadir="$DATA_DIR" --skip-networking --socket="$SOCKET" &
	pid="$!"

	until mariadb --protocol=socket --socket="$SOCKET" -u root -e "SELECT 1;" >/dev/null 2>&1
	do
		sleep 1
	done

	mariadb --protocol=socket --socket="$SOCKET" -u root <<-SQL
		ALTER USER 'root'@'localhost' IDENTIFIED BY '${ROOT_PASS}';
		CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\`;
		CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASS}';
		GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';
		FLUSH PRIVILEGES;
SQL

	mariadb-admin --protocol=socket --socket="$SOCKET" -u root -p"${ROOT_PASS}" shutdown
	wait "$pid"

else
	echo "[mariadb] Existing database detected."
fi

echo "[mariadb] Starting MariaDB..."
exec "$@" --user=mysql --bind-address=0.0.0.0
