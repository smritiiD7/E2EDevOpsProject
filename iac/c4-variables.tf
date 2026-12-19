variable "aws_region" {
    description = "AWS Region to deploy resources"
    type = string
    default = "ap-southeast-2"
}

variable "environment_name" {
  description = "Environment name used in resource"
  type = string
  default = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  default = "10.0.0.0/16"
  type = string
}

variable "tags"{
    description = "Global tags to apply to all resources"
    type = map(string)
    default = {
      "terraform" = "true"
    }
}

variable "subnet-newbits" {
  description = "Number of new bits to add to VPC CIDR to generate subnets"
  type = number
  default = 8
}