resource "aws_s3_bucket" "assets" {
  bucket_prefix = "portfolio-arr-"
}

resource "aws_s3_bucket_public_access_block" "assets" {
  bucket = aws_s3_bucket.assets.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "assets" {
  bucket = aws_s3_bucket.assets.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_object" "website" {
  for_each = local.targets

  bucket       = aws_s3_bucket.assets.id
  key          = "${each.key}/index.html"
  source       = "${path.module}/../website/${each.key}/index.html"
  source_hash  = filemd5("${path.module}/../website/${each.key}/index.html")
  content_type = "text/html"

  depends_on = [
    aws_s3_bucket_public_access_block.assets,
    aws_s3_bucket_server_side_encryption_configuration.assets
  ]
}
