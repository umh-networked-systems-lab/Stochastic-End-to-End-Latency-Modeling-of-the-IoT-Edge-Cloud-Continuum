function [f_int_ul, f_int_dl, var_int] = build_internet_return_path_cloud_jitter(net, t, dt)
% BUILD_INTERNET_RETURN_PATH_CLOUD_JITTER
%   Generates the empirical Weibull Internet transit latency PDF (Eq. 46) [18]
%   for both Uplink and Downlink wide-area paths between the CN UPF and Cloud,
%   and returns the one-way variance var_int for Eq. (42).

    k_w   = net.k_w;
    lam_w = net.lambda_w;

    f_w = zeros(size(t));
    mask = t > 0;
    f_w(mask) = (k_w / lam_w) .* ((t(mask) ./ lam_w) .^ (k_w - 1.0)) .* ...
                exp(-((t(mask) ./ lam_w) .^ k_w));
    f_w = f_w / max(trapz(t, f_w), eps);

    f_int_ul = f_w;
    f_int_dl = f_w;

    % Exact Weibull variance
    mean_w  = lam_w * gamma(1.0 + 1.0 / k_w);
    var_int = (lam_w ^ 2) * (gamma(1.0 + 2.0 / k_w) - (gamma(1.0 + 1.0 / k_w) ^ 2));
    if ~isfinite(var_int) || var_int < 0
        var_int = trapz(t, ((t - mean_w) .^ 2) .* f_w);
    end
end
