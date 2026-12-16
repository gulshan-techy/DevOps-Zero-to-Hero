# 🏗️ Day 5: System Design for Cloud & DevOps

> Part of my **DevOps Zero to Hero** journey with [TrainWithShubham](https://www.youtube.com/@TrainWithShubham). I am documenting what I learn, including the mistakes I made and how I fixed them.

**Background:** Cloud (AWS) and Linux
**Case study:** **Devboard**, a task-tracking application with AI features, designed end to end.
**Goal of this day:** Understand how the pieces of a real system connect and communicate, and where a Cloud/DevOps engineer fits into the design.

---

## 💡 The Big Idea

> Many people think System Design is only a developer's job. In reality, **Cloud and DevOps engineers are deeply involved in it**. Developers decide *what* the application does. We decide *where and how* it runs, scales, recovers, stays secure and stays observable.

A system that works on one laptop is not a system design. A good design answers:

- What happens if one server dies?
- What happens if traffic becomes 10x?
- How do we deploy without downtime?
- How do we know something is broken before users do?

---

## 📑 Table of Contents

1. [The Devboard Architecture (Overview)](#1-the-devboard-architecture-overview)
2. [Request Flow: Edge and Gateway](#2-request-flow-edge-and-gateway)
3. [Networking: VPC, Subnets, Firewalls](#3-networking-vpc-subnets-firewalls)
4. [Application Layer: Microservices and 3-Tier](#4-application-layer-microservices-and-3-tier)
5. [Async Communication: Queues and Events](#5-async-communication-queues-and-events)
6. [Caching with Redis](#6-caching-with-redis)
7. [Data Tier: SQL, NoSQL, Replication, Sharding](#7-data-tier-sql-nosql-replication-sharding)
8. [Containers and Kubernetes](#8-containers-and-kubernetes)
9. [Scaling: Auto-Scaling, HPA, VPA](#9-scaling-auto-scaling-hpa-vpa)
10. [Reliability: HA, Disaster Recovery, Backups](#10-reliability-ha-disaster-recovery-backups)
11. [Infrastructure as Code and CI/CD](#11-infrastructure-as-code-and-cicd)
12. [Deployment Strategies](#12-deployment-strategies)
13. [Security: Server, IAM, Secrets](#13-security-server-iam-secrets)
14. [Observability: Metrics, Logs, Tracing](#14-observability-metrics-logs-tracing)
15. [My Struggle: The Single Point of Failure](#15-my-struggle-the-single-point-of-failure)
16. [How to Approach a System Design](#16-how-to-approach-a-system-design)
17. [Mapping to AWS](#17-mapping-to-aws)
18. [Extra Concepts Worth Knowing](#18-extra-concepts-worth-knowing)
19. [Interview Questions](#19-interview-questions)
20. [Resources](#20-resources)

---

## 1. The Devboard Architecture (Overview)

![Devboard architecture](images/devboard-architecture.png)

> 📌 Add the architecture diagram to an `images/` folder next to this README.

Layers at a glance (top to bottom):

| Layer | Components |
|-------|-----------|
| **Client / Edge** | User, DNS, CDN |
| **Gateway layer** | Load balancer, API gateway (rate limiting) |
| **Application layer** | React (presentation), Go (logic), Python (AI), Java (background worker), message queue |
| **Data tier** | Redis, SQL database, NoSQL database |
| **Observability** | Prometheus, Grafana, ELK stack, distributed tracing |
| **Platform and delivery** | Docker, Kubernetes, Terraform, CI/CD, Security |

### Architecture diagram (Mermaid)

```mermaid
flowchart TD
    U["👤 User (Browser / App)"] --> DNS["DNS"]
    U --> CDN["CDN (static assets)"]
    U --> LB["⚖️ Load Balancer"]

    subgraph GW["Gateway layer"]
        LB --> APIGW["API Gateway<br/>(auth, rate limiting)"]
    end

    subgraph APP["Application layer (Kubernetes pods)"]
        FE["React app<br/>(Presentation tier)"]
        GO["Go service<br/>(Logic tier)"]
        PY["Python service<br/>(AI model integration)"]
        Q[["Message queue<br/>(Kafka / RabbitMQ)"]]
        JV["Java worker<br/>(Notifications, jobs)"]
        FE --> GO
        GO --> PY
        GO --> Q
        Q --> JV
    end

    APIGW --> FE
    APIGW --> GO

    subgraph DATA["Data tier"]
        R[("Redis cache")]
        SQL[("SQL database")]
        NOSQL[("NoSQL database")]
    end

    GO --> R
    GO --> SQL
    GO --> NOSQL

    subgraph OBS["Observability"]
        P["Prometheus"] --> G["Grafana"]
        ELK["ELK stack (logs)"]
        TR["Distributed tracing"]
    end

    APP -.metrics, logs, traces.-> OBS
```

### What Devboard does

A team uses Devboard to create and track tasks. The AI service helps with things like task suggestions and summaries, and the background worker sends notifications (for example, when a task is assigned or a deadline is near).

---

## 2. Request Flow: Edge and Gateway

### Client instance
The client is a browser or mobile app. It should do as little work as possible and talk to the backend only through APIs.

### DNS and routing
DNS turns `devboard.example.com` into an IP address. Smarter DNS (like **Route 53**) can also do **routing policies**:

| Policy | Use |
|--------|-----|
| Simple | One resource |
| Weighted | Send 10% of traffic to a new version |
| Latency-based | Send users to the nearest region |
| Failover | Switch to a backup if the primary is unhealthy |

### CDN (Content Delivery Network)
A CDN caches **static content** (images, CSS, JS) on **edge locations** near users.
- Lower latency for users
- Less load on the origin servers
- Some protection against traffic spikes and DDoS

### Load balancer
Distributes incoming traffic across multiple healthy instances.

| Type | Layer | Good for |
|------|-------|----------|
| **L4** (Network LB) | Transport (TCP/UDP) | Very high performance, simple routing |
| **L7** (Application LB) | Application (HTTP/HTTPS) | Path-based and host-based routing, TLS termination |

Common algorithms: round robin, least connections, IP hash. The load balancer also runs **health checks** and stops sending traffic to unhealthy targets.

### API gateway and rate limiting
The single entry point for API calls. Typical responsibilities:
- Authentication and authorization
- **Rate limiting** (for example, 100 requests per minute per user) to protect the backend from abuse and accidental overload
- Request routing, request/response transformation
- Caching and logging

### Gateway layer: why it matters
It keeps the internal services private. Users never talk directly to the Go or Python service.

---

## 3. Networking: VPC, Subnets, Firewalls

(Builds on Day 4: CIDR and subnetting.)

```
VPC 10.0.0.0/16
├── Public subnets  (AZ-a, AZ-b)   → Load balancer, NAT gateway
├── Private subnets (AZ-a, AZ-b)   → App servers / Kubernetes nodes
└── Isolated subnets (AZ-a, AZ-b)  → Databases (no internet route)
```

| Concept | Purpose |
|---------|---------|
| **VPC** | Your private, isolated network in the cloud |
| **Public subnet** | Has a route to an Internet Gateway |
| **Private subnet** | No direct inbound internet; outbound through a NAT gateway |
| **Security Group** | Stateful firewall at instance level |
| **Network ACL** | Stateless firewall at subnet level |
| **Multi-AZ design** | Spread across Availability Zones for resilience |

**Best practice:** only the load balancer is public. Application servers and databases live in private subnets.

---

## 4. Application Layer: Microservices and 3-Tier

### 3-Tier architecture

| Tier | Responsibility | Devboard |
|------|---------------|----------|
| **Presentation** | UI | React |
| **Logic (Application)** | Business rules, APIs | Go |
| **Data** | Storage | SQL, NoSQL, Redis |

Each tier can be **developed, deployed and scaled independently**.

### Microservices
Instead of one large application (monolith), the system is split into small services that each do one job and talk through APIs or events.

| | Monolith | Microservices |
|---|---------|---------------|
| Deployment | One unit | Independent per service |
| Scaling | Scale everything together | Scale only the busy service |
| Tech choice | One stack | Best tool per service |
| Failure impact | Can take down everything | Can be contained |
| Complexity | Simple to start | Needs strong DevOps, monitoring and networking |

> ⚠️ Microservices are not automatically better. They trade code complexity for **operational complexity**, which is exactly why DevOps skills matter.

### Why different languages in Devboard?

| Service | Language | Reason |
|---------|----------|--------|
| Presentation | React | Rich, interactive UI |
| Logic | Go | Fast, lightweight, great concurrency for APIs |
| AI integration | Python | Best ecosystem for ML/AI models and libraries |
| Background worker | Java | Mature ecosystem for long-running jobs and integrations |

### Service-to-service communication
- **Synchronous:** REST or gRPC (caller waits for the response)
- **Asynchronous:** messages through a queue (caller does not wait)

### Service mesh (Istio)
As services grow, a **service mesh** adds a sidecar proxy next to each pod to handle:
- mTLS encryption between services
- Retries, timeouts, circuit breaking
- Traffic splitting (useful for canary releases)
- Service-level metrics and tracing

---

## 5. Async Communication: Queues and Events

### Push notification system
When a task is assigned, the user should be notified, but the API should not wait for the email or push message to be delivered. So:

```
Go service → publishes "task.assigned" event → Queue → Java worker → Push / Email / Slack
```

### Why queues?
- **Decoupling:** services do not need to know about each other
- **Resilience:** if the worker is down, messages wait in the queue
- **Load smoothing:** absorbs traffic spikes
- **Better user experience:** the user gets a fast response

### Kafka vs RabbitMQ

| | Kafka | RabbitMQ |
|---|-------|----------|
| Model | Distributed event log | Traditional message broker |
| Best for | High-throughput streaming, replaying events | Task queues, flexible routing |
| Retention | Messages kept for a set time (replayable) | Usually removed after consumption |

On AWS the managed equivalents are **SQS / SNS** (simple queues and fan-out), **MSK** (managed Kafka) and **Amazon MQ** (managed RabbitMQ).

**Good practice:** use a **Dead Letter Queue (DLQ)** for messages that keep failing, and make consumers **idempotent** (safe to process the same message twice).

---

## 6. Caching with Redis

Reading from memory is far faster than reading from a database.

### Cache-aside pattern

```
1. App checks Redis for the data
2. Hit  → return it immediately
3. Miss → read from the database, store in Redis with a TTL, return it
```

### Things to remember
- Always set a **TTL (expiry)**
- Plan **cache invalidation** (the hardest part): update or delete the cache when data changes
- Good for: sessions, frequently read data, rate-limit counters, leaderboards
- Do not treat the cache as the only copy of important data

---

## 7. Data Tier: SQL, NoSQL, Replication, Sharding

### SQL vs NoSQL

| | SQL (PostgreSQL, MySQL) | NoSQL (MongoDB, DynamoDB) |
|---|------------------------|---------------------------|
| Structure | Tables with fixed schema | Flexible (document, key-value, etc.) |
| Relationships | Strong (joins) | Usually denormalized |
| Transactions | Strong ACID support | Varies by database |
| Scaling | Vertical first; read replicas | Designed for horizontal scale |
| Devboard use | Users, projects, tasks | Activity logs, AI outputs, flexible data |

> Many real systems use **both**. Choose per data type, not per fashion.

### Replication
Copies data to other servers.
- **Primary / replica:** writes go to the primary, reads can go to replicas
- Improves **read scaling** and **availability**
- Beware of **replication lag**: a replica may be slightly behind

### Sharding
Splits data across multiple databases (for example, by user ID).
- Improves **write scaling** and storage capacity
- Adds complexity: cross-shard queries, rebalancing, choosing a good shard key

```
Replication = same data on many servers   (availability, read scale)
Sharding    = different data on each server (write scale, capacity)
```

---

## 8. Containers and Kubernetes

### Docker (containerization)
Packages the app and all its dependencies into one image, so it runs the same everywhere.

```dockerfile
# Example: minimal Go service image (multi-stage build)
FROM golang:1.22 AS build
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 go build -o app

FROM gcr.io/distroless/static
COPY --from=build /src/app /app
ENTRYPOINT ["/app"]
```

### Kubernetes (container orchestration)
Runs and manages containers across many machines.

| Kubernetes feature | What it gives us |
|--------------------|------------------|
| **Deployment** | Runs N replicas, rolling updates |
| **Service** | Stable internal address and load balancing for pods |
| **Ingress** | HTTP routing into the cluster |
| **Self-healing** | Restarts failed containers, replaces failed pods |
| **ConfigMap / Secret** | Configuration and sensitive data |
| **Namespaces** | Isolation between teams and environments |

Why it is a strong fit for microservices: each service runs as its own Deployment, scales independently and is updated independently.

---

## 9. Scaling: Auto-Scaling, HPA, VPA

### Vertical vs horizontal scaling

| | Vertical (scale up) | Horizontal (scale out) |
|---|--------------------|------------------------|
| How | Bigger machine | More machines |
| Limit | Hardware ceiling, downtime may be needed | Practically very high |
| Resilience | Still one machine | Survives failures |

### Auto-scaling
Capacity follows demand automatically, so you pay less during quiet hours and stay safe during spikes. In AWS, this includes **Auto Scaling Groups** for instances and cluster autoscaling for Kubernetes nodes.

### HPA vs VPA

| | **HPA** (Horizontal Pod Autoscaler) | **VPA** (Vertical Pod Autoscaler) |
|---|------------------------------------|-----------------------------------|
| What changes | **Number of pods** | **CPU/Memory requests** of each pod |
| Triggered by | CPU, memory, custom metrics | Observed resource usage over time |
| Best for | Stateless services with variable traffic | Right-sizing and workloads that cannot scale out easily |

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: go-service
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: go-service
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

> ⚠️ Avoid letting HPA and VPA act on the **same CPU/memory metric** for the same workload. They can fight each other.

---

## 10. Reliability: HA, Disaster Recovery, Backups

### High availability (HA)
Remove every **single point of failure (SPOF)**.
- Multiple instances behind a load balancer
- Spread across **multiple Availability Zones**
- Managed databases with Multi-AZ failover
- Health checks and automatic replacement

### Disaster recovery (DR)

| Term | Meaning |
|------|---------|
| **RTO** (Recovery Time Objective) | How long can we be down? |
| **RPO** (Recovery Point Objective) | How much data can we afford to lose? |

| DR strategy | Cost | Recovery speed |
|-------------|------|----------------|
| Backup and restore | Lowest | Slowest |
| Pilot light | Low | Medium |
| Warm standby | Medium | Fast |
| Multi-site active-active | Highest | Near instant |

### Backup and recovery strategy
- Automate backups (for example, AWS Backup, database snapshots)
- Follow the **3-2-1 rule**: 3 copies, 2 different media, 1 off-site (or cross-region)
- **Test your restores.** A backup that has never been restored is only a hope.

---

## 11. Infrastructure as Code and CI/CD

### Terraform (IaC)
Define infrastructure in code instead of clicking in the console.

```hcl
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = { Name = "devboard-vpc" }
}
```

Benefits: repeatable environments, version control, code review for infrastructure, easy disaster recovery, less configuration drift.

### CI/CD pipeline

```
Code push → Build → Unit tests → Security scan → Docker image → Push to registry
         → Deploy to staging → Integration tests → Deploy to production → Monitor
```

| | Meaning |
|---|---------|
| **CI** | Automatically build and test every change |
| **CD** | Automatically deliver (or deploy) validated changes |

---

## 12. Deployment Strategies

| Strategy | How it works | Pros | Cons |
|----------|--------------|------|------|
| **Rolling** | Replace pods gradually | Simple, no extra capacity | Mixed versions during rollout |
| **Blue-Green** | Run old (blue) and new (green) side by side, then switch traffic | Instant rollback | Needs double capacity |
| **Canary** | Send a small % of traffic to the new version, then increase | Lowest risk, real-user validation | Needs good monitoring and traffic control |

```
Canary:  v1 ████████████████████ 95%
         v2 █                     5%   → watch metrics → 25% → 50% → 100%
```

> The metrics from Prometheus and the traces from your tracing system are what make canary releases safe. This is where Observability and Deployment connect.

---

## 13. Security: Server, IAM, Secrets

### Server and network security
- Keep servers in **private subnets**; expose only the load balancer
- Apply **least-privilege** Security Groups (open only the ports you need)
- Patch OS and images regularly; use minimal base images
- Disable password SSH login; use keys or SSM Session Manager
- Use a **WAF** to filter malicious web traffic
- Encrypt data **in transit** (TLS) and **at rest** (KMS)

### IAM (Identity and Access Management)
- **Least privilege:** give only the permissions that are required
- Use **roles** instead of long-lived access keys
- Enable **MFA** for humans
- Review permissions regularly

### Secrets management
Never hardcode passwords, API keys or tokens in code, Dockerfiles or Git.

| Use | Tool |
|-----|------|
| AWS | Secrets Manager, SSM Parameter Store |
| Multi-cloud / on-prem | HashiCorp Vault |
| Kubernetes | Secrets (preferably backed by an external secret store) |

---

## 14. Observability: Metrics, Logs, Tracing

> **Monitoring tells you that something is wrong. Observability helps you find out why.**

| Pillar | Question it answers | Tool |
|--------|--------------------|------|
| **Metrics** | Is the system healthy? Is it slow? | **Prometheus** (collect), **Grafana** (visualize) |
| **Logs** | What exactly happened? | **ELK stack** (Elasticsearch, Logstash, Kibana) |
| **Traces** | Where did this request spend its time across services? | Jaeger, Zipkin, OpenTelemetry |

### Prometheus + Grafana
Prometheus **scrapes** metrics from services and stores them as time series. Grafana builds dashboards and alerts on top of them.

### Useful signals (the "Golden Signals")
1. **Latency:** how long requests take
2. **Traffic:** how many requests
3. **Errors:** how many fail
4. **Saturation:** how full the resources are

### Distributed tracing
A single user click passes through many services. A **trace ID** follows the request across all of them, so you can see which service caused the slowdown.

### Alerting
Alert on symptoms users feel (error rate, latency), not on every minor metric. Too many alerts lead to ignored alerts.

---

## 15. My Struggle: The Single Point of Failure

> ⚠️ **Replace this section with your own real experience before publishing.**

**My first design:** I put the frontend, backend and database on **one server**.

**The question that exposed it:** *"What if this one server goes down, or traffic suddenly becomes 10x?"*

**What I realized:** my design had a **Single Point of Failure**. One failure would take down everything, and I could not scale any part independently.

**How I fixed the design:**

| Problem | Fix |
|---------|-----|
| One server runs everything | Split into tiers (presentation, logic, data) |
| One instance of each | Multiple replicas behind a load balancer |
| Slow tasks block users | Move them to a queue and a background worker |
| Database overloaded by repeated reads | Add Redis caching |
| Cannot see what is wrong | Add Prometheus, Grafana and centralized logs |
| One AZ failure = outage | Spread across multiple Availability Zones |

**Lesson:** Design for failure first. Features come second.

---

## 16. How to Approach a System Design

A repeatable process for interviews and real projects:

1. **Clarify requirements:** functional (what it does) and non-functional (scale, latency, availability, budget)
2. **Estimate scale:** users, requests per second, data size
3. **Start simple:** draw the basic client → server → database flow
4. **Identify bottlenecks and SPOFs**
5. **Add components for a reason:** cache, queue, load balancer, replicas
6. **Plan data:** which database for which data, replication, backups
7. **Plan operations:** deployment, scaling, monitoring, security
8. **Discuss trade-offs:** every choice has a cost (complexity, money, consistency)

> A good answer is not "the most components". It is **the right components, with reasons**.

---

## 17. Mapping to AWS

| Design component | AWS service |
|------------------|-------------|
| DNS and routing | **Route 53** |
| CDN | **CloudFront** |
| Load balancer | **ALB / NLB** |
| API gateway | **API Gateway** |
| Network | **VPC**, Subnets, Security Groups, NACLs, NAT Gateway |
| Web firewall | **AWS WAF** |
| Containers | **ECR** (registry), **ECS / EKS** |
| Compute (non-container) | **EC2**, Auto Scaling Groups, Lambda |
| SQL database | **RDS / Aurora** (Multi-AZ, read replicas) |
| NoSQL database | **DynamoDB**, DocumentDB |
| Cache | **ElastiCache** (Redis) |
| Queues and events | **SQS, SNS, EventBridge, MSK** |
| Push notifications | **SNS**, Pinpoint |
| IaC | **Terraform**, CloudFormation |
| CI/CD | **CodePipeline / CodeBuild / CodeDeploy**, GitHub Actions |
| Identity | **IAM** |
| Secrets | **Secrets Manager**, SSM Parameter Store |
| Encryption | **KMS**, ACM |
| Backup and DR | **AWS Backup**, snapshots, cross-region replication |
| Metrics and logs | **CloudWatch**, Managed Prometheus, Managed Grafana |
| Log search | **OpenSearch Service** (ELK alternative) |
| Tracing | **X-Ray** |

---

## 18. Extra Concepts Worth Knowing

These were not the main focus of the class, but they come up constantly.

### CAP theorem
In a distributed system with a network **P**artition, you must choose between **C**onsistency and **A**vailability.

### SLI, SLO, SLA

| Term | Meaning | Example |
|------|---------|---------|
| **SLI** | A measured indicator | 99.95% of requests succeeded |
| **SLO** | An internal target | 99.9% success per month |
| **SLA** | A contract with consequences | Refund if below 99.5% |

### Other topics to explore next
- Idempotency and retry with exponential backoff
- Circuit breaker pattern
- Eventual vs strong consistency
- Cost optimization (right-sizing, Spot instances, Savings Plans)
- **AWS Well-Architected Framework**: Operational Excellence, Security, Reliability, Performance Efficiency, Cost Optimization, Sustainability
- Chaos engineering (deliberately breaking things to test resilience)

---

## 19. Interview Questions

1. What is a single point of failure? Give three examples and how you would remove each.
2. Difference between **horizontal and vertical scaling**?
3. **HPA vs VPA**: when do you use each?
4. Why use a **message queue** instead of calling a service directly?
5. **Replication vs sharding**: what is the difference?
6. Explain **cache-aside** and the problem of cache invalidation.
7. **Blue-green vs canary**: trade-offs?
8. What do **RTO and RPO** mean?
9. How would you design Devboard for 1 million users?
10. A user reports the app is slow. How do you find the cause using metrics, logs and traces?

---

## 20. Resources

- 📖 [AWS Well-Architected Framework](https://aws.amazon.com/architecture/well-architected/)
- 📖 [Kubernetes Documentation](https://kubernetes.io/docs/)
- 📖 [Prometheus Documentation](https://prometheus.io/docs/)
- 📖 [Terraform Documentation](https://developer.hashicorp.com/terraform/docs)
- 📚 ByteByteGo (system design learning)
- 🎥 [TrainWithShubham on YouTube](https://www.youtube.com/@TrainWithShubham)

---

## 🙋 About This Repo

I am documenting my **DevOps Zero to Hero** journey day by day. If you find a mistake or have a better explanation, feel free to open an issue or a pull request. Let's learn in public. 🚀

**Connect with me on LinkedIn:** `<add-your-profile-link>`

⭐ If this helped you, consider starring the repo!

#DevOps #SystemDesign #AWS #Kubernetes #LearningInPublic
