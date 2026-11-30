output "zone_name" {
  value = google_dns_managed_zone.zone.name
}

output "dns_name" {
  value = google_dns_managed_zone.zone.dns_name
}

output "name_servers" {
  description = "Name servers to delegate to (public zones)"
  value       = join(", ", google_dns_managed_zone.zone.name_servers)
}
