resource "aws_s3_bucket" "lysz210_host_storage" {
  bucket = "lysz210-host-storage" # Nome univoco
}

resource "aws_s3_bucket_public_access_block" "lysz210_host_storage" {
  bucket                  = aws_s3_bucket.lysz210_host_storage.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
