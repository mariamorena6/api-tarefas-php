# Etapa 1: instalar dependências
FROM composer:2 AS dependencias

WORKDIR /app

COPY composer.json composer.lock ./
COPY src/ ./src/

RUN composer install --no-dev --optimize-autoloader --no-interaction

# Etapa 2: imagem final da aplicação
FROM php:8.3-apache

# Instalar extensões necessárias para a aplicação
RUN apt-get update && apt-get install -y \
    libonig-dev \
    libsqlite3-dev \
    && docker-php-ext-install pdo_sqlite mbstring \
    && rm -rf /var/lib/apt/lists/*

# Configuração de produção do PHP
RUN cp "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"

# Configurar diretório público do Apache
ENV APACHE_DOCUMENT_ROOT=/var/www/html/public

RUN sed -ri 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' \
    /etc/apache2/sites-available/*.conf \
    /etc/apache2/apache2.conf \
    /etc/apache2/conf-available/*.conf

RUN a2enmod rewrite

RUN printf '%s\n' \
    '<Directory /var/www/html/public>' \
    '    AllowOverride All' \
    '    Require all granted' \
    '    FallbackResource /index.php' \
    '</Directory>' \
    > /etc/apache2/conf-available/api-tarefas.conf \
    && a2enconf api-tarefas

# Configurações de segurança
RUN printf '%s\n' \
    'ServerTokens Prod' \
    'ServerSignature Off' \
    > /etc/apache2/conf-available/security-custom.conf \
    && a2enconf security-custom

WORKDIR /var/www/html

# Copiar arquivos da aplicação e dependências
COPY --from=dependencias /app/vendor ./vendor
COPY src/ ./src/
COPY public/ ./public/

# Criar diretório do banco de dados
RUN mkdir -p data \
    && chown -R www-data:www-data data

# Versão da aplicação
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION

EXPOSE 80

# Verificação de saúde da aplicação
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD ["php", "-r", "exit(file_get_contents('http://127.0.0.1/health') !== false ? 0 : 1);"]


