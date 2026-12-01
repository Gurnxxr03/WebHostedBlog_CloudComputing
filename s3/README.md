# S3 status

A private S3 bucket was created for this lab with Block Public Access enabled. The current WordPress deployment does not automatically export or serve media through this bucket.

To integrate it later, choose a WordPress media-offload plugin or an explicit upload/sync process, give the EC2 role access only to the target bucket and required object path, and keep the bucket private. If assets need public delivery, use a controlled delivery layer such as CloudFront rather than disabling Block Public Access indiscriminately.

No bucket name or object contents are recorded here because the current bucket has not been connected to the WordPress asset workflow.
