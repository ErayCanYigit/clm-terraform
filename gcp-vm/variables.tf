# Inputs for the request form. Values are kept as short codes so the CLM form
# can offer them as drop-down lists.

variable "name_prefix" {
  description = "VM name prefix"
  type        = string
  default     = "clm-vm"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,29}[a-z0-9]$", var.name_prefix))
    error_message = "Use 3-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "os_image" {
  description = "Operating system: debian-12, ubuntu-24.04, rocky-9, rhel-9, windows-2022"
  type        = string
  default     = "debian-12"

  validation {
    condition     = contains(["debian-12", "ubuntu-24.04", "rocky-9", "rhel-9", "windows-2022"], var.os_image)
    error_message = "Choose one of: debian-12, ubuntu-24.04, rocky-9, rhel-9, windows-2022."
  }
}

variable "vcpu" {
  description = "Number of vCPUs: 2, 4, 8 or 16"
  type        = number
  default     = 2

  validation {
    condition     = contains([2, 4, 8, 16], var.vcpu)
    error_message = "Choose 2, 4, 8 or 16 vCPUs."
  }
}

variable "memory_gb" {
  description = "Memory in GB: 4, 8, 16, 32 or 64"
  type        = number
  default     = 4

  validation {
    condition     = contains([4, 8, 16, 32, 64], var.memory_gb)
    error_message = "Choose 4, 8, 16, 32 or 64 GB."
  }
}

variable "disk_type" {
  description = "Boot disk type: pd-standard, pd-balanced or pd-ssd"
  type        = string
  default     = "pd-balanced"

  validation {
    condition     = contains(["pd-standard", "pd-balanced", "pd-ssd"], var.disk_type)
    error_message = "Choose pd-standard, pd-balanced or pd-ssd."
  }
}

variable "disk_size_gb" {
  description = "Boot disk size in GB (20-1000; Windows needs at least 50)"
  type        = number
  default     = 30

  validation {
    condition     = var.disk_size_gb >= 20 && var.disk_size_gb <= 1000
    error_message = "Disk size must be between 20 and 1000 GB."
  }
}

variable "zone" {
  description = "Zone: europe-west1-b, europe-west1-c or europe-west1-d"
  type        = string
  default     = "europe-west1-b"

  validation {
    condition     = contains(["europe-west1-b", "europe-west1-c", "europe-west1-d"], var.zone)
    error_message = "Choose europe-west1-b, europe-west1-c or europe-west1-d."
  }
}

variable "public_ip" {
  description = "Give the VM a public IP address: yes or no"
  type        = string
  default     = "no"

  validation {
    condition     = contains(["yes", "no"], var.public_ip)
    error_message = "Choose yes or no."
  }
}

variable "network" {
  description = "VPC network the VM joins"
  type        = string
  default     = "default"
}
