variable "vpc_cidr" {
  type = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "Invalid VPC CIDR."
  }
}

variable "subnet_azs" {
  type = list(string)

  validation {
    condition = length(var.subnet_azs) >= 2
    # ALB requires to be in at least 2 subnets thus we cannot create this.
    error_message = "Cannot create ALB setup without at least 2 subnets."
  }
}

variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "prod"], var.environment)
    error_message = "Environment must be development or production."
  }
}

variable "project" {
  type = string
}

variable "enable_nat" {
  type    = bool
  default = false
}

variable "instance_type" {
  type = string

  validation {
    condition     = contains(["t2.micro", "t3.micro"], var.instance_type)
    error_message = "instance_type must be t2.micro or t3.micro."
  }
}