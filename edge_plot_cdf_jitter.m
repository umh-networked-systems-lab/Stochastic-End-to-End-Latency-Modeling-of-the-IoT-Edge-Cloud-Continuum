function edge_plot_cdf_jitter(t_end, f_end, metrics_end)
% EDGE_PLOT_CDF_JITTER  Plots the Edge end-to-end latency CDF.
    CDF_end = cumtrapz(t_end, f_end);
    CDF_end = min(max(CDF_end, 0.0), 1.0);

    cut_idx = find(CDF_end >= 0.999, 1, 'first');
    if isempty(cut_idx)
        cut_idx = length(t_end);
    end

    t_plot   = t_end(1:cut_idx) * 1000.0; % ms
    cdf_plot = CDF_end(1:cut_idx);

    figure('Name', 'Edge: End-to-End Latency CDF', 'Color', 'w');
    hold on; grid on; box on;
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 16);

    plot(t_plot, cdf_plot, 'k', 'LineWidth', 2.5, 'DisplayName', 'Edge E2E CDF');
    yline(0.90, '--m', 'LineWidth', 1.5, 'DisplayName', '90th Percentile');
    yline(0.99, ':r', 'LineWidth', 1.5, 'DisplayName', '99th Percentile');

    xlim([0, max(metrics_end.p99 * 1000.0 * 1.25, 10)]);
    ylim([0, 1.05]);
    xlabel('Latency (ms)', 'FontName', 'Times New Roman', 'FontSize', 20);
    ylabel('Cumulative Probability', 'FontName', 'Times New Roman', 'FontSize', 20);
    title('Edge: End-to-End Latency CDF', 'FontName', 'Times New Roman', 'FontSize', 22);
    legend('Location', 'southeast', 'FontSize', 20);
end
