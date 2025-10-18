output "cloudfront_domain" {
  value = aws_cloudfront_distribution.multi_region.domain_name
}

output "primary_bucket" {
  value = aws_s3_bucket.primary.bucket
}

output "secondary_bucket" {
  value = aws_s3_bucket.secondary.bucket
}