# Database files

`create-database.sql` contains the SQL needed to create the empty `wordpress` database. WordPress creates its tables after the installer is submitted.

The deployed RDS database is hosted in AWS and is not exported into this package. At the time this package was prepared, the WordPress installer had not yet been completed, so there was no initialized WordPress site data to include. To capture future live data, use an RDS snapshot or a secure `mysqldump` workflow and keep the resulting dump private; do not commit it to a repository.

The RDS password is intentionally excluded. The EC2 instance retrieves its credential from Secrets Manager when bootstrapped.
