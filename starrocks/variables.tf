variable "dependencies" {
  description = "Dependency installation and StarRocks artifact source"
  type = object({
    install = optional(bool, true)
    packages = optional(object({
      common   = optional(list(string), ["openjdk-17-jdk", "sysfsutils"])
      frontend = optional(list(string), ["mysql-client"])
    }), {})
    java_home         = optional(string, "/usr/lib/jvm/java-17-openjdk-amd64")
    starrocks_tar_url = optional(string, "https://releases.starrocks.io/starrocks/StarRocks-3.5.19-ubuntu-amd64.tar.gz")
  })
  default = {}
}

variable "timezone" {
  description = "Timezone"
  type        = string
}

variable "hosts_file_patch" {
  description = "Patch to add FQDN for the node IP in /etc/hosts"
  type = object({
    enabled = bool
    fqdn    = string
  })
}

variable "node_type" {
  description = "Starrocks node type to configure: fe, be (shared-nothing) or cn (shared-data compute node)"
  type        = string

  validation {
    condition     = contains(["fe", "be", "cn"], var.node_type)
    error_message = "node_type must be one of fe, be, cn."
  }
}

variable "fe_config" {
  description = "Starrocks fe configuration"
  type = object({
    initial_leader = object({
      enabled           = bool
      fe_follower_fqdns = list(string)
      be_fqdns          = list(string)
      cn_fqdns          = optional(list(string), [])
      root_password = object({
        literal      = optional(string)
        shell_source = optional(string)
      })
      users = list(object({
        name         = string
        password     = string
        default_role = string
      }))
    })
    initial_follower = object({
      enabled        = bool
      fe_leader_fqdn = string
    })
    ssl = object({
      enabled                = bool
      cert                   = string
      key                    = string
      keystore_password      = string
      force_secure_transport = optional(bool, false)
    })
    iceberg_rest = object({
      ca_cert  = string
      env_name = string
    })
    meta_dir = string
    shared_data = optional(object({
      enabled              = optional(bool, false)
      storage_type         = optional(string, "S3")
      s3_endpoint          = optional(string, "")
      s3_path              = optional(string, "")
      s3_region            = optional(string, "")
      use_instance_profile = optional(bool, false)
      access_key           = optional(string, "")
      secret_key           = optional(string, "")
    }), {})
    additional_conf = optional(list(string), [])
    seed_hosts      = optional(list(string), [])
    initial_cluster = optional(bool, false)
    ranger = optional(object({
      host          = string
      sync_username = string
      sync_password = string
      ca_cert       = optional(string, "")
    }))
  })
  sensitive = true

  validation {
    condition     = var.fe_config.ranger == null ? true : (var.fe_config.ranger.host != "" && var.fe_config.ranger.sync_username != "" && var.fe_config.ranger.sync_password != "")
    error_message = "fe_config.ranger requires non-empty host, sync_username and sync_password."
  }
}

variable "be_storage_root_path" {
  description = "Starrocks be storage root path"
  type        = string
}

variable "auto_join" {
  description = "Register the node (be or cn) in the established cluster when its service starts and remove it when the service stops, so that scaling the cluster needs no manual ALTER SYSTEM; the root password is read at run time from the sourced shell file"
  type = object({
    enabled    = optional(bool, false)
    seed_hosts = optional(list(string), [])
    root_password = optional(object({
      shell_source  = string
      variable_name = optional(string, "ROOT_PW")
    }))
  })
  default = {}

  validation {
    condition     = !var.auto_join.enabled || (length(var.auto_join.seed_hosts) > 0 && var.auto_join.root_password != null)
    error_message = "auto_join needs seed_hosts (frontend fqdns) and root_password.shell_source when enabled."
  }
}

variable "cn_config" {
  description = "Starrocks cn (shared-data compute node) configuration"
  type = object({
    storage_root_path   = optional(string, "/opt/starrocks/storage")
    priority_networks   = optional(string, "")
    mem_limit           = optional(string, "80%")
    datacache_mem_size  = optional(string, "40%")
    datacache_disk_size = optional(string, "80%")
  })
  default = {}
}

