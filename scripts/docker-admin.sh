#!/bin/bash

# Docker Infrastructure Administration Script
# Version: 3.0 - Unified management with enhanced safety
# Usage: ./docker-admin.sh [command] [service] OR ./docker-admin.sh (interactive)

set -euo pipefail

# Configuration
DOCKER_ROOT="$HOME/docker"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="$DOCKER_ROOT/logs"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Initialize
mkdir -p "$LOG_DIR"

# Service definitions with metadata
declare -A SERVICES=(
    [1]="homeassistant:Home Assistant:critical:homeassistant/config"
    [2]="zigbee2mqtt:Zigbee2MQTT:critical:zigbee2mqtt/data"
    [3]="mosquitto:MQTT Broker:critical:mosquitto/config:mosquitto/data"
    [4]="portainer:Portainer:infrastructure:portainer_data"
    [5]="wiki:Wiki.js:standard:wiki/data"
    [6]="n8n:N8N Automation:standard:n8n/data"
    [7]="plex:Plex Media Server:standard:plex/config"
    [8]="mediastack:Media Stack:standard:mediastack/config"
)

# Critical services (auto-restart enabled)
SYSTEMD_CRITICAL=("homeassistant" "mosquitto" "portainer")

# Logging
log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    case "$level" in
        "INFO")  echo -e "${GREEN}[INFO]${NC}  $timestamp - $message" ;;
        "WARN")  echo -e "${YELLOW}[WARN]${NC}  $timestamp - $message" ;;
        "ERROR") echo -e "${RED}[ERROR]${NC} $timestamp - $message" ;;
        "DEBUG") echo -e "${BLUE}[DEBUG]${NC} $timestamp - $message" ;;
    esac

    echo "$timestamp [$level] $message" >> "$LOG_DIR/docker-admin-$(date +%Y-%m-%d).log"
}

# =============================================================================
# SAFETY FUNCTIONS
# =============================================================================

check_system_resources() {
    log "DEBUG" "Checking system resources..."

    # Memory check
    local memory_usage=$(free | awk 'NR==2{printf "%.1f", $3*100/($3+$4)}')
    if (( $(echo "$memory_usage > 80.0" | bc -l) )); then
        log "WARN" "High memory usage: ${memory_usage}%"
    fi

    # Disk space check (require >2GB free)
    local disk_free=$(df "$DOCKER_ROOT" | awk 'NR==2 {print $4}')
    local disk_free_gb=$((disk_free / 1024 / 1024))
    if [ "$disk_free_gb" -lt 2 ]; then
        log "ERROR" "Insufficient disk space: ${disk_free_gb}GB free"
        return 1
    fi

    # Docker daemon health
    if ! docker system info >/dev/null 2>&1; then
        log "ERROR" "Docker daemon is not healthy"
        return 1
    fi

    log "INFO" "System resources OK"
    return 0
}

validate_service_config() {
    local service="$1"
    local service_dir="$DOCKER_ROOT/$service"

    if [[ ! -d "$service_dir" ]] || [[ ! -f "$service_dir/docker-compose.yml" ]]; then
        log "ERROR" "Service directory or compose file missing: $service_dir"
        return 1
    fi

    # Validate docker-compose.yml syntax
    if ! (cd "$service_dir" && docker-compose config >/dev/null 2>&1); then
        log "ERROR" "Invalid docker-compose.yml in $service"
        return 1
    fi

    log "INFO" "Configuration validated for $service"
    return 0
}

safe_service_operation() {
    local operation="$1"
    local service="$2"

    log "INFO" "Starting $operation operation for $service"

    # Pre-operation checks
    check_system_resources || return 1
    validate_service_config "$service" || return 1

    local service_dir="$DOCKER_ROOT/$service"
    cd "$service_dir" || return 1

    case "$operation" in
        "start")
            docker-compose up -d && sleep 5
            ;;
        "stop")
            timeout 30s docker-compose down || docker-compose kill
            ;;
        "restart")
            docker-compose restart && sleep 5
            ;;
    esac

    log "INFO" "Completed $operation for $service"
    return 0
}

# =============================================================================
# INTERACTIVE MENU
# =============================================================================

print_header() {
    clear
    echo -e "${BLUE}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║       ${GREEN}🐳 Docker Infrastructure Admin v3.0${BLUE}            ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════════════╝${NC}"
    echo
}

select_service() {
    echo -e "${CYAN}Available Services:${NC}"

    for key in $(echo "${!SERVICES[@]}" | tr ' ' '\n' | sort -n); do
        local service_info="${SERVICES[$key]}"
        IFS=':' read -r service_name display_name priority _ <<< "$service_info"

        local status_icon="❌"
        local container_count=$(docker ps --filter "label=com.docker.compose.project=$service_name" | wc -l)

        if [ "$container_count" -gt 1 ]; then
            status_icon="✅"
        fi

        printf "${GREEN}%2d${NC}. %s %-25s ${CYAN}(%s)${NC}\n" \
            "$key" "$status_icon" "$display_name" "$service_name"
    done

    echo -e "${YELLOW}Select service [1-${#SERVICES[@]}]:${NC} "
    read -r choice

    if [[ -n "${SERVICES[$choice]:-}" ]]; then
        local service_info="${SERVICES[$choice]}"
        IFS=':' read -r service_name _ _ _ <<< "$service_info"
        echo "$service_name"
    fi
}

main_menu() {
    while true; do
        print_header

        echo -e "${GREEN}Main Menu:${NC}"
        echo -e "${GREEN}1${NC}. 🚀 Start Services"
        echo -e "${GREEN}2${NC}. 🛑 Stop Services"
        echo -e "${GREEN}3${NC}. 🔄 Restart Services"
        echo -e "${GREEN}4${NC}. 📊 System Status"
        echo -e "${GREEN}0${NC}. 🚪 Exit"

        echo -e "${YELLOW}Select option:${NC} "
        read -r choice

        case $choice in
            1|2|3)
                local operation="start"
                [[ $choice == 2 ]] && operation="stop"
                [[ $choice == 3 ]] && operation="restart"

                local service=$(select_service)
                if [[ -n "$service" ]]; then
                    safe_service_operation "$operation" "$service"
                    echo -e "${YELLOW}Press Enter to continue...${NC}"
                    read -r
                fi
                ;;
            4)
                docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
                echo -e "${YELLOW}Press Enter to continue...${NC}"
                read -r
                ;;
            0)
                echo -e "${GREEN}Goodbye!${NC}"
                exit 0
                ;;
        esac
    done
}

# =============================================================================
# CLI MODE
# =============================================================================

command_line_mode() {
    local command="$1"
    local service="${2:-}"

    case "$command" in
        "start"|"stop"|"restart")
            if [[ -z "$service" ]]; then
                log "ERROR" "Service name required"
                exit 1
            fi
            safe_service_operation "$command" "$service"
            ;;
        "status")
            docker ps
            ;;
        "help"|"--help"|"-h")
            cat << EOF
Docker Infrastructure Administration Script v3.0

USAGE:
    $0                      # Interactive mode
    $0 COMMAND SERVICE      # Command line mode

COMMANDS:
    start SERVICE           Start a service
    stop SERVICE            Stop a service
    restart SERVICE         Restart a service
    status                  Show system status

EXAMPLES:
    $0                      # Interactive menu
    $0 start plex           # Start Plex
    $0 restart mediastack   # Restart media stack
EOF
            ;;
        *)
            log "ERROR" "Unknown command: $command"
            exit 1
            ;;
    esac
}

# =============================================================================
# MAIN
# =============================================================================

main() {
    log "INFO" "Docker Admin v3.0 started"

    if [[ $# -eq 0 ]]; then
        main_menu
    else
        command_line_mode "$@"
    fi
}

main "$@"
