FROM debian:12-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      nmap sqlmap hydra curl wget netcat-traditional dnsutils iputils-ping \
      python3 jq less vim-tiny procps ca-certificates git perl libnet-ssleay-perl \
 && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 https://github.com/sullo/nikto /opt/nikto \
 && printf '#!/bin/sh\nexec perl /opt/nikto/program/nikto.pl "$@"\n' > /usr/local/bin/nikto \
 && chmod +x /usr/local/bin/nikto

COPY wordlists /opt/wordlists
WORKDIR /opt
