% =========================================================================
%  MAIN SCRIPT: Local Processing under Traffic Variability (C_V)
% =========================================================================
clc; clear; close all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'J'));

% --- System (Compute) Parameters ---
sys.total_cpu_GHz     = 12;     % Local onboard processor capacity (GHz)
sys.busy_Ratio        = 0.0;    % Background CPU occupancy (0 to 1)
sys.mcycles           = 6.0;    % Computing demand per packet (MCycles)
sys.deadline_ms       = 30;     % Service latency deadline (ms)
sys.lambda            = 1000;   % Mean arrival rate lambda_V (packets/s)

% --- Traffic Variability Setup (Rate-Modulated Cox / Bursty Arrival Process) ---
sys.cv_val            = 1.0;    % Normalized rate variability C_V = sigma_V / lambda_V in [0, 2]
sys.burst_duration_ms = 10.0;   % Mean burst correlation time tau_c (ms)

% 1. Run Clean Analytical Model
[t_end, F_end, metrics] = local_simulate_model_variability(sys);

fprintf('Local Var (C_V=%.2f, tau_c=%.0f ms, w=%.1f MC): Mean=%.2f ms, p90=%.2f ms, p99=%.2f ms, P(<=%.0f ms)=%.4f\n', ...
    sys.cv_val, sys.burst_duration_ms, sys.mcycles, ...
    metrics.mean, metrics.p90, metrics.p99, sys.deadline_ms, metrics.p_deadline);

% 2. Plot End-to-End Latency CDF
local_plot_cdf_jitter(t_end, F_end, metrics);
title('Local Execution: Latency CDF under Traffic Variability', 'FontName', 'Times New Roman', 'FontSize', 22);
