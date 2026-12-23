% =========================================================================
%  MAIN SCRIPT: Cloud Computing Architecture under Traffic Variability (C_V)
% =========================================================================
clc; clear; close all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'J'));

% --- System (Compute) Parameters ---
sys.num_cores         = 25;     % Number of parallel Cloud server cores (m_c)
sys.core_cpu_GHz      = 30.0;   % Effective compute capacity per Cloud server (GHz)
sys.busy_Ratio        = 0.0;    % Background CPU occupancy (0 to 1)
sys.n_ue_share        = 100;    % Concurrent UEs sharing the 25-server Cloud pool
sys.param_mcycles     = 5.0;    % Computing demand per packet (MCycles)
sys.param_Size        = 2000;   % Uplink packet size L (bits)
sys.dl_size_ratio     = 0.15;   % Downlink response packet size ratio
sys.coreTrans_mult    = 4;      % Aggregate gNB traffic multiplier into TN/CN
sys.lambda            = 1000;   % Mean packet arrival rate lambda_V (packets/s)
sys.deadline_ms       = 100;    % Service latency deadline (ms)

% --- 5G Network & Internet Parameters ---
net.BW                = 5e6;
net.alpha_RAN         = 0.18;
net.Gbar_dB           = 30;
net.Gmin_dB           = 0;
net.rmax_bpsHz        = 5.55;
net.t_proc_ul         = 0.0040;
net.t_proc_dl         = 0.0018;
net.v_prop            = 2e5;
net.d_TN              = 75;
net.c_TN_bps          = [10e9, 300e9, 6e12];
net.alpha_TN          = [0.01, 0.01, 0.01];
net.d_CN              = 200;
net.n_CN              = 2;
net.c_CN_bps          = 6e12;
net.lambda_net_base   = 1000;
net.k_w               = 1.87;
net.lambda_w          = 0.0175;

% --- Traffic Variability Setup ---
sys.cv_val            = 1.0;    % Normalized rate variability C_V in [0, 2]
sys.burst_duration_ms = 10.0;   % Mean burst correlation time tau_c (ms)

% 1. Run Clean Analytical E2E Cloud Model under Traffic Variability
[t_end, cdf_end, metrics] = cloud_simulate_model_variability(sys, net);

fprintf('Cloud Var (C_V=%.2f, SNR=%ddB, w=%.1f MC): Mean=%.2f ms, p90=%.2f ms, p99=%.2f ms, P(<=%.0f ms)=%.4f\n', ...
    sys.cv_val, net.Gbar_dB, sys.param_mcycles, ...
    metrics.mean, metrics.p90, metrics.p99, sys.deadline_ms, metrics.p_deadline);

% 2. Plot End-to-End Latency CDF
cloud_plot_cdf_jitter(t_end, cdf_end, metrics, sys);
title('Cloud: E2E Latency CDF under Traffic Variability', 'FontName', 'Times New Roman', 'FontSize', 22);
