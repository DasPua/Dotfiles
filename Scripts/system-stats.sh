#!/bin/bash
# system-stats.sh — CPU, RAM, GPU usage + temp for waybar custom/system
# Requires: nvidia-smi, sensors (lm_sensors)

# CPU usage
CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print int($2)}')

# RAM usage
RAM_USED=$(free -m | awk '/Mem:/ {print $3}')
RAM_TOTAL=$(free -m | awk '/Mem:/ {print $2}')
RAM_PCT=$(free | awk '/Mem:/ {printf "%d", $3/$2*100}')
RAM="${RAM_PCT}%"

# GPU usage + temp via nvidia-smi
GPU_INFO=$(nvidia-smi --query-gpu=utilization.gpu,temperature.gpu --format=csv,noheader,nounits 2>/dev/null)
GPU_USE=$(echo "$GPU_INFO" | awk -F', ' '{print $1}')
GPU_TEMP=$(echo "$GPU_INFO" | awk -F', ' '{print $2}')

# CPU temp via sensors
CPU_TEMP=$(sensors 2>/dev/null | awk '/Package id 0|Tctl/ {gsub(/[^0-9.]/, "", $NF); print int($NF); exit}')

# Fallback if sensors not available
[[ -z "$CPU_TEMP" ]] && CPU_TEMP="N/A"
[[ -z "$GPU_USE" ]]  && GPU_USE="N/A"
[[ -z "$GPU_TEMP" ]] && GPU_TEMP="N/A"

TEXT="󰻠 ${CPU}%  󰑭 ${RAM}  󰢮 ${GPU_USE}%"
TOOLTIP="󰻠 CPU: ${CPU}%  |  󰔏 Temp: ${CPU_TEMP}°C\n󰢮 GPU: ${GPU_USE}%  |  󰔏 Temp: ${GPU_TEMP}°C\n󰑭 RAM: ${RAM_PCT}%  |  ${RAM_USED}MB / ${RAM_TOTAL}MB"
echo "{\"text\": \"$TEXT\", \"tooltip\": \"$TOOLTIP\"}"
