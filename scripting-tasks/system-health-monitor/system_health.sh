
#!/bin/bash

# ==========================================
# Linux System Health Monitoring
# AccuKnox DevOps Assessment
# ==========================================

LOG_FILE="health_report.log"

echo "=========================================="
echo "       LINUX SYSTEM HEALTH REPORT"
echo "=========================================="

echo "Date: $(date)"
echo "Hostname: $(hostname)"
echo "Uptime: $(uptime -p)"

echo ""
echo "---------- CPU INFORMATION ----------"

CPU_LOAD=$(awk '{print $1, $2, $3}' /proc/loadavg)

echo "CPU Load Average: $CPU_LOAD"

echo ""
echo "---------- MEMORY INFORMATION ----------"

free -h

TOTAL_MEM=$(free -m | awk '/Mem:/ {print $2}')
USED_MEM=$(free -m | awk '/Mem:/ {print $3}')

if [ "$TOTAL_MEM" -gt 0 ]; then
    MEM_USAGE=$((USED_MEM * 100 / TOTAL_MEM))
else
    MEM_USAGE=0
fi

echo "Memory Usage: ${MEM_USAGE}%"

if [ "$MEM_USAGE" -gt 80 ]; then
    echo "WARNING: High memory usage!"
else
    echo "Memory Status: HEALTHY"
fi

echo ""
echo "---------- DISK INFORMATION ----------"

df -h /

DISK_USAGE=$(df / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "Root Disk Usage: ${DISK_USAGE}%"

if [ "$DISK_USAGE" -gt 80 ]; then
    echo "WARNING: High disk usage!"
else
    echo "Disk Status: HEALTHY"
fi

echo ""
echo "---------- TOP 5 PROCESSES ----------"

ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

echo ""
echo "=========================================="
echo "       HEALTH CHECK COMPLETED"
echo "=========================================="

{
    echo "=========================================="
    echo "SYSTEM HEALTH REPORT"
    echo "Date: $(date)"
    echo "Hostname: $(hostname)"
    echo "Uptime: $(uptime -p)"
    echo "CPU Load: ${CPU_LOAD}"
    echo "Memory Usage: ${MEM_USAGE}%"
    echo "Disk Usage: ${DISK_USAGE}%"
    echo "------------------------------------------"
} >> "$LOG_FILE"

echo ""
echo "Report saved to: $LOG_FILE"
