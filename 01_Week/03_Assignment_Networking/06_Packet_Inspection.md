# Packet Inspection: Are Requests Reaching the Server?

`tcpdump` captures packets on the interface **before** the firewall (netfilter) processes them. So it can show whether a request reaches the server at all, and whether the server answers.

## 3.6.1 Start a capture on the server

Run inside the VM:

```bash
sudo timeout 14 tcpdump -ni eth0 -c 12 'tcp port 80 or tcp port 443'
```

- `-n` don't resolve names, `-i eth0` capture on the external interface
- `-c 12` stop after 12 packets, `timeout 14` stop after 14 seconds

## 3.6.2 Send a request from the client (host)

In another terminal on the host:

```bash
curl -k --connect-timeout 4 https://app.company.local/
```

## 3.6.3 Capture during the incident (firewall blocking)

Output

```txt
listening on eth0, link-type EN10MB (Ethernet), snapshot length 262144 bytes
15:11:53.576109 IP 10.97.0.1.46822 > 10.97.0.154.443: Flags [S], seq 4157659585, win 64240, ... length 0
15:11:54.632503 IP 10.97.0.1.46822 > 10.97.0.154.443: Flags [S], seq 4157659585, win 64240, ... length 0
15:11:55.655529 IP 10.97.0.1.46822 > 10.97.0.154.443: Flags [S], seq 4157659585, win 64240, ... length 0
15:11:56.679505 IP 10.97.0.1.46822 > 10.97.0.154.443: Flags [S], seq 4157659585, win 64240, ... length 0

4 packets captured
```

How to read it:

- `Flags [S]` = `SYN`, the client is trying to open a TCP connection.
- The **same** `seq` number repeats about once a second. These are the client's **retransmissions**.
- There is **no** `[S.]` (`SYN-ACK`) from `10.97.0.154` and no `[R]` (`RST`).

So the request **does reach the server's network interface**, but the server never answers. NGINX is listening (see [04](04_Listening_Ports_and_Processes.md)), so something between the interface and NGINX is dropping the packet. That is the firewall (see the `[UFW BLOCK]` logs in [05](05_Firewall_Rules.md)).

| What tcpdump shows                         | Meaning                                       |
| ------------------------------------------ | --------------------------------------------- |
| No packets at all                          | Not reaching the server: DNS, routing, upstream firewall or security group |
| `SYN` only, repeated, no reply             | Reaching the server but dropped: local firewall |
| `SYN` then `RST` (`[R.]`)                  | Reaching the server, but nothing is listening on the port |
| Full handshake `S`, `S.`, `.` then data    | Network is fine, look at NGINX or the application |

## 3.6.4 Capture after the fix

Same commands after `sudo ufw allow "Nginx Full"`:

Output

```txt
15:12:26.682554 IP 10.97.0.1.44968 > 10.97.0.154.443: Flags [S], seq 1219965559, win 64240, ... length 0
15:12:26.682693 IP 10.97.0.154.443 > 10.97.0.1.44968: Flags [S.], seq 1984864137, ack 1219965560, ... length 0
15:12:26.682944 IP 10.97.0.1.44968 > 10.97.0.154.443: Flags [.], ack 1, ... length 0
15:12:26.687474 IP 10.97.0.1.44968 > 10.97.0.154.443: Flags [P.], seq 1:518, ack 1, ... length 517
15:12:26.689376 IP 10.97.0.154.443 > 10.97.0.1.44968: Flags [P.], seq 1:1561, ack 518, ... length 1560
...
12 packets captured
```

Now the full TCP three-way handshake is visible (`[S]`, `[S.]`, `[.]`), followed by data (`[P.]`). The 517-byte packet is the TLS ClientHello, and the 1560-byte reply is the ServerHello and certificate.

> Result: during the incident, requests **were reaching the server** and being dropped before NGINX. After the fix, the handshake completes.
