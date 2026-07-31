% ========================================================================
%End-to-End Latency for Cloud Architecture 
% ========================================================================
clc; clear; close all;

% --- System (Compute) Parameters ---
sys.num_cores       = 25;       % Number of available CPU cores in the Cloud
sys.core_cpu_GHz    = 4.3;      % Clock speed of each core in GHz
sys.busy_Ratio      = 0;        % Background load ratio on the CPU (0 to 1)
sys.param_mcycles   = 4;        % Computational complexity of a packet (Millions of cycles)
sys.param_Size      = 2000;     % Data size of a single packet in bits
sys.coreTrans_mult  = 4;        % Core transport traffic multiplier
sys.lambda          = 1000;     % Arrival rate of packets 
net.BW              = 5e6;      % Available wireless channel bandwidth in Hz (PHY)
net.Gbar_dB         = 30;       % Average Signal-to-Noise Ratio in dB (PHY)
net.v_prop          = 2e5;      % Signal propagation speed in km/s
net.d_TN            = 75;       % Total Transport Network distance in km (e.g., 3+12+60)
net.c_TN_bps        = [10e9, 300e9, 6e12]; % Transport Network link capacities (bps)
net.alpha_TN        = [0.01, 0.01, 0.01];  % Transport Network scaling factors
net.d_CN            = 200;      % Core Network physical distance in km
net.d_max           = 100;      % Maximum distance per Core Network hop in km
net.c_CN_bps        = 6e12;     % Core Network link capacity in bps
net.lambda_net_base = 1000;     % Base network traffic arrival rate
net.RET_SCALE       = 0.15;     % Internet return path latency scaling factor
net.k_w             = 1.87;     % Weibull shape parameter for Internet delay
net.lambda_w        = 0.0175;   % Weibull scale parameter for Internet delay

% Run simulation by passing parameters to the model
[t_end, f_end, metrics_end] = cloud_simulate_model(sys, net);

% Plot only End-to-End latency
cloud_plot_end2end(t_end, f_end, metrics_end);