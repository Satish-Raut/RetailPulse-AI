variable "aws_region" {
  description = "AWS region to deploy into"
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Used as prefix for all resource names"
  default     = "retailpulse-ai"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "public_subnet_1_cidr" {
  default = "10.0.1.0/24"
}

variable "public_subnet_2_cidr" {
  default = "10.0.2.0/24"
}

variable "ec2_instance_type" {
  default = "t3.small"
}

variable "ec2_ami_id" {
  description = "Amazon Linux 2023 AMI ID for ap-south-1 (get via aws ec2 describe-images)"
}

variable "dockerhub_username" {
  description = "Your Docker Hub username"
  default     = "devenvsatish"
}

variable "backend_image_tag" {
  default = "latest"
}

variable "frontend_image_tag" {
  default = "latest"
}

# ── Secrets (values go in terraform.tfvars — never commit that file) ──────────

variable "databricks_server_hostname" {
  description = "Databricks workspace hostname"
  sensitive   = true
}

variable "databricks_http_path" {
  description = "Databricks SQL warehouse HTTP path"
  sensitive   = true
}

variable "databricks_token" {
  description = "Databricks personal access token"
  sensitive   = true
}

variable "databricks_catalog" {
  description = "Unity Catalog name"
  default     = "retailpulse_ai"
}

variable "databricks_job_id" {
  description = "Databricks job ID for pipeline trigger"
  default     = "107681828197174"
}

variable "databricks_volume_path" {
  description = "Databricks Volume path for incoming files"
  default     = "/Volumes/retailpulse_ai/bronze/raw_files/incoming/"
}

variable "mongodb_uri" {
  description = "MongoDB Atlas connection string"
  sensitive   = true
}

variable "mongodb_database" {
  description = "MongoDB database name"
  default     = "retailpulse_inventory"
}

variable "groq_api_key" {
  description = "Groq API key"
  sensitive   = true
}

variable "groq_model" {
  description = "Groq model name"
  default     = "openai/gpt-oss-20b"
}
