
variable "aws_region" {
  description = "AWS region for the development environment"
  type        = string
  default     = "ap-south-1"
}

variable "availability_zone" {
  description = "Availability Zone for the development subnet"
  type        = string
  default     = "ap-south-1a"
}

variable "vpc_cidr" {
  description = "CIDR block for the development VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.20.1.0/24"
}
