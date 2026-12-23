function [f_ran_cloud, rho_ul, rho_c] = build_systemA_case_PHY_cloud_jitter( ...
    t, dt, scv_A, net, lambda_ue, mu_c, m_c, n_ue_share, L_ul, L_dl)
% BUILD_SYSTEMA_CASE_PHY_CLOUD_JITTER
%   Computes the convolution of:
%     1. Uplink RAN (GI/G/1 with Rayleigh fading, Eq. 21 + Eq. 30)
%     2. Cloud Computing (GI/M/m_c with exact Erlang-C zero point-mass, Eqs. 15-17)
%     3. Downlink RAN (M/G/1 with smaller response packet L_dl)
%   NO artificial core scaling / double-counting is applied.

    bw_ue = net.BW * net.alpha_RAN;

    % 1. Uplink RAN (GI/G/1)
    [f_ran_ul, rho_ul, CS2_ul] = build_phy_pdf_cloud_jitter( ...
        net.Gbar_dB, lambda_ue, L_ul, bw_ue, scv_A, t, dt, ...
        net.Gmin_dB, net.rmax_bpsHz, net.t_proc_ul);

    % Departure SCV from UL RAN (Whitt QNA / Marshall formula)
    scv_cloud = (1.0 - rho_ul^2) * scv_A + (rho_ul^2) * CS2_ul;

    % 2. Cloud Computing (GI/M/m_c, exact Erlang-C idle probability)
    lam_tot = lambda_ue * n_ue_share;
    rho_c   = lam_tot / (m_c * mu_c);

    if rho_c >= 1.0
        f_ran_cloud = zeros(size(t));
        f_ran_cloud(end) = 1.0 / dt;
        return;
    end

    a_c     = lam_tot / mu_c;
    k_vec   = 0:(m_c - 1);
    sum1    = sum((a_c .^ k_vec) ./ factorial(k_vec));
    term_m  = (a_c ^ m_c) / (factorial(m_c) * (1.0 - rho_c));
    P0      = 1.0 / (sum1 + term_m);
    P_wait  = term_m * P0;                           % Exact Erlang-C waiting probability
    Lq_MMm  = P_wait * rho_c / (1.0 - rho_c);
    Lq_GIMm = Lq_MMm * (1.0 + scv_cloud) / 2.0;      % Eq. (15)-(16)
    EWc     = Lq_GIMm / lam_tot;

    fS_c = mu_c .* exp(-mu_c .* t);
    if P_wait < 1e-12 || EWc < 1e-12
        f_cloud = fS_c;
    else
        alpha_cond = P_wait / EWc;
        if abs(mu_c - alpha_cond) < 1e-6 * mu_c
            f_conv = (mu_c ^ 2) .* t .* exp(-mu_c .* t);
        else
            f_conv = (alpha_cond * mu_c / (mu_c - alpha_cond)) .* ...
                     (exp(-alpha_cond .* t) - exp(-mu_c .* t));
        end
        f_cloud = (1.0 - P_wait) .* fS_c + P_wait .* f_conv;
    end
    f_cloud = max(f_cloud, 0.0);
    f_cloud = f_cloud / max(trapz(t, f_cloud), eps);

    % 3. Downlink RAN (M/G/1 with Poisson aggregated arrivals scv = 1)
    [f_ran_dl, ~, ~] = build_phy_pdf_cloud_jitter( ...
        net.Gbar_dB, lambda_ue, L_dl, bw_ue, 1.0, t, dt, ...
        net.Gmin_dB, net.rmax_bpsHz, net.t_proc_dl);

    % 4. Exact Same-Grid Convolutions
    f_ul_cloud  = conv_full_cloud_jitter(f_ran_ul, f_cloud, dt);
    f_ran_cloud = conv_full_cloud_jitter(f_ul_cloud, f_ran_dl, dt);
end
