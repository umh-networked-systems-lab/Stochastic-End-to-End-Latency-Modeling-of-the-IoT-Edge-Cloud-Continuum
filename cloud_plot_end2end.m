function cloud_plot_end2end(t_end, f_end, metrics_end)
    % --- 1. Plot PDF ---
    figure('Name', 'Total End-to-End Latency PDF', 'Color', 'w'); hold on; grid on; box on;
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 16);
    
    CDF_end = cumtrapz(t_end, f_end);
    cut_idx_end = find(CDF_end >= 0.999, 1, 'first');
    if isempty(cut_idx_end); cut_idx_end = length(t_end); end
    
    t_plot_end = t_end(1:cut_idx_end) * 1000;
    f_plot_end = f_end(1:cut_idx_end) / 1000;
    cdf_plot_end = CDF_end(1:cut_idx_end);
    
    plot(t_plot_end, f_plot_end, 'b', 'LineWidth', 2.5, 'DisplayName', 'End-to-End PDF');
    xline(metrics_end.mean * 1000, '-g', 'LineWidth', 2, 'DisplayName', sprintf('Mean: %.2f ms', metrics_end.mean*1000));
    xline(metrics_end.p90 * 1000, '--m', 'LineWidth', 2, 'DisplayName', sprintf('90th: %.2f ms', metrics_end.p90*1000));
    xline(metrics_end.p99 * 1000, ':r', 'LineWidth', 2, 'DisplayName', sprintf('99th: %.2f ms', metrics_end.p99*1000));
    
    xlim([0, max(metrics_end.p99*1000*1.2, 20)]);
    xlabel('Latency (ms)', 'FontName', 'Times New Roman', 'FontSize', 20); 
    ylabel('Probability Density', 'FontName', 'Times New Roman', 'FontSize', 20); 
    title('Cloud: End-to-End Latency PDF', 'FontName', 'Times New Roman', 'FontSize', 22);
    legend('Location', 'northeast', 'FontSize', 14);

    % --- 2. Plot CDF ---
    figure('Name', 'Total End-to-End Latency CDF', 'Color', 'w'); hold on; grid on; box on;
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 16);
    
    plot(t_plot_end, cdf_plot_end, 'b', 'LineWidth', 2.5, 'DisplayName', 'End-to-End CDF');
    xline(metrics_end.mean * 1000, '-g', 'LineWidth', 2, 'DisplayName', sprintf('Mean: %.2f ms', metrics_end.mean*1000));
    xline(metrics_end.p90 * 1000, '--m', 'LineWidth', 2, 'DisplayName', sprintf('90th: %.2f ms', metrics_end.p90*1000));
    xline(metrics_end.p99 * 1000, ':r', 'LineWidth', 2, 'DisplayName', sprintf('99th: %.2f ms', metrics_end.p99*1000));
    
    % Draw horizontal lines for 90% and 99% probabilities
    yline(0.90, '--m', 'LineWidth', 1, 'HandleVisibility', 'off');
    yline(0.99, ':r', 'LineWidth', 1, 'HandleVisibility', 'off');
    
    xlim([0, max(metrics_end.p99*1000*1.2, 20)]);
    ylim([0, 1.05]);
    xlabel('Latency (ms)', 'FontName', 'Times New Roman', 'FontSize', 20); 
    ylabel('Cumulative Probability', 'FontName', 'Times New Roman', 'FontSize', 20); 
    title('Cloud: End-to-End Latency CDF', 'FontName', 'Times New Roman', 'FontSize', 22);
    legend('Location', 'southeast', 'FontSize', 14);
end