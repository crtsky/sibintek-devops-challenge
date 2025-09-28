# Отвечаем на вопросики: 

# Каким образом в git объединить два коммита в один?
В Git есть несколько способов объединить два коммита в один. Вот основные методы:

## 1. Использование `git rebase -i` (интерактивный rebase)

Это самый распространенный способ:

```bash
# Перебазируем последние 3 коммита
git rebase -i HEAD~3

# Или для конкретного коммита
git rebase -i <commit-hash>^
```

В открывшемся редакторе:
- Оставьте `pick` для самого раннего коммита, который хотите сохранить
- Для коммитов, которые нужно объединить, замените `pick` на `squash` или `s`
- Сохраните и закройте редактор

Пример:
```
pick a1b2c3d Первый коммит
squash e4f5g6h Второй коммит
squash i7j8k9l Третий коммит
```

## 2. Использование `git merge --squash`

Если хотите объединить коммиты из ветки:

```bash
# Переключитесь на ветку, куда хотите влить изменения
git checkout main

# Объедините коммиты из feature-ветки в один
git merge --squash feature-branch
git commit -m "Объединенные изменения из feature-branch"
```

## 3. Использование `git reset --soft`

Для объединения последних коммитов:

```bash
# Сбросьте HEAD на 2 коммита назад, сохраняя изменения в индексе
git reset --soft HEAD~2

# Создайте новый коммит со всеми изменениями
git commit -m "Объединенный коммит"
```

## 4. Для уже отправленных коммитов

Если коммиты уже были отправлены в удаленный репозиторий:

```bash
# Выполните rebase локально
git rebase -i HEAD~2

# Принудительно отправьте изменения
git push --force-with-lease origin branch-name
```

**Важно:** Будьте осторожны с `--force`, если над веткой работают другие разработчики.

## Практический пример

```bash
# Создадим несколько коммитов для демонстрации
echo "test1" > file1.txt
git add file1.txt
git commit -m "Добавить file1"

echo "test2" > file2.txt
git add file2.txt
git commit -m "Добавить file2"

# Объединим последние 2 коммита
git rebase -i HEAD~2

# В редакторе меняем второй коммит:
# pick abc1234 Добавить file1
# squash def5678 Добавить file2
```

Какой метод выбрать, зависит от вашей конкретной ситуации и того, были ли коммиты уже отправлены в удаленный репозиторий.

# Что такое демоны в linux?
**Демоны в Linux** — это фоновые процессы (службы), которые работают без прямого взаимодействия с пользователем и выполняют системные задачи.

## Основные характеристики демонов:

- **Работают в фоне** - не требуют пользовательского интерфейса
- **Запускаются при старте системы** или по требованию
- **Не привязаны к терминалу** - отсоединены от управляющего терминала
- **Обычно работают от имени системных пользователей** (root, www-data, etc.)
- **Имеют имена, оканчивающиеся на "d"** (http**d**, ssh**d**, system**d**)

## Примеры популярных демонов:

| Демон | Назначение |
|-------|------------|
| `sshd` | SSH-сервер для удаленного доступа |
| `httpd`/`nginx` | Веб-серверы |
| `mysqld` | Сервер базы данных MySQL |
| `cron` | Планировщик задач |
| `systemd` | Менеджер системных служб |
| `networkd` | Управление сетевыми подключениями |

## Управление демонами (в systemd):

```bash
# Статус демона
sudo systemctl status sshd

# Запуск демона
sudo systemctl start sshd

# Остановка демона
sudo systemctl stop sshd

# Перезагрузка демона
sudo systemctl restart sshd

# Включение автозапуска при загрузке
sudo systemctl enable sshd

# Отключение автозапуска
sudo systemctl disable sshd
```

## Управление демонами (в SysV init):

```bash
# Старый способ (до systemd)
sudo service sshd status
sudo service sshd start
sudo service sshd stop
```

## Как создаются демоны:

1. **Форк процесса** (fork)
2. **Закрытие файловых дескрипторов**
3. **Отсоединение от терминала**
4. **Установка новой сессии**

Пример простого демона на Python:
```python
import daemon
import time

def run_daemon():
    with daemon.DaemonContext():
        while True:
            # Фоновая задача
            time.sleep(60)

if __name__ == "__main__":
    run_daemon()
```

## Где находятся файлы демонов:

- **Конфигурация**: `/etc/systemd/system/`, `/etc/init.d/`
- **Логи**: `/var/log/`
- **PID-файлы**: `/var/run/`

## Важные особенности:

- **Демонизация** - процесс превращения обычной программы в демон
- **Перечитывание конфигурации** без перезагрузки (часто через `SIGHUP`)
- **Журналирование** в системные логи через syslog

Демоны являются фундаментальной частью Linux-систем, обеспечивая работу сетевых служб, планировщиков задач и других критически важных функций системы.

# Как проверить, что демон запущен?

В Linux есть несколько способов проверить, что демон запущен. Вот основные методы:

## 1. Использование `systemctl` (современные системы)

```bash
# Проверить статус демона
sudo systemctl status <service-name>

# Примеры:
sudo systemctl status sshd
sudo systemctl status nginx
sudo systemctl status mysql
```

**Вывод показывает:**
- **Active:** running/stopped
- **Loaded:** включен ли автозапуск
- **Process ID (PID)** демона

## 2. Использование `ps` (поиск процесса)

```bash
# Поиск по имени процесса
ps aux | grep <process-name>

# Примеры:
ps aux | grep sshd
ps aux | grep nginx
ps aux | grep mysql

# Более точный поиск
pgrep -l <process-name>
```

## 3. Использование `netstat`/`ss` (сетевые демоны)

```bash
# Проверить, слушает ли демон порт
sudo netstat -tulpn | grep <port>
sudo ss -tulpn | grep <port>

# Примеры:
sudo netstat -tulpn | grep :22    # SSH
sudo netstat -tulpn | grep :80    # HTTP
```

## 4. Проверка через `service` (устаревшие системы)

```bash
# На системах с SysV init
sudo service <service-name> status

# Пример:
sudo service sshd status
```

## 5. Проверка PID-файла

```bash
# Многие демоны создают PID-файлы
cat /var/run/<service-name>.pid

# Примеры:
cat /var/run/sshd.pid
cat /var/run/nginx.pid
```

## 6. Использование `lsof` (проверка открытых файлов)

```bash
# Какие файлы/порты использует демон
sudo lsof -p <PID>

# Или поиск по имени
sudo lsof -c <process-name>
```

## Практические примеры:

### Проверка SSH демона:
```bash
# Способ 1 - systemctl
sudo systemctl status sshd

# Способ 2 - ps
ps aux | grep sshd

# Способ 3 - сетевой порт
sudo netstat -tulpn | grep :22
```

### Проверка веб-сервера nginx:
```bash
# Все способы сразу
sudo systemctl status nginx
ps aux | grep nginx
sudo netstat -tulpn | grep :80
```

### Универсальная функция для проверки:
```bash
check_daemon() {
    local service=$1
    echo "=== Проверка демона $service ==="
    
    # Проверка через systemctl
    if systemctl is-active --quiet $service; then
        echo "✓ systemctl: Демон запущен"
    else
        echo "✗ systemctl: Демон остановлен"
    fi
    
    # Проверка через ps
    if pgrep -x "$service" > /dev/null; then
        echo "✓ ps: Процесс найден"
    else
        echo "✗ ps: Процесс не найден"
    fi
}

# Использование:
check_daemon sshd
```

## Автоматическая проверка в скриптах:

```bash
#!/bin/bash

SERVICE="nginx"

# Проверка через systemctl
if systemctl is-active $SERVICE >/dev/null 2>&1; then
    echo "Демон $SERVICE запущен"
    exit 0
else
    echo "Демон $SERVICE не запущен"
    exit 1
fi
```

## Ключевые признаки работающего демона:

1. **systemctl status показывает "active (running)"**
2. **ps aux отображает процесс**
3. **Сетевой порт прослушивается** (для сетевых демонов)
4. **PID-файл существует и содержит корректный PID**

Рекомендую использовать `systemctl status` как основной метод, так как он предоставляет наиболее полную информацию о состоянии демона.

# А чо как проверить, что демон будет запускаться при старте системы?

В Linux есть несколько способов проверить, будет ли демон запускаться при старте системы. Вот основные методы:

## 1. Использование `systemctl` (systemd системы)

```bash
# Проверить статус автозапуска
systemctl is-enabled <service-name>

# Подробная информация
systemctl status <service-name>

# Список всех включенных служб
systemctl list-unit-files --type=service --state=enabled

# Список всех служб с их статусом автозапуска
systemctl list-unit-files --type=service | grep <service-name>
```

**Примеры:**
```bash
systemctl is-enabled sshd
systemctl is-enabled nginx
systemctl is-enabled mysql
```

**Возможные статусы:**
- **enabled** - будет запускаться при загрузке
- **disabled** - не будет запускаться
- **static** - может быть запущен другими службами, но не напрямую
- **masked** - полностью заблокирован для запуска

## 2. Использование `chkconfig` (SysV init системы)

```bash
# Проверить автозапуск на разных уровнях выполнения
chkconfig --list <service-name>

# Пример:
chkconfig --list sshd
chkconfig --list httpd
```

## 3. Проверка символических ссылок

### Для systemd:
```bash
# Проверить ссылки в каталогах автозапуска
ls -la /etc/systemd/system/multi-user.target.wants/ | grep <service-name>

# Или общая проверка
systemctl list-dependencies multi-user.target | grep <service-name>
```

### Для SysV init:
```bash
# Проверить ссылки в rc.d каталогах
ls -la /etc/rc.d/rc[0-6].d/ | grep <service-name>

# Или использовать
ls -la /etc/rc*.d/ | grep <service-name>
```

## 4. Утилита `service` (для некоторых дистрибутивов)

```bash
service <service-name> enabled
# Или
chkconfig <service-name>
```

## Практические примеры:

### Проверка SSH демона:
```bash
# Способ 1 - основной
systemctl is-enabled sshd

# Способ 2 - подробная информация
systemctl status sshd | grep -i "loaded"

# Способ 3 - проверка ссылок
ls -la /etc/systemd/system/multi-user.target.wants/ | grep ssh
```

### Проверка nginx:
```bash
echo "Статус автозапуска nginx: $(systemctl is-enabled nginx)"
systemctl status nginx | grep -A5 "Loaded"
```

## Универсальная функция для проверки:

```bash
check_autostart() {
    local service=$1
    echo "=== Проверка автозапуска для $service ==="
    
    if command -v systemctl >/dev/null 2>&1; then
        # Systemd системы
        local status=$(systemctl is-enabled $service 2>/dev/null)
        case $status in
            "enabled")
                echo "✓ Автозапуск ВКЛЮЧЕН (systemd)"
                ;;
            "disabled")
                echo "✗ Автозапуск ОТКЛЮЧЕН (systemd)"
                ;;
            "masked")
                echo "⚡ Служба ЗАБЛОКИРОВАНА (masked)"
                ;;
            *)
                echo "? Статус: $status"
                ;;
        esac
    else
        # SysV init системы
        if chkconfig --list $service 2>/dev/null | grep -q "3:on"; then
            echo "✓ Автозапуск ВКЛЮЧЕН (runlevel 3)"
        else
            echo "✗ Автозапуск ОТКЛЮЧЕН"
        fi
    fi
}

# Использование:
check_autostart sshd
check_autostart nginx
```

## Просмотр всех служб с автозапуском:

```bash
# Все включенные службы в systemd
systemctl list-unit-files --type=service --state=enabled

# Или с сортировкой
systemctl list-unit-files --type=service | grep enabled | sort

# Для SysV init
chkconfig --list | grep ":on"
```

## Проверка в скриптах:

```bash
#!/bin/bash

SERVICE="sshd"

if systemctl is-enabled "$SERVICE" >/dev/null 2>&1; then
    if [ "$(systemctl is-enabled $SERVICE)" = "enabled" ]; then
        echo "Служба $SERVICE будет запускаться при загрузке"
        exit 0
    else
        echo "Служба $SERVICE НЕ будет запускаться при загрузке"
        exit 1
    fi
else
    echo "Служба $SERVICE не найдена"
    exit 2
fi
```

## Ключевые признаки автозапуска:

1. **`systemctl is-enabled` возвращает "enabled"**
2. **В выводе `systemctl status` есть "enabled; vendor preset: enabled"**
3. **Существует символическая ссылка в `/etc/systemd/system/*.wants/`**
4. **Для SysV init - служба включена на уровнях выполнения 3,4,5**

**Рекомендация:** Используйте `systemctl is-enabled <service-name>` как основной метод проверки на современных системах.

# Что такое Twelve-factor app? Опишите практическую реализацию 3 пункта.

**Twelve-Factor App** (12-факторное приложение) — это методология для создания SaaS-приложений, которая предлагает 12 принципов для построения масштабируемых и поддерживаемых приложений.

## 12 факторов:
1. **Codebase** (База кода)
2. **Dependencies** (Зависимости)
3. **Config** (Конфигурация)
4. **Backing services** (Внешние службы)
5. **Build, release, run** (Сборка, релиз, запуск)
6. **Processes** (Процессы)
7. **Port binding** (Привязка портов)
8. **Concurrency** (Параллелизм)
9. **Disposability** (Утилизируемость)
10. **Dev/prod parity** (Паритет сред)
11. **Logs** (Логи)
12. **Admin processes** (Админские процессы)

---

## **Фактор 3: Config (Конфигурация)**

**Принцип:** Конфигурация должна храниться в окружении (environment variables), а не в коде.

### Почему это важно:
- Разные среды (dev/staging/prod) имеют разные настройки
- Конфиденциальные данные (API keys, пароли) не должны быть в репозитории
- Легкое управление конфигурацией без изменения кода

---

## Практическая реализация

### 1. Структура проекта (до)
```python
# config.py (НЕПРАВИЛЬНО)
class Config:
    DATABASE_URL = "postgresql://user:pass@localhost/mydb"
    SECRET_KEY = "my-secret-key"
    DEBUG = True
    API_KEY = "sk-live-123456"
```

### 2. Правильная реализация

#### config.py
```python
import os
from dataclasses import dataclass
from typing import Optional

@dataclass
class DatabaseConfig:
    url: str
    pool_size: int = 10
    timeout: int = 30

@dataclass
class AppConfig:
    database: DatabaseConfig
    secret_key: str
    debug: bool = False
    log_level: str = "INFO"
    api_timeout: int = 30
    
    @classmethod
    def from_env(cls) -> 'AppConfig':
        return cls(
            database=DatabaseConfig(
                url=os.getenv('DATABASE_URL', 'sqlite:///default.db'),
                pool_size=int(os.getenv('DB_POOL_SIZE', '10')),
                timeout=int(os.getenv('DB_TIMEOUT', '30'))
            ),
            secret_key=os.getenv('SECRET_KEY', 'dev-secret-key'),
            debug=os.getenv('DEBUG', 'False').lower() == 'true',
            log_level=os.getenv('LOG_LEVEL', 'INFO'),
            api_timeout=int(os.getenv('API_TIMEOUT', '30'))
        )

# Инициализация конфигурации
config = AppConfig.from_env()
```

#### app.py
```python
from config import config
import logging

logging.basicConfig(level=config.log_level)

def create_app():
    app = Flask(__name__)
    app.secret_key = config.secret_key
    app.debug = config.debug
    
    # Использование конфигурации БД
    engine = create_engine(config.database.url)
    
    return app
```

### 3. Файлы окружения

#### .env.example (шаблон)
```bash
# Database
DATABASE_URL=postgresql://user:password@localhost/dbname
DB_POOL_SIZE=10
DB_TIMEOUT=30

# App
SECRET_KEY=your-secret-key-here
DEBUG=false
LOG_LEVEL=INFO
API_TIMEOUT=30

# External services
API_KEY=your-api-key
REDIS_URL=redis://localhost:6379
```

#### .env (development)
```bash
DATABASE_URL=postgresql://devuser:devpass@localhost/dev_db
SECRET_KEY=dev-secret-key
DEBUG=true
LOG_LEVEL=DEBUG
```

### 4. Docker-ориентированная реализация

#### docker-compose.yml
```yaml
version: '3.8'
services:
  app:
    build: .
    environment:
      - DATABASE_URL=postgresql://user:pass@db:5432/app
      - SECRET_KEY=${SECRET_KEY}
      - DEBUG=false
      - LOG_LEVEL=INFO
    depends_on:
      - db

  db:
    image: postgres:13
    environment:
      - POSTGRES_DB=app
      - POSTGRES_USER=user
      - POSTGRES_PASSWORD=pass
```

### 5. Запуск в разных средах

#### Development
```bash
# .env файл автоматически загружается
export DATABASE_URL="sqlite:///./dev.db"
export DEBUG=true
python app.py
```

#### Production (Kubernetes)
```yaml
# deployment.yaml
apiVersion: apps/v1
kind: Deployment
spec:
  template:
    spec:
      containers:
      - name: app
        image: myapp:latest
        env:
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: app-secrets
              key: database-url
        - name: SECRET_KEY
          valueFrom:
            secretKeyRef:
              name: app-secrets
              key: secret-key
```

### 6. Валидация конфигурации

#### config_validation.py
```python
from pydantic import BaseSettings, validator
import os

class Settings(BaseSettings):
    database_url: str
    secret_key: str
    debug: bool = False
    log_level: str = "INFO"
    
    @validator('database_url')
    def validate_db_url(cls, v):
        if not v:
            raise ValueError('DATABASE_URL is required')
        if '://' not in v:
            raise ValueError('Invalid database URL')
        return v
    
    @validator('log_level')
    def validate_log_level(cls, v):
        valid_levels = ['DEBUG', 'INFO', 'WARNING', 'ERROR']
        if v.upper() not in valid_levels:
            raise ValueError(f'Log level must be one of {valid_levels}')
        return v.upper()

    class Config:
        env_file = '.env'

# Автоматически загружает из переменных окружения
settings = Settings()
```

### 7. Скрипты для управления

#### deploy.sh
```bash
#!/bin/bash

# Загрузка конфигурации для среды
ENVIRONMENT=${1:-production}

echo "Deploying to $ENVIRONMENT"

# Экспорт переменных для конкретной среды
export $(cat environments/$ENVIRONMENT.env | xargs)

# Запуск с правильной конфигурацией
docker-compose -f docker-compose.$ENVIRONMENT.yml up -d
```

## Преимущества такого подхода:

1. **Безопасность**: Секреты не в репозитории
2. **Гибкость**: Легко менять настройки между средами
3. **Портативность**: Один образ Docker работает везде
4. **Прозрачность**: Четкое разделение кода и конфигурации

Такой подход соответствует принципам современной разработки и DevOps-практикам.


# Что такое докер и для чего он нужен? Опишите отличие контейнера от виртуальной машины
База

# Вы только что установили докер на систему linux. Напишите команду, необходимую для использования докера непривилегированным пользователем <user>.

```bash
sudo usermod -aG docker $USER
```