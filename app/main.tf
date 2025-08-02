# Configure the Terraform Docker Provider
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.1"
    }
  }
}

# 1. Setup an Isolated Docker network
resource "docker_network" "private_network" {
  name = "flask-mysql-network"
}

# 2. Create the MySQL Docker container using the mysql:8.0 image
resource "docker_container" "mysql_db" {
  name  = "mysql-database" # This name is used as the hostname by the app
  image = "mysql:8.0"

  #Ensure that any proper environment variables are set [cite: 20]
  # These values MUST MATCH your db_config.py file
  env = [
    "MYSQL_ROOT_PASSWORD=rootpass", # Hardcoded to match db_config.py
    "MYSQL_DATABASE=flaskdb",       # Hardcoded to match db_config.py
    "MYSQL_USER=admin",             # Hardcoded to match db_config.py
    "MYSQL_PASSWORD=rootpass"       # Required to create the new user
  ]
  
  networks_advanced {
    name = docker_network.private_network.name
  }
}

# 3. Create a Docker Image for the Python Flask Application [cite: 22]
resource "docker_image" "flask_app_image" {
  name = "flask-list-app:latest"
  build {
    context = "${path.cwd}/app"
  }
}

# 4. Create a Docker container for the Python Flask App [cite: 22]
resource "docker_container" "flask_app" {
  name  = "flask-web-server"
  image = docker_image.flask_app_image.image_id

  restart = "unless-stopped"

  #Ensure that there is a port forward for internal testing [cite: 25]
  ports {
    internal = 5000
    external = var.external_port
  }

  # Ensure that the necessary Config file is mounted [cite: 24]
  # This mounts your entire 'config' directory into the container
  volumes {
    host_path      = "${path.cwd}/config"
    container_path = "/app/config"
    read_only      = true
  }

  #Use the same network for all the containers [cite: 23]
  networks_advanced {
    name = docker_network.private_network.name
  }

  depends_on = [docker_container.mysql_db]
}