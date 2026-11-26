#!/system/bin/sh

i=0
while [ ! -e /dev/block/by-name/persist ] && [ "$i" -lt 50 ]; do
    sleep 0.1
    i=$((i + 1))
done

[ -e /dev/block/by-name/persist ] || exit 1

mkdir -p /mnt/vendor/persist

mountpoint -q /mnt/vendor/persist 2>/dev/null && exit 0

mount -t ext4 -o nosuid,nodev,noatime /dev/block/by-name/persist /mnt/vendor/persist || exit 1

exit 0
