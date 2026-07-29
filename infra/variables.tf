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
  description = "AZ-keyed CIDR blocks for the internet (public) layer. When null, default CIDRs are assigned to availability_zones in order."
  type        = map(string)
  default     = null
  nullable    = true

  validation {
    condition = var.public_subnet_cidrs == null || (
      length(var.public_subnet_cidrs) == 3 &&
      alltrue([for az in keys(var.public_subnet_cidrs) : startswith(az, var.aws_region)]) &&
      (
        var.availability_zones != null
        ? setequal(keys(var.public_subnet_cidrs), var.availability_zones)
        : setequal(keys(var.public_subnet_cidrs), ["${var.aws_region}a", "${var.aws_region}b", "${var.aws_region}c"])
      )
    )
    error_message = "public_subnet_cidrs must be null or a map of exactly 3 AZ keys matching availability_zones (or <region>a/b/c when AZs are unset)."
  }

  validation {
    condition = var.public_subnet_cidrs == null || alltrue([
      for c in values(var.public_subnet_cidrs) : can(cidrhost(c, 0)) && !strcontains(c, ":")
    ])
    error_message = "public_subnet_cidrs must contain valid IPv4 CIDR blocks."
  }

  validation {
    condition = var.public_subnet_cidrs == null || alltrue([
      for c in values(var.public_subnet_cidrs) :
      tonumber(split("/", c)[1]) >= tonumber(split("/", var.vpc_cidr)[1]) &&
      cidrhost(var.vpc_cidr, 0) == cidrhost("${split("/", c)[0]}/${split("/", var.vpc_cidr)[1]}", 0)
    ])
    error_message = "Each public_subnet_cidrs entry must be contained within vpc_cidr."
  }
}

variable "private_app_subnet_cidrs" {
  description = "AZ-keyed CIDR blocks for private layer 1 (app). When null, default CIDRs are assigned to availability_zones in order."
  type        = map(string)
  default     = null
  nullable    = true

  validation {
    condition = var.private_app_subnet_cidrs == null || (
      length(var.private_app_subnet_cidrs) == 3 &&
      alltrue([for az in keys(var.private_app_subnet_cidrs) : startswith(az, var.aws_region)]) &&
      (
        var.availability_zones != null
        ? setequal(keys(var.private_app_subnet_cidrs), var.availability_zones)
        : setequal(keys(var.private_app_subnet_cidrs), ["${var.aws_region}a", "${var.aws_region}b", "${var.aws_region}c"])
      )
    )
    error_message = "private_app_subnet_cidrs must be null or a map of exactly 3 AZ keys matching availability_zones (or <region>a/b/c when AZs are unset)."
  }

  validation {
    condition = var.private_app_subnet_cidrs == null || alltrue([
      for c in values(var.private_app_subnet_cidrs) : can(cidrhost(c, 0)) && !strcontains(c, ":")
    ])
    error_message = "private_app_subnet_cidrs must contain valid IPv4 CIDR blocks."
  }

  validation {
    condition = var.private_app_subnet_cidrs == null || alltrue([
      for c in values(var.private_app_subnet_cidrs) :
      tonumber(split("/", c)[1]) >= tonumber(split("/", var.vpc_cidr)[1]) &&
      cidrhost(var.vpc_cidr, 0) == cidrhost("${split("/", c)[0]}/${split("/", var.vpc_cidr)[1]}", 0)
    ])
    error_message = "Each private_app_subnet_cidrs entry must be contained within vpc_cidr."
  }
}

variable "private_data_subnet_cidrs" {
  description = "AZ-keyed CIDR blocks for private layer 2 (data). When null, default CIDRs are assigned to availability_zones in order."
  type        = map(string)
  default     = null
  nullable    = true

  validation {
    condition = var.private_data_subnet_cidrs == null || (
      length(var.private_data_subnet_cidrs) == 3 &&
      alltrue([for az in keys(var.private_data_subnet_cidrs) : startswith(az, var.aws_region)]) &&
      (
        var.availability_zones != null
        ? setequal(keys(var.private_data_subnet_cidrs), var.availability_zones)
        : setequal(keys(var.private_data_subnet_cidrs), ["${var.aws_region}a", "${var.aws_region}b", "${var.aws_region}c"])
      )
    )
    error_message = "private_data_subnet_cidrs must be null or a map of exactly 3 AZ keys matching availability_zones (or <region>a/b/c when AZs are unset)."
  }

  validation {
    condition = var.private_data_subnet_cidrs == null || alltrue([
      for c in values(var.private_data_subnet_cidrs) : can(cidrhost(c, 0)) && !strcontains(c, ":")
    ])
    error_message = "private_data_subnet_cidrs must contain valid IPv4 CIDR blocks."
  }

  validation {
    condition = var.private_data_subnet_cidrs == null || alltrue([
      for c in values(var.private_data_subnet_cidrs) :
      tonumber(split("/", c)[1]) >= tonumber(split("/", var.vpc_cidr)[1]) &&
      cidrhost(var.vpc_cidr, 0) == cidrhost("${split("/", c)[0]}/${split("/", var.vpc_cidr)[1]}", 0)
    ])
    error_message = "Each private_data_subnet_cidrs entry must be contained within vpc_cidr."
  }

  # Cross-layer overlap check when all three maps are provided explicitly.
  validation {
    condition = var.public_subnet_cidrs == null || var.private_app_subnet_cidrs == null || var.private_data_subnet_cidrs == null || alltrue(flatten([
      for i, a in concat(values(var.public_subnet_cidrs), values(var.private_app_subnet_cidrs), values(var.private_data_subnet_cidrs)) : [
        for j, b in concat(values(var.public_subnet_cidrs), values(var.private_app_subnet_cidrs), values(var.private_data_subnet_cidrs)) :
        i >= j || (
          cidrhost("${split("/", a)[0]}/${min(tonumber(split("/", a)[1]), tonumber(split("/", b)[1]))}", 0) !=
          cidrhost("${split("/", b)[0]}/${min(tonumber(split("/", a)[1]), tonumber(split("/", b)[1]))}", 0)
        )
      ]
    ]))
    error_message = "Subnet CIDR ranges must not overlap across public, private_app, and private_data layers."
  }
}

variable "instance_type" {
  description = "EC2 instance type for the compute layer"
  type        = string
  default     = "t3.micro"
}

variable "allowed_http_cidr" {
  description = "IPv4 CIDR allowed to reach the compute layer over HTTP"
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrhost(var.allowed_http_cidr, 0)) && !strcontains(var.allowed_http_cidr, ":")
    error_message = "allowed_http_cidr must be a valid IPv4 CIDR block."
  }
}

variable "allowed_ssh_cidr" {
  description = "IPv4 CIDR allowed to reach the compute layer over SSH. When null, SSH ingress is disabled."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.allowed_ssh_cidr == null || (can(cidrhost(var.allowed_ssh_cidr, 0)) && !strcontains(var.allowed_ssh_cidr, ":"))
    error_message = "allowed_ssh_cidr must be null or a valid IPv4 CIDR block."
  }
}
