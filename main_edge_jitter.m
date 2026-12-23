% =========================================================================
%  MAIN SCRIPT: Edge Computing Architecture (E2E Model under Jitter)
% =========================================================================
clc; clear; close all;

% --- System (Compute) Parameters ---
sys.num_cores         = 5;      % Number of independent CPU cores at Edge (m_e)
sys.core_cpu_GHz      = 4.3;    % Clock speed per core (GHz)
sys.busy_Ratio        = 0.0;    % Additional background CPU occupancy (0 to 1)
sys.n_ue_share        = 3;      % Number of concurrent UEs sharing the Edge node
sys.param_mcycles     = 6.0;    % Computing demand per packet (MCycles)
sys.param_Size        = 2000;   % Uplink packet size L (bits)
sys.dl_size_ratio     = 0.15;   % Downlink response packet size ratio (L_DL / L_UL)
sys.lambda            = 1000;   % Mean packet arrival rate per UE (packets/s)
sys.deadline_ms       = 30;     % Service latency deadline (ms)

% --- 5G NR RAN Parameters ---
phy.BW                = 5e6;    % Total 5G cell channel bandwidth (Hz)
phy.alpha_RAN         = 0.18;   % Per-UE UL bandwidth share (5 PRBs = 900 kHz out of 5 MHz)
phy.Gbar_dB           = 30;     % Mean cellular SNR (dB): 30 (good) or 10 (poor)
phy.Gmin_dB           = 0;      % Minimum active-transmission SNR threshold (dB, QPSK)
phy.rmax_bpsHz        = 5.55;   % 3GPP TS 38.214 64-QAM URLLC/V2X max spectral efficiency
phy.t_proc_ul         = 0.0040; % 5G NR UL baseband + slot alignment + scheduling latency (s)
phy.t_proc_dl         = 0.0018; % 5G NR DL baseband + slot alignment latency (s)

% --- Arrival-Time Jitter Setup ---
sys.single_jitter_val = 0.5;    % Normalized jitter C_J = sigma_J / T in [0, 2]

% 1. Run Clean Analytical E2E Edge Model
[t_end, f_end, metrics_end] = edge_simulate_model_jitter(sys, phy);

fprintf('Edge (C_J=%.2f, SNR=%ddB, w=%.1f MC): Mean=%.2f ms, p90=%.2f ms, p99=%.2f ms, P(<=%.0f ms)=%.4f\n', ...
    sys.single_jitter_val, phy.Gbar_dB, sys.param_mcycles, ...
    metrics_end.mean*1000, metrics_end.p90*1000, metrics_end.p99*1000, ...
    sys.deadline_ms, metrics_end.p_deadline);

% 2. Plot End-to-End Latency CDF
edge_plot_cdf_jitter(t_end, f_end, metrics_end);
