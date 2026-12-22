#!/bin/sh
# Dedicated 1 Mbps host. Do not replace an existing custom root scheduler.
set -eu
dev=${DEVICE:-eth0}
tc=${TC:-tc}
case "$1" in
start)
    "$tc" qdisc show dev "$dev" | grep -q '^qdisc mq 0: root'
    "$tc" qdisc replace dev "$dev" root handle 71: tbf rate "${RATE:-920kbit}" burst 4kb latency 300ms
    "$tc" qdisc replace dev "$dev" parent 71:1 handle 72: fq_codel target 20ms interval 150ms || {
        "$tc" qdisc del dev "$dev" root handle 71:
        exit 1
    }
    ;;
stop)
    if "$tc" qdisc show dev "$dev" | grep -q '^qdisc tbf 71: root'; then
        "$tc" qdisc del dev "$dev" root handle 71:
    fi
    ;;
*) exit 2 ;;
esac
