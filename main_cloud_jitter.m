% =========================================================================
%  MAIN SCRIPT: Cloud Computing Architecture (E2E Model under Jitter)
% =========================================================================
clc; clear; close all;

% --- System (Compute) Parameters ---
sys.num_cores         = 25;     % Number of parallel Cloud server cores (m_c)
sys.core_cpu_GHz      = 30.0;   % Effective compute capacity per Cloud server (GHz)
sys.busy_Ratio        = 0.0;    % Additional background CPU occupancy (0 to 1)
sys.n_ue_share        = 100;    % Concurrent UEs sharing the 25-server Cloud pool
sys.param_mcycles     = 5.0;    % Computing demand per packet (MCycles)
sys.param_Size        = 2000;   % Uplink packet size L (bits)
sys.dl_size_ratio     = 0.15;   % Downlink response packet size ratio (L_DL / L_UL)
sys.coreTrans_mult    = 4;      % Aggregate gNB traffic multiplier into TN/CN
sys.lambda            = 1000;   % Mean packet arrival rate per UE (packets/s)
sys.deadline_ms       = 100;    % Service latency deadline (ms)

% --- 5G Network & Internet Parameters ---
net.BW                = 5e6;                % Total 5G cell bandwidth (Hz)
net.alpha_RAN         = 0.18;               % Per-UE UL bandwidth share (5 PRBs = 900 kHz)
net.Gbar_dB           = 30;                 % Mean cellular SNR (dB): 30 (good) or 10 (poor)
net.Gmin_dB           = 0;                  % Minimum active-transmission SNR threshold (dB)
net.rmax_bpsHz        = 5.55;               % 3GPP TS 38.214 64-QAM URLLC/V2X max spectral efficiency
net.t_proc_ul         = 0.0040;             % 5G NR UL baseband + slot alignment + scheduling latency (s)
net.t_proc_dl         = 0.0018;             % 5G NR DL baseband + slot alignment latency (s)
net.v_prop            = 2e5;                % Optical fiber propagation speed (km/s)
net.d_TN              = 75;                 % Total TN distance (km: 3 + 12 + 60)
net.c_TN_bps          = [10e9, 300e9, 6e12];% TN link capacities (bps)
net.alpha_TN          = [0.01, 0.01, 0.01]; % TN capacity allocation fractions
net.d_CN              = 200;                % Total CN physical distance (km)
net.n_CN              = 2;                  % Number of serial CN routing nodes (Section VI)
net.c_CN_bps          = 6e12;               % CN link capacity (bps)
net.lambda_net_base   = 1000;               % Base TN/CN arrival rate per gNB (packets/s)
net.k_w               = 1.87;               % Weibull shape parameter for Internet transit [18]
net.lambda_w          = 0.0175;             % Weibull scale parameter for Internet transit (s) [18]

% --- Arrival-Time Jitter Setup ---
sys.single_jitter_val = 1.0;                % Normalized jitter C_J = sigma_J / T in [0, 2]

% 1. Run Clean Analytical E2E Cloud Model
[t_end, cdf_end, metrics] = cloud_simulate_model_jitter(sys, net);

fprintf('Cloud (C_J=%.2f, SNR=%ddB, w=%.1f MC): Mean=%.2f ms, p90=%.2f ms, p99=%.2f ms, P(<=%.0f ms)=%.4f\n', ...
    sys.single_jitter_val, net.Gbar_dB, sys.param_mcycles, ...
    metrics.mean, metrics.p90, metrics.p99, sys.deadline_ms, metrics.p_deadline);

% 2. Plot End-to-End Latency CDF
cloud_plot_cdf_jitter(t_end, cdf_end, metrics, sys);
