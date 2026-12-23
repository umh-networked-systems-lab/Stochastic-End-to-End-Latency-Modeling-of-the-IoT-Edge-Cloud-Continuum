function metrics = edge_get_metrics_jitter(t, f)
% EDGE_GET_METRICS_JITTER
%   Extracts mean, 90th percentile, and 99th percentile latency (in seconds)
%   robustly from a normalized PDF f(t).

    area = trapz(t, f);
    if area > 0
        f = f / area;
    end
    metrics.mean = trapz(t, t .* f);

    CDF = cumtrapz(t, f);
    CDF = min(max(CDF, 0.0), 1.0);

    metrics.p90 = interp_quantile(t, CDF, 0.90);
    metrics.p99 = interp_quantile(t, CDF, 0.99);
end

function q = interp_quantile(t, CDF, target_p)
    idx = find(CDF >= target_p, 1, 'first');
    if isempty(idx)
        q = t(end);
    elseif idx == 1
        q = t(1);
    else
        c1 = CDF(idx - 1);
        c2 = CDF(idx);
        if c2 > c1
            q = t(idx - 1) + (target_p - c1) / (c2 - c1) * (t(idx) - t(idx - 1));
        else
            q = t(idx);
        end
    end
end
