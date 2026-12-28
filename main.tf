terraform {
  required_version = ">= 1.8, < 2.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "network" {
  description = "Canonical IPv4 /16 inside 10.0.0.0/8"
  type        = string
  default     = "10.42.0.0/16"
  validation {
    condition     = can(cidrnetmask(var.network)) && can(regex("^10\\.[0-9]{1,3}\\.0\\.0/16$", var.network))
    error_message = "Use an IPv4 network such as 10.42.0.0/16."
  }
}

data "aws_availability_zones" "selected" {
  state = "available"
  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }
}

locals {
  zones = slice(sort(data.aws_availability_zones.selected.names), 0, 2)
  tags  = { Project = "yan-network-lab", ManagedBy = "Terraform" }
}

resource "aws_vpc" "lab" {
  cidr_block           = var.network
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags                 = merge(local.tags, { Name = "lab" })
}

resource "aws_subnet" "private" {
  count                   = 2
  vpc_id                  = aws_vpc.lab.id
  availability_zone       = local.zones[count.index]
  cidr_block              = cidrsubnet(var.network, 8, count.index)
  map_public_ip_on_launch = false
  tags                    = merge(local.tags, { Name = "lab-private-${count.index}" })
}

resource "aws_route_table" "internal" {
  vpc_id = aws_vpc.lab.id
  tags   = local.tags
}

resource "aws_route_table_association" "private" {
  count          = 2
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.internal.id
}

resource "aws_security_group" "app" {
  name_prefix = "lab-app-"
  description = "Internal HTTPS from lab subnets"
  vpc_id      = aws_vpc.lab.id
  ingress {
    protocol    = "tcp"
    from_port   = 443
    to_port     = 443
    cidr_blocks = aws_subnet.private[*].cidr_block
  }
  tags = local.tags
}

output "private_networks" {
  value = zipmap(local.zones, aws_subnet.private[*].cidr_block)
}
