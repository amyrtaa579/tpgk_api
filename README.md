# 🎓 Anmicius API — Система управления колледжем

Полнофункциональная платформа для управления сайтом образовательного учреждения.

## 📋 Содержание

- [Быстрый старт](#быстрый-старт)
- [CLI утилита](#cli-утилита)
- [Ручная установка](#ручная-установка)
- [API Документация](#api-документация)
- [Управление](#управление)
- [Безопасность](#безопасность)
- [Решение проблем](#решение-проблем)

## Быстрый старт

### 1. Установка Docker

```bash
curl -fsSL https://get.docker.com | bash
sudo usermod -aG docker $USER
newgrp docker
```

### 2. Клонирование и настройка

```bash
git clone https://github.com/LUXDIAN/anmicius-api.git /opt/tpgk_api
cd /opt/tpgk_api
chmod +x anmicius-cli.py
```

### 3. Настройка через CLI

```bash
./anmicius-cli.py setup
```

Мастер запросит:
- **Домен** (например, `anmicius.ru`)
- **Порты** — CLI проверит какие порты свободны и предложит альтернативы, если стандартные заняты
- **Пароль администратора** — можно оставить сгенерированный

### 4. Запуск

```bash
./anmicius-cli.py deploy
./anmicius-cli.py status
```

### 5. SSL сертификаты

```bash
# После того как DNS настроен на сервер:
./anmicius-cli.py ssl
# Выбрать пункт 1 — получить сертификаты
# Nginx автоматически переключится на HTTPS
```

### 6. Готово!

- **API:** https://api.ваш-домен.ru
- **Админка:** https://admin.ваш-домен.ru  
- **MinIO:** https://minio.ваш-домен.ru
- **MinIO Console:** https://minio.ваш-домен.ru:4443

**Логин:** `admin` | **Пароль:** указан при настройке

## CLI утилита

```bash
./anmicius-cli.py              # Интерактивный режим
./anmicius-cli.py setup        # Мастер настройки
./anmicius-cli.py deploy       # Запустить проект
./anmicius-cli.py status       # Статус сервисов и портов
./anmicius-cli.py logs api     # Логи конкретного сервиса
./anmicius-cli.py restart      # Перезапустить всё
./anmicius-cli.py stop         # Остановить
./anmicius-cli.py reset        # Полная переустановка
./anmicius-cli.py ssl          # Управление SSL
./anmicius-cli.py backup       # Создать бэкап
./anmicius-cli.py restore      # Восстановить из бэкапа
./anmicius-cli.py info         # Информация о проекте
```

## Ручная установка

### 1. Настройка .env

```bash
cp .env.example .env
nano .env  # Заполнить все поля
```

Обязательные переменные:
- `POSTGRES_PASSWORD` — пароль базы данных
- `JWT_SECRET_KEY` — сгенерировать: `openssl rand -hex 32`
- `MINIO_ACCESS_KEY`, `MINIO_SECRET_KEY` — ключи MinIO
- `SSL_EMAIL` — email для Let's Encrypt

### 2. DNS

Поддомены должны указывать на IP сервера:
- `anmicius.ru`, `api.anmicius.ru`, `admin.anmicius.ru`, `minio.anmicius.ru`

### 3. Сборка админки

```bash
docker run --rm -v "$(pwd)/admin-panel:/app" -w /app node:20-alpine \
  sh -c "npm install && npm run build"
```

### 4. SSL сертификаты

```bash
# Создать самоподписанные
mkdir -p nginx/ssl
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout nginx/ssl/privkey.pem \
  -out nginx/ssl/fullchain.pem \
  -subj "/CN=anmicius.ru" \
  -addext "subjectAltName=DNS:anmicius.ru,DNS:www.anmicius.ru,DNS:api.anmicius.ru,DNS:admin.anmicius.ru,DNS:minio.anmicius.ru"
```

### 5. Запуск

```bash
docker compose up -d --build
```

### 6. Настоящие сертификаты

```bash
# Получить
docker compose exec certbot certbot certonly --webroot -w /var/www \
  -d anmicius.ru -d www.anmicius.ru -d api.anmicius.ru \
  -d admin.anmicius.ru -d minio.anmicius.ru \
  --email ваш@email.com --agree-tos --no-eff-email

# Обновить конфиг nginx (заменить пути на /etc/letsencrypt/live/anmicius.ru/)
# И перезапустить
docker compose restart nginx
```

## API Документация

- **Swagger UI:** https://api.ваш-домен.ru/docs
- **Health Check:** https://api.ваш-домен.ru/health

### Основные эндпоинты

```bash
# Публичные
GET  /api/v1/about              # О колледже
GET  /api/v1/admission          # Приёмная кампания
GET  /api/v1/specialties        # Специальности
GET  /api/v1/news               # Новости
GET  /api/v1/faq                # FAQ
GET  /api/v1/documents          # Документы
GET  /api/v1/images             # Галерея
GET  /api/v1/test/questions     # Тест
POST /api/v1/test/results       # Отправить результаты

# Аутентификация
POST /api/v1/auth/login         # Вход
POST /api/v1/auth/register      # Регистрация

# Администрирование (JWT токен)
GET    /api/v1/admin/users      # Пользователи
POST   /api/v1/admin/specialties # Создать специальность
PUT    /api/v1/admin/specialties/1 # Обновить
DELETE /api/v1/admin/specialties/1 # Удалить
# ... полный CRUD для всех сущностей
```

## Управление

### Сервисы

| Сервис | Порт | Описание |
|--------|------|----------|
| API | 8000 (внутр.) | FastAPI бэкенд |
| PostgreSQL | 5432 (localhost) | База данных |
| Redis | 6379 (localhost) | Кэш |
| MinIO | 9000, 9001 (localhost) | Хранилище файлов |
| Nginx | 80, 443, 4443 | Прокси и SSL |

### Команды

```bash
docker compose ps                    # Состояние
docker compose logs -f api          # Логи API
docker compose restart api          # Перезапуск API
docker compose down                 # Остановка
docker compose down -v              # Полное удаление данных
docker compose up -d --build        # Запуск с пересборкой
```

### База данных

```bash
# Подключиться
docker compose exec postgres psql -U anmicius -d anmicius_db

# Миграции
docker compose exec api alembic upgrade head
docker compose exec api alembic revision --autogenerate -m "Описание"

# Создать админа
docker compose exec api python scripts/create_superuser.py
```

## Безопасность

1. **Смените пароль админа** после первого входа
2. **Настройте файрвол:**
   ```bash
   ufw allow 80/tcp
   ufw allow 443/tcp
   ufw allow 4443/tcp
   ufw enable
   ```
3. **Регулярные бэкапы:** `./anmicius-cli.py backup`
4. **Обновления:** `git pull && docker compose up -d --build`

## Решение проблем

### Порты заняты
```bash
ss -tlnp | grep -E "80|443"
./anmicius-cli.py ports  # Покажет статус
# При setup выбрать альтернативные порты
```

### Сертификаты не выпускаются
```bash
# Проверить DNS
nslookup api.ваш-домен.ru
# Проверить лимиты
docker compose exec certbot certbot certificates
```

### База не подключается
```bash
# Проверить пароли
grep POSTGRES_PASSWORD .env docker-compose.yml
# Сбросить
docker compose down -v && docker compose up -d --build
```

### Nginx 502
```bash
docker compose ps api
docker compose logs api --tail 20
docker compose restart api
```

### Таблиц нет (relation does not exist)
```bash
docker compose exec api alembic upgrade head
# Если миграций нет — создать
docker compose run --rm api alembic revision --autogenerate -m "Init"
docker compose exec api alembic upgrade head
```

## Структура проекта

```
/opt/tpgk_api/
├── anmicius-cli.py          # CLI утилита
├── docker-compose.yml       # Docker конфигурация
├── Dockerfile               # Сборка API
├── .env.example             # Пример переменных
├── app/                     # FastAPI бэкенд
├── admin-panel/             # React админка
├── nginx/                   # Конфиги Nginx
├── alembic/                 # Миграции БД
│   └── versions/            # Файлы миграций
├── scripts/                 # Вспомогательные скрипты
└── tests/                   # Тесты
```

## Технологии

- **Backend:** Python 3.11, FastAPI, SQLAlchemy, Alembic
- **База:** PostgreSQL 15
- **Кэш:** Redis 7
- **Хранилище:** MinIO (S3)
- **Фронтенд:** React + TypeScript + Vite
- **Прокси:** Nginx + Let's Encrypt
- **Деплой:** Docker Compose + CLI

## Лицензия

MIT

---

**Версия:** 3.0.0 | **Автор:** @LUXDIAN

