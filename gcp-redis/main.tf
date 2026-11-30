resource "random_id" "suffix" {
  byte_length = 3
}

# Memorystore for Redis on the default network.
resource "google_redis_instance" "redis" {
  name               = "${var.name_prefix}-${random_id.suffix.hex}"
  region             = var.location
  tier               = var.tier
  memory_size_gb     = var.memory_size_gb
  redis_version      = var.redis_version
  authorized_network = "default"

  labels = {
    created-by = "bigfix-clm"
  }
}
