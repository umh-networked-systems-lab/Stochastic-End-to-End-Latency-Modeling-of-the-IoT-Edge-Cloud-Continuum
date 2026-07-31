function [t_core, f_core] = cloud_build_core_transport(t_net, dt_net, lambda_net, mu_TN, l_prop_TN, mu_CN, D_CN, N_CN, l_prop_CN)
    f_TN = zeros(size(t_net)); 
    f_TN(1) = 1/dt_net; 
    
    for i = 1:length(mu_TN)
        mu_diff = max(mu_TN(i) - lambda_net, eps);
        if mu_diff * dt_net <= 50 
            f_exp = mu_diff * exp(-mu_diff * t_net);
            f_exp = f_exp / max(trapz(t_net, f_exp), eps); 
            
            [t_tmp, f_tmp] = cloud_conv_full(t_net, f_TN, t_net, f_exp, dt_net);
            f_TN = interp1(t_tmp, f_tmp, t_net, 'linear', 0);
            f_TN = f_TN / max(trapz(t_net, f_TN), eps);
        end
    end
    
    f_tn_out = cloud_shift_pdf(t_net, f_TN, l_prop_TN);
    t_tn = t_net;
    
    total_shift_CN = l_prop_CN + (N_CN * D_CN);
    f_CN_base = zeros(size(t_net));
    
    if mu_CN * dt_net <= 50
        f_CN_base = ((mu_CN^N_CN) * (t_net.^(N_CN-1)) .* exp(-mu_CN * t_net)) / factorial(N_CN-1);
        f_CN_base = f_CN_base / max(trapz(t_net, f_CN_base), eps);
    else
        f_CN_base(1) = 1/dt_net; 
    end
    
    f_cn_out = cloud_shift_pdf(t_net, f_CN_base, total_shift_CN);
    t_cn = t_net;
    
    [t_tmp2, f_tmp2] = cloud_conv_full(t_tn, f_tn_out, t_cn, f_cn_out, dt_net);
    f_core = interp1(t_tmp2, f_tmp2, t_net, 'linear', 0);
    f_core = f_core / max(trapz(t_net, f_core), eps);
    t_core = t_net;
end