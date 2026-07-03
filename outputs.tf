###############################################################################
# outputs.tf
#
# Surfaces the most useful attributes of the deployed infrastructure so
# operators can quickly SSH in or reference the resource externally.
###############################################################################

output "instance_id" {
  description = "ID of the EC2 instance."
  value       = aws_instance.foundation.id
}

output "instance_arn" {
  description = "ARN of the EC2 instance."
  value       = aws_instance.foundation.arn
}

output "instance_public_ip" {
  description = "Public IPv4 address assigned to the instance."
  value       = aws_instance.foundation.public_ip
}

output "instance_public_dns" {
  description = "Public DNS name assigned to the instance."
  value       = aws_instance.foundation.public_dns
}

output "instance_availability_zone" {
  description = "Availability zone in which the instance was launched."
  value       = aws_instance.foundation.availability_zone
}

output "security_group_id" {
  description = "ID of the security group attached to the instance."
  value       = aws_security_group.ssh.id
}

output "ubuntu_ami_id" {
  description = "Ubuntu AMI that was selected and used by the instance."
  value       = data.aws_ami.ubuntu.id
}

output "default_vpc_id" {
  description = "ID of the default VPC hosting the instance."
  value       = data.aws_vpc.default.id
}
