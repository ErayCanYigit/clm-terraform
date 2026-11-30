output "cluster_name" {
  value = google_container_cluster.gke.name
}

output "zone" {
  value = google_container_cluster.gke.location
}

output "endpoint" {
  value = google_container_cluster.gke.endpoint
}

output "get_credentials" {
  description = "Command that sets up kubectl for this cluster"
  value       = "gcloud container clusters get-credentials ${google_container_cluster.gke.name} --zone ${google_container_cluster.gke.location}"
}
