output "instance_id" {
  description = "OCID of the created Windows VM"
  value       = oci_core_instance.finops_vm.id
}

output "public_ip" {
  description = "Public IP address of the VM (if assigned)"
  value       = oci_core_instance.finops_vm.public_ip
}

output "private_ip" {
  description = "Private IP address of the VM"
  value       = oci_core_instance.finops_vm.private_ip
}

output "dashboard_url" {
  description = "URL for the FinOps Monitor dashboard once bootstrap completes"
  value       = "http://${oci_core_instance.finops_vm.public_ip}:${var.app_port}"
}
