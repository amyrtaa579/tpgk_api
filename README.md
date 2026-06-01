# 🎓 Anmicius API - Система управления колледжем

Полнофункциональная платформа для управления сайтом образовательного учреждения с админ-панелью, API и хранилищем файлов.

## 📋 Содержание

- [Возможности](#возможности)
- [Требования](#требования)
- [Быстрый старт](#быстрый-старт)
- [CLI утилита](#cli-утилита)
- [Ручная установка](#ручная-установка)
- [Структура проекта](#структура-проекта)
- [API Документация](#api-документация)
- [Управление](#управление)
- [Безопасность](#безопасность)
- [Решение проблем](#решение-проблем)

## Возможности

### 🏫 Публичный API
- Информация о колледже
- Приёмная кампания
- Специальности и факты
- Новости и FAQ
- Галерея изображений
- Документы
- Профориентационный тест

### 🔧 Админ-панель
- Управление контентом (CRUD)
- Загрузка изображений и документов
- Управление пользователями
- Статистика и кэширование
- Защищённый доступ (JWT)

### 🛠 Технические возможности
- Асинхронный FastAPI
- PostgreSQL с миграциями Alembic
- Redis для кэширования
- MinIO (S3-совместимое хранилище)
- Nginx с автоматическим HTTPS
- Docker Compose для развёртывания
- CLI утилита для управления

## Требования

- **Сервер:** Ubuntu 20.04/22.04/24.04 или Debian 11/12
- **Ресурсы:** минимум 2 ГБ RAM, 20 ГБ диска
- **Домен:** с настроенными DNS-записями
- **ПО:** Docker и Docker Compose Plugin

## Быстрый старт

### 1. Установка Docker

```bash
curl -fsSL https://get.docker.com | bash
sudo usermod -aG docker $USER
newgrp docker
```

### 2. Клонирование проекта

```bash
cd /opt
git clone <репозиторий> tpgk_server
cd tpgk_server
```

### 3. Настройка через CLI

```bash
# Сделать CLI исполняемым
chmod +x anmicius-cli.py

# Запустить мастер настройки
./anmicius-cli.py setup
```

Мастер запросит:
- Домен (например, `anmicius.ru`)
- Порты (авто-определение свободных)
- Пароли (генерируются автоматически)

### 4. Запуск

```bash
# Развернуть проект
./anmicius-cli.py deploy

# Проверить статус
./anmicius-cli.py status
```

### 5. Получить SSL сертификаты

```bash
./anmicius-cli.py ssl
# Выбрать пункт 1 - получить сертификаты
# Nginx автоматически переключится на HTTPS
```

### 6. Готово!

- **API:** https://api.ваш-домен.ru
- **Админка:** https://admin.ваш-домен.ru
- **MinIO:** https://minio.ваш-домен.ru
- **MinIO Console:** https://minio.ваш-домен.ru:4443

**Данные для входа:** логин `admin`, пароль указывается при настройке.

## CLI утилита

```bash
# Интерактивный режим
./anmicius-cli.py

# Или прямые команды
./anmicius-cli.py setup      # Мастер настройки
./anmicius-cli.py deploy     # Запустить проект
./anmicius-cli.py status     # Статус сервисов
./anmicius-cli.py logs api   # Логи конкретного сервиса
./anmicius-cli.py restart    # Перезапустить всё
./anmicius-cli.py stop       # Остановить
./anmicius-cli.py reset      # Полная переустановка
./anmicius-cli.py ssl        # Управление SSL
./anmicius-cli.py backup     # Создать бэкап
./anmicius-cli.py restore    # Восстановить из бэкапа
./anmicius-cli.py info       # Информация о проекте
```

### Установка глобально

```bash
ln -sf /opt/tpgk_server/anmicius-cli.py /usr/local/bin/anmicius
# Теперь можно запускать из любой директории
anmicius status
```

## Ручная установка

Если CLI не используется:

### 1. Создать .env файл

```bash
cp .env.example .env
nano .env  # Заполнить все поля
```

Обязательные переменные:
- `POSTGRES_PASSWORD` - пароль базы данных
- `JWT_SECRET_KEY` - сгенерировать: `openssl rand -hex 32`
- `MINIO_ACCESS_KEY` и `MINIO_SECRET_KEY` - ключи MinIO
- `SSL_EMAIL` - email для Let's Encrypt

### 2. Настроить DNS

Все поддомены должны указывать на IP сервера:
- `anmicius.ru`
- `api.anmicius.ru`
- `admin.anmicius.ru`
- `minio.anmicius.ru`
- `www.anmicius.ru`

### 3. Собрать админ-панель

```bash
docker run --rm -v "$(pwd)/admin-panel:/app" -w /app node:20-alpine sh -c "npm install && npm run build"
```

### 4. Создать SSL сертификаты

```bash
mkdir -p nginx/ssl
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout nginx/ssl/privkey.pem \
  -out nginx/ssl/fullchain.pem \
  -subj "/CN=anmicius.ru" \
  -addext "subjectAltName=DNS:anmicius.ru,DNS:www.anmicius.ru,DNS:api.anmicius.ru,DNS:admin.anmicius.ru,DNS:minio.anmicius.ru"
```

### 5. Запустить

```bash
docker compose up -d --build
```

### 6. Получить настоящие сертификаты

```bash
docker compose exec certbot certbot certonly --webroot \
  -w /var/www \
  -d anmicius.ru \
  -d www.anmicius.ru \
  -d api.anmicius.ru \
  -d admin.anmicius.ru \
  -d minio.anmicius.ru \
  --email ваш@email.com \
  --agree-tos \
  --no-eff-email

# Обновить конфиг nginx
cat > nginx/nginx.conf << 'NXEOF'
resolver 127.0.0.11 valid=30s;

server {
    listen 80;
    server_name anmicius.ru www.anmicius.ru api.anmicius.ru admin.anmicius.ru minio.anmicius.ru;
    location /.well-known/acme-challenge/ { root /var/www; }
    location / { return 301 https://$host$request_uri; }
}

server {
    listen 443 ssl http2;
    server_name api.anmicius.ru;
    ssl_certificate /etc/letsencrypt/live/anmicius.ru/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/anmicius.ru/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    add_header Strict-Transport-Security "max-age=31536000" always;
    location / { proxy_pass http://anmicius-api:8000; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }
}

server {
    listen 443 ssl http2;
    server_name admin.anmicius.ru;
    ssl_certificate /etc/letsencrypt/live/anmicius.ru/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/anmicius.ru/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    add_header Strict-Transport-Security "max-age=31536000" always;
    root /admin-panel/dist;
    index index.html;
    location / { try_files $uri $uri/ /index.html; }
    location /api/ { proxy_pass http://anmicius-api:8000; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }
}

server {
    listen 443 ssl http2;
    server_name minio.anmicius.ru;
    ssl_certificate /etc/letsencrypt/live/anmicius.ru/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/anmicius.ru/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    client_max_body_size 100m;
    location / { proxy_pass http://anmicius-minio:9000; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }
}

server {
    listen 4443 ssl http2;
    server_name minio.anmicius.ru;
    ssl_certificate /etc/letsencrypt/live/anmicius.ru/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/anmicius.ru/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    location / { proxy_pass http://anmicius-minio:9001; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }
}
NXEOF

docker compose restart nginx
```

## Структура проекта

```
/opt/tpgk_server/
├── anmicius-cli.py          # CLI утилита управления
├── docker-compose.yml       # Конфигурация Docker
├── Dockerfile               # Сборка API образа
├── .env                     # Переменные окружения
├── init-admin.py            # Скрипт создания админа
├── app/                     # FastAPI приложение
│   ├── main.py              # Точка входа
│   ├── core/                # Конфигурация, JWT, исключения
│   ├── domain/              # Модели и репозитории
│   ├── application/         # Бизнес-логика
│   ├── infrastructure/      # База данных, кэш, MinIO
│   └── presentation/        # API роуты и схемы
├── admin-panel/             # React админ-панель
│   ├── src/                 # Исходный код
│   └── dist/                # Собранные файлы
├── nginx/                   # Конфигурация Nginx
│   ├── nginx.conf           # Основной конфиг
│   └── ssl/                 # Самоподписанные сертификаты
├── alembic/                 # Миграции базы данных
│   └── versions/            # Файлы миграций
├── scripts/                 # Вспомогательные скрипты
└── tests/                   # Тесты
```

## API Документация

- **Swagger UI:** https://api.ваш-домен.ru/docs
- **ReDoc:** https://api.ваш-домен.ru/redoc
- **Health Check:** https://api.ваш-домен.ru/health

### Основные эндпоинты

```bash
# Публичные
GET  /api/v1/about              # Информация о колледже
GET  /api/v1/admission          # Приёмная кампания
GET  /api/v1/specialties        # Специальности
GET  /api/v1/news               # Новости
GET  /api/v1/faq                # Вопросы и ответы
GET  /api/v1/documents          # Документы
GET  /api/v1/images             # Галерея
GET  /api/v1/test/questions     # Вопросы теста
POST /api/v1/test/results       # Отправить результаты

# Аутентификация
POST /api/v1/auth/register      # Регистрация
POST /api/v1/auth/login         # Вход
POST /api/v1/auth/refresh       # Обновить токен
GET  /api/v1/auth/me            # Информация о себе
POST /api/v1/auth/logout        # Выход

# Администрирование (требуется авторизация)
GET    /api/v1/admin/users      # Список пользователей
POST   /api/v1/admin/specialties # Создать специальность
PUT    /api/v1/admin/specialties/1 # Обновить
DELETE /api/v1/admin/specialties/1 # Удалить
# ... и другие CRUD операции
```

## Управление

### Сервисы

```bash
# Просмотр состояния
docker compose ps

# Логи
docker compose logs -f api
docker compose logs -f nginx
docker compose logs -f postgres

# Перезапуск
docker compose restart api
docker compose restart nginx

# Остановка
docker compose down

# Полная переустановка
docker compose down -v
docker compose up -d --build
```

### База данных

```bash
# Подключиться к PostgreSQL
docker compose exec postgres psql -U anmicius -d anmicius_db

# Применить миграции
docker compose exec api alembic upgrade head

# Создать новую миграцию
docker compose exec api alembic revision --autogenerate -m "Описание"

# Создать админа
docker compose exec api python scripts/create_superuser.py
```

### SSL сертификаты

```bash
# Проверить статус
docker compose exec certbot certbot certificates

# Обновить вручную
docker compose exec certbot certbot renew

# Авто-обновление настроено (каждые 12 часов)
```

## Безопасность

### Рекомендации

1. **Смените пароль админа** после первого входа
2. **Закройте ненужные порты** в файрволе:
   ```bash
   ufw allow 80/tcp
   ufw allow 443/tcp
   ufw allow 4443/tcp
   ufw enable
   ```
3. **Используйте сложные пароли** для БД и MinIO
4. **Регулярно обновляйте** систему и контейнеры
5. **Делайте бэкапы** базы данных

### Бэкап и восстановление

```bash
# Создать бэкап
./anmicius-cli.py backup

# Или вручную
docker compose exec -T postgres pg_dump -U anmicius anmicius_db > backup.sql

# Восстановить
./anmicius-cli.py restore
# или
docker compose exec -T postgres psql -U anmicius anmicius_db < backup.sql
```

## Решение проблем

### Порты заняты

```bash
# Проверить что слушает порты
ss -tlnp | grep -E "80|443|5432|6379|9000"

# Найти свободные
./anmicius-cli.py ports

# При setup CLI предложит альтернативные порты
```

### Сертификаты не выпускаются

```bash
# Проверить DNS
nslookup api.ваш-домен.ru

# Проверить лимиты Let's Encrypt
docker compose exec certbot certbot certificates

# Использовать самоподписанные (уже настроены в nginx/ssl/)
```

### База данных не подключается

```bash
# Проверить пароль
grep POSTGRES_PASSWORD .env
grep POSTGRES_PASSWORD docker-compose.yml
# Пароли должны совпадать!

# Сбросить базу
docker compose down -v
docker compose up -d --build
```

### Nginx 502 Bad Gateway

```bash
# Проверить статус API
docker compose ps api
docker compose logs api --tail 20

# Перезапустить
docker compose restart api
docker compose restart nginx
```

### Ошибка "relation does not exist"

```bash
# Применить миграции
docker compose exec api alembic upgrade head

# Если миграций нет - создать
docker compose run --rm api alembic revision --autogenerate -m "Init"
docker compose exec api alembic upgrade head
```

## Обновление

```bash
cd /opt/tpgk_server
git pull  # или скопировать новые файлы

# Пересобрать и запустить
docker compose up -d --build

# Миграции применятся автоматически
```

## Мониторинг

```bash
# Health check
curl https://api.ваш-домен.ru/health

# Использование ресурсов
docker stats

# Логи ошибок
docker compose logs api | grep ERROR
docker compose logs postgres | grep ERROR
docker compose logs nginx | grep error
```

## Технологический стек

- **Backend:** Python 3.11, FastAPI, SQLAlchemy, Alembic
- **База данных:** PostgreSQL 15
- **Кэш:** Redis 7
- **Хранилище:** MinIO (S3-совместимое)
- **Фронтенд:** React + TypeScript + Vite
- **Веб-сервер:** Nginx (reverse proxy + SSL)
- **Контейнеризация:** Docker + Docker Compose
- **CI/CD:** Автоматические миграции и деплой

## Лицензия

MIT License

## Поддержка

Email: luxidianlux@gmail.com

---

**Версия:** 3.0.0 | **Последнее обновление:** 01.06.2026
EOF

echo "✅ README.md создан! $(wc -l < README.md) строк"
