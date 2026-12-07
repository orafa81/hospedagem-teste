FROM php:8.4-apache

# Instalar dependências do sistema
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libzip-dev \
    libonig-dev \
    libpq-dev \
    && docker-php-ext-install \
    pdo_pgsql \
    pdo_mysql \
    mbstring \
    zip \
    bcmath \
    && rm -rf /var/lib/apt/lists/*

# Instalar Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Definir diretório de trabalho
WORKDIR /var/www/html

# Copiar arquivos do projeto
COPY . .

# Instalar dependências do Laravel
RUN composer install --no-dev \
    --optimize-autoloader \
    --no-interaction

# Habilitar mod_rewrite
RUN a2enmod rewrite

# Configurar diretório público do Laravel
RUN sed -i 's|/var/www/html|/var/www/html/public|g' \
    /etc/apache2/sites-available/000-default.conf

RUN printf '<Directory /var/www/html/public>\n\
    AllowOverride All\n\
    Require all granted\n\
    </Directory>\n' \
    > /etc/apache2/conf-available/laravel.conf \
    && a2enconf laravel

# Configurar permissões
RUN chown -R www-data:www-data storage bootstrap/cache

# Expor porta HTTP
EXPOSE 80

# Iniciar servidor Apache
CMD ["apache2-foreground"]