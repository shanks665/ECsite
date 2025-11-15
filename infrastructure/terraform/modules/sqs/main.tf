# SQS Queue - Order Events
resource "aws_sqs_queue" "order_events" {
  name                      = "${var.project_name}-${var.environment}-order-events"
  delay_seconds             = 0
  max_message_size          = 262144
  message_retention_seconds = 345600
  receive_wait_time_seconds = 10
  visibility_timeout_seconds = 30

  sqs_managed_sse_enabled = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-order-events"
    Project     = var.project_name
    Environment = var.environment
  }
}

# SQS Queue - Order Events DLQ
resource "aws_sqs_queue" "order_events_dlq" {
  name                      = "${var.project_name}-${var.environment}-order-events-dlq"
  message_retention_seconds = 1209600

  sqs_managed_sse_enabled = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-order-events-dlq"
    Project     = var.project_name
    Environment = var.environment
  }
}

# Redrive Policy
resource "aws_sqs_queue_redrive_policy" "order_events" {
  queue_url = aws_sqs_queue.order_events.id

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.order_events_dlq.arn
    maxReceiveCount     = 3
  })
}

# SQS Queue - Inventory Events
resource "aws_sqs_queue" "inventory_events" {
  name                      = "${var.project_name}-${var.environment}-inventory-events"
  delay_seconds             = 0
  max_message_size          = 262144
  message_retention_seconds = 345600
  receive_wait_time_seconds = 10
  visibility_timeout_seconds = 30

  sqs_managed_sse_enabled = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-inventory-events"
    Project     = var.project_name
    Environment = var.environment
  }
}

# SQS Queue - Inventory Events DLQ
resource "aws_sqs_queue" "inventory_events_dlq" {
  name                      = "${var.project_name}-${var.environment}-inventory-events-dlq"
  message_retention_seconds = 1209600

  sqs_managed_sse_enabled = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-inventory-events-dlq"
    Project     = var.project_name
    Environment = var.environment
  }
}

# Redrive Policy for Inventory
resource "aws_sqs_queue_redrive_policy" "inventory_events" {
  queue_url = aws_sqs_queue.inventory_events.id

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.inventory_events_dlq.arn
    maxReceiveCount     = 3
  })
}

# SQS Queue - Notification Events
resource "aws_sqs_queue" "notification_events" {
  name                      = "${var.project_name}-${var.environment}-notification-events"
  delay_seconds             = 0
  max_message_size          = 262144
  message_retention_seconds = 345600
  receive_wait_time_seconds = 10
  visibility_timeout_seconds = 30

  sqs_managed_sse_enabled = true

  tags = {
    Name        = "${var.project_name}-${var.environment}-notification-events"
    Project     = var.project_name
    Environment = var.environment
  }
}

# SQS Queue Policy - Allow services to send messages
resource "aws_sqs_queue_policy" "order_events" {
  queue_url = aws_sqs_queue.order_events.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
      Action = [
        "sqs:SendMessage",
        "sqs:ReceiveMessage",
        "sqs:DeleteMessage"
      ]
      Resource = aws_sqs_queue.order_events.arn
    }]
  })
}
