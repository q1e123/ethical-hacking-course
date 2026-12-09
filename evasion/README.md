# Detection & Evasion Lab

A small SOC in Docker: deliberately vulnerable services, two sensors (a WAF and
a network IDS), and a **Wazuh** SIEM that watches everything. You attack the
targets from your own machine (or the optional `attacker` box) and watch the
alerts land in Wazuh.

## Architecture

![Detection & Evasion architecture](docs/architecture.png)

## Services

**Targets (attack these)**

| Service | Access | Notes |
|---------|--------|-------|
| Juice Shop | http://localhost:8088 | OWASP Juice Shop, behind the WAF |
| DVWA | http://localhost:8081 | login `admin` / `password`, then "Create/Reset Database" |
| SSH host | `ssh student@localhost -p 2222` | weak creds: `student`/`password`, `devops`/`admin123`; runs a Wazuh agent |
| Log4Shell | http://localhost:8082 | CVE-2021-44228 (Java/Log4j RCE) |
| Apache traversal | http://localhost:8083 | CVE-2021-41773 (httpd 2.4.49 path traversal → RCE) |
| Struts2 | http://localhost:8084 | CVE-2017-5638 (OGNL RCE, "Equifax" bug) |

**Sensors**

| Service | Role |
|---------|------|
| `waf` | ModSecurity + OWASP CRS, reverse-proxying Juice Shop (observe-only) |
| `suricata` | network IDS watching the whole lab network; feeds Wazuh |

**SIEM**

| Service | Access | Login |
|---------|--------|-------|
| Wazuh dashboard | http://localhost:5601 | `admin` / `SecretPassword` |

**Monitored endpoints (Wazuh agents)**

Two hosts run a Wazuh agent and appear under **Agents** in the dashboard, with
file-integrity monitoring (FIM), rootcheck (rootkit/malware scan), SCA (CIS
benchmarks) and inventory:

| Agent | What |
|-------|------|
| `target-ssh` | the attacked SSH host, also monitored |
| `endpoint` | a clean workstation; the host for the malware-scan demo below |

Malware-scan demo: drop the EICAR test file onto the `endpoint` and Wazuh flags
it within seconds (rule `100200`, MITRE T1204.002) under **Agents → endpoint**:

```bash
docker compose exec endpoint sh -c \
  'echo WDVPIVAlQEFQWzRcUFpYNTQoUF4pN0NDKTd9JEVJQ0FSLVNUQU5EQVJELUFOVElWSVJVUy1URVNULUZJTEUhJEgrSCo= \
   | base64 -d > /root/malware-lab/eicar.com'
```

Known-bad hashes live in `wazuh/config/wazuh_cluster/malware-hashes`.

**Attacker (optional)**

Attack from your own machine against the `localhost` ports above — Suricata and
Wazuh detect it either way. If you'd rather have a ready-made toolbox
(nmap, nikto, sqlmap, hydra, curl):

```bash
docker compose --profile attacker up -d      # start the attacker container
docker compose exec attacker bash            # get a shell in it
```

Inside it the targets resolve by name (`waf:8080`, `dvwa`, `log4shell:8080`,
`apache-traversal`, `struts2:8080`, `target-ssh`) and wordlists are in
`/opt/wordlists`.

## Requirements

- Docker + Docker Compose v2
- ~8 GB RAM free (Wazuh's indexer alone uses ~1.5 GB)
- Recommended: raise `vm.max_map_count` for the indexer. It runs in single-node
  mode so a low value is only a warning, but production-parity is:
  ```bash
  sudo sysctl -w vm.max_map_count=262144           # this boot
  echo 'vm.max_map_count=262144' | sudo tee /etc/sysctl.d/99-wazuh.conf   # persist
  ```

## Run

```bash
# 1. One-time: generate the Wazuh TLS certificates
cd wazuh && docker compose -f generate-indexer-certs.yml run --rm generator && cd ..

# 2. Start everything
docker compose up -d --build
```

Give it ~2 minutes (the indexer is slow to start), then open the Wazuh
dashboard at **http://localhost:5601** and log in with `admin` / `SecretPassword`.

## Access in one glance

| What | Where |
|------|-------|
| Wazuh SIEM | http://localhost:5601 — `admin` / `SecretPassword` |
| Targets | ports 8088 (Juice Shop), 8081 (DVWA), 8082/8083/8084 (CVEs), 2222 (SSH) |
| Attacker tools | your own machine, or the optional `attacker` container (see above) |

## Stop

```bash
docker compose down        # stop, keep data
docker compose down -v     # stop and wipe all stored data
```
