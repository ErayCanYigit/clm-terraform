# --- Google Cloud account values from CLM (same names CLM uses in its own blueprint files) ---

variable "gcp_projectid" {
  type    = string
  default = ""
}

# CLM passes this one on the command line (-var project=...) when it runs Git code.
variable "project" {
  type    = string
  default = ""
}

variable "path" {
  description = "Path of the service account key file on the CLM server"
  type        = string
  default     = ""
}

variable "googleregion" {
  type    = string
  default = ""
}

variable "gcp_type" {
  type    = string
  default = ""
}

variable "gcp_client_email" {
  type    = string
  default = ""
}

variable "gcp_private_key_id" {
  type      = string
  default   = ""
  sensitive = true
}

variable "gcp_private_key" {
  type      = string
  default   = ""
  sensitive = true
}

# --- Inputs for the request form ---

variable "name_prefix" {
  description = "Name prefix for the resources"
  type        = string
  default     = "clm-git"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,29}[a-z0-9]$", var.name_prefix))
    error_message = "Use 3-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "region" {
  description = "Region: europe-west1 (Belgium), europe-west3 (Frankfurt) or europe-west4 (Netherlands)"
  type        = string
  default     = "europe-west1"

  validation {
    condition     = contains(["europe-west1", "europe-west3", "europe-west4"], var.region)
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

variable "storage_class" {
  description = "Bucket storage class: STANDARD, NEARLINE, COLDLINE or ARCHIVE"
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "NEARLINE", "COLDLINE", "ARCHIVE"], var.storage_class)
    error_message = "Choose STANDARD, NEARLINE, COLDLINE or ARCHIVE."
  }
}
