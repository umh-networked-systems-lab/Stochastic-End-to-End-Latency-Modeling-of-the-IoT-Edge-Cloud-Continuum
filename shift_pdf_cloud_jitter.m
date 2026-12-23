function f_shifted = shift_pdf_cloud_jitter(t, f, shift_val)
% SHIFT_PDF_CLOUD_JITTER
%   Shifts a PDF f(t) rightwards by deterministic delay shift_val (seconds).

    dt        = t(2) - t(1);
    shift_idx = round(shift_val / dt);
    f_shifted = zeros(size(f));

    if shift_idx <= 0
        f_shifted = f;
    elseif shift_idx < length(t)
        f_shifted((shift_idx + 1):end) = f(1:(end - shift_idx));
    else
        f_shifted(end) = 1.0 / dt;
    end

    area = trapz(t, f_shifted);
    if area > 0
        f_shifted = f_shifted / area;
    end
end
