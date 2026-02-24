output "ubuntu_2404_ami_id" {
  value = data.aws_ami.hc-base-ubuntu-2404["amd64"].id

}

output "ubuntu_2404_ami_name" {
  value = data.aws_ami.hc-base-ubuntu-2404["amd64"].name

}

output "aws_region" {
  value = var.aws_region

}

output "tfe_hostname" {
  value = "${random_pet.hostname_suffix.id}.${var.hosted_zone_name}"
}

output "tfe_version" {
  value = var.tfe_version_image
}

output "iact_token" {
  description = "The IACT token for TFE"
  value       = random_string.iact_token.result
  sensitive   = true
}

output "tfe_admin_user" {
  value = var.tfe_admin_user
}

output "tfe_admin_password" {
  description = "The password for the TFE admin user"
  value       = var.tfe_admin_password
  sensitive   = true
}

output "tfe_admin_email" {
  description = "The email for the TFE admin user"
  value       = var.tfe_admin_email
}

output "tfe_org_name" {
  value = var.tfe_org_name
}

output "tfe_workspace_name" {
  value = var.tfe_workspace_name
}

output "autoscaling_group_name" {
  value = aws_autoscaling_group.tfe_aa.name
}