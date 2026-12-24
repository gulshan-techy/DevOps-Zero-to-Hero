# Day 08: Docker Fundamentals

> Part of my **DevOps Zero to Hero** journey with [TrainWithShubham](https://www.youtube.com/@TrainWithShubham) (instructor: Shubham Londhe).
> Topics: what Docker is, why and when to use it, the full Docker architecture, and the basic commands, plus a few extra topics I added for completeness.

![Day](https://img.shields.io/badge/Day-08-blue) ![Topic](https://img.shields.io/badge/Topic-Docker-2496ED) ![Learning](https://img.shields.io/badge/Learning-In%20Public-green)

> **About this file:** Docker was not available in the environment where I prepared these notes, so the commands were **not executed there**. They follow standard Docker behavior. Run them on your own machine or EC2 instance, and compare the results with what is described. Where I describe output, I describe it in words rather than pasting made-up terminal text.

---

## Table of Contents

1. [What is Docker?](#1-what-is-docker)
2. [The problem Docker solves](#2-the-problem-docker-solves)
3. [Containers vs virtual machines](#3-containers-vs-virtual-machines)
4. [Why, when and where to use Docker](#4-why-when-and-where-to-use-docker)
5. [Docker architecture](#5-docker-architecture)
6. [What happens when you run `docker run`](#6-what-happens-when-you-run-docker-run)
7. [Images, layers and containers](#7-images-layers-and-containers)
8. [Install Docker](#8-install-docker)
9. [Basic commands with use cases](#9-basic-commands-with-use-cases)
10. [Hands-on lab](#10-hands-on-lab)
11. [Dockerfile basics (extra)](#11-dockerfile-basics-extra)
12. [Data persistence: volumes and bind mounts (extra)](#12-data-persistence-volumes-and-bind-mounts-extra)
13. [Networking basics (extra)](#13-networking-basics-extra)
14. [Cleanup commands](#14-cleanup-commands)
15. [Security best practices](#15-security-best-practices)
16. [Troubleshooting table](#16-troubleshooting-table)
17. [Cheat sheet](#17-cheat-sheet)
18. [Key takeaways](#18-key-takeaways)
19. [Revision questions](#19-revision-questions)
20. [What's next](#20-whats-next)

---

## 1. What is Docker?

**Docker** is an open-source platform for building, shipping and running applications inside **containers**.

A **container** is a lightweight, isolated environment that packages an application **together with everything it needs to run**: code, runtime, libraries, system tools and settings. Because everything is bundled, the container runs the **same way on any machine** that has Docker.

**Short history**

- Containers are built on Linux kernel features: **namespaces** (isolation) and **cgroups** (resource limits). Namespaces were added to the kernel in the early 2000s and cgroups in 2007.
- **LXC (Linux Containers)** packaged these features into a usable tool around 2008.
- Docker was revealed by **Solomon Hykes** at **PyCon in March 2013**. It came out of a platform company called **dotCloud**, which later became **Docker, Inc.** Docker did not invent containers. It made them **easy to use** (simple commands, layered images, shareable registries).

---

## 2. The problem Docker solves

> "It works on my machine!"

Without containers, an application depends on the exact OS, language version and libraries of the machine it runs on. Developer laptop, test server and production server are all slightly different, so things break.

| Without Docker | With Docker |
|----------------|-------------|
| "Install Python 3.x, these 12 libraries, configure this..." for every server | Pull one image and run it |
| Different environments cause surprise failures | The environment travels with the app |
| Two apps need conflicting library versions on one server | Each app runs in its own container |
| Slow, manual server setup | Seconds to start |
| Hard to move between laptop, server and cloud | Same image everywhere |

---

## 3. Containers vs virtual machines

```
Virtual Machines                        Containers
+-----+ +-----+ +-----+                +-----+ +-----+ +-----+
| App | | App | | App |                | App | | App | | App |
|Libs | |Libs | |Libs |                |Libs | |Libs | |Libs |
|Guest| |Guest| |Guest|                +-----+-+-----+-+-----+
| OS  | | OS  | | OS  |                |   Docker Engine     |
+-----+-+-----+-+-----+                +---------------------+
|     Hypervisor      |                |     Host OS         |
+---------------------+                +---------------------+
|     Host hardware   |                |     Host hardware   |
+---------------------+                +---------------------+
```

| | Virtual machine | Container |
|---|-----------------|-----------|
| Isolation | Strong (own full OS and kernel) | Process-level (shares the host's **kernel**) |
| Size | GBs | Usually MBs |
| Startup | Minutes | Seconds or less |
| Overhead | Higher (a whole OS per VM) | Low |
| Density | Fewer per host | Many more per host |
| Best for | Different operating systems, strongest isolation | Packaging and running applications efficiently |

Key point: **containers share the host kernel.** A Linux container needs a Linux kernel. On Mac and Windows, Docker Desktop runs a small Linux VM behind the scenes.

They are not rivals: in the cloud, containers very often run **inside** VMs (for example on EC2 instances).

---

## 4. Why, when and where to use Docker

### Benefits

- **Consistency:** same environment in dev, test and production.
- **Portability:** runs on a laptop, an EC2 instance or any other cloud.
- **Speed:** start in seconds, great for scaling.
- **Efficiency:** many containers on one server.
- **Isolation:** one app's dependencies do not clash with another's.
- **Fits CI/CD:** build once, test the same image, deploy the same image.
- **Version control for environments:** images are versioned with tags.

### Common use cases

- Packaging and deploying **microservices**.
- **CI/CD pipelines** (build and test inside clean containers).
- **Quick local environments** (a database, a web server) without installing them.
- Running the **same app on different clouds** (AWS, Azure, GCP).
- **Orchestration** with Kubernetes (Docker images are what Kubernetes runs).

### When Docker is not the best fit

- Applications that need a **different OS kernel** than the host.
- **Desktop/GUI-heavy** applications.
- Situations needing **the strongest isolation** between untrusted workloads (a VM, or extra hardening, is a better choice).
- **Stateful data** such as databases need extra care (volumes, backups). It is possible, but it must be planned.

---

## 5. Docker architecture

```
+---------------------+            +--------------------------------------------+
|   Docker Client     |  REST API  |              Docker Host                   |
|   (docker CLI)      | ---------> |  +--------------------------------------+  |
|  docker run/build   |  (socket   |  |   Docker Daemon (dockerd)            |  |
|  docker pull/ps ... |  or TCP)   |  |   API, images, networks, volumes     |  |
+---------------------+            |  +------------------+-------------------+  |
                                   |                     | manages              |
                                   |            +--------v--------+             |
                                   |            |   containerd    |             |
                                   |            +--------+--------+             |
                                   |                     | starts               |
                                   |            +--------v--------+             |
                                   |            |      runc       |             |
                                   |            +--------+--------+             |
                                   |   +-----------+  +--v--------+ +---------+ |
                                   |   |  Images   |  | Containers| | Volumes | |
                                   |   +-----------+  +-----------+ | Networks| |
                                   |                                +---------+ |
                                   +----------------------+---------------------+
                                                          | pull / push
                                                  +-------v--------+
                                                  |   Registry     |
                                                  | (Docker Hub,   |
                                                  |  Amazon ECR..) |
                                                  +----------------+
```

### The components

| Component | What it is | Role |
|-----------|------------|------|
| **Docker client** (`docker` CLI) | The command-line tool you type into | Sends your commands to the daemon through the Docker **REST API** |
| **Docker daemon** (`dockerd`) | A background service on the host | Does the real work: exposes the API, builds and manages images, containers, networks and volumes |
| **containerd** | A higher-level container runtime that Docker uses | Manages the full container lifecycle: pulls images, manages storage and networking, and controls `runc` |
| **runc** | The low-level OCI runtime | Actually creates and starts the container by talking to the Linux kernel. It exits once the container is started |
| **Registry** | A storage and distribution service for images | **Docker Hub** (the default public registry), Amazon ECR, GitHub Container Registry, private registries |
| **Image** | A read-only template | Contains the app and its dependencies. Used to create containers |
| **Container** | A running (or stopped) instance of an image | The isolated process that runs your app |
| **Volume** | Storage managed by Docker | Keeps data after a container is removed |
| **Network** | A virtual network | Lets containers talk to each other and the outside |
| **Dockerfile** | A text file of build instructions | Defines how to build an image |

### How the client reaches the daemon

By default, the CLI talks to the daemon through a **Unix socket** (`/var/run/docker.sock`). It can also talk over TCP to a remote daemon. Anyone who can use that socket can control Docker, which effectively means **root access to the host** (more in the security section).

### The Linux features underneath

| Feature | What it does for containers |
|---------|-----------------------------|
| **Namespaces** | Give each container its own isolated view: process IDs (`pid`), network (`net`), file system mounts (`mnt`), hostname (`uts`), IPC, users |
| **cgroups** (control groups) | Limit and account for resources: CPU, memory, I/O |
| **Union / overlay file system** (for example OverlayFS) | Stacks image layers and adds a writable layer on top |

This connects back to Day 1: **containers are just Linux processes with isolation**, which is why Linux knowledge matters so much for Docker.

---

## 6. What happens when you run `docker run`

Example: `docker run -d -p 8080:80 nginx`

1. The **client** sends the request to the **daemon** over the API.
2. The daemon checks whether the **`nginx` image exists locally**.
3. If not, it **pulls** it from the **registry** (Docker Hub by default), layer by layer.
4. The daemon **creates a container** from the image: a writable layer on top, a network interface, a name and an ID.
5. **containerd** and **runc** **start** the container, using namespaces and cgroups for isolation.
6. The container's main process starts as **PID 1 inside the container**.
7. The `-p 8080:80` rule **publishes** port 80 of the container on port 8080 of the host.

**A container lives only as long as its main process.** If that process exits, the container stops. This is the reason a container such as a plain `ubuntu` image exits instantly when started with no command: there is nothing to keep running.

---

## 7. Images, layers and containers

### Image

An **image** is a read-only template made of **layers**. It is identified by `repository:tag`, for example `nginx:alpine`. If you do not give a tag, Docker uses `latest`, which is only a name, not a guarantee of "newest" or "safest". Use **specific tags** in real projects.

### Layers

- Most Dockerfile instructions create a **new layer**.
- Layers are **read-only and shared**. If ten images use the same base layer, it is stored once.
- Layers are **cached**, so rebuilding after a small change is fast.

### Container = image + writable layer

```
+---------------------------+
| Container writable layer  |   <- changes made while running (deleted with the container)
+---------------------------+
| Image layer 3 (read-only) |
| Image layer 2 (read-only) |
| Image layer 1 (read-only) |
+---------------------------+
```

This uses **copy-on-write**: when a container changes a file from a lower layer, the file is copied up into the writable layer first. When the container is removed, **its writable layer is deleted too**. That is why important data belongs in **volumes**.

### Container lifecycle

```
created --start--> running --stop--> exited --rm--> removed
                      |  ^
                   pause unpause
```

| Image | Container |
|-------|-----------|
| Class / blueprint | Object / running instance |
| Read-only | Has a writable layer |
| Many containers can come from one image | Each is separate |

---

## 8. Install Docker

### Ubuntu (what I used in Day 2)

```bash
sudo apt-get update
sudo apt-get install -y docker.io
docker --version
```

`docker.io` is the Docker package **maintained by Ubuntu**. Docker also publishes official packages (`docker-ce`) from its own repository, and Docker's documentation usually recommends that route for the newest features. Either works for learning.

On Ubuntu, the service usually **starts automatically** after installation. To also make sure it starts at boot:

```bash
sudo systemctl enable --now docker
systemctl is-active docker
```

### Amazon Linux 2023 / RHEL family

```bash
sudo dnf install -y docker
sudo systemctl enable --now docker
```

(On RHEL-family systems services are not started automatically, so `enable --now` is needed.)

### Run Docker without `sudo`

```bash
sudo usermod -aG docker $USER
# log out and log in again, then:
docker run hello-world
```

Adding a user to the `docker` group is convenient, but that user can effectively gain **root-level control** of the host. Add only trusted users.

### Verify

```bash
docker --version
docker version          # client and server versions
docker info             # system-wide details: storage driver, containers, images
docker run hello-world  # pulls a tiny image and prints a welcome message
```

If `docker version` shows a **Client** section but an error for **Server**, the daemon is not running or you have no permission to reach it.

---

## 9. Basic commands with use cases

### Images

| Command | What it does | When to use it |
|---------|--------------|----------------|
| `docker pull nginx` | Download an image from a registry | Get an image before running it |
| `docker pull nginx:alpine` | Pull a specific **tag** | Reproducible versions, smaller images |
| `docker images` (or `docker image ls`) | List local images | See what is stored |
| `docker search nginx` | Search Docker Hub | Find an image (check it is official or trusted) |
| `docker rmi nginx` (or `docker image rm`) | Remove an image | Free disk space |
| `docker history nginx` | Show the layers of an image | Understand image size and build steps |
| `docker tag nginx myrepo/nginx:v1` | Give an image another name/tag | Before pushing to a registry |
| `docker login` / `docker push myrepo/nginx:v1` | Authenticate and upload an image | Share an image |
| `docker build -t myapp:1.0 .` | Build an image from a Dockerfile | Package your own app |
| `docker save -o app.tar myapp:1.0` / `docker load -i app.tar` | Export and import an image as a file | Move images without a registry |

### Running containers

| Command | What it does | When to use it |
|---------|--------------|----------------|
| `docker run nginx` | Create and start a container (foreground) | Quick test |
| `docker run -d nginx` | **Detached**: run in the background | Servers and services |
| `docker run -it ubuntu bash` | **Interactive** with a terminal | Explore inside a container |
| `docker run --name web nginx` | Give the container a name | Easier than the random ID |
| `docker run -p 8080:80 nginx` | **Publish a port**: `HOST_PORT:CONTAINER_PORT` | Reach the app from outside |
| `docker run --rm alpine echo hi` | Remove the container when it exits | One-off tasks, no clutter |
| `docker run -e APP_ENV=dev nginx` | Set an environment variable | Configuration |
| `docker run -v mydata:/data nginx` | Mount a **volume** | Keep data after the container is gone |
| `docker run --memory 256m --cpus 0.5 nginx` | Limit resources | Stop one container from starving others |
| `docker run --restart unless-stopped nginx` | Restart policy | Come back after a crash or reboot |

### Managing containers

| Command | What it does | When to use it |
|---------|--------------|----------------|
| `docker ps` | List **running** containers | Check what is up |
| `docker ps -a` | List **all** containers, including stopped | Find stopped or crashed ones |
| `docker stop web` | Graceful stop (SIGTERM, then SIGKILL after a grace period) | Normal shutdown |
| `docker kill web` | Immediate stop (SIGKILL) | Stuck container |
| `docker start web` | Start a stopped container | Reuse it |
| `docker restart web` | Stop then start | After a config change |
| `docker pause web` / `docker unpause web` | Freeze and unfreeze processes | Rarely needed |
| `docker rm web` | Remove a stopped container | Clean up (`-f` forces a running one) |
| `docker rename web web-old` | Rename | Rare |

`docker ps` shows these columns: `CONTAINER ID`, `IMAGE`, `COMMAND`, `CREATED`, `STATUS`, `PORTS`, `NAMES`.

### Inspecting and debugging

| Command | What it does | When to use it |
|---------|--------------|----------------|
| `docker logs web` | Show container output | First step when something fails |
| `docker logs -f --tail 50 web` | Follow logs, last 50 lines | Live debugging |
| `docker exec -it web bash` | Open a shell **inside a running** container | Look around, test (use `sh` if `bash` is missing, e.g. Alpine) |
| `docker exec web ls /usr/share/nginx/html` | Run one command inside | Quick check |
| `docker inspect web` | Full JSON details (IP, mounts, config) | Deep troubleshooting |
| `docker stats` | Live CPU and memory usage | Spot heavy containers |
| `docker top web` | Processes running inside | See what is running |
| `docker cp index.html web:/usr/share/nginx/html/` | Copy files between host and container | Quick file transfer |
| `docker port web` | Show port mappings | Verify `-p` |
| `docker diff web` | Files changed in the writable layer | See what a container modified |
| `docker commit web myimage:v1` | Create an image from a container | Possible, but prefer a **Dockerfile** for repeatability |

`docker run` = `docker pull` (if needed) + `docker create` + `docker start`.

---

## 10. Hands-on lab

This ties back to Day 2, where I installed Nginx directly on the server. This time Nginx runs in a **container**.

```bash
# 1. Check Docker
docker --version
docker run hello-world

# 2. Run Nginx in the background and publish it on port 8080
docker run -d --name web -p 8080:80 nginx
docker ps

# 3. Test it
curl -I http://localhost:8080          # expect HTTP 200 OK

# 4. Inspect
docker logs web                        # see the access log line from the curl
docker exec -it web bash               # look inside, then type: exit
docker stats --no-stream

# 5. Serve your own page without rebuilding anything (bind mount, read-only)
mkdir -p ~/site && echo "<h1>Hello from Docker</h1>" > ~/site/index.html
docker rm -f web
docker run -d --name web -p 8080:80 -v ~/site:/usr/share/nginx/html:ro nginx
curl http://localhost:8080             # your page appears

# 6. Stop and clean up
docker stop web
docker rm web
docker images
```

On an **EC2** instance, to see the page from your browser, open **port 8080** in the instance's security group (and keep SSH limited to your own IP). On Linux the port maps to the **host's** public address.

Also try an interactive container:

```bash
docker run -it --rm ubuntu bash        # a clean Ubuntu shell; exit removes it (--rm)
cat /etc/os-release
exit
```

---

## 11. Dockerfile basics (extra)

A **Dockerfile** is a text file of instructions to build an image.

```dockerfile
FROM nginx:alpine
COPY site/ /usr/share/nginx/html/
EXPOSE 80
```

```bash
docker build -t my-site:1.0 .
docker run -d --name my-site -p 8080:80 my-site:1.0
```

| Instruction | Purpose |
|-------------|---------|
| `FROM` | The base image to start from |
| `WORKDIR` | Set the working directory inside the image |
| `COPY` / `ADD` | Copy files into the image (`COPY` is preferred, `ADD` can also fetch URLs and unpack archives) |
| `RUN` | Run a command **at build time** (install packages, etc.) |
| `ENV` | Set environment variables |
| `ARG` | Build-time variable |
| `EXPOSE` | **Documents** the port the app uses. It does **not** publish it, `-p` does |
| `CMD` | Default command when the container starts (easy to override) |
| `ENTRYPOINT` | The fixed executable of the container (`CMD` then supplies default arguments) |
| `USER` | Run as a non-root user |
| `HEALTHCHECK` | Tell Docker how to test that the app is healthy |

Good habits:

- Put **rarely changing** steps first and **frequently changing** ones (your code) last, so the **build cache** is reused.
- Add a `.dockerignore` file (like `.gitignore`) to keep junk and secrets out of the image.
- Combine related `RUN` steps and clean package caches to keep images small.
- Use small base images (`-slim`, `-alpine`) when suitable.
- **Multi-stage builds** let you compile in one stage and copy only the result into a small final image.

---

## 12. Data persistence: volumes and bind mounts (extra)

Remember: a container's writable layer **disappears with the container**.

| | Volume | Bind mount | tmpfs |
|---|--------|------------|-------|
| Where data lives | Managed by Docker (under Docker's data directory) | Any host path you choose | Memory only |
| Created with | `-v myvol:/path` or `--mount` | `-v /host/path:/path` | `--tmpfs /path` |
| Best for | Databases, app data you want Docker to manage | Development (live code, your own files) | Temporary or sensitive scratch data |
| Survives container removal | **Yes** | Yes (it is a host folder) | No |

```bash
docker volume create appdata
docker volume ls
docker volume inspect appdata
docker run -d --name db -v appdata:/var/lib/data alpine sleep 3600
docker volume rm appdata        # only works when no container uses it
```

---

## 13. Networking basics (extra)

| Network type | Behavior |
|--------------|----------|
| **bridge** (default) | Containers on the host get private IPs and reach each other and the internet through NAT |
| **host** | The container shares the host's network stack (no port mapping needed) |
| **none** | No networking |

- Containers on the **default** bridge talk by IP only.
- On a **user-defined bridge network**, containers can reach each other **by name** (built-in DNS). This is what you want for multi-container apps.

```bash
docker network ls
docker network create mynet
docker run -d --name web --network mynet nginx
docker run -it --rm --network mynet alpine sh    # inside: ping web
docker network inspect mynet
```

**Docker Compose** (a preview of what comes next) describes multi-container apps in one YAML file and starts them with `docker compose up -d`. On Ubuntu with the `docker.io` package, the Compose plugin comes from the separate `docker-compose-v2` package (it appeared in the "suggested packages" list during my Day 2 install).

---

## 14. Cleanup commands

```bash
docker container prune          # remove all stopped containers
docker image prune              # remove dangling (untagged) images
docker system df                # how much space Docker is using
docker system prune             # remove stopped containers, unused networks, dangling images
```

Be careful: `docker system prune -a` removes **all unused images**, and adding `--volumes` also removes **unused volumes (data!)**. Read the confirmation prompt first.

---

## 15. Security best practices

- **Protect the Docker socket.** Access to `/var/run/docker.sock` or membership of the `docker` group is effectively **root** on the host. Never expose the daemon over unprotected TCP.
- Run containers as a **non-root user** (`USER` in the Dockerfile) and avoid `--privileged`.
- Use **trusted, official images** and **pinned tags** (avoid relying on `latest`).
- Prefer **minimal base images** to shrink the attack surface.
- **Scan images** for known vulnerabilities and keep them updated.
- **Never bake secrets** (passwords, API keys, `.pem` files) into images or commit them to Git. Use environment variables, secret managers or orchestrator secrets.
- Set **resource limits** (`--memory`, `--cpus`).
- Publish **only the ports you need**, and in the cloud keep security groups tight.

---

## 16. Troubleshooting table

| Error / symptom | Likely cause | Fix |
|-----------------|--------------|-----|
| `permission denied while trying to connect to the Docker daemon socket` | Your user is not allowed to use the socket | Use `sudo`, or add your user to the `docker` group and log in again |
| `Cannot connect to the Docker daemon. Is the docker daemon running?` | The service is stopped | `sudo systemctl start docker` (and `enable`) |
| `command not found: docker` | Docker not installed or not on PATH | Install it and check `docker --version` |
| Container **exits immediately** | Its main process finished (nothing keeps it running) | Run a long-lived process, use `-it` for shells, check `docker logs` |
| `port is already allocated` / `address already in use` | Another container or service uses that host port | Choose another host port, for example `-p 8081:80` |
| `The container name "/web" is already in use` | A container with that name exists (even stopped) | `docker rm web` (or `docker rm -f web`) |
| Page not reachable from the browser | Port not published, wrong port, or cloud security group closed | Check `docker ps` PORTS column, `-p` mapping and the security group |
| `pull access denied` / `repository does not exist` | Typo in the image name, or a private image | Check the name and tag, run `docker login` |
| `no space left on device` | Images, containers or volumes filled the disk | `docker system df`, then prune carefully |
| `exec: "bash": executable file not found` | Minimal image (for example Alpine) has no bash | Use `sh` |
| Data disappeared after removing a container | It was stored in the writable layer | Use a **volume** or bind mount |
| Changes to code not showing in the container | Image is old or no bind mount | Rebuild the image, or mount your code folder during development |

---

## 17. Cheat sheet

```bash
# Setup
sudo apt-get install -y docker.io          # Ubuntu (or: sudo dnf install -y docker)
sudo systemctl enable --now docker
sudo usermod -aG docker $USER              # then log out and in

# Images
docker pull nginx:alpine
docker images
docker build -t myapp:1.0 .
docker tag myapp:1.0 myrepo/myapp:1.0
docker push myrepo/myapp:1.0
docker rmi nginx

# Containers
docker run -d --name web -p 8080:80 nginx
docker run -it --rm ubuntu bash
docker ps ; docker ps -a
docker stop web ; docker start web ; docker restart web
docker rm web ; docker rm -f web

# Debug
docker logs -f web
docker exec -it web sh
docker inspect web
docker stats

# Data and networks
docker volume create vol1
docker run -v vol1:/data alpine
docker network create mynet

# Cleanup
docker container prune ; docker image prune ; docker system df
```

---

## 18. Key Takeaways

1. **Docker packages an app with everything it needs** into a container that runs the same everywhere. It solves "it works on my machine".
2. **Containers share the host kernel**, so they are lighter and faster than VMs. They are not a replacement for VMs, they work alongside them.
3. **Architecture:** the `docker` **client** talks to the **daemon (`dockerd`)** through the REST API. The daemon uses **containerd** and **runc** to run containers, and pulls images from a **registry** such as Docker Hub.
4. Under the hood, containers are Linux processes isolated with **namespaces** and limited with **cgroups**.
5. An **image** is a read-only, layered template. A **container** is an image plus a writable layer. **That layer disappears with the container**, so keep data in **volumes**.
6. A container lives as long as its **main process**.
7. Core commands: `pull`, `images`, `run` (`-d -it -p --name --rm -e -v`), `ps`, `stop`, `start`, `rm`, `rmi`, `logs`, `exec`, `inspect`, `build`.
8. Treat Docker access as **root access**, never put secrets in images, and use pinned tags.

---

## 19. Revision Questions

1. What problem does Docker solve?
2. What is the difference between a container and a virtual machine?
3. Name the main components of Docker architecture and what each does.
4. What is the role of `containerd` and `runc`?
5. Describe step by step what happens when you run `docker run -d -p 8080:80 nginx`.
6. What is the difference between an image and a container?
7. What are image layers, and why do they make builds faster?
8. Why does a container stop immediately if its command finishes?
9. What does `-p 8080:80` mean?
10. What is the difference between `docker stop` and `docker kill`?
11. What is the difference between a volume and a bind mount?
12. Why is adding a user to the `docker` group a security concern?
13. What is the difference between `CMD` and `ENTRYPOINT`?
14. What does `EXPOSE` do, and what does it not do?

---

## 20. What's Next

- Writing Dockerfiles for real applications, multi-stage builds, Docker Compose for multi-container apps, and pushing images to a registry.
- Later: Kubernetes, which runs and scales containers across many machines.

## Acknowledgements

- **Shubham Londhe** and **TrainWithShubham** for the DevOps Zero to Hero batch.
