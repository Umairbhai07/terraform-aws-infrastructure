# network

VPC with public subnets (internet gateway) and optional private subnets, spread across 1 to 3 availability zones. No NAT gateway, to keep the cost at zero. The default security group is emptied so nothing uses it by accident.

```hcl
module "network" {
  source     = "../../modules/network"
  name       = "app-dev"
  cidr_block = "10.20.0.0/16"
  az_count   = 2
}
```

| Input | Default | Notes |
|---|---|---|
| `name` | required | Prefix for names |
| `cidr_block` | `10.20.0.0/16` | Must be a /16; subnets are /24 |
| `az_count` | `2` | 1 to 3 |
| `create_private_subnets` | `true` | Private route table has no internet route |
| `tags` | `{}` | Extra tags |

Outputs: `vpc_id`, `vpc_cidr_block`, `public_subnet_ids`, `private_subnet_ids`, `availability_zones`.
