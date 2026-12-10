# Listening TCP Ports and Their Processes

## 3.4.1 List all listening TCP ports

```bash
sudo ss -tlnp
```

- `-t` TCP, `-l` listening, `-n` numeric (no name lookup), `-p` show the process

Output

```txt
State  Recv-Q Send-Q Local Address:Port Peer Address:Port Process
LISTEN 0      4096      127.0.0.54:53        0.0.0.0:*    users:(("systemd-resolve",pid=507,fd=17))
LISTEN 0      4096   127.0.0.53%lo:53        0.0.0.0:*    users:(("systemd-resolve",pid=507,fd=15))
LISTEN 0      4096         0.0.0.0:22        0.0.0.0:*    users:(("sshd",pid=753,fd=3),("systemd",pid=1,fd=91))
LISTEN 0      511          0.0.0.0:80        0.0.0.0:*    users:(("nginx",pid=3380,fd=7),("nginx",pid=3379,fd=7),("nginx",pid=727,fd=7))
LISTEN 0      511          0.0.0.0:443       0.0.0.0:*    users:(("nginx",pid=3380,fd=17),("nginx",pid=3379,fd=17),("nginx",pid=727,fd=17))
LISTEN 0      511        127.0.0.1:3000      0.0.0.0:*    users:(("node /home/ubun",pid=981,fd=25))
LISTEN 0      511        127.0.0.1:5000      0.0.0.0:*    users:(("node /home/ubun",pid=1229,fd=26))
LISTEN 0      4096            [::]:22           [::]:*    users:(("sshd",pid=753,fd=4),("systemd",pid=1,fd=92))
LISTEN 0      511             [::]:80           [::]:*    users:(("nginx",pid=3380,fd=8),("nginx",pid=3379,fd=8),("nginx",pid=727,fd=8))
```

## 3.4.2 Summary

| Port  | Bind address          | Process                         | Reachable from outside? |
| ----- | --------------------- | ------------------------------- | ----------------------- |
| 22    | `0.0.0.0` / `[::]`    | `sshd`                          | Yes                     |
| 53    | `127.0.0.53`, `.54`   | `systemd-resolved`              | No (loopback only)      |
| 80    | `0.0.0.0` / `[::]`    | `nginx` (master 727, workers)   | Should be               |
| 443   | `0.0.0.0`             | `nginx` (master 727, workers)   | Should be               |
| 3000  | `127.0.0.1`           | `node` frontend (PM2, pid 981)  | No (by design)          |
| 5000  | `127.0.0.1`           | `node` backend (PM2, pid 1229)  | No (by design)          |

- NGINX listens on all interfaces (`0.0.0.0`) on 80 and 443, so it's not bound to localhost by mistake.
- The node apps are bound to `127.0.0.1`, so they can only be reached through NGINX. This is the assignment 4 requirement.

## 3.4.3 Cross-check with lsof

```bash
sudo lsof -nP -iTCP -sTCP:LISTEN
```

Output (trimmed)

```txt
COMMAND    PID            USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
sshd       753            root    3u  IPv4   6312      0t0  TCP *:22 (LISTEN)
nginx      727            root    7u  IPv4   7594      0t0  TCP *:80 (LISTEN)
nginx      727            root    8u  IPv6   7595      0t0  TCP *:80 (LISTEN)
nginx      727            root   17u  IPv4  16426      0t0  TCP *:443 (LISTEN)
node\x20/  981          ubuntu   25u  IPv4   7016      0t0  TCP 127.0.0.1:3000 (LISTEN)
node\x20/ 1229          ubuntu   26u  IPv4   9415      0t0  TCP 127.0.0.1:5000 (LISTEN)
nginx     3379        www-data    7u  IPv4   7594      0t0  TCP *:80 (LISTEN)
nginx     3379        www-data   17u  IPv4  16426      0t0  TCP *:443 (LISTEN)
```

The NGINX master runs as `root` (needed to bind ports below 1024). The workers run as `www-data`.

## 3.4.4 Side observation

Port 80 listens on IPv4 and IPv6 (`[::]:80`), but 443 only listens on IPv4. The HTTPS server block has `listen 443 ssl;` but no `listen [::]:443 ssl;`. It isn't the cause here (clients use IPv4), but HTTPS would fail for an IPv6-only client.

> Result: NGINX is listening on 80 and 443 on all interfaces. **The listener is not the problem.**
