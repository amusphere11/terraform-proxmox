# Development Environment Configuration
vms = [
  {
    name             = "dev-app"
    target_node      = "proxmox-node"
    template_name    = "template"
    storage_pool     = "pool-example"
    vm_cores         = 2
    vm_memory        = 4096
    disk_size        = "15G"
    vm_ip            = "ip"
    gateway          = "gateway"
    subnet_mask      = "subnet"
    nameserver       = "1.1.1.1"
    ci_user          = "devuser"
    automatic_reboot = true
  }
]

# Global settings
network_bridge = "vmbr0"
