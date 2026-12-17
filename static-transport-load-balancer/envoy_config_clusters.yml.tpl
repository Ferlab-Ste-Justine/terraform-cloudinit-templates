resources:
%{ for backend in load_balancer.backends ~}
  - "@type": type.googleapis.com/envoy.config.cluster.v3.Cluster
    name: ${backend.name}
%{ if backend.dns_resolution ~}
    type: STRICT_DNS
%{ else ~}
    type: STATIC
%{ endif ~}
    lb_policy: ROUND_ROBIN
%{ if backend.tcp_health_check != null ~}
    health_checks:
      - timeout: "${backend.tcp_health_check.timeout}"
        interval: "${backend.tcp_health_check.interval}"
        healthy_threshold: ${backend.tcp_health_check.healthy_threshold}
        unhealthy_threshold: ${backend.tcp_health_check.unhealthy_threshold}
        tcp_health_check: {}
%{ endif ~}
%{ if backend.circuit_breaker != null ~}
    circuit_breakers:
      thresholds:
        - priority: DEFAULT
          max_connections: ${backend.circuit_breaker.max_connections}
          max_pending_requests: ${backend.circuit_breaker.max_pending_requests}
          track_remaining: true
%{ endif ~}
    load_assignment:
      cluster_name: ${backend.name}
      endpoints:
%{ for endpoint in backend.endpoints ~}
        - lb_endpoints:
            - endpoint:
                address:
                  socket_address:
                    address: "${endpoint.address}"
                    port_value: ${endpoint.port}
%{ endfor ~}
%{ endfor ~}