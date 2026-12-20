# Docker files for ProcessWire

These files are a base structure for [ProcessWire](https://processwire.com)
projects using [Docker](https://www.docker.com/).

This is a **testing** environment docker configuration tailored for *ProcessWire*. 
If you want to use it in production you must properly check security and other configurations.

## Setup

Place your ProcessWire files (`index.php`, `wire/`, `install.php` and the
`site-*` profiles) inside the `public` directory. You can copy files from an
existing project, download a fresh copy from
[processwire.com](https://processwire.com/download/), or fetch the latest
`dev` branch files straight from
[GitHub](https://github.com/processwire/processwire/tree/dev) with:

```sh
$ task update
```

`task update` replaces the stock ProcessWire files in `public/` and keeps
your installed site (`public/site`) and local `public/.htaccess` untouched.

For starting the project use

```sh
$ docker compose up -d --build
```

A new `Apache` and `MariaDB` instance will start. On first boot the web
container creates `public/.htaccess` from `htaccess.txt` when missing, then
serves `public/` as the document root.

Open `http://127.0.0.1:8080` in your browser (change the port with
`WEB_PORT`) and follow the ProcessWire installer.

## Dev Environment

Create a new `.env` file with the environment configuration.
Use the [env.example.txt](env.example.txt) file as base.

```sh
$ cp env.example.txt .env
```

Use these credentials in the `ProcessWire` installer.

| Variable | Default | Description |
|----------|---------|-------------|
| WEB_PORT | 8080 | Host port for Apache |
| PHP_VERSION | 8.6 | PHP base image version |
| MARIADB_VERSION | 12.3 | MariaDB image version |
| MARIADB_PORT | 3306 | Host port for MariaDB (external tools) |
| MARIADB_DATABASE | pw_db | Database name |
| MARIADB_USER | pw_user | Database user |
| MARIADB_PASSWORD | pw_password | Database password |
| MARIADB_ROOT_PASSWORD | root_password | Database root password |

### Versions

Defaults as of December 2026:

- **PHP 8.6**: latest stable branch (active support until December 2028).
  Supported alternatives: `8.5`, `8.4`.
- **MariaDB 12.3**: latest long-term support release. Alternatives: `11.8`
  (previous LTS), `13.0` (rolling release), `lts` (alias that tracks the
  latest LTS).

To change the PHP version set `PHP_VERSION` in `.env` and rebuild:

```sh
$ docker compose up -d --build
```

> **Upgrading MariaDB with existing data**: if the `db_data` volume contains
> data from an older MariaDB release, dump the database first (`task dump`),
> erase the volume with `docker compose down -v`, start the new version and
> import the dump back (`task restore`). Do not point a much newer image at
> an old data volume.

### Access the database using an external tool

- [Sequel Ace](https://sequel-ace.com/)
- [HeidiSQL](https://www.heidisql.com/)
- [DBeaver](https://dbeaver.io/)

- *host* : `127.0.0.1`
- *port* : the value of `MARIADB_PORT` (default `3306`)

Alternatively, uncomment the `phpmyadmin` service in `docker-compose.yml`
and run `docker compose up -d phpmyadmin` for a web UI at
`http://127.0.0.1:8081`.

### Important

Always **backup** your database sql: erasing the volume with
`docker compose down -v` or pruning Docker volumes deletes all your data.

```sh
$ task dump
```

### Database storage

All database data lives in the `db_data` named Docker volume, so the
corruption issues of the old `docker/database` bind mount (`tc.log`,
orphaned `*.idb` files) no longer apply.

- `docker compose down` keeps the data; `docker compose down -v` **erases**
  the database volume.
- Back up with `task dump` and restore with `task restore -- file.sql`.
- If you still have an old `docker/database` directory from previous
  versions of this repo, it is no longer used and can be removed.

## PHP

For changing *PHP* settings go to [`docker/php/config/local.ini`](docker/php/config/local.ini) and then rebuild
the containers. For installing additional modules change the [`docker/php/Dockerfile`](docker/php/Dockerfile).

- Default timezone *UTC*.
- OPcache is bundled with the base image and tuned in `local.ini`.

## Local host

Once `Docker` is running you can access *ProcessWire* by going to localhost
in your browser. `127.0.0.1:8080`. It is recommended that you edit your `hosts` file
to add a custom domain.

If you want to use another port (default is 8080) set `WEB_PORT` in your `.env` file.

## Docker Commands

- `docker compose up -d --build` : Builds and starts the containers
- `docker compose ps` : Show the running containers
- `docker compose kill <container id>` : Kills a container
- `docker network prune` : Reset the network
- `docker container prune` : Resets the stopped containers

## Taskfile

A [Taskfile](https://taskfile.dev/) is a way of simplifying some tasks.

- `task up` : Will build and start the containers.
- `task down` : Will stop the containers.
- `task restart` : Will stop and then start the containers.
- `task build` : Will build the web image.
- `task logs` : Will follow the container logs.
- `task ps` : Will show the running containers.
- `task shell` : Opens a shell in the web container.
- `task db` : Opens a shell in the database container.
- `task sql` : Opens the MariaDB client.
- `task dump` : Dumps the database into `backups/dump.sql`.
- `task restore -- file.sql` : Restores a dump from `backups/`.
- `task update` : Installs or updates the ProcessWire files in `public/` from the latest [dev branch](https://github.com/processwire/processwire/tree/dev). Keeps `public/site` and `public/.htaccess`.

## Other Resources

- [https://processwire.com/talk/topic/10736-running-a-processwire-site-with-docker/](https://processwire.com/talk/topic/10736-running-a-processwire-site-with-docker/)

- [https://github.com/raleerg/docker-processwire](https://github.com/raleerg/docker-processwire)


Made with <i class="fa fa-heart">&#9829;</i> by <a href="https://ninjas.cl" target="_blank">Ninjas.cl</a>.
