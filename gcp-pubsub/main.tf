resource "random_id" "suffix" {
  byte_length = 3
}

locals {
  name      = "${var.name_prefix}-${random_id.suffix.hex}"
  retention = "${var.retention_days * 86400}s"
}

resource "google_pubsub_topic" "topic" {
  name                       = local.name
  message_retention_duration = local.retention

  labels = {
    created-by = "bigfix-clm"
  }
}

resource "google_pubsub_subscription" "sub" {
  name                       = "${local.name}-sub"
  topic                      = google_pubsub_topic.topic.id
  ack_deadline_seconds       = var.ack_deadline_seconds
  message_retention_duration = local.retention
  enable_message_ordering    = var.message_ordering == "yes"

  # Never expire for lack of activity.
  expiration_policy {
    ttl = ""
  }

  labels = {
    created-by = "bigfix-clm"
  }
}
