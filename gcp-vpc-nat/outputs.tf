output "network" {
  value = google_compute_network.vpc.name
}

output "subnet" {
  value = google_compute_subnetwork.subnet.name
}

output "region" {
  value = google_compute_subnetwork.subnet.region
}

output "cloud_nat" {
  value = var.cloud_nat == "yes" ? google_compute_router_nat.nat[0].name : "none"
}
