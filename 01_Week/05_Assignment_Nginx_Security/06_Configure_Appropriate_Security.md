# Configure Appropriate Security

## 5.6.1 Headers we'll configure

| Header                      | Purpose                                                            |
| --------------------------- | ------------------------------------------------------------------ |
| `X-Frame-Options`           | Prevents other websites from embedding your application in frames. |
| `X-Content-Type-Options`    | Prevents MIME-type sniffing.                                       |
| `Referrer-Policy`           | Controls how much referrer information is shared.                  |
| `Content-Security-Policy`   | Controls which resources the browser can load.                     |
| `Strict-Transport-Security` | Tells browsers to use HTTPS for future requests.                   |
| `Permissions-Policy`        | Restricts access to browser features like camera and microphone.   |

## 5.6.2 Update NGINX configuration

```bash
sudo vim /etc/nginx/sites-available/app.company.local
```

Inside our HTTPS server block, below `server_tokens off;`, add:

```nginx
# Security response headers
add_header X-Frame-Options "DENY" always;

add_header X-Content-Type-Options "nosniff" always;

add_header Referrer-Policy "strict-origin-when-cross-origin" always;

add_header Content-Security-Policy "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; object-src 'none'; base-uri 'self'; frame-ancestors 'none';" always;

add_header Permissions-Policy "camera=(), microphone=(), geolocation=()" always;

# HSTS - Lab configuration
add_header Strict-Transport-Security "max-age=300" always;
```

## 5.6.3 Validate and reload

```bash
sudo nginx -t
sudo systemctl reload nginx
```

## 5.6.4 Verify security headers

```bash
curl -k -I --resolve app.company.local:443:127.0.0.1 \
https://app.company.local/
```
