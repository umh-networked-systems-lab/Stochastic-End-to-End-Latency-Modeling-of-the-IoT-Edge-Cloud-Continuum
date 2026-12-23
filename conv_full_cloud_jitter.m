function fC = conv_full_cloud_jitter(fA, fB, dt)
% CONV_FULL_CLOUD_JITTER
%   Exact same-grid PDF convolution using zero-padded FFT (keeps exact grid alignment).

    N     = length(fA);
    N_fft = 2 ^ nextpow2(2 * N - 1);
    c_raw = real(ifft(fft(fA, N_fft) .* fft(fB, N_fft))) * dt;
    fC    = max(c_raw(1:N), 0.0);
    area  = trapz(fC) * dt;
    if area > 0
        fC = fC / area;
    end
end
