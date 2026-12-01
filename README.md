# AWS WordPress Lab — Cloud-Native Multi-Tier Web Architecture

A production-inspired, multi-tier WordPress deployment engineered on **Amazon Web Services (AWS)** in the `ap-southeast-2` (Sydney) region. This project demonstrates end-to-end cloud infrastructure provisioning, network isolation, least-privilege IAM security, automated server bootstrapping, and managed relational database integration inside a custom Virtual Private Cloud (VPC).

> **Security Note:** This repository contains infrastructure documentation, automation scripts, and reusable configuration templates. It intentionally excludes AWS credentials, Secrets Manager values, RDS passwords, and live database dumps.

---

## Project Highlights & Engineering Achievements

- **Multi-Tier Network Isolation:** Decoupled presentation/application tier (EC2) from the data tier (RDS) within a custom VPC, ensuring the database is never exposed to the public internet.
- **Defense-in-Depth Security:** Implemented granular Security Group chaining—restricting HTTP (`80`) and SSH (`22`) ingress on the web tier to the operator's `/32` IPv4 address, while limiting MySQL (`3306`) ingress on the database tier exclusively to the EC2 Security Group.
- **Automated Provisioning & Idempotency:** Built a repeatable Amazon Linux 2023 bootstrap script (`deploy/bootstrap-al2023.sh`) and a Python-based configuration generator (`deploy/write-wp-config.py`) that dynamically injects RDS credentials from AWS Secrets Manager JSON without hardcoding secrets.
- **Least-Privilege IAM Design:** Authored a scoped IAM policy (`iam/ec2-secret-read-policy.json`) granting the EC2 instance read-only access strictly to the target RDS secret.
- **Managed Database & Object Storage Readiness:** Provisioned an Amazon RDS for MySQL (`db.t4g.micro`) instance and a private Amazon S3 bucket with Block Public Access enabled for future static asset offloading.

---

## Current Deployment Summary

| Component | Configuration / Identifier | Details |
| :--- | :--- | :--- |
| **AWS Region** | `ap-southeast-2` | Asia Pacific (Sydney) |
| **Compute (EC2)** | `wp-lab-wordpress` (`i-00f4c38b34da1ec18`) | Amazon Linux 2023, Apache + PHP-FPM, Public IPv4: `3.24.242.157` |
| **Database (RDS)** | `wp-lab-mysql` (`db.t4g.micro`) | Managed MySQL, private subnet access only, DB name: `wordpress` |
| **Web Security Group** | Inbound `HTTP/80`, `SSH/22` | Restricted to deployment operator's public IPv4 `/32` |
| **DB Security Group** | Inbound `MySQL/3306` | Source restricted to the EC2 Web Security Group |
| **Object Storage (S3)** | Private Bucket | Block Public Access enabled (ready for static asset sync) |

### Verification Status
At the last verification checkpoint:
- Apache (`httpd`) and `php-fpm` services were active and healthy on the EC2 instance.
- WordPress successfully established a authenticated connection to the private RDS MySQL instance.
- The public HTTP endpoint (`http://3.24.242.157`) resolved to the WordPress installation wizard, awaiting final site initialization (site title, admin username, password, and email).

---

## System Architecture

```mermaid
flowchart LR
  Browser -->|HTTP :80; source IP allowlisted| IGW[Internet Gateway]
  IGW --> EC2[Public EC2: Apache + PHP-FPM + WordPress]
  EC2 -->|MySQL :3306; source is EC2 security group| RDS[Private RDS MySQL]
  EC2 -. optional static asset sync, not configured .-> S3[Private S3 bucket]
  EC2 -->|HTML response| Browser
```

### Traffic & Data Flow
1. **Ingress:** Client browser requests arrive at the Internet Gateway and are filtered by the EC2 Security Group (`HTTP/80` allowlisted to the operator's IP).
2. **Application Tier:** Apache and PHP-FPM on Amazon Linux 2023 process WordPress PHP requests and dynamically render HTML responses.
3. **Data Tier:** WordPress queries the private Amazon RDS MySQL instance over port `3306`. The RDS instance has no public IP and accepts traffic solely from the EC2 Security Group.
4. **Object Storage (Prepared):** A private S3 bucket with Block Public Access is provisioned for future media offloading and static asset synchronization.

---

## Repository Structure

| File / Directory | Purpose |
| :--- | :--- |
| [`deploy/bootstrap-al2023.sh`](file:///Users/gurnoorsinghbrar/Downloads/wp-lab-project/deploy/bootstrap-al2023.sh) | Repeatable Amazon Linux 2023 setup script (installs Apache, PHP-FPM, MariaDB client, and WordPress; avoids `curl` package conflicts with `curl-minimal`). |
| [`deploy/write-wp-config.py`](file:///Users/gurnoorsinghbrar/Downloads/wp-lab-project/deploy/write-wp-config.py) | Python automation script that generates `wp-config.php` using AWS Secrets Manager JSON and a supplied RDS endpoint. |
| [`database/create-database.sql`](file:///Users/gurnoorsinghbrar/Downloads/wp-lab-project/database/create-database.sql) | SQL initialization script to create the `wordpress` schema prior to WordPress table generation. |
| [`iam/ec2-secret-read-policy.json`](file:///Users/gurnoorsinghbrar/Downloads/wp-lab-project/iam/ec2-secret-read-policy.json) | Least-privilege IAM policy template for reading the RDS secret from AWS Secrets Manager. |
| [`s3/README.md`](file:///Users/gurnoorsinghbrar/Downloads/wp-lab-project/s3/README.md) | Documentation on the private S3 bucket status and future WordPress-to-S3 integration steps. |
| [`architecture.mmd`](file:///Users/gurnoorsinghbrar/Downloads/wp-lab-project/architecture.mmd) | Standalone Mermaid diagram source for the cloud architecture. |
| [`DEPLOYMENT.md`](file:///Users/gurnoorsinghbrar/Downloads/wp-lab-project/DEPLOYMENT.md) | Step-by-step deployment, configuration, and operational runbook. |

---

## Quick Start & Initialization

1. **Access AWS Console:** Sign in to AWS and navigate to the EC2 dashboard in `ap-southeast-2`.
2. **Verify IP Allowlist:** Confirm your current public IPv4 `/32` is permitted in the EC2 Web Security Group for `HTTP/80` (and `SSH/22` if administrative access is needed).
3. **Complete WordPress Setup:** Open `http://3.24.242.157` in your browser to finish the WordPress installer. Use a unique administrator username and a strong, dedicated password (never reuse AWS or database credentials).
4. **Administer Site:** Sign in at `http://3.24.242.157/wp-admin` to manage themes, plugins, pages, and posts.

> **Production Readiness Disclaimer:** This lab environment currently serves traffic over HTTP only. Before using this architecture for production or sensitive workloads, implement HTTPS (via ACM + Application Load Balancer or CloudFront), custom DNS (Route 53), automated RDS/EBS backups, and a formal security review.

---

## Cost & Governance Note

Running EC2, RDS, EBS storage, AWS Secrets Manager, and data transfer incurs ongoing AWS charges. AWS credits apply to eligible bills until exhausted or expired and do not act as an automatic spending cap. Always configure AWS Budgets alerts and monitor Billing and Cost Management regularly.
