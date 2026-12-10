# DNS Configuration and Domain Resolution

## 3.2.1 Check which DNS server the VM uses

```bash
resolvectl status eth0
cat /etc/resolv.conf | grep -v "^#"
```

Output

```txt
Link 2 (eth0)
    Current Scopes: DNS
         Protocols: +DefaultRoute -LLMNR -mDNS -DNSOverTLS DNSSEC=no/unsupported
Current DNS Server: 10.97.0.1
       DNS Servers: 10.97.0.1
        DNS Domain: multipass

nameserver 127.0.0.53
options edns0 trust-ad
search multipass
```

- `/etc/resolv.conf` points to `127.0.0.53`, the local `systemd-resolved` stub.
- `systemd-resolved` forwards queries to `10.97.0.1` (the Multipass dnsmasq on the host).
- The search domain is `multipass`.

## 3.2.2 Check that DNS works in general

```bash
dig +short ubuntu.com
dig +short devops-lab.multipass
```

Output

```txt
185.125.190.21
185.125.190.29
185.125.190.20

10.97.0.154
```

DNS works for public names and for the Multipass internal domain.

## 3.2.3 Resolve the application domain from the client (host)

`app.company.local` is a lab domain. It's not in public DNS, so I mapped it in the host's `/etc/hosts`:

```bash
grep company /etc/hosts
getent hosts app.company.local
```

Output

```txt
10.97.0.154 app.company.local # Multipass local lab

10.97.0.154     app.company.local
```

The domain resolves to the correct server IP from the client.

## 3.2.4 Resolve the application domain from the server

```bash
getent hosts app.company.local
dig app.company.local | grep -E "status|SERVER"
```

Output

```txt
(no output from getent)

;; ->>HEADER<<- opcode: QUERY, status: SERVFAIL, id: 12112
;; SERVER: 127.0.0.53#53(127.0.0.53) (UDP)
```

From the server itself, `app.company.local` does not resolve. This is expected, because the record only exists in the host's `/etc/hosts`. It doesn't affect users. Inside the VM I test with `curl --resolve app.company.local:443:127.0.0.1`, which skips DNS.

> `getent hosts` uses the same lookup order as applications (`/etc/hosts` first, then DNS). `dig` only asks the DNS server. If they disagree, the answer is coming from `/etc/hosts`.

## 3.2.5 Screenshot

![resolv.conf, getent, nslookup and /etc/hosts on the server](../00_Screenshots/networking/02.png)

> Result: on the client, the domain resolves to the correct IP `10.97.0.154`. **DNS is not the problem.**
