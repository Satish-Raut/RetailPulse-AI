resource "aws_security_group" "app_sg" {
  name        = "${var.project_name}-sg"
  description = "RetailPulse AI application security group"
  vpc_id      = aws_vpc.main.id

  # ── Inbound ────────────────────────────────────────────────────────────────

  # Frontend (Nginx) — public HTTP
  ingress {
    description = "HTTP frontend"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS — for future TLS / domain setup
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Grafana dashboard — restrict to your IP in production
  ingress {
    description = "Grafana UI"
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Prometheus — internal only ideally; expose here for demo access
  ingress {
    description = "Prometheus"
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # ── Outbound ───────────────────────────────────────────────────────────────
  # Allow all outbound: Databricks, MongoDB Atlas, Docker Hub, Groq, AWS SSM
  egress {
    description = "All outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # NOTE: NO SSH (port 22) — access is via AWS SSM Session Manager only
  # NOTE: Port 8000 (FastAPI) is NOT exposed — only accessible via Nginx proxy

  tags = { Name = "${var.project_name}-sg" }
}
