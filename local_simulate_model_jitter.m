function [t_end, F_end, metrics] = local_simulate_model_jitter(sys)
% LOCAL_SIMULATE_MODEL_JITTER
%   Evaluates local processing latency using an exact GI/M/1 queue (Eqs. 1-7)
%   with a two-moment Gamma renewal inter-arrival approximation matching
%   mean T = 1/lambda and SCV C_A^2 = 2 * C_J^2 (from Eqs. 47-48).

    % Arrival SCV from Gaussian arrival-time jitter: Var(tau_k) = 2 * sigma_J^2
    scv_A = 2.0 * (sys.single_jitter_val ^ 2);

    % Uniform time grid (seconds): 0 to 500 ms with dt = 0.05 ms
    T_max = 0.50;
    dt    = 5e-5;
    t     = 0:dt:T_max;

    % Effective local processor capacity and service rate (packets/s)
    capacity_MCycles_per_sec = (sys.total_cpu_GHz * 1000.0) * (1.0 - sys.busy_Ratio);
    mu_val = capacity_MCycles_per_sec / sys.mcycles;

    if sys.lambda >= mu_val
        error('Local processor is unstable: lambda (%.1f) >= mu (%.1f).', sys.lambda, mu_val);
    end

    % Exact GI/M/1 response-time PDF and CDF (Eq. 7)
    [fT_raw, FT_raw, beta_val] = build_G_M_1_System_local_jitter(sys.lambda, mu_val, scv_A, t, dt);

    % Exact analytical metrics (unified exponential PDF with rate mu*(1-beta))
    eff_rate        = mu_val * (1.0 - beta_val);
    metrics.mean    = (1.0 / eff_rate) * 1000.0;              % ms
    metrics.p90     = (-log(1.0 - 0.90) / eff_rate) * 1000.0; % ms
    metrics.p99     = (-log(1.0 - 0.99) / eff_rate) * 1000.0; % ms
    metrics.beta    = beta_val;
    metrics.rho     = sys.lambda / mu_val;

    if isfield(sys, 'deadline_ms') && ~isempty(sys.deadline_ms)
        metrics.p_deadline = 1.0 - exp(-eff_rate * (sys.deadline_ms / 1000.0));
    else
        metrics.p_deadline = NaN;
    end

    % Trim output for plotting up to 99.9th percentile
    cut_idx = find(FT_raw >= 0.999, 1, 'first');
    if isempty(cut_idx)
        cut_idx = length(t);
    end
    t_end = t(1:cut_idx) * 1000.0; % ms
    F_end = FT_raw(1:cut_idx);
    metrics.t_full = t;
    metrics.f_full = fT_raw;
    metrics.F_full = FT_raw;
end
