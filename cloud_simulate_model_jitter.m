function [t_end, F_end, metrics] = cloud_simulate_model_jitter(sys, net)
% CLOUD_SIMULATE_MODEL_JITTER
%   Computes the full end-to-end latency distribution for Cloud offloading:
%     UL: RAN (GI/G/1) + TN (n_TN x M/M/1) + CN (n_CN x M/D/1) + Internet (Weibull)
%     Compute: Cloud (GI/M/m_c with exact Erlang-C zero point-mass)
%     DL: Internet (Weibull) + CN (n_CN x G/D/1) + TN (GI/M/1 + (n_TN-1) x M/M/1) + RAN (M/G/1)
%   All stages share one unified time grid (zero dt mismatch, zero core double-counting).

    % Defaults for optional fields
    if ~isfield(sys, 'n_ue_share'),    sys.n_ue_share = 100;     end
    if ~isfield(sys, 'dl_size_ratio'), sys.dl_size_ratio = 0.15; end
    if ~isfield(net, 'alpha_RAN'),     net.alpha_RAN = 0.18;     end
    if ~isfield(net, 'Gmin_dB'),       net.Gmin_dB = 0;          end
    if ~isfield(net, 'rmax_bpsHz'),    net.rmax_bpsHz = 5.55;    end
    if ~isfield(net, 't_proc_ul'),     net.t_proc_ul = 0.0040;   end
    if ~isfield(net, 't_proc_dl'),     net.t_proc_dl = 0.0018;   end
    if ~isfield(net, 'n_CN'),          net.n_CN = 2;             end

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

    % Derived processor and propagation parameters
    eff_ghz   = sys.core_cpu_GHz * (1.0 - sys.busy_Ratio);
    mu_c      = (eff_ghz * 1000.0) / sys.param_mcycles;
    l_prop_TN = net.d_TN / net.v_prop;
    l_prop_CN = net.d_CN / net.v_prop;

    % Link service rates in packets/s (Eq. 34 corrected with /L)
    L_ul        = sys.param_Size;
    L_dl        = sys.param_Size * sys.dl_size_ratio;
    mu_TN_ul    = (net.alpha_TN .* net.c_TN_bps) / L_ul;
    mu_CN_ul    = net.c_CN_bps / L_ul;
    mu_TN_dl    = (net.alpha_TN .* net.c_TN_bps) / L_dl;
    mu_CN_dl    = net.c_CN_bps / L_dl;
    lambda_net  = sys.coreTrans_mult * net.lambda_net_base;

    % 1. Internet Uplink and Downlink Weibull PDFs (Eq. 46)
    [f_int_ul, f_int_dl, var_int] = build_internet_return_path_cloud_jitter(net, t, dt);

    % 2. Transport + Core Network (Both Uplink and Downlink exact Section V.B-C models)
    f_tn_cn_ul = build_core_transport_exact_cloud_jitter( ...
        t, dt, lambda_net, mu_TN_ul, l_prop_TN, mu_CN_ul, net.n_CN, l_prop_CN, 'uplink', 0.0);
    f_tn_cn_dl = build_core_transport_exact_cloud_jitter( ...
        t, dt, lambda_net, mu_TN_dl, l_prop_TN, mu_CN_dl, net.n_CN, l_prop_CN, 'downlink', var_int);

    % Convolve core/transport + Internet two-way path
    f_net_ul  = conv_full_cloud_jitter(f_tn_cn_ul, f_int_ul, dt);
    f_net_dl  = conv_full_cloud_jitter(f_tn_cn_dl, f_int_dl, dt);
    f_net_rtt = conv_full_cloud_jitter(f_net_ul, f_net_dl, dt);

    % 3. UL RAN (GI/G/1) + Cloud Compute (GI/M/m_c) + DL RAN (M/G/1)
    [f_ran_cloud, rho_ul, rho_c] = build_systemA_case_PHY_cloud_jitter( ...
        t, dt, scv_A, net, sys.lambda, mu_c, sys.num_cores, sys.n_ue_share, L_ul, L_dl);

    % 4. Total End-to-End Convolution
    f_end_raw = conv_full_cloud_jitter(f_ran_cloud, f_net_rtt, dt);
    F_end_raw = cumtrapz(t, f_end_raw);
    F_end_raw = min(max(F_end_raw, 0.0), 1.0);

    % Metrics (ms)
    m_sec          = edge_get_metrics_jitter(t, f_end_raw);
    metrics.mean   = m_sec.mean * 1000.0;
    metrics.p90    = m_sec.p90  * 1000.0;
    metrics.p99    = m_sec.p99  * 1000.0;
    metrics.rho_ul = rho_ul;
    metrics.rho_c  = rho_c;

    if isfield(sys, 'deadline_ms') && ~isempty(sys.deadline_ms)
        metrics.p_deadline = interp1(t, F_end_raw, sys.deadline_ms / 1000.0, 'linear', 1.0);
    else
        metrics.p_deadline = NaN;
    end

    % Trim output for plotting up to 99.9th percentile
    cut_idx = find(F_end_raw >= 0.999, 1, 'first');
    if isempty(cut_idx)
        cut_idx = length(t);
    end
    t_end          = t(1:cut_idx) * 1000.0; % ms
    F_end          = F_end_raw(1:cut_idx);
    metrics.t_full = t;
    metrics.f_full = f_end_raw;
    metrics.F_full = F_end_raw;
end
