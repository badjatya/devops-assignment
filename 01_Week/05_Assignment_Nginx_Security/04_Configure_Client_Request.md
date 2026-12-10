# Configure request body limits and connection timeouts

Now we'll protect NGINX against unnecessarily large request bodies and clients that keep connections open for too long.

## 5.4.1 Understand the directives

| Directive               | Value | Purpose                                          |
| ----------------------- | ----- | ------------------------------------------------ |
| `client_max_body_size`  | `10m` | Maximum request body size                        |
| `client_body_timeout`   | `15s` | Timeout between client body reads                |
| `client_header_timeout` | `15s` | Timeout for receiving request headers            |
| `keepalive_timeout`     | `30s` | Keep idle client connections open for 30 seconds |
| `send_timeout`          | `30s` | Timeout between successive writes to the client  |
| `proxy_connect_timeout` | `5s`  | Maximum time to establish backend connection     |
| `proxy_send_timeout`    | `30s` | Timeout between writes to backend                |
| `proxy_read_timeout`    | `30s` | Timeout between reads from backend               |

These are reasonable starting values for our small lab application. Production values should depend on application requirements.

## 5.4.2 Update the HTTPS server block

Open the configuration:

```bash
sudo vim /etc/nginx/sites-available/app.company.local
```

Inside your HTTPS server block, immediately after:

```bash
server_tokens off;
```

Add:

```bash
# Request size limit
client_max_body_size 10m;

# Client connection timeouts
client_body_timeout 15s;
client_header_timeout 15s;
keepalive_timeout 30s;
send_timeout 30s;

# Backend proxy timeouts
proxy_connect_timeout 5s;
proxy_send_timeout 30s;
proxy_read_timeout 30s;
```

## 5.4.3 Validate and reload

```bash
sudo nginx -t
```

If successful:

```bash
sudo systemctl reload nginx
```

Check:

```bash
sudo systemctl status nginx
```

## 5.4.4 Verify the application still works

```bash
curl -k --resolve app.company.local:443:127.0.0.1 \
https://app.company.local/
```

And test your backend API:

```bash
curl -k --resolve app.company.local:443:127.0.0.1 \
https://app.company.local/api/users
```

> Expected: both should return HTTP 200 with your existing application and API responses.
