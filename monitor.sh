#!/bin/bash

LOGFILE="system_log.txt"
REPORT="system_report.md"

get_cpu() {
    cpu_idle=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}')
    cpu_used=$(echo "100 - $cpu_idle" | bc)
}

get_ram() {
    total=$(free -m | awk '/Mem:/ {print $2}')
    used=$(free -m | awk '/Mem:/ {print $3}')
    ram_used=$(( used * 100 / total ))
}

get_disk() {
    disk=$(df -h / | awk 'NR==2 {print $5}')
}

get_load() {
    load=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}')
}

log_metrics() {
    {
        echo "==== $(date) ===="
        echo "CPU: ${cpu_used}%"
        echo "RAM: ${ram_used}%"
        echo "Disk: ${disk}"
        echo "Load: ${load}"
        echo ""
    } >> "$LOGFILE"
}

generate_report() {
    {
        echo "#  System Monitoring Report"
        echo ""
        echo "**Generated on:** $(date)"
        echo ""
        echo "##  Latest Metrics"
        echo "- CPU Usage: ${cpu_used}%"
        echo "- RAM Usage: ${ram_used}%"
        echo "- Disk Usage: ${disk}"
        echo "- Load Average: ${load}"
        echo ""
        echo "##  Historical Logs"
        echo '```'
        cat "$LOGFILE"
        echo '```'
    } > "$REPORT"
}

while true; do
    get_cpu
    get_ram
    get_disk
    get_load
    log_metrics
    generate_report
    sleep 5
done
