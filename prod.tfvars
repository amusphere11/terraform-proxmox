# Production Environment Configuration
vms = [
  {
    name             = "live-vm-1"
    target_node      = "px5"
    template_name    = "template"
    storage_pool     = "storage-pool"
    vm_cores         = 8
    vm_memory        = 16384
    disk_size        = "30G"
    disk_format      = "qcow2/raw"
    networks         = [
      {
        bridge = "vmbr0"
        model  = "virtio"
      },
      {
        bridge = "vmbr2"
        model  = "virtio"
      }
    ]
    vm_ip            = "10.2.1.80" #net0
    gateway          = "10.0.0.1"
    subnet_mask      = "8"
    nameserver       = "1.1.1.1"
    cicustom         = "vendor=local:snippets/snippet.yml"
    ci_user          = "prod-user"
    automatic_reboot = true
  },

  {
    name             = "live-vm-2"
    vmid             = 1003 #optional
    target_node      = "proxmox"
    template_name    = "cloudinit-deb13"
    storage_pool     = "pool"
    bios             = "seabios/omvf"
    vm_cores         = 2
    vm_memory        = 4096
    disk_size        = "30G"
    disk_format      = "qcow2/raw"
    vm_ip            = "10.2.1._"
    gateway          = "10.0.0.1"
    subnet_mask      = "subnet"
    nameserver       = "1.1.1.1"
    cicustom         = "vendor=local:snippets/snippet.yml"
    ci_user          = "prod-user"
    automatic_reboot = true
  }

]

# Global settings
network_bridge = "vmbr0"
