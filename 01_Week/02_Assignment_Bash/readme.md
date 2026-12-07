# Assignment 2: Bash Automation

## Objective

Created a reusable Bash script to monitor server health and automatically record monitoring results.

## 2.1 Monitoring Checks

- CPU utilisation (Warning above 80%)
- Memory utilisation (Warning above 80%)
- Disk utilisation (Warning above 80%)
- NGINX service status
- Port 80 and 443 availability
- Application backend health check

## 2.2 Script Features

- Accepts log file path as an argument.
- Validates missing arguments and invalid paths.
- Records monitoring results with timestamps.
- Generates warnings when resource thresholds are exceeded.
- Returns exit code 1 when critical checks fail.
- Returns exit code 0 when critical checks pass.

## 2.3 Execution

```bash
chmod +x monitor.sh

./monitor.sh ~/server-monitor/monitor.log
```

## 2.4 Failure Simulation

Stopped NGINX:

```bash
sudo systemctl stop nginx
```

Executed monitoring script and verified:

- NGINX failure detected.
- Ports 80 and 443 checked.
- Critical failure recorded in log.
- Exit code returned as 1.

Restored NGINX:

```bash
sudo systemctl start nginx
```

## 2.5 Cron Configuration

Configured the script to execute every 5 minutes.

```bash
*/5 * * * * /home/ubuntu/server-monitor/monitor.sh /home/ubuntu/server-monitor/monitor.log >/dev/null 2>&1
```

## 2.6 Log Verification

```bash
tail -20 ~/server-monitor/monitor.log
```

## 2.7 Conclusion

Successfully automated server monitoring using Bash scripting and Cron.
