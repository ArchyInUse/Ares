locals {
  prefix = "${var.environment}-${var.project}"

  user_data = <<-EOF
    #!/bin/bash
    mkdir -p /var/www
    cd /var/www
    echo "Hello from $(hostname)" > index.html
    nohup python3 -m http.server 80 > /dev/null 2>&1 &
  EOF
}

data "aws_ami" "ami" {
  most_recent = true
  owners      = ["amazon"]

  # filters taken off google
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}

# one instance per AZ
resource "aws_instance" "ec2_instances" {
  for_each               = var.private_subnets
  ami                    = data.aws_ami.ami.id
  instance_type          = var.instance_type
  subnet_id              = each.value
  vpc_security_group_ids = [var.ec2_sg_id]
  user_data              = local.user_data
  availability_zone      = each.key # setting this so terraform knows this at plan time

  # protects against SSRF on IMDS 
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags = {
    Name = "${local.prefix}-${each.key}-ec2"
  }
}