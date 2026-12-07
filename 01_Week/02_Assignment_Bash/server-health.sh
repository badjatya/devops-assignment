
#!/bin/bash

# Server Monitoring Script

# -------------------------------
# Configuration
# -------------------------------

LOG_FILE="$1"

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80

BACKEND_URL="${BACKEND_URL:-http://127.0.0.1:3000/health}"

CRITICAL_FAILURE=0

# -------------------------------
# Validate input
# -------------------------------

if [[ $# -ne 1 || -z "$LOG_FILE" ]]; then
    echo "Usage: $0 <log_file_path>"
    exit 2
fi

LOG_DIR=$(dirname "$LOG_FILE")

if [[ ! -d "$LOG_DIR" ]]; then
    echo "Error: Log directory does not exist: $LOG_DIR"
    exit 2
fi

if [[ -e "$LOG_FILE" && ! -f "$LOG_FILE" ]]; then
    echo "Error: Log path must be a regular file."
    exit 2
fi

if ! touch "$LOG_FILE" 2>/dev/null || [[ ! -w "$LOG_FILE" ]]; then
    echo "Error: Cannot write to log file: $LOG_FILE"
    exit 2
fi

# -------------------------------
# Logging function
# -------------------------------

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# -------------------------------
# CPU monitoring
# -------------------------------

read_cpu() {
    awk '/^cpu / {
        idle = $5 + $6
        total = 0
        for (i = 2; i <= NF; i++) total += $i
        print total, idle
    }' /proc/stat
}

read -r TOTAL1 IDLE1 < <(read_cpu)
sleep 1
read -r TOTAL2 IDLE2 < <(read_cpu)

CPU_USAGE=$(awk -v t1="$TOTAL1" -v t2="$TOTAL2" \
    -v i1="$IDLE1" -v i2="$IDLE2" \
    'BEGIN {
        if (t2 <= t1) print 0
        else printf "%.1f", 100 * (1 - (i2-i1)/(t2-t1))
    }')

log "CPU Usage: ${CPU_USAGE}%"

if awk -v usage="$CPU_USAGE" -v limit="$CPU_THRESHOLD" \
    'BEGIN { exit !(usage > limit) }'; then
    log "WARNING: CPU usage exceeded ${CPU_THRESHOLD}%"
fi

# -------------------------------
# Memory monitoring
# -------------------------------

MEMORY_USAGE=$(free | awk '/Mem:/ {
    if ($2 > 0) printf "%.1f", ($3/$2)*100
    else print 0
}')

log "Memory Usage: ${MEMORY_USAGE}%"

if awk -v usage="$MEMORY_USAGE" -v limit="$MEMORY_THRESHOLD" \
    'BEGIN { exit !(usage > limit) }'; then
    log "WARNING: Memory usage exceeded ${MEMORY_THRESHOLD}%"
fi

# -------------------------------
# Disk monitoring
# -------------------------------

DISK_USAGE=$(df -P / | awk 'NR==2 {
    gsub("%", "", $5)
    print $5
}')

log "Disk Usage: ${DISK_USAGE}%"

if (( DISK_USAGE > DISK_THRESHOLD )); then
    log "WARNING: Disk usage exceeded ${DISK_THRESHOLD}%"
fi

# -------------------------------
# NGINX monitoring
# -------------------------------

if systemctl is-active --quiet nginx; then
    log "NGINX: RUNNING"
else
    log "CRITICAL: NGINX is NOT running"
    CRITICAL_FAILURE=1
fi

# -------------------------------
# Port monitoring
# -------------------------------

check_port() {
    PORT=$1

    if ss -lnt | awk -v port=":$PORT" \
        '$4 ~ (port "$") { found=1 } END { exit !found }'; then
        log "Port $PORT: LISTENING"
    else
        log "CRITICAL: Port $PORT is NOT listening"
        CRITICAL_FAILURE=1
    fi
}

check_port 80
check_port 443

# -------------------------------
# Backend monitoring
# -------------------------------

if curl -fsS --max-time 5 "$BACKEND_URL" >/dev/null 2>&1; then
    log "Backend: RESPONDING ($BACKEND_URL)"
else
    log "CRITICAL: Backend is NOT responding ($BACKEND_URL)"
    CRITICAL_FAILURE=1
fi

# -------------------------------
# Final status
# -------------------------------

if (( CRITICAL_FAILURE == 1 )); then
    log "FINAL STATUS: FAILED - Critical checks detected"
    exit 1
else
    log "FINAL STATUS: HEALTHY - All critical checks passed"
    exit 0
fi
