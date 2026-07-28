variable "project_name" {
  description = "Short name used for resource naming and tagging"
  type        = string
  default     = "coderabbit-demo"
}

variable "environment" {
  description = "Deployment environment label (e.g. dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "aws_region" {
  description = "AWS region for the foundational network"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "Exactly three availability zones used for the VPC layers"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b", "us-east-1c"]

  validation {
    condition     = length(var.availability_zones) == 3
    error_message = "availability_zones must contain exactly 3 AZs."
  }

  validation {
    condition     = length(var.availability_zones) == length(distinct(var.availability_zones))
    error_message = "availability_zones must contain unique values."
  }
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for the internet (public) layer, one per AZ"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 3
    error_message = "public_subnet_cidrs must contain exactly 3 CIDR blocks."
  }

  validation {
    condition     = alltrue([for cidr in var.public_subnet_cidrs : can(cidrhost(cidr, 0))])
    error_message = "All public_subnet_cidrs must be valid IPv4 CIDR blocks."
  }
}

variable "private_app_subnet_cidrs" {
  description = "CIDR blocks for private layer 1 (app), one per AZ — egress via shared NAT"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24"]

  validation {
    condition     = length(var.private_app_subnet_cidrs) == 3
    error_message = "private_app_subnet_cidrs must contain exactly 3 CIDR blocks."
  }

  validation {
    condition     = alltrue([for cidr in var.private_app_subnet_cidrs : can(cidrhost(cidr, 0))])
    error_message = "All private_app_subnet_cidrs must be valid IPv4 CIDR blocks."
  }
}

variable "private_data_subnet_cidrs" {
  description = "CIDR blocks for private layer 2 (data), one per AZ — no internet egress"
  type        = list(string)
  default     = ["10.0.20.0/24", "10.0.21.0/24", "10.0.22.0/24"]

  validation {
    condition     = length(var.private_data_subnet_cidrs) == 3
    error_message = "private_data_subnet_cidrs must contain exactly 3 CIDR blocks."
  }

  validation {
    condition     = alltrue([for cidr in var.private_data_subnet_cidrs : can(cidrhost(cidr, 0))])
    error_message = "All private_data_subnet_cidrs must be valid IPv4 CIDR blocks."
  }
}
