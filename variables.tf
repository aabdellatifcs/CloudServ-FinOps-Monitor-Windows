##############################################
# Authentication / provider variables
##############################################

variable "tenancy_ocid" {
  description = "OCID of your OCI tenancy"
  type        = string
}

variable "user_ocid" {
  description = "OCID of the OCI user used by Terraform"
  type        = string
}

variable "fingerprint" {
  description = "Fingerprint of the API signing key"
  type        = string
}

variable "private_key_path" {
  description = "Local path to the API signing private key (.pem)"
  type        = string
}

variable "region" {
  description = "OCI region, e.g. me-jeddah-1, me-dubai-1, us-ashburn-1"
  type        = string
}

##############################################
# Hidden Marketplace variables
# Injected automatically by Oracle Cloud Marketplace / Resource Manager
# at deploy time — not shown to or filled in by the customer.
##############################################

variable "mp_listing_id" {
  description = "Marketplace Listing ID (injected by Marketplace)"
  type        = string
  default     = ""
}

variable "mp_listing_resource_id" {
  description = "Marketplace Listing Resource ID (injected by Marketplace)"
  type        = string
  default     = ""
}

variable "mp_listing_resource_version" {
  description = "Marketplace Listing package version (injected by Marketplace)"
  type        = string
  default     = ""
}

##############################################
# Compartment / networking
##############################################

variable "compartment_id" {
  description = "OCID of the compartment to deploy into"
  type        = string
}

variable "vcn_id" {
  description = "OCID of the VCN the subnet belongs to"
  type        = string
}

variable "subnet_id" {
  description = "OCID of the subnet to launch the VM into"
  type        = string
}

variable "assign_public_ip" {
  description = "Whether to assign a public IP to the VM"
  type        = bool
  default     = true
}

variable "allowed_cidr_block" {
  description = "CIDR block allowed to reach RDP (3389) and the app port"
  type        = string
  default     = "0.0.0.0/0" # tighten this to your office/VPN CIDR before applying
}

variable "manage_security_list" {
  description = "Whether Terraform should create/manage a security list for this VM"
  type        = bool
  default     = true
}

##############################################
# Compute instance
##############################################

variable "instance_display_name" {
  description = "Display name for the Windows VM"
  type        = string
  default     = "cloudserv-finops-monitor"
}

variable "instance_hostname_label" {
  description = "Hostname label for the VNIC"
  type        = string
  default     = "finops-monitor"
}

variable "instance_shape" {
  description = "OCI compute shape"
  type        = string
  default     = "VM.Standard.E5.Flex"
}

variable "instance_ocpus" {
  description = "Number of OCPUs (flex shapes only)"
  type        = number
  default     = 2
}

variable "instance_memory_gb" {
  description = "Memory in GB (flex shapes only)"
  type        = number
  default     = 16
}

variable "boot_volume_size_gb" {
  description = "Boot volume size in GB"
  type        = number
  default     = 100
}

variable "availability_domain_number" {
  description = "AD number to launch into (1, 2, or 3 depending on region)"
  type        = number
  default     = 1
}

variable "windows_version" {
  description = "Windows Server version for the platform image"
  type        = string
  default     = "Server 2022 Standard"
}

##############################################
# Application
##############################################

variable "app_repo_url" {
  description = "Git URL or archive URL to pull the FinOps Monitor application code from"
  type        = string
  default     = "https://github.com/aabdellatifcs/CloudServ-FinOps-Monitor-Windows.git"
}

variable "app_port" {
  description = "Port the Streamlit dashboard listens on"
  type        = number
  default     = 8501
}
