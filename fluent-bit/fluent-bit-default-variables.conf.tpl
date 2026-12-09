%{ if fluentbit.outputs.forward != null ~}
@SET output_forward_shared_key=${fluentbit.outputs.forward.shared_key}
%{ endif ~}