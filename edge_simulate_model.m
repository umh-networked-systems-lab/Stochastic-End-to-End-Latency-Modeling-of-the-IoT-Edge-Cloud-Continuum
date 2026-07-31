function [t_end, f_end, metrics_end] = edge_simulate_model(sys, phy)
    % Derived System Parameters ---
    sys.effective_core_cpu_GHz = sys.core_cpu_GHz * (1 - sys.busy_Ratio);
    sys.mu_per_core = (sys.effective_core_cpu_GHz * 1000) / sys.param_mcycles; 
    sys.total_mu = sys.mu_per_core * sys.num_cores;                      
    sys.rho = sys.lambda / sys.total_mu;                             
    
    if sys.rho >= 1
        error('System is unstable! Lambda >= Total Mu.');
    end
    %Simulation Time Arrays 
    sim.t = linspace(0, 0.1, 3e5); 
    sim.dt = sim.t(2) - sim.t(1);
    sim.t_phy = linspace(1e-4, 0.2, 10000); 
    sim.dt_phy = sim.t_phy(2) - sim.t_phy(1);
    
    % Build PHY PDF 
    L1 = (sys.lambda * sys.param_Size) / phy.BW;
    [tT_phy, fT_phy] = edge_build_phy_base(phy.Gbar_dB, sys.lambda, L1, sim.t_phy, sim.dt_phy); % Uplink
    
    % Downlink PHY
    fT_phy2 = interp1(tT_phy, fT_phy, tT_phy / 0.15, 'linear', 0);
    fT_phy2 = fT_phy2 / max(trapz(tT_phy, fT_phy2), eps);
    
    % Build Compute Queue PDF ---
    m = sys.num_cores;
    mu = sys.mu_per_core;
    rho_q = sys.rho;
    
    sum1 = sum((sys.lambda / mu).^(0:(m - 1)) ./ factorial(0:(m - 1)));
    sum2 = ((sys.lambda / mu)^m) / (factorial(m) * (1 - rho_q));
    P0   = 1 / (sum1 + sum2);
    Lq_MMm = ((sys.lambda / mu)^m * rho_q) / (factorial(m) * (1 - rho_q)^2) * P0;
    
    EWe = Lq_MMm / sys.lambda;
    alphaW = 1 / max(EWe, eps);
    
    fW_q = alphaW * exp(-alphaW * sim.t); 
    fW_q = fW_q / trapz(sim.t, fW_q);
    fS_q = mu * exp(-mu * sim.t);         
    fS_q = fS_q / trapz(sim.t, fS_q);
    
    fT_queue = conv(fS_q, fW_q) * sim.dt;
    tT_queue = linspace(sim.t(1)+sim.t(1), sim.t(end)+sim.t(end), length(fT_queue));
    fT_queue = fT_queue / trapz(tT_queue, fT_queue);
    
    fT_queue_scaled = edge_scale_pdf(tT_queue, fT_queue, m, tT_queue);
    
    % Raw Convolutions to find Effective dt ---
    fT_1 = conv(fT_queue_scaled, fT_phy); 
    fT_final_raw = conv(fT_1, fT_phy2); % (Edge + PHY Up + PHY Down)
    
    % Time vector based on logic that causes the expected distortion
    tT_final_raw = linspace(tT_queue(1) + tT_phy(1)*2, tT_queue(end) + tT_phy(end)*2, length(fT_final_raw));
    dt_effective = (tT_final_raw(end) - tT_final_raw(1)) / (length(tT_final_raw) - 1);
          
    %  Uplink PHY
    t_phy_up_out = tT_phy(1) + (0:length(fT_phy)-1) * dt_effective;
    
    % Downlink PHY (Needed for proper E2E calculation)
    t_phy_down_out = tT_phy(1) + (0:length(fT_phy2)-1) * dt_effective;
    
    % Total PHY (Up + Down)
    f_phy_raw = conv(fT_phy, fT_phy2);
    t_phy_out = t_phy_up_out(1) + t_phy_down_out(1) + (0:length(f_phy_raw)-1) * dt_effective;
    
    % Edge
    t_edge = tT_queue(1) + (0:length(fT_queue_scaled)-1) * dt_effective;
    
    % E2E (Edge + Total PHY)
    t_end = t_edge(1) + t_phy_out(1) + (0:length(fT_final_raw)-1) * dt_effective;
    f_end = fT_final_raw / max(trapz(t_end, fT_final_raw), eps);
    
    metrics_end = edge_get_metrics(t_end, f_end);
end