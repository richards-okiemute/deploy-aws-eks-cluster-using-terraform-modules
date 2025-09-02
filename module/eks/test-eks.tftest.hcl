variables {
  cluster_version = "1.33"
  cluster_name    = "richards-eks-cluster-deployment"
  region          = "us-east-2"
  instance_types  = ["t3.small", "t3.micro", "t4g.small", "c7i-flex.large"]

}


run "check_eks_cluster_version" {
  command = plan
  // Check if the cluster version is in the list of supported versions.
  assert {
    condition     = contains(["1.31", "1.32", "1.33"], var.cluster_version)
    error_message = "The cluster version ${var.cluster_version} is not in the list of supported versions: 1.31, 1.32, 1.33"

  }

}

run "check_eks_cluster_name" {
  command = plan
  // Check if the cluster name follows the naming convention.
  assert {
    condition     = can(regex("richards-eks-cluster-(dev|test|prod)", var.cluster_name))
    error_message = "The cluster name ${var.cluster_name} does not follow the naming convention."
  }

}

run "check_eks_deployment_region" {
  command = plan
  // Check if the EKS cluster is deployed in a supported region.
  assert {
    condition     = contains(["us-east-1", "us-west-2", "eu-central-1"], var.region)
    error_message = "All EKS clusters must be deployed to one of the supported regions: us-east-1, us-west-2, eu-central-1."
  }
}

run "check_valid_instance_types" {
  command = plan
  // Confirm that all specified instance types are supported.
  assert {
    condition     = alltrue([for type in var.instance_types : contains(["t3.small", "t3.micro", "t4g.small", "c7i-flex.large"], type)])
    error_message = "One or more of the specified instance types are not supported. Only t3.small, t3.micro, t4g.small, and c7i-flex.large are allowed."
  }
}
