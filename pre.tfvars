# Pre-production Environment Configuration
vms = [
  {
    name             = "pre-..."
    target_node      = "proxmox"
    template_name    = "template"
    storage_pool     = "pool"
    vm_cores         = 2
    vm_memory        = 4096
    disk_size        = "20G"
    disk_format      = "raw/qcow2"
    vm_ip            = "10.10.10._"
    gateway          = "gateway"
    subnet_mask      = "subnet"
    nameserver       = "1.1.1.1"
    cicustom         = "vendor=local:snippets/snippet.yml"
    ci_user          = "pre-user"
    automatic_reboot = true
  },

  {
    #second vm....
  }

]

# Global settings
network_bridge = "vmbr0"
