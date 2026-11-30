# Inputs for the request form. A contains([...]) list becomes a drop-down list in CLM.

variable "name_prefix" {
  description = "Instance name prefix"
  type        = string
  default     = "clm-sql"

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

variable "database_version" {
  description = "Database engine: POSTGRES_16, POSTGRES_15 or MYSQL_8_0"
  type        = string
  default     = "POSTGRES_16"

  validation {
    condition     = contains(["POSTGRES_16", "POSTGRES_15", "MYSQL_8_0"], var.database_version)
    error_message = "Choose POSTGRES_16, POSTGRES_15 or MYSQL_8_0."
  }
}

variable "tier" {
  description = "Machine size: db-f1-micro, db-g1-small, db-custom-1-3840, db-custom-2-7680 or db-custom-4-15360"
  type        = string
  default     = "db-f1-micro"

  validation {
    condition     = contains(["db-f1-micro", "db-g1-small", "db-custom-1-3840", "db-custom-2-7680", "db-custom-4-15360"], var.tier)
    error_message = "Choose db-f1-micro, db-g1-small, db-custom-1-3840, db-custom-2-7680 or db-custom-4-15360."
  }
}

variable "disk_size_gb" {
  description = "Disk size in GB: 10, 20, 50 or 100"
  type        = number
  default     = 10

  validation {
    condition     = contains([10, 20, 50, 100], var.disk_size_gb)
    error_message = "Choose 10, 20, 50 or 100."
  }
}

variable "availability" {
  description = "Availability: ZONAL (single zone) or REGIONAL (high availability)"
  type        = string
  default     = "ZONAL"

  validation {
    condition     = contains(["ZONAL", "REGIONAL"], var.availability)
    error_message = "Choose ZONAL or REGIONAL."
  }
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = "appdb"

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{1,30}$", var.database_name))
    error_message = "Use 2-31 characters: lowercase letters, digits and underscores, starting with a letter."
  }
}
