variable "install_dependencies" {
  description = "Whether to install/download application dependencies. "
  type        = bool
}

variable "fluentbit" {
  description = "Fluent-bit configurations"
  sensitive   = true
  type = object({
    metrics = optional(object({
      enabled = bool
      port    = number
    }), {
      enabled = false
      port    = -1
    })
    inputs = object({
      systemd_services = optional(list(object({
        tag     = string
        service = string
      })), [])
      log_files = optional(list(object({
        tag            = string
        path           = string
        read_from_head = bool
      })), [])
    })
    outputs = object({
      forward = optional(object({
        domain    = string
        port      = number
        hostname  = string
        shared_key = string
        ca_cert   = optional(string)
      }))
      opensearch = optional(object({
        host        = string
        port        = number
        index       = string
        daily_index = optional(bool, false)
        retry_limit = optional(number, 20)
        tls = optional(object({
          ca_cert         = optional(string)
          client_cert     = optional(string)
          client_key      = optional(string)
          vhost           = optional(string)
        }), {})
        auth = optional(object({
            basic = optional(object({
              username = string
              password = string
            }))

            aws = optional(object({
              region       = string
              role_arn     = optional(string)
              service_name = optional(string, "es")
            }))
        }), {})
      }))
    })
  })
}

variable "package_manager" {
  description = "Package manager of the host distribution: apt (Debian, Ubuntu) or dnf (Amazon Linux 2023)"
  type        = string
  default     = "apt"
  validation {
    condition     = contains(["apt", "dnf"], var.package_manager)
    error_message = "package_manager must be apt or dnf."
  }
}

variable "fluentbit_rpm_url" {
  description = "URL of the fluent-bit rpm to install when package_manager is dnf; empty uses the public Fluent Bit repository"
  type        = string
  default     = ""
}

variable "fluentbit_version" {
  description = "Version of fluent-bit to install (empty = latest; default is known to work with the config)"
  type        = string
  default     = "4.1.1"
}

variable "log_files_state_dir" {
  description = "Directory holding the tail positions of log_files; keep it on the same volume as the tailed files so a reprovisioned host does not replay them (the journal cursor always stays in /var/lib/fluent-bit, with the journal)"
  type        = string
  default     = "/var/lib/fluent-bit"
}

variable "dynamic_config" {
  description = "Settings for dynamic configuration"
  type = object({
    enabled         = bool
    entrypoint_path = string
  })
  default = {
    enabled         = false
    entrypoint_path = ""
  }
}

variable "vault_agent_integration" {
  description = "Configuration for integrating Fluent Bit with Vault Agent"
  type = object({
    enabled           = bool
    secret_path       = string
    agent_config_path = string
    config_name_prefix = string
  })
  default = {
    enabled           = false
    secret_path       = ""
    agent_config_path = "/etc/vault-agent.d"
    config_name_prefix = "fluentbit"
  }
}
