resource "random_id" "suffix" {
  byte_length = 3
}

locals {
  name = "${var.name_prefix}-${random_id.suffix.hex}"

  images = {
    "debian-12"    = "debian-cloud/debian-12"
    "ubuntu-24.04" = "ubuntu-os-cloud/ubuntu-2404-lts-amd64"
    "rocky-9"      = "rocky-linux-cloud/rocky-linux-9"
    "rhel-9"       = "rhel-cloud/rhel-9"
    "windows-2022" = "windows-cloud/windows-2022"
  }

  # E2 custom machine type: any even vCPU count with 0.5-8 GB memory per vCPU.
  machine_type = "e2-custom-${var.vcpu}-${var.memory_gb * 1024}"
}

resource "google_compute_instance" "vm" {
  name         = local.name
  zone         = var.zone
  machine_type = local.machine_type

  boot_disk {
    auto_delete = true

    initialize_params {
      image = local.images[var.os_image]
      type  = var.disk_type
      size  = var.disk_size_gb
    }
  }

  network_interface {
    network = var.network

    dynamic "access_config" {
      for_each = var.public_ip == "yes" ? [1] : []
      content {}
    }
  }

  labels = {
    created-by = "bigfix-clm"
    os         = replace(var.os_image, ".", "-")
  }

  allow_stopping_for_update = true

  lifecycle {
    precondition {
      condition     = var.memory_gb >= var.vcpu * 0.5 && var.memory_gb <= var.vcpu * 8
      error_message = "Memory must be between 0.5 and 8 GB per vCPU (for example 2 vCPU: 4-16 GB, 16 vCPU: 8-64 GB)."
    }
    precondition {
      condition     = var.os_image != "windows-2022" || var.disk_size_gb >= 50
      error_message = "Windows needs a boot disk of at least 50 GB."
    }
  }
}
