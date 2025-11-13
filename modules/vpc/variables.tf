variable "name" {
  description = "Base name for resources"
  type        = string
  default     = "ecologo_assignment_krishna"
}

variable "azs" {
  description = "List of availability zones to create subnets in (expect 2)"
  type        = list(string)
  default     = []
}

variable "public_subnet_cidrs" {
  description = "CIDRs for public subnets"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDRs for private subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "cidr" {
  description = "VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}