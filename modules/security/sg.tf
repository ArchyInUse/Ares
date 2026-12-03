locals {
  prefix = "${var.environment}-${var.project}"
}

# allow ALL port 80, allow ALL traffic out
resource "aws_security_group" "alb_sg" {
  name        = "${local.prefix}-alb-sg"
  description = "Application LB Security Group"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${local.prefix}-alb-sg"
  }
}

# allow port 80 from {alb_sg}
resource "aws_security_group" "ec2_sg" {
  name        = "${local.prefix}-ec2-sg"
  description = "EC2 Fleet Security Group"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${local.prefix}-ec2-sg"
  }
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_out" {
  for_each = {
    alb = aws_security_group.alb_sg.id
    ec2 = aws_security_group.ec2_sg.id
  }
  security_group_id = each.value
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # equivalent to ALL PORTS (*all protocols)
}

resource "aws_vpc_security_group_ingress_rule" "alb_allow_port_80_ingress" {
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "ec2_allow_port_80_alb_ingress" {
  security_group_id            = aws_security_group.ec2_sg.id
  referenced_security_group_id = aws_security_group.alb_sg.id
  ip_protocol                  = "tcp"
  to_port                      = 80
  from_port                    = 80
}