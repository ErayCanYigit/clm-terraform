# Inputs for the request form. A contains([...]) list becomes a drop-down list in CLM.

variable "name_prefix" {
  description = "Bucket name prefix"
  type        = string
  default     = "clm-bucket"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,29}[a-z0-9]$", var.name_prefix))
    error_message = "Use 3-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "location" {
  description = "Location: EU (multi-region), EUROPE-WEST1 (Belgium), EUROPE-WEST3 (Frankfurt) or EUROPE-WEST4 (Netherlands)"
  type        = string
  default     = "EUROPE-WEST1"

  validation {
    condition     = contains(["EU", "EUROPE-WEST1", "EUROPE-WEST3", "EUROPE-WEST4"], var.location)
    error_message = "Choose EU, EUROPE-WEST1, EUROPE-WEST3 or EUROPE-WEST4."
  }
}

variable "storage_class" {
  description = "Storage class: STANDARD, NEARLINE, COLDLINE or ARCHIVE"
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "NEARLINE", "COLDLINE", "ARCHIVE"], var.storage_class)
    error_message = "Choose STANDARD, NEARLINE, COLDLINE or ARCHIVE."
  }
}

variable "versioning" {
  description = "Object versioning: yes or no"
  type        = string
  default     = "no"

  validation {
    condition     = contains(["yes", "no"], var.versioning)
    error_message = "Choose yes or no."
  }
}

variable "delete_after_days" {
  description = "Delete objects after days: 0 (never), 30, 90 or 365"
  type        = number
  default     = 0

  validation {
    condition     = contains([0, 30, 90, 365], var.delete_after_days)
    error_message = "Choose 0, 30, 90 or 365."
  }
}
