# Inputs for the request form. A contains([...]) list becomes a drop-down list in CLM.

variable "name_prefix" {
  description = "Network name prefix"
  type        = string
  default     = "clm-vpc"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,29}[a-z0-9]$", var.name_prefix))
    error_message = "Use 3-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "location" {
  description = "Region: europe-west1 (Belgium), europe-west3 (Frankfurt) or europe-west4 (Netherlands)"
  type        = string
  default     = "europe-west1"

  validation {
    condition     = contains(["europe-west1", "europe-west3", "europe-west4"], var.location)
    error_message = "Choose europe-west1, europe-west3 or europe-west4."
  }
}

variable "subnet_cidr" {
  description = "Subnet IP range: 10.20.0.0/24, 10.30.0.0/24, 10.40.0.0/24 or 10.50.0.0/22"
  type        = string
  default     = "10.20.0.0/24"

  validation {
    condition     = contains(["10.20.0.0/24", "10.30.0.0/24", "10.40.0.0/24", "10.50.0.0/22"], var.subnet_cidr)
    error_message = "Choose 10.20.0.0/24, 10.30.0.0/24, 10.40.0.0/24 or 10.50.0.0/22."
  }
}

variable "cloud_nat" {
  description = "Internet access for VMs without public IP (Cloud NAT): yes or no"
  type        = string
  default     = "yes"

  validation {
    condition     = contains(["yes", "no"], var.cloud_nat)
    error_message = "Choose yes or no."
  }
}

variable "allow_ssh_from_iap" {
  description = "Allow SSH through Google IAP: yes or no"
  type        = string
  default     = "yes"

  validation {
    condition     = contains(["yes", "no"], var.allow_ssh_from_iap)
    error_message = "Choose yes or no."
  }
}
