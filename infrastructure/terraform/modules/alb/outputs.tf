output "alb_dns_name" {
  description = "ALB DNS name"
  value       = aws_lb.main.dns_name
}

output "alb_arn" {
  description = "ALB ARN"
  value       = aws_lb.main.arn
}

output "alb_zone_id" {
  description = "ALB Zone ID"
  value       = aws_lb.main.zone_id
}

output "api_gateway_target_group_arn" {
  description = "API Gateway Target Group ARN"
  value       = aws_lb_target_group.api_gateway.arn
}

output "user_service_target_group_arn" {
  description = "User Service Target Group ARN"
  value       = aws_lb_target_group.user_service.arn
}

output "security_group_id" {
  description = "ALB Security Group ID"
  value       = aws_security_group.alb.id
}
