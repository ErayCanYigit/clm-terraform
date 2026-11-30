# Inputs for the request form. A contains([...]) list becomes a drop-down list in CLM.

variable "name_prefix" {
  description = "Zone name prefix"
  type        = string
  default     = "clm-dns"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,29}[a-z0-9]$", var.name_prefix))
    error_message = "Use 3-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "dns_name" {
  description = "Domain of the zone, ending with a dot (example: app.internal.)"
  type        = string
  default     = "app.internal."

  validation {
    condition     = can(regex("^([a-z0-9]([a-z0-9-]*[a-z0-9])?\\.)+$", var.dns_name))
    error_message = "Use a lowercase domain that ends with a dot, for example app.internal."
  }
}

variable "visibility" {
  description = "Visibility: private (default network only) or public"
  type        = string
  default     = "private"

  validation {
    condition     = contains(["private", "public"], var.visibility)
    error_message = "Choose private or public."
  }
}
