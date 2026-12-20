# ===========================================================================
# ProcessWire — PHP + Apache image
#
# Built by docker-compose.yml from the repository root. The build context is
# this directory (docker/php), keeping it small and fast; the ProcessWire
# files are bind-mounted over /var/www/html by docker-compose.yml so code
# edits apply live and the /site directory created by the ProcessWire
# installer persists on the host.
#
# To use another PHP version set PHP_VERSION in .env, or:
#     docker compose build --build-arg PHP_VERSION=8.5 web
# ===========================================================================

ARG PHP_VERSION=8.6
FROM php:${PHP_VERSION}-apache

# The base image already bundles: curl, dom, fileinfo, opcache, session,
# xml, ... What ProcessWire still needs:
#   pdo_mysql  database access           gd        image fields / ImageSizer
#   mbstring   multibyte/UTF-8 handling  zip       module installs
#   intl/exif  i18n + image metadata     mysqli   legacy DB connectivity
RUN apt-get update && apt-get install -y --no-install-recommends \
        libfreetype-dev \
        libjpeg-dev \
        libonig-dev \
        libpng-dev \
        libwebp-dev \
        libzip-dev \
        libicu-dev \
        unzip \
    && rm -rf /var/lib/apt/lists/* \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j"$(nproc)" \
        exif \
        gd \
        intl \
        mbstring \
        mysqli \
        pdo_mysql \
        zip

# --- Apache ---------------------------------------------------------------
# ProcessWire's URL routing lives in .htaccess: enable mod_rewrite and allow
# per-directory overrides. The stock image ships with AllowOverride None,
# which would silently disable ProcessWire's rules (every URL except / would
# 404, including /processwire/).
RUN a2enmod rewrite headers expires deflate

COPY config/apache-processwire.conf /etc/apache2/conf-available/processwire.conf
RUN a2enconf processwire

# --- PHP configuration ------------------------------------------------------
COPY config/local.ini /usr/local/etc/php/conf.d/zz-local.ini

# --- Container start-up -----------------------------------------------------
# Creates .htaccess from htaccess.txt if missing and ensures the webroot is
# writable after bind mounts are applied, then execs Apache (the base CMD).
COPY --chmod=755 config/entrypoint.sh /usr/local/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]
# Explicit because CMD is not reliably inherited when overriding ENTRYPOINT
CMD ["apache2-foreground"]

EXPOSE 80
