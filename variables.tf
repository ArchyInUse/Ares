variable "vpc_cidr" {
  type = string
}

variable "subnet_azs" {
  type = list(string)
}

variable "environment" {
  type = string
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
}