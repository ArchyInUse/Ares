locals {
  prefix = "${var.environment}-${var.project}"
}

resource "aws_lb" "alb" {
  name               = "${local.prefix}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = [for subnet in var.public_subnet_ids : subnet]

  tags = {
    Name = "${local.prefix}-alb"
  }
}

resource "aws_lb_target_group" "alb_target_group" {
  name     = "${local.prefix}-target-group"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    enabled             = true
    path                = "/"
    port                = 80
    protocol            = "HTTP"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

  tags = {
    Name = "${local.prefix}-target-group"
  }
}

resource "aws_lb_listener" "alb_listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.alb_target_group.arn
  }

  tags = {
    Name = "${local.prefix}-http-listener"
  }
}

resource "aws_lb_target_group_attachment" "app_instances" {
  for_each = var.instance_ids

  target_group_arn = aws_lb_target_group.alb_target_group.arn
  target_id        = each.value
  port             = 80
}