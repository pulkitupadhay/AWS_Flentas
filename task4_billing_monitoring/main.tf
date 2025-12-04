# Task 4 - Billing Alarm Setup
# Creating CloudWatch alarm for billing at ₹100

# Billing metrics only work in us-east-1
provider "aws" {
  region = "us-east-1"
}

# Variable for email
variable "email" {
  description = "Your email for alerts"
  type        = string
}

# SNS Topic for sending alerts
resource "aws_sns_topic" "billing_topic" {
  name = "Pulkit_Upadhyay_Billing_Alerts"
}

# Subscribe email to topic
resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.billing_topic.arn
  protocol  = "email"
  endpoint  = var.email
}

# Billing Alarm at ₹100 (approximately $1.2 USD)
resource "aws_cloudwatch_metric_alarm" "billing_alarm" {
  alarm_name          = "Pulkit_Upadhyay_Billing_Alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "EstimatedCharges"
  namespace           = "AWS/Billing"
  period              = 21600
  statistic           = "Maximum"
  threshold           = 1.2
  alarm_description   = "Alert when AWS bill exceeds ₹100"
  alarm_actions       = [aws_sns_topic.billing_topic.arn]

  dimensions = {
    Currency = "USD"
  }
}

# Output
output "alarm_name" {
  value = aws_cloudwatch_metric_alarm.billing_alarm.alarm_name
}

