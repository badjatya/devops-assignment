# Slef Signed Certificate

## 5.1.1 Create an SSL directory

```bash
sudo mkdir -p /etc/nginx/ssl
sudo chmod 700 /etc/nginx/ssl
```

## 5.1.2 Generate the certificate

Run:

```bash
sudo openssl req -x509 -nodes -days 365 \
-newkey rsa:2048 \
-keyout /etc/nginx/ssl/app.key \
-out /etc/nginx/ssl/app.crt \
-subj "/C=IN/ST=Madhya Pradesh/L=Indore/O=DevOps Lab/CN=app.company.local" \
-addext "subjectAltName=DNS:app.company.local,IP:10.97.0.154"
```

## 5.1.3 Secure the private key

```bash
sudo chmod 600 /etc/nginx/ssl/app.key
sudo chmod 644 /etc/nginx/ssl/app.crt
```

The private key should not be readable by ordinary users.

## 5.1.4 Verify the certificate

```bash
sudo openssl x509 -in /etc/nginx/ssl/app.crt -noout -text
```

We should find:

- Issuer and Subject information.
- Validity period.
- Public key information.
- Subject Alternative Name containing app.company.local and 10.97.0.154.
