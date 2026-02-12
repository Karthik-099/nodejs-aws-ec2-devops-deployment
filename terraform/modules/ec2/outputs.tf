output "alb_dns_name" {
  value = aws_lb.app.dns_name
}

output "alb_arn" {
  value = aws_lb.app.arn
}

output "asg_name" {
  value = aws_autoscaling_group.app.name
}
