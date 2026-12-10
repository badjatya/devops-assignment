# Can the Server Reach the Application Backend?

The backend services run on the same server, managed by PM2:

| Service  | Address          |
| -------- | ---------------- |
| Frontend | `127.0.0.1:3000` |
| Backend  | `127.0.0.1:5000` |

## 3.3.1 Check the NGINX upstreams

```bash
sudo grep -n proxy_pass /etc/nginx/sites-available/app.company.local
```

Output

```txt
67:        proxy_pass http://127.0.0.1:5000;
78:        proxy_pass http://127.0.0.1:3000;
90:        proxy_pass http://127.0.0.1:5000;
```

## 3.3.2 Test the backends directly (bypassing NGINX)

```bash
nc -zv -w 3 127.0.0.1 5000
curl -s -o /dev/null -w "frontend 3000 -> %{http_code}\n" http://127.0.0.1:3000/
curl -s http://127.0.0.1:5000/api/health
curl -s -o /dev/null -w "backend /api/users -> %{http_code}\n" http://127.0.0.1:5000/api/users
```

Output

```txt
Connection to 127.0.0.1 5000 port [tcp/*] succeeded!
frontend 3000 -> 200
{"status":"healthy","service":"backend"}
backend /api/users -> 200
```

## 3.3.3 Test the backend through NGINX (locally)

```bash
curl -k -s -o /dev/null -w "via nginx (local) /api/users -> %{http_code}\n" \
--resolve app.company.local:443:127.0.0.1 \
https://app.company.local/api/users
```

Output

```txt
via nginx (local) /api/users -> 200
```

## 3.3.4 Check the PM2 processes

```bash
pm2 ls
```

Output (trimmed)

```txt
│ id │ name        │ mode    │ pid      │ uptime │ ↺    │ status    │
│ 1  │ backend     │ fork    │ 1229     │ 2h     │ 0    │ online    │
│ 0  │ frontend    │ fork    │ 981      │ 2h     │ 0    │ online    │
```

Both processes are `online` with 0 restarts.

> Result: the server can reach both backends, and NGINX proxies to them correctly. **The application and NGINX are working.** This matches the application team's claim that "it works on my machine". The problem is somewhere between the client and NGINX.
