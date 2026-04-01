# Developer Documentation

## 1. Setup from scratch

### Prerequisites

To run this project you need:

- Docker
- Docker Compose
- Make

---

### Configuration files

Create a .env file inside the srcs/ folder.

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

### Secrets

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

---

### Host setup

Create required folders for persistent data:

```bash
mkdir -p /home/<login>/data/mariadb  
mkdir -p /home/<login>/data/wordpress  
```

Configure domain in /etc/hosts:

```bash
sudo vim /etc/hosts  
```

Add:

```bash
127.0.0.1 <your_domain_name>  
```

This maps your domain name to your local machine (localhost).
It allows you to access the website using a domain name instead of typing an IP address.
Nginx uses this domain to correctly serve the website over HTTPS.

---

## 2. Build and launch

Run:

```bash
make up  
```

This command uses Docker Compose to:
- builds Docker images from Dockerfiles
- creates containers using docker-compose.yml
- starts all services in the background

Internally it runs a command similar to:
docker-compose up -d --build

---

## 3. Managing containers and volumes

Start containers:

```bash
make up  
```
Stop containers:

```bash
make down  
```
Remove everything (containers, images, volumes):

```bash
make fclean  
```
Check running containers:

```bash
make ps  
```
View logs:

```bash
make logs  
```

Shows logs from a specific container:
```bash
docker logs <container_name>
```

Opens a shell inside a running container to inspect files or debug:
```bash
docker exec -it <container_name> bash  
```

Lists all Docker volumes:
```bash
docker volume ls
```

Shows where the volume is stored on the host and how it is configured:
```bash
docker volume inspect <volume_name>
```

---

## 4. Data storage and persistence

Project data is stored on the host machine in:

~/data/

Inside this folder:

mariadb/ -> stores database files  
wordpress/ -> stores WordPress website files  

These directories are mapped to containers using Docker volumes.

Persistence is achieved by mapping container data to these host directories.

This means:

- data survives container restart  
- data survives container rebuild  
- data survives system reboot  
- data is not lost when containers are removed  
