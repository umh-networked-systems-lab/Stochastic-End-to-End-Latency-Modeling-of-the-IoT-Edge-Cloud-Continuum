function [t_end, f_end, metrics_end] = cloud_simulate_model(sys, net)
    % --- Derived System Parameters ---
    sys.effective_core_cpu_GHz = sys.core_cpu_GHz * (1 - sys.busy_Ratio);
    sys.mu_per_core = (sys.effective_core_cpu_GHz * 1000) / sys.param_mcycles;  
    sys.total_mu = sys.mu_per_core * sys.num_cores;                      
    sys.rho = sys.lambda / sys.total_mu;                          
    
    if sys.rho >= 1
        error('System is unstable! Lambda >= Total Mu.');
    end
    
    % --- Derived Network Parameters ---
    net.l_prop_TN = 2 * (net.d_TN / net.v_prop); 
    net.l_prop_CN = 2 * (net.d_CN / net.v_prop); 
    net.N_CN = max(1, floor(net.d_CN / net.d_max) - 1); 
    
    L1 = (sys.lambda * sys.param_Size) / net.BW;
    mu_TN = (net.alpha_TN .* net.c_TN_bps) / sys.param_Size; 
    mu_CN = net.c_CN_bps / sys.param_Size; 
    D_CN = 1 / mu_CN; 
    lambda_net = sys.coreTrans_mult * net.lambda_net_base;
    
    % --- Simulation Time Arrays 
    sim.t_net  = linspace(0, 0.2, 20000);    sim.dt_net  = sim.t_net(2) - sim.t_net(1);
    sim.t_phy  = linspace(1e-3, 0.2, 4000);  sim.dt_phy  = sim.t_phy(2) - sim.t_phy(1);
    sim.t_proc = linspace(0, 1, 200000);     sim.dt_proc = sim.t_proc(2) - sim.t_proc(1);
    
    % --- Compute Latencies ---
    [f_net_base, f_ret_scaled] = cloud_build_internet(net, sim);
    
    [t_core, f_core] = cloud_build_core_transport( ...
        sim.t_net, sim.dt_net, lambda_net, mu_TN, net.l_prop_TN, ...
        mu_CN, D_CN, net.N_CN, net.l_prop_CN);
        
    [t_go, f_go] = cloud_conv_full(t_core, f_core, sim.t_net, f_net_base, sim.dt_net);
    [t_rtt, f_rtt] = cloud_conv_full(t_go, f_go, sim.t_net, f_ret_scaled, sim.dt_net);
    
    f_rtt_on_net = interp1(t_rtt, f_rtt, sim.t_net, 'linear', 0);
    f_rtt_on_net = f_rtt_on_net / max(trapz(sim.t_net, f_rtt_on_net), eps);
    
    [fA, ~, ~, ~] = cloud_build_compute_phy( ...
        sim.t_net, sim.t_phy, sim.dt_phy, sim.t_proc, sim.dt_proc, ...
        net.Gbar_dB, sys.lambda, sys.mu_per_core, sys.num_cores, L1); 
    
    % End-to-End Convolution
    [t_end, f_end] = cloud_conv_full(sim.t_net, fA, sim.t_net, f_rtt_on_net, sim.dt_net);
    
    area = trapz(t_end, f_end);
    if area > 0, f_end = f_end / area; end
    
    metrics_end = cloud_get_metrics(t_end, f_end);
end