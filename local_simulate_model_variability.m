function [t_end, F_end, metrics] = local_simulate_model_variability(sys)
% LOCAL_SIMULATE_MODEL_VARIABILITY
%   Evaluates local GI/M/1 processing latency under time-varying traffic rate
%   modeled as a doubly-stochastic (Cox/MMPP) bursty process with mean rate
%   lambda_V, rate CV C_V = sigma_V / lambda_V, and mean burst duration tau_c.
%   Effective arrival SCV (asymptotic IDC): C_A^2 = 1 + 2 * (lambda_V * tau_c) * C_V^2.

    if ~isfield(sys, 'burst_duration_ms'), sys.burst_duration_ms = 10.0; end

    B_burst = sys.lambda * (sys.burst_duration_ms / 1000.0); % Mean packets per burst
    scv_A   = 1.0 + 2.0 * B_burst * (sys.cv_val ^ 2);

    T_max = 0.50;
    dt    = 5e-5;
    t     = 0:dt:T_max;

    capacity_MCycles_per_sec = (sys.total_cpu_GHz * 1000.0) * (1.0 - sys.busy_Ratio);
    mu_val = capacity_MCycles_per_sec / sys.mcycles;

    if sys.lambda >= mu_val
        error('Local processor is unstable: lambda (%.1f) >= mu (%.1f).', sys.lambda, mu_val);
    end

    [fT_raw, FT_raw, beta_val] = build_G_M_1_System_local_jitter(sys.lambda, mu_val, scv_A, t, dt);

    eff_rate        = mu_val * (1.0 - beta_val);
    metrics.mean    = (1.0 / eff_rate) * 1000.0;
    metrics.p90     = (-log(1.0 - 0.90) / eff_rate) * 1000.0;
    metrics.p99     = (-log(1.0 - 0.99) / eff_rate) * 1000.0;
    metrics.beta    = beta_val;
    metrics.rho     = sys.lambda / mu_val;
    metrics.scv_A   = scv_A;

    if isfield(sys, 'deadline_ms') && ~isempty(sys.deadline_ms)
        metrics.p_deadline = 1.0 - exp(-eff_rate * (sys.deadline_ms / 1000.0));
    else
        metrics.p_deadline = NaN;
    end

    cut_idx = find(FT_raw >= 0.999, 1, 'first');
    if isempty(cut_idx), cut_idx = length(t); end
    t_end          = t(1:cut_idx) * 1000.0;
    F_end          = FT_raw(1:cut_idx);
    metrics.t_full = t;
    metrics.f_full = fT_raw;
    metrics.F_full = FT_raw;
end
