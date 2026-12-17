#!/system/bin/sh
# Bring-up only: keep the latest boot log on /metadata so it survives a hang + cold reset.
D=/metadata/bootlog
mkdir -p $D
for f in dmesg logcat kmsg; do [ -f $D/$f.txt ] && mv -f $D/$f.txt $D/$f.prev.txt; done
# after a warm (crash) reboot ramoops still holds the previous kernel's console/panic
n=$(cat $D/count 2>/dev/null); n=$(( ${n:-0} + 1 )); echo $n > $D/count
if [ -n "$(ls /sys/fs/pstore 2>/dev/null)" ]; then
    mkdir -p $D/pstore.$n
    cp /sys/fs/pstore/* $D/pstore.$n/ 2>/dev/null
fi
cat /proc/cmdline > $D/cmdline.txt 2>/dev/null
sync
# stream the kernel log continuously so the last lines before a reset are kept
cat /proc/kmsg > $D/kmsg.txt 2>&1 &
# flush very often during early boot so the last lines before a hard reset reach the disk
( j=0; while [ $j -lt 600 ]; do sync; sleep 0.1; j=$((j+1)); done ) &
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
