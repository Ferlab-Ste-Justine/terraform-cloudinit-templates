#cloud-config
merge_how:
 - name: list
   settings: [append, no_replace]
 - name: dict
   settings: [no_replace, recurse_list]

%{ if load_balancer.user.create ~}
users:
  - name: ${load_balancer.user.name}
    system: true
    lock_passwd: true
%{ endif ~}

write_files:
  #Envoy Config
  - path: /etc/static-transport-load-balancer/envoy/core.yml
    owner: root:root
    permissions: "0400"
    content: |
      ${indent(6, envoy_config_core)}
  - path: /etc/static-transport-load-balancer/envoy/clusters.yml
    owner: root:root
    permissions: "0400"
    content: |
      ${indent(6, envoy_config_clusters)}
  - path: /etc/static-transport-load-balancer/envoy/listeners.yml
    owner: root:root
    permissions: "0400"
    content: |
      ${indent(6, envoy_config_listeners)}
  #Systemd Service
  - path: /etc/systemd/system/static-transport-load-balancer.service
    owner: root:root
    permissions: "0444"
    content: |
      [Unit]
      Description="Static transport reverse proxy"
      Wants=network-online.target
      After=network-online.target
      StartLimitIntervalSec=0

      [Service]
      User=${load_balancer.user.name}
      Group=${load_balancer.user.name}
      Type=simple
      Restart=always
      RestartSec=1
      # Ugly workaround for now: https://github.com/envoyproxy/envoy/issues/8297#issuecomment-620659781
      ExecStart=bash -c '/usr/local/bin/envoy --base-id 2 \
                                              --config-path "/etc/static-transport-load-balancer/envoy/core.yml" \
                                              --concurrency 2 | tee'

      [Install]
      WantedBy=multi-user.target

runcmd:
%{ if install_dependencies ~}
  - wget -O /usr/local/bin/envoy https://github.com/envoyproxy/envoy/releases/download/v1.40.2/envoy-1.40.2-linux-${cpu_architecture}
  - chmod +x /usr/local/bin/envoy
%{ endif ~}
  - chown -R ${load_balancer.user.name}:${load_balancer.user.name} /etc/static-transport-load-balancer
  - setcap CAP_NET_BIND_SERVICE=+eip /usr/local/bin/envoy
  - systemctl enable static-transport-load-balancer
  - systemctl start static-transport-load-balancer