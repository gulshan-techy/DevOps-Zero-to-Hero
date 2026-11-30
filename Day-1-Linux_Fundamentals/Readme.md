# Day 01: DevOps, Cloud & SRE Introduction + Linux Fundamentals

> Part of my **DevOps Zero to Hero** learning journey with [TrainWithShubham](https://www.youtube.com/@TrainWithShubham), taught by Shubham Londhe.
> My background is in AWS and Linux. This repo documents what I learn, what I practice, and where I get stuck.

![Status](https://img.shields.io/badge/Day-01-blue) ![Topic](https://img.shields.io/badge/Topic-DevOps%20%7C%20SRE%20%7C%20Linux-green) ![Learning](https://img.shields.io/badge/Learning-In%20Public-orange)

---

## Table of Contents

1. [What I Learned Today (Summary)](#what-i-learned-today-summary)
2. [Part 1: Cloud, DevOps and SRE Introduction](#part-1-cloud-devops-and-sre-introduction)
   - [What is DevOps?](#what-is-devops)
   - [DevOps is Not About Tools](#devops-is-not-about-tools)
   - [Problem-First Tool Map](#problem-first-tool-map)
   - [The CALMS Framework](#the-calms-framework)
   - [The DevOps Lifecycle](#the-devops-lifecycle)
   - [Cloud in Short](#cloud-in-short)
   - [What is SRE?](#what-is-sre)
3. [Part 2: Linux Fundamentals](#part-2-linux-fundamentals)
   - [What is Linux?](#what-is-linux)
   - [A Short History](#a-short-history)
   - [Why Linux? Key Benefits](#why-linux-key-benefits)
   - [Why Linux is the Core of DevOps](#why-linux-is-the-core-of-devops)
   - [Linux Architecture: Kernel, Shell, Applications](#linux-architecture-kernel-shell-applications)
   - [Linux Boot Process](#linux-boot-process)
   - [Basic Commands](#basic-commands)
   - [File Permissions Primer](#file-permissions-primer)
4. [Hands-On Practice](#hands-on-practice)
5. [Troubleshooting Notes](#troubleshooting-notes)
6. [Best Practices](#best-practices)
7. [Key Takeaways](#key-takeaways)
8. [Quick Revision Questions](#quick-revision-questions)
9. [Acknowledgements](#acknowledgements)
10. [What's Next](#whats-next)

---

## What I Learned Today (Summary)

| Area | Topic |
|------|-------|
| DevOps | It is about process, culture, mindset and methodology, not about tools |
| Tools | Tools come and go (for example, Jenkins was once the CI/CD default and many teams now use GitHub Actions), but the mindset stays |
| SRE | Reliability treated as an engineering problem, with measurable goals |
| Linux | What it is, why it exists, why it powers most cloud servers |
| Linux internals | Kernel, shell, applications and the boot process |
| Hands-on | Basic Linux commands practiced on a free terminal provided by Utho Cloud |

---

## Part 1: Cloud, DevOps and SRE Introduction

### What is DevOps?

DevOps is a set of **practices, culture and mindset** that brings Development (Dev) and Operations (Ops) teams together so software can be built, tested, released and operated **faster, more safely and more repeatedly**.

Before DevOps, the two teams often worked in silos:

| Without DevOps | With DevOps |
|----------------|-------------|
| Dev writes code and "throws it over the wall" to Ops | Dev and Ops share responsibility for the product |
| Slow, manual releases | Automated build, test and deploy |
| Feedback arrives late, often after a failure in production | Fast feedback loops |
| Blame culture | Shared ownership and learning |

### DevOps is Not About Tools

The biggest lesson of the day: **DevOps is not Docker, Kubernetes, Jenkins, Prometheus or Grafana.** Those are tools that help implement DevOps.

- Tools change over time. A few years ago, CI/CD for many teams meant **Jenkins**. Today, many teams have moved to **GitHub Actions**, although Jenkins still runs in many companies.
- The tool changed, but the **problem stayed the same**: how to get code to production quickly, securely and repeatedly.
- The mindset (collaboration, automation, feedback, continuous improvement) is what remains.

> **Learning rule I now follow:** before adding any tool to my roadmap, I first write down **which problem it solves**.

### Problem-First Tool Map

| Problem | Example tools |
|---------|---------------|
| Source code management | Git, GitHub, GitLab |
| CI/CD (build, test, deploy automation) | Jenkins, GitHub Actions, GitLab CI |
| Packaging and portability | Docker |
| Running containers at scale (orchestration) | Kubernetes |
| Infrastructure as Code | Terraform, CloudFormation |
| Configuration management | Ansible |
| Monitoring and metrics | Prometheus, Grafana |
| Cloud platform | AWS, Azure, GCP |

### The CALMS Framework

A simple way to remember what DevOps is really about:

| Letter | Meaning | Idea |
|--------|---------|------|
| **C** | Culture | Collaboration and shared responsibility |
| **A** | Automation | Automate repetitive work (build, test, deploy, infrastructure) |
| **L** | Lean | Small batches, remove waste, deliver value continuously |
| **M** | Measurement | Measure everything (deployment frequency, failures, recovery time) |
| **S** | Sharing | Share knowledge, tools and feedback across teams |

### The DevOps Lifecycle

```
   Plan -> Code -> Build -> Test -> Release -> Deploy -> Operate -> Monitor
     ^                                                                 |
     +-----------------------------  Feedback  ------------------------+
```

It is a continuous loop. Monitoring feeds back into planning.

### Cloud in Short

- **Cloud computing** means using computing resources (servers, storage, databases, networking) over the internet, on demand, with pay-as-you-go pricing, instead of buying and maintaining your own hardware.
- Common service models: **IaaS** (infrastructure, for example virtual machines), **PaaS** (platform to run applications) and **SaaS** (ready-to-use software).
- Cloud and DevOps fit together: cloud provides on-demand infrastructure, and DevOps practices automate how that infrastructure and the applications on it are managed.

### What is SRE?

**SRE (Site Reliability Engineering)** is an approach, originally popularized by Google, that treats **reliability as a software engineering problem**. It uses measurable goals:

| Term | Meaning |
|------|---------|
| **SLI** (Service Level Indicator) | A measurement of service behavior, for example request success rate or latency |
| **SLO** (Service Level Objective) | The target for an SLI, for example "99.9% of requests succeed" |
| **SLA** (Service Level Agreement) | A formal agreement with customers, often with consequences if missed |
| **Error budget** | The amount of unreliability allowed by the SLO. It balances shipping new features against keeping the service stable |

DevOps and SRE share many goals (automation, measurement, shared ownership). A common way to put it: SRE is one concrete way of implementing DevOps ideas with a strong focus on reliability.

---

## Part 2: Linux Fundamentals

### What is Linux?

- Linux is a free and **open-source operating system family** built around the **Linux kernel**.
- Strictly speaking, "Linux" is the kernel. A complete operating system combines the kernel with system tools, libraries and applications. These complete packages are called **distributions (distros)**, for example Ubuntu, Debian, Red Hat Enterprise Linux, Fedora and Amazon Linux.

### A Short History

| Year | Event |
|------|-------|
| 1969 | Unix is created at Bell Labs |
| 1983 | Richard Stallman starts the GNU project to build a free Unix-like system |
| 1991 | Linus Torvalds releases the first version of the Linux kernel |
| Later | Linux kernel + GNU tools together form a complete free operating system, and distros appear |

**Why did it come about?** Unix systems were proprietary and expensive. Linux offered a free, open and modifiable alternative that anyone could use, study and improve.

### Why Linux? Key Benefits

- **Open source and free:** no license cost, and the source code is available
- **Stable and reliable:** servers can run for long periods without restarts
- **Secure:** strong permission model, fast community-driven fixes
- **Customizable and lightweight:** you can build exactly the system you need
- **Huge community and ecosystem:** documentation and support are easy to find
- **Powerful command line:** easy to automate with scripts

### Why Linux is the Core of DevOps

- Most cloud servers and most production workloads run on Linux.
- Most open-source DevOps tools, such as **Docker** and **Kubernetes**, were originally built with Linux in mind. Containers rely on Linux kernel features (namespaces and cgroups).
- Automation is natural on Linux because everything can be done from the command line and scripted.
- Cloud virtual machines (for example AWS EC2) are very commonly Linux-based, so you need Linux skills to log in, troubleshoot and manage them.

> Note: I have intentionally not quoted an exact percentage for "how many servers run Linux", because the figure varies by source and category (web servers, public cloud, all servers). Add one only with a source.

### Linux Architecture: Kernel, Shell, Applications

```
+-------------------------------------------+
|  Applications  (browser, editor, Docker)  |
+-------------------------------------------+
|  Shell  (bash, zsh)  <- you type commands |
+-------------------------------------------+
|  Kernel  (process, memory, devices, FS)   |
+-------------------------------------------+
|  Hardware  (CPU, RAM, disk, network)      |
+-------------------------------------------+
```

| Layer | Role |
|-------|------|
| **Hardware** | Physical components: CPU, memory, disk, network card |
| **Kernel** | The core. Controls hardware, manages processes, memory, devices and the file system |
| **Shell** | The command interpreter. Takes your commands and passes them to the kernel (for example bash) |
| **Applications** | Programs that run on top, using the shell and kernel services |

### Linux Boot Process

```
BIOS/UEFI  ->  Bootloader (GRUB)  ->  Kernel  ->  systemd  ->  Services / Login
```

| Stage | What happens |
|-------|--------------|
| **1. BIOS/UEFI** | Firmware runs a power-on self-test (POST), checks hardware and finds a bootable device |
| **2. Bootloader (GRUB)** | Loads the kernel (and the initial RAM filesystem) into memory. It can also show a menu to choose a kernel or OS |
| **3. Kernel** | Initializes hardware, mounts the root file system and starts the first process |
| **4. systemd (init)** | The first process (PID 1). Starts system services in the right order and reaches the default target |
| **5. Services / Login** | Network, SSH, logging and other services start, then the login prompt or desktop appears |

Useful commands to explore the boot process on a system:

```bash
uname -r                  # running kernel version
ps -p 1                   # confirm what PID 1 is (usually systemd)
systemctl get-default     # default boot target
systemd-analyze           # how long the boot took
journalctl -b             # logs of the current boot
dmesg | less              # kernel messages
```

If a server does not boot, troubleshooting follows this same sequence.

### Basic Commands

| Command | Purpose | Example |
|---------|---------|---------|
| `pwd` | Show current directory | `pwd` |
| `ls` | List files | `ls`, `ls -l`, `ls -la` |
| `cd` | Change directory | `cd /var/log`, `cd ..`, `cd ~` |
| `mkdir` | Create a directory | `mkdir demo`, `mkdir -p a/b/c` |
| `touch` | Create an empty file | `touch notes.txt` |
| `cat` | Display file content | `cat notes.txt` |
| `echo` | Print text or write to a file | `echo "hello" > notes.txt` |
| `cp` | Copy files or directories | `cp notes.txt backup.txt`, `cp -r dir1 dir2` |
| `mv` | Move or rename | `mv notes.txt docs/`, `mv old.txt new.txt` |
| `rm` | Remove files | `rm notes.txt`, `rm -r demo` |
| `man` | Open the manual page of a command | `man ls` |
| `--help` | Quick help for a command | `ls --help` |
| `whoami` | Show current user | `whoami` |
| `id` | Show user and group IDs | `id` |
| `sudo` | Run a command with administrator privileges | `sudo apt update` |
| `uname -a` | System information | `uname -a` |
| `clear` | Clear the terminal screen | `clear` |

Tip: when stuck, use `man <command>` or `<command> --help`. Note the **double hyphen** in `--help`.

### File Permissions Primer

Running `ls -l` shows permissions:

```
-rw-r--r-- 1 root root 1024 Nov 30 10:00 example.conf
 |||||||||    |    |
 |||||||||    |    +-- group
 |||||||||    +------- owner
 +++++++++------------ permissions
```

| Part | Meaning |
|------|---------|
| First character | `-` file, `d` directory |
| Next 3 characters | Owner permissions |
| Next 3 characters | Group permissions |
| Last 3 characters | Others' permissions |
| `r` / `w` / `x` | read / write / execute |

In the example above, the owner can read and write, while the group and others can only read. A regular user cannot edit this file without elevated privileges.

---

## Hands-On Practice

Practiced on a **free terminal provided by Utho Cloud**.

```bash
# 1. Find out who and where I am
whoami
pwd
uname -a
cat /etc/os-release

# 2. Create a practice workspace
mkdir -p ~/devops-day1/logs
cd ~/devops-day1

# 3. Work with files
touch notes.txt
echo "Day 1: Linux basics" > notes.txt
cat notes.txt
cp notes.txt notes-backup.txt
mv notes-backup.txt logs/

# 4. Inspect details and permissions
ls -la
ls -l logs/

# 5. Clean up (check the path first!)
ls logs/
rm logs/notes-backup.txt

# 6. Look at the boot-related info
uname -r
ps -p 1
systemctl get-default
```

### Screenshots

<!-- Add your own terminal screenshots here, for example:
![Basic commands](./screenshots/day01-basic-commands.png)
![ls -l output](./screenshots/day01-ls-l.png)
-->

---

## Troubleshooting Notes

### Error: `Permission denied`

**Common situation:** trying to edit or create a file in a protected location (for example under `/etc`) as a regular user.

**How to investigate:**

```bash
ls -l /etc/hosts      # check owner, group and permissions
whoami                # check which user you are
id                    # check your groups
```

**What it means:** the file is owned by `root` and your user does not have write permission. In Linux, permissions are part of the security model, not a barrier.

**Fix option:**

```bash
sudo nano /etc/hosts      # only if you really need to edit a system file
```

Do **not** use `sudo` blindly for every error. First understand who owns the file and why access is restricted.

---

## Best Practices

- Do not do your daily work as `root`. Use a regular user and `sudo` only when needed.
- Run `ls` and `pwd` before `rm` to confirm the path.
- Be extremely careful with `rm -r` and `rm -rf`. There is no recycle bin on the command line.
- Use `man` and `--help` before searching elsewhere.
- Practice in a safe environment (a free cloud terminal or a virtual machine), not on a production server.
- Write down the problem each tool solves before learning it.

---

## Key Takeaways

1. DevOps is about **process, culture, mindset and methodology**. Tools are just the means.
2. Tools come and go, but the underlying problems and the mindset remain.
3. SRE treats reliability as an engineering problem with measurable goals (SLI, SLO, error budget).
4. Linux is the foundation of most cloud and DevOps work.
5. Linux has four layers: **Hardware, Kernel, Shell, Applications**.
6. Boot flow: **BIOS/UEFI, GRUB, Kernel, systemd, Services**.
7. Permissions are part of Linux security. Understand them before reaching for `sudo`.

---

## Quick Revision Questions

1. Why is DevOps called a mindset and not a tool?
2. Give one example of a tool that was once dominant and has since been replaced by another in many teams.
3. What do CALMS and SLO stand for?
4. What is the difference between the Linux kernel and a Linux distribution?
5. What is the role of the shell?
6. List the stages of the Linux boot process in order.
7. What does `ls -l` tell you about a file?
8. Why should you avoid using `sudo` blindly?

---

## Acknowledgements

- **Shubham Londhe** and the **TrainWithShubham** team for the DevOps Zero to Hero batch.
- **Utho Cloud** and its founder **Manoj Dhanda** for providing a free terminal for practice.

---

## What's Next

- Day 02: more Linux (file permissions in depth, users and groups, package management, process management)

---

## Connect

- LinkedIn: _add your profile link_
- GitHub: _add your profile link_

If you find this useful, feel free to star the repo and share your feedback.
