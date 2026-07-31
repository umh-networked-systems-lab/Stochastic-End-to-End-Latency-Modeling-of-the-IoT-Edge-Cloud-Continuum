function f_scaled = edge_scale_pdf(t_in, f_in, a, t_out)
    if a <= 0, f_scaled = f_in; return; end
    f_at = interp1(t_in, f_in, a .* t_out, 'linear', 0);
    f_scaled = a .* f_at;
    area = trapz(t_out, f_scaled);
    if area > 1e-6
        f_scaled = f_scaled / area; 
    end
end