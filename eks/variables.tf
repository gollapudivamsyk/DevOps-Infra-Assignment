variable "azs" {
  description = "Availability zones to use for VPC subnets"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "ecologo_assignment_krishna-eks"
}

variable "aws_region" {
  description = "AWS region to deploy resources"
  type        = string
  default     = "ap-south-1"
}
variable "cluster_name" {
  default = "ecologo_assignment_krishna-eks"
}

variable "azs" {
  default = ["ap-south-1a", "ap-south-1b"]
}
