mock_provider "aws" {
  mock_data "aws_availability_zones" {
    defaults = { names = ["us-east-1b", "us-east-1a"] }
  }
}

run "private_topology" {
  command = plan
  assert {
    condition     = length(distinct(aws_subnet.private[*].availability_zone)) == 2
    error_message = "Subnets must use different zones."
  }
  assert {
    condition     = alltrue([for s in aws_subnet.private : !s.map_public_ip_on_launch])
    error_message = "Automatic public IP allocation must be off."
  }
  assert {
    condition     = aws_subnet.private[0].cidr_block == "10.42.0.0/24" && aws_subnet.private[1].cidr_block == "10.42.1.0/24"
    error_message = "Expected two consecutive /24 networks."
  }
}

run "reject_public_address" {
  command = plan
  variables {
    network = "192.0.2.0/24"
  }
  expect_failures = [var.network]
}
