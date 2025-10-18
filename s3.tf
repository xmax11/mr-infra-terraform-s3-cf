# Primary bucket (us-east-1)
resource "aws_s3_bucket" "primary" {
  provider = aws.primary
  bucket   = "my-multi-region-bucket-primary-${random_string.bucket_suffix.result}"  # Unique name
  tags = {
    Environment = "prod"
  }
}

resource "aws_s3_bucket_versioning" "primary" {
  provider = aws.primary
  bucket   = aws_s3_bucket.primary.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Secondary bucket (us-west-2)
resource "aws_s3_bucket" "secondary" {
  provider = aws.secondary
  bucket   = "my-multi-region-bucket-secondary-${random_string.bucket_suffix.result}"
  tags = {
    Environment = "prod"
  }
}

resource "aws_s3_bucket_versioning" "secondary" {
  provider = aws.secondary
  bucket   = aws_s3_bucket.secondary.id
  versioning_configuration {
    status = "Enabled"
  }
}

# Replication role and policy
resource "aws_iam_role" "replication" {
  name = "s3-cross-region-replication-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "replication" {
  name = "s3-replication-policy"
  role = aws_iam_role.replication.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:ReplicateObject",
          "s3:ReplicateDelete",
          "s3:ReplicateTags",
          "s3:GetObjectVersionTagging"
        ]
        Resource = [
          "${aws_s3_bucket.primary.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:ReplicateTags"
        ]
        Resource = [
          "${aws_s3_bucket.secondary.arn}/*"
        ]
      }
    ]
  })
}

# Replication configuration (bidirectional optional; here primary → secondary)
resource "aws_s3_bucket_replication_configuration" "replication" {
  provider = aws.primary
  bucket   = aws_s3_bucket.primary.id
  role     = aws_iam_role.replication.arn

  rule {
    id       = "primary-to-secondary"
    status   = "Enabled"
    priority = 1

    # V2 Schema: Empty filter replicates all objects (prefix = "")
    filter {
      prefix = ""
    }

    destination {
      bucket        = aws_s3_bucket.secondary.arn
      storage_class = "STANDARD"
    }

    # Delete Markers: Nested block (Disabled = no replication of deletes)
    delete_marker_replication {
      status = "Disabled"
    }
  }

  depends_on = [aws_iam_role_policy.replication]
}

# Unique suffix for bucket names
resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
  upper   = false
}