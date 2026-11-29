# ── CloudWatch Log Groups ─────────────────────────────────────────────────────
resource "aws_cloudwatch_log_group" "backend" {
  name              = "/retailpulse/backend"
  retention_in_days = 7
  tags              = { Project = var.project_name }
}

resource "aws_cloudwatch_log_group" "frontend" {
  name              = "/retailpulse/frontend"
  retention_in_days = 7
  tags              = { Project = var.project_name }
}

resource "aws_cloudwatch_log_group" "system" {
  name              = "/retailpulse/system"
  retention_in_days = 3
  tags              = { Project = var.project_name }
}

# ── CloudWatch Alarms ─────────────────────────────────────────────────────────

# High CPU
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.project_name}-cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "EC2 CPU > 80% for 4 minutes"
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  tags = { Project = var.project_name }
}

# Instance status check failed
resource "aws_cloudwatch_metric_alarm" "status_check" {
  alarm_name          = "${var.project_name}-status-check-failed"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "StatusCheckFailed"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Maximum"
  threshold           = 0
  alarm_description   = "EC2 instance status check failed"
  treat_missing_data  = "notBreaching"

  dimensions = {
    InstanceId = aws_instance.app.id
  }

  tags = { Project = var.project_name }
}

