output "application_url" {
  description = "URL to access the running Flask web application."
  value       = "http://localhost:${var.external_port}"
}

output "flask_container_name" {
  description = "The name of the running Flask application container."
  value       = docker_container.flask_app.name
}

output "database_container_name" {
  description = "The name of the running MySQL database container."
  value       = docker_container.mysql_db.name
}