# ── All backend secrets/config stored as SecureString ────────────────────────
# Values come from terraform.tfvars — never hardcoded, never committed

resource "aws_ssm_parameter" "databricks_hostname" {
  name        = "/retailpulse/DATABRICKS_SERVER_HOSTNAME"
  type        = "SecureString"
  value       = var.databricks_server_hostname
  description = "Databricks workspace hostname"
  tags        = { Project = var.project_name }
}

resource "aws_ssm_parameter" "databricks_http_path" {
  name        = "/retailpulse/DATABRICKS_HTTP_PATH"
  type        = "SecureString"
  value       = var.databricks_http_path
  description = "Databricks SQL warehouse HTTP path"
  tags        = { Project = var.project_name }
}

resource "aws_ssm_parameter" "databricks_token" {
  name        = "/retailpulse/DATABRICKS_TOKEN"
  type        = "SecureString"
  value       = var.databricks_token
  description = "Databricks personal access token"
  tags        = { Project = var.project_name }
}

resource "aws_ssm_parameter" "databricks_catalog" {
  name        = "/retailpulse/DATABRICKS_CATALOG"
  type        = "String"
  value       = var.databricks_catalog
  description = "Databricks Unity Catalog name"
  tags        = { Project = var.project_name }
}

resource "aws_ssm_parameter" "databricks_job_id" {
  name        = "/retailpulse/DATABRICKS_JOB_ID"
  type        = "String"
  value       = var.databricks_job_id
  description = "Databricks pipeline job ID"
  tags        = { Project = var.project_name }
}

resource "aws_ssm_parameter" "databricks_volume_path" {
  name        = "/retailpulse/DATABRICKS_VOLUME_INCOMING_PATH"
  type        = "String"
  value       = var.databricks_volume_path
  description = "Databricks Volume path for incoming CSV uploads"
  tags        = { Project = var.project_name }
}

resource "aws_ssm_parameter" "mongodb_uri" {
  name        = "/retailpulse/MONGODB_URI"
  type        = "SecureString"
  value       = var.mongodb_uri
  description = "MongoDB Atlas connection string"
  tags        = { Project = var.project_name }
}

resource "aws_ssm_parameter" "mongodb_database" {
  name        = "/retailpulse/MONGODB_DATABASE"
  type        = "String"
  value       = var.mongodb_database
  description = "MongoDB database name"
  tags        = { Project = var.project_name }
}

resource "aws_ssm_parameter" "groq_api_key" {
  name        = "/retailpulse/GROQ_API_KEY"
  type        = "SecureString"
  value       = var.groq_api_key
  description = "Groq API key"
  tags        = { Project = var.project_name }
}

resource "aws_ssm_parameter" "groq_model" {
  name        = "/retailpulse/GROQ_MODEL"
  type        = "String"
  value       = var.groq_model
  description = "Groq model name"
  tags        = { Project = var.project_name }
}
