resource "random_id" "suffix" {
  byte_length = 3
}

resource "google_dns_managed_zone" "zone" {
  name          = "${var.name_prefix}-${random_id.suffix.hex}"
  dns_name      = var.dns_name
  visibility    = var.visibility
  description   = "Created by BigFix CLM"
  force_destroy = true

  dynamic "private_visibility_config" {
    for_each = var.visibility == "private" ? [1] : []
    content {
      networks {
        network_url = "https://www.googleapis.com/compute/v1/projects/${local.project_id}/global/networks/default"
      }
    }
  }

  labels = {
    created-by = "bigfix-clm"
  }
}
