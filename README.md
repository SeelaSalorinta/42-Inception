*This project has been created as part of the 42 curriculum by ssalorin.*

# Inception

## Description

This project is about learning system administration with Docker.

The goal is to build a small infrastructure where different services run in separate containers but still work together.

In this project I use:
- NGINX (web server with HTTPS)
- WordPress (with php-fpm)
- MariaDB (database)

All services are connected with a Docker network and use volumes to store data.

---

## Setup before running

Before starting the project, some setup is required:

### 1. Create the .env file

Create a .env file inside the srcs/ folder and add all required environment variables.

Example:
```bash
DOMAIN_NAME=<your_domain_name>

MYSQL_DATABASE=wordpress
MYSQL_USER=wpuser

WP_TITLE=Inception
WP_ADMIN_USER=changeme
WP_ADMIN_EMAIL=changeme@example.com

WP_USER=changeme2
WP_USER_EMAIL=changeme2@example.com
```
---

### 2. Create data folders

Create the folders used for persistent data:
```bash
mkdir -p ~/data/mariadb
mkdir -p ~/data/wordpress
```
These folders will store:
- database data
- WordPress files

---

### 3. Configure domain name

Edit the hosts file:
```bash
sudo vim /etc/hosts
```
Add your domain pointing to localhost:
```bash
127.0.0.1 <your_domain_name>
```

This allows you to access the website using your domain name.

---

### 4. Create secrets

Create a `secrets/` folder at the root of the project.

```bash
mkdir secrets
```

Inside it, create the following files:

db_password.txt  
db_root_password.txt  
wp_admin_password.txt  
wp_user_password.txt  

Example of creation:
```bash
echo "mypassword" > secrets/db_password.txt
```
Each file should contain only the password (no extra spaces or lines).

These files are not included in the repository for security reasons, so they must be created manually before running the project.


## Instructions

### Start the project
```bash
make up
```

Builds everything if needed and runs all services in the background.

### Stop the project
```bash
make down
```

Stops all containers and removes them (data is kept).

### Clean project
```bash
make clean
```

Removes unused containers, images, networks and build cache.

### Remove everything
```bash
make fclean
```

Removes containers, images and volumes created by the project.

### Check containers
```bash
make ps
```

Shows which containers are running and their status.

### See logs
```bash
make logs
```

Shows logs from containers in real time.

---

## How it works

- NGINX (web server) is the only public entry point on port 443 (HTTPS).
- NGINX handles HTTPS and forwards PHP requests to WordPress (php-fpm).
- WordPress processes PHP and connects to MariaDB for data.
- MariaDB stores the website data.
- Volumes store data and ensure it is not lost across restarts.

---

## Design choices

### Virtual Machines vs Docker
Virtual machines run a full operating system and are heavier and slower.  
Docker containers are lighter, faster and easier to manage.

Docker containers share the host OS kernel, so they do not run a full OS like virtual machines.

---

### Secrets vs Environment Variables
Environment variables are used for general configuration like database name, usernames or domain name. They are easy to use and passed to containers when they start.
However, they are not very secure because they can be visible in logs or when inspecting containers.

Secrets are used for sensitive data like passwords. They are stored separately and accessed inside the container when needed (for example from `/run/secrets/...`).
In this project I use environment variables for configuration and Docker secrets for passwords.

---

### Docker Network vs Host Network
Docker bridge network lets containers communicate safely and isolates them from the host.
Containers can communicate using service names as hostnames.

Host network removes isolation and exposes services directly, which is less secure and not recommended here.

---

### Docker Volumes vs Bind Mounts
Docker volumes are managed by Docker and are the recommended way to store persistent data. They are independent of the container lifecycle and are handled internally by Docker.

Bind mounts map a specific directory from the host machine directly into a container. This gives full control over where the data is stored on the host.

In this project, Docker volumes are used with bind mounts to map data to ~/data on the host. This ensures that application data (e.g. database and WordPress files) persists even if containers are removed or the system is restarted.
