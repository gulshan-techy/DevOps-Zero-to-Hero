# Day 02 (Part 1): Linux Advanced on AWS EC2 - SSH, Users & Groups, File Permissions

> Part of my **DevOps Zero to Hero** learning journey with [TrainWithShubham](https://www.youtube.com/@TrainWithShubham) (instructor: Shubham Londhe).
> Day 2 covers a lot, so I am splitting it. **This is Part 1.** Part 2 will cover the remaining topics.

![Day](https://img.shields.io/badge/Day-02%20Part%201-blue) ![Topic](https://img.shields.io/badge/Topic-EC2%20%7C%20SSH%20%7C%20Users%20%7C%20Permissions-green) ![Learning](https://img.shields.io/badge/Learning-In%20Public-orange)

---

## Table of Contents

1. [Overview](#overview)
2. [Hands-On Setup: Linux VM on AWS EC2](#1-hands-on-setup-linux-vm-on-aws-ec2)
3. [SSH: Secure Shell](#2-ssh-secure-shell)
   - [How an SSH connection is built](#how-an-ssh-connection-is-built)
   - [Asymmetric vs symmetric: where each one is used](#asymmetric-vs-symmetric-where-each-one-is-used)
   - [Password vs key-based authentication](#password-vs-key-based-authentication)
   - [Who holds which key](#who-holds-which-key)
   - [Why key-based authentication is more secure](#why-key-based-authentication-is-more-secure)
   - [Port 22 and the EC2 security group](#port-22-and-the-ec2-security-group)
   - [Commands](#ssh-commands)
   - [SSH hardening checklist](#ssh-hardening-checklist)
4. [Users and Groups](#3-users-and-groups)
   - [Key commands](#key-commands)
   - [The three important files](#the-three-important-files)
   - [UID 0: zero makes you hero](#uid-0-zero-makes-you-hero)
   - [Why avoid root for daily work](#why-avoid-root-for-daily-work)
5. [File and Folder Permissions](#4-file-and-folder-permissions)
   - [Reading `ls -l`](#reading-ls--l)
   - [Alphabetic (symbolic) permissions](#alphabetic-symbolic-permissions)
   - [Numeric (octal) permissions](#numeric-octal-permissions)
   - [Ownership: chown and chgrp](#ownership-chown-and-chgrp)
   - [Permissions on directories](#permissions-on-directories)
   - [umask](#umask)
   - [Special permissions](#special-permissions-bonus)
6. [End-to-End Lab](#5-end-to-end-lab)
7. [Troubleshooting Table](#6-troubleshooting-table)
8. [Cheat Sheet](#7-cheat-sheet)
9. [Key Takeaways](#8-key-takeaways)
10. [Revision Questions](#9-revision-questions)
11. [What's Next (Part 2)](#10-whats-next-part-2)

---

## Overview

| Topic | What I learned |
|-------|----------------|
| AWS EC2 | Launched a Linux VM (instance), the kind of machine used in the real world as an application or database server |
| SSH | How it works, password vs key-based authentication, which side holds which key, why key-based is preferred, port 22 |
| Users and groups | `whoami`, `useradd`, `userdel`, `groupadd`, adding a user to a group, `/etc/passwd`, `/etc/group`, `/etc/shadow` |
| Best practice | Why not to use root for daily tasks |
| Permissions | Alphabetic and numeric permissions for user, group and others |

---

## 1. Hands-On Setup: Linux VM on AWS EC2

**EC2 (Elastic Compute Cloud)** gives you virtual machines (instances) on AWS. In real projects, instances like this run applications, databases and other services.

### Launch steps (high level)

1. Open the EC2 console and choose **Launch instance**.
2. Pick an **AMI** (operating system image), for example Ubuntu or Amazon Linux.
3. Pick an **instance type** (CPU and memory size). Choose a small one for practice.
4. Create or select a **key pair**. AWS keeps the **public key**; you download the **private key** (`.pem` file). **You can download it only once**, so keep it safe.
5. In **Network settings / Security group**, allow **inbound SSH (TCP port 22)**. Prefer restricting the source to **your own IP** instead of "anywhere".
6. Launch the instance and note its **public IP / public DNS**.

### Default login usernames

| AMI | Default user |
|-----|--------------|
| Ubuntu | `ubuntu` |
| Amazon Linux | `ec2-user` |

### Cost and cleanup tips

- **Stop or terminate** the instance when you finish practicing, so you do not get unexpected charges.
- The public IP of an instance usually **changes after stop/start** unless you attach an Elastic IP. Check the current IP before connecting.

---

## 2. SSH: Secure Shell

**SSH** is a protocol for securely logging in to and running commands on a remote machine over an untrusted network. It runs on **TCP port 22** by default.

### How an SSH connection is built

```
Client                                            Server
  |------------- TCP connect (port 22) ------------->|
  |<----------- SSH version exchange --------------->|
  |<----- algorithm negotiation (kex, cipher...) --->|
  |<--- key exchange: both derive the same secret -->|
  |<--- server proves identity (host key signature) -|
  |======= encrypted channel (symmetric keys) =======|
  |---- user authentication (password / key) ------->|
  |<------------- shell session ---------------------|
```

Step by step:

1. **TCP connection** to port 22 and a version exchange.
2. **Negotiation:** client and server agree on algorithms (key exchange, host key type, cipher, integrity check).
3. **Key exchange** (for example Diffie-Hellman style): both sides independently compute the **same shared secret** without ever sending it over the network.
4. **Server authentication:** the server signs the exchange with its **host private key**. The client checks the signature using the server's **host public key**. This is how you know you are talking to the real server and not an impostor.
5. **Session keys** are derived from the shared secret. From here, all traffic is encrypted and integrity-protected with **symmetric** algorithms.
6. **User authentication** (password or public key) happens **inside** this encrypted channel.
7. The shell or command session starts.

### Asymmetric vs symmetric: where each one is used

A common belief is that "SSH uses asymmetric keys to encrypt everything". In reality, SSH **uses both**, for different jobs.

| | Asymmetric (public/private key pair) | Symmetric (one shared session key) |
|---|--------------------------------------|-----------------------------------|
| Used for in SSH | Key exchange, **server (host) authentication**, and **user authentication** when using key-based login | **Encrypting the actual session data** (everything you type and receive) |
| Speed | Slow, computationally heavy | Fast |
| Why this split | Solves the problem of agreeing on a secret over an open network, and proves identity | Efficient for large amounts of continuous data |

> **Timing detail:** the symmetric session key is created during the **key exchange**, which happens **before** user authentication. So your password or key-based login already travels inside an encrypted channel. The accurate statement is: *asymmetric cryptography is used for identity and key agreement, and the bulk data is encrypted with a symmetric session key.*

You can see the negotiated algorithms yourself with verbose mode:

```bash
ssh -v -i mykey.pem ubuntu@<public-ip>      # look for the kex and cipher lines
```

### Password vs key-based authentication

| | Password authentication | Key-based authentication |
|---|-------------------------|--------------------------|
| What proves who you are | A secret you type | Possession of a private key (it proves this with a digital signature) |
| Secret sent to the server | The password itself (inside the encrypted channel) | **The private key never leaves your machine**; only a signature is sent |
| Risk | Weak or reused passwords, brute-force and credential-stuffing attacks | Brute-forcing a modern key is not practical |
| Automation | Awkward | Easy (scripts, CI/CD) |
| Typical use on cloud servers | Usually **disabled** | **Standard** |

### Who holds which key

There are **two different key pairs** in a normal SSH setup:

| Key pair | Private key lives on | Public key lives on | Purpose |
|----------|----------------------|---------------------|---------|
| **User key pair** (your login key) | **Client** (your laptop). The `.pem` file on EC2 | **Server**, in `~/.ssh/authorized_keys` of the user you log in as | Proves **you** are allowed in |
| **Host key pair** (server identity) | **Server** (`/etc/ssh/ssh_host_*_key`) | **Client**, remembered in `~/.ssh/known_hosts` after the first connection | Proves the **server** is genuine |

Rule of thumb: **the public key can be shared freely; the private key must never be shared.**

On EC2: AWS places your **public key** into the instance's `authorized_keys`. You keep the **private key** (`.pem`).

The first time you connect you see a fingerprint prompt ("Are you sure you want to continue connecting?"). Accepting it saves the server's host key in `known_hosts`. If it changes later, SSH warns you, which can indicate a man-in-the-middle attack or a rebuilt server.

### Why key-based authentication is more secure

- **No secret travels to the server.** The private key stays with you. The server only verifies a signature against the public key.
- **Brute force is impractical.** A modern key is far harder to guess than a human-chosen password.
- **Leaked server data is not enough.** Even if someone steals the server's `authorized_keys`, it contains only public keys, which are useless for logging in.
- **Password login can be turned off** completely, removing the most common attack path.
- **Per-user, revocable access.** Remove one public key line to cut one person's access.
- **Optional passphrase** on the private key adds a second layer.
- **Automation friendly** for CI/CD and scripts.

### Port 22 and the EC2 security group

- A **security group** acts as a virtual firewall for the instance.
- To allow SSH, add an **inbound rule: Type SSH, Protocol TCP, Port 22**.
- **Source:**
  - `My IP` is the safe choice for practice.
  - `0.0.0.0/0` (anywhere) exposes SSH to the whole internet. Constant automated login attempts are normal on exposed port 22.
- If the connection **times out**, suspect the security group, the IP or the network. If you see **Permission denied**, the network path is fine and the problem is authentication (key, username or permissions).

### SSH commands

```bash
# Fix key permissions (SSH refuses a private key that others can read)
chmod 400 mykey.pem

# Connect
ssh -i mykey.pem ubuntu@<public-ip-or-dns>
ssh -i mykey.pem ec2-user@<public-ip-or-dns>

# Verbose output for debugging
ssh -v -i mykey.pem ubuntu@<public-ip>

# Generate your own key pair (modern, recommended type)
ssh-keygen -t ed25519 -C "your-comment"
#   creates ~/.ssh/id_ed25519 (private) and ~/.ssh/id_ed25519.pub (public)

# Copy your public key to a server user's authorized_keys
ssh-copy-id -i ~/.ssh/id_ed25519.pub user@<host>

# Copy files over SSH
scp -i mykey.pem file.txt ubuntu@<public-ip>:/home/ubuntu/
```

Important files and permissions on the **server**:

| Path | Recommended permission |
|------|------------------------|
| `~/.ssh/` | `700` |
| `~/.ssh/authorized_keys` | `600` |
| Private key on the **client** | `400` or `600` |

If these are too open, SSH may refuse to use them.

### SSH hardening checklist

- Use key-based authentication and **disable password login** (`PasswordAuthentication no` in `/etc/ssh/sshd_config`).
- **Disable direct root login** (`PermitRootLogin no`).
- Restrict port 22 in the security group to **known IPs**.
- Protect private keys with a **passphrase** and **proper permissions**.
- Use a **separate key per person**, and remove keys of people who leave.
- Reload SSH after config changes (`sudo systemctl reload ssh` or `sshd` depending on the distro). **Keep your current session open** while testing in a second terminal, so a mistake does not lock you out.

---

## 3. Users and Groups

Linux is a multi-user system. Every process and file belongs to a **user** and a **group**, and permissions are decided based on them.

### Key commands

| Task | Command |
|------|---------|
| Current user | `whoami` |
| UID, GID and groups of a user | `id`, `id <user>` |
| Groups of a user | `groups <user>` |
| Create a user | `sudo useradd -m -s /bin/bash devuser` |
| Set a password | `sudo passwd devuser` |
| Delete a user | `sudo userdel devuser` (add `-r` to remove the home directory too) |
| Create a group | `sudo groupadd devteam` |
| Add a user to a group | `sudo usermod -aG devteam devuser` |
| Delete a group | `sudo groupdel devteam` |
| Switch user | `su - devuser` |
| Run as admin | `sudo <command>` |

> **Careful with `-a`:** `usermod -G devteam devuser` **replaces** the user's supplementary groups. Always use **`-aG`** (append) to add a group without removing others.

Notes:

- `useradd` is the low-level command. `-m` creates the home directory and `-s` sets the shell. Ubuntu also has the friendlier interactive `adduser`.
- The admin group is usually `sudo` on Ubuntu and `wheel` on RHEL-family systems. Adding a user to it grants `sudo` access.
- Edit sudo rules with `sudo visudo`, not a normal editor.

### The three important files

#### `/etc/passwd` (user accounts, readable by all)

```
devuser:x:1001:1001:Dev User:/home/devuser:/bin/bash
  1     2   3    4      5          6            7
```

| Field | Meaning |
|-------|---------|
| 1 | Username |
| 2 | Password placeholder (`x` means the hash is stored in `/etc/shadow`) |
| 3 | **UID** (user ID) |
| 4 | **GID** (primary group ID) |
| 5 | Comment / full name |
| 6 | Home directory |
| 7 | Login shell |

#### `/etc/group` (groups)

```
devteam:x:1002:devuser,alice
   1    2   3       4
```

| Field | Meaning |
|-------|---------|
| 1 | Group name |
| 2 | Password placeholder |
| 3 | **GID** |
| 4 | Comma-separated members (supplementary) |

#### `/etc/shadow` (password hashes, restricted)

```
devuser:$6$salt$hash...:19700:0:99999:7:::
   1          2          3   4   5   6
```

| Field | Meaning |
|-------|---------|
| 1 | Username |
| 2 | **Hashed** password. `!` or `*` means locked / no password login |
| 3 | Date of last password change (days since 1970-01-01) |
| 4 | Minimum days between changes |
| 5 | Maximum days the password is valid |
| 6 | Warning days before expiry |
| later | Inactivity period, account expiry date |

`/etc/shadow` is **not world-readable** (only root, and on some distros the `shadow` group). That is the reason passwords moved out of `/etc/passwd`, which every user can read.

```bash
cat /etc/passwd
cat /etc/group
sudo cat /etc/shadow
getent passwd devuser          # look up a user (works with network users too)
```

### UID ranges

| UID | Typical meaning |
|-----|-----------------|
| `0` | **root** (superuser) |
| `1-999` | System / service accounts (exact range can vary by distro) |
| `1000+` | Regular users |

### UID 0: zero makes you hero

The kernel does not care about the **name** `root`. It checks the **numeric UID**. **Any account with UID 0 has full superuser power.**

- Normally only `root` has UID 0.
- If another account were given UID 0, it would have root-level power under a different name. Attackers sometimes abuse this to leave a hidden backdoor account.
- **Audit it regularly:**

```bash
awk -F: '$3 == 0 {print $1}' /etc/passwd     # should print only: root
```

If you see any other name, investigate immediately.

### Why avoid root for daily work

| Reason | Explanation |
|--------|-------------|
| **Limit the damage of mistakes** | A wrong `rm -rf` or a typo as root can wipe or break the system |
| **Least privilege** | Use only the access a task needs. Elevate with `sudo` only for that command |
| **Accountability** | `sudo` logs who ran what. A shared root login hides identities |
| **Reduce attack surface** | A compromised process running as root is full system compromise; as a normal user it is contained |
| **Security hygiene** | Direct root SSH login is usually disabled in good setups |

---

## 4. File and Folder Permissions

### Reading `ls -l`

```
-rwxr-xr--  1  alice  devteam  2048  Nov 30 10:00  deploy.sh
|\_/\_/\_/      |       |
| |  |  |       |       +-- group owner
| |  |  |       +---------- user (owner)
| |  |  +------------------ others
| |  +--------------------- group
| +------------------------ user (owner)
+-------------------------- type: - file, d directory, l symlink
```

Permissions are set for three classes:

| Class | Short | Who |
|-------|-------|-----|
| **User** (owner) | `u` | The file's owner |
| **Group** | `g` | Members of the file's group |
| **Others** | `o` | Everyone else |
| All | `a` | u + g + o |

| Permission | Letter | Value |
|------------|--------|-------|
| Read | `r` | 4 |
| Write | `w` | 2 |
| Execute | `x` | 1 |
| None | `-` | 0 |

### Alphabetic (symbolic) permissions

Format: `chmod <who><operator><permissions> <file>`

- Who: `u`, `g`, `o`, `a`
- Operator: `+` add, `-` remove, `=` set exactly

```bash
chmod u+x script.sh          # give the owner execute
chmod g-w file.txt           # remove write from group
chmod o-rwx secret.txt       # remove all access from others
chmod a+r notes.txt          # everyone can read
chmod u=rwx,g=rx,o=r app.sh  # set each class explicitly
```

### Numeric (octal) permissions

Add the values for each class: `r=4`, `w=2`, `x=1`.

| Digit | Binary-style | Permission |
|-------|--------------|------------|
| 7 | 4+2+1 | `rwx` |
| 6 | 4+2 | `rw-` |
| 5 | 4+1 | `r-x` |
| 4 | 4 | `r--` |
| 3 | 2+1 | `-wx` |
| 2 | 2 | `-w-` |
| 1 | 1 | `--x` |
| 0 | 0 | `---` |

Three digits = **user, group, others**.

| Mode | Symbolic | Common use |
|------|----------|------------|
| `755` | `rwxr-xr-x` | Scripts, programs, directories |
| `644` | `rw-r--r--` | Normal files |
| `600` | `rw-------` | Private files |
| `400` | `r--------` | **SSH private key (`.pem`)** |
| `700` | `rwx------` | Private directory (`~/.ssh`) |
| `777` | `rwxrwxrwx` | **Avoid.** Everyone can read, write and execute |

```bash
chmod 755 deploy.sh
chmod 644 index.html
chmod 400 mykey.pem
chmod -R 755 /path/to/dir     # -R applies recursively; use with care
```

### Ownership: chown and chgrp

```bash
sudo chown devuser file.txt              # change owner
sudo chown devuser:devteam file.txt      # change owner and group
sudo chown -R devuser:devteam /app       # recursive
sudo chgrp devteam file.txt              # change group only
```

Changing permissions or ownership recursively on the wrong path (for example `/`) can break a system. Double-check the path.

### Permissions on directories

They mean something different than for files:

| Permission | On a **file** | On a **directory** |
|------------|---------------|--------------------|
| `r` | Read the content | **List** the names inside (`ls`) |
| `w` | Modify the content | **Create, delete, rename** entries inside |
| `x` | Run it as a program | **Enter** the directory (`cd`) and access items inside |

Example: with `r` but no `x` on a directory you can list names but cannot access the files.

### umask

`umask` decides the **default permissions** of newly created files and directories by removing bits from the base values (**666** for files, **777** for directories).

| umask | New file | New directory |
|-------|----------|---------------|
| `022` | `644` | `755` |
| `002` | `664` | `775` |
| `077` | `600` | `700` |

```bash
umask          # show the current mask
umask 027      # set for the current shell session
```

### Special permissions (bonus)

| Bit | Effect | Example |
|-----|--------|---------|
| **setuid** (`s` in user execute) | Program runs with the **file owner's** privileges | `/usr/bin/passwd` lets normal users update their password in `/etc/shadow` |
| **setgid** | Runs as the file's group; on a directory, new files inherit the directory's group | Shared team directories |
| **sticky bit** (`t`) | In a shared directory, users can delete only **their own** files | `/tmp` shows `drwxrwxrwt` |

```bash
ls -l /usr/bin/passwd      # -rwsr-xr-x  (the "s" is setuid)
ls -ld /tmp                # drwxrwxrwt  (the "t" is the sticky bit)
chmod 2775 /shared         # setgid + rwxrwxr-x
chmod +t /shared           # sticky bit
```

---

## 5. End-to-End Lab

A simple flow that ties everything together (run on your EC2 instance):

```bash
# 1. Connect
chmod 400 mykey.pem
ssh -i mykey.pem ubuntu@<public-ip>

# 2. Check who I am
whoami
id

# 3. Create a group and a user
sudo groupadd devteam
sudo useradd -m -s /bin/bash devuser
sudo passwd devuser
sudo usermod -aG devteam devuser
id devuser

# 4. Inspect the account files
grep devuser /etc/passwd
grep devteam /etc/group
sudo grep devuser /etc/shadow

# 5. Audit UID 0
awk -F: '$3 == 0 {print $1}' /etc/passwd

# 6. Shared directory with group permissions
sudo mkdir /opt/project
sudo chown root:devteam /opt/project
sudo chmod 770 /opt/project
ls -ld /opt/project

# 7. Test access as the new user
sudo su - devuser
touch /opt/project/hello.txt
ls -l /opt/project
exit

# 8. Clean up
sudo userdel -r devuser
sudo groupdel devteam
sudo rmdir /opt/project 2>/dev/null || sudo rm -r /opt/project
```

Optional: give `devuser` its own SSH key login (shows how permissions and SSH connect):

```bash
sudo mkdir -p /home/devuser/.ssh
sudo nano /home/devuser/.ssh/authorized_keys     # paste the PUBLIC key
sudo chmod 700 /home/devuser/.ssh
sudo chmod 600 /home/devuser/.ssh/authorized_keys
sudo chown -R devuser:devuser /home/devuser/.ssh
```

### Screenshots

<!-- Add your own screenshots, for example:
![SSH login](./screenshots/day02-ssh-login.png)
![id and /etc/passwd](./screenshots/day02-users.png)
![chmod and ls -l](./screenshots/day02-permissions.png)
-->

---

## 6. Troubleshooting Table

| Error / symptom | Likely cause | Fix |
|-----------------|--------------|-----|
| `WARNING: UNPROTECTED PRIVATE KEY FILE!` / "Permissions 0644 ... are too open" | The `.pem` file is readable by others | `chmod 400 mykey.pem` |
| `Permission denied (publickey)` | Wrong username (`ubuntu` vs `ec2-user`), wrong key, or wrong key file | Check the AMI's default user and the key pair attached to the instance |
| `Connection timed out` | Security group does not allow your IP on port 22, wrong IP (changed after restart), or network issue | Fix the inbound rule and check the current public IP |
| `Connection refused` | SSH service not running or not listening | Check `sudo systemctl status ssh` (or `sshd`) |
| `REMOTE HOST IDENTIFICATION HAS CHANGED!` | Server host key changed (rebuilt instance, reused IP) or possible MITM | Verify it is expected, then remove the old line: `ssh-keygen -R <host>` |
| `sudo: user is not in the sudoers file` | User is not in `sudo` / `wheel` | Add with `usermod -aG sudo <user>` (Ubuntu) or `wheel` (RHEL-family) |
| Lost other groups after `usermod -G` | Missed `-a` | Use `usermod -aG` |
| `Permission denied` when reading or writing a file | Not owner, not in the group, or missing bit | `ls -l`, `id`, then fix ownership or permissions properly (avoid `777`) |

---

## 7. Cheat Sheet

```bash
# SSH
chmod 400 key.pem && ssh -i key.pem ubuntu@<ip>
ssh-keygen -t ed25519
ssh -v -i key.pem ubuntu@<ip>

# Users and groups
whoami ; id ; groups
sudo useradd -m -s /bin/bash <user> ; sudo passwd <user>
sudo userdel -r <user>
sudo groupadd <group> ; sudo usermod -aG <group> <user>
cat /etc/passwd ; cat /etc/group ; sudo cat /etc/shadow
awk -F: '$3==0 {print $1}' /etc/passwd

# Permissions
ls -l
chmod 755 file ; chmod u+x file
sudo chown user:group file
umask
```

---

## 8. Key Takeaways

1. EC2 instances are the Linux machines used in the real world as servers. SSH (TCP port 22) is the way in.
2. SSH uses **asymmetric** cryptography for key agreement and identity (server and user), and a **symmetric session key** to encrypt the actual data.
3. In key-based login, the **private key stays on the client** and the **public key lives on the server** (`authorized_keys`). The private key is never sent over the network.
4. Key-based authentication is more secure: no secret is sent, brute force is impractical, and password login can be disabled.
5. `/etc/passwd`, `/etc/group` and `/etc/shadow` hold users, groups and password hashes. Shadow is restricted.
6. The kernel identifies root by **UID 0**, not by the name. Audit for extra UID 0 accounts.
7. Do daily work as a normal user and use `sudo` when needed (least privilege and accountability).
8. Permissions work for **user, group and others** using `r=4, w=2, x=1`. Avoid `777`. Use `400` for private keys.

---

## 9. Revision Questions

1. Which key does the server hold, and which key does the client hold, in key-based SSH login?
2. Where is the symmetric session key created, and before or after user authentication?
3. Which parts of SSH use asymmetric cryptography?
4. Why does SSH refuse a private key with permission `644`?
5. What do the seven fields of `/etc/passwd` mean?
6. Why was the password hash moved to `/etc/shadow`?
7. What happens if an account other than root has UID 0? How do you check for this?
8. What is the difference between `usermod -G` and `usermod -aG`?
9. What does `chmod 640 file` mean, in symbolic form?
10. What does `x` mean on a directory?
11. With `umask 022`, what permissions does a newly created file get?

---

## 10. What's Next (Part 2)

Part 2 will cover the remaining Day 2 topics.

## Acknowledgements

- **Shubham Londhe** and **TrainWithShubham** for the DevOps Zero to Hero batch.
