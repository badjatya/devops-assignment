# Is a Firewall Rule Blocking Traffic?

## 3.5.1 Test the ports from the client (host)

```bash
nc -zv -w 3 10.97.0.154 22
nc -zv -w 3 10.97.0.154 80
nc -zv -w 3 10.97.0.154 443
```

Output

```txt
Connection to 10.97.0.154 22 port [tcp/ssh] succeeded!
nc: connect to 10.97.0.154 port 80 (tcp) timed out: Operation now in progress
nc: connect to 10.97.0.154 port 443 (tcp) timed out: Operation now in progress
```

Port 22 works, but 80 and 443 **time out**, even though NGINX is listening on them (see [04](04_Listening_Ports_and_Processes.md)).

- **Timeout** = the packet was silently dropped. This usually points to a firewall.
- **Connection refused** = the packet arrived but nothing is listening on the port.

## 3.5.2 Check UFW status

```bash
sudo ufw status verbose
```

Output

```txt
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), disabled (routed)
New profiles: skip

To                         Action      From
--                         ------      ----
22/tcp (OpenSSH)           ALLOW IN    Anywhere
22/tcp (OpenSSH (v6))      ALLOW IN    Anywhere (v6)
```

UFW is active with **default deny incoming**, and the only allow rule is for SSH (22). Nothing allows 80 or 443, so they are dropped. **This is the root cause.**

## 3.5.3 Confirm with iptables (what UFW actually programmed)

```bash
sudo iptables -L INPUT -n -v --line-numbers | head -8
sudo iptables -L ufw-user-input -n -v --line-numbers
```

Output

```txt
Chain INPUT (policy DROP 21 packets, 1260 bytes)
num   pkts bytes target     prot opt in     out     source               destination
1      319 39549 ufw-before-logging-input  0    --  *      *       0.0.0.0/0            0.0.0.0/0
2      319 39549 ufw-before-input  0    --  *      *       0.0.0.0/0            0.0.0.0/0
...

Chain ufw-user-input (1 references)
num   pkts bytes target     prot opt in     out     source               destination
1        6   460 ACCEPT     6    --  *      *       0.0.0.0/0            0.0.0.0/0            tcp dpt:22 /* 'dapp_OpenSSH' */
```

The `INPUT` chain policy is `DROP`, and 21 packets have already been dropped. The only `ACCEPT` rule in the user chain is for port 22.

## 3.5.4 Check the UFW logs for blocked packets

```bash
sudo grep "UFW BLOCK" /var/log/ufw.log | grep -E "DPT=(80|443) " | tail -5
```

Output (trimmed)

```txt
... kernel: [UFW BLOCK] IN=eth0 OUT= ... SRC=10.97.0.1 DST=10.97.0.154 ... PROTO=TCP SPT=48106 DPT=80 WINDOW=64240 RES=0x00 SYN URGP=0
... kernel: [UFW BLOCK] IN=eth0 OUT= ... SRC=10.97.0.1 DST=10.97.0.154 ... PROTO=TCP SPT=48106 DPT=80 WINDOW=64240 RES=0x00 SYN URGP=0
... kernel: [UFW BLOCK] IN=eth0 OUT= ... SRC=10.97.0.1 DST=10.97.0.154 ... PROTO=TCP SPT=56846 DPT=443 WINDOW=64240 RES=0x00 SYN URGP=0
```

This is direct evidence: the client's (`10.97.0.1`) `SYN` packets to ports 80 and 443 are being blocked by UFW.

## 3.5.5 Check outgoing traffic

```bash
nc -zv -w 3 1.1.1.1 443
curl -s -o /dev/null -w "outbound https -> %{http_code}\n" https://ubuntu.com
```

Output

```txt
Connection to 1.1.1.1 443 port [tcp/https] succeeded!
outbound https -> 200
```

The default for outgoing traffic is `allow`, and outbound connections work. **Only incoming traffic is blocked.**

## 3.5.6 Fix: allow HTTP and HTTPS

Check what the UFW app profile opens:

```bash
sudo ufw app info "Nginx Full"
```

```txt
Profile: Nginx Full
Title: Web Server (Nginx, HTTP + HTTPS)
Ports:
  80,443/tcp
```

Allow it:

```bash
sudo ufw allow "Nginx Full"
sudo ufw status verbose
```

Output

```txt
Rule added
Rule added (v6)

To                         Action      From
--                         ------      ----
22/tcp (OpenSSH)           ALLOW IN    Anywhere
80,443/tcp (Nginx Full)    ALLOW IN    Anywhere
22/tcp (OpenSSH (v6))      ALLOW IN    Anywhere (v6)
80,443/tcp (Nginx Full (v6)) ALLOW IN    Anywhere (v6)
```

I kept UFW enabled instead of disabling it. With default deny, ports 3000 and 5000 stay closed to the outside, which is the assignment 4 requirement.

> Important: always run `sudo ufw allow OpenSSH` **before** `sudo ufw enable`, otherwise you can lock yourself out of SSH.
