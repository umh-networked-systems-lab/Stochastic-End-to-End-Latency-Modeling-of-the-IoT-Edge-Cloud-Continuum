function [t_end, f_end, metrics_end] = edge_simulate_model_jitter(sys, phy)
% EDGE_SIMULATE_MODEL_JITTER
%   Computes the end-to-end latency PDF for Edge offloading:
%     T_E2E = T_RAN_UL (GI/G/1) + T_Edge (GI/M/m_e) + T_RAN_DL (M/G/1)
%   All stages are evaluated on a single unified time grid (zero dt mismatch)
%   with exact Erlang-C / Kingman zero point-masses and NO core double-counting.

    % Default optional fields for backwards compatibility
    if ~isfield(sys, 'n_ue_share'),    sys.n_ue_share = 3;       end
    if ~isfield(sys, 'dl_size_ratio'), sys.dl_size_ratio = 0.15; end
    if ~isfield(phy, 'alpha_RAN'),     phy.alpha_RAN = 0.18;     end
    if ~isfield(phy, 'Gmin_dB'),       phy.Gmin_dB = 0;          end
    if ~isfield(phy, 'rmax_bpsHz'),    phy.rmax_bpsHz = 5.55;    end
    if ~isfield(phy, 't_proc_ul'),     phy.t_proc_ul = 0.0040;   end
    if ~isfield(phy, 't_proc_dl'),     phy.t_proc_dl = 0.0018;   end

    % Arrival SCV from Gaussian arrival-time jitter: C_A^2 = 2 * C_J^2
    if isfield(sys, 'override_scv_A') && ~isempty(sys.override_scv_A)
        scv_A = sys.override_scv_A;
    else
        scv_A = 2.0 * (sys.single_jitter_val ^ 2);
    end

    % Unified simulation time grid (0 to 500 ms, dt = 0.05 ms)
    T_max = 0.50;
    dt    = 5e-5;
    t     = 0:dt:T_max;

    % 1. Uplink RAN (GI/G/1 with Rayleigh fading, Eq. 21 + Eq. 30 + zero point-mass)
    [f_ran_ul, rho_ul, CS2_ul] = edge_build_phy_jitter( ...
        phy.Gbar_dB, sys.lambda, sys.param_Size, phy.BW * phy.alpha_RAN, ...
        scv_A, t, dt, phy.Gmin_dB, phy.rmax_bpsHz, phy.t_proc_ul);

    % Departure SCV from UL RAN (Whitt QNA / Marshall formula) feeding the Edge node
    scv_edge = (1.0 - rho_ul^2) * scv_A + (rho_ul^2) * CS2_ul;

    % 2. Edge Computing (GI/M/m_e with exact Erlang-C idle probability, Eqs. 8-14)
    m        = sys.num_cores;
    eff_ghz  = sys.core_cpu_GHz * (1.0 - sys.busy_Ratio);
    mu_core  = (eff_ghz * 1000.0) / sys.param_mcycles;
    lam_tot  = sys.lambda * sys.n_ue_share;
    rho_e    = lam_tot / (m * mu_core);

    if rho_e >= 1.0
        error('Edge computing node is unstable: rho_e = %.3f >= 1.', rho_e);
    end

    a_e     = lam_tot / mu_core;
    k_vec   = 0:(m - 1);
    sum1    = sum((a_e .^ k_vec) ./ factorial(k_vec));
    term_m  = (a_e ^ m) / (factorial(m) * (1.0 - rho_e));
    P0      = 1.0 / (sum1 + term_m);
    P_wait  = term_m * P0;                           % Exact Erlang-C probability of waiting
    Lq_MMm  = P_wait * rho_e / (1.0 - rho_e);        % Eq. (9)
    Lq_GIMm = Lq_MMm * (1.0 + scv_edge) / 2.0;       % Eq. (13)
    EWe     = Lq_GIMm / lam_tot;                     % Eq. (14)

    % Exact closed-form convolution of (1 - P_wait)*delta(t) + P_wait*Exp(alpha_cond) with Exp(mu_core)
    fS_e = mu_core .* exp(-mu_core .* t);
    if P_wait < 1e-12 || EWe < 1e-12
        f_edge = fS_e;
    else
        alpha_cond = P_wait / EWe; % Conditional waiting rate given W > 0
        if abs(mu_core - alpha_cond) < 1e-6 * mu_core
            f_conv = (mu_core ^ 2) .* t .* exp(-mu_core .* t);
        else
            f_conv = (alpha_cond * mu_core / (mu_core - alpha_cond)) .* ...
                     (exp(-alpha_cond .* t) - exp(-mu_core .* t));
        end
        f_edge = (1.0 - P_wait) .* fS_e + P_wait .* f_conv;
    end
    f_edge = max(f_edge, 0.0);
    f_edge = f_edge / max(trapz(t, f_edge), eps);

    % 3. Downlink RAN (M/G/1 with Poisson aggregated arrivals scv=1 and smaller response payload)
    L_dl = sys.param_Size * sys.dl_size_ratio;
    [f_ran_dl, ~, ~] = edge_build_phy_jitter( ...
        phy.Gbar_dB, sys.lambda, L_dl, phy.BW * phy.alpha_RAN, ...
        1.0, t, dt, phy.Gmin_dB, phy.rmax_bpsHz, phy.t_proc_dl);

    % 4. Exact Same-Grid E2E Convolution: UL RAN * Edge Compute * DL RAN
    f_ul_edge = fft_conv_same_grid(f_ran_ul, f_edge, dt);
    f_end     = fft_conv_same_grid(f_ul_edge, f_ran_dl, dt);
    t_end     = t;

    % 5. Extract Metrics
    metrics_end       = edge_get_metrics_jitter(t_end, f_end);
    metrics_end.rho_ul = rho_ul;
    metrics_end.rho_e  = rho_e;
    if isfield(sys, 'deadline_ms') && ~isempty(sys.deadline_ms)
        CDF_end = cumtrapz(t_end, f_end);
        CDF_end = min(max(CDF_end, 0.0), 1.0);
        metrics_end.p_deadline = interp1(t_end, CDF_end, sys.deadline_ms / 1000.0, 'linear', 1.0);
    else
        metrics_end.p_deadline = NaN;
    end
end

function fC = fft_conv_same_grid(fA, fB, dt)
    N     = length(fA);
    N_fft = 2 ^ nextpow2(2 * N - 1);
    c_raw = real(ifft(fft(fA, N_fft) .* fft(fB, N_fft))) * dt;
    fC    = max(c_raw(1:N), 0.0);
    area  = trapz(fC) * dt;
    if area > 0
        fC = fC / area;
    end
end
