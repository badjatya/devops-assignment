# Redirect HTTP to HTTPS AND Server Token

## 5.2.1 Edit the NGINX configuration

```bash
sudo vim /etc/nginx/sites-available/app.company.local
```

Type this

```txt

# HTTP: Redirect all requests to HTTPS
server {
    listen 80;
    server_name app.company.local;

    server_tokens off;

    return 301 https://$host$request_uri;
}

# HTTPS: Main application server
server {
    listen 443 ssl;
    server_name app.company.local;

    # SSL certificate
    ssl_certificate /etc/nginx/ssl/app.crt;
    ssl_certificate_key /etc/nginx/ssl/app.key;

    # Allow modern TLS versions
    ssl_protocols TLSv1.2 TLSv1.3;

    # Hide NGINX version information
    server_tokens off;

    access_log /var/log/nginx/app_access.log;
    error_log /var/log/nginx/app_error.log;

    # Frontend
    location / {
        proxy_pass http://127.0.0.1:3000;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        proxy_intercept_errors on;
    }

    # Backend API
    location /api/ {
        proxy_pass http://127.0.0.1:5000;

        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        proxy_intercept_errors on;
    }

    # Custom error page
    error_page 502 503 /50x.html;

    location = /50x.html {
        root /var/www/html;
        internal;
    }
}
```

## 5.2.2 Validate Configuration

```bash
sudo nginx -t
```

## 5.2.3 Reload Configuration

```bash
sudo systemctl reload nginx
```

## 5.2.4 Check status

```bash
sudo systemctl status nginx
```

## 5.2.5 testing HTTP Redirection

```bash
curl -I --resolve app.company.local:80:127.0.0.1 \
http://app.company.local/
```

Expected output:

```txt
HTTP/1.1 301 Moved Permanently
Location: https://app.company.local/
```

This confirms HTTP redirects to HTTPS.

## 5.2.6 Test HTTPS

```bash
curl -k -I --resolve app.company.local:443:127.0.0.1 \
https://app.company.local/
```

Here, -k tells curl to accept our self-signed certificate for testing.

Expected output should contain something like:

```txt
HTTP/1.1 200 OK
Server: nginx
```

The server header should not reveal the NGINX version.

We might still see Server: nginx. That's normal: server_tokens off hides the version, not the product name.
