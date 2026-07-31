function [f_net, f_ret_scaled] = cloud_build_internet(net, sim)
    f_net = (net.k_w/net.lambda_w) .* ((sim.t_net/net.lambda_w).^(net.k_w-1)) .* exp(-(sim.t_net/net.lambda_w).^net.k_w);
    f_net = f_net / trapz(sim.t_net, f_net);
    
    f_delta = zeros(size(sim.t_net)); 
    f_delta(1) = 1/sim.dt_net; 
    f_delta = f_delta / trapz(sim.t_net, f_delta);
    
    [t_ret_tmp, f_ret_tmp] = cloud_conv_full(sim.t_net, f_delta, sim.t_net, f_net, sim.dt_net);
    f_ret_on_net = interp1(t_ret_tmp, f_ret_tmp, sim.t_net, 'linear', 0);
    f_ret_on_net = f_ret_on_net / trapz(sim.t_net, f_ret_on_net);
    
    f_ret_scaled = (1/net.RET_SCALE) * interp1(sim.t_net, f_ret_on_net, sim.t_net./net.RET_SCALE, 'linear', 0);
    A = trapz(sim.t_net, f_ret_scaled); if A>0, f_ret_scaled = f_ret_scaled / A; end
end