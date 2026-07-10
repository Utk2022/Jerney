variable "aws_region" {
  type        = string
  description = "Target AWS Deployment Region location profile"
  default     = "us-east-1"
}

variable "project_name" {
  type        = string
  description = "Target organizational identification code tag"
  default     = "jerney"
}

variable "environment" {
  type        = string
  description = "Deployment lifestyle stage framework zone placement descriptor"
  default     = "production"
}

variable "vpc_cidr" {
  type        = string
  description = "Assigned core VPC root CIDR IP scope matrix allocation assignment"
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "The provided vpc_cidr string value variable must reflect a syntax valid IPv4 block notation."
  }
}
