# DevOps Phase 1 – Hands-on Assignments

Linux administration, Bash automation, networking troubleshooting and NGINX, done on a single Ubuntu VM. The brief is in [01_Week/assignment.md](01_Week/assignment.md).

## Environment

| | |
| --- | --- |
| **Server** | Multipass VM `devops-lab`, Ubuntu 24.04, `10.97.0.154` |
| **Host** | `10.97.0.1`; `app.company.local` is mapped to the VM in `/etc/hosts` |
| **Stack** | NGINX → frontend `127.0.0.1:3000` and backend API `127.0.0.1:5000` (Node.js apps run with PM2) |

## Repository structure

```text
.
├── README.md
└── 01_Week/
    ├── assignment.md
    ├── 00_Screenshots/
    │   ├── linux/
    │   ├── networking/
    │   └── nginx/
    ├── 01_Assignment_Linux/
    │   ├── user-management.md
    │   ├── permissions.md
    │   └── backup-script.sh
    ├── 02_Assignment_Bash/
    │   ├── readme.md
    │   └── server-health.sh
    ├── 03_Assignment_Networking/
    │   ├── 01_IP_Subnet_Routing_Gateway.md … 08_Isolating_the_Problem.md
    │   └── troubleshooting-report.md
    ├── 04_Assignment_Nginx_Reverse_Proxy/
    │   ├── 00_Server_Setup/readme.md
    │   ├── Configurations/readme.md
    │   └── troubleshooting.md
    └── 05_Assignment_Nginx_Security/
        ├── 01_Self_Signed_Certificate.md
        ├── 02_Redirect_HTTP_to_HTTPS_SERVER_TOKENS.md
        ├── 04_Configure_Client_Request.md
        ├── 05_Restrict_Access_to_Sensitive_Endpoint.md
        ├── 06_Configure_Appropriate_Security.md
        ├── 07_Nginx_Configuration.md
        └── 08_Safe_NGINX_Configuration_Rollback.md
```

## Assignments

| # | Topic | Details |
| --- | --- | --- |
| 1 | Linux administration: users, ACL permissions, disk/process checks, scheduled backups | [01_Assignment_Linux](01_Week/01_Assignment_Linux/) |
| 2 | Bash: server health monitoring script and cron job | [02_Assignment_Bash](01_Week/02_Assignment_Bash/) |
| 3 | Networking: "SSH works, website doesn't" investigation | [troubleshooting-report.md](01_Week/03_Assignment_Networking/troubleshooting-report.md) |
| 4 | NGINX reverse proxy and troubleshooting | [04_Assignment_Nginx_Reverse_Proxy](01_Week/04_Assignment_Nginx_Reverse_Proxy/) |
| 5 | NGINX security: HTTPS, headers, IP allowlist, safe config rollback | [05_Assignment_Nginx_Security](01_Week/05_Assignment_Nginx_Security/) |

Screenshots are in [01_Week/00_Screenshots](01_Week/00_Screenshots/).

## Quick test

From the host:

```bash
curl -I http://app.company.local/              # 301 → https
curl -k -I https://app.company.local/          # 200
curl -k https://app.company.local/api/health   # backend health
```

On the VM:

```bash
./server-health.sh /tmp/health.log; echo "exit=$?"
```
