###############################################################################
# providers.tf
#
# Configures the AWS provider and declares the AWS region used by this
# Terraform project. The region is sourced from the `var.aws_region` input
# variable so that the configuration remains portable across environments.
###############################################################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.40"
    }
  }
}

provider "aws" {
  region = var.aws_region

  # Default tags are applied to every resource that supports tagging.
  # Centralising them here keeps the resource definitions clean and
  # ensures consistent metadata across the entire deployment.
  default_tags {
    tags = {
      Project     = "aws-ec2-foundation"
      ManagedBy   = "terraform"
      Environment = var.environment
      Owner       = var.owner
    }
  }
}
