#!/bin/bash

# Проверяет наличие прав
check_privileges() {
	if (( EUID != 0 )); then
		die "Access denied (no permission)"
	fi
	return 0
}

# Завершает скрипт с указанной ошибкой
die() {
	local message="${1:-Unknown error}"
	echo "[ERROR] $message" >&2
	exit 1
}

# Проверяет наличие программ. Принимает список аргументов
check_tool() {
	local missing=()
	local prog
	for prog in "$@"; do
		if ! command -v "$prog" &>/dev/null; then
			missing+=("$prog")
		fi
	done
	if (( ${#missing[@]} > 0 )); then
		echo "[ERROR] Missing programs: ${missing[*]}" >&2
		echo "[ERROR] Install them using apt install" >&2
		exit 1
	fi
}

# Пишет содержимое блока в отчет
write_section() {
	local header="$1"
	local tmp_file="$2"
	local filename="$3"
	if [[ ! -r "$tmp_file" ]]; then
		die "Source file not found or unreadable: $tmp_file"
	fi
	{
		echo "======================================"
		echo "$header"
		echo "======================================"
		sed 's/^/  /' "$tmp_file"
	} >> "$filename"
}

log_run() {
	local timestamp=$(date '+%d.%m.%Y %H:%M:%S')
	echo "$timestamp (МСК) | $SCRIPT_VERSION" >> "$REPORT_FILE"
}

usage() {
	cat <<-EOF
		Usage: $(basename "$0") [-h] [report_file]

		Collects information about the system and writes a report.

		Options:
		  -h, --help		show this manual and exit
		
		Arguments:
		  report_file		path to the output file. default: /home/lecel/PASSPORT/inventory.txt

		Examples:
		  $(basename "$0")                    report to PASSPORT/inventory.txt
		  $(basename "$0") my_report.txt      report to my_report.txt
		  $(basename "$0") -h                 this help
	EOF
}

cleanup() {
	# Удаляем все временные файлы при завершении или прерывании
	find "$TMP_DIR" -name "*.tmp" -delete 2>/dev/null
}

# Гарантируем очистку при любом выходе из скрипта (включая Ctrl+C)
trap cleanup EXIT

if [[ "$1" == "-h" ]] || [[ "$1" == "--help" ]]; then
    usage
    exit 0
fi

check_privileges

# variables
readonly SCRIPT_VERSION="v5"
readonly PASSPORT_DIR="/home/lecel/PASSPORT"
readonly DEFAULT_INVENTORY="$PASSPORT_DIR/inventory.txt"
INVENTORY_FILE="${1:-$DEFAULT_INVENTORY}"
readonly PASSPORT_FILE="$PASSPORT_DIR/passport.txt"
readonly REPORT_FILE="$PASSPORT_DIR/log/report.log"
readonly TMP_DIR="$PASSPORT_DIR/tmp"

commands=(uname nproc lscpu dmidecode lspci sed getent id chage lastlog2 column lsblk blockdev blkid df findmnt pvs vgs lvs awk)
readonly commands
check_tool "${commands[@]}"

mkdir -p "$PASSPORT_DIR/log" "$PASSPORT_DIR/tmp"
: > "$PASSPORT_FILE"
: > "$INVENTORY_FILE"



{
  echo "date: $(date '+%d.%m.%Y')"
} > "$TMP_DIR/launch.tmp"
{
	echo "hostname: $(hostname)"
	echo "username: $(whoami)" 
} > "$TMP_DIR/host.tmp"
{
  echo "working directory: $(pwd)"
  echo "files:"
  ls -A
} > "$TMP_DIR/directory.tmp"
{
  echo "name: $(uname -s)"
  echo "release: $(uname -r)"
  echo "architecture: $(uname -m)"
} > "$TMP_DIR/kernel.tmp"
{
  echo "name: $(grep -m1 '^NAME' /etc/os-release | sed 's/^NAME=//' | sed 's/"//g')"
  echo "version: $(grep -m1 '^VERSION=' /etc/os-release | sed 's/^VERSION=//' | sed 's/"//g')"
} > "$TMP_DIR/os.tmp"
{
  echo "name: $(grep -m1 'model name' /proc/cpuinfo | sed 's/.*: *//')"
  echo "mhz: $(grep -m1 'cpu MHz' /proc/cpuinfo | sed 's/.*: *//')"
  echo "cores: $(nproc)"
  echo "$(LC_ALL=C lscpu | grep -E '^L[123]')"
} > "$TMP_DIR/proc.tmp"
{
  echo "total size: $(grep '^MemTotal:' /proc/meminfo | sed 's/.*: *//')"
} > "$TMP_DIR/memory.tmp"
{
  echo "motherboard: $(dmidecode -s baseboard-product-name 2>/dev/null)"
  echo "BIOS version: $(dmidecode -s bios-version 2>/dev/null)"
  echo "BIOS release date: $(dmidecode -s bios-release-date 2>/dev/null)"
} > "$TMP_DIR/motherboard.tmp"
{
  lspci 2>/dev/null
} > "$TMP_DIR/dev.tmp"
{
  getent passwd | while IFS=: read -r name _ uid _ _ _ _; do
    if [[ "$uid" -eq 0 ]] || [[ "$uid" -ge 1000 ]]; then
      {
        echo "Name: $name"
        echo "UID: $uid"
        echo "Groups: $(id -nG "$name" 2>/dev/null)"
        echo "Last login: $(lastlog2 -u "$name" 2>/dev/null | tail -n 1 | sed -E 's/^[^ ]+[ ]+//; s/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+[ ]+//; s/[ ]+/ /g')"
        echo "Password changed: $(chage -l "$name" 2>/dev/null | grep 'Last password change' | cut -d: -f2 | xargs)"
        echo ""
      }
    fi
  done
} > "$TMP_DIR/users.tmp"
{
  for param in permitrootlogin port logingracetime maxauthtries passwordauthentication pubkeyauthentication; do
    value=$(sshd -T 2>/dev/null | grep "^$param " | awk '{print $2}')
    if grep -qE "^$(echo "$param" | sed 's/./\U&/')" /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null; then
      echo "$param: $value (custom)"
    else
      echo "$param: $value (default)"
    fi
  done
} > "$TMP_DIR/sshd.tmp"
{
  ps -eo pid,ppid,user,%mem,comm --sort=-%mem | head -n 6
} > "$TMP_DIR/topproc.tmp"
{
  empty_pass=$(awk -F: '($2 == "") {print $1}' /etc/shadow 2>/dev/null)
  uid_zero=$(awk -F: '($3 == 0 && $1 != "root") {print $1}' /etc/passwd 2>/dev/null)
  
  if [[ -z "$empty_pass" ]] && [[ -z "$uid_zero" ]]; then
    echo "None"
  else
    [[ -n "$empty_pass" ]] && echo "Users with empty password: $empty_pass"
    [[ -n "$uid_zero" ]] && echo "Users with UID 0 (except root): $uid_zero"
  fi
} > "$TMP_DIR/suspicious.tmp"
{
  find /usr/bin /usr/sbin -perm -4000 2>/dev/null
} > "$TMP_DIR/suid.tmp"





# Диски
{
  echo "NAME | SIZE | SECTOR_SIZE | SECTOR_COUNT | MODEL"
  LC_ALL=C lsblk -dn -o NAME,SIZE,MODEL -e 7 | while read -r name size model; do
    model="${model:-—}"
    if [[ -b "/dev/$name" ]]; then
      ss=$(LC_ALL=C blockdev --getss "/dev/$name" 2>/dev/null || echo "—")
      sz=$(LC_ALL=C blockdev --getsz "/dev/$name" 2>/dev/null || echo "—")
    else
      ss="—"
      sz="—"
    fi
    printf "%-10s | %-10s | %-11s | %-12s | %s\n" "$name" "$size" "$ss" "$sz" "$model"
  done
} > "$TMP_DIR/disks.tmp"

# Разделы
{
  echo "NAME | PARENT_DISK | SIZE | PART_TYPE | PARTUUID"
  LC_ALL=C lsblk -dn -o NAME,PKNAME,SIZE,PTTYPE,PARTUUID -e 7 | while read -r name pkname size ptype puuid; do
    pkname="${pkname:-—}"
    ptype="${ptype:-—}"
    puuid="${puuid:-—}"
    printf "%-10s | %-11s | %-10s | %-9s | %s\n" "$name" "$pkname" "$size" "$ptype" "$puuid"
  done
} > "$TMP_DIR/partitions.tmp"

# Файловые системы
{
  echo "DEVICE | FSTYPE | UUID | LABEL | SIZE | USED | USE%"
  LC_ALL=C lsblk -dn -o NAME,TYPE | while read -r name type; do
    fs_info=$(LC_ALL=C lsblk -dn -o FSTYPE,LABEL,UUID "/dev/$name" 2>/dev/null)
    fstype=$(echo "$fs_info" | awk '{print $1}')
    label=$(echo "$fs_info" | awk '{print $2}')
    uuid=$(echo "$fs_info" | awk '{print $3}')
    
    fstype="${fstype:-—}"
    label="${label:-—}"
    uuid="${uuid:-—}"
    
    df_info=$(LC_ALL=C df -hT "/dev/$name" 2>/dev/null | tail -n 1)
    if [[ -n "$df_info" ]]; then
      size=$(echo "$df_info" | awk '{print $3}')
      used=$(echo "$df_info" | awk '{print $4}')
      usep=$(echo "$df_info" | awk '{print $5}')
    else
      size="—"
      used="—"
      usep="—"
    fi
    printf "%-12s | %-8s | %-36s | %-10s | %-6s | %-6s | %s\n" "/dev/$name" "$fstype" "$uuid" "$label" "$size" "$used" "$usep"
  done
} > "$TMP_DIR/fs.tmp"

# Точки монтирования
{
  echo "SOURCE | MOUNT_POINT | TYPE | OPTIONS | STATUS"
  
  LC_ALL=C findmnt -r -n -o SOURCE,TARGET,FSTYPE,OPTIONS | grep -vE 'tmpfs|devtmpfs|proc|sysfs|cgroup|devpts|securityfs|pstore|efivarfs|mqueue|configfs|debugfs|tracefs|fusectl|hugetlbfs|bpf|overlay|squashfs' | while read -r src tgt fstype opts; do
    if grep -qE "^[^#]*[[:space:]]+$src[[:space:]]|^[^#]*[[:space:]]+/dev/$(echo "$src" | sed 's|.*/||')[[:space:]]" /etc/fstab 2>/dev/null; then
      status="in fstab"
    else
      status="not in fstab"
    fi
    printf "%-25s | %-25s | %-10s | %-25s | %s\n" "$src" "$tgt" "$fstype" "$opts" "$status"
  done

  LC_ALL=C awk '!/^#/ && NF>=2 {print $1, $2, $3, $4}' /etc/fstab 2>/dev/null | while read -r src tgt fstype opts; do
    if ! LC_ALL=C findmnt -r -n -o SOURCE | grep -qE "^$src$|^/dev/$(echo "$src" | sed 's|.*/||')$"; then
      printf "%-25s | %-25s | %-10s | %-25s | %s\n" "$src" "$tgt" "$fstype" "$opts" "NOT MOUNTED"
    fi
  done
} > "$TMP_DIR/mounts.tmp"

# LVM
{
  if command -v pvs >/dev/null 2>&1 && command -v vgs >/dev/null 2>&1 && command -v lvs >/dev/null 2>&1; then
    pv_count=$(LC_ALL=C pvs --noheadings 2>/dev/null | wc -l)
    if [[ "$pv_count" -gt 0 ]]; then
      echo "--- Physical Volumes (PV) ---"
      LC_ALL=C pvs -o pv_name,vg_name,pv_size,pv_free --separator ' | ' 2>/dev/null
      echo "--- Volume Groups (VG) ---"
      LC_ALL=C vgs -o vg_name,pv_count,lv_count,vg_size,vg_free --separator ' | ' 2>/dev/null
      echo "--- Logical Volumes (LV) ---"
      LC_ALL=C lvs -o lv_name,vg_name,lv_size,lv_attr --separator ' | ' 2>/dev/null
      echo "--- Logical Volumes with Devices ---"
      LC_ALL=C lvs -a -o lv_name,vg_name,lv_attr,devices --separator ' | ' 2>/dev/null
    else
      echo "LVM не используется"
    fi
  else
    echo "LVM не используется"
  fi
} > "$TMP_DIR/lvm.tmp"

# Docker
{
  if ! command -v docker >/dev/null 2>&1; then
    echo "Docker не установлен"
  elif ! systemctl is-active --quiet docker 2>/dev/null; then
    echo "Docker установлен, служба не запущена"
  else
    echo "Client version: $(docker version --format '{{.Client.Version}}' 2>/dev/null)"
    echo "Server version: $(docker version --format '{{.Server.Version}}' 2>/dev/null)"
    echo ""
    echo "Images:"
    docker images --format '{{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}' 2>/dev/null \
      | column -t -s $'\t' || echo "Образов нет"
    echo ""
    echo "Running containers:"
    ps_out=$(docker ps --format '{{.ID}}\t{{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null)
    if [[ -z "$ps_out" ]]; then
      echo "Запущенных контейнеров нет"
    else
      echo "$ps_out" | column -t -s $'\t'
    fi
  fi
} > "$TMP_DIR/docker.tmp"





# passport
write_section "Host info" "$TMP_DIR/host.tmp" "$PASSPORT_FILE"
write_section "Files info" "$TMP_DIR/directory.tmp" "$PASSPORT_FILE"
write_section "Launch date" "$TMP_DIR/launch.tmp" "$PASSPORT_FILE"

# inventory
write_section "Kernel" "$TMP_DIR/kernel.tmp" "$INVENTORY_FILE"
write_section "OS" "$TMP_DIR/os.tmp" "$INVENTORY_FILE"
write_section "Procesor" "$TMP_DIR/proc.tmp" "$INVENTORY_FILE"
write_section "Memory" "$TMP_DIR/memory.tmp" "$INVENTORY_FILE"
write_section "Motherboard" "$TMP_DIR/motherboard.tmp" "$INVENTORY_FILE"
write_section "PCI Devices" "$TMP_DIR/dev.tmp" "$INVENTORY_FILE"
write_section "Users" "$TMP_DIR/users.tmp" "$INVENTORY_FILE"
write_section "SSHD parameters" "$TMP_DIR/sshd.tmp" "$INVENTORY_FILE"
write_section "Top 5 processes by memory" "$TMP_DIR/topproc.tmp" "$INVENTORY_FILE"
write_section "Suspicious accounts" "$TMP_DIR/suspicious.tmp" "$INVENTORY_FILE"
write_section "SUID files" "$TMP_DIR/suid.tmp" "$INVENTORY_FILE"
write_section "Disks" "$TMP_DIR/disks.tmp" "$INVENTORY_FILE"
write_section "Partitions" "$TMP_DIR/partitions.tmp" "$INVENTORY_FILE"
write_section "File Systems" "$TMP_DIR/fs.tmp" "$INVENTORY_FILE"
write_section "Mount Points" "$TMP_DIR/mounts.tmp" "$INVENTORY_FILE"
write_section "LVM" "$TMP_DIR/lvm.tmp" "$INVENTORY_FILE"
write_section "Docker" "$TMP_DIR/docker.tmp" "$INVENTORY_FILE"

log_run