# Troubleshooting Report: Website Not Accessible, SSH Working

| | |
| --- | --- |
| **Server** | `devops-lab` (Ubuntu 24.04, Multipass VM), `10.97.0.154/24` |
| **Client** | Host machine, `10.97.0.1` |
| **Application** | `https://app.company.local`: NGINX → frontend `127.0.0.1:3000`, API `127.0.0.1:5000` |
| **Date** | 10 Dec 2026 |

> **Note:** this is a lab reproduction. To recreate the scenario, I enabled UFW on the server with only the `OpenSSH` rule allowed (`sudo ufw allow OpenSSH && sudo ufw --force enable`). This is a common real-world mistake: someone enables the firewall to secure SSH and forgets the web ports. All output below was captured from the live VM.

## 1. Symptom

- Users can SSH into the server.
- `https://app.company.local` does not load in the browser. It keeps spinning and then times out.
- The application team says everything works on their local machine.

Reproduced from the client:

```txt
$ curl -k -I --connect-timeout 5 https://app.company.local/
curl: (28) Failed to connect to app.company.local port 443 after 5002 ms: Timeout was reached

$ curl -I --connect-timeout 5 http://app.company.local/
curl: (28) Failed to connect to app.company.local port 80 after 5002 ms: Timeout was reached
```

The working baseline before the incident was `http` → `301` and `https` → `200`.

## 2. Sequence of checks and evidence

| # | Check | Command | Evidence | Conclusion |
| --- | ----- | ------- | -------- | ---------- |
| 1 | Does the domain resolve? (client) | `getent hosts app.company.local` | `10.97.0.154  app.company.local` | DNS OK, correct IP |
| 2 | Is the server reachable at L3? (client) | `ping -c 2 10.97.0.154` | `2 received, 0% packet loss` | Routing OK |
| 3 | Server IP / subnet / gateway | `ip -br addr`, `ip route` | `10.97.0.154/24`, `default via 10.97.0.1` | Network config OK |
| 4 | Which ports respond? (client) | `nc -zv -w 3 10.97.0.154 22/80/443` | 22 `succeeded`, 80 and 443 **`timed out`** | Web ports dropped, not refused |
| 5 | Is NGINX listening? (server) | `sudo ss -tlnp` | `0.0.0.0:80` and `0.0.0.0:443` → `nginx` | Listener OK, so the timeout isn't "nothing listening" |
| 6 | Does the app work on the server? | `curl 127.0.0.1:3000`, `curl 127.0.0.1:5000/api/health` | `200`, `{"status":"healthy"}` | Application OK |
| 7 | Does NGINX work on the server? | `curl -k --resolve app.company.local:443:127.0.0.1 https://app.company.local/api/users` | `200` | NGINX + proxy OK ("works locally") |
| 8 | Domain vs IP (client) | `curl -k https://10.97.0.154/` | Same timeout as the domain | Not a DNS / `server_name` issue |
| 9 | Firewall status (server) | `sudo ufw status verbose` | `active`, `deny (incoming)`, only `22/tcp ALLOW IN` | **No rule for 80/443** |
| 10 | Firewall drops (server) | `sudo iptables -L INPUT -n -v` | `policy DROP 21 packets` | Packets are being dropped |
| 11 | Firewall logs (server) | `grep "UFW BLOCK" /var/log/ufw.log` | `SRC=10.97.0.1 DST=10.97.0.154 ... DPT=443 ... SYN` | **Client's SYNs to 80/443 are blocked** |
| 12 | Packet capture (server) | `sudo tcpdump -ni eth0 'tcp port 80 or tcp port 443'` | `10.97.0.1 > 10.97.0.154.443: Flags [S]` repeated 4×, no `[S.]` reply | Requests **reach** the server and are dropped before NGINX |
| 13 | Outbound traffic (server) | `nc -zv 1.1.1.1 443`, `curl https://ubuntu.com` | `succeeded`, `200` | Outbound not affected |

Details and full output for each step: [01](01_IP_Subnet_Routing_Gateway.md), [02](02_DNS_Configuration.md), [03](03_Backend_Reachability.md), [04](04_Listening_Ports_and_Processes.md), [05](05_Firewall_Rules.md), [06](06_Packet_Inspection.md), [07](07_Domain_vs_IP.md).

### Key evidence

UFW rules:

```txt
Status: active
Default: deny (incoming), allow (outgoing), disabled (routed)

To                         Action      From
--                         ------      ----
22/tcp (OpenSSH)           ALLOW IN    Anywhere
22/tcp (OpenSSH (v6))      ALLOW IN    Anywhere (v6)
```

UFW log:

```txt
kernel: [UFW BLOCK] IN=eth0 OUT= ... SRC=10.97.0.1 DST=10.97.0.154 ... PROTO=TCP SPT=56846 DPT=443 WINDOW=64240 RES=0x00 SYN URGP=0
```

tcpdump on the server (SYN retransmitted, never answered):

```txt
15:11:53.576109 IP 10.97.0.1.46822 > 10.97.0.154.443: Flags [S], seq 4157659585, ...
15:11:54.632503 IP 10.97.0.1.46822 > 10.97.0.154.443: Flags [S], seq 4157659585, ...
15:11:55.655529 IP 10.97.0.1.46822 > 10.97.0.154.443: Flags [S], seq 4157659585, ...
15:11:56.679505 IP 10.97.0.1.46822 > 10.97.0.154.443: Flags [S], seq 4157659585, ...
```

## 3. Root cause

**The host firewall (UFW) on the server was enabled with a default `deny (incoming)` policy and only allowed SSH (port 22). There was no rule for HTTP (80) or HTTPS (443), so all incoming web traffic was silently dropped before it reached NGINX.**

Why each observation fits:

- **SSH works.** Port 22 has an explicit `ALLOW IN` rule.
- **Website times out (not refused).** UFW drops the `SYN` without replying, so the client keeps retrying until it times out.
- **"Works on the local machine."** Requests made on the server go over the loopback interface (`lo`). UFW always accepts loopback traffic, so NGINX and the app respond normally there.
- **Domain and IP fail the same way.** The block is on the port, not the name.

Ruled out: DNS (resolves correctly), routing (ping and SSH work), NGINX (listening on `0.0.0.0`, serves locally), application (backends healthy).

## 4. Fix

```bash
sudo ufw app info "Nginx Full"     # Ports: 80,443/tcp
sudo ufw allow "Nginx Full"
sudo ufw status verbose
```

```txt
To                         Action      From
--                         ------      ----
22/tcp (OpenSSH)           ALLOW IN    Anywhere
80,443/tcp (Nginx Full)    ALLOW IN    Anywhere
22/tcp (OpenSSH (v6))      ALLOW IN    Anywhere (v6)
80,443/tcp (Nginx Full (v6)) ALLOW IN    Anywhere (v6)
```

UFW stays **enabled**. Only 22, 80 and 443 are open. The backend ports 3000 and 5000 remain unreachable from outside.

## 5. Verification

From the client:

```txt
$ curl -s -o /dev/null -w "%{http_code} %{redirect_url}\n" http://app.company.local/
301 https://app.company.local/

$ curl -k -s -o /dev/null -w "%{http_code}\n" https://app.company.local/
200

$ curl -k -s https://app.company.local/api/health
{"status":"healthy","service":"backend"}

$ curl -k -s -o /dev/null -w "%{http_code}\n" https://app.company.local/api/users
200

$ nc -zv -w 3 10.97.0.154 443
Connection to 10.97.0.154 443 port [tcp/https] succeeded!

$ nc -zv -w 3 10.97.0.154 5000
nc: connect to 10.97.0.154 port 5000 (tcp) timed out: Operation now in progress
```

tcpdump on the server now shows the full handshake and TLS data:

```txt
15:12:26.682554 IP 10.97.0.1.44968 > 10.97.0.154.443: Flags [S], seq 1219965559, ...
15:12:26.682693 IP 10.97.0.154.443 > 10.97.0.1.44968: Flags [S.], seq 1984864137, ack 1219965560, ...
15:12:26.682944 IP 10.97.0.1.44968 > 10.97.0.154.443: Flags [.], ack 1, ...
15:12:26.687474 IP 10.97.0.1.44968 > 10.97.0.154.443: Flags [P.], seq 1:518, ack 1, ... length 517
```

## 6. Other findings (not the root cause)

| Finding | Impact | Recommendation |
| ------- | ------ | -------------- |
| HTTPS only listens on IPv4 (`listen 443 ssl;`, no `[::]:443`) | IPv6-only clients can't reach HTTPS | Add `listen [::]:443 ssl;` |
| `default` site is still enabled on port 80 | `http://10.97.0.154/` shows "Welcome to nginx!" instead of redirecting | Remove `/etc/nginx/sites-enabled/default` |
| `default` site shows `Server: nginx/1.24.0 (Ubuntu)` | Version disclosure | Set `server_tokens off;` in the `http {}` block of `nginx.conf` |
| `app.company.local` doesn't resolve on the server itself | Only affects local testing | Use `curl --resolve`, or add it to the server's `/etc/hosts` |

## 7. Prevention

- Before `ufw enable`, always add rules for **every** service that must stay reachable (`OpenSSH`, `Nginx Full`), then review them with `ufw show added`.
- After any firewall change, test from **outside** the server (`nc -zv <ip> 80 443`), not just with `localhost`.
- Keep `ufw logging on` so that drops appear as `[UFW BLOCK]` in `/var/log/ufw.log`.
- Add external port checks (80/443) to the monitoring script from assignment 2, so a blocked port raises an alert.

## 8. How to reproduce

```bash
# On the server: break it
sudo ufw allow OpenSSH          # always first, to avoid a lockout
sudo ufw logging on
sudo ufw --force enable

# On the client: observe
curl -k --connect-timeout 5 https://app.company.local/   # times out

# On the server: fix it
sudo ufw allow "Nginx Full"

# To go back to the original state (firewall off)
sudo ufw delete allow "Nginx Full"
sudo ufw disable
```
