# Phase 1 – DevOps Hands-on Assignment

## Linux Administration, Bash Scripting, Networking and NGINX

| | |
| --- | --- |
| **Assignment level** | Intermediate |
| **Environment** | Ubuntu Linux (Local VM or AWS EC2) |
| **Submission deadline** | Monday morning |
| **Submission method** | GitHub repository |

## Objective

The objective of this assignment is to evaluate your practical understanding of Linux administration, Bash scripting, networking, NGINX configuration, security and troubleshooting.

You are expected to implement the tasks independently, investigate issues, identify root causes and document your approach.

---

## Assignment 1: Linux System Administration

1. Create a user-management structure for three teams: `developers`, `devops` and `monitoring`.
2. Create appropriate users and assign them to the respective groups.
3. Create an application directory structure under `/opt/company-app/` with separate directories for:
   - Application files
   - Logs
   - Backups
   - Configuration
4. Configure ownership and permissions so that:
   - Developers can modify application files.
   - DevOps users can manage application files and configurations.
   - Monitoring users can read application logs but cannot modify them.
   - Unauthorised users cannot access sensitive configuration files.
5. A developer reports that they cannot modify a file even though they belong to the correct group. Investigate the issue and resolve it **without** applying `chmod 777`.
6. The server is running out of disk space. Identify the top five directories consuming disk space and determine whether old logs or unnecessary files can be safely cleaned.
7. Identify processes consuming unusually high CPU and memory. Explain how you would investigate whether they are legitimate or problematic.
8. Configure a scheduled backup of the application directory. Retain only the latest seven daily backups.

> **Challenge:** Make sure the backup process does not overwrite previous backups, and document how you would recover the application from a backup.

---

## Assignment 2: Bash Automation

Create a reusable server monitoring script.

### Script requirements

- Check CPU, memory and disk utilisation.
- Check whether NGINX is running.
- Check whether ports `80` and `443` are listening.
- Check whether the application backend is responding.
- Record the results with timestamps.
- Generate warnings when configured thresholds are exceeded.
- Return a non-zero exit code if a critical check fails.

### Additional requirements

- The script must accept a log file path as an argument.
- It must handle missing arguments and invalid input.
- It must not require manual intervention during execution.
- It should produce readable output suitable for troubleshooting.
- Configure a cron job to execute the script periodically.

> **Challenge:** Simulate a failure, such as stopping NGINX or consuming excessive disk space, and demonstrate that your script detects it.

---

## Assignment 3: Networking Troubleshooting

**Scenario:** Users can access the server through SSH, but the application website is not accessible. The application team says everything is working on their local machine.

### Investigation tasks

1. Verify the server's IP address, subnet, routing table and default gateway.
2. Identify the DNS configuration and verify whether the application domain resolves correctly.
3. Determine whether the server can reach the application backend.
4. Identify all listening TCP ports and the processes associated with them.
5. Investigate whether a firewall rule is blocking incoming or outgoing traffic.
6. Use packet inspection to determine whether requests are reaching the server.
7. Compare the behaviour of requests made using the domain name and the server's IP address.
8. Explain how you would isolate whether the problem is caused by DNS, firewall, routing, application availability or NGINX.

> **Challenge:** Prepare a troubleshooting report showing the sequence of checks you performed, evidence collected and root cause.

---

## Assignment 4: NGINX Reverse Proxy Architecture

**Scenario:** The company has two backend applications running on the same Ubuntu server:

| Application | Port |
| --- | --- |
| Frontend application | `3000` |
| Backend API | `5000` |

The requirement is to expose both applications through NGINX without exposing their backend ports directly to the internet.

### Implementation requirements

1. Configure NGINX to serve the frontend through `app.company.local`.
2. Configure `/api/` to forward requests to the backend application.
3. Ensure that the original client IP and relevant request headers are forwarded.
4. Configure separate access and error logs for the application.
5. Configure a custom error page for HTTP `502` and `503`.
6. Ensure backend ports are not publicly accessible.
7. Configure the server to start NGINX automatically after reboot.
8. Test HTTP response codes and verify that API requests reach the correct backend.

### Troubleshooting challenges

- The frontend works, but API requests return HTTP `502`.
- NGINX returns HTTP `403` for a page that exists.
- The application works through `localhost` but not through the domain.
- NGINX fails to restart after a configuration change.
- One backend becomes unavailable while the other remains healthy.

You must diagnose and fix each issue, explaining the root cause.

---

## Assignment 5: NGINX Security and Reliability

1. Configure HTTPS using a self-signed certificate for the lab environment.
2. Redirect HTTP requests to HTTPS.
3. Disable unnecessary NGINX server tokens.
4. Configure reasonable client request body and connection timeouts.
5. Restrict access to a sensitive endpoint based on an IP allowlist.
6. Configure appropriate security-related HTTP response headers.
7. Demonstrate how you would validate the NGINX configuration before applying changes.
8. Explain how you would implement a safe configuration rollback.

---

## Submission Requirements

### 1. GitHub repository

Create a GitHub repository named **`devops-phase1-assignment`**.

Organise your work using the following suggested structure:

```text
devops-phase1-assignment/
│
├── linux/
│   ├── user-management.md
│   ├── permissions.md
│   └── backup-script.sh
│
├── bash/
│   └── server-health.sh
│
├── networking/
│   └── troubleshooting-report.md
│
├── nginx/
│   ├── configurations/
│   ├── ssl-setup.md
│   └── troubleshooting.md
│
├── screenshots/
│   ├── linux/
│   ├── networking/
│   └── nginx/
│
└── README.md
```

You may modify this structure if you have a better way to organise your work.

### 2. Documentation

Your repository must include a `README.md` explaining:

- Assignment overview and environment details.
- Implementation approach for each assignment.
- Commands and configurations used.
- Issues encountered and how they were resolved.
- Troubleshooting steps and root causes.
- Screenshots or evidence of successful implementation.
- Instructions to reproduce and test your setup.

### 3. Important submission guidelines

- Push all source code, scripts, configuration files and documentation to GitHub.
- Use meaningful Git commit messages.
- Do **not** upload private keys, passwords, access tokens or other sensitive credentials.
- Do **not** upload large backup archives or unnecessary generated files.
- Ensure scripts have appropriate execution permissions.
- Verify that the repository is accessible before submission.
- The work must be completed independently. You may refer to official documentation and other learning resources.

### 4. Submission deadline

- **Final submission:** Monday morning.
- All assignments must be completed and pushed to the GitHub repository before the deadline.
- Share your GitHub repository URL for review.
- A practical review may also be conducted after submission. You should be prepared to demonstrate your implementation and explain the decisions made.

---

## Expected Outcome

Demonstrate a working Linux server environment with automated monitoring and backups, properly configured networking and a secure NGINX reverse proxy. You should also be able to investigate common server and application connectivity issues independently.
