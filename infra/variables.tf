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
    condition     = can(cidrhost(var.vpc_cidr, 0)) && !strcontains(var.vpc_cidr, ":")
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "Exactly three unique availability zones in aws_region. When null, defaults to <region>a/b/c."
  type        = list(string)
  default     = null
  nullable    = true

  validation {
    condition = var.availability_zones == null || (
      length(var.availability_zones) == 3 &&
      length(distinct(var.availability_zones)) == 3
    )
    error_message = "availability_zones must be null or exactly 3 unique AZ names."
  }

  validation {
    condition = var.availability_zones == null || alltrue([
      for az in var.availability_zones : startswith(az, var.aws_region)
    ])
    error_message = "Each availability_zones entry must belong to the configured aws_region."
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
    condition = alltrue([
      for c in var.public_subnet_cidrs : can(cidrhost(c, 0)) && !strcontains(c, ":")
    ])
    error_message = "public_subnet_cidrs must contain valid IPv4 CIDR blocks."
  }

  validation {
    condition = alltrue([
      for c in var.public_subnet_cidrs :
      tonumber(split("/", c)[1]) >= tonumber(split("/", var.vpc_cidr)[1]) &&
      cidrhost(var.vpc_cidr, 0) == cidrhost("${split("/", c)[0]}/${split("/", var.vpc_cidr)[1]}", 0)
    ])
    error_message = "Each public_subnet_cidrs entry must be contained within vpc_cidr."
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
    condition = alltrue([
      for c in var.private_app_subnet_cidrs : can(cidrhost(c, 0)) && !strcontains(c, ":")
    ])
    error_message = "private_app_subnet_cidrs must contain valid IPv4 CIDR blocks."
  }

  validation {
    condition = alltrue([
      for c in var.private_app_subnet_cidrs :
      tonumber(split("/", c)[1]) >= tonumber(split("/", var.vpc_cidr)[1]) &&
      cidrhost(var.vpc_cidr, 0) == cidrhost("${split("/", c)[0]}/${split("/", var.vpc_cidr)[1]}", 0)
    ])
    error_message = "Each private_app_subnet_cidrs entry must be contained within vpc_cidr."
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
    condition = alltrue([
      for c in var.private_data_subnet_cidrs : can(cidrhost(c, 0)) && !strcontains(c, ":")
    ])
    error_message = "private_data_subnet_cidrs must contain valid IPv4 CIDR blocks."
  }

  validation {
    condition = alltrue([
      for c in var.private_data_subnet_cidrs :
      tonumber(split("/", c)[1]) >= tonumber(split("/", var.vpc_cidr)[1]) &&
      cidrhost(var.vpc_cidr, 0) == cidrhost("${split("/", c)[0]}/${split("/", var.vpc_cidr)[1]}", 0)
    ])
    error_message = "Each private_data_subnet_cidrs entry must be contained within vpc_cidr."
  }

  # Cross-layer overlap check (also covers within-list overlaps).
  validation {
    condition = alltrue(flatten([
      for i, a in concat(var.public_subnet_cidrs, var.private_app_subnet_cidrs, var.private_data_subnet_cidrs) : [
        for j, b in concat(var.public_subnet_cidrs, var.private_app_subnet_cidrs, var.private_data_subnet_cidrs) :
        i >= j || (
          cidrhost("${split("/", a)[0]}/${min(tonumber(split("/", a)[1]), tonumber(split("/", b)[1]))}", 0) !=
          cidrhost("${split("/", b)[0]}/${min(tonumber(split("/", a)[1]), tonumber(split("/", b)[1]))}", 0)
        )
      ]
    ]))
    error_message = "Subnet CIDR ranges must not overlap across public, private_app, and private_data layers."
  }
}
