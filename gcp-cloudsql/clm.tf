# Shared CLM skeleton: the same file in every folder.
# - CLM passes its Google Cloud account values as variables (and -var project=...).
# - CLM also writes the account key into the work folder as a JSON file; use it
#   when var.path is empty.
# - required_providers lives in feature.tf, the file name CLM uses for it.

variable "gcp_projectid" {
  type    = string
  default = ""
}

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

variable "region" {
  description = "Google Cloud region"
  type        = string
  default     = "europe-west1"
}

locals {
  key_files = [
    for f in fileset(path.module, "*.json") : "${path.module}/${f}"
    if try(jsondecode(file("${path.module}/${f}")).private_key, "") != ""
  ]
  key_file = var.path != "" ? var.path : try(local.key_files[0], "")

  # First non-empty one: CLM's project variable, the project in the key file, var.project.
  project_id = try(coalesce(var.gcp_projectid, try(jsondecode(file(local.key_file)).project_id, ""), var.project), null)
}

provider "google" {
  project     = local.project_id
  credentials = local.key_file != "" ? file(local.key_file) : null
  region      = var.region
}
