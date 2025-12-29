output "container_ip" {
  description = "IP of the docker container"
  value = docker_container.simplenginx_c[*].network_data[0].ip_address #gets internal ip address of the container (inside it's network)
}

output "container_port" {
    description = "Exposed port of the docker container"
    value = docker_container.simplenginx_c[*].ports[0].external
}

output "container_name" {
    description = "c name for me"
    value = docker_container.simplenginx_c[*].name 
}