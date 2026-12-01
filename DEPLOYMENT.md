# Deployment and operations

## What is running

The EC2 host runs Amazon Linux 2023, Apache (`httpd`), PHP-FPM, and WordPress. The database is a separate private Amazon RDS for MySQL instance. EC2 retrieves the RDS-managed username/password secret using its instance role. The RDS DNS endpoint is configured separately because the managed secret in this deployment contains credentials but not the endpoint.

## Finish WordPress setup

Open `http://3.24.242.157` from the current allowed public IP. In the installer:

1. Choose a language.
2. Enter a site title and WordPress admin username.
3. Set a unique administrator password and enter an email address.
4. Select **Install WordPress**, then sign in at `/wp-admin`.

Keep this administrator password separate from AWS and RDS credentials.

## Network rules

- EC2 HTTP TCP/80: operator IPv4 `/32` only.
- EC2 SSH TCP/22: operator IPv4 `/32` only. The temporary EC2 Instance Connect prefix-list rule was removed after recovery.
- RDS MySQL TCP/3306: source is the EC2 web security group, not a public CIDR.
- RDS public accessibility: disabled.

If the operator's public IP changes, update both EC2 inbound `/32` rules. Avoid opening HTTP or SSH to `0.0.0.0/0`.

## Rebuilding the instance

The supplied bootstrap script is a corrected reference implementation. It requires an EC2 instance role with permission to read only the RDS secret ARN and access to the internet through the public subnet. Set `AWS_REGION`, `RDS_SECRET_ARN`, and `DB_HOST` before running it as root. The DB must already exist, or create it using `database/create-database.sql` with the RDS master credentials.

The original console user-data script failed on Amazon Linux 2023 because DNF attempted to install `curl` alongside the installed `curl-minimal`. The supplied script omits `curl` from the package list and uses the existing `curl` command. The live instance was repaired manually; its stored original user-data was not replaced.

## Database data and backups

The live MySQL service and its data remain in the AWS RDS instance. This package does not include a database dump. `create-database.sql` creates an empty database only; WordPress writes its tables when the installer is completed. For a backup, create an RDS snapshot or export a logical dump securely, then store it privately. Never commit credentials or production dumps to source control.

## HTTPS and S3 follow-up

This lab currently serves HTTP on the instance IP; no DNS name, TLS certificate, load balancer, or CloudFront distribution is configured. For production use, add a domain, TLS termination, backups, monitoring, and a tested recovery process. The S3 bucket is private and is not currently wired into WordPress. See `s3/README.md` before adding an asset offload or static publishing workflow.
