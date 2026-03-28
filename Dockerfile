FROM php:8.2-apache

# Dipendenze di sistema utili per Composer/Laravel
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    zip \
    libzip-dev \
    libpng-dev \
    libonig-dev \
  && rm -rf /var/lib/apt/lists/*

# Estensioni PHP comuni per Laravel
RUN docker-php-ext-install pdo pdo_mysql mbstring zip exif pcntl bcmath

# Installa Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Abilita mod_rewrite
RUN a2enmod rewrite

# Imposta la DocumentRoot sulla cartella public di Laravel
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public

RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
  && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}/!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Permetti .htaccess nella DocumentRoot
RUN sed -i 's/AllowOverride None/AllowOverride All/g' /etc/apache2/apache2.conf