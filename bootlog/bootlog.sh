#!/system/bin/sh
# Bring-up only: keep the latest boot log on /metadata so it survives a hang + cold reset.
D=/metadata/bootlog
mkdir -p $D
for f in dmesg logcat kmsg; do [ -f $D/$f.txt ] && mv -f $D/$f.txt $D/$f.prev.txt; done
# stream the kernel log continuously so the last lines before a reset are kept
cat /proc/kmsg > $D/kmsg.txt 2>&1 &
i=0
while [ $i -lt 600 ]; do
    sync
    if [ $((i % 5)) -eq 0 ]; then
        dmesg > $D/dmesg.txt 2>&1
        logcat -b all -d > $D/logcat.txt 2>&1
        getprop > $D/getprop.txt 2>&1
        sync
    fi
    [ "$(getprop sys.boot_completed)" = "1" ] && break
    i=$((i+1))
    sleep 1
done
