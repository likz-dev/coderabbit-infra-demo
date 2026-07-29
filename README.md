# coderabbit-infra-demo

Terraform infrastructure used to showcase [CodeRabbit](https://www.coderabbit.ai/) review capabilities.

## Layout

```text
infra/          # Foundational AWS network + public NGINX compute
```

## Foundation network

Hand-written VPC across **3 availability zones** with three tiers:

| Layer | Subnets | Internet |
|-------|---------|----------|
| Internet (public) | `10.0.0.0/24`–`10.0.2.0/24` | IGW |
| Private app | `10.0.10.0/24`–`10.0.12.0/24` | Shared NAT egress |
| Private data | `10.0.20.0/24`–`10.0.22.0/24` | None (VPC-local only) |

A single NAT gateway lives in the first public subnet and is shared by all private-app subnets.

## Compute

Public NGINX micro instance in the internet tier (first public subnet):

| Resource | Details |
|----------|---------|
| Instance | AL2023 + NGINX (`dnf`), `t3.micro` by default |
| Placement | First public subnet (`map_public_ip_on_launch`) |
| Ingress | TCP 80 from `allowed_http_cidr`; TCP 22 only when `allowed_ssh_cidr` is set |

## Usage

```bash
cd infra
cp terraform.tfvars.example terraform.tfvars   # edit as needed
terraform init
terraform plan
terraform apply
```

Configurable compute inputs (see `terraform.tfvars.example`): `instance_type`, `allowed_http_cidr`, and optional `allowed_ssh_cidr` (SSH disabled when unset).

Requires AWS credentials configured for the target account/region.
