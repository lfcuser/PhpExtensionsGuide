FROM php:8.3-fpm

COPY php/index.php /app/index.php

RUN echo "extension=/custom-ext/hello.so" \
    > /usr/local/etc/php/conf.d/99-hello.ini

WORKDIR /app
