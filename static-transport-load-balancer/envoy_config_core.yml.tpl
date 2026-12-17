node:
  cluster: static-transport-load-balancer
  id: ${load_balancer.server_name}

dynamic_resources:
  cds_config:
    resource_api_version: V3
    path_config_source:
      path: /etc/static-transport-load-balancer/envoy/clusters.yml
  lds_config:
    resource_api_version: V3
    path_config_source:
      path: /etc/static-transport-load-balancer/envoy/listeners.yml