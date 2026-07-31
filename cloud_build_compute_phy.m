function [fA, comp_eff, phy_up_eff, phy_down_eff] = cloud_build_compute_phy(t_net, t_phy, dt_phy, t_proc, dt_proc, Gbar_dB, lambda_in, mu_c, m_c, L1_c)
    [tT_phy, fT_phy] = cloud_build_phy_base(Gbar_dB, lambda_in, L1_c, t_phy, dt_phy);
    s_val = (t_proc(end) - t_phy(end)) * (t_proc(end) / (t_net(end) + t_phy(end)));
    tT_phy = tT_phy * s_val;
    fT_phy = fT_phy / s_val;
    fT_phy2 = interp1(tT_phy, fT_phy, tT_phy/0.15, 'linear', 0);
    fT_phy2 = fT_phy2 / max(trapz(tT_phy, fT_phy2), eps);
    
    rho_q = lambda_in / (m_c * mu_c);
    sum1 = sum((lambda_in/mu_c).^(0:(m_c-1)) ./ factorial(0:(m_c-1)));
    sum2 = ((lambda_in/mu_c)^m_c) / (factorial(m_c) * (1 - rho_q));
    P0   = 1 / (sum1 + sum2);
    Lq   = ((lambda_in/mu_c)^m_c * rho_q) / (factorial(m_c) * (1 - rho_q)^2) * P0;
    
    EWe  = Lq / lambda_in;
    alphaW = 1 / max(EWe, eps);
    
    fW_q = alphaW * exp(-alphaW * t_proc); 
    fW_q = fW_q / max(trapz(t_proc, fW_q), eps);
    fS_q = mu_c * exp(-mu_c * t_proc); 
    fS_q = fS_q / max(trapz(t_proc, fS_q), eps);
    
    fT_queue = conv(fS_q, fW_q) * dt_proc;
    tT_queue = linspace(2*t_proc(1), 2*t_proc(end), numel(fT_queue));
    fT_queue = fT_queue / max(trapz(tT_queue, fT_queue), eps);
    
    comp_scale = (m_c*5);
    fT_queue_scaled = comp_scale * interp1(tT_queue, fT_queue, comp_scale*tT_queue, 'linear', 0);
    fT_queue_scaled = fT_queue_scaled / max(trapz(tT_queue, fT_queue_scaled), eps);
    
    [t_tmp, f1] = cloud_conv_full(tT_queue, fT_queue_scaled, tT_phy, fT_phy, dt_phy);
    [tT_final, f_final] = cloud_conv_full(t_tmp, f1, tT_phy, fT_phy2, dt_phy);
    
    fA = interp1(tT_final, f_final, t_net, 'linear', 0);
    fA = fA / max(trapz(t_net, fA), eps);
    
    dt_eff_cloud = (tT_final(end) - tT_final(1)) / (length(tT_final) - 1);
    
    comp_eff.dt = dt_eff_cloud;
    comp_eff.t  = tT_queue(1) + (0:length(fT_queue_scaled)-1) * dt_eff_cloud;
    comp_eff.f  = fT_queue_scaled / max(trapz(comp_eff.t, fT_queue_scaled), eps);
    
    phy_up_eff.dt = dt_eff_cloud;
    phy_up_eff.t  = tT_phy(1) + (0:length(fT_phy)-1) * dt_eff_cloud;
    phy_up_eff.f  = fT_phy / max(trapz(phy_up_eff.t, fT_phy), eps);
    
    phy_down_eff.dt = dt_eff_cloud;
    phy_down_eff.t  = (tT_phy(1)/0.15) + (0:length(fT_phy2)-1) * dt_eff_cloud;
    phy_down_eff.f  = fT_phy2 / max(trapz(phy_down_eff.t, fT_phy2), eps);
end