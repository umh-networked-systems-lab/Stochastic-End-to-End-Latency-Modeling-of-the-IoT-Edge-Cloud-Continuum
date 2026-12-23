function f_net_out = build_core_transport_exact_cloud_jitter( ...
    t, dt, lambda_net, mu_TN, l_prop_TN, mu_CN, n_CN, l_prop_CN, direction, var_int)
% BUILD_CORE_TRANSPORT_EXACT_CLOUD_JITTER
%   Computes Transport Network (TN) + Core Network (CN) latency PDF:
%     - Uplink   : n_TN x M/M/1 (Eqs. 32-34) + n_CN x M/D/1 (Eqs. 39-41) + propagation
%     - Downlink : GI/M/1 + (n_TN-1) x M/M/1 (Eqs. 35-38) + n_CN x G/D/1 (Eqs. 42-45) + propagation

    if nargin < 9  || isempty(direction), direction = 'uplink'; end
    if nargin < 10 || isempty(var_int),   var_int   = 0.0;      end

    % --- 1. Transport Network (TN) ---
    has_tn_queue = false;
    f_TN = zeros(size(t));

    for i = 1:length(mu_TN)
        if strcmpi(direction, 'downlink') && i == 1
            % First DL TN hop modeled as GI/M/1 (Eqs. 35-37)
            rho_1 = lambda_net / mu_TN(1);
            if rho_1 < 1.0
                % Non-Poisson DL arrival SCV perturbed by Internet/CN transit
                scv_tn1 = 1.0 + min(2.0 * (lambda_net^2) * var_int, 10.0);
                k_g     = 1.0 / scv_tn1;
                th_g    = (1.0 / lambda_net) / k_g;
                A_star  = @(s) (1.0 + th_g .* s) .^ (-k_g);
                tfun    = @(x) A_star(mu_TN(1) * (1.0 - x)) - x;
                x_hi    = 1.0 - 1e-12;
                while tfun(x_hi) >= 0 && x_hi > 1e-6, x_hi = x_hi - 1e-6; end
                beta_tn = fzero(tfun, [0.0, x_hi]);
                rate_i  = (1.0 - beta_tn) * mu_TN(1); % Eq. (37)
            else
                rate_i = eps;
            end
        else
            % M/M/1 hop (Eq. 33 & Eq. 38)
            rate_i = max(mu_TN(i) - lambda_net, eps);
        end

        % Convolve exponential transit latency if resolvable on grid dt
        if rate_i * dt <= 20.0
            f_exp = rate_i .* exp(-rate_i .* t);
            f_exp = f_exp / max(trapz(t, f_exp), eps);
            if ~has_tn_queue
                f_TN = f_exp;
                has_tn_queue = true;
            else
                f_TN = conv_full_cloud_jitter(f_TN, f_exp, dt);
            end
        end
    end

    if ~has_tn_queue
        f_TN(1) = 1.0 / dt; % Negligible queueing -> exact zero-delay impulse before propagation shift
    end
    f_TN_shifted = shift_pdf_cloud_jitter(t, f_TN, l_prop_TN);

    % --- 2. Core Network (CN) ---
    D_CN   = 1.0 / mu_CN;
    rho_CN = lambda_net / mu_CN;

    if strcmpi(direction, 'downlink')
        % G/D/1 Kingman waiting time (Eq. 42)
        sigma_CN2 = (1.0 / (lambda_net ^ 2)) + 2.0 * var_int;
        EW_CN     = ((rho_CN ^ 2) * lambda_net * sigma_CN2) / (2.0 * (1.0 - rho_CN));
    else
        % M/D/1 exact mean waiting time (Eq. 39)
        EW_CN     = rho_CN / (2.0 * mu_CN * (1.0 - rho_CN));
    end

    total_shift_CN = l_prop_CN + (n_CN * D_CN);
    f_CN_base      = zeros(size(t));

    if EW_CN > dt / 5.0
        alpha_CN  = 1.0 / EW_CN;
        f_CN_base = ((alpha_CN ^ n_CN) .* (t .^ (n_CN - 1)) .* exp(-alpha_CN .* t)) / factorial(n_CN - 1);
        f_CN_base = f_CN_base / max(trapz(t, f_CN_base), eps);
    else
        % Queueing is sub-microsecond -> exact impulse at t=0 before propagation shift (Section VI.A)
        f_CN_base(1) = 1.0 / dt;
    end
    f_CN_shifted = shift_pdf_cloud_jitter(t, f_CN_base, total_shift_CN);

    % --- 3. Combine TN and CN ---
    f_net_out = conv_full_cloud_jitter(f_TN_shifted, f_CN_shifted, dt);
end
