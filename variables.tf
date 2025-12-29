variable "instance_count" {
    type = number
    description = "instance count"
}

variable "port" { # not in use I think. db is not exposed at all
    type = number
    description = "external port ig"
}

variable "image" {
  type = string
  description = "docker image to use for the container"
}

variable "network_name" {
    type = string
    description = "network name"
}

variable "labels_map" {
    type = map(string)
    description = "A collection of key-value elements, for each created 'labels' nexted block in each container resource"
    default = {} # could that mean "no elements to create a nested block from" and will just result in no nested blocks? would be great instead of an error :,)
}

variable "port_mappings_list" {
  type = list(object({
    internal = number
    external = number
  }))
  description = "List of port mappings"
  default     = []
}