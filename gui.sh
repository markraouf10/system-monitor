#!/bin/bash

LOGFILE="system_log.txt"

############################
# METRIC FUNCTIONS
############################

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

get_cpu_temp() {
    if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
        temp=$(cat /sys/class/thermal/thermal_zone0/temp)
        echo "$((temp / 1000))°C"
    else
        echo "N/A"
    fi
}

get_load() {
    uptime | awk -F'load average:' '{print $2}' | sed 's/^ //'
}


############################
# GUI LOOP
############################

while true; do
    choice=$(zenity --list \
        --title="System Monitor GUI" \
        --column="Options" \
        "View CPU Usage" \
        "View RAM Usage" \
        "View Disk Usage" \
        "Run Full Check + Alerts" \
        "View Logs" \
        "Exit")

    case "$choice" in

        "View CPU Usage")
            cpu=$(get_cpu_value)
            zenity --info \
                --title="CPU Status" \
                --text="CPU Usage: $cpu%"
            ;;

        "View RAM Usage")
            ram=$(get_ram_value)
            zenity --info \
                --title="RAM Status" \
                --text="RAM Usage: $ram%"
            ;;

        "View Disk Usage")
            disk=$(get_disk_value)
            zenity --info \
                --title="Disk Status" \
                --text="Disk Usage: $disk%"
            ;;

        "Run Full Check + Alerts")
            cpu=$(get_cpu_value)
            ram=$(get_ram_value)
            disk=$(get_disk_value)
            temp=$(get_cpu_temp)
            load=$(get_load)



            {
                echo "==== $(date) ===="
                echo "CPU: $cpu%"
                echo "CPU Temp: $temp"
                echo "RAM: $ram%"
                echo "Disk: $disk%"
                echo "Load Avg: $load"
                echo ""
            } >> "$LOGFILE"

            msg="CPU Usage: $cpu%\nCPU Temperature: $temp\nRAM Usage: $ram%\nDisk Usage: $disk%\nLoad Average: $load"
            alert=""

            if [ "$cpu" -gt 80 ]; then
                alert="$alert\n⚠ High CPU Usage!"
            fi

            if [ "$ram" -gt 80 ]; then
                alert="$alert\n⚠ High RAM Usage!"
            fi

            if [ "$disk" -gt 90 ]; then
                alert="$alert\n⚠ Disk Almost Full!"
            fi

            if [ -z "$alert" ]; then
                zenity --info \
                    --title="System Status (OK)" \
                    --text="$msg"
            else
                zenity --warning \
                    --title="System Alerts" \
                    --text="$msg\n\nALERTS:$alert"
            fi
            ;;

        "View Logs")
            if [ -s "$LOGFILE" ]; then
                zenity --text-info \
                    --title="System Logs" \
                    --filename="$LOGFILE" \
                    --width=700 \
                    --height=400
            else
                zenity --info \
                    --title="Logs" \
                    --text="Log file is empty."
            fi
            ;;

        "Exit"|"")
            exit 0
            ;;
    esac
done
