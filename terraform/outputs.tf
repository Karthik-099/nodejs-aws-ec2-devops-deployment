output "alb_dns_name" {
  value       = module.ec2.alb_dns_name
  description = "DNS name of the Application Load Balancer"
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "asg_name" {
  value = module.ec2.asg_name
}
