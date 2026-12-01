#!/usr/bin/env bash
set -euo pipefail

# Corrected Amazon Linux 2023 WordPress bootstrap.
# Run as root on an EC2 instance with an instance role that can read the
# specified Secrets Manager secret. RDS must already be reachable on TCP/3306.

AWS_REGION="${AWS_REGION:-ap-southeast-2}"
RDS_SECRET_ARN="${RDS_SECRET_ARN:?Set RDS_SECRET_ARN to the RDS-managed secret ARN}"
DB_HOST="${DB_HOST:?Set DB_HOST to the RDS endpoint DNS name}"
DB_NAME="${DB_NAME:-wordpress}"
WEB_ROOT="${WEB_ROOT:-/var/www/html}"
SECRET_FILE="/root/wp-rds-secret.json"
SALTS_FILE="/root/wp-salts.php"

dnf install -y httpd php php-fpm php-mysqlnd php-gd php-xml php-mbstring \
  php-opcache mariadb105 awscli-2 jq python3 tar

# Amazon Linux 2023 may already have curl-minimal. Do not request the
# conflicting curl package; the installed curl command is provided by it.
systemctl enable --now httpd php-fpm

aws --region "$AWS_REGION" secretsmanager get-secret-value \
  --secret-id "$RDS_SECRET_ARN" \
  --query SecretString --output text > "$SECRET_FILE"
chmod 600 "$SECRET_FILE"

curl -fsSL https://wordpress.org/latest.tar.gz -o /tmp/wordpress.tar.gz
tar -xzf /tmp/wordpress.tar.gz -C /tmp
install -d "$WEB_ROOT"
cp -a /tmp/wordpress/. "$WEB_ROOT/"

curl -fsSL https://api.wordpress.org/secret-key/1.1/salt/ -o "$SALTS_FILE"
chmod 600 "$SALTS_FILE"

python3 "$(dirname "$0")/write-wp-config.py" \
  --secret-file "$SECRET_FILE" \
  --salts-file "$SALTS_FILE" \
  --output "$WEB_ROOT/wp-config.php" \
  --db-name "$DB_NAME" \
  --db-host "$DB_HOST"

chown -R apache:apache "$WEB_ROOT"
chmod 640 "$WEB_ROOT/wp-config.php"
restorecon -RF "$WEB_ROOT" 2>/dev/null || true
systemctl restart php-fpm httpd

# Remove temporary credential and salt copies; wp-config.php is required by
# WordPress and remains readable only by its owner/group.
rm -f "$SECRET_FILE" "$SALTS_FILE" /tmp/wordpress.tar.gz
echo "WordPress files and database configuration are ready. Finish setup in the browser."
