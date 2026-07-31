function f_shifted = cloud_shift_pdf(t, f, shift_val)
    f_shifted = zeros(size(f));
    dt = t(2) - t(1);
    shift_idx = round(shift_val / dt);
    if shift_idx > 0 && shift_idx < length(t)
        f_shifted(shift_idx+1:end) = f(1:end-shift_idx);
    else
        f_shifted = f;
    end
    area = trapz(t, f_shifted);
    if area > 0, f_shifted = f_shifted / area; end
end