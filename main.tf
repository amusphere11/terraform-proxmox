# Multiple VMs Configuration
resource "proxmox_vm_qemu" "deployment" {
  for_each = { for vm in var.vms : vm.name => vm }

  name             = "${each.value.name}"
  vmid             = each.value.vmid
  target_node      = each.value.target_node
  agent            = 1
  cores            = each.value.vm_cores
  memory           = each.value.vm_memory
  bios             = each.value.bios
  boot             = "order=scsi0"
  clone            = each.value.template_name
  scsihw           = "virtio-scsi-single"
  vm_state         = "running"
  automatic_reboot = each.value.automatic_reboot

  # Cloud-Init configuration
  cicustom   = each.value.cicustom
  ciupgrade  = var.ciupgrade
  nameserver = each.value.nameserver
  ipconfig0  = "ip=${each.value.vm_ip}/${each.value.subnet_mask},gw=${each.value.gateway},ip6=dhcp"
  skip_ipv6  = var.skip_ipv6
  ciuser     = each.value.ci_user
  cipassword = var.ci_password
  # sshkeys  = var.ssh_keys

  serial {
    id = 0
  }

  disks {
    scsi {
      scsi0 {
        disk {
          storage = each.value.storage_pool
          size    = each.value.disk_size
          format  = each.value.disk_format
        }
      }
    }

    ide {
      ide1 {
        cloudinit {
          storage = each.value.storage_pool
        }
      }
    }
  }
  dynamic "network" {
    for_each = each.value.networks
    content {
      id     = network.key
      bridge = network.value.bridge
      model  = network.value.model
      tag    = network.value.tag != -1 ? network.value.tag : null
    }
  }
}
