#!/system/bin/sh
# Bring-up only: keep the latest boot log on /metadata so it survives a hang + cold reset.
D=/metadata/bootlog
mkdir -p $D
[ -f $D/dmesg.txt ] && mv -f $D/dmesg.txt $D/dmesg.prev.txt
[ -f $D/logcat.txt ] && mv -f $D/logcat.txt $D/logcat.prev.txt
i=0
while [ $i -lt 200 ]; do
    dmesg > $D/dmesg.txt 2>&1
    logcat -b all -d > $D/logcat.txt 2>&1
    getprop > $D/getprop.txt 2>&1
    sync
    [ "$(getprop sys.boot_completed)" = "1" ] && break
    i=$((i+1))
    sleep 3
done
