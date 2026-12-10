# Validate the NGINX configuration before applying changes

## 5.7.1 Edit configuration

```bash
sudo vim /etc/nginx/sites-available/app.company.local
```

## 5.7.2 Validate

```bash
sudo nginx -t
```

## 5.7.3 Apply changes only if validation succeeds

```bash
sudo systemctl reload nginx
```

## 5.7.4 Verify service

```bash
sudo systemctl is-active nginx
```
