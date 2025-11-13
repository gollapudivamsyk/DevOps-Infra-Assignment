variable "cluster_name" {
  type        = string
  default     = "ecologo_assignment_krishna-eks"
}

variable "node_group_name" {
  type        = string
  default     = "ecologo_assignment_krishna-ng"
}

variable "env" {
  type    = string
  default = "ecologo_assignment_krishna"
}




variable "is_eks_cluster_enabled" {
  type    = bool
  default = true
}

variable "is_eks_role_enabled" {
  type    = bool
  default = true
}

variable "is_eks_nodegroup_role_enabled" {
  type    = bool
  default = true
}




variable "cluster_version" {
  type    = string
  default = "1.32"
}

variable "endpoint_private_access" {
  type    = bool
  default = false
}

variable "endpoint_public_access" {
  type    = bool
  default = true
}




variable "addons" {
  type = list(object({
    name    = string
    version = string
  }))

  default = [
    { name = "coredns",                   version = "v1.12.4-eksbuild.1" },
    { name = "kube-proxy",                version = "v1.32.2-eksbuild.2" },
    { name = "vpc-cni",                   version = "v1.19.5-eksbuild.1" },
    { name = "eks-pod-identity-agent",    version = "v1.3.8-eksbuild.2" },
    { name = "eks-node-monitoring-agent", version = "v1.4.0-eksbuild.2" }
  ]
}



variable "cluster_role_arn" {
  type    = string
  default = ""
}

variable "node_role_arn" {
  type    = string
  default = ""
}




variable "desired_capacity_spot" {
  default = 4
}

variable "min_capacity_spot" {
  default = 4
}

variable "max_capacity_spot" {
  default = 4
}



resource "kubernetes_namespace" "app" {
  metadata {
    name = "ecologo_assignment_krishna"
  }
}


variable "spot_instance_types" {
  type    = list(string)
  default = ["t4g.medium"]
}

variable "spot_ami_type" {
  type    = string
  default = "AL2023_ARM_64_STANDARD"
}

variable "enable_spot_node_group" {
  type    = bool
  default = true
}
