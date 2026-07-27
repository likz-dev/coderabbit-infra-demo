locals {
  name_prefix = "${var.project_name}-${var.environment}"

  # Index AZs for consistent naming: az1, az2, az3
  az_map = {
    for idx, az in var.availability_zones :
    idx => {
      az   = az
      name = "az${idx + 1}"
    }
  }

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    Layer       = "foundation"
  }
}
