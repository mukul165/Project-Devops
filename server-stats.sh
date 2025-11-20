#!/usr/bin/env bash

# server-stats.sh
# Basic server performance stats: CPU, memory, disk, top processes

set -euo pipefail

echo "==================== Server Performance Stats ===================="
echo "Hostname      : $(hostname)"
echo "Date & Time   : $(date)"
echo "Uptime        : $(uptime -p)"
echo "------------------------------------------------------------------"

########################
# Total CPU usage
########################
echo ""
echo ">> CPU Usage (overall):"

# Using top in batch mode, taking the first CPU summary line
# Works on most Linux distributions
CPU_LINE=$(COLUMNS=512 top -bn1 | grep "Cpu(s)" || true)

if [[ -n "$CPU_LINE" ]]; then
    # Extract the 'id' (idle) value and compute usage = 100 - idle
    # Cpu(s):  3.2%us,  1.0%sy,  0.0%ni, 95.2%id,  0.5%wa,  0.0%hi,  0.1%si,  0.0%st
    IDLE=$(echo "$CPU_LINE" | sed -E 's/.*, *([0-9.]+)%id.*/\1/')
    CPU_USAGE=$(awk -v idle="$IDLE" 'BEGIN { printf("%.1f", 100 - idle) }')
    echo "Total CPU Usage : $CPU_USAGE %"
    echo "Raw line        : $CPU_LINE"
else
    echo "Could not determine CPU usage (no 'Cpu(s)' line from top)."
fi

########################
# Total memory usage
########################
echo ""
echo ">> Memory Usage (RAM):"

# Use 'free -m' for MB, parse total/used/free and percentage
if command -v free >/dev/null 2>&1; then
    # 'free -m' output example:
    #              total        used        free      shared  buff/cache   available
    # Mem:           991         126         229          11         635         693
    read -r _ total used free shared buff_cache available < <(free -m | awk '/^Mem:/ {print $1, $2, $3, $4, $5, $6, $7}')
    PERCENT_USED=$(awk -v u="$used" -v t="$total" 'BEGIN { if(t>0) printf("%.1f", (u/t)*100); else print "0.0"; }')
    PERCENT_FREE=$(awk -v f="$free" -v t="$total" 'BEGIN { if(t>0) printf("%.1f", (f/t)*100); else print "0.0"; }')

    echo "Total Memory   : ${total} MB"
    echo "Used Memory    : ${used} MB (${PERCENT_USED} %)"
    echo "Free Memory    : ${free} MB (${PERCENT_FREE} %)"
    echo "Buff/Cache     : ${buff_cache} MB"
    echo "Available      : ${available} MB"
else
    echo "'free' command not found; cannot show memory usage."
fi

########################
# Total disk usage
########################
echo ""
echo ">> Disk Usage (all mounted filesystems):"

# Use 'df -h' for human readable values
if command -v df >/dev/null 2>&1; then
    echo ""
    df -h --total | awk '
        BEGIN { printf "%-25s %-10s %-10s %-8s %-10s\n", "Filesystem", "Size", "Used", "Use%", "Mounted on" }
        /^Filesystem/ { next }  # skip header (we print our own)
        NF>0 {
            if ($1 == "total") {
                total_size=$2; total_used=$3; total_usep=$5;
            }
            printf "%-25s %-10s %-10s %-8s %-10s\n", $1, $2, $3, $5, $6
        }
        END {
            if (total_size != "") {
                print "------------------------------------------------------------------"
                printf "%-25s %-10s %-10s %-8s %-10s\n", "TOTAL", total_size, total_used, total_usep, "-"
            }
        }'
else
    echo "'df' command not found; cannot show disk usage."
fi

########################
# Top 5 processes by CPU
########################
echo ""
echo ">> Top 5 processes by CPU usage:"

# Use ps to get non-header lines sorted by %CPU, descending
if command -v ps >/dev/null 2>&1; then
    # Columns: PID, USER, %CPU, %MEM, COMMAND
    ps -eo pid,user,pcpu,pmem,comm --sort=-pcpu \
        | head -n 6 \
        | awk 'NR==1 {printf "%-8s %-12s %-8s %-8s %-s\n", $1,$2,$3,$4,$5; next}
               {printf "%-8s %-12s %-8s %-8s %-s\n", $1,$2,$3,$4,$5}'
else
    echo "'ps' command not found; cannot show top CPU processes."
fi

########################
# Top 5 processes by Memory
########################
echo ""
echo ">> Top 5 processes by Memory usage:"

if command -v ps >/dev/null 2>&1; then
    ps -eo pid,user,pcpu,pmem,comm --sort=-pmem \
        | head -n 6 \
        | awk 'NR==1 {printf "%-8s %-12s %-8s %-8s %-s\n", $1,$2,$3,$4,$5; next}
               {printf "%-8s %-12s %-8s %-8s %-s\n", $1,$2,$3,$4,$5}'
else
    echo "'ps' command not found; cannot show top memory processes."
fi

echo ""
echo "======================== End of Report ==========================="
