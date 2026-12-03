output "dns_name" {
  type  = string
  value = aws_lb.alb.dns_name
}

output "alb_url" {
  type  = string
  value = "http://${aws_lb.alb.dns_name}"
}