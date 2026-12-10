# TroubleShooting

## 1.0 The frontend works, but API requests return HTTP 502

My frontend is working because NGINX can communicate with port 3000.

But API requests return 502 Bad Gateway because NGINX cannot communicate successfully with the backend on port 5000.

Possible causes:

- Backend application is stopped.
- Backend is listening on the wrong port.
- Incorrect proxy_pass address.
- Backend is listening on an unexpected network interface.

## Verifing is backend application is working

```bash
sudo ss -tulnp | grep 5000
```

### If nothing appears checking backend responds

```bash
curl -i http://127.0.0.1:5000/api/users
```

### Check nginx logs

```bash
sudo tail -20 /var/log/nginx/app_error.log
```

### Fix the issue

```bash
pm2 start backend
```

## 2.0 NGINX returns HTTP 403 for a page that exists

### 2.1 Problem Understanding

HTTP 403 means the server understood the request but refused access.

A file can exist on the server but still be inaccessible because of Linux file permissions.

```txt
/var/www/myapp/index.html
```

The file exists, but NGINX might not have permission to read it.

Other possible causes include:

- Directory traversal permissions.
- Incorrect NGINX root configuration.
- An index file missing from a directory.
- An explicit deny all rule.

### 2.2 Find the file and check file permission

```bash
ls -l /var/www/myapp/index.html
```

### 2.3 Output for 2.2

```txt
-rw-r--r-- 1 root root 285 Dec  7 08:52 index.html
```

### 2.4 Check which user runs nginx

```bash
ps aux | grep '[n]ginx'
```

Usually, on Ubuntu, NGINX worker processes run as www-data.

### 2.5 Check wetcher that user can read file

```bash
sudo -u www-data test -r /var/www/myapp/index.html \
&& echo "Readable" \
|| echo "Not readable"
```

### 2.6 Fix the issue

```bash
sudo chmod 755 /var/www/myapp
sudo chmod 644 /var/www/myapp/index.html
```

## 3.0 The application works through localhost but not through the domain

### 3.1 Understanding the problem

My application works when I access:

```txt
http://localhost
```

But fails when I access:

```bash
http://app.company.local
```

This usually indicates a hostname resolution or NGINX virtual-host configuration issue.

> Note My domain is configured locally through the host machine's /etc/hosts file.

### 3.2 Verify Host configuration

```bash
getent hosts app.company.local
```

Expected Output

```bash
10.97.0.154 app.company.local
```

If nothing appears, my hosts configuration is missing or incorrect.

### 3.3 Check the file

```bash
cat /etc/hosts
```

It should contain

```txt
10.97.0.154 app.company.local
```

### 3.5 Inside VM verify, Nginx Configuration

```bash
sudo nginx -T | grep server_name
```

## 4.0 NGINX fails to restart after a configuration change

### 4.1 Understanding the problem

Suppose I modify my NGINX configuration and accidentally introduce a syntax error.

For example:

```bash
server {
    listen 80
    server_name app.company.local;
}
```

> Notice that the listen 80 directive is missing a semicolon.
> NGINX cannot parse this configuration.

### 4.2 Check configuration

```bash
sudo nginx -t
```

> Expected Output must say successfull if not fix the configuration and reload

## 5.0 One backend becomes unavailable while the other remains healthy

### 5.1 Understanding the problem

My architecture has two independent application services:

- Frontend: port 3000.
- Backend API: port 5000.

Suppose the backend API crashes, but the frontend remains healthy.

### 5.2 Check the ports

```bash
sudo ss -tulnp | grep -E ":3000|:5000"
```

### 5.3 Test the FE

```bash
curl -I http://127.0.0.1:3000/
```

### 5.4 Test the BE

```bash
curl -I http://127.0.0.1:5000/api/users
```

### 5.5 Test the Nginx

```bash
curl -i http://app.company.local/
curl -i http://app.company.local/api/users
```

If the frontend responds successfully but the backend connection fails, we have isolated the problem to the API service.

### 5.6 Check the nginx logs

```bash
sudo tail -30 /var/log/nginx/app_error.log
```

### 5.7 Restart the backend to fix the issue

```bash
pm2 restart backend
```
