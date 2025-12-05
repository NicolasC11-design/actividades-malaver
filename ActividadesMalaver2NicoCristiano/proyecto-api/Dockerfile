FROM php:8.4-fpm

RUN apt-get update && apt-get install -y \
    libmagic-dev \
    && docker-php-ext-install fileinfo
