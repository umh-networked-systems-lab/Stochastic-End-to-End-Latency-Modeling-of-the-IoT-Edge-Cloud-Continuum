% =========================================================================
%  MAIN SCRIPT: Edge Computing Architecture under Traffic Variability (C_V)
% =========================================================================
clc; clear; close all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'J'));

% --- System (Compute) Parameters ---
sys.num_cores         = 5;      % Number of independent CPU cores at Edge (m_e)
sys.core_cpu_GHz      = 4.3;    % Clock speed per core (GHz)
sys.busy_Ratio        = 0.0;    % Background CPU occupancy (0 to 1)
sys.n_ue_share        = 3;      % Concurrent UEs sharing the Edge node
sys.param_mcycles     = 6.0;    % Computing demand per packet (MCycles)
sys.param_Size        = 2000;   % Uplink packet size L (bits)
sys.dl_size_ratio     = 0.15;   % Downlink response packet size ratio
sys.lambda            = 1000;   % Mean packet arrival rate lambda_V (packets/s)
sys.deadline_ms       = 30;     % Service latency deadline (ms)

% --- 5G NR RAN Parameters ---
phy.BW                = 5e6;    % Total 5G cell bandwidth (Hz)
phy.alpha_RAN         = 0.18;   % Per-UE UL bandwidth share (5 PRBs = 900 kHz)
phy.Gbar_dB           = 30;     % Mean cellular SNR (dB)
phy.Gmin_dB           = 0;      % Minimum active-transmission SNR threshold (dB)
phy.rmax_bpsHz        = 5.55;   % 3GPP TS 38.214 64-QAM max spectral efficiency
phy.t_proc_ul         = 0.0040; % 5G NR UL baseband + slot alignment + scheduling latency (s)
phy.t_proc_dl         = 0.0018; % 5G NR DL baseband + slot alignment latency (s)

% --- Traffic Variability Setup ---
sys.cv_val            = 1.0;    % Normalized rate variability C_V in [0, 2]
sys.burst_duration_ms = 10.0;   % Mean burst correlation time tau_c (ms)

% 1. Run Clean Analytical E2E Edge Model under Traffic Variability
[t_end, f_end, metrics_end] = edge_simulate_model_variability(sys, phy);

fprintf('Edge Var (C_V=%.2f, SNR=%ddB, w=%.1f MC): Mean=%.2f ms, p90=%.2f ms, p99=%.2f ms, P(<=%.0f ms)=%.4f\n', ...
    sys.cv_val, phy.Gbar_dB, sys.param_mcycles, ...
    metrics_end.mean*1000, metrics_end.p90*1000, metrics_end.p99*1000, ...
    sys.deadline_ms, metrics_end.p_deadline);

% 2. Plot End-to-End Latency CDF
edge_plot_cdf_jitter(t_end, f_end, metrics_end);
title('Edge: E2E Latency CDF under Traffic Variability', 'FontName', 'Times New Roman', 'FontSize', 22);
