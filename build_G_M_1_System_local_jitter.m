function [fT, FT, beta] = build_G_M_1_System_local_jitter(lambda, mu, scv_A, t, dt)
% BUILD_G_M_1_SYSTEM_LOCAL_JITTER
%   Computes the exact GI/M/1 total response-time PDF (Eq. 7) and CDF.
%   Solves Eq. (2): beta = phi_A(mu * (1 - beta)) for beta in (0, 1).
%   Uses exact D/M/1 LST when scv_A -> 0, and strictly non-negative
%   two-moment Gamma renewal LST phi_A(s) = (1 + (scv_A/lambda)*s)^(-1/scv_A)
%   for scv_A > 0.

    if lambda >= mu
        beta = 1.0;
        fT   = zeros(size(t)); fT(end) = 1.0 / dt;
        FT   = zeros(size(t)); FT(end) = 1.0;
        return;
    end

    if scv_A < 1e-6
        % Exact D/M/1 limit (zero jitter)
        A_star = @(s) exp(-s ./ lambda);
    else
        % Strictly non-negative two-moment Gamma renewal LST matching mean 1/lambda and SCV scv_A
        k_gamma     = 1.0 / scv_A;
        theta_gamma = (1.0 / lambda) / k_gamma;
        A_star      = @(s) (1.0 + theta_gamma .* s) .^ (-k_gamma);
    end

    target_fun = @(x) A_star(mu * (1.0 - x)) - x;

    % Solve Eq. (2) strictly in (0, 1): target_fun(0) > 0 and target_fun(1-eps) < 0
    x_hi = 1.0 - 1e-12;
    while target_fun(x_hi) >= 0 && x_hi > 1e-6
        x_hi = x_hi - 1e-6;
    end
    beta = fzero(target_fun, [0.0, x_hi]);

    % Exact GI/M/1 total latency PDF (Eq. 7): Exp(mu * (1 - beta))
    eff_rate = mu * (1.0 - beta);
    fT = eff_rate .* exp(-eff_rate .* t);
    FT = 1.0 - exp(-eff_rate .* t);
end
