#!/bin/sh
# Every 20 s: the journal, the kernel log and the state to /cache/asteroid,
# readable from One UI. While /etc/fresh-guard exists, it also restarts (a DSU
# boot is one-shot: into One UI) when there is no address on wlan0 within
# 2.5 min or no ssh login within 20 min (what was there once is not checked again:
# Wi-Fi may go away in suspend); 'touch /run/keep' turns that off until the next
# boot.
D=/cache/asteroid
online=
mkdir -p $D
while :; do
    journalctl -b -o short-monotonic --no-pager 2>/dev/null | tail -c 3000000 > $D/journal.new && mv $D/journal.new $D/journal.txt
    dmesg | tail -c 1000000 > $D/dmesg.txt
    { cat /proc/uptime; ip -br addr; systemctl list-units --failed --no-legend --plain; } > $D/state.txt 2>&1
    sync
    up=$(cut -d. -f1 /proc/uptime)
    if [ -e /etc/fresh-guard ] && [ ! -e /run/keep ]; then
        why=
        ip -4 -br addr show wlan0 2>/dev/null | grep -q '\.' && online=1
        [ "$up" -gt 150 ] && [ -z "$online" ] && why="no address"
        [ "$up" -gt 1200 ] && ! journalctl -b --no-pager 2>/dev/null | grep -q 'sshd.*Accepted' && why="no login"
        if [ -n "$why" ]; then
            echo "restart: $why at $up s" >> $D/state.txt
            sync
            systemctl reboot || true
            sleep 40
            reboot -f
        fi
    fi
    sleep 20
done
