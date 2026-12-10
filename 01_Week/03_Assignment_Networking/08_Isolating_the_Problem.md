# How to Isolate DNS, Firewall, Routing, Application or NGINX

The idea is to test **one layer at a time**, from the client toward the application. Each test either passes, and that layer is ruled out, or fails, and we have found the layer.

## 3.8.1 Decision flow

```txt
Client: curl https://app.company.local/
│
├─ 1. DNS ─ getent hosts app.company.local / dig app.company.local
│     ├─ "Could not resolve host", wrong IP, NXDOMAIN ──► DNS problem
│     └─ resolves to correct server IP ─────────────────► continue
│
├─ 2. Routing ─ ping <server-ip> / ip route / tracepath <server-ip>
│     ├─ no route, unreachable, wrong gateway ──────────► Routing problem
│     └─ reachable (or SSH works on same IP) ───────────► continue
│
├─ 3. Port reachability ─ nc -zv <server-ip> 80 / 443
│     ├─ "Connection refused" ──────────────────────────► Nothing listening ─► go to 4
│     ├─ "timed out" ───────────────────────────────────► Firewall (go to 3a)
│     └─ "succeeded" ───────────────────────────────────► continue to 5
│
│   3a. Firewall ─ sudo ufw status verbose / iptables -L -n -v /
│                  grep "UFW BLOCK" /var/log/ufw.log / tcpdump on server
│     ├─ tcpdump sees no packets ───► blocked before the server (cloud SG, NACL, upstream)
│     └─ tcpdump sees SYN, no reply ► host firewall (ufw / iptables) ──► Firewall problem
│
├─ 4. Listener ─ sudo ss -tlnp | grep -E ':80|:443'
│     ├─ not listening / bound to 127.0.0.1 ────────────► NGINX not running or wrong listen
│     └─ listening on 0.0.0.0 ──────────────────────────► continue
│
├─ 5. NGINX ─ sudo nginx -t / systemctl status nginx / curl -I with Host header /
│             tail /var/log/nginx/app_error.log
│     ├─ 502 / 504 ─────────────────────────────────────► upstream down ─► go to 6
│     ├─ 403 / 404 / wrong site / redirect loop ────────► NGINX config problem
│     └─ 200 ───────────────────────────────────────────► working
│
└─ 6. Application ─ curl http://127.0.0.1:3000 / :5000 / pm2 ls / pm2 logs
      ├─ refused / error ───────────────────────────────► Application problem
      └─ 200 ───────────────────────────────────────────► check proxy_pass address/port
```

## 3.8.2 Symptoms for each cause

| Cause            | Typical symptom on client                       | Proof on server                                              |
| ---------------- | ----------------------------------------------- | ------------------------------------------------------------ |
| **DNS**          | `Could not resolve host`, or the IP works but the domain doesn't | `getent hosts` / `dig` gives no answer or the wrong IP      |
| **Routing**      | `No route to host`, ping fails, SSH also fails  | `ip route` missing a default route, `tracepath` stops early  |
| **Firewall**     | Connection **times out**, SSH still works       | `ufw status` has no allow rule, `[UFW BLOCK]` in logs, tcpdump shows SYN with no reply |
| **NGINX**        | Connection **refused**, or 403/404, wrong site, redirect | `ss -tlnp` has no :80/:443, `nginx -t` fails, `app_error.log` |
| **Application**  | HTTP **502 Bad Gateway** / 504                  | `curl 127.0.0.1:5000` refused, `pm2 ls` shows errored/stopped |

## 3.8.3 Useful shortcuts

- **SSH works on the same IP.** DNS (if you SSH by name) and routing are already fine. Focus on the firewall and the service.
- **The domain fails but the IP works.** DNS problem, or `server_name`/`Host` mismatch in NGINX.
- **Works on the server (`localhost`) but not from outside.** Firewall, or the service is bound to `127.0.0.1`.
- **Timeout vs refused.** Timeout = dropped (firewall). Refused = reached the host but no listener.
- **502 vs timeout.** A 502 means NGINX answered, so the network and firewall are fine and the backend is down.

## 3.8.4 Applying it to this incident

| Layer       | Check                                            | Result                         |
| ----------- | ------------------------------------------------ | ------------------------------ |
| DNS         | `getent hosts app.company.local` on host         | Pass: `10.97.0.154`            |
| Routing     | `ping 10.97.0.154`, `ip route`, SSH works         | Pass                           |
| Port        | `nc -zv 10.97.0.154 80/443`                       | **Fail: timed out**            |
| Firewall    | `ufw status`, `[UFW BLOCK]` logs, tcpdump SYN only | **Fail: 80/443 not allowed**   |
| Listener    | `ss -tlnp`                                       | Pass: nginx on `0.0.0.0:80/443` |
| NGINX       | local `curl --resolve ... 127.0.0.1`             | Pass: 301 / 200                |
| Application | `curl 127.0.0.1:3000`, `127.0.0.1:5000/api/health` | Pass: 200 / healthy          |

> Root cause: **Firewall**. See [troubleshooting-report.md](troubleshooting-report.md).
