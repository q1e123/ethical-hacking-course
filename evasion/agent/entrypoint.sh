#!/bin/sh
set -e
mkdir -p /root/malware-lab
/var/ossec/bin/wazuh-control start
exec tail -F /var/ossec/logs/ossec.log
