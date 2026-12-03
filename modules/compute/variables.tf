variable "environment" {
  type = string
}

variable "project" {
  type = string
}

variable "private_subnets" {
  type = map(string)
}

variable "ec2_sg_id" {
  type        = string
  description = "Security Group ID"
}

variable "instance_type" {
  type = string
}