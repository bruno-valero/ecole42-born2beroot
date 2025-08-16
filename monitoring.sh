#!/bin/bash

# ARCH
architecture="$(uname -m) | Debian@$(uname -r)"

# CPU PHYSICAL
cpuf=$(grep "physical id" /proc/cpuinfo | wc -l)

# CPU VIRTUAL
cpuv=$(grep "processor" /proc/cpuinfo | wc -l)

# RAM
ram_total=$(free --mega | awk '$1 == "Mem:" {print $2}')
ram_use=$(free --mega | awk '$1 == "Mem:" {print $3}')
ram_percent=$(free --mega | awk '$1 == "Mem:" {printf("%.2f"), $3/$2*100}')

# DISK
disk_total=$(df -m | grep "/dev/" | grep -v "/sda1" | awk '{disk_total += $2} END {printf ("%.1fGb\n"), disk_total/1024}')
disk_use=$(df -m | grep "/dev/" | grep -v "/sda1" | awk '{disk_usage += $3} END {printf "%.2f", disk_usage/1024}')
disk_percent=$(df -m | grep "/dev/" | grep -v "/sda1" | awk '{disk_usage += $3} {disk_total+= $2} END {printf("%d"), (disk_usage/disk_total)*100}')

# CPU LOAD
cpu_fin=$(mpstat | awk '/all/ {printf "%.2f%%", 100 - $13}')

# LAST BOOT
last_boot=$(who -b | awk '$1 == "system" {print $3 " " $4}')

# LVM USE
logical_volume_manager_use=$(if [ $(lsblk | grep "lvm" | wc -l) ]; then echo yes; else echo no; fi)

# TCP CONNEXIONS
tcp_connections=$(ss -ta | grep ESTAB | wc -l)

# USER LOG
logged_users=$(users | wc -w)

# NETWORK
ip=$(hostname -I)
mac=$(ip link | awk '/link\/ether/ {print $2}')

# SUDO
cmnd=$(journalctl _COMM=sudo | grep COMMAND | wc -l)

message="
	Architecture: $architecture
	CPU physical: $cpuf
	vCPU: $cpuv
	Memory Usage: $ram_use/${ram_total}MB ($ram_percent%)
	Disk Usage: $disk_use/${disk_total} ($disk_percent%)
	Processor Usage: $cpu_fin
	Last boot: $last_boot
	LVM use: $logical_volume_manager_use
	Connections TCP: $tcp_connections= ESTABLISHED
	User log: $logged_users
	Network: IP $ip ($mac)
	Sudo: $cmnd cmd"

header="
    Broadcast message from $(whoami)@$(hostname) ($(tty)) at $(date +"%H:%M")..."


full_message="$header

$message

"

if [ ! -f /tmp/writed_script ]; then
	script -q -c "echo \"$full_message .\" | sudo -n tee /etc/issue > /dev/null" /dev/null
	touch /tmp/writed_script
fi

for TTY in /dev/pts/* /dev/tty[1-6]; do
    if [ -w "$TTY" ]; then
        printf "%s\n" "$full_message" > "$TTY"
    fi
done
