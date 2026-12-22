"""VPS counters only. Keep peer identities and request data out of metrics."""
import json
import os
import pathlib
import re
import subprocess

def counters():
    lines = pathlib.Path('/proc/net/snmp').read_text().splitlines()
    names, values = [row.split() for row in lines if row.startswith('Tcp:')]
    tcp = dict(zip(names, values))
    result = {name:int(tcp[name]) for name in ('OutSegs','RetransSegs','EstabResets')}
    for name in ('tx_bytes','rx_bytes','tx_dropped','rx_dropped'):
        result[name] = int(pathlib.Path('/sys/class/net/eth0/statistics',name).read_text())
    return result

def run():
    current = counters()
    state = pathlib.Path('/var/lib/wj-quality/counters.json')
    previous = json.loads(state.read_text()) if state.exists() else current
    tmp = state.with_suffix('.tmp')
    tmp.write_text(json.dumps(current))
    tmp.replace(state)
    ports = {}
    for row in subprocess.check_output(['ss','-ntH','state','established'],universal_newlines=True).splitlines():
        fields = row.split()
        port = fields[2].rsplit(':',1)[-1]
        if port in ('443','7000','8090','8082','8443'):
            item = ports.setdefault(port,dict(connections=0,send_queue=0))
            item['connections'] += 1
            item['send_queue'] += int(fields[1])
    tc = subprocess.check_output(['/root/wj-qos/usr/sbin/tc','-s','qdisc','show','dev','eth0'],
                                 env={'LD_LIBRARY_PATH':'/root/wj-qos/usr/lib64'},universal_newlines=True)
    print(json.dumps(dict(delta={k:max(0,v-previous[k]) for k,v in current.items()},
                          ports=ports, shaped='tbf 71:' in tc,
                          drops_total=re.findall(r'dropped (\d+)',tc)[:1])))
    if '7000' not in ports:
        for unit in ('wjs',os.environ.get('WJ_EGRESS_UNIT','wj-egress')):
            result = subprocess.run(['systemctl','is-failed','--quiet',unit])
            if result.returncode == 0:
                subprocess.run(['systemctl','start',unit],check=True)

if __name__ == '__main__':
    run()
