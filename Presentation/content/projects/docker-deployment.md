---
title: "Deploying the API with Docker and NGINX"
date: 2026-09-15
description: "One command builds and starts Laravel, NGINX, and MySQL in Docker"
draft: false
---



## The Three Containers

```
Browser :8000 -> nginx :80 -> php (PHP-FPM) :9000 -> mysql :3306
```

| Service | Role |
|---|---|
| `nginx` | Web server; serves the Laravel `public/` folder and forwards PHP requests |
| `php` | PHP-FPM; runs the Laravel application |
| `mysql` | Database; its data is kept in a named volume |

## Start Everything with One Command

Requirements: Docker Desktop. Windows: run the commands from WSL2.

```bash
cd code
bash setup.sh
```

## What `setup.sh` Does

1. Checks that Docker and Docker Compose are available.
2. Copies `env.example` to `code/.env` so Docker Compose can read the MySQL settings.
3. Builds the images and creates the Laravel project.
4. Kills any other Docker containers running on port 8000
5. Writes the Laravel `.env` file, installs dependencies, and generates the app key.
6. Installs Sanctum and copies my own files from `api-src/`.
7. Starts the three containers and waits until MySQL is healthy and nginx and php are running.
8. Runs the migrations and seeders.
9. Prints the API URL and how to stop the stack.

The script can be run again safely. It stops with an error if any step fails.

## Check That It Works

```bash
docker compose ps
curl -H "Accept: application/json" http://localhost:8000/api/books
```

![Running containers and an API response](/images/docker-deployment.png)

## Stop and Reset

```bash
docker compose down        # stop; the database is kept
docker compose down -v     # stop and DELETE the database
```

## Common Problems

| Symptom | Check |
|---|---|
| Port 8000 already in use | Stop the other service, or change the published port in `docker-compose.yml` |
| Containers do not become healthy | `docker compose logs mysql php nginx` |
| `502 Bad Gateway` | The `php` container is not running; check its logs |
| Start over completely | `docker compose down -v`, delete `code/laravel/`, run `bash setup.sh` |
