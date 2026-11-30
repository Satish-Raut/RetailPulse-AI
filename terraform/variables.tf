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
  description = "Ubuntu AMI ID for ap-south-1"
}
