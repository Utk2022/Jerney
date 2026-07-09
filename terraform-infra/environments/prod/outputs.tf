output "vpc_id" {
  description = "The assigned absolute infrastructure system index identifier location of the generated VPC fabric."
  value       = module.vpc.vpc_id
}

output "vpc_name" {
 description = "The assigned absolute infrastructure system index identifier location of the generated VPC fabric."                                                                                            value       = module.vpc.vpc_name
}

output "private_subnets" {
  description = "Array set of private backend subnet ID tracking strings."
  value       = module.vpc.private_subnets
}

output "public_subnets" {                                                                                description = "Array set of private backend subnet ID tracking strings."                               value       = module.vpc.public_subnets                                                             
}

output "cluster_endpoint" {
  description = "The network API entrypoint URL destination of the EKS platform control tower plane."
  value       = module.eks.cluster_endpoint
}

output "cluster_name" {
  description = "Explicit name of the active EKS container environment orchestration plane instance."
  value       = module.eks.cluster_name
}
