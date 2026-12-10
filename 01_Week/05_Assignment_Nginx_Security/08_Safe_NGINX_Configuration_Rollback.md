# Safe NGINX Configuration Rollback

## 5.8.1 Create a backup of the working configuration

Run inside your VM:

```bash
sudo cp -a /etc/nginx/sites-available/app.company.local \
/etc/nginx/sites-available/app.company.local.working
```

Verify the backup:

```bash
sudo ls -l /etc/nginx/sites-available/app.company.local*
```

## 5.8.2 Simulate a bad configuration

```bash
sudo vim /etc/nginx/sites-available/app.company.local
```

Temporarily add this invalid directive inside the HTTPS server block:

```bash
invalid_directive on;
```

Save and exit, then test:

```bash
sudo nginx -t
```

Expected result
NGINX should report an error such as unknown directive "invalid_directive".

## 5.8.3 Restore the working configuration

Copy the backup over the broken configuration:

```bash
sudo cp -a /etc/nginx/sites-available/app.company.local.working \
/etc/nginx/sites-available/app.company.local
```

Test it:

```bash
sudo nginx -t
```

If successful, reload NGINX:

```bash
sudo systemctl reload nginx
sudo systemctl is-active nginx
```

Expected output:

```txt
active
```

## 5.8.4 Verify the application

```bash
curl -k -s -o /dev/null -w "%{http_code}\n" \
--resolve app.company.local:443:127.0.0.1 \
https://app.company.local/
```

> Expected: `200`

Check HTTP redirect:

```bash
curl -s -o /dev/null -w "%{http_code}\n" \
--resolve app.company.local:80:127.0.0.1 \
http://app.company.local/
```

> Expected: `301`
