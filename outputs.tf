output "vm_details" {
  description = "Details of all created VMs"
  value = {
    for key, vm in proxmox_vm_qemu.deployment : key => {
      name        = vm.name
      ip_address  = length(var.vms) > 0 ? var.vms[index([for v in var.vms : v.name], key)].vm_ip : var.vm_ip
      node        = vm.target_node
      cores       = vm.cores
      memory      = vm.memory
      disk_size   = length(var.vms) > 0 ? var.vms[index([for v in var.vms : v.name], key)].disk_size : var.disk_size
    }
  }
}

output "vm_names" {
  description = "Names of all created VMs"
  value       = [for vm in proxmox_vm_qemu.deployment : vm.name]
}

output "vm_ips" {
  description = "IP addresses of all VMs"
  value = length(var.vms) > 0 ? {
    for vm in var.vms : vm.name => vm.vm_ip
  } : {
    legacy = var.vm_ip
  }
}

output "environment" {
  description = "Current workspace/environment"
  value       = terraform.workspace
}
