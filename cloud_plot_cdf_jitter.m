function cloud_plot_cdf_jitter(t_end, F_end, metrics, sys) %#ok<INUSD>
% CLOUD_PLOT_CDF_JITTER  Plots the Cloud end-to-end latency CDF.
    figure('Name', 'Cloud: End-to-End Latency CDF', 'Color', 'w');
    hold on; grid on; box on;
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 16);

    plot(t_end, F_end, 'k', 'LineWidth', 2.5, 'DisplayName', 'Cloud E2E CDF');
    yline(0.90, '--m', 'LineWidth', 1.5, 'DisplayName', '90th Percentile');
    yline(0.99, ':r', 'LineWidth', 1.5, 'DisplayName', '99th Percentile');

    xlim([0, max(metrics.p99 * 1.25, 10)]);
    ylim([0, 1.05]);
    xlabel('Latency (ms)', 'FontName', 'Times New Roman', 'FontSize', 20);
    ylabel('Cumulative Probability', 'FontName', 'Times New Roman', 'FontSize', 20);
    title('Cloud: End-to-End Latency CDF', 'FontName', 'Times New Roman', 'FontSize', 22);
    legend('Location', 'southeast', 'FontSize', 20);
end
