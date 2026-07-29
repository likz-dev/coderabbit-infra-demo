locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # Key by immutable AZ id so reordering var.availability_zones does not
  # replace existing subnet/NAT resources. Retain idx for name and CIDR lookups.
  az_map = {
    for idx, az in var.availability_zones :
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
