variable "aws_region" {
    description = "The AWS region to create resources in."
    type        = string
    default     = "us-east-1"
}

variable "vpc_cidr" {
    description = "The CIDR block for the VPC."
    type        = string
    default     = "10.0.0.0/16"
}

variable "project_name" {
    description = "The name of the project."
    type        = string
    default     = "my-terraform-project"
}
variable "environment" {
    description = "The environment for the resources (e.g., dev, staging, prod)."
    type        = string
    default     = "dev"
}

variable "db_name" {
    description = "The name of the database."
    type        = string
    default     = "mydb"
}

variable "db_username" {
    description = "The username for the database."
    type        = string
    default     = "admin"
}

variable "db_password" {
    description = "The password for the database."
    type        = string
    sensitive = true
}
variable "public_subnet_1_cidr" {
    description = "The CIDR block for the first public subnet."
    type        = string
    default     = "10.0.1.0/24"
}

variable "public_subnet_2_cidr" {
    description = "The CIDR block for the second public subnet."
    type        = string
    default     = "10.0.2.0/24"
}

variable "private_app_subnet_1_cidr" {
    description = "The CIDR block for the first private application subnet."
    type        = string
    default     = "10.0.3.0/24"
}

variable "private_app_subnet_2_cidr" {
    description = "The CIDR block for the second private application subnet."
    type        = string
    default     = "10.0.4.0/24"
}

variable "private_db_subnet_1_cidr" {
    description = "The CIDR block for the first private database subnet."
    type        = string
    default     = "10.0.5.0/24"
}

variable "private_db_subnet_2_cidr" {
    description = "The CIDR block for the second private database subnet."
    type        = string
    default     = "10.0.6.0/24"
}

variable "az_1" {
    description = "The first availability zone."
    type        = string
    default     = "us-east-1a"
}

variable "az_2" {
    description = "The second availability zone."
    type        = string
    default     = "us-east-1b"
}   