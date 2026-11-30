resource "random_id" "suffix" {
  byte_length = 3
}

resource "google_artifact_registry_repository" "repo" {
  repository_id = "${var.name_prefix}-${random_id.suffix.hex}"
  location      = var.location
  format        = var.format
  description   = "Created by BigFix CLM"

  labels = {
    created-by = "bigfix-clm"
  }
}
