###############################################################################
# variables.tf
#
# Centralised input declarations for the AWS EC2 foundation stack.
# Defaults are sensible for a proof-of-concept deployment; tighten them
# (e.g. narrow `ssh_allowed_cidrs`) before going to production.
###############################################################################

variable "aws_region" {
  description = "AWS region in which all resources will be provisioned."
  type        = string
  default     = "ap-south-1"
}

variable "environment" {
  description = "Logical deployment environment (e.g. dev, staging, prod)."
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "environment must be one of: dev, staging, prod."
  }
}

variable "owner" {
  description = "Person or team responsible for the resources."
  type        = string
  default     = "platform-engineering"
}

variable "instance_name" {
  description = "Name tag applied to the EC2 instance for easy identification."
  type        = string
  default     = "aws-ec2-foundation-instance"
}

variable "instance_type" {
  description = "EC2 instance type. Free-tier eligible t2.micro is the default."
  type        = string
  default     = "t2.micro"

  validation {
    condition     = can(regex("^t2\\.", var.instance_type)) || can(regex("^t3\\.", var.instance_type))
    error_message = "For this foundation we currently allow only t2.* or t3.* instance types."
  }
}

variable "ami_name_filter" {
  description = "Name pattern used to discover the latest Ubuntu LTS AMI."
  type        = string
  default     = "ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"
}

variable "ami_owners" {
  description = "AWS account IDs that own the AMI to look up. Canonical's ID is used by default for Ubuntu."
  type        = list(string)
  default     = ["099720109477"] # Canonical
}

variable "key_pair_name" {
  description = "Name of an existing EC2 KeyPair to enable SSH access to the instance. Leave empty to skip attaching a key."
  type        = string
  default     = ""
}

variable "ssh_allowed_cidrs" {
  description = "CIDR blocks permitted to reach the instance on TCP/22. Restrict this in production (e.g. your office IP /32)."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "root_volume_size" {
  description = "Size of the root EBS volume in GiB."
  type        = number
  default     = 20
}

variable "root_volume_type" {
  description = "EBS volume type for the root volume."
  type        = string
  default     = "gp3"
}
