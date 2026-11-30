output "vm_name" {
  value = google_compute_instance.vm.name
}

output "zone" {
  value = google_compute_instance.vm.zone
}

output "machine_type" {
  value = google_compute_instance.vm.machine_type
}

output "internal_ip" {
  value = google_compute_instance.vm.network_interface[0].network_ip
}

output "public_ip" {
  value = try(google_compute_instance.vm.network_interface[0].access_config[0].nat_ip, "")
}
