FROM debian:12-slim
ARG WAZUH_VERSION=4.9.2

RUN apt-get update \
 && apt-get install -y --no-install-recommends curl ca-certificates procps \
 && curl -so /tmp/wazuh-agent.deb \
      "https://packages.wazuh.com/4.x/apt/pool/main/w/wazuh-agent/wazuh-agent_${WAZUH_VERSION}-1_amd64.deb" \
 && (WAZUH_MANAGER="wazuh.manager" dpkg -i /tmp/wazuh-agent.deb || apt-get install -y -f) \
 && rm -f /tmp/wazuh-agent.deb && rm -rf /var/lib/apt/lists/*

COPY ossec.conf /var/ossec/etc/ossec.conf
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
