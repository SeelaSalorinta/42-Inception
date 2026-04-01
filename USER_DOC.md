# User Documentation

## Services

This project provides a simple website using three services:

- NGINX -> web server (handles HTTPS and incoming requests)
- WordPress -> website (runs with php-fpm and generates content)
- MariaDB -> database (stores website data like users, posts, settings)

All services run in separate containers but are connected through a Docker network and work together.

---

## Start the project

```bash
make up
```

This builds the containers if needed and starts all services in the background.

---

## Stop the project

```bash
make down
```

This stops and removes the containers but keeps all data.

---

## Access the website

Open in browser:

```bash
https://<your_domain_name>
```
---

## The login page for user and admin

```bash
https://<your_domain_name>/wp-login.php
```
Use your login name (user or admin) from srcs/.env and your password (user or admin) from /secrets to login to WordPress site.

---

## Credentials

- General configuration is stored in the .env file (inside srcs/)
- Passwords are stored in the secrets/ folder

To manage credentials:
- edit values in .env
- update password files inside secrets/

Containers will use these values when starting.

---

## Check services are running after make up

```bash
make ps
```

You should see:
- nginx
- wordpress
- mariadb

All containers should have status "Up".

---

## Check logs

```bash
make logs
```

This shows what is happening inside the containers and helps debug if something is not working.
