output "vpc_id" {
  description = "VPC ID."
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs keyed by AZ."
  value       = { for az, subnet in aws_subnet.public : az => subnet.id }
}

output "private_subnet_ids" {
  description = "Private subnet IDs keyed by AZ."
  value       = { for az, subnet in aws_subnet.private : az => subnet.id }
}

output "s3_endpoint_id" {
  description = "S3 gateway endpoint ID."
  value       = aws_vpc_endpoint.s3.id
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs; empty when NAT is disabled."
  value       = { for az, nat in aws_nat_gateway.this : az => nat.id }
}

