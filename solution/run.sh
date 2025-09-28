#!/bin/bash

set -euo pipefail

# Красивенько чтоб было
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Переменные
readonly DASHY_REPO="https://github.com/Lissy93/dashy.git"
readonly IMAGE_NAME="dashy-app"
readonly IMAGE_FILE="dashy-image.tar"
readonly LOCAL_PORT="8080"
readonly ALPINE_VERSION="3.17"
readonly CONTAINER_NAME="dashy-app"

# Вывод сообщений
log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Основная функция проверки и выполнения команд
run_step() {
    local step_name="$1"
    local command="$2"
    local error_message="${3:-Ошибка выполнения: $step_name}"

    log_info "$step_name..."

    if eval "$command"; then
        log_info "✓ $step_name завершен успешно"
        return 0
    else
        log_error "$error_message"
        return 1
    fi
}

# Проверки условий
check_condition() {
    local check_name="$1"
    local command="$2"
    local success_message="${3:-}"
    local error_message="${4:-Ошибка проверки: $check_name}"

    log_info "Проверка: $check_name..."

    if eval "$command"; then
        if [ -n "$success_message" ]; then
            log_info "✓ $success_message"
        fi
        return 0
    else
        log_error "$error_message"
        return 1
    fi
}

# Список команд для выполнения
commands=(
    # Проверки
    "check_docker:docker info > /dev/null 2>&1"
    "check_internet:ping -c 1 -W 5 github.com > /dev/null 2>&1"
    "check_repo:git ls-remote '$DASHY_REPO' > /dev/null 2>&1"

    # Создание файлов
    "create_dockerfile:cat > Dockerfile << 'EOF'
FROM alpine:${ALPINE_VERSION}

RUN apk update && apk add --no-cache \\
    nodejs \\
    npm \\
    git \\
    python3 \\
    make \\
    g++

RUN git clone https://github.com/Lissy93/dashy.git /app

WORKDIR /app

RUN npm install && npm run build

RUN npm install -g http-server

RUN mkdir -p /app/dist

EXPOSE ${LOCAL_PORT}

CMD [\"http-server\", \"/app/dist\", \"-p\", \"${LOCAL_PORT}\", \"-a\", \"0.0.0.0\"]
EOF"

    # Клонирование и сборка
    "clone_repo:[ ! -d dashy-source ] && git clone '$DASHY_REPO' dashy-source || true"
    "build_image:docker build -t '$IMAGE_NAME' ."
    "export_image:docker save -o '$IMAGE_FILE' '$IMAGE_NAME'"

    # Очистка
    "stop_containers:[ \"\$(docker ps -q)\" ] && docker stop \$(docker ps -q) || true"
    "remove_containers:[ \"\$(docker ps -a -q)\" ] && docker rm \$(docker ps -a -q) || true"
    "remove_images:[ \"\$(docker images -q)\" ] && docker rmi \$(docker images -q) 2>/dev/null || true"
    "clean_docker:docker system prune -f"

    # Импорт и запуск
    "import_image:docker load -i '$IMAGE_FILE'"

    "create_compose:cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  dashy:
    image: $IMAGE_NAME
    container_name: $CONTAINER_NAME
    ports:
      - \"127.0.0.1:${LOCAL_PORT}:${LOCAL_PORT}\"
    restart: unless-stopped
    networks:
      - dashy-network

networks:
  dashy-network:
    driver: bridge
EOF"

    "start_container:if command -v docker-compose > /dev/null; then docker-compose up -d; else docker compose up -d; fi"

    # Проверки после запуска
    "wait_container:sleep 10"
    "check_container_status:[ \"\$(docker inspect --format='{{.State.Status}}' '$CONTAINER_NAME' 2>/dev/null)\" = 'running' ]"
    "check_app_health:curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:${LOCAL_PORT} | grep -q '200'"
)

# Функция выполнения всех команд
execute_commands() {
    local result=0

    for command_entry in "${commands[@]}"; do
        local step_name="${command_entry%%:*}"
        local command="${command_entry#*:}"

        case $step_name in
            check_*)
                if ! check_condition "$step_name" "$command"; then
                    result=1
                    break
                fi
                ;;
            *)
                if ! run_step "$step_name" "$command"; then
                    result=1
                    break
                fi
                ;;
        esac
    done

    return $result
}

# Функция проверки специфичных условий
perform_specific_checks() {
    local result=0

    # Проверка наличия необходимых команд
    for cmd in docker git; do
        if command -v "$cmd" &> /dev/null; then
            log_info "✓ Команда $cmd доступна"
        else
            log_error "Команда $cmd не найдена"
            result=1
        fi
    done

    return $result
}

# Функция вывода отчета
show_summary() {
    log_info "=== Развертывание завершено успешно ==="
    log_info "Приложение Dashy доступно по адресу: http://127.0.0.1:${LOCAL_PORT}"

    local compose_cmd
    if command -v docker-compose &> /dev/null; then
        compose_cmd="docker-compose"
    else
        compose_cmd="docker compose"
    fi

    log_info "Для просмотра логов: docker logs $CONTAINER_NAME"
    log_info "Для остановки: $compose_cmd down"
    log_info "Для перезапуска: $compose_cmd restart"

    echo ""
    log_info "Текущее состояние контейнеров:"
    $compose_cmd ps
}

main() {
    log_info "Начало выполнения скрипта развертывания Dashy"

    if ! perform_specific_checks; then
        log_error "Предварительные проверки не пройдены"
        return 1
    fi

    if execute_commands; then
        show_summary
        return 0
    else
        log_error "Развертывание завершено с ошибками"

        # Дополнительная диагностика
        if docker inspect "$CONTAINER_NAME" &> /dev/null; then
            log_info "Логи контейнера:"
            docker logs "$CONTAINER_NAME" 2>/dev/null || true
        fi

        return 1
    fi
}

# Обработка аргументов командной строки
case "${1:-}" in
    "--help" | "-h")
        echo "Скрипт развертывания приложения Dashy"
        echo "Использование: $0 [OPTIONS]"
        echo "Опции:"
        echo "  -h, --help    Показать эту справку"
        echo "  -v, --verbose Подробный вывод"
        echo ""
        echo "Выполняемые шаги:"
        for command_entry in "${commands[@]}"; do
            echo "  - ${command_entry%%:*}"
        done
        exit 0
        ;;
    "--verbose" | "-v")
        set -x
        main
        exit $?
        ;;
    *)
        main
        exit $?
        ;;
esac