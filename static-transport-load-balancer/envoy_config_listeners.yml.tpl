resources:
%{ for frontend in load_balancer.frontends ~}
  - "@type": type.googleapis.com/envoy.config.listener.v3.Listener
    name: ${frontend.name}
    address:
      socket_address:
        address: "${frontend.address}"
        port_value: ${frontend.port}
%{ if frontend.protocol == "tcp" ~}
        protocol: TCP
%{ else ~}
        protocol: UDP
%{ endif ~}
%{ if frontend.protocol == "udp" ~}
    udp_listener_config:
      downstream_socket_config:
        max_rx_datagram_size: 9000
%{ endif ~}
%{ if frontend.protocol == "tcp" ~}
    filter_chains:
      - filters:
%{ if frontend.max_connections != null ~}
          - name: envoy.filters.network.connection_limit
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.network.connection_limit.v3.ConnectionLimit
              stat_prefix: ${frontend.name}_connection_limit
              max_connections: ${frontend.max_connections}
%{ endif ~}
          - name: envoy.filters.network.tcp_proxy
            typed_config:
              "@type": type.googleapis.com/envoy.extensions.filters.network.tcp_proxy.v3.TcpProxy              
              stat_prefix: ${frontend.name}_proxy
              cluster: ${frontend.backend}
%{ if frontend.idle_timeout != null ~}
              idle_timeout: ${frontend.idle_timeout}
%{ endif ~}
%{ else ~}
    listener_filters:
      - name: envoy.filters.udp_listener.udp_proxy
        typed_config:
          "@type": type.googleapis.com/envoy.extensions.filters.udp.udp_proxy.v3.UdpProxyConfig
          stat_prefix: ${frontend.name}_proxy
          matcher:
            on_no_match:
              action:
                name: route
                typed_config:
                  "@type": type.googleapis.com/envoy.extensions.filters.udp.udp_proxy.v3.Route
                  cluster: ${frontend.backend}
%{ if frontend.idle_timeout != null ~}
          idle_timeout: ${frontend.idle_timeout}
%{ endif ~}
%{ if frontend.per_packet_load_balancing ~}
          use_per_packet_load_balancing: true
%{ else ~}
          use_per_packet_load_balancing: false
%{ endif ~}
          upstream_socket_config:
            max_rx_datagram_size: 9000
%{ endif ~}
%{ endfor ~}