###############################################################################
# main.tf
#
# Core resource definitions for the AWS EC2 foundation:
#   1. Discover the AWS account's default VPC and one of its subnets.
#   2. Resolve the latest Ubuntu 22.04 LTS AMI published by Canonical.
#   3. Provision a security group exposing only TCP/22 for SSH.
#   4. Launch a single t2.micro EC2 instance inside the default subnet.
###############################################################################

# ---------------------------------------------------------------------------
# Data sources
# ---------------------------------------------------------------------------

# The default VPC is automatically created in every AWS region. We re-use it
# instead of building a new one to keep this foundation lean.
data "aws_vpc" "default" {
  default = true
}

data "aws_availability_zones" "available" {
  state = "available"
}

# Pick the first default subnet in the default VPC. The default VPC ships
# with one /20 subnet per AZ; using the first keeps the foundation simple
# while remaining deterministic.
data "aws_subnet" "default" {
  vpc_id            = data.aws_vpc.default.id
  availability_zone = data.aws_availability_zones.available.names[0]
  default_for_az    = true
}

# Resolve the latest Ubuntu 22.04 LTS AMI published by Canonical. This avoids
# hard-coding an AMI ID that would otherwise go stale.
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = var.ami_owners

  filter {
    name   = "name"
    values = [var.ami_name_filter]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# ---------------------------------------------------------------------------
# Security group
# ---------------------------------------------------------------------------

resource "aws_security_group" "ssh" {
  name        = "${var.instance_name}-ssh"
  description = "Allow inbound SSH (TCP/22) from the configured CIDR blocks."
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH from approved CIDRs"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.ssh_allowed_cidrs
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.instance_name}-ssh"
  }
}

# ---------------------------------------------------------------------------
# EC2 instance
# ---------------------------------------------------------------------------

resource "aws_instance" "foundation" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_pair_name != "" ? var.key_pair_name : null
  vpc_security_group_ids = [aws_security_group.ssh.id]
  subnet_id              = data.aws_subnet.default.id

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = var.root_volume_type
    encrypted   = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  monitoring = false # Detailed CloudWatch monitoring stays off to remain within free tier.

  tags = {
    Name = var.instance_name
  }
}
