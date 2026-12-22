#!/bin/bash

SUDO=""

usage() {
    echo "Usage: $0 [-h] [report_file]"
    echo "  report_file  output file (default: PASSPORT/inventory.txt)"
    echo "  -h           show this help"
}

die() {
    echo "Error: $1" >&2
    exit "${2:-1}"
}

check_privileges() {
    if [ "$EUID" -eq 0 ]; then
        return 0
    fi
    if id -nG | grep -qw sudo && sudo -v; then
        SUDO="sudo"
        return 0
    fi
    die "no sufficient privileges: run as root or as a user from the sudo group."
}

check_tool() {
    if ! PATH="$PATH:/usr/sbin:/sbin" command -v "$1" >/dev/null 2>&1; then
        echo "Tool '$1' not found. Install package: $2" >&2
        return 1
    fi
}

write_section() {
    { echo "$1"; cat "$2"; echo; } >> "$REPORT"
}

log_run() {
    echo "date: $(date)  user: $(whoami)  format: v5" >> PASSPORT/log/report.log
}

cleanup() {
    find PASSPORT -type f -name '*.tmp' -delete
}

if [ "$1" = "-h" ]; then
    usage
    exit 0
fi

REPORT=${1:-PASSPORT/inventory.txt}

check_privileges
check_tool lscpu util-linux || exit 1
check_tool dmidecode dmidecode || exit 1
check_tool lspci pciutils || exit 1
check_tool lsblk util-linux || exit 1
check_tool blockdev util-linux || exit 1
check_tool blkid util-linux || exit 1
check_tool findmnt util-linux || exit 1
check_tool df coreutils || exit 1

mkdir -p PASSPORT/log PASSPORT/tmp "$(dirname "$REPORT")"
T=PASSPORT/tmp

trap cleanup EXIT
trap 'exit 1' INT TERM

# Collect basic system information.

{ date; hostname; } > "$T/host.tmp"
{ whoami; who; } > "$T/user.tmp"
{ pwd; ls; } > "$T/dir.tmp"
uname -a > "$T/kernel.tmp"
grep -E '^(NAME|VERSION)=' /etc/os-release > "$T/os.tmp"

lscpu | grep -E 'Model name|MHz|^CPU\(s\)|L1d|L1i|L2|L3' > "$T/cpu.tmp"
grep -E 'MemTotal|MemFree' /proc/meminfo > "$T/mem.tmp"
$SUDO dmidecode -t baseboard | grep -E 'Manufacturer|Product Name' > "$T/board.tmp"
$SUDO dmidecode -t bios | grep -E 'Vendor|Version|Release Date' > "$T/bios.tmp"

lspci > "$T/pci.tmp"

check_tool lastlog2 lastlog2 && lastlog2 > "$T/lastlog2.tmp" 2>/dev/null
getent passwd | awk -F: '$1 == "root" || $3 >= 1000 {print $1, $3}' > "$T/userlist.tmp"

while read -r name uid; do
    user_groups=$(id -nG "$name")
    last_login=$(awk -v u="$name" '$1 == u {print $(NF-5), $(NF-4), $(NF-3), $(NF-2), $(NF-1), $NF}' "$T/lastlog2.tmp" 2>/dev/null)
    pw_change=$(LC_ALL=C $SUDO chage -l "$name" 2>/dev/null | sed -n 's/^Last password change[[:space:]]*:[[:space:]]*//p')
    echo "$name | UID: $uid | groups: $user_groups | last login: ${last_login:-no data} | password changed: ${pw_change:-no data}"
done < "$T/userlist.tmp" > "$T/users.tmp"

: > "$T/sshd_T.tmp"
check_tool sshd openssh-server && $SUDO sshd -T 2>/dev/null | grep -E '^(permitrootlogin|port|logingracetime|maxauthtries|passwordauthentication|pubkeyauthentication) ' > "$T/sshd_T.tmp"

while read -r param value; do
    if grep -Eiq "^[[:space:]]*$param[[:space:]]" /etc/ssh/sshd_config /etc/ssh/sshd_config.d/*.conf 2>/dev/null; then
        source="set in config"
    else
        source="default"
    fi
    echo "$param $value ($source)"
done < "$T/sshd_T.tmp" > "$T/sshd.tmp"

[ -s "$T/sshd.tmp" ] || echo "no data" > "$T/sshd.tmp"

: > "$T/top5.tmp"
check_tool ps procps && ps -eo pid,ppid,user,%mem,comm --sort=-%mem | head -6 > "$T/top5.tmp"
[ -s "$T/top5.tmp" ] || echo "no data" > "$T/top5.tmp"

empty_pw=$($SUDO awk -F: '$2 == "" {print $1}' /etc/shadow 2>/dev/null | tr '\n' ' ')
uid0=$(getent passwd | awk -F: '$3 == 0 && $1 != "root" {print $1}' | tr '\n' ' ')
{
    echo "empty password: ${empty_pw:-none}"
    echo "UID 0 (not root): ${uid0:-none}"
} > "$T/suspicious.tmp"

find /usr/bin /usr/sbin -type f -perm -4000 2>/dev/null > "$T/suid.tmp"
[ -s "$T/suid.tmp" ] || echo "none" > "$T/suid.tmp"

# Collect information about physical disks.

echo "NAME | SIZE | SECTOR_SIZE | SECTORS | MODEL" > "$T/disks.tmp"

while IFS= read -r line; do
    eval "$line"

    [ "$TYPE" = "disk" ] || continue

    device="/dev/$NAME"
    sector_size=$(LC_ALL=C $SUDO blockdev --getss "$device" 2>/dev/null || echo "—")
    sectors=$(LC_ALL=C $SUDO blockdev --getsz "$device" 2>/dev/null || echo "—")
    model=${MODEL:-—}

    echo "$device | $SIZE | $sector_size | $sectors | $model" >> "$T/disks.tmp"
done < <(LC_ALL=C $SUDO lsblk -dnP -e7 -o NAME,TYPE,SIZE,MODEL)

# Collect information about partitions.

echo "PARTITION | PARENT_DISK | SIZE | PARTITION_TABLE | PARTUUID" > "$T/partitions.tmp"

while IFS= read -r line; do
    eval "$line"
    device="/dev/$NAME"

    if ! LC_ALL=C $SUDO lsblk -nrpo TYPE "$device" | grep -qx "part"; then
        table=$(LC_ALL=C $SUDO lsblk -dnro PTTYPE "$device" 2>/dev/null)
        echo "$device | — | $SIZE | ${table:-—} | —" >> "$T/partitions.tmp"
    fi
done < <(LC_ALL=C $SUDO lsblk -dnP -e7 -o NAME,TYPE,SIZE)

# Collect information about filesystems.

echo "DEVICE | TYPE | UUID | LABEL | SIZE | USED | USE%" > "$T/filesystems.tmp"

while IFS= read -r line; do
    eval "$line"

    if [ "$TYPE" = "part" ] && [ -z "$FSTYPE" ]; then
        echo "/dev/$NAME | — | — | — | — | — | —" >> "$T/filesystems.tmp"
        continue
    fi

    [ -n "$FSTYPE" ] || continue

    device="/dev/$NAME"
    uuid=${UUID:-—}
    label=${LABEL:-—}

    df_data=$(LC_ALL=C $SUDO df -hT --output=size,used,pcent "$device" 2>/dev/null | tail -n 1)

    if [ -n "$df_data" ]; then
        read -r fs_size fs_used fs_percent <<< "$df_data"
    else
        fs_size="—"
        fs_used="—"
        fs_percent="—"
    fi

    echo "$device | $FSTYPE | $uuid | $label | $fs_size | $fs_used | $fs_percent" >> "$T/filesystems.tmp"
done < <(LC_ALL=C $SUDO lsblk -nrP -o NAME,TYPE,FSTYPE,UUID,LABEL)

# Collect mounted filesystems and compare them with /etc/fstab.

echo "SOURCE | MOUNTPOINT | TYPE | OPTIONS" > "$T/mountpoints.tmp"
echo "FSTAB entries without a mounted filesystem:" > "$T/fstab_missing.tmp"

while IFS= read -r line; do
    eval "$line"

    case "$SOURCE" in
        /dev/*)
            echo "$SOURCE | $TARGET | $FSTYPE | $OPTIONS" >> "$T/mountpoints.tmp"
            ;;
    esac
done < <(LC_ALL=C $SUDO findmnt -rnP -o SOURCE,TARGET,FSTYPE,OPTIONS)

while IFS= read -r line; do
    eval "$line"

    [ "$TARGET" = "none" ] && continue
    [ "$FSTYPE" = "swap" ] && continue

    case "$SOURCE" in
        /dev/*) ;;
        *) continue ;;
    esac

    if ! LC_ALL=C $SUDO findmnt -rn -M "$TARGET" >/dev/null 2>&1; then
        echo "$SOURCE | $TARGET | $FSTYPE | not mounted" >> "$T/fstab_missing.tmp"
    fi
done < <(LC_ALL=C $SUDO findmnt --fstab --evaluate -rnP -o SOURCE,TARGET,FSTYPE,OPTIONS 2>/dev/null)

# Collect LVM information. LVM is optional.

{
    if command -v pvs >/dev/null 2>&1 &&
       command -v vgs >/dev/null 2>&1 &&
       command -v lvs >/dev/null 2>&1; then

        LC_ALL=C $SUDO pvs --noheadings --separator '|' -o pv_name,pv_size,pv_free > "$T/pvs.tmp" 2>/dev/null
        LC_ALL=C $SUDO vgs --noheadings --separator '|' -o vg_name,vg_size,vg_free > "$T/vgs.tmp" 2>/dev/null
        LC_ALL=C $SUDO lvs -a --noheadings --separator '|' -o vg_name,lv_name,segtype,lv_size,devices > "$T/lvs.tmp" 2>/dev/null

        if [ -s "$T/pvs.tmp" ] || [ -s "$T/vgs.tmp" ] || [ -s "$T/lvs.tmp" ]; then
            echo "Physical volumes (PV):"
            if [ -s "$T/pvs.tmp" ]; then
                cat "$T/pvs.tmp"
            else
                echo "no data"
            fi

            echo
            echo "Volume groups (VG):"
            if [ -s "$T/vgs.tmp" ]; then
                cat "$T/vgs.tmp"
            else
                echo "no data"
            fi

            echo
            echo "Logical volumes (LV), type and devices:"
            if [ -s "$T/lvs.tmp" ]; then
                cat "$T/lvs.tmp"
            else
                echo "no data"
            fi
        else
            echo "LVM не используется"
        fi
    else
        echo "LVM не используется"
    fi
} > "$T/lvm.tmp"

# Collect Docker information.

: > "$T/docker.tmp"

if ! command -v docker >/dev/null 2>&1; then
    echo "Docker не установлен" > "$T/docker.tmp"
elif ! systemctl is-active --quiet docker; then
    echo "Docker установлен, служба не запущена" > "$T/docker.tmp"
else
    {
        echo "Docker установлен, служба запущена"
        echo
        echo "Client version:"
        $SUDO docker version --format '{{.Client.Version}}' 2>/dev/null
        echo
        echo "Server version:"
        $SUDO docker version --format '{{.Server.Version}}' 2>/dev/null

        echo
        echo "Images:"
        echo "REPOSITORY | TAG | ID | SIZE"
        images=$($SUDO docker images --format '{{.Repository}} | {{.Tag}} | {{.ID}} | {{.Size}}' 2>/dev/null)
        if [ -n "$images" ]; then
            echo "$images"
        else
            echo "Образы отсутствуют"
        fi

        echo
        echo "Running containers:"
        if $SUDO docker ps -q 2>/dev/null | grep -q .; then
            echo "ID | NAME | IMAGE | STATUS | PORTS"
            $SUDO docker ps --format '{{.ID}} | {{.Names}} | {{.Image}} | {{.Status}} | {{.Ports}}' 2>/dev/null
        else
            echo "Запущенных контейнеров нет"
        fi
    } > "$T/docker.tmp"
fi

# Generate the report.

{
    echo "SYSTEM INFO"
    echo
} > "$REPORT"

for f in host user dir kernel os cpu mem board bios pci users sshd top5 suspicious suid; do
    write_section "${f} info:" "$T/$f.tmp"
done

write_section "Disks:" "$T/disks.tmp"
write_section "Partitions:" "$T/partitions.tmp"
write_section "Filesystems:" "$T/filesystems.tmp"
write_section "Mountpoints:" "$T/mountpoints.tmp"
write_section "fstab comparison:" "$T/fstab_missing.tmp"
write_section "LVM:" "$T/lvm.tmp"
write_section "Docker:" "$T/docker.tmp"

log_run

echo "Done. File in: $REPORT"
echo 'Log in: PASSPORT/log/report.log'
