output "vpc_id" {
  description = "VPC ids"
  value       = aws_vpc.main.id
  type        = string
}

output "public_subnet_ids" {
  description = "Public Subnet ids"
  type        = list(string)
  value       = [for subnet in aws_subnet.public_subnets : subnet.id]
}

output "private_subnets" {
  description = "Private Subnets per AZ"
  type        = map(string)
  value       = { for subnet in aws_subnet.private_subnets : subnet.availability_zone => subnet.id }
}