#!/bin/bash
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[0;37m'
NC='\033[0m'

red_gradient=(
    '\033[38;5;52m' '\033[38;5;88m' '\033[38;5;124m' '\033[38;5;160m'
    '\033[38;5;196m' '\033[38;5;203m' '\033[38;5;204m' '\033[38;5;210m' '\033[38;5;217m'
)
pastel_gradient=(
    '\033[38;5;229m' '\033[38;5;223m' '\033[38;5;218m' '\033[38;5;211m'
    '\033[38;5;206m' '\033[38;5;205m' '\033[38;5;204m' '\033[38;5;183m' '\033[38;5;225m' '\033[38;5;255m'
)
USER_HOST=$(whoami)@$(hostname)
OS=$(grep PRETTY_NAME /etc/os-release | cut -d "=" -f 2 | tr -d '"')
KERNEL=$(uname -r)
UPTIME=$(uptime -p | sed 's/up //' | awk '{for(i=1;i<=NF;i++){if($i ~ /hour/) {printf "%sh", $(i-1)} else if($i ~ /minute/) {printf ", %sm", $(i-1)}}} END{print ""}')
SHELL_NAME=$(basename $SHELL)

PACKAGES=$(pacman -Q | wc -l)
RAM_USED=$(free | awk '/^Mem:/ {printf "%d", ($3/$2)*100 }' 2>/dev/null || echo 0)
CPU_USED=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}' | cut -d '.' -f 1)
DISK_USED=$(df --output=pcent / | tail -1 | tr -dc '0-9' || echo 0)

RAM_INFO=$(free -h | awk '/^Mem:/ {print $3 " / " $2}')
DISK_FREE=$(df -h / | awk 'NR==2 {print $4 " free"}')

CPU_TEMP=$(sensors | grep -m1 'Tctl' | awk '{print $2}')
MB_TEMP=$(sensors | grep -m1 'temp1' | awk '{print $2}')
GPU1_TEMP=$(sensors amdgpu-pci-0700 2>/dev/null | grep 'edge' | awk '{print $2}')
GPU0_TEMP=$(sensors amdgpu-pci-0300 2>/dev/null | grep 'amdgpu-pci-0300' -A10 | grep 'edge' | awk '{print $2}' | grep -E '^[+0-9]' || echo 'No')
clear

tempInfo=(
"CPU:            $CPU_TEMP "
"Motherboard:    $MB_TEMP  "
"Discrete GPU:   $GPU0_TEMP"
"Integrated GPU: $GPU1_TEMP"
)


mapfile -t ascii < /home/dima/Documents/ascii1.txt
mapfile -t welcome < /home/dima/Documents/welcomeText.txt

info=(
"User:      $USER_HOST"
"OS:        $OS"
"Kernel:    $KERNEL"
"Shell:     $SHELL_NAME"
"Packages:  $PACKAGES"
"Uptime:    $UPTIME"
"RAM:       $RAM_INFO"
"Disk:      $DISK_FREE"
)

echo ""
num_colors=${#red_gradient[@]}
welcome_height=${#welcome[@]}

for ((i=0; i<welcome_height; i++)); do
    art_color="${red_gradient[$((i * num_colors / (welcome_height>0?welcome_height:1)))]}"
    printf "  ${art_color}%s${NC}\n" "${welcome[i]}"
done
echo ""

height=10

max_lines=${#ascii[@]}
[ ${#info[@]} -gt $max_lines ] && max_lines=${#info[@]}

values=($DISK_USED $RAM_USED $CPU_USED )
gradients=(red_gradient pastel_gradient red_gradient pastel_gradient)

barThreshold=10
textThreshold=21
barCount=3
tempInfoThreshold=25

labels=("DISK" "RAM" "CPU")

for ((i=0; i<max_lines; i++)); do

    left="${ascii[i]:-}"
    right="${info[i]:-}"

    red_color_index=$(( i * ${#red_gradient[@]} / (max_lines>0?max_lines:1) ))
    pastel_color_index=$(( i * ${#pastel_gradient[@]} / (max_lines>0?max_lines:1) ))
    
    bar_index=$(( i - barThreshold ))

    art_color="${red_gradient[red_color_index]:-${red_gradient[-1]}}"
    info_color="${pastel_gradient[pastel_color_index]:-${pastel_gradient[-1]}}"

    if (( bar_index >= 0 )); then
       bar_color="${pastel_gradient[$(( bar_index * ${#pastel_gradient[@]} / height))]}"
    else
       bar_color="${pastel_gradient[0]}"
    fi
  
    bar_string=""
    barDone=1

    label_string=""
    if (( i >= barThreshold && i < barThreshold + height )); then
        for (( p=0;p<barCount;p++ )); do

            bar_height=$(( values[$p] * height / 100 ))
            row=$(( i - barThreshold ))
            if (( bar_height >= (height - row) )); then
                bar_string+=" ▆▆▆     "
            else
                bar_string+=" ▁▁▁     "
            fi
        done
        barDone=0
    fi
    if (( i == textThreshold )); then
       for (( p=0;p<barCount;p++ )); do
          label_string+="${labels[p]}: ${values[p]}% "
       done
    fi
    info_temp=""
    if (( i >= tempInfoThreshold && i < tempInfoThreshold + ${#tempInfo[@]} )); then
        index=$(( i - tempInfoThreshold ))
        info_temp="${tempInfo[$index]}"
    else
        info_temp=""
    fi
    printf "${art_color}%-30s${info_color}%2s${bar_color}%s${art_color}%s${pastel_color[0]}\n" "$left" "$right" "$bar_string" "$label_string$info_temp"
done
echo ""
echo ""