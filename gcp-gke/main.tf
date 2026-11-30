resource "random_id" "suffix" {
  byte_length = 3
}

# Zonal Standard cluster on the default network; the node pool is defined inline
# so the cluster comes up in one step.
resource "google_container_cluster" "gke" {
  name                = "${var.name_prefix}-${random_id.suffix.hex}"
  location            = var.zone
  network             = "default"
  initial_node_count  = var.node_count
  deletion_protection = false

  release_channel {
    channel = var.release_channel
  }

  node_config {
    machine_type = var.machine_type
    disk_type    = "pd-balanced"
    disk_size_gb = var.node_disk_gb
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]

    labels = {
      created-by = "bigfix-clm"
    }
  }

  resource_labels = {
    created-by = "bigfix-clm"
  }
}
