resource "random_id" "suffix" {
  byte_length = 3
}

locals {
  name     = "${var.name_prefix}-${random_id.suffix.hex}"
  is_mysql = substr(var.database_version, 0, 5) == "MYSQL"
}

resource "google_sql_database_instance" "db" {
  name                = local.name
  region              = var.location
  database_version    = var.database_version
  deletion_protection = false

  settings {
    tier              = var.tier
    edition           = "ENTERPRISE"
    availability_type = var.availability
    disk_type         = "PD_SSD"
    disk_size         = var.disk_size_gb

    ip_configuration {
      ipv4_enabled = true
    }

    backup_configuration {
      enabled                        = true
      binary_log_enabled             = local.is_mysql ? true : null
      point_in_time_recovery_enabled = local.is_mysql ? null : true
    }

    user_labels = {
      created-by = "bigfix-clm"
    }
  }
}

resource "google_sql_database" "app" {
  name     = var.database_name
  instance = google_sql_database_instance.db.name
}

# Application user. Its password goes to Secret Manager, never to the CLM output.
resource "random_password" "app" {
  length  = 24
  special = false
}

resource "google_sql_user" "app" {
  name     = "appuser"
  instance = google_sql_database_instance.db.name
  password = random_password.app.result
}

resource "google_secret_manager_secret" "app" {
  secret_id = "${local.name}-appuser-password"

  replication {
    auto {}
  }

  labels = {
    created-by = "bigfix-clm"
  }
}

resource "google_secret_manager_secret_version" "app" {
  secret      = google_secret_manager_secret.app.id
  secret_data = random_password.app.result
}
