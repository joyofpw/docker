# AGENTS.md

Guidance for AI coding agents working in this repository. For work inside
the ProcessWire installation, also read `public/AGENTS.md`.

## What this repo is

A Docker-based **testing** environment for
[ProcessWire](https://processwire.com): Apache + PHP (image built from
`docker/php/`) and MariaDB (official image), orchestrated by
`docker-compose.yml`. It is not a production setup.

## Layout

| Path | Purpose |
|------|---------|
| `docker-compose.yml` | The stack: `web` (PHP 8.6 + Apache) and `db` (MariaDB 12.3) |
| `docker/php/` | Image build: `Dockerfile`, `config/local.ini`, `config/apache-processwire.conf`, `config/entrypoint.sh` |
| `public/` | ProcessWire docroot, bind-mounted to `/var/www/html` |
| `Taskfile.yml` | Task runner: `up`, `down`, `update`, `dump`, `restore`, ... |
| `env.example.txt` | Template for the local `.env` (ports, credentials, versions) |

Runtime-only, never committed: `.env`, `public/site/`, `public/.htaccess`
(created by the installer/entrypoint), `backups/`, `.task/`.

## Working rules

- Rebuild the web image after changing anything under `docker/php/`:
  `docker compose up -d --build`. PHP and Apache settings are baked in.
- `task update` syncs ProcessWire core files from the GitHub `dev` branch.
  It must preserve `public/site/` and `public/.htaccess`.
- Database data lives in the `db_data` named volume: `docker compose down`
  keeps it, `docker compose down -v` erases it.
- Do not modify ProcessWire core or modules without explicit user
  permission (see `public/AGENTS.md`).

## Verifying changes

After touching the stack, verify before reporting done (port is
`WEB_PORT`, default 8080):

```sh
docker compose ps                                              # db healthy, web up
curl -s http://127.0.0.1:8080/ | head                          # installer or site HTML
curl -s http://127.0.0.1:8080/no-such-url                      # ProcessWire 404 => .htaccess routing works
docker compose exec web php -v                                 # expected PHP version
docker compose exec web php -m | grep -E 'gd|intl|mbstring|mysqli|pdo_mysql|zip|exif'
```

## Commit messages — Conventional Commits (required)

Every commit message MUST follow the
[Conventional Commits](https://www.conventionalcommits.org) format:

```
<type>(<scope>): <description>

[optional body]
[optional footer(s)]
```

- **Types**: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`,
  `build`, `ci`, `chore`, `revert`.
- **Scope**: optional, lowercase — e.g. `compose`, `docker`, `taskfile`,
  `readme`, `env`, `public`.
- **Description**: imperative mood ("add", not "added"), lowercase, no
  trailing period, at most 72 characters.
- **Breaking change**: append `!` after type/scope (e.g.
  `feat(compose)!:`) or add a `BREAKING CHANGE: ...` footer.

Examples for this repo:

```
build(compose): switch mariadb data to named volume
fix(dockerfile): mount public/ as the apache docroot
feat(taskfile): add update task for the processwire dev branch
docs: document the phpmyadmin service
chore: remove obsolete docker/database gitignore rules
```

Commits made before this rule existed are informal; apply the rule to all
new commits.
