function [fT_ran, rho_ran, CS2_ran] = edge_build_phy_jitter( ...
    Gbar_dB, lambda_ue, L_bits, bw_ue_Hz, scv_A, t, dt, Gmin_dB, rmax_bpsHz, t_proc_ran)
% EDGE_BUILD_PHY_JITTER
%   Computes the 5G NR RAN latency PDF (Eq. 21 + Kingman GI/G/1 Eq. 30 with
%   exact idle point-mass (1 - rho)*delta(t) + 5G NR baseband/slot alignment latency).
%   Accounts for Rayleigh fading above SNR threshold Gmin_dB and 3GPP TS 38.214
%   maximum spectral efficiency cap rmax_bpsHz (64-QAM = 5.55 bps/Hz).

    if nargin < 8  || isempty(Gmin_dB),    Gmin_dB    = 0.0;    end
    if nargin < 9  || isempty(rmax_bpsHz), rmax_bpsHz = 5.55;   end
    if nargin < 10 || isempty(t_proc_ran), t_proc_ran = 0.0040; end

    Gbar   = 10 ^ (Gbar_dB / 10.0);
    Gmin   = 10 ^ (Gmin_dB / 10.0);
    rmin   = log2(1.0 + Gmin);
    Gmax   = (2 ^ rmax_bpsHz) - 1.0;

    L_norm = L_bits / bw_ue_Hz; % Packet size normalized by allocated UE bandwidth (s * bps/Hz)
    tmin   = L_norm / rmax_bpsHz;
    tmax   = L_norm / rmin;

    % Probability mass saturated at peak MCS (gamma >= Gmax given gamma >= Gmin)
    if Gmax > Gmin
        p_sat = exp(-(Gmax - Gmin) / Gbar);
    else
        p_sat = 1.0;
    end
    p_cont = 1.0 - p_sat;

    % Continuous transmission-time density on [tmin, tmax] via Eq. (21)
    t_fine = linspace(tmin, min(tmax, t(end)), 4000);
    r_fine = L_norm ./ t_fine;
    two_r  = 2 .^ r_fine;
    fS_cont = (log(2.0) .* two_r ./ Gbar) .* ...
              exp(-(two_r - 1.0 - Gmin) ./ Gbar) .* (L_norm ./ (t_fine .^ 2));
    fS_cont(~isfinite(fS_cont)) = 0.0;

    area_cont = trapz(t_fine, fS_cont);
    if area_cont > 0 && p_cont > 0
        fS_cont = fS_cont * (p_cont / area_cont);
    else
        fS_cont = zeros(size(t_fine));
    end

    % Exact service-time moments (saturated peak MCS + continuous Rayleigh region)
    ES_ran  = p_sat * tmin       + trapz(t_fine, t_fine       .* fS_cont);
    ES2_ran = p_sat * (tmin ^ 2) + trapz(t_fine, (t_fine .^ 2) .* fS_cont);
    VarS    = max(ES2_ran - ES_ran ^ 2, 0.0);
    CS2_ran = VarS / max(ES_ran ^ 2, eps);

    rho_ran = lambda_ue * ES_ran;
    if rho_ran >= 0.995
        % Saturated / unstable RAN
        fT_ran = zeros(size(t));
        fT_ran(end) = 1.0 / dt;
        return;
    end

    % Project transmission-time PDF onto the unified grid t
    fS = interp1(t_fine, fS_cont, t, 'linear', 0.0);
    idx_min = min(max(round(tmin / dt) + 1, 2), length(t));
    fS(idx_min) = fS(idx_min) + p_sat / dt;
    area_S = trapz(t, fS);
    if area_S > 0
        fS = fS / area_S;
    end

    % Kingman GI/G/1 mean waiting time (Eq. 30) with exact idle point-mass (1 - rho)
    EW_ran = (rho_ran / (1.0 - rho_ran)) * ((scv_A + CS2_ran) / 2.0) * ES_ran;
    if EW_ran < 1e-12 || rho_ran < 1e-9
        fT_ran = fS;
    else
        alpha_cond = rho_ran / EW_ran;
        fW_cond    = alpha_cond .* exp(-alpha_cond .* t);
        fW_cond    = fW_cond / max(trapz(t, fW_cond), eps);

        N     = length(t);
        N_fft = 2 ^ nextpow2(2 * N - 1);
        f_conv = real(ifft(fft(fS, N_fft) .* fft(fW_cond, N_fft))) * dt;
        f_conv = max(f_conv(1:N), 0.0);
        f_conv = f_conv / max(trapz(t, f_conv), eps);

        fT_ran = (1.0 - rho_ran) .* fS + rho_ran .* f_conv;
    end

    % Shift by deterministic 5G NR baseband + slot alignment / scheduling latency
    if t_proc_ran > 0
        shift_idx = round(t_proc_ran / dt);
        f_shifted = zeros(size(fT_ran));
        if shift_idx > 0 && shift_idx < length(t)
            f_shifted((shift_idx + 1):end) = fT_ran(1:(end - shift_idx));
            fT_ran = f_shifted;
        end
    end

    fT_ran = max(fT_ran, 0.0);
    fT_ran = fT_ran / max(trapz(t, fT_ran), eps);
end
