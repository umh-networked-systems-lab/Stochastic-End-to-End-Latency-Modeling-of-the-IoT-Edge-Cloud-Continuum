function local_plot_final_pdf(t, f, metrics)
    % Calculate CDF 
    CDF = cumtrapz(t, f);
    cut_idx = find(CDF >= 0.999, 1, 'first');
    if isempty(cut_idx); cut_idx = length(t); end
    
    t_plot = t(1:cut_idx) * 1000; % Convert to ms
    f_plot = f(1:cut_idx) / 1000; % Scale PDF accordingly (density / ms)
    cdf_plot = CDF(1:cut_idx);

    % --- 1. Plot PDF ---
    figure('Name', 'Local Latency PDF', 'Color', 'w'); hold on; grid on; box on;
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 18);
    
    plot(t_plot, f_plot, 'b', 'LineWidth', 2.5, 'DisplayName', 'Local Processing PDF');
    line_h1 = xline(metrics.mean * 1000, '--g', 'LineWidth', 2.5, 'DisplayName', sprintf('Mean: %.2f ms', metrics.mean*1000));
    line_h2 = xline(metrics.p90 * 1000, '-.m', 'LineWidth', 2.5, 'DisplayName', sprintf('90%%: %.2f ms', metrics.p90*1000));
    line_h3 = xline(metrics.p99 * 1000, ':r', 'LineWidth', 2.5, 'DisplayName', sprintf('99%%: %.2f ms', metrics.p99*1000));
    
    uistack(line_h1, 'bottom'); uistack(line_h2, 'bottom'); uistack(line_h3, 'bottom');
    xlabel('Latency (ms)', 'FontName', 'Times New Roman', 'FontSize', 20); 
    ylabel('Probability Density', 'FontName', 'Times New Roman', 'FontSize', 20); 
    title('Local: Latency Distribution PDF', 'FontName', 'Times New Roman', 'FontSize', 22);
    legend('Location', 'northeast', 'FontSize', 16);

    % --- 2. Plot CDF ---
    figure('Name', 'Local Latency CDF', 'Color', 'w'); hold on; grid on; box on;
    set(gca, 'FontName', 'Times New Roman', 'FontSize', 18);
    
    plot(t_plot, cdf_plot, 'b', 'LineWidth', 2.5, 'DisplayName', 'Local Processing CDF');
    line_h1_cdf = xline(metrics.mean * 1000, '--g', 'LineWidth', 2.5, 'DisplayName', sprintf('Mean: %.2f ms', metrics.mean*1000));
    line_h2_cdf = xline(metrics.p90 * 1000, '-.m', 'LineWidth', 2.5, 'DisplayName', sprintf('90%%: %.2f ms', metrics.p90*1000));
    line_h3_cdf = xline(metrics.p99 * 1000, ':r', 'LineWidth', 2.5, 'DisplayName', sprintf('99%%: %.2f ms', metrics.p99*1000));
    
    yline(0.90, '-.m', 'LineWidth', 1, 'HandleVisibility', 'off');
    yline(0.99, ':r', 'LineWidth', 1, 'HandleVisibility', 'off');
    
    uistack(line_h1_cdf, 'bottom'); uistack(line_h2_cdf, 'bottom'); uistack(line_h3_cdf, 'bottom');
    ylim([0, 1.05]);
    xlabel('Latency (ms)', 'FontName', 'Times New Roman', 'FontSize', 20); 
    ylabel('Cumulative Probability', 'FontName', 'Times New Roman', 'FontSize', 20); 
    title('Local: Latency Distribution CDF', 'FontName', 'Times New Roman', 'FontSize', 22);
    legend('Location', 'southeast', 'FontSize', 16);
end