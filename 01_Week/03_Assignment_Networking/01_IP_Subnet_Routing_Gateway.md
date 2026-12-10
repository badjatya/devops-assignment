# Verify IP Address, Subnet, Routing Table and Default Gateway

Lab setup:

| Machine                  | IP            | Notes                                    |
| ------------------------ | ------------- | ---------------------------------------- |
| Host (my laptop)         | `10.97.0.1`   | Multipass bridge `mpqemubrzone1`         |
| Server (`devops-lab` VM) | `10.97.0.154` | Ubuntu 24.04, NGINX + frontend + backend |

## 3.1.1 Check the IP address and subnet

Run inside the VM:

```bash
ip -br addr show
ip addr show eth0
```

Output

```txt
lo               UNKNOWN        127.0.0.1/8 ::1/128
eth0             UP             10.97.0.154/24 metric 100 fe80::5054:ff:fe64:783/64

2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    link/ether 52:54:00:64:07:83 brd ff:ff:ff:ff:ff:ff
    inet 10.97.0.154/24 metric 100 brd 10.97.0.255 scope global eth0
```

- IP address: `10.97.0.154`
- Subnet: `/24` (`255.255.255.0`), so the network is `10.97.0.0/24`
- Broadcast: `10.97.0.255`
- Interface `eth0` is `UP` with `LOWER_UP` (the link is connected)

## 3.1.2 Check the routing table and default gateway

```bash
ip route show
```

Output

```txt
default via 10.97.0.1 dev eth0 proto dhcp src 10.97.0.154 metric 100
10.97.0.0/24 dev eth0 proto kernel scope link src 10.97.0.154 metric 100
10.97.0.1 dev eth0 proto dhcp scope link src 10.97.0.154 metric 100
```

- Default gateway: `10.97.0.1` (assigned by DHCP)
- The `10.97.0.0/24` network is directly connected on `eth0`

## 3.1.3 Check that the gateway is reachable

```bash
ip route get 10.97.0.1
ping -c 2 10.97.0.1
```

Output

```txt
10.97.0.1 dev eth0 src 10.97.0.154 uid 1000

64 bytes from 10.97.0.1: icmp_seq=1 ttl=64 time=0.297 ms
64 bytes from 10.97.0.1: icmp_seq=2 ttl=64 time=0.428 ms
2 packets transmitted, 2 received, 0% packet loss
```

## 3.1.4 Check the path to the internet

`traceroute` is not installed, so I used `tracepath`:

```bash
tracepath -n -m 5 1.1.1.1
```

Output (trimmed)

```txt
 1:  10.97.0.1                                             0.647ms
 2:  192.168.1.1                                          10.648ms
 3:  61.246.140.1                                         13.018ms
 4:  122.185.46.201                                       10.993ms
 5:  182.79.211.35                                        21.072ms asymm  6
```

Traffic leaves through the gateway `10.97.0.1`, then my home router `192.168.1.1`, then the ISP.

## 3.1.5 Check the route from the host to the server

Run on the host:

```bash
ping -c 2 10.97.0.154
```

Output

```txt
64 bytes from 10.97.0.154: icmp_seq=1 ttl=64 time=0.743 ms
64 bytes from 10.97.0.154: icmp_seq=2 ttl=64 time=0.911 ms
2 packets transmitted, 2 received, 0% packet loss
```

## 3.1.6 Screenshot

The screenshot also shows internet reachability through the gateway (`ip route get 8.8.8.8` and `ping 8.8.8.8`).

![IP address, routing table, gateway and internet reachability](../00_Screenshots/networking/image.png)

> Result: IP, subnet, routing and gateway are all correct, and the server is reachable at layer 3. **Routing is not the problem.**
