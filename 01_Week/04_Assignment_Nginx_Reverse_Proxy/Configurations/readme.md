# Nginx Configuration

I have created two servers and using nginx to serve them in multipass local vm

## 1. Create Nginx Configuration

```bash
sudo vim /etc/nginx/sites-available/app.company.local
```

## 2. Write the below config

```txt
server {
    listen 80;
    server_name 10.97.0.154;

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

## 3. Enable the configuration

```bash
sudo ln -s /etc/nginx/sites-available/app.company.local /etc/nginx/sites-enabled/
```

## 4. Check Nginx Configuration

```bash
sudo nginx -t
```

## 5. Reload Nginx

```bash
sudo systemctl reload nginx
```

## 6. Check Nginx Status

```bash
sudo systemctl status nginx
```

## 7. Check Hostname

```bash
hostname -I
```

## 8. Installing `pm2`

```bash
sudo npm install -g pm2
```

## 9. Verify `pm2` is installed

```bash
pm2 -v # Output: 7.1.4
```

## 10. Configure pm2

```bash
vim ~/reverse-proxy-lab/ecosystem.config.js
```

Paste it

```txt

module.exports = {
    apps: [
        {
            name: 'frontend',
            script: 'server.js',
            cwd: './frontend',
            autorestart: true,
            watch: false,
            max_restarts: 10
        },
        {
            name: 'backend',
            script: 'server.js',
            cwd: './backend',
            autorestart: true,
            watch: false,
            max_restarts: 10
        }
    ]
};
```

## 11. Start Both the server using pm2

```bash
cd ~/reverse-proxy-lab
pm2 start ecosystem.config.js
```

## 12. Check pm2 status

```bash
pm2 status
```

## 13. Enable automatic restart

```bash
pm2 startup
```

## 14. Output from above command, copy and run it

```txt
sudo env PATH=$PATH:/usr/bin /usr/local/lib/node_modules/pm2/bin/pm2 startup systemd -u ubuntu --hp /home/ubuntu
```

## 15. Save it

```bash
pm2 save
```

## 16. Configure custom error page

```bash
sudo vim /var/www/html/50x.html
```

Paste it

```txt
<!DOCTYPE html>
<html>
<head>
    <title>Application Unavailable</title>

    <style>
        body {
            font-family: Arial;
            text-align: center;
            padding: 100px;
            background: #f4f6f9;
        }

        .container {
            background: white;
            padding: 40px;
            border-radius: 10px;
        }

        h1 {
            color: #dc2626;
        }
    </style>
</head>

<body>
    <div class="container">
        <h1>Service Temporarily Unavailable</h1>

        <p>Our application is currently unavailable.</p>

        <p>Please try again later.</p>

        <p>HTTP Error: 502 / 503</p>
    </div>
</body>
</html>
```

## 17. Ensure backend ports are not publically exposed

I am making sure only port `80` is accessible and not any other port.

### 17.1 Command to check

```bash
sudo ss -tulnp
```

### 17.2 Output for 17.1

```txt
LISTEN 0 511 127.0.0.1:3000 0.0.0.0:* users:(("node",pid=1234))
LISTEN 0 511 127.0.0.1:5000 0.0.0.0:* users:(("node",pid=1235))
LISTEN 0 511 0.0.0.0:80   0.0.0.0:* users:(("nginx",pid=1000))
```

> Only nginx port is exposed as it has `0.0.0.0` while FE and BE have `127.0.0.1`

## 18. Enable automatic startup Nginx

### 18.1 Command to start nginx

```bash
sudo systemctl enable nginx
```

### 18.2 Start Nginx

```bash
sudo systemctl start nginx
```

### 18.3 Command to verify nginx

```bash
sudo systemctl is-enabled nginx
```
