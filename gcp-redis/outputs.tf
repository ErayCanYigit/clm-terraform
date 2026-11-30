output "instance_name" {
  value = google_redis_instance.redis.name
}

output "host" {
  value = google_redis_instance.redis.host
}

output "port" {
  value = google_redis_instance.redis.port
}
