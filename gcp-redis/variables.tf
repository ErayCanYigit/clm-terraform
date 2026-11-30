# Inputs for the request form. A contains([...]) list becomes a drop-down list in CLM.

variable "name_prefix" {
  description = "Instance name prefix"
  type        = string
  default     = "clm-redis"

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

variable "tier" {
  description = "Tier: BASIC (single node) or STANDARD_HA (with replica)"
  type        = string
  default     = "BASIC"

  validation {
    condition     = contains(["BASIC", "STANDARD_HA"], var.tier)
    error_message = "Choose BASIC or STANDARD_HA."
  }
}

variable "memory_size_gb" {
  description = "Memory in GB: 1, 2, 5 or 10"
  type        = number
  default     = 1

  validation {
    condition     = contains([1, 2, 5, 10], var.memory_size_gb)
    error_message = "Choose 1, 2, 5 or 10."
  }
}

variable "redis_version" {
  description = "Redis version: REDIS_7_2, REDIS_7_0 or REDIS_6_X"
  type        = string
  default     = "REDIS_7_2"

  validation {
    condition     = contains(["REDIS_7_2", "REDIS_7_0", "REDIS_6_X"], var.redis_version)
    error_message = "Choose REDIS_7_2, REDIS_7_0 or REDIS_6_X."
  }
}
