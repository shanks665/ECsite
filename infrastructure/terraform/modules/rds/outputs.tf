output "user_db_endpoint" {
  description = "User DB endpoint"
  value       = aws_db_instance.user_db.endpoint
}

output "product_db_endpoint" {
  description = "Product DB endpoint"
  value       = aws_db_instance.product_db.endpoint
}

output "order_db_endpoint" {
  description = "Order DB endpoint"
  value       = aws_db_instance.order_db.endpoint
}

output "inventory_db_endpoint" {
  description = "Inventory DB endpoint"
  value       = aws_db_instance.inventory_db.endpoint
}

output "security_group_id" {
  description = "RDS Security Group ID"
  value       = aws_security_group.rds.id
}
