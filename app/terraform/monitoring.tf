resource "aws_cloudwatch_log_group" "app" {
  name              = "/greengrid/app"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "system" {
  name              = "/greengrid/system"
  retention_in_days = 7
}

# metrics built from the app's JSON logs
resource "aws_cloudwatch_log_metric_filter" "requests" {
  name           = "requests"
  log_group_name = aws_cloudwatch_log_group.app.name
  pattern        = "{ $.event = \"request\" && $.path != \"/health\" }"
  metric_transformation {
    name      = "RequestCount"
    namespace = "GreenGrid"
    value     = "1"
  }
}

resource "aws_cloudwatch_log_metric_filter" "errors" {
  name           = "errors"
  log_group_name = aws_cloudwatch_log_group.app.name
  pattern        = "{ $.level = \"error\" }"
  metric_transformation {
    name      = "ErrorCount"
    namespace = "GreenGrid"
    value     = "1"
  }
}

resource "aws_cloudwatch_log_metric_filter" "latency" {
  name           = "latency"
  log_group_name = aws_cloudwatch_log_group.app.name
  pattern        = "{ $.event = \"request\" }"
  metric_transformation {
    name      = "ResponseTimeMs"
    namespace = "GreenGrid"
    value     = "$.durationMs"
  }
}

resource "aws_sns_topic" "alerts" {
  name = "gg-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

resource "aws_cloudwatch_metric_alarm" "unavailable" {
  alarm_name          = "gg-portal-unavailable"
  alarm_description   = "Health check failed for 2 minutes"
  namespace           = "GreenGrid"
  metric_name         = "Healthy"
  statistic           = "Minimum"
  period              = 60
  evaluation_periods  = 2
  threshold           = 1
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "breaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "greengrid"
  dashboard_body = jsonencode({
    widgets = [
      for i, w in [
        { title = "Availability (1 = healthy)", metric = ["GreenGrid", "Healthy"], stat = "Minimum" },
        { title = "CPU utilization %", metric = ["AWS/EC2", "CPUUtilization", "InstanceId", aws_instance.web.id], stat = "Average" },
        { title = "Request count", metric = ["GreenGrid", "RequestCount"], stat = "Sum" },
        { title = "Errors", metric = ["GreenGrid", "ErrorCount"], stat = "Sum" },
        { title = "Response time ms", metric = ["GreenGrid", "ResponseTimeMs"], stat = "Average" }
        ] : {
        type       = "metric", x = (i % 2) * 12, y = floor(i / 2) * 6, width = 12, height = 6
        properties = { title = w.title, region = var.region, metrics = [w.metric], stat = w.stat, period = 60 }
      }
    ]
  })
}
