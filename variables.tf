# ===========================================
# PROXMOX CONNECTION VARIABLES
# ===========================================
variable "pm_api_url" {
  description = "Proxmox API URL"
  type        = string
}

variable "pm_api_token_id" {
  description = "Proxmox API Token ID"
  type        = string
}

variable "pm_api_token_secret" {
  description = "Proxmox API Token Secret"
  type        = string
  sensitive   = true
}

variable "pm_tls_insecure" {
  description = "Skip TLS verification"
  type        = bool
  default     = true
}

# ===========================================
# VM CONFIGURATION VARIABLES
# ===========================================
variable "vms" {
  description = "List of VMs to create"
  type = list(object({
    name             = string
    vmid             = optional(number)
    target_node      = string
    vm_cores         = number
    vm_memory        = number
    template_name    = string
    storage_pool     = string
    disk_size        = string
    disk_format      = optional(string, "raw")
    bios             = optional(string, "seabios")
    automatic_reboot = bool
    vm_ip            = string
    gateway          = string
    subnet_mask      = string
    nameserver       = string
    cicustom         = optional(string, "vendor=local:snippets/qemu-guest-agent.yml")
    ci_user          = string
    networks         = optional(list(object({   # ← ADD THIS
      bridge = string
      model  = optional(string, "virtio")
      tag    = optional(number, -1)
    })), [{ bridge = "vmbr0", model = "virtio" }])  # ← Default to single vmbr0
  }))
  default = []
}

# Legacy single VM variables (for backward compatibility)
variable "vm_name" {
  description = "Base VM name (legacy)"
  type        = string
  default     = "noname"
}

variable "target_node" {
  description = "Proxmox target node (legacy)"
  type        = string
  default     = ""
}

variable "vm_cores" {
  description = "Number of CPU cores (legacy)"
  type        = number
  default     = 4
}

variable "vm_memory" {
  description = "Memory in MB (legacy)"
  type        = number
  default     = 8192
}

variable "template_name" {
  description = "Template to clone from (legacy)"
  type        = string
  default     = ""
}

variable "storage_pool" {
  description = "Storage pool name (legacy)"
  type        = string
  default     = ""
}

variable "disk_size" {
  description = "Disk size (legacy)"
  type        = string
  default     = "20G"
}

variable "automatic_reboot" {
  description = "Enable automatic reboot (legacy)"
  type        = bool
  default     = true
}

# ===========================================
# NETWORK CONFIGURATION
# ===========================================
variable "network_bridge" {
  description = "Network bridge"
  type        = string
  default     = "vmbr0"
}

# Legacy network variables (for backward compatibility)
variable "vm_ip" {
  description = "VM IP address (legacy)"
  type        = string
  default     = ""
}

variable "subnet_mask" {
  description = "Subnet mask (CIDR notation) (legacy)"
  type        = string
  default     = "8"
}

variable "gateway" {
  description = "Network gateway (legacy)"
  type        = string
  default     = ""
}

# ===========================================
# CLOUD-INIT CONFIGURATION
# ===========================================
variable "ciupgrade" {
  description = "Enable cloud-init upgrade"
  type        = bool
  default     = true
}

variable "skip_ipv6" {
  description = "Skip IPv6 configuration"
  type        = bool
  default     = true
}

variable "ci_password" {
  description = "Cloud-init password (from credentials file)"
  type        = string
  sensitive   = true
}

variable "ssh_keys" {
  description = "SSH public keys"
  type        = string
  default     = ""
}

# Legacy cloud-init variables (for backward compatibility)
variable "cicustom" {
  description = "Cloud-init custom configuration (legacy)"
  type        = string
  default     = "vendor=local:snippets/qemu-guest-agent.yml"
}

variable "nameserver" {
  description = "DNS nameservers (legacy)"
  type        = string
  default     = ""
}

variable "ci_user" {
  description = "Cloud-init username (legacy)"
  type        = string
  default     = ""
}
