variable "install_dependencies" {
  description = "Whether to install all dependencies in cloud-init"
  type = bool
  default = true
}

variable "cpu_architecture" {
  description = "Cpu architecture, matters only if installing dependenciess is enabled. "
  type        = string
  default     = "amd64"

  validation {
    condition     = contains(["amd64", "arm64"], var.cpu_architecture)
    error_message = "cpu_architecture must be either \"amd64\" or \"arm64\"."
  }
}

variable "load_balancer" {
  description = "Parameters for the reverse proxy"
  type = object({
    server_name = string
    user = object({
      create = bool
      name = string
    })
    frontends = list(object({
      name = string
      backend = string
      protocol = string
      address = string
      port = number
      idle_timeout = optional(string)
      max_connections = optional(number)
      per_packet_load_balancing = optional(bool, false)
    }))
    backends = list(object({
      name = string
      dns_resolution = bool
      connect_timeout = optional(string)
      tcp_health_check = optional(object({
        timeout  = string
        interval = string
        unhealthy_threshold = number
        healthy_threshold = number
      }))
      circuit_breaker = optional(object({
        max_connections = number
        max_pending_requests = number
      }))
      endpoints = list(object({
        address = string
        port    = number
      }))
    }))
  })

  validation {
    condition = alltrue([
      for frontend in var.load_balancer.frontends :
      contains(["tcp", "udp"], frontend.protocol)
    ])
    error_message = "Each frontend's protocol must be either \"tcp\" or \"udp\"."
  }

  validation {
    condition = alltrue([
      for frontend in var.load_balancer.frontends :
      contains([for backend in var.load_balancer.backends : backend.name], frontend.backend)
    ])
    error_message = "Every frontend's \"backend\" must match a name in the backends list."
  }
}