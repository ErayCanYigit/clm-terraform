# Inputs for the request form. A contains([...]) list becomes a drop-down list in CLM.

variable "name_prefix" {
  description = "Repository name prefix"
  type        = string
  default     = "clm-repo"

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

variable "format" {
  description = "Package format: DOCKER, MAVEN, NPM or PYTHON"
  type        = string
  default     = "DOCKER"

  validation {
    condition     = contains(["DOCKER", "MAVEN", "NPM", "PYTHON"], var.format)
    error_message = "Choose DOCKER, MAVEN, NPM or PYTHON."
  }
}
