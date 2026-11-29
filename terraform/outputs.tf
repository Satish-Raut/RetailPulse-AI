output "ec2_instance_id" {
  description = "EC2 Instance ID — use this for SSM Session Manager"
  value       = aws_instance.app.id
}

output "elastic_ip" {
  description = "Stable public IP — whitelist this in MongoDB Atlas"
  value       = aws_eip.app_eip.public_ip
}

output "app_url" {
  description = "Frontend URL"
  value       = "http://${aws_eip.app_eip.public_ip}"
}

output "api_health_url" {
  description = "Backend health endpoint"
  value       = "http://${aws_eip.app_eip.public_ip}/api/health"
}

output "grafana_url" {
  description = "Grafana dashboard URL (login: admin / RetailPulse@2026)"
  value       = "http://${aws_eip.app_eip.public_ip}:3000"
}

output "prometheus_url" {
  description = "Prometheus URL"
  value       = "http://${aws_eip.app_eip.public_ip}:9090"
}

output "ssm_connect_command" {
  description = "Command to connect to EC2 without SSH"
  value       = "aws ssm start-session --target ${aws_instance.app.id} --region ${var.aws_region}"
}
