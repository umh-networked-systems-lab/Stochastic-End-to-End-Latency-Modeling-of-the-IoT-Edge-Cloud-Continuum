function [t_end, F_end, metrics] = cloud_simulate_model_variability(sys, net)
% CLOUD_SIMULATE_MODEL_VARIABILITY
%   Evaluates Cloud E2E latency under bursty rate-modulated traffic variability
%   using exact IDC arrival SCV: C_A^2 = 1 + 2 * (lambda_V * tau_c) * C_V^2.

    if ~isfield(sys, 'burst_duration_ms'), sys.burst_duration_ms = 10.0; end

    B_burst = sys.lambda * (sys.burst_duration_ms / 1000.0);
    sys.override_scv_A    = 1.0 + 2.0 * B_burst * (sys.cv_val ^ 2);
    sys.single_jitter_val = 0.0;

    [t_end, F_end, metrics] = cloud_simulate_model_jitter(sys, net);
    metrics.scv_A = sys.override_scv_A;
end
