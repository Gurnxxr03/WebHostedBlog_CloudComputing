#!/usr/bin/env python3
"""Create wp-config.php from a Secrets Manager JSON response."""

import argparse
import json
import os
from pathlib import Path
import tempfile


def php_single_quoted(value: str) -> str:
    """Return a PHP single-quoted literal with PHP escaping rules."""
    return "'" + value.replace("\\", "\\\\").replace("'", "\\'") + "'"


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--secret-file", required=True)
    parser.add_argument("--salts-file", required=True)
    parser.add_argument("--output", required=True)
    parser.add_argument("--db-name", default="wordpress")
    parser.add_argument("--db-host", required=True)
    args = parser.parse_args()

    secret = json.loads(Path(args.secret_file).read_text(encoding="utf-8"))
    username = str(secret.get("username", ""))
    password = str(secret.get("password", ""))
    if not username or not password or not args.db_host:
        raise SystemExit("Secret username/password and DB endpoint must be present.")

    salts = Path(args.salts_file).read_text(encoding="utf-8").strip()
    if not salts:
        raise SystemExit("WordPress salts file is empty.")

    lines = [
        "<?php",
        f"define('DB_NAME', {php_single_quoted(args.db_name)});",
        f"define('DB_USER', {php_single_quoted(username)});",
        f"define('DB_PASSWORD', {php_single_quoted(password)});",
        f"define('DB_HOST', {php_single_quoted(args.db_host)});",
        "define('DB_CHARSET', 'utf8mb4');",
        "define('DB_COLLATE', '');",
        salts,
        "$table_prefix = 'wp_';",
        "if (!defined('ABSPATH')) { define('ABSPATH', __DIR__ . '/'); }",
        "require_once ABSPATH . 'wp-settings.php';",
        "",
    ]
    output = Path(args.output)
    output.parent.mkdir(parents=True, exist_ok=True)
    fd, temporary = tempfile.mkstemp(prefix="wp-config-", dir=output.parent, text=True)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            handle.write("\n".join(lines))
        os.chmod(temporary, 0o640)
        os.replace(temporary, output)
    finally:
        if os.path.exists(temporary):
            os.unlink(temporary)


if __name__ == "__main__":
    main()
