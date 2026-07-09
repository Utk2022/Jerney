terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Enforces centralized team state tracking and state-locking
  backend "s3" {
    bucket         = "jerney-production-tfstate"
    key            = "environments/prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "jerney-production-tflocks"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region

  # Enforces cross-resource enterprise tracking standard automatically
  default_tags {
    tags = {
      Environment = var.environment
      Project     = "Jerney"
      ManagedBy   = "Terraform"
    }
  }
}
