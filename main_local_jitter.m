% =========================================================================
%  MAIN SCRIPT: Local Processing (GI/M/1 Queueing Model under Jitter)
% =========================================================================
clc; clear; close all;

% --- System (Compute) Parameters ---
sys.total_cpu_GHz     = 12;     % Local onboard processor capacity (GHz)
sys.busy_Ratio        = 0.0;    % Background CPU occupancy (0, 0.25, or 0.45)
sys.mcycles           = 6.0;    % Computing demand per packet (MCycles)
sys.deadline_ms       = 30;     % Service latency deadline (ms)
sys.lambda            = 1000;   % Mean packet arrival rate (packets/s)

% --- Arrival-Time Jitter Setup ---
sys.single_jitter_val = 0.5;    % Normalized jitter C_J = sigma_J / T in [0, 2]

% 1. Run Clean Analytical Model
[t_end, F_end, metrics] = local_simulate_model_jitter(sys);

fprintf('Local (C_J=%.2f, busy=%.0f%%, w=%.1f MC): Mean=%.2f ms, p90=%.2f ms, p99=%.2f ms, P(<=%.0f ms)=%.4f\n', ...
    sys.single_jitter_val, sys.busy_Ratio*100, sys.mcycles, ...
    metrics.mean, metrics.p90, metrics.p99, sys.deadline_ms, metrics.p_deadline);

% 2. Plot End-to-End Latency CDF
local_plot_cdf_jitter(t_end, F_end, metrics);
