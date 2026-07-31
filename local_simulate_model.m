function [t_final, f_final, metrics] = local_simulate_model(sys)
    % Derived Parameters ---
    capacity_MCycles_per_sec = (sys.total_cpu_GHz * 1000) * (1 - sys.busy_Ratio); 
    
    sys.mu  = capacity_MCycles_per_sec / sys.mcycles; 
    sys.rho = sys.lambda / sys.mu;
    
    if sys.rho >= 1
        error('System is unstable! Lambda >= Mu.');
    end
    
    % Time Grid Setup
    rate = sys.mu - sys.lambda;
    t_max = -log(0.0001) / rate; % Calculate time at 99.99% percentile
    t_final = linspace(0, max(t_max, sys.deadlines), 10000);
    
    % Delay Modeling
    f_final = rate * exp(-rate * t_final);
    
    % Normalize numerically to ensure area is exactly 1
    area = trapz(t_final, f_final);
    if area > 0
        f_final = f_final / area;
    end
    
    % Extract Metrics ---
    FT_final = cumtrapz(t_final, f_final);
    
    metrics.mean = trapz(t_final, t_final .* f_final);
    
    [FT_unique, idx_unique] = unique(FT_final, 'stable');
    metrics.p90 = interp1(FT_unique, t_final(idx_unique), 0.90, 'linear', max(t_final));
    metrics.p99 = interp1(FT_unique, t_final(idx_unique), 0.99, 'linear', max(t_final));
end