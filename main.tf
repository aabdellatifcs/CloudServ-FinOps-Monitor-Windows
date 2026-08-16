##############################################
# CloudServ OCI FinOps Monitor - Windows VM
# Terraform configuration for OCI deployment
##############################################

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 5.0.0"
    }
  }
}

provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.fingerprint
  private_key_path = var.private_key_path
  region           = var.region
}

# Look up the latest Windows Server platform image available in the region
data "oci_core_images" "windows" {
  compartment_id           = var.compartment_id
  operating_system         = "Windows"
  operating_system_version = var.windows_version
  shape                    = var.instance_shape
  sort_by                  = "TIMECREATED"
  sort_order                = "DESC"
}

# Availability domain to launch into
data "oci_identity_availability_domain" "ad" {
  compartment_id = var.tenancy_ocid
  ad_number      = var.availability_domain_number
}

resource "oci_core_instance" "finops_vm" {
  compartment_id      = var.compartment_id
  availability_domain = data.oci_identity_availability_domain.ad.name
  display_name        = var.instance_display_name
  shape                = var.instance_shape

  shape_config {
    ocpus         = var.instance_ocpus
    memory_in_gbs = var.instance_memory_gb
  }

  create_vnic_details {
    subnet_id        = var.subnet_id
    assign_public_ip = var.assign_public_ip
    display_name     = "${var.instance_display_name}-vnic"
    hostname_label   = var.instance_hostname_label
  }

  source_details {
    source_type = "image"
    source_id   = data.oci_core_images.windows.images[0].id
    boot_volume_size_in_gbs = var.boot_volume_size_gb
  }

  # OCI's Windows platform images run this PowerShell payload via the
  # Oracle Cloud Agent bootstrap service on first boot (equivalent of
  # cloud-init user_data on Linux images).
  metadata = {
    user_data = base64encode(templatefile("${path.module}/scripts/bootstrap.ps1", {
      app_repo_url = var.app_repo_url
      app_port     = var.app_port
    }))
  }

  agent_config {
    is_management_disabled = false
    is_monitoring_disabled = false

    plugins_config {
      name          = "Compute Instance Run Command"
      desired_state = "ENABLED"
    }
    plugins_config {
      name          = "Bastion"
      desired_state = "ENABLED"
    }
  }

  freeform_tags = {
    "Project"                  = "OCI-FinOps-Monitor"
    "ManagedBy"                = "Terraform"
    "Owner"                    = "CloudServ"
    "MarketplaceListingId"     = var.mp_listing_id
    "MarketplaceResourceId"    = var.mp_listing_resource_id
    "MarketplaceListingVersion" = var.mp_listing_resource_version
  }
}

# Security list rule opening the Streamlit port (adjust to your own
# network/security posture — this is a simple example for a dedicated subnet)
resource "oci_core_security_list" "finops_seclist" {
  count          = var.manage_security_list ? 1 : 0
  compartment_id = var.compartment_id
  vcn_id         = var.vcn_id
  display_name   = "${var.instance_display_name}-seclist"

  ingress_security_rules {
    protocol = "6" # TCP
    source   = var.allowed_cidr_block
    tcp_options {
      min = var.app_port
      max = var.app_port
    }
  }

  ingress_security_rules {
    protocol = "6" # TCP - RDP
    source   = var.allowed_cidr_block
    tcp_options {
      min = 3389
      max = 3389
    }
  }

  egress_security_rules {
    protocol    = "all"
    destination = "0.0.0.0/0"
  }
}
