% ========================================================================
%  Edge Architecture (Base Model)
% ========================================================================
clc; clear; close all;

% --- System (Compute) Parameters ---
sys.num_cores       = 5;        % Number of available CPU cores in the Edge node
sys.core_cpu_GHz    = 4.3;      % Clock speed of each core in GHz
sys.busy_Ratio      = 0;        % Background load ratio on the CPU (0 to 1)
sys.param_mcycles   = 4;        % Computational complexity of a packet (Millions of cycles)
sys.param_Size      = 2000;     % Data size of a single packet in bits
sys.lambda          = 1000;     % Arrival rate of packets (requests per second)
phy.BW              = 5e6;      % Available wireless channel bandwidth in Hz (PHY)
phy.Gbar_dB         = 30;       % Average Signal-to-Noise Ratio in dB (PHY)

% Run Core Model and Extract PDF & Metrics (Only E2E is needed)
[t_end, f_end, metrics_end] = edge_simulate_model(sys, phy);

% Plot ONLY End-to-End Latency
edge_plot_results(t_end, f_end, metrics_end);