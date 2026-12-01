-- Run against the RDS MySQL endpoint using an authorized database account.
-- WordPress creates its own tables during the web installer.
CREATE DATABASE IF NOT EXISTS wordpress
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
