#!/usr/bin/env python3
"""
Anmicius Management CLI v3.0 - Полный автодеплой
"""

import os, sys, subprocess, secrets, json, socket
from pathlib import Path

class Colors:
    GREEN = '\033[92m'; YELLOW = '\033[93m'; RED = '\033[91m'
    BLUE = '\033[94m'; CYAN = '\033[96m'; BOLD = '\033[1m'; END = '\033[0m'

def print_banner():
    print(f"""{Colors.CYAN}
    ╔══════════════════════════════════════╗
    ║     🎓 Anmicius Management CLI      ║
    ║        v3.0 - Полный автодеплой     ║
    ╚══════════════════════════════════════╝
    {Colors.END}""")

def run(cmd, shell=True, capture=True):
    try:
        result = subprocess.run(cmd, shell=shell, capture_output=capture, text=True, cwd=PROJECT_DIR)
        return result.returncode == 0, result.stdout.strip()
    except:
        return False, ""

def check_docker():
    ok, _ = run("docker compose version")
    if not ok:
        print(f"{Colors.RED}❌ Docker Compose не установлен! Установите: curl -fsSL https://get.docker.com | bash{Colors.END}")
        return False
    return True

def input_with_default(prompt, default=""):
    value = input(f"{prompt} [{default}]: ").strip() if default else input(f"{prompt}: ").strip()
    return value if value else default

def generate_password(length=16):
    return secrets.token_urlsafe(length)[:length]

def check_port(port):
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
            s.bind(('0.0.0.0', port)); return True
    except: return False

def find_free_port(start=8000, end=9000):
    for port in range(start, end):
        if check_port(port): return port
    return None

def get_used_ports():
    ok, out = run("ss -tlnp 2>/dev/null || netstat -tlnp 2>/dev/null")
    if not ok: return {}
    used = {}
    for line in out.split('\n'):
        if 'LISTEN' in line:
            parts = line.split()
            for p in parts:
                if ':' in p and not p.startswith('::'):
                    try:
                        port = int(p.split(':')[-1])
                        used[port] = parts[-1] if parts else 'unknown'
                    except: pass
    return used

def show_ports_status():
    used = get_used_ports()
    print(f"\n{Colors.BOLD}📡 Статус портов:{Colors.END}")
    for port, name in {80:"HTTP", 443:"HTTPS", 4443:"MinIO Console", 5432:"PostgreSQL", 6379:"Redis", 8000:"API", 9000:"MinIO API", 9001:"MinIO WebUI"}.items():
        if check_port(port):
            print(f"  {Colors.GREEN}✅ {port:5d} {name:<20} свободен{Colors.END}")
        else:
            print(f"  {Colors.RED}❌ {port:5d} {name:<20} занят ({used.get(port, 'неизвестно')}){Colors.END}")

def suggest_ports():
    suggestions = {}
    if not check_port(80): 
        alt = find_free_port(8080, 8100)
        if alt: suggestions['http_port'] = str(alt)
    if not check_port(443):
        alt = find_free_port(8443, 8500)
        if alt: suggestions['https_port'] = str(alt)
    if not check_port(4443):
        alt = find_free_port(4444, 4500)
        if alt: suggestions['minio_console_port'] = str(alt)
    return suggestions

def setup_wizard():
    print(f"\n{Colors.BOLD}🔧 Мастер настройки Anmicius{Colors.END}\n")
    show_ports_status()
    suggestions = suggest_ports()
    if suggestions:
        print(f"\n{Colors.YELLOW}💡 Рекомендации по портам:{Colors.END}")
        for name, port in suggestions.items():
            print(f"  {name}: {port}")
    
    config = {}
    print(f"\n{Colors.BOLD}🌐 Настройка домена:{Colors.END}")
    config['domain'] = input_with_default("Основной домен", "anmicius.ru")
    config['subdomains'] = {k: f"{k}.{config['domain']}" for k in ['api','admin','minio','www']}
    
    print(f"\n{Colors.BOLD}🔌 Настройка портов:{Colors.END}")
    for key, name, default in [('http_port','HTTP','80'), ('https_port','HTTPS','443'), ('minio_console_port','MinIO Console','4443')]:
        sug = suggestions.get(key, default)
        if sug != default:
            print(f"  {Colors.YELLOW}⚠️  Порт {default} занят, предлагается {sug}{Colors.END}")
        config[key] = input_with_default(f"{name} порт", sug)
    
    print(f"\n{Colors.BOLD}🔑 Настройка безопасности:{Colors.END}")
    print(f"  {Colors.YELLOW}Генерация надёжных паролей...{Colors.END}")
    config['postgres_password'] = generate_password(20)
    config['jwt_secret'] = secrets.token_hex(32)
    config['minio_access_key'] = generate_password(16)
    config['minio_secret_key'] = generate_password(20)
    print(f"  Postgres: {Colors.GREEN}{config['postgres_password']}{Colors.END}")
    print(f"  JWT:      {Colors.GREEN}{config['jwt_secret'][:20]}...{Colors.END}")
    print(f"  MinIO:    {Colors.GREEN}{config['minio_access_key']} / {config['minio_secret_key']}{Colors.END}")
    config['admin_password'] = input_with_default("Пароль администратора", generate_password(16))
    
    print(f"\n{Colors.BOLD}📧 Контакты:{Colors.END}")
    config['email'] = input_with_default("Email для SSL", f"admin@{config['domain']}")
    
    return config

def generate_all(config):
    """Сгенерировать все конфигурационные файлы"""
    
    # .env
    env = f"""APP_NAME=Anmicius API
APP_VERSION=1.0.0
DEBUG=false
ENVIRONMENT=production
POSTGRES_USER=anmicius
POSTGRES_PASSWORD={config['postgres_password']}
POSTGRES_DB=anmicius_db
POSTGRES_HOST=postgres
POSTGRES_PORT=5432
DATABASE_URL=postgresql+asyncpg://anmicius:{config['postgres_password']}@postgres:5432/anmicius_db
MINIO_ENDPOINT=minio:9000
MINIO_ACCESS_KEY={config['minio_access_key']}
MINIO_SECRET_KEY={config['minio_secret_key']}
MINIO_BUCKET=anmicius-media
MINIO_SECURE=false
MINIO_PUBLIC_URL=https://{config['subdomains']['minio']}/anmicius-media
CORS_ORIGINS=https://{config['domain']},https://{config['subdomains']['api']},https://{config['subdomains']['minio']},https://{config['subdomains']['admin']}
API_V1_PREFIX=/api/v1
JWT_SECRET_KEY={config['jwt_secret']}
REDIS_HOST=redis
REDIS_PORT=6379
REDIS_DB=0
REDIS_PASSWORD=
REDIS_TTL_DEFAULT=300
REDIS_TTL_LONG=3600
SSL_EMAIL={config['email']}
MAIN_DOMAIN={config['domain']}
"""
    with open(PROJECT_DIR / '.env', 'w') as f: f.write(env)
    
    # docker-compose.yml
    compose = f"""services:
  postgres:
    image: postgres:15-alpine
    container_name: anmicius-postgres
    environment:
      POSTGRES_USER: anmicius
      POSTGRES_PASSWORD: {config['postgres_password']}
      POSTGRES_DB: anmicius_db
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "127.0.0.1:5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U anmicius -d anmicius_db"]
      interval: 10s
      timeout: 5s
      retries: 5
    networks:
      - anmicius-network

  redis:
    image: redis:7-alpine
    container_name: anmicius-redis
    command: redis-server --appendonly yes
    volumes:
      - redis_data:/data
    ports:
      - "127.0.0.1:6379:6379"
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5
    networks:
      - anmicius-network

  minio:
    image: minio/minio:latest
    container_name: anmicius-minio
    environment:
      MINIO_ROOT_USER: {config['minio_access_key']}
      MINIO_ROOT_PASSWORD: {config['minio_secret_key']}
    command: server /data --console-address ":9001"
    volumes:
      - minio_data:/data
    ports:
      - "127.0.0.1:9000:9000"
      - "127.0.0.1:9001:9001"
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:9000/minio/health/live"]
      interval: 30s
      timeout: 20s
      retries: 3
    networks:
      - anmicius-network

  minio-init:
    image: minio/mc:latest
    container_name: anmicius-minio-init
    depends_on:
      minio:
        condition: service_healthy
    entrypoint: >
      /bin/sh -c "
      sleep 5;
      mc alias set myminio http://minio:9000 {config['minio_access_key']} {config['minio_secret_key']};
      mc mb myminio/anmicius-media --ignore-existing;
      mc anonymous set download myminio/anmicius-media;
      exit 0;
      "
    networks:
      - anmicius-network

  api:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: anmicius-api
    environment:
      POSTGRES_USER: anmicius
      POSTGRES_PASSWORD: {config['postgres_password']}
      POSTGRES_DB: anmicius_db
      POSTGRES_HOST: postgres
      POSTGRES_PORT: 5432
      MINIO_ENDPOINT: minio:9000
      MINIO_ACCESS_KEY: {config['minio_access_key']}
      MINIO_SECRET_KEY: {config['minio_secret_key']}
      MINIO_BUCKET: anmicius-media
      DEBUG: "false"
    volumes:
      - ./app:/app/app
      - ./alembic:/app/alembic
      - ./init-admin.py:/app/init-admin.py
    expose:
      - "8000"
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy
      minio:
        condition: service_healthy
    networks:
      - anmicius-network
    restart: unless-stopped
    command: sh -c "alembic upgrade head && python /app/init-admin.py && uvicorn app.main:app --host 0.0.0.0 --port 8000"

  nginx:
    image: nginx:alpine
    container_name: anmicius-nginx
    ports:
      - "{config['http_port']}:80"
      - "{config['https_port']}:443"
      - "{config['minio_console_port']}:4443"
    volumes:
      - ./nginx/nginx.conf:/etc/nginx/conf.d/default.conf:ro
      - ./nginx/ssl:/etc/nginx/ssl:ro
      - ./nginx/www:/var/www
      - ./admin-panel/dist:/admin-panel/dist:ro
      - certbot_etc:/etc/letsencrypt
    depends_on:
      - api
      - minio
    networks:
      - anmicius-network
    restart: unless-stopped

  certbot:
    image: certbot/certbot
    container_name: anmicius-certbot
    volumes:
      - ./nginx/www:/var/www
      - certbot_etc:/etc/letsencrypt
    entrypoint: /bin/sh -c "trap exit TERM; while :; do certbot renew; sleep 12h & wait $$!; done;"
    networks:
      - anmicius-network
    restart: unless-stopped

volumes:
  postgres_data:
    driver: local
  redis_data:
    driver: local
  minio_data:
    driver: local
  certbot_etc:
    driver: local

networks:
  anmicius-network:
    driver: bridge
"""
    with open(PROJECT_DIR / 'docker-compose.yml', 'w') as f: f.write(compose)
    
    # nginx.conf с самоподписанными сертификатами
    nginx_conf = f"""resolver 127.0.0.11 valid=30s;

server {{
    listen 80;
    server_name {config['domain']} {config['subdomains']['www']} {config['subdomains']['api']} {config['subdomains']['admin']} {config['subdomains']['minio']};
    location /.well-known/acme-challenge/ {{ root /var/www; }}
    location / {{ return 301 https://$host$request_uri; }}
}}

server {{
    listen 443 ssl http2;
    server_name {config['subdomains']['api']};
    ssl_certificate /etc/nginx/ssl/fullchain.pem;
    ssl_certificate_key /etc/nginx/ssl/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    add_header Strict-Transport-Security "max-age=31536000" always;
    location / {{ proxy_pass http://anmicius-api:8000; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }}
}}

server {{
    listen 443 ssl http2;
    server_name {config['subdomains']['admin']};
    ssl_certificate /etc/nginx/ssl/fullchain.pem;
    ssl_certificate_key /etc/nginx/ssl/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    add_header Strict-Transport-Security "max-age=31536000" always;
    root /admin-panel/dist;
    index index.html;
    location / {{ try_files $uri $uri/ /index.html; }}
    location /api/ {{ proxy_pass http://anmicius-api:8000; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }}
}}

server {{
    listen 443 ssl http2;
    server_name {config['subdomains']['minio']};
    ssl_certificate /etc/nginx/ssl/fullchain.pem;
    ssl_certificate_key /etc/nginx/ssl/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    client_max_body_size 100m;
    location / {{ proxy_pass http://anmicius-minio:9000; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }}
}}

server {{
    listen 4443 ssl http2;
    server_name {config['subdomains']['minio']};
    ssl_certificate /etc/nginx/ssl/fullchain.pem;
    ssl_certificate_key /etc/nginx/ssl/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    location / {{ proxy_pass http://anmicius-minio:9001; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }}
}}
"""
    nginx_dir = PROJECT_DIR / 'nginx'
    nginx_dir.mkdir(exist_ok=True)
    with open(nginx_dir / 'nginx.conf', 'w') as f: f.write(nginx_conf)
    
    # SSL сертификаты
    ssl_dir = nginx_dir / 'ssl'
    ssl_dir.mkdir(exist_ok=True)
    if not (ssl_dir / 'fullchain.pem').exists():
        run(f'openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout {ssl_dir}/privkey.pem -out {ssl_dir}/fullchain.pem -subj "/CN={config["domain"]}" -addext "subjectAltName=DNS:{config["domain"]},DNS:{config["subdomains"]["www"]},DNS:{config["subdomains"]["api"]},DNS:{config["subdomains"]["admin"]},DNS:{config["subdomains"]["minio"]}"')
        print(f"{Colors.GREEN}✅ SSL сертификаты созданы{Colors.END}")
    
    # init-admin.py
    admin_py = f"""import asyncio
from app.core.jwt import get_password_hash
from app.infrastructure.models import UserModel
from app.infrastructure.database import async_session_maker
from sqlalchemy import select

async def init():
    async with async_session_maker() as s:
        r = await s.execute(select(UserModel).where(UserModel.username == 'admin'))
        if not r.scalar_one_or_none():
            s.add(UserModel(email='{config["email"]}', username='admin', hashed_password=get_password_hash('{config["admin_password"]}'), is_active=True, is_superuser=True))
            await s.commit()
            print('=== Admin created! ===')
        else:
            print('=== Admin exists ===')
asyncio.run(init())
"""
    with open(PROJECT_DIR / 'init-admin.py', 'w') as f: f.write(admin_py)
    
    # Сохраняем конфиг
    with open(PROJECT_DIR / '.anmicius-config.json', 'w') as f:
        json.dump(config, f, indent=2)
    
    print(f"""
{Colors.GREEN}╔══════════════════════════════════════════════╗
║  ✅ Настройка завершена!                      ║
╠══════════════════════════════════════════════╣
║  Админка: https://{config['subdomains']['admin']}  ║
║  API:     https://{config['subdomains']['api']}  ║
║  MinIO:   https://{config['subdomains']['minio']}  ║
║  Логин:   admin                              ║
║  Пароль:  {config['admin_password']}              ║
╚══════════════════════════════════════════════╝
{Colors.END}""")

def cmd_setup():
    config = setup_wizard()
    if config:
        generate_all(config)

def cmd_deploy():
    if not check_docker(): return
    print(f"{Colors.YELLOW}🚀 Запуск проекта...{Colors.END}")
    run("docker compose up -d --build", capture=False)
    print(f"{Colors.GREEN}✅ Проект запущен!{Colors.END}")
    run("docker compose ps", capture=False)

def cmd_status():
    if not check_docker(): return
    show_ports_status()
    print(f"\n{Colors.BLUE}📊 Сервисы:{Colors.END}")
    run("docker compose ps", capture=False)
    print(f"\n{Colors.BLUE}🏥 Health:{Colors.END}")
    ok, out = run("curl -sk https://localhost/health 2>/dev/null || curl -s http://localhost/health 2>/dev/null")
    print(out if ok and out else f"{Colors.YELLOW}⚠️  Недоступен{Colors.END}")

def cmd_logs(service=""):
    if not check_docker(): return
    run(f"docker compose logs -f {service}" if service else "docker compose logs --tail=50", capture=False)

def cmd_restart(service=""):
    if not check_docker(): return
    run(f"docker compose restart {service}" if service else "docker compose restart", capture=False)

def cmd_stop():
    if not check_docker(): return
    run("docker compose down", capture=False)

def cmd_reset():
    if not check_docker(): return
    if input(f"{Colors.RED}⚠️  Удалит ВСЕ данные! Продолжить? (yes/no): {Colors.END}").lower() == 'yes':
        run("docker compose down -v")
        run("docker compose up -d --build", capture=False)
        print(f"{Colors.GREEN}✅ Переустановлено!{Colors.END}")

def update_nginx_for_ssl(domain):
    """Обновить конфиг nginx для использования Let's Encrypt сертификатов"""
    nginx_conf = f"""resolver 127.0.0.11 valid=30s;

server {{
    listen 80;
    server_name {domain} www.{domain} api.{domain} admin.{domain} minio.{domain};
    location /.well-known/acme-challenge/ {{ root /var/www; }}
    location / {{ return 301 https://$host$request_uri; }}
}}

server {{
    listen 443 ssl http2;
    server_name api.{domain};
    ssl_certificate /etc/letsencrypt/live/{domain}/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/{domain}/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    add_header Strict-Transport-Security "max-age=31536000" always;
    location / {{ proxy_pass http://anmicius-api:8000; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }}
}}

server {{
    listen 443 ssl http2;
    server_name admin.{domain};
    ssl_certificate /etc/letsencrypt/live/{domain}/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/{domain}/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    add_header Strict-Transport-Security "max-age=31536000" always;
    root /admin-panel/dist;
    index index.html;
    location / {{ try_files $uri $uri/ /index.html; }}
    location /api/ {{ proxy_pass http://anmicius-api:8000; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }}
}}

server {{
    listen 443 ssl http2;
    server_name minio.{domain};
    ssl_certificate /etc/letsencrypt/live/{domain}/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/{domain}/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    client_max_body_size 100m;
    location / {{ proxy_pass http://anmicius-minio:9000; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }}
}}

server {{
    listen 4443 ssl http2;
    server_name minio.{domain};
    ssl_certificate /etc/letsencrypt/live/{domain}/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/{domain}/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    location / {{ proxy_pass http://anmicius-minio:9001; proxy_set_header Host $host; proxy_set_header X-Real-IP $remote_addr; proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for; proxy_set_header X-Forwarded-Proto $scheme; }}
}}
"""
    with open(PROJECT_DIR / 'nginx' / 'nginx.conf', 'w') as f:
        f.write(nginx_conf)
    run("docker compose restart nginx")
    print(f"{{Colors.GREEN}}✅ Nginx обновлён для использования SSL сертификатов!{{Colors.END}}")

def cmd_ssl():
    if not check_docker(): return
    config = load_config()
    if not config:
        print(f"{{Colors.RED}}❌ Сначала выполните setup{{Colors.END}}")
        return
    while True:
        print(f"\n{{Colors.CYAN}}🔒 SSL:{{Colors.END}}\n  1. Получить сертификаты\n  2. Проверить статус\n  3. Показать файлы\n  4. Обновить nginx для SSL\n  0. Назад")
        c = input("> ").strip()
        if c == '0': break
        elif c == '1':
            d = f"-d {{config['domain']}} -d www.{{config['domain']}} -d api.{{config['domain']}} -d admin.{{config['domain']}} -d minio.{{config['domain']}}"
            ok, _ = run(f"docker compose exec certbot certbot certonly --webroot -w /var/www {{d}} --email {{config['email']}} --agree-tos --no-eff-email", capture=False)
            if ok:
                update_nginx_for_ssl(config['domain'])
        elif c == '2': run("docker compose exec certbot certbot certificates", capture=False)
        elif c == '3': run("docker compose exec nginx ls -la /etc/letsencrypt/live/ 2>/dev/null || echo 'Нет сертификатов'", capture=False)
        elif c == '4':
            if run("docker compose exec nginx ls /etc/letsencrypt/live/ 2>/dev/null")[0]:
                update_nginx_for_ssl(config['domain'])
            else:
                print(f"{{Colors.YELLOW}}⚠️  Сначала получите сертификаты (пункт 1){{Colors.END}}")

def cmd_backup():
    if not check_docker(): return
    import datetime
    d = PROJECT_DIR / 'backups' / datetime.datetime.now().strftime('%Y%m%d_%H%M%S')
    d.mkdir(parents=True, exist_ok=True)
    print(f"{Colors.YELLOW}💾 Бэкап в {d}...{Colors.END}")
    run(f"docker compose exec -T postgres pg_dump -U anmicius anmicius_db > {d}/database.sql")
    for f in ['.env', 'docker-compose.yml', '.anmicius-config.json']:
        if (PROJECT_DIR / f).exists(): run(f"cp {PROJECT_DIR / f} {d}/")
    print(f"{Colors.GREEN}✅ Готово!{Colors.END}")

def cmd_restore():
    if not check_docker(): return
    bd = PROJECT_DIR / 'backups'
    if not bd.exists(): print(f"{Colors.RED}❌ Нет копий{Colors.END}"); return
    backups = sorted(bd.iterdir(), reverse=True)
    for i, b in enumerate(backups[:10]): print(f"  {i+1}. {b.name}")
    try:
        c = input("Номер (0-отмена): ").strip()
        if c == '0': return
        db = backups[int(c)-1] / 'database.sql'
        if db.exists():
            run(f"docker compose exec -T postgres psql -U anmicius anmicius_db < {db}")
            print(f"{Colors.GREEN}✅ Восстановлено!{Colors.END}")
    except: print(f"{Colors.RED}❌ Ошибка{Colors.END}")

def load_config():
    f = PROJECT_DIR / '.anmicius-config.json'
    return json.load(open(f)) if f.exists() else None

def cmd_info():
    config = load_config()
    print(f"\n{Colors.CYAN}📋 Проект:{Colors.END}\n  Директория: {PROJECT_DIR}")
    if config:
        print(f"  Домен: {config['domain']}\n  Админ: admin / {config['admin_password']}")
    else:
        print(f"  {Colors.YELLOW}⚠️  Не настроен. Выполните setup{Colors.END}")

def cmd_help():
    print(f"""
{Colors.CYAN}📚 Команды:{Colors.END}
  setup     - Мастер настройки (домен, пароли, SSL)
  deploy    - Запустить проект
  status    - Статус сервисов и портов
  logs      - Логи (logs api - конкретный сервис)
  restart   - Перезапуск
  stop      - Остановить
  reset     - Полная переустановка
  ssl       - SSL сертификаты
  backup    - Бэкап базы
  restore   - Восстановление
  info      - Информация
  help      - Справка
""")

def main():
    global PROJECT_DIR
    PROJECT_DIR = Path.cwd()
    for p in [PROJECT_DIR, Path('/opt/tpgk_server'), Path('/opt/anmicius')]:
        if (p / 'app').exists(): PROJECT_DIR = p; break
    os.chdir(PROJECT_DIR)
    
    if len(sys.argv) > 1:
        cmd, args = sys.argv[1], sys.argv[2:]
    else:
        print_banner(); cmd_help()
        try:
            parts = input(f"\n{Colors.BOLD}anmicius>{Colors.END} ").strip().split()
            if not parts: return
            cmd, args = parts[0], parts[1:]
        except: return
    
    {'setup':cmd_setup, 'deploy':cmd_deploy, 'status':cmd_status, 'ports':lambda: show_ports_status(),
     'logs':lambda: cmd_logs(args[0] if args else ""), 'restart':lambda: cmd_restart(args[0] if args else ""),
     'stop':cmd_stop, 'reset':cmd_reset, 'ssl':cmd_ssl, 'backup':cmd_backup, 'restore':cmd_restore,
     'info':cmd_info, 'help':cmd_help}.get(cmd, lambda: print(f"{Colors.RED}❌ Неизвестная команда{Colors.END}"))()

if __name__ == '__main__':
    main()
