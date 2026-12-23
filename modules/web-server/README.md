# web-server

One EC2 instance (Amazon Linux 2023) that installs Docker and runs a container on port 80.

- Session Manager instead of SSH: no key pair, no port 22.
- IMDSv2 only, encrypted gp3 root disk, standard CPU credits (no surprise "unlimited" charges).
- Container runs with a read-only root filesystem and tmpfs for writable paths.
- If the image is in private ECR, the instance role gets read-only ECR access and logs in at boot.

```hcl
module "web" {
  source          = "../../modules/web-server"
  name            = "app-dev"
  vpc_id          = module.network.vpc_id
  subnet_id       = module.network.public_subnet_ids[0]
  container_image = "public.ecr.aws/nginx/nginx:stable-alpine"
}
```

| Input | Default | Notes |
|---|---|---|
| `name`, `vpc_id`, `subnet_id` | required | |
| `instance_type` | `t3.micro` | Free-tier eligible in most regions |
| `architecture` | `x86_64` | `arm64` for t4g types |
| `container_image` | nginx (ECR Public) | Private ECR works too |
| `container_port` | `80` | Published on host port 80 |
| `container_env` | `{}` | Not for secrets (user data is readable on the instance) |
| `allowed_http_cidrs` | `["0.0.0.0/0"]` | Narrow to your IP for a private setup |
| `read_only_root_fs` | `true` | |
| `tmpfs_paths` | `/tmp`, `/var/cache/nginx`, `/var/run` | |
| `root_volume_gb` | `8` | |

Outputs: `instance_id`, `public_ip`, `url`, `security_group_id`.
