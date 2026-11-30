output "repository" {
  value = google_artifact_registry_repository.repo.repository_id
}

output "address" {
  description = "Address to push to (Docker) or the repository host for other formats"
  value       = "${var.location}-${lower(var.format) == "docker" ? "docker" : lower(var.format)}.pkg.dev/${google_artifact_registry_repository.repo.project}/${google_artifact_registry_repository.repo.repository_id}"
}
