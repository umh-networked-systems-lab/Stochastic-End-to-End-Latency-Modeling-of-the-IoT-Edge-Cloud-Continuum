function metrics = cloud_get_metrics(t, f)
    metrics.mean = trapz(t, t .* f);
    CDF = cumtrapz(t, f);
    [CDF_unique, idx_unique] = unique(CDF, 'stable');
    metrics.p90 = interp1(CDF_unique, t(idx_unique), 0.90, 'linear', max(t));
    metrics.p99 = interp1(CDF_unique, t(idx_unique), 0.99, 'linear', max(t));
end