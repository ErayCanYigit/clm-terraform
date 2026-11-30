# Inputs for the request form. A contains([...]) list becomes a drop-down list in CLM.

variable "name_prefix" {
  description = "Cluster name prefix"
  type        = string
  default     = "clm-gke"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,29}[a-z0-9]$", var.name_prefix))
    error_message = "Use 3-31 characters: lowercase letters, digits and hyphens, starting with a letter."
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

variable "node_count" {
  description = "Number of nodes: 1, 2 or 3"
  type        = number
  default     = 1

  validation {
    condition     = contains([1, 2, 3], var.node_count)
    error_message = "Choose 1, 2 or 3."
  }
}

variable "machine_type" {
  description = "Node machine type: e2-standard-2, e2-standard-4 or e2-standard-8"
  type        = string
  default     = "e2-standard-2"

  validation {
    condition     = contains(["e2-standard-2", "e2-standard-4", "e2-standard-8"], var.machine_type)
    error_message = "Choose e2-standard-2, e2-standard-4 or e2-standard-8."
  }
}

variable "node_disk_gb" {
  description = "Node disk size in GB: 30, 50 or 100"
  type        = number
  default     = 50

  validation {
    condition     = contains([30, 50, 100], var.node_disk_gb)
    error_message = "Choose 30, 50 or 100."
  }
}

variable "release_channel" {
  description = "Release channel: REGULAR, STABLE or RAPID"
  type        = string
  default     = "REGULAR"

  validation {
    condition     = contains(["REGULAR", "STABLE", "RAPID"], var.release_channel)
    error_message = "Choose REGULAR, STABLE or RAPID."
  }
}
