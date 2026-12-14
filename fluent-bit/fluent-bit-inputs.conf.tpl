%{ for service in fluentbit.inputs.systemd_services ~}
[INPUT]
    Name           systemd
    Tag            ${service.tag}
    Systemd_Filter _SYSTEMD_UNIT=${service.service}
    DB             /var/lib/fluent-bit/systemd-services-db/${service.tag}
    Mem_Buf_Limit  10MB
%{ endfor ~}

%{ for file in fluentbit.inputs.log_files ~}
[INPUT]
    Name             tail
    Tag              ${file.tag}
    Path             ${file.path}
    Path_Key         path
    DB               ${log_files_state_dir}/log-files-db/${file.tag}
    Read_from_Head   ${file.read_from_head}
    Skip_Empty_Lines On
    Buffer_Chunk_Size  512k
    Buffer_Max_Size    20M
    Mem_Buf_Limit    64MB

[FILTER]
    Name   record_modifier
    Match  ${file.tag}
    Record hostname $${HOSTNAME}
%{ endfor ~}
