FROM php:8.3-cli

RUN apt-get update && apt-get install -y \
    autoconf \
    gcc \
    make \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

COPY ext/ ./ext/
WORKDIR /build/ext

RUN mkdir -p /ext-output

CMD phpize \
 && ./configure --enable-hello \
 && make \
 && cp modules/hello.so /ext-output/hello.so
