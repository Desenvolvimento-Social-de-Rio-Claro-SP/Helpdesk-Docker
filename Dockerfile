FROM php:7.4-fpm
 
# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    zip \
    unzip \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*
 
# Install PHP extensions
RUN docker-php-ext-install \
    pdo \
    pdo_mysql \
    mbstring \
    exif \
    pcntl \
    bcmath \
    gd \
    zip
 
# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
 
# Set working directory
RUN git config --global --add safe.directory /var/www/html

ENV COMPOSER_AUDIT_ABANDONED=ignore
ENV COMPOSER_NO_AUDIT=1

WORKDIR /var/www/html
 
# Copy application files
COPY . .
 
RUN composer config audit.block-insecure false
RUN composer config --no-plugins allow-plugins.kylekatarnls/update-helper true


# Install PHP dependencies
RUN composer install --no-interaction --prefer-dist --optimize-autoloader --ignore-platform-reqs
 
# Set permissions
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache \
    && chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache
 
EXPOSE 9000
 
CMD ["php-fpm"]

