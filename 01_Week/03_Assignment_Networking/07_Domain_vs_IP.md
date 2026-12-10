# Compare Requests by Domain Name and by IP Address

## 3.7.1 From the client (host) during the incident

```bash
curl -k -I --connect-timeout 5 https://app.company.local/
curl -I --connect-timeout 5 http://app.company.local/
curl -k -I --connect-timeout 5 https://10.97.0.154/
```

Output

```txt
curl: (28) Failed to connect to app.company.local port 443 after 5002 ms: Timeout was reached
curl: (28) Failed to connect to app.company.local port 80 after 5002 ms: Timeout was reached
curl: (28) Failed to connect to 10.97.0.154 port 443 after 5002 ms: Timeout was reached
```

The domain and the IP **fail the same way**. Curl resolved the domain to `10.97.0.154` and then timed out while connecting. This rules out DNS:

- If DNS were broken, curl would fail with `Could not resolve host`, and the IP would work.
- Both fail, so the problem is at the IP/port level (connection), not the name level.

## 3.7.2 From the server itself during the incident

```bash
curl -s -o /dev/null -w "%{http_code} %{redirect_url}\n" \
--resolve app.company.local:80:127.0.0.1 http://app.company.local/

curl -k -s -o /dev/null -w "%{http_code}\n" \
--resolve app.company.local:443:10.97.0.154 https://app.company.local/

curl -k -s -o /dev/null -w "%{http_code}\n" https://10.97.0.154/
```

Output

```txt
301 https://app.company.local/
200
200
```

On the server, everything works, even when using its own IP `10.97.0.154`. This is because traffic to the server's own IP goes over the loopback interface (`lo`), and UFW always accepts loopback traffic. This explains why **"it works locally"** while external users are blocked.

## 3.7.3 Behaviour differences between the domain and the IP (after the fix)

```bash
curl -s -o /dev/null -w "%{http_code} %{redirect_url}\n" http://app.company.local/
curl -s -o /dev/null -w "%{http_code}\n" http://10.97.0.154/
curl -s http://10.97.0.154/ | grep -o "<title>.*</title>"
curl -k -s -o /dev/null -w "%{http_code}\n" https://app.company.local/
curl -k -s https://10.97.0.154/ | grep -o "<title>.*</title>"
```

Output

```txt
301 https://app.company.local/
200
<title>Welcome to nginx!</title>
200
<title>NGINX Reverse Proxy Lab</title>
```

| Request                          | Result                          | Served by                          |
| -------------------------------- | ------------------------------- | ---------------------------------- |
| `http://app.company.local/`      | `301` to HTTPS                  | `app.company.local` server block   |
| `http://10.97.0.154/`            | `200` "Welcome to nginx!"       | `default` site (`default_server`)  |
| `https://app.company.local/`     | `200` application               | `app.company.local` server block   |
| `https://10.97.0.154/`           | `200` application               | `app.company.local` (only 443 block) |

Why they differ: NGINX picks the server block using the `Host` header.

- `Host: app.company.local` matches `server_name app.company.local`.
- `Host: 10.97.0.154` matches no `server_name`. NGINX falls back to the `default_server` for that port.
  - Port 80: `/etc/nginx/sites-enabled/default` has `listen 80 default_server;`, so you get the NGINX welcome page and **no HTTPS redirect**.
  - Port 443: the app block is the only block listening on 443, so it's the default and serves the app.

Check:

```bash
ls -l /etc/nginx/sites-enabled/
sudo grep -n -E "listen|server_name" /etc/nginx/sites-enabled/default
```

```txt
app.company.local -> /etc/nginx/sites-available/app.company.local
default -> /etc/nginx/sites-available/default

22:	listen 80 default_server;
23:	listen [::]:80 default_server;
46:	server_name _;
```

## 3.7.4 Side observation

The `default` site also leaks the NGINX version, because `server_tokens off;` was only set inside the app's server blocks:

```bash
curl -s -I http://10.97.0.154/ | grep -i ^server
curl -k -s -I https://10.97.0.154/ | grep -i ^server
```

```txt
Server: nginx/1.24.0 (Ubuntu)
Server: nginx
```

Suggested hardening (not applied): disable the default site (`sudo rm /etc/nginx/sites-enabled/default`), or set `server_tokens off;` in the `http {}` block of `/etc/nginx/nginx.conf`.

> Result: the domain and the IP behave the same during the incident (both time out), so **DNS is not the cause**. When things work, they serve different content because of NGINX `server_name` and `default_server` matching.
