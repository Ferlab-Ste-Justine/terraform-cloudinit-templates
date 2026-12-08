output "configuration" {
  description = "Cloudinit disable unattended upgrades configuration"
  value = file("${path.module}/user_data.yaml")
}