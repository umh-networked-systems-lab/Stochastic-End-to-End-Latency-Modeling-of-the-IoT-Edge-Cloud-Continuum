% ========================================================================
% Local Queuing System Simulation
% ========================================================================
clc; clear; close all;

% --- System (Local Compute) Parameters ---
sys.total_cpu_GHz = 12;      % Total clock speed of the local device CPU in GHz
sys.busy_Ratio    = 0;       % Background load ratio on the CPU (0 to 1)
sys.mcycles       = 5;       % Computational complexity of a packets (Millions of cycles)
sys.lambda        = 1000;    % Arrival rate of packets (requests per second)
sys.deadlines     = 0.01;    % Task deadline in seconds (used to adjust time grid)

% Run Core Model and Extract PDF & Metrics
[t_end, f_end, metrics] = local_simulate_model(sys);

% Plot Total PDF
local_plot_final_pdf(t_end, f_end, metrics);