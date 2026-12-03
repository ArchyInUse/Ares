# Ares: highly available web tier on AWS with Terraform

A learning project: a small, production-shaped AWS network and web tier built from scratch with Terraform modules.

## Architecture

```
                 Internet
                    │
             Internet Gateway
                    │
        ┌───────────┴───────────┐
   public subnet (AZ a)    public subnet (AZ b)
        └──── Application Load Balancer ────┘
                    │  port 80
        ┌───────────┴───────────┐
   private subnet (AZ a)   private subnet (AZ b)
       EC2 instance            EC2 instance
```

- One VPC across **2 Availability Zones**, with a public and a private subnet in each.
- An internet-facing **ALB** in the public subnets forwards HTTP traffic to **one EC2 instance per AZ** in the private subnets.
- Instances have **no public IP, no SSH key and no inbound access** except from the ALB's security group.
- Each instance serves a page showing its own hostname, so repeated requests show the load balancing across AZs.
- An optional **NAT gateway** (`enable_nat`, off by default) gives the private subnets outbound internet access.

## Layout

```
.
├── provider.tf        # AWS provider, default tags
├── main.tf            # wires the modules together (no resources at root)
├── variables.tf       # inputs, with validation
├── terraform.tfvars   # values for this environment
├── outputs.tf         # alb_url
└── modules/
    ├── networking/    # VPC, subnets, IGW, route tables, optional NAT + EIP
    ├── security/      # ALB and EC2 security groups
    ├── compute/       # AMI lookup, EC2 instances, user_data
    └── alb/           # load balancer, target group, listener, attachments
```

## Design notes

- **Subnets are built from two inputs** (`vpc_cidr`, `subnet_azs`) using `cidrsubnet`. Public and private tiers use offset indexes, so their ranges never overlap.
- **Everything is keyed by AZ** (`for_each` over maps like `{ "eu-west-1a" = ... }`), so resource addresses stay stable and `for_each` keys are known at plan time.
- **Security groups reference each other by ID:** the EC2 group only accepts port 80 from the ALB group, not from a CIDR range.
- **No internet access needed to serve traffic:** `user_data` uses the Python preinstalled on Amazon Linux 2023 (`http.server`), so the instances work without a NAT gateway if that option was chosen.
- **IMDSv2 is enforced** on all instances.
- **Input validation:** `environment` must be `dev` or `prod`, `vpc_cidr` must be a valid CIDR, at least 2 AZs are required (an ALB needs two), and `instance_type` is limited to `t2.micro` or `t3.micro`.
- **A single NAT gateway** is used when enabled, to save cost. That makes it a single point of failure for outbound traffic; production would use one NAT per AZ.

## Usage

Requirements: Terraform 1.x, AWS provider 6.x, and AWS credentials configured in your shell.

```sh
terraform init
terraform plan
terraform apply

# wait 1–2 minutes for the instances to pass health checks, then:
curl "$(terraform output -raw alb_url)"   # run a few times: both hostnames should appear

terraform destroy
```

Adjust `terraform.tfvars` to change the region's AZs, CIDR, environment or instance type. The AZs must belong to the provider's region (`eu-west-1`).

## Cost

The VPC, subnets, route tables and security groups are free. **Billed hourly while running:**

- the ALB, plus one public IPv4 address per AZ
- 2 × micro EC2 instances
- the NAT gateway and its Elastic IP, if `enable_nat = true`

Run `terraform destroy` when you're done, then check the console for leftover load balancers, instances and Elastic IPs.
