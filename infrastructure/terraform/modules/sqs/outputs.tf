output "order_events_queue_url" {
  description = "Order Events Queue URL"
  value       = aws_sqs_queue.order_events.url
}

output "order_events_queue_arn" {
  description = "Order Events Queue ARN"
  value       = aws_sqs_queue.order_events.arn
}

output "inventory_events_queue_url" {
  description = "Inventory Events Queue URL"
  value       = aws_sqs_queue.inventory_events.url
}

output "inventory_events_queue_arn" {
  description = "Inventory Events Queue ARN"
  value       = aws_sqs_queue.inventory_events.arn
}

output "notification_events_queue_url" {
  description = "Notification Events Queue URL"
  value       = aws_sqs_queue.notification_events.url
}

output "notification_events_queue_arn" {
  description = "Notification Events Queue ARN"
  value       = aws_sqs_queue.notification_events.arn
}
