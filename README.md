# Terraform Multi-VM Proxmox Deployment

Production-ready Terraform configuration for managing multiple virtual machines on Proxmox with MinIO remote state backend and secure credential management.

[![Terraform](https://img.shields.io/badge/Terraform-1.0+-623CE4?logo=terraform)](https://www.terraform.io/)
[![Proxmox](https://img.shields.io/badge/Proxmox-VE-E57000?logo=proxmox)](https://www.proxmox.com/)
[![MinIO](https://img.shields.io/badge/MinIO-Remote_State-C72E49?logo=minio)](https://min.io/)

---

## 📋 Table of Contents

- [Features](#-features)
- [Architecture](#-architecture)
- [Prerequisites](#-prerequisites)
- [Quick Start](#-quick-start)
- [Project Structure](#-project-structure)
- [Configuration](#-configuration)
- [Usage](#-usage)
- [State Management](#-state-management)
- [Security Best Practices](#-security-best-practices)
- [Troubleshooting](#-troubleshooting)
- [Contributing](#-contributing)

---

## ✨ Features

- **Multi-VM Deployment**: Deploy and manage multiple VMs per environment from a single configuration
- **Remote State Backend**: MinIO (S3-compatible) backend for centralized state management
- **Environment Isolation**: Separate workspaces for dev, pre-production, and production
- **Secure Credential Management**: Credentials stored separately and never committed to version control
- **Automated Deployment**: Bash script for streamlined deployments with safety checks
- **Cloud-Init Integration**: Automated VM provisioning with cloud-init
- **Flexible Networking**: Support for multiple network interfaces and VLAN tagging
- **Customizable Resources**: Per-VM configuration for CPU, memory, disk, and storage pools

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Terraform Workspace                      │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐              │
│  │   dev    │    │   pre    │    │   prod   │              │
│  └────┬─────┘    └────┬─────┘    └────┬─────┘              │
│       │               │               │                      │
│       └───────────────┴───────────────┘                      │
│                       │                                      │
│                  ┌────▼─────┐                               │
│                  │ MinIO S3 │  (Remote State Backend)       │
│                  └────┬─────┘                               │
└───────────────────────┼──────────────────────────────────────┘
                        │
                  ┌─────▼──────┐
                  │  Proxmox   │
                  │  Cluster   │
                  └────────────┘
```

**State Separation**: Each environment (dev/pre/prod) uses Terraform workspaces to maintain isolated state within a single MinIO bucket.

---

## 📦 Prerequisites

### Required Software

- **Terraform**: `>= 1.0.0` ([Install Guide](https://developer.hashicorp.com/terraform/downloads))
- **Bash**: `>= 4.0` (for deployment script)
- **Git**: For version control

### Required Infrastructure

- **Proxmox VE**: `>= 7.0` with API access
- **MinIO Server**: S3-compatible storage for Terraform state
- **Cloud-Init Templates**: Pre-configured templates on Proxmox

### Required Credentials

- Proxmox API token with sufficient permissions
- MinIO access key and secret key
- SSH access to Proxmox hosts (optional)

---

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone <repository-url>
cd terraform
```

### 2. Configure MinIO Credentials

Create `.minio-credentials` file (this file is gitignored):

```bash
cat > .minio-credentials << 'EOF'
# MinIO credentials for Terraform backend
MINIO_ACCESS_KEY="your-minio-access-key"
MINIO_SECRET_KEY="your-minio-secret-key"
EOF

chmod 600 .minio-credentials
```

### 3. Configure Environment Credentials

Create credentials file for your environment (e.g., `dev-credentials.tfvars`):

```bash
cat > dev-credentials.tfvars << 'EOF'
# Proxmox API credentials
pm_api_url          = "https://proxmox.example.com:8006/api2/json"
pm_api_token_id     = "terraform@pam!token"
pm_api_token_secret = "your-proxmox-api-token-secret"
pm_tls_insecure     = true

# Cloud-init password
ci_password = "secure-password-here"
EOF

chmod 600 dev-credentials.tfvars
```

### 4. Configure VMs

Edit `dev.tfvars` to define your VMs:

```hcl
vms = [
  {
    name             = "dev-web-01"
    target_node      = "px1"
    template_name    = "cloudinit-debian-12"
    storage_pool     = "local-zfs"
    vm_cores         = 4
    vm_memory        = 8192
    disk_size        = "30G"
    disk_format      = "raw"
    vm_ip            = "10.0.1.10"
    gateway          = "10.0.1.1"
    subnet_mask      = "24"
    nameserver       = "8.8.8.8 8.8.4.4"
    ci_user          = "admin"
    automatic_reboot = true
  }
]
```

### 5. Initialize and Deploy

```bash
# Make deploy script executable
chmod +x deploy.sh

# Initialize Terraform
./deploy.sh dev init

# Review planned changes
./deploy.sh dev plan

# Apply configuration
./deploy.sh dev apply
```

---

## 📁 Project Structure

```
.
├── backend.tf                    # MinIO S3 backend configuration
├── providers.tf                  # Terraform and Proxmox provider config
├── main.tf                       # VM resource definitions
├── variables.tf                  # Variable declarations
├── outputs.tf                    # Output definitions
├── deploy.sh                     # Deployment automation script
│
├── dev.tfvars                    # Development environment config
├── pre.tfvars                    # Pre-production environment config
├── prod.tfvars                   # Production environment config
│
├── .minio-credentials           # MinIO credentials (gitignored)
├── dev-credentials.tfvars       # Dev Proxmox credentials (gitignored)
├── pre-credentials.tfvars       # Pre Proxmox credentials (gitignored)
├── prod-credentials.tfvars      # Prod Proxmox credentials (gitignored)
│
├── .gitignore                   # Git ignore rules
└── README.md                    # This file
```

## ⚙️ Configuration

### Backend Configuration

The MinIO backend is configured in `backend.tf`:

```hcl
terraform {
  backend "s3" {
    bucket = "terraform-state"
    key    = "proxmox/terraform.tfstate"
    region = "us-east-1"
    
    endpoints = {
      s3 = "https://minio.example.net"
    }
    
    # MinIO-specific settings (required for S3-compatible storage)
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    force_path_style            = true
  }
}
```

**Why these settings are required:**
- `skip_credentials_validation`: MinIO doesn't use AWS IAM for validation
- `skip_metadata_api_check`: No AWS EC2 metadata API available
- `skip_region_validation`: Allows custom region names
- `skip_requesting_account_id`: Skips AWS account ID lookup
- `force_path_style`: Uses path-style URLs for S3-compatible storage

### VM Configuration Options

Each VM in the `vms` list supports the following parameters:

| Parameter | Type | Required | Default | Description |
|-----------|------|----------|---------|-------------|
| `name` | string | ✅ | - | VM name |
| `vmid` | number | ❌ | auto | Proxmox VM ID |
| `target_node` | string | ✅ | - | Proxmox node name |
| `vm_cores` | number | ✅ | - | Number of CPU cores |
| `vm_memory` | number | ✅ | - | Memory in MB |
| `template_name` | string | ✅ | - | Cloud-init template |
| `storage_pool` | string | ✅ | - | Storage pool name |
| `disk_size` | string | ✅ | - | Disk size (e.g., "20G") |
| `disk_format` | string | ❌ | "raw" | Disk format (raw/qcow2) |
| `bios` | string | ❌ | "seabios" | BIOS type |
| `automatic_reboot` | bool | ✅ | - | Auto-reboot on changes |
| `vm_ip` | string | ✅ | - | Static IP address |
| `gateway` | string | ✅ | - | Network gateway |
| `subnet_mask` | string | ✅ | - | Subnet mask (CIDR) |
| `nameserver` | string | ✅ | - | DNS servers |
| `cicustom` | string | ❌ | vendor config | Cloud-init custom config |
| `ci_user` | string | ✅ | - | Cloud-init username |
| `networks` | list(object) | ❌ | vmbr0 | Network interfaces |

### Network Configuration

Multi-network example:

```hcl
vms = [
  {
    name = "multi-nic-vm"
    # ... other parameters ...
    networks = [
      {
        bridge = "vmbr0"
        model  = "virtio"
        tag    = -1  # No VLAN tag
      },
      {
        bridge = "vmbr1"
        model  = "virtio"
        tag    = 100  # VLAN 100
      }
    ]
  }
]
```

---

## 🎯 Usage

### Deployment Script

The `deploy.sh` script provides a simplified interface for Terraform operations:

```bash
./deploy.sh <environment> <action> [options]
```

**Environments**: `dev`, `pre`, `prod`

**Actions**:
- `init` - Initialize Terraform and create workspace
- `plan` - Show execution plan
- `apply` - Apply changes (with confirmation)
- `destroy` - Destroy resources (with confirmation)
- `show` - Show current state
- `output` - Show output values

### Common Workflows

#### Deploy New Environment

```bash
# Initialize
./deploy.sh dev init

# Review changes
./deploy.sh dev plan

# Apply
./deploy.sh dev apply
```

#### Update Existing Infrastructure

```bash
# Review changes
./deploy.sh prod plan

# Apply with auto-approval
./deploy.sh prod apply --auto-approve
```

#### Destroy Resources

```bash
# Destroy environment (requires 'yes' confirmation)
./deploy.sh dev destroy
```

#### View Outputs

```bash
# Show all outputs
./deploy.sh prod output

# Show specific output
./deploy.sh prod output | grep vm_ips
```

### Manual Terraform Commands

If you prefer using Terraform directly:

```bash
# Load MinIO credentials
source .minio-credentials
export AWS_ACCESS_KEY_ID="$MINIO_ACCESS_KEY"
export AWS_SECRET_ACCESS_KEY="$MINIO_SECRET_KEY"

# Initialize
terraform init

# Select workspace
terraform workspace select dev

# Plan
terraform plan -var-file="dev.tfvars" -var-file="dev-credentials.tfvars"

# Apply
terraform apply -var-file="dev.tfvars" -var-file="dev-credentials.tfvars"
```

---

## 🗄️ State Management

### Workspace Strategy

This project uses **Terraform workspaces** for environment isolation:

```
MinIO Bucket: terraform-state
├── dev/
│   └── proxmox/terraform.tfstate
├── pre/
│   └── proxmox/terraform.tfstate
└── prod/
    └── proxmox/terraform.tfstate
```

### State Operations

```bash
# List workspaces
terraform workspace list

# Show current workspace
terraform workspace show

# Switch workspace
terraform workspace select prod

# Create new workspace
terraform workspace new staging
```

### State Backup

Although MinIO maintains state, consider periodic backups:

```bash
# Pull current state
terraform state pull > backup-$(date +%Y%m%d).tfstate

# Store securely
aws s3 cp backup-*.tfstate s3://backup-bucket/terraform-states/
```

---

## 🔒 Security Best Practices

### Credential Management

1. **Never commit credentials**: All credential files are gitignored
2. **Use restrictive permissions**:
   ```bash
   chmod 600 .minio-credentials
   chmod 600 *-credentials.tfvars
   ```
3. **Rotate credentials regularly**: Update API tokens and passwords periodically
4. **Use Proxmox API tokens**: Prefer API tokens over username/password authentication

### Access Control

1. **MinIO Bucket Policies**: Restrict access to terraform-state bucket
2. **Proxmox Permissions**: Grant minimum required privileges to API token
3. **Network Segmentation**: Use VLANs for environment isolation

### Sensitive Data

Variables marked as `sensitive = true`:
- `pm_api_token_secret`
- `ci_password`

These values are never displayed in Terraform output.

---

## 🐛 Troubleshooting

### Common Issues

#### 1. MinIO Connection Failed

**Error**: `Error configuring S3 Backend: endpoint URL parse error`

**Solution**: 
- Verify MinIO endpoint in `backend.tf`
- Check `.minio-credentials` file exists and contains valid credentials
- Test MinIO connectivity: `curl https://minio.example.net`

#### 2. Workspace Not Found

**Error**: `Workspace "dev" doesn't exist`

**Solution**:
```bash
./deploy.sh dev init
```

#### 3. Proxmox API Authentication Failed

**Error**: `401 authentication failure`

**Solution**:
- Verify credentials in `*-credentials.tfvars`
- Check token hasn't expired
- Verify API token has required permissions

#### 4. IP Address Conflicts

**Error**: VM creation fails with network error

**Solution**:
- Check `vm_ip` values are unique
- Verify IP addresses are in correct subnet
- Ensure gateway and nameserver are reachable

#### 5. Template Not Found

**Error**: `clone template not found`

**Solution**:
- Verify template name matches Proxmox templates
- Check template exists on target node
- Confirm template is a cloud-init template

### Debug Mode

Enable Terraform debug logging:

```bash
export TF_LOG=DEBUG
export TF_LOG_PATH=./terraform-debug.log
./deploy.sh dev plan
```

### Getting Help

1. Check Terraform logs: `./terraform-debug.log`
2. Review Proxmox task logs in web UI
3. Validate configuration: `terraform validate`
4. Check state: `terraform show`

---

## 🤝 Contributing

### Development Workflow

1. Create feature branch
2. Make changes
3. Test in dev environment
4. Submit pull request

### Code Standards

- Use descriptive variable names
- Add comments for complex logic
- Follow HCL formatting: `terraform fmt`
- Validate configuration: `terraform validate`

### Testing

Before submitting:

```bash
# Format code
terraform fmt -recursive

# Validate
terraform validate

# Test plan
./deploy.sh dev plan
```

---

## 📊 Outputs

This configuration provides the following outputs:

### `vm_details`
Complete information about all deployed VMs:
```hcl
{
  "vm-name" = {
    name       = "dev-app"
    ip_address = "10.2.2.101"
    node       = "px4"
    cores      = 2
    memory     = 4096
    disk_size  = "15G"
  }
}
```

### `vm_names`
List of all VM names:
```hcl
["dev-app", "dev-db"]
```

### `vm_ips`
Map of VM names to IP addresses:
```hcl
{
  "dev-app" = "10.2.2.101"
  "dev-db"  = "10.2.2.102"
}
```

### `environment`
Current Terraform workspace:
```hcl
"dev"
```

---

## 📝 License

This project is maintained by **Azka Mustofa**.

---

## 🔗 References

- [Terraform Documentation](https://www.terraform.io/docs)
- [Proxmox Provider Documentation](https://registry.terraform.io/providers/Telmate/proxmox/latest/docs)
- [MinIO Documentation](https://min.io/docs/minio/linux/index.html)
- [Terraform S3 Backend](https://www.terraform.io/docs/language/settings/backends/s3.html)

---

## 📞 Support

For issues and questions:
1. Check the [Troubleshooting](#-troubleshooting) section
2. Review Terraform and Proxmox logs
3. Contact infrastructure team

---

**Maintainer**: Azka Mustofa
