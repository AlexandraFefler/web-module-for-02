terraform { 
  required_providers {
    docker = {
      source  = "abh80/docker"
      version = "1.0.1"
    }
  }

  required_version = ">= 1.5.0"
}

# provider "docker" {
#     # using an docker engine exposed endpoint for tf to communicate with the docker engine 
#     # this is specific for cmd, powershell, git bash (windows related)
#     host = "npipe:////./pipe/docker_engine" 
# }

################ Provider docker specs shouldn't be here - ###################################################
################ it should be mentioned only at the root module which will call upon this child module #######

resource "docker_container" "simplenginx_c" {
    count = var.instance_count
    name  = "${terraform.workspace}-web-c-${count.index}"
    image = var.image
    # image = "nginx@sha256:32911655ea392c6291420ae920e398285c43cec129166e421a518c497be0a942"
    # image = "nginx"

    dynamic labels {
      for_each = var.labels_map
      content {
        label = labels.key # will take env for first nested block, then component for second nested block
        value = labels.value # will take whatever terraform.workspace is for first nested block (dev/staging/prod), then the string we specified in the module usage in root for second nested block (web/app/db)
      }
    }

    dynamic "ports" {
      for_each = var.port_mappings_list
      content {
        internal = ports.value.internal
        external = ports.value.external + count.index
      }
    }

    # ports {
    #   internal = "80"
    #   external = var.port + count.index
    # }

    networks_advanced {
    name = var.network_name
    }

    # check if works later 
    lifecycle {
      precondition {
        condition = (
          var.instance_count == 0 ||
          length(var.port_mappings_list) == 0 ||
          (
            var.port_mappings_list[0].external + (var.instance_count - 1)
            <=
            var.port_mappings_list[0].external + 99
          )
        )

        error_message = "instance_count is too high for the allocated 100-port block based on port_mappings_list[0].external. Keep instance_count <= 100 (or <= 99 if you want indices 0-98 only)."
      }
      postcondition {
      condition     = length(self.network_data) > 0 && self.network_data[0].ip_address != ""
      error_message = "Container did not receive an IP address on the attached Docker network."
      }
      ignore_changes = [ 
      image,
      network_mode,
     ]
  }
}