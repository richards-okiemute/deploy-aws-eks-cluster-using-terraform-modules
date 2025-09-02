variables {
  cidr_block   = "10.0.0.0/16"
  cluster_name = "test-cluster"
}

// Check the main VPC attributes.
run "check_vpc_attributes" {
  command = plan

  assert {
    // Assert that the VPC's CIDR block is what we expect.
    condition     = aws_vpc.eks-vpc.cidr_block == "10.0.0.0/16"
    error_message = "The VPC CIDR block does not match the expected value."
  }

  assert {
    // Assert that DNS hostnames are enabled.
    condition     = aws_vpc.eks-vpc.enable_dns_hostnames == true
    error_message = "DNS hostnames are not enabled as expected."
  }

  assert {
    // Assert that DNS support is enabled.
    condition     = aws_vpc.eks-vpc.enable_dns_support == true
    error_message = "DNS support is not enabled as expected."
  }
}

// Check the tags on the VPC resource.
run "check_vpc_tags" {
  command = plan

  assert {
    // Assert the "Name" tag is correct based on the variable.
    condition     = aws_vpc.eks-vpc.tags.Name == "test-cluster-vpc"
    error_message = "The VPC's 'Name' tag is incorrect."
  }

  assert {
    // Assert the "kubernetes.io/cluster" tag is present and correct.
    condition     = aws_vpc.eks-vpc.tags["kubernetes.io/cluster/test-cluster"] == "shared"
    error_message = "The Kubernetes cluster tag is missing or has an incorrect value."
  }
}
