#!/bin/bash

LOGFILE="system_log.txt"

get_cpu_value() {
    raw=$(top -bn1 | grep "Cpu(s)" | sed "s/,/ /g")
    idle=$(echo "$raw" | awk '{for(i=1;i<=NF;i++) if($i=="id") print $(i-1)}')
    idle=${idle%\%}
    used=$(echo "100 - $idle" | bc)
    printf "%.0f\n" "$used"
}

get_ram_value() {
    total=$(free -m | awk '/Mem:/ {print $2}')
    used=$(free -m | awk '/Mem:/ {print $3}')
    echo $(( used * 100 / total ))
}

get_disk_value() {
    df -h | awk '$NF=="/"{print $5}' | tr -d '%'
}

get_load() {
    uptime | awk -F'load average:' '{print $2}' | sed 's/^ //'
}

while true; do
    choice=$(dialog --clear --stdout --title "System Monitor (Dialog)" \
        --menu "Choose an option:" 15 50 6 \
        1 "View CPU Usage" \
        2 "View RAM Usage" \
        3 "View Disk Usage" \
        4 "Run Full Check + Alerts" \
        5 "View Logs" \
        6 "Exit")

    case "$choice" in
        1)
            cpu=$(get_cpu_value)
            dialog --msgbox "CPU Usage: $cpu%" 6 40
            ;;
        2)
            ram=$(get_ram_value)
            dialog --msgbox "RAM Usage: $ram%" 6 40
            ;;
        3)
            disk=$(get_disk_value)
            dialog --msgbox "Disk Usage: $disk%" 6 40
            ;;
        4)
            cpu=$(get_cpu_value)
            ram=$(get_ram_value)
            disk=$(get_disk_value)
            load=$(get_load)

            {
                echo "==== $(date) ===="
                echo "CPU: $cpu%"
                echo "RAM: $ram%"
                echo "Disk: $disk%"
                echo "Load Avg: $load"
                echo ""
            } >> "$LOGFILE"

            msg="CPU: $cpu%\nRAM: $ram%\nDisk: $disk%\nLoad Avg: $load"

            dialog --msgbox "$msg" 10 50
            ;;
        5)
            dialog --textbox "$LOGFILE" 20 70
            ;;
        6|*)
            clear
            exit 0
            ;;
    esac
done
