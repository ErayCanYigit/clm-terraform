output "instance_name" {
  value = google_sql_database_instance.db.name
}

output "connection_name" {
  value = google_sql_database_instance.db.connection_name
}

output "public_ip" {
  value = google_sql_database_instance.db.public_ip_address
}

output "database" {
  value = google_sql_database.app.name
}

output "user" {
  value = google_sql_user.app.name
}

output "password_secret" {
  description = "Secret Manager secret that holds the appuser password"
  value       = google_secret_manager_secret.app.secret_id
}
