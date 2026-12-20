#!/bin/sh
# Container start-up preparation for ProcessWire, then exec the image CMD
# (apache2-foreground). Runs after volumes are mounted.
set -e

webroot=/var/www/html

# ProcessWire ships its Apache directives as htaccess.txt; the installer
# requires them in a real .htaccess file. The bind mount from
# docker-compose.yml shadows anything baked into the image, so (re)create
# it on the mounted directory when missing.
if [ -f "$webroot/htaccess.txt" ] && [ ! -f "$webroot/.htaccess" ]; then
    cp "$webroot/htaccess.txt" "$webroot/.htaccess"
    echo "[entrypoint] created .htaccess from htaccess.txt"
fi

# The ProcessWire installer and runtime need to write to the webroot and to
# /site (creating it, site/config.php and the assets directories). On Linux
# hosts a bind mount can leave these owned by root; on macOS Docker Desktop
# ownership is handled by the file-sharing layer, so failure is harmless.
chown -R www-data:www-data "$webroot/site" 2>/dev/null || true
chown www-data:www-data "$webroot" "$webroot/.htaccess" 2>/dev/null || true

# Default to Apache in the foreground when no command was supplied
if [ "$#" -eq 0 ]; then
    set -- apache2-foreground
fi

exec "$@"
