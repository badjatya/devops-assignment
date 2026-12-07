# 01 Assignment User Management

## 1.1 Groups Creation

I am creating three groups `developers`, `devops` and `monitoring` in my `local vm` created using `multipass`

### 1.1.1 Creation

```bash
sudo groupadd developers
sudo groupadd devops
sudo groupadd monitoring
```

### 1.1.2 Verifying group creation

```bash
getent group developers
getent group devops
getent group monitoring
```

### 1.1.3 Output of 1.1.2

```txt
developers:x:1001:
devops:x:1002:
monitoring:x:1003:
```

## 1.2 Create Users

I am creating three users, one for each group. Below mentions who belongs to which group.

```txt
developers: mayur
devops: archit
monitoring: niki
```

### 1.2.1 Creating 3 users

```bash
sudo adduser mayur
sudo adduser archit
sudo adduser niki
```

### 1.2.2 Verify User Created

```bash
getent passwd mayur
getent passwd archit
getent passwd niki
```

### 1.2.3 Output of 1.2.2

```txt
mayur:x:1004:1004:,,,:/home/mayur:/bin/bash
archit:x:1005:1005:,,,:/home/archit:/bin/bash
niki:x:1006:1006:,,,:/home/niki:/bin/bash
```

## 1.3 Assign Group to Users

I am assigning groups to the respective users.

### 1.3.1 Group Assignment

```bash
sudo usermod -aG developers mayur
sudo usermod -aG devops archit
sudo usermod -aG monitoring niki
```

### 1.3.2 Verify user is assigned group

```bash
id mayur
id archit
id niki
```

### 1.3.3 Output of 1.3.2

```txt
uid=1004(mayur) gid=1004(mayur) groups=1004(mayur),100(users),1001(developers)
uid=1005(archit) gid=1005(archit) groups=1005(archit),100(users),1002(devops)
uid=1006(niki) gid=1006(niki) groups=1006(niki),100(users),1003(monitoring)
```

## 1.4 Create Directories

I am creating `company-app` directory inside `/opt` directory and I am also creating seperate directories inside `/opt/company-app/` for `application_files`, `logs`, `backups`, and `configuration`.

### 1.4.1 Directory Creation

```bash
sudo mkdir -p /opt/company-app/{application_files,logs,backups,configuration}
```

### 1.4.2 Verification

```bash
ls -l /opt/company-app
```

### 1.4.3 Output for 1.4.2

```txt
total 16
drwxr-xr-x 2 root root 4096 Dec  4 12:13 application_files
drwxr-xr-x 2 root root 4096 Dec  4 12:13 backups
drwxr-xr-x 2 root root 4096 Dec  4 12:13 configuration
drwxr-xr-x 2 root root 4096 Dec  4 12:13 logs
```
