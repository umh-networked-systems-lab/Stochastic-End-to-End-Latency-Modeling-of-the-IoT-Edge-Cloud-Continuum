function [tT_phy, fT_phy] = edge_build_phy_base(Gbar_dB, lambda_in, L1, t_phy, dt_phy)
    
    Gbar = 10^(Gbar_dB / 10);
    fS = (log(2) ./ Gbar) .* ...
         exp((L1 ./ t_phy) * log(2) - ((exp((L1 ./ t_phy) * log(2)) - 1) ./ Gbar)) .* ...
         (L1 ./ t_phy.^2);
    fS(~isfinite(fS)) = 0;
    
    area_S = trapz(t_phy, fS);
    if area_S > 0, fS = fS / area_S; end
    rho_target = 0.70; 
    ES_phy = trapz(t_phy, t_phy .* fS);
    lambda_phy_eff = min(lambda_in, rho_target / max(ES_phy, eps));
    rho_eff = lambda_phy_eff * ES_phy;
    
    N = 2^nextpow2(length(fS) * 2); 
    Phi_S = fft(fS, N) * dt_phy; 
    Fs = 1 / dt_phy;
    d_omega = (2 * pi * Fs) / N;
    omega = (0:N-1) * d_omega;
    jw = 1i * omega;
    
    internal_s = jw - lambda_phy_eff .* (1 - Phi_S);
    Phi_W = ((1 - rho_eff) .* jw) ./ internal_s;
    Phi_W(1) = 1; 
    
    fW_phy_raw = ifft(Phi_W, N) / dt_phy;
    fW_phy = real(fW_phy_raw); 
    fW_phy(fW_phy < 0) = 0;   
    
    if length(fW_phy) > length(t_phy)
        fW_phy = fW_phy(1:length(t_phy));
    end
    
    area_W = trapz(t_phy, fW_phy);
    if area_W > 0, fW_phy = fW_phy / area_W; end
    
    fT_phy = conv(fS, fW_phy) * dt_phy;
    tT_phy = linspace(t_phy(1)+t_phy(1), t_phy(end)+t_phy(end), length(fT_phy));
    area_T = trapz(tT_phy, fT_phy);
    if area_T > 0, fT_phy = fT_phy / area_T; end
end