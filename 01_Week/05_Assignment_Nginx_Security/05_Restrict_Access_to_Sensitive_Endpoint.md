# Restrict Access to Sensitive Endpoint

## 5.5.1 Add a protected endpoint

Open your configuration:

```bash
sudo vim /etc/nginx/sites-available/app.company.local
```

Inside the HTTPS server block, add this location before the existing location / block:

```nginx

# Sensitive admin endpoint
location = /api/admin {
    allow 10.97.0.1;
    deny all;

    proxy_pass http://127.0.0.1:5000;

    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
```

## 5.5.2 Validate and reload

```bash
sudo nginx -t
sudo systemctl reload nginx
```

## 5.5.3 Test access from the VM

Run this inside your Ubuntu VM:

```bash
curl -k -i https://app.company.local/api/admin
```

Expected:

```txt
HTTP/1.1 403 Forbidden
```

Why? Because the request originates from 127.0.0.1, which isn't in our allowlist.

## 5.5.4 Testing access from my host machine

```bash
curl -k -i --resolve app.company.local:443:10.97.0.154 \
https://app.company.local/api/admin
```

Expected:

- NGINX should allow the request because my host IP is 10.97.0.1.
- The backend might return 404 if /api/admin doesn't exist in my application. That's okay for this access-control test: we're checking that NGINX doesn't return 403.
