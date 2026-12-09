#!/bin/sh
set -e
mkdir -p /var/log /root/malware-lab
touch /var/log/auth.log
rsyslogd
/var/ossec/bin/wazuh-control start
exec /usr/sbin/sshd -D
