function local_plot_cdf_jitter(t_end, F_end, metrics)
% LOCAL_PLOT_CDF_JITTER  Plots the local execution latency CDF.
    figure('Name', 'Local Execution: Latency CDF', 'Color', 'w');
    hold on; grid on; box on;
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 16);

    plot(t_end, F_end, 'k', 'LineWidth', 2.5, 'DisplayName', 'Local Latency CDF');

    if ~isnan(metrics.p90)
        yline(0.90, '--m', 'LineWidth', 1.5, 'DisplayName', '90th Percentile');
    end
    if ~isnan(metrics.p99)
        yline(0.99, ':r', 'LineWidth', 1.5, 'DisplayName', '99th Percentile');
        xlim([0, max(metrics.p99 * 1.25, 5)]);
    else
        xlim([0, max(t_end)]);
    end

    ylim([0, 1.05]);
    xlabel('Latency (ms)', 'FontName', 'Times New Roman', 'FontSize', 20);
    ylabel('Cumulative Probability', 'FontName', 'Times New Roman', 'FontSize', 20);
    title('Local Execution: End-to-End Latency CDF', 'FontName', 'Times New Roman', 'FontSize', 22);
    legend('Location', 'southeast', 'FontSize', 20);
end
