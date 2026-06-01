#!/bin/sh
echo "=== SSL Init ==="

# Ждём пока certbot будет готов
sleep 5

# Проверяем сертификаты
if [ ! -f /etc/letsencrypt/live/api.anmicius.ru/fullchain.pem ]; then
    echo "Getting certificates..."
    certbot certonly --webroot \
        -w /var/www \
        -d api.anmicius.ru \
        -d anmicius.ru \
        -d www.anmicius.ru \
        -d admin.anmicius.ru \
        -d minio.anmicius.ru \
        --email luxidianlux@gmail.com \
        --agree-tos \
        --no-eff-email \
        --non-interactive
fi

# Ждём появления сертификатов (макс 30 попыток)
for i in $(seq 1 30); do
    if [ -f /etc/letsencrypt/live/api.anmicius.ru/fullchain.pem ]; then
        echo "Certificates found! Switching to SSL..."
        cp /etc/nginx/conf.d/nginx-ssl.conf /etc/nginx/conf.d/default.conf
        nginx -s reload
        echo "SSL is active!"
        exit 0
    fi
    echo "Waiting for certs... ($i/30)"
    sleep 2
done

echo "Timeout. Staying on HTTP."
