module "vpc" {
  source = "../modules/vpc"
  name   = "ecologo_assignment_krishna"
  azs    = var.azs
}

module "eks" {
  source             = "../modules/eks"
  vpc_id             = module.vpc.vpc_id
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  cluster_name        = var.cluster_name
  endpoint_private_access = false
  endpoint_public_access  = true

  enable_spot_node_group = true

  spot_instance_types = ["t4g.medium"]
  desired_capacity_spot = 2
  min_capacity_spot     = 2
  max_capacity_spot     = 2
}
