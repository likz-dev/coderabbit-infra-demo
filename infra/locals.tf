locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # Derive AZs from aws_region when the variable is unset (cannot reference
  # other variables in a variable default).
  availability_zones = coalesce(var.availability_zones, [
    "${var.aws_region}a",
    "${var.aws_region}b",
    "${var.aws_region}c",
  ])

  # Key by immutable AZ id so reordering availability_zones does not
  # replace existing subnet/NAT resources. Retain idx for name and CIDR lookups.
  az_map = {
    for idx, az in local.availability_zones :
    az => {
      index = idx
      name  = "az${idx + 1}"
    }
  }

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Layer       = "foundation"
  }
}
