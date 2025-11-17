terraform {
  backend "s3" {
    # MinIO backend - same for all environments, separated by workspace
    bucket = "terraform-state"
    key    = "proxmox/terraform.tfstate"
    region = "us-east-1"
    
    # MinIO endpoint (new format)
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
