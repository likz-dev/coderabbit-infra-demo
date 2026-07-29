# Internet layer — public subnets with direct IGW access
resource "aws_subnet" "public" {
  for_each = local.az_map

  vpc_id                  = aws_vpc.main.id
  cidr_block              = var.public_subnet_cidrs[each.value.index]
  availability_zone       = each.key
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-public-${each.value.name}"
    Tier = "internet"
  })
}

# Private layer 1 — app subnets with egress via the shared NAT gateway
resource "aws_subnet" "private_app" {
  for_each = local.az_map

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_app_subnet_cidrs[each.value.index]
  availability_zone = each.key

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-app-${each.value.name}"
    Tier = "private-app"
  })
}

# Private layer 2 — data subnets with no internet egress
resource "aws_subnet" "private_data" {
  for_each = local.az_map

  vpc_id            = aws_vpc.main.id
  cidr_block        = var.private_data_subnet_cidrs[each.value.index]
  availability_zone = each.key

  tags = merge(local.common_tags, {
    Name = "${local.name_prefix}-private-data-${each.value.name}"
    Tier = "private-data"
  })
}
