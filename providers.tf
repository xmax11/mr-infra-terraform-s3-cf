terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"  # Update to latest if needed; check terraform.io
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"  # For bucket_suffix
    }
  }
}

# Default provider (for global resources like IAM; uses us-east-1)
provider "aws" {
  region = "us-east-1"  # Required: Set your preferred default region
}

# Primary region alias (for S3 primary)
provider "aws" {
  region = "us-east-1"
  alias  = "primary"
}

# Secondary region alias (for S3 secondary)
provider "aws" {
  region = "us-west-2"  # Change if preferred
  alias  = "secondary"
}