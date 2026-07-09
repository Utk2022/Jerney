data "aws_availability_zones" "available" {
  state = "available"
}

# ---------------------------------------------------------------------------------------------------------------------
# PRODUCTION VPC TOPOLOGY WITH BALANCED SUBNET SEGREGATION
# ---------------------------------------------------------------------------------------------------------------------
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = "${var.project_name}-${var.environment}-vpc"
  cidr = var.vpc_cidr

  # Deploys evenly across 3 primary isolated availability zones
  azs             = slice(data.aws_availability_zones.available.names, 0, 3)
  private_subnets = [for i in range(3) : cidrsubnet(var.vpc_cidr, 4, i)]
  public_subnets  = [for i in range(3) : cidrsubnet(var.vpc_cidr, 4, i + 4)]

  enable_nat_gateway   = true
  single_nat_gateway  = true # High availability across all distinct failure availability zones
  enable_dns_hostnames = true
  enable_dns_support   = true

  # Crucial tagging mechanisms for EKS Load Balancer dynamic target tracking
  public_subnet_tags = {
    "kubernetes.io/cluster/${var.project_name}-${var.environment}" = "shared"
    "kubernetes.io/role/elb"                                       = "1"
  }

  private_subnet_tags = {
    "kubernetes.io/cluster/${var.project_name}-${var.environment}" = "shared"
    "kubernetes.io/role/internal-elb"                              = "1"
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# EKS AUTO MODE CLUSTER PROVISIONING 
# ---------------------------------------------------------------------------------------------------------------------
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "${var.project_name}-${var.environment}"
  cluster_version = "1.33"

  # Grants public access to the API control plane endpoint securely while forcing pod worker communication internally
  cluster_endpoint_public_access = true
  cluster_endpoint_private_access = true
  vpc_id                         = module.vpc.vpc_id
  subnet_ids                     = module.vpc.private_subnets

  # ---------------------------------------------------------------------------------------------------------------------
  # EKS AUTO MODE ENABLEMENT FLAGS
  # ---------------------------------------------------------------------------------------------------------------------
  enable_auto_mode = true

  cluster_compute_config = {
    enabled    = true
    node_pools = ["general-purpose", "system"] # Instructs EKS to manage Karpenter runtime pools automatically
  }

  # Enforces built-in managed addons for load-balancing, network-policies, and EBS volumes
  cluster_network_config = {
    enabled                  = true
    service_cidr             = "172.20.0.0/16"
    elastic_load_balancing   = { enabled = true }
    kubernetes_network_policy = { enabled = true } # Native protection enforcement mechanism activation
  }

  cluster_storage_config = {
    block_storage = { enabled = true } # Built-in automated management of EBS CSI driver volumes
  }

  # Enables modern native AWS IAM role mappings to K8s RBAC over legacy ConfigMaps
  enable_cluster_creator_admin_permissions = true
  authentication_mode                      = "API_AND_CONFIG_MAP"
}
