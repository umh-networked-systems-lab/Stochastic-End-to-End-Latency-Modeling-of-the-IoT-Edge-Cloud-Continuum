function [tC, fC] = cloud_conv_full(tA, fA, tB, fB, dt)
    fC = conv(fA, fB, 'full') * dt;
    tC = linspace(tA(1)+tB(1), tA(end)+tB(end), numel(fC));
    if sum(fC) > 0, fC = fC / trapz(tC, fC); end
end