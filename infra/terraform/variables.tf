variable "aws_region" {
  description = "AWS region for the deployment"
  type        = string
  default     = "us-east-1"
}

variable "availability_zone" {
  description = "Availability zone for the public subnet"
  type        = string
  default     = "us-east-1a"
}

variable "project_name" {
  description = "Project name prefix"
  type        = string
  default     = "devops-demo"
}

variable "instance_type" {
  description = "EC2 instance type for K3s"
  type        = string
  default     = "t3.medium"
}

variable "key_name" {
  description = "Existing AWS key pair name"
  type        = string
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed to SSH to the EC2 instance"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

