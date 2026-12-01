# AWS WordPress Lab

WordPress hosted on Amazon EC2 with an Amazon RDS for MySQL database, inside a custom VPC. This package contains deployment notes and reusable configuration examples. It does not contain AWS credentials, the RDS password, or a copy of the live RDS database.

## Current deployment

- AWS Region: `ap-southeast-2` (Sydney)
- EC2 instance: `wp-lab-wordpress` (`i-00f4c38b34da1ec18`), public IPv4 `3.24.242.157`
- RDS instance: `wp-lab-mysql`, class `db.t4g.micro`, MySQL; private access
- Database name: `wordpress`
- Web security group: HTTP/80 and SSH/22 restricted to the deployment operator's public IPv4 `/32` at last configuration. If that IP changes, update those rules.
- S3: a private bucket was created with Block Public Access enabled. The WordPress-to-S3 asset export/sync integration is not configured in this deployment.

At the last verification, Apache and PHP-FPM were running, WordPress connected to RDS, and the public HTTP URL reached the WordPress installer. The installer still needs the site title, WordPress administrator username, password, and email before the site is fully initialized. The WordPress administrator credential is distinct from the database credential.

## Architecture

```mermaid
flowchart LR
  Browser -->|HTTP :80; source IP allowlisted| IGW[Internet Gateway]
  IGW --> EC2[Public EC2: Apache + PHP-FPM + WordPress]
  EC2 -->|MySQL :3306; source is EC2 security group| RDS[Private RDS MySQL]
  EC2 -. optional static asset sync, not configured .-> S3[Private S3 bucket]
  EC2 -->|HTML response| Browser
```

The EC2 web server handles browser requests and runs WordPress PHP. WordPress stores posts, users, and settings in RDS. The database is not exposed as a public web endpoint; the RDS security group permits MySQL from the EC2 security group. S3 is storage for objects, not the WordPress database or web runtime.

## Files

- `deploy/bootstrap-al2023.sh` — repeatable Amazon Linux 2023 setup script; omits installing `curl` because AL2023 may already provide the conflicting `curl-minimal` package.
- `deploy/write-wp-config.py` — writes a WordPress config using the RDS secret JSON and a separately supplied RDS endpoint.
- `database/create-database.sql` — creates the `wordpress` database. WordPress creates its own tables during installation.
- `iam/ec2-secret-read-policy.json` — example least-scope secret-read policy. Replace the ARN placeholder before attaching it.
- `s3/README.md` — current S3 status and next integration steps.
- `architecture.mmd` — Mermaid architecture diagram.
- `DEPLOYMENT.md` — setup and operating instructions.

## Quick start

1. Sign in to AWS and open EC2 in `ap-southeast-2`.
2. Open `http://3.24.242.157` from the allowed public IP and finish the WordPress installer. Choose a unique administrator username and a new, strong password; do not reuse an AWS password.
3. Sign in at `http://3.24.242.157/wp-admin` to manage pages, themes, plugins, and posts.

This deployment uses HTTP only. Do not use it for sensitive or production content until HTTPS, DNS, backups, and a production security review are in place.

## Cost note

EC2, RDS, storage, Secrets Manager, and data transfer can incur charges. AWS credits apply to eligible bills until exhausted or expired; they are not an automatic spending cap. Set a budget alert and check Billing and Cost Management regularly. Budget alerts may be delayed relative to usage.

