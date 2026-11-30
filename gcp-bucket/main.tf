resource "random_id" "suffix" {
  byte_length = 3
}

resource "google_storage_bucket" "bucket" {
  name                        = "${var.name_prefix}-${random_id.suffix.hex}"
  location                    = var.location
  storage_class               = var.storage_class
  force_destroy               = true
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = var.versioning == "yes"
  }

  dynamic "lifecycle_rule" {
    for_each = var.delete_after_days > 0 ? [1] : []
    content {
      condition {
        age = var.delete_after_days
      }
      action {
        type = "Delete"
      }
    }
  }

  labels = {
    created-by = "bigfix-clm"
  }
}
