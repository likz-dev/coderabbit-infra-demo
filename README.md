# coderabbit-infra-demo

Terraform infrastructure used to showcase [CodeRabbit](https://www.coderabbit.ai/) review capabilities.

## Layout

```text
infra/          # Foundational AWS network baseline
```

## Foundation network

Hand-written VPC across **3 availability zones** with three tiers:

| Layer | Subnets | Internet |
|-------|---------|----------|
| Internet (public) | `10.0.0.0/24`–`10.0.2.0/24` | IGW |
| Private app | `10.0.10.0/24`–`10.0.12.0/24` | Shared NAT egress |
| Private data | `10.0.20.0/24`–`10.0.22.0/24` | None (VPC-local only) |

A single NAT gateway lives in the first public subnet and is shared by all private-app subnets.

## Usage

```bash
cd infra
cp terraform.tfvars.example terraform.tfvars   # edit as needed
terraform init
terraform plan
```

Requires AWS credentials configured for the target account/region.
