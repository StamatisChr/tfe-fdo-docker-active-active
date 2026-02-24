data "aws_ami" "hc-base-ubuntu-2404" {
  for_each = toset(["amd64", "arm64"])
  filter {
    name   = "name"
    values = [format("hc-base-ubuntu-2404-%s-*", each.value)]
  }
  filter {
    name   = "state"
    values = ["available"]
  }
  most_recent = true
  owners      = ["888995627335"]
}

data "aws_rds_engine_version" "postgresql_14" {
  engine                 = "postgres"
  version                = "14"
  latest                 = true
  parameter_group_family = "postgres14"
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default-vpc-subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_route53_zone" "my_aws_dns_zone" {
  name = var.hosted_zone_name

}

data "aws_iam_policy" "SecurityComputeAccess" {
  name = "SecurityComputeAccess"
}
