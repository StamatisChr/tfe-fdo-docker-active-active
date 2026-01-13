
# admin https to be used for 
# https://developer.hashicorp.com/terraform/enterprise/api-docs/ping#port-configuration
locals {
  target_group_ports = {
    http = {
      port              = 80,
      protocol          = "HTTP",
      health_check_port = "traffic-port"
    }
    https = {
      port              = 443,
      protocol          = "HTTPS",
      health_check_port = "traffic-port"
    }
    admin-https = {
      port     = var.tfe_admin_https_port,
      protocol = "HTTPS"
      health_check_port = var.tfe_admin_https_port
    }
  }
}

resource "aws_lb_target_group" "tfe_tg" {
  for_each = local.target_group_ports

  name        = "tfe-${upper(each.key)}"
  port        = each.value.port
  protocol    = each.value.protocol
  vpc_id      = data.aws_vpc.default.id
  target_type = "instance"

  health_check {
    enabled             = true
    path                = "/_health_check"
    healthy_threshold   = 5
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    matcher             = "200"
    port                = each.value.health_check_port
    protocol            = each.value.protocol
  }

  ip_address_type = "ipv4"
}

resource "aws_lb_listener" "tfe_listener" {
  for_each          = local.target_group_ports
  load_balancer_arn = aws_lb.tfe_load_balancer.arn
  port              = each.value.port
  protocol          = each.value.protocol

  certificate_arn = each.value.protocol == "HTTPS" ? aws_acm_certificate.acm_cert.arn : null

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tfe_tg[each.key].arn
  }

  tags = {
    Name = "tfe-${random_pet.hostname_suffix.id}-${each.key}"
  }
}

resource "aws_lb" "tfe_load_balancer" {
  name               = "tfe-${random_pet.hostname_suffix.id}"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.tfe_sg.id]
  subnets            = data.aws_subnets.default-vpc-subnets.ids
  ip_address_type    = "ipv4"

  tags = {
    Name = "tfe-${random_pet.hostname_suffix.id}"
  }
}

resource "aws_autoscaling_group" "tfe_aa" {
  vpc_zone_identifier = data.aws_subnets.default-vpc-subnets.ids

  desired_capacity = 2
  max_size         = 3
  min_size         = 2

  target_group_arns = [
    for target_group in aws_lb_target_group.tfe_tg : target_group.arn
  ]

  launch_template {
    id      = aws_launch_template.tfe_launch_template.id
    version = "$Latest"
  }
}
