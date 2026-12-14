# 🌐 Day 4: Networking for Cloud & DevOps

> Part of my **DevOps Zero to Hero** journey with [TrainWithShubham](https://www.youtube.com/@TrainWithShubham). I am documenting everything I learn, including the errors I hit and how I fixed them.

**Background:** Cloud (AWS) and Linux
**Goal of this day:** Understand how data actually travels from my laptop to a server, so that I can debug network problems in Cloud and DevOps with logic instead of guesswork.

---

## 📑 Table of Contents

1. [What is the Internet?](#1-what-is-the-internet)
2. [How Data Travels Between Devices](#2-how-data-travels-between-devices)
3. [Network Devices: Hub, Switch, Router](#3-network-devices-hub-switch-router)
4. [IP Addressing: IPv4 and IPv6](#4-ip-addressing-ipv4-and-ipv6)
5. [Public vs Private IP](#5-public-vs-private-ip)
6. [Subnetting and CIDR](#6-subnetting-and-cidr)
7. [DNS](#7-dns-domain-name-system)
8. [OSI Model and TCP/IP Model](#8-osi-model-and-tcpip-model)
9. [Packet, Latency and Bandwidth](#9-packet-latency-and-bandwidth)
10. [HTTP and HTTPS](#10-http-and-https)
11. [SSL/TLS](#11-ssltls)
12. [TCP Three-Way Handshake](#12-tcp-three-way-handshake)
13. [The Full Journey of One Request](#13-the-full-journey-of-one-request)
14. [Hands-on Lab: Debugging a DNS Failure](#14-hands-on-lab-debugging-a-dns-failure)
15. [Command Cheat Sheet](#15-command-cheat-sheet)
16. [Mapping to AWS](#16-mapping-to-aws)
17. [Topics to Explore Next](#17-topics-to-explore-next)
18. [Resources](#18-resources)

---

## 1. What is the Internet?

The internet is a **global network of networks**. Millions of smaller networks (homes, offices, data centers, ISPs) are connected to each other using common rules called **protocols** (TCP/IP, HTTP, DNS, and so on).

### 🌊 Myth: "The internet runs on satellites"

Most international internet traffic travels through **submarine (undersea) fiber-optic cables**, not satellites. A commonly quoted figure is that more than 95% of international data goes through these cables.

- Cables are laid on the ocean floor by specialized ships.
- Inside the cable are thin strands of glass fiber that carry data as **pulses of light**.
- The part on the seabed is only about as thick as a garden hose, protected by layers of insulation and steel.
- Satellites are useful for remote areas, ships and aircraft, but they have **higher latency** (especially geostationary ones) and **less capacity** than fiber.

🗺️ Live map of undersea cables: [submarinecablemap.com](https://www.submarinecablemap.com)

---

## 2. How Data Travels Between Devices

Data is never sent as one big block. It is:

1. **Broken into small pieces** called packets.
2. Each packet gets a **header** (source IP, destination IP, port, sequence number).
3. Packets travel through routers, and **each may take a different path**.
4. At the destination, packets are **reassembled in the correct order**.

This is called **packet switching**, and it is what makes the internet resilient. If one path fails, packets are routed through another one.

---

## 3. Network Devices: Hub, Switch, Router

| Device | Works at (OSI) | What it does | Key point |
|--------|----------------|--------------|-----------|
| **Hub** | Layer 1 (Physical) | Receives data and broadcasts it to **all** connected devices | No intelligence, wasteful, insecure. Mostly obsolete. |
| **Switch** | Layer 2 (Data Link) | Learns MAC addresses and sends data only to the **intended device** | Connects devices **within the same network (LAN)** |
| **Router** | Layer 3 (Network) | Reads IP addresses and forwards packets **between different networks** | Connects your LAN to the internet |

**Simple analogy:**
- Hub = a person shouting a message in a room
- Switch = a postman who delivers to the exact flat
- Router = the postal system that connects different cities

---

## 4. IP Addressing: IPv4 and IPv6

An **IP address** is the logical address of a device on a network.

| | IPv4 | IPv6 |
|---|------|------|
| Size | 32 bits | 128 bits |
| Format | Four decimal numbers: `192.168.1.10` | Eight groups of hex: `2001:0db8:85a3::8a2e:0370:7334` |
| Total addresses | About 4.3 billion | About 3.4 × 10³⁸ |
| Status | Running out, so NAT is widely used | Designed to solve exhaustion |

IPv6 allows leading zeros to be dropped and one run of zero-groups to be replaced with `::`.

---

## 5. Public vs Private IP

- **Public IP:** unique on the internet, assigned by your ISP or cloud provider. Reachable from outside.
- **Private IP:** used inside a local network. Not routable on the public internet.

### Private IPv4 ranges (RFC 1918)

| Range | CIDR | Typical use |
|-------|------|-------------|
| 10.0.0.0 – 10.255.255.255 | `10.0.0.0/8` | Large networks, AWS VPCs |
| 172.16.0.0 – 172.31.255.255 | `172.16.0.0/12` | Medium networks, AWS default VPC |
| 192.168.0.0 – 192.168.255.255 | `192.168.0.0/16` | Home and small office |

Many private devices share one public IP using **NAT (Network Address Translation)**. In AWS, a **NAT Gateway** lets private-subnet instances reach the internet without being reachable from it.

---

## 6. Subnetting and CIDR

**CIDR (Classless Inter-Domain Routing)** notation writes an IP range as `IP/prefix`. The prefix tells how many bits belong to the **network part**. The remaining bits are for **hosts**.

```
10.0.0.0/16
 │         └── first 16 bits = network, remaining 16 bits = hosts
 └── network address
```

### Quick reference

| CIDR | Subnet mask | Total IPs | Common use |
|------|-------------|-----------|------------|
| /8  | 255.0.0.0       | 16,777,216 | Very large networks |
| /16 | 255.255.0.0     | 65,536 | AWS VPC |
| /24 | 255.255.255.0   | 256 | Typical subnet |
| /28 | 255.255.255.240 | 16 | Smallest AWS subnet |
| /32 | 255.255.255.255 | 1 | A single host |

**Formula:** total IPs = `2^(32 − prefix)`

### Subnetting example

Split `10.0.0.0/16` into smaller subnets:

| Subnet | CIDR | Purpose |
|--------|------|---------|
| Public subnet A | `10.0.1.0/24` | Load balancer, bastion host |
| Public subnet B | `10.0.2.0/24` | Same, in another Availability Zone |
| Private subnet A | `10.0.11.0/24` | Application servers |
| Private subnet B | `10.0.12.0/24` | Database |

> 📌 **AWS note:** AWS reserves **5 IP addresses** in every subnet (network address, VPC router, DNS, future use, broadcast). So a `/24` gives **251** usable IPs, not 254 or 256. VPC CIDR blocks can range from `/16` to `/28`.

---

## 7. DNS (Domain Name System)

DNS converts human-readable names (`google.com`) into IP addresses. Think of it as the **phonebook of the internet**.

### Resolution flow

```
Browser cache → OS cache → /etc/hosts → Recursive Resolver (ISP / 8.8.8.8)
      → Root server → TLD server (.com) → Authoritative name server → IP returned
```

### Common record types

| Record | Purpose | Example |
|--------|---------|---------|
| **A** | Name → IPv4 | `example.com → 93.184.216.34` |
| **AAAA** | Name → IPv6 | `example.com → 2606:2800:...` |
| **CNAME** | Alias to another name | `www → example.com` |
| **MX** | Mail servers | `mail.example.com` |
| **NS** | Authoritative name servers | `ns1.example.com` |
| **TXT** | Text data (SPF, verification) | `"v=spf1 ..."` |

DNS normally uses **port 53** (UDP, and TCP for large responses). In AWS, the managed DNS service is **Route 53**.

---

## 8. OSI Model and TCP/IP Model

### OSI model (7 layers)

| # | Layer | Role | Examples |
|---|-------|------|----------|
| 7 | Application | User-facing protocols | HTTP, DNS, SSH, FTP |
| 6 | Presentation | Encryption, encoding, compression | TLS, JPEG |
| 5 | Session | Opening and closing sessions | Session management |
| 4 | Transport | End-to-end delivery, ports | TCP, UDP |
| 3 | Network | IP addressing and routing | IP, ICMP, Router |
| 2 | Data Link | MAC addressing, local delivery | Ethernet, Switch |
| 1 | Physical | Bits on the wire or air | Cables, Wi-Fi, Fiber |

Memory trick (top to bottom): **A**ll **P**eople **S**eem **T**o **N**eed **D**ata **P**rocessing.

### TCP/IP model (4 layers)

| TCP/IP Layer | Maps to OSI | Protocols |
|--------------|-------------|-----------|
| Application | 5, 6, 7 | HTTP, HTTPS, DNS, SSH |
| Transport | 4 | TCP, UDP |
| Internet | 3 | IP, ICMP |
| Network Access | 1, 2 | Ethernet, Wi-Fi |

> OSI is a **conceptual** reference model. TCP/IP is the model the real internet **actually uses**.

### TCP vs UDP

| | TCP | UDP |
|---|-----|-----|
| Connection | Connection-oriented (handshake) | Connectionless |
| Reliability | Guaranteed, ordered delivery | No guarantee |
| Speed | Slower | Faster |
| Use cases | Web, SSH, email | DNS queries, video streaming, gaming |

---

## 9. Packet, Latency and Bandwidth

- **Packet:** a small unit of data with a header (addressing info) and a payload (actual data).
- **Bandwidth:** the maximum amount of data that can be transferred per second (Mbps, Gbps). It is the **width of the road**.
- **Latency:** the time a packet takes to travel from source to destination (ms). It is the **time to cover the distance**.
- **Throughput:** the data rate you actually achieve in practice.

> A wide road (high bandwidth) does not help if the distance is long (high latency). Streaming needs bandwidth. Gaming and real-time calls need low latency.

Latency is influenced by **physical distance**, number of hops, congestion and processing time. This is why **CDNs** and choosing the **nearest cloud region** matter.

---

## 10. HTTP and HTTPS

| | HTTP | HTTPS |
|---|------|-------|
| Port | 80 | 443 |
| Encryption | ❌ Plain text | ✅ Encrypted with TLS |
| Safe for logins and payments | No | Yes |

### Common HTTP methods

`GET` (read), `POST` (create), `PUT` (update/replace), `DELETE` (remove)

### Common status codes

| Code | Meaning |
|------|---------|
| 200 | OK |
| 301 / 302 | Redirect |
| 400 | Bad request |
| 401 / 403 | Unauthorized / Forbidden |
| 404 | Not found |
| 500 | Internal server error |
| 502 / 503 / 504 | Bad gateway / Service unavailable / Gateway timeout (often seen with load balancers) |

---

## 11. SSL/TLS

**TLS (Transport Layer Security)** is the modern successor of **SSL**. People still say "SSL certificate", but SSL itself is deprecated and TLS is what is actually used.

TLS provides:
1. **Encryption:** nobody in the middle can read the data
2. **Authentication:** the server proves its identity using a certificate issued by a trusted Certificate Authority (CA)
3. **Integrity:** data cannot be modified without detection

### Simplified TLS handshake

```
Client                                      Server
  │ ── ClientHello (supported versions) ──▶   │
  │ ◀── ServerHello + Certificate ─────────   │
  │   (client verifies certificate with CA)   │
  │ ── Key exchange ───────────────────────▶  │
  │ ◀──────────── Finished ────────────────   │
  │ ══════ Encrypted application data ═══════ │
```

In AWS, **ACM (AWS Certificate Manager)** issues and renews certificates, usually attached to an ALB or CloudFront.

---

## 12. TCP Three-Way Handshake

Before any real data is sent over TCP, client and server establish a connection:

```
Client                          Server
  │ ──────── SYN ────────────▶    │   "I want to connect"
  │ ◀─────── SYN-ACK ─────────    │   "OK, I am ready too"
  │ ──────── ACK ────────────▶    │   "Confirmed"
  │ ═════ Connection established ═════
```

The connection is closed using a **FIN / ACK** exchange. In AWS, a connection that hangs at the SYN stage often points to a **Security Group, NACL or firewall** blocking the port.

---

## 13. The Full Journey of One Request

What happens when I type `https://google.com` in the browser:

```mermaid
sequenceDiagram
    participant L as 💻 Laptop
    participant W as 📶 Wi-Fi Router
    participant I as 🏢 ISP
    participant D as 📖 DNS Resolver
    participant G as 🖥️ Google Server

    L->>W: 1. Request leaves device
    W->>I: 2. Router forwards to ISP (NAT applied)
    I->>D: 3. DNS query: google.com?
    D-->>L: 4. IP address returned
    L->>G: 5. TCP 3-way handshake (SYN, SYN-ACK, ACK)
    L->>G: 6. TLS handshake (secure channel)
    L->>G: 7. HTTP GET request (encrypted)
    Note over I,G: Traffic crosses undersea cables 🌊
    G-->>L: 8. HTTP response (HTML, CSS, JS)
```

**Step by step:**
1. The browser checks its cache. If the IP is unknown, it asks the DNS resolver.
2. The DNS resolver returns the IP address of the server.
3. The laptop sends packets to the Wi-Fi router (default gateway).
4. The router translates the private IP to a public IP (NAT) and forwards to the ISP.
5. The ISP routes packets hop by hop, across countries and oceans through submarine cables.
6. A TCP connection is set up (3-way handshake), then TLS is negotiated.
7. The HTTP request is sent. The server responds, and the browser renders the page.

---

## 14. Hands-on Lab: Debugging a DNS Failure

> ⚠️ **Note:** Replace the sample outputs below with the screenshots/output from your own lab run.

### 🔴 Problem
On a Linux machine, `ping 8.8.8.8` worked, but `ping google.com` failed.

```bash
$ ping -c 3 8.8.8.8
64 bytes from 8.8.8.8: icmp_seq=1 ttl=117 time=12.3 ms
...

$ ping -c 3 google.com
ping: google.com: Temporary failure in name resolution
```

### 🧠 My Debugging Logic

| Observation | Conclusion |
|-------------|-----------|
| `ping 8.8.8.8` works | Network connectivity and routing are fine |
| `ping google.com` fails | The problem is in the **name → IP** step, which is **DNS** |

So I did not touch the network settings. I went straight to the DNS configuration.

### 🔍 Investigation

```bash
# 1. Check which DNS server the system is using
cat /etc/resolv.conf

# 2. Query DNS directly to confirm
dig google.com
nslookup google.com

# 3. Query a known-good DNS server to compare
dig @8.8.8.8 google.com
```

`dig @8.8.8.8 google.com` returned an answer, but the default `dig google.com` timed out. That confirmed the configured nameserver was wrong.

### ✅ Fix

```bash
sudo nano /etc/resolv.conf
# Set a valid nameserver:
nameserver 8.8.8.8
```

```bash
$ ping -c 3 google.com
64 bytes from ... time=14.1 ms   ✅
```

> 💡 **Tip:** On many modern Linux distributions, `/etc/resolv.conf` is managed by **systemd-resolved** or NetworkManager, and manual edits may get overwritten. In that case use `resolvectl status` to inspect and configure DNS properly.

### 📚 Lesson Learned
**Debug layer by layer.** First check whether the IP is reachable, then DNS, then the path, then the application.

```
ping <IP>  →  ping <domain>  →  traceroute  →  curl -v
```

---

## 15. Command Cheat Sheet

| Command | Purpose |
|---------|---------|
| `ping <host>` | Check reachability and latency (ICMP) |
| `traceroute <host>` | Show every hop and latency to the destination |
| `mtr <host>` | Live combination of ping and traceroute |
| `dig <domain>` | Detailed DNS lookup |
| `nslookup <domain>` | Simple DNS lookup |
| `curl -v <url>` | See DNS, TCP, TLS and HTTP details of a request |
| `curl -I <url>` | Fetch only HTTP headers |
| `ip addr` | Show IP addresses of interfaces |
| `ip route` | Show routing table and default gateway |
| `ss -tulnp` | Show listening ports and processes |
| `netstat -tulnp` | Older alternative to `ss` |
| `nc -zv <host> <port>` | Test if a specific port is open |
| `tcpdump -i eth0` | Capture packets (advanced) |
| `cat /etc/resolv.conf` | See configured DNS servers |
| `hostname -I` | Show the machine's IP addresses |

### Troubleshooting ladder

```
1. ip addr / ip route    → Do I have an IP and a gateway?
2. ping <gateway>        → Is my local network OK?
3. ping 8.8.8.8          → Do I have internet connectivity?
4. ping google.com       → Is DNS working?
5. traceroute <host>     → Where is the path breaking or slow?
6. nc -zv <host> 443     → Is the port reachable?
7. curl -v https://...   → Is the application and TLS working?
```

### Important ports

| Port | Service |
|------|---------|
| 22 | SSH |
| 53 | DNS |
| 80 | HTTP |
| 443 | HTTPS |
| 3306 | MySQL |
| 5432 | PostgreSQL |
| 3389 | RDP |

---

## 16. Mapping to AWS

Every concept above has a direct cloud equivalent:

| Networking concept | AWS service / feature |
|--------------------|-----------------------|
| Private network with CIDR | **VPC** |
| Subnetting | **Public / Private Subnets** across Availability Zones |
| Router and routing rules | **Route Tables** |
| Gateway to the internet | **Internet Gateway (IGW)** |
| NAT | **NAT Gateway** |
| Firewall (stateful) | **Security Groups** |
| Firewall (stateless, subnet level) | **Network ACLs** |
| DNS | **Route 53** |
| TLS certificates | **ACM** |
| Load balancing (L4 / L7) | **NLB / ALB** |
| Content delivery, lower latency | **CloudFront** |
| Dedicated private link to on-premises | **Direct Connect** |
| Packet visibility for debugging | **VPC Flow Logs** |

**Why it matters:** Most "my app is not reachable" problems in AWS come down to one of these: wrong route table, missing Internet Gateway, Security Group blocking the port, or a DNS record issue.

---

## 17. Topics to Explore Next

- DHCP (how devices get IP addresses automatically)
- NAT in depth
- MAC address and ARP
- TTL (Time To Live)
- Firewalls and Security Groups vs NACLs
- Load balancers (L4 vs L7)
- VPN and VPC Peering
- IPv6 in AWS

---

## 18. Resources

- 🌊 [Submarine Cable Map](https://www.submarinecablemap.com)
- 📖 [AWS VPC Documentation](https://docs.aws.amazon.com/vpc/)
- 📖 [Cloudflare Learning Center: Networking](https://www.cloudflare.com/learning/)

---

## 🙋 About This Repo

I am documenting my **DevOps Zero to Hero** journey day by day. If you find a mistake or have a better explanation, feel free to open an issue or a pull request. Let's learn in public. 🚀

**Connect with me on LinkedIn:** `https://www.linkedin.com/in/gulshan-techy/`

⭐ If this helped you, consider starring the repo!

#DevOps #Networking #AWS #Linux #LearningInPublic
