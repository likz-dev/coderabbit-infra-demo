locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # Derive AZs from aws_region when the variable is unset (cannot reference
  # other variables in a variable default).
  availability_zones = coalesce(var.availability_zones, [
    "${var.aws_region}a",
    "${var.aws_region}b",
    "${var.aws_region}c",
  ])

  # Default CIDRs zipped by list order only when map variables are unset.
  # Explicit AZ-keyed maps keep each AZ's CIDR if availability_zones is reordered.
  public_subnet_cidrs = coalesce(var.public_subnet_cidrs, {
    for idx, az in local.availability_zones :
    az => ["10.0.0.0/24", "10.0.1.0/24", "10.0.2.0/24"][idx]
  })

  private_app_subnet_cidrs = coalesce(var.private_app_subnet_cidrs, {
    for idx, az in local.availability_zones :
    az => ["10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24"][idx]
  })

  private_data_subnet_cidrs = coalesce(var.private_data_subnet_cidrs, {
    for idx, az in local.availability_zones :
    az => ["10.0.20.0/24", "10.0.21.0/24", "10.0.22.0/24"][idx]
  })

  # Key by immutable AZ id so for_each identity and CIDR lookups stay stable
  # when availability_zones is reordered (with explicit CIDR maps). Retain idx
  # only for display names (az1/az2/az3).
  az_map = {
    for idx, az in local.availability_zones :
    az => {
      name              = "az${idx + 1}"
      public_cidr       = local.public_subnet_cidrs[az]
      private_app_cidr  = local.private_app_subnet_cidrs[az]
      private_data_cidr = local.private_data_subnet_cidrs[az]
    }
  }

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Layer       = "foundation"
  }
}
