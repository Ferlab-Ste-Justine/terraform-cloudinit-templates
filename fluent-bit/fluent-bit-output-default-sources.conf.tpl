%{ if fluentbit.outputs.forward != null ~}
[OUTPUT]
    Name        forward
    Match_Regex ${"(?:${join("|", concat([for service in fluentbit.inputs.systemd_services: service.tag], [for log_file in fluentbit.inputs.log_files: log_file.tag]))})"}
    Host        ${fluentbit.outputs.forward.domain}
    Port        ${fluentbit.outputs.forward.port}
    Shared_Key  $${output_forward_shared_key}
    tls         on
    tls.verify  on
%{ if fluentbit.outputs.forward.ca_cert != null ~}
    tls.ca_file /etc/fluent-bit-customization/forward_ca.crt
%{ endif ~}
%{ endif ~}

%{ if fluentbit.outputs.opensearch != null ~}
[OUTPUT]
    Name               opensearch
    Match_Regex        ${"(?:${join("|", concat([for service in fluentbit.inputs.systemd_services: service.tag], [for log_file in fluentbit.inputs.log_files: log_file.tag]))})"}
    Host               ${fluentbit.outputs.opensearch.host}
    Port               ${fluentbit.outputs.opensearch.port}
%{ if fluentbit.outputs.opensearch.daily_index ~}
    Logstash_Format     On
    Logstash_Prefix     ${fluentbit.outputs.opensearch.index}
    Logstash_DateFormat %Y.%m.%d
%{ else ~}
    Index              ${fluentbit.outputs.opensearch.index}
%{ endif ~}
    Suppress_Type_Name On
    Buffer_Size        False
    Retry_Limit        ${fluentbit.outputs.opensearch.retry_limit}

%{ if fluentbit.outputs.opensearch.tls != null ~}
    tls                on
    tls.verify         on
%{ if fluentbit.outputs.opensearch.tls.ca_cert != null ~}
    tls.ca_file        /etc/fluent-bit-customization/opensearch_ca.crt
%{ endif ~}
%{ if fluentbit.outputs.opensearch.tls.client_cert != null && fluentbit.outputs.opensearch.tls.client_key != null ~}
    tls.crt_file       /etc/fluent-bit-customization/opensearch_client.crt
    tls.key_file       /etc/fluent-bit-customization/opensearch_client.key
%{ endif ~}
%{ if fluentbit.outputs.opensearch.tls.vhost != null ~}
    tls.vhost          ${fluentbit.outputs.opensearch.tls.vhost}
%{ endif ~}
%{ endif ~}

%{ if fluentbit.outputs.opensearch.auth != null ~}
%{ if fluentbit.outputs.opensearch.auth.basic != null ~}
    HTTP_User          ${fluentbit.outputs.opensearch.auth.basic.username}
    HTTP_Passwd        ${fluentbit.outputs.opensearch.auth.basic.password}
%{ endif ~}
%{ if fluentbit.outputs.opensearch.auth.aws != null ~}
    AWS_Auth            On
    AWS_Region          ${fluentbit.outputs.opensearch.auth.aws.region}
    AWS_Service_Name    ${fluentbit.outputs.opensearch.auth.aws.service_name}
%{ if fluentbit.outputs.opensearch.auth.aws.role_arn != null ~}
    AWS_Role_ARN        ${fluentbit.outputs.opensearch.auth.aws.role_arn}
%{ endif ~}
%{ endif ~}
%{ endif ~}

%{ endif ~}