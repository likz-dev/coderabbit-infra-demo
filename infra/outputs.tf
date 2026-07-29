output "vpc_id" {
  description = "ID of the foundational VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the foundational VPC"
  value       = aws_vpc.main.cidr_block
}

output "internet_gateway_id" {
  description = "ID of the internet gateway"
  value       = aws_internet_gateway.main.id
}

output "nat_gateway_id" {
  description = "ID of the shared NAT gateway"
  value       = aws_nat_gateway.main.id
}

output "nat_gateway_public_ip" {
  description = "Elastic IP of the shared NAT gateway"
  value       = aws_eip.nat.public_ip
}

output "public_subnet_ids" {
  description = "Internet-layer (public) subnet IDs by availability zone"
  value       = { for k, s in aws_subnet.public : k => s.id }
}

output "private_app_subnet_ids" {
  description = "Private layer 1 (app) subnet IDs by availability zone"
  value       = { for k, s in aws_subnet.private_app : k => s.id }
}

output "private_data_subnet_ids" {
  description = "Private layer 2 (data) subnet IDs by availability zone"
  value       = { for k, s in aws_subnet.private_data : k => s.id }
}

output "availability_zones" {
  description = "Availability zones used by the foundational network"
  value       = local.availability_zones
}

output "web_instance_id" {
  description = "ID of the public NGINX EC2 instance"
  value       = aws_instance.web.id
}

output "web_instance_public_ip" {
  description = "Public IP of the public NGINX EC2 instance"
  value       = aws_instance.web.public_ip
}
