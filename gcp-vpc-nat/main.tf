resource "random_id" "suffix" {
  byte_length = 3
}

locals {
  name = "${var.name_prefix}-${random_id.suffix.hex}"
}

resource "google_compute_network" "vpc" {
  name                    = "${local.name}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  name                     = "${local.name}-subnet"
  region                   = var.location
  network                  = google_compute_network.vpc.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
}

# Traffic between machines inside the subnet.
resource "google_compute_firewall" "internal" {
  name          = "${local.name}-allow-internal"
  network       = google_compute_network.vpc.id
  source_ranges = [var.subnet_cidr]

  allow {
    protocol = "all"
  }
}

resource "google_compute_firewall" "iap_ssh" {
  count         = var.allow_ssh_from_iap == "yes" ? 1 : 0
  name          = "${local.name}-allow-iap-ssh"
  network       = google_compute_network.vpc.id
  source_ranges = ["35.235.240.0/20"]

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }
}

resource "google_compute_router" "router" {
  count   = var.cloud_nat == "yes" ? 1 : 0
  name    = "${local.name}-router"
  region  = var.location
  network = google_compute_network.vpc.id
}

resource "google_compute_router_nat" "nat" {
  count                              = var.cloud_nat == "yes" ? 1 : 0
  name                               = "${local.name}-nat"
  router                             = google_compute_router.router[0].name
  region                             = var.location
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}
