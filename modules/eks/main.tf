variable "vpc_id" {
  type        = string
  description = "VPC ID"
}

variable "public_subnet_ids" {
  type        = list(string)
  default     = []
}

variable "private_subnet_ids" {
  type        = list(string)
  default     = []
}

locals {
  cluster_name = var.cluster_name
}




resource "random_integer" "random_suffix" {
  min = 1000
  max = 9999
}




resource "aws_iam_role" "eks_cluster" {
  count = var.is_eks_role_enabled ? 1 : 0

  name = "${local.cluster_name}-role-${random_integer.random_suffix.result}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = { Service = "eks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "AmazonEKSClusterPolicy" {
  count      = var.is_eks_role_enabled ? 1 : 0
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster[0].name
}



resource "aws_eks_cluster" "eks" {
  count    = var.is_eks_cluster_enabled ? 1 : 0
  name     = local.cluster_name
  version  = var.cluster_version
  role_arn = var.cluster_role_arn != "" ? var.cluster_role_arn : aws_iam_role.eks_cluster[0].arn

  vpc_config {
    subnet_ids              = var.private_subnet_ids
    endpoint_public_access  = var.endpoint_public_access
    endpoint_private_access = var.endpoint_private_access
    public_access_cidrs     = ["0.0.0.0/0"]
  }

  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }

  tags = {
    Name = local.cluster_name
    Env  = var.env
  }
}




data "tls_certificate" "eks_certificate" {
  count = var.is_eks_cluster_enabled ? 1 : 0
  url   = aws_eks_cluster.eks[0].identity[0].oidc[0].issuer
}

resource "aws_iam_openid_connect_provider" "eks_oidc" {
  count          = var.is_eks_cluster_enabled ? 1 : 0
  url            = data.tls_certificate.eks_certificate[0].url
  client_id_list = ["sts.amazonaws.com"]
  thumbprint_list = [
    data.tls_certificate.eks_certificate[0].certificates[0].sha1_fingerprint
  ]
}



resource "aws_eks_addon" "eks_addons" {
  for_each      = { for idx, addon in var.addons : idx => addon }
  cluster_name  = aws_eks_cluster.eks[0].name
  addon_name    = each.value.name
  addon_version = each.value.version
}



resource "aws_iam_role" "eks_nodegroup_role" {
  count = var.node_role_arn == "" && var.is_eks_nodegroup_role_enabled ? 1 : 0

  name = "${local.cluster_name}-nodegroup-role-${random_integer.random_suffix.result}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "sts:AssumeRole"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "eks_worker_attach" {
  count      = var.node_role_arn == "" && var.is_eks_nodegroup_role_enabled ? 1 : 0
  role       = aws_iam_role.eks_nodegroup_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_cni_attach" {
  count      = var.node_role_arn == "" && var.is_eks_nodegroup_role_enabled ? 1 : 0
  role       = aws_iam_role.eks_nodegroup_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "eks_ecr_attach" {
  count      = var.node_role_arn == "" && var.is_eks_nodegroup_role_enabled ? 1 : 0
  role       = aws_iam_role.eks_nodegroup_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}




resource "aws_eks_node_group" "spot-node" {
  count = var.is_eks_cluster_enabled && var.enable_spot_node_group ? 1 : 0

  cluster_name    = aws_eks_cluster.eks[0].name
  node_group_name = "${local.cluster_name}-spot-nodes"

  node_role_arn = aws_iam_role.eks_nodegroup_role[0].arn
  subnet_ids    = var.private_subnet_ids

  instance_types = var.spot_instance_types
  capacity_type  = "SPOT"
  ami_type       = var.spot_ami_type  # ✅ ARM support

  scaling_config {
    desired_size = var.desired_capacity_spot
    min_size     = var.min_capacity_spot
    max_size     = var.max_capacity_spot
  }

  update_config {
    max_unavailable = 1
  }

  disk_size = 50

  labels = {
    type      = "spot"
    lifecycle = "spot"
    arch      = "arm64"
  }

  tags = {
    Name = "${local.cluster_name}-spot-nodes"
  }
}



output "cluster_name" {
  value = local.cluster_name
}

output "cluster_id" {
  value = aws_eks_cluster.eks[0].id
}

output "node_role_arn" {
  value = aws_iam_role.eks_nodegroup_role[0].arn
}
