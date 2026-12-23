function [fT_ran, rho_ran, CS2_ran] = build_phy_pdf_cloud_jitter( ...
    Gbar_dB, lambda_ue, L_bits, bw_ue_Hz, scv_A, t, dt, Gmin_dB, rmax_bpsHz, t_proc_ran)
% BUILD_PHY_PDF_CLOUD_JITTER
%   Wrapper invoking the unified Rayleigh fading + Kingman GI/G/1 RAN model
%   (Eq. 21 + Eq. 30 + exact idle point-mass) so Edge and Cloud use identical RAN physics.

    [fT_ran, rho_ran, CS2_ran] = edge_build_phy_jitter( ...
        Gbar_dB, lambda_ue, L_bits, bw_ue_Hz, scv_A, t, dt, Gmin_dB, rmax_bpsHz, t_proc_ran);
end
