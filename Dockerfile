# GameHub (Symfony) — demo deployment on Render with a bundled SQLite catalogue
FROM php:8.3-cli

RUN apt-get update && apt-get install -y --no-install-recommends git unzip libicu-dev libzip-dev libsqlite3-dev \
    && docker-php-ext-install intl zip pdo_sqlite opcache \
    && rm -rf /var/lib/apt/lists/*
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

ENV APP_ENV=prod \
    APP_DEBUG=0 \
    COMPOSER_ALLOW_SUPERUSER=1 \
    DATABASE_URL="sqlite:///%kernel.project_dir%/var/data.db" \
    MESSENGER_TRANSPORT_DSN="sync://" \
    MAILER_DSN="null://null" \
    PAYPAL_SANDBOX=1 \
    PAYPAL_CLIENT_ID=not-configured \
    PAYPAL_CLIENT_SECRET=not-configured \
    FLOUCI_APP_SECRET=not-configured \
    FLOUCI_APP_TOKEN=not-configured \
    FLOUCI_BASE_URL=https://developers.flouci.com

WORKDIR /app
COPY . .
RUN [ -f .env ] || echo "APP_ENV=prod" > .env \
    && composer install --no-dev --no-interaction --optimize-autoloader --no-scripts \
    && composer dump-autoload --no-dev --optimize \
    && php bin/console importmap:install \
    && php bin/console asset-map:compile \
    && mkdir -p var && cp gamehub.db var/data.db \
    && php bin/console cache:warmup \
    && chmod -R a+rw var public/uploads

# Render provides $PORT
CMD ["sh", "-c", "php -S 0.0.0.0:${PORT:-8080} -t public"]
