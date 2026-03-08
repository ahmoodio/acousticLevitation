function [U, F] = gorkov(prms, vrms, med, dx, drop)
    if nargin < 5
        drop = struct('rho_d', 998, 'c_d', 1481, 'R', 1e-3);
    end
    rho0  = med.rho0;
    c0    = med.c0;
    rho_d = drop.rho_d;
    c_d   = drop.c_d;
    R     = drop.R;
    kap0 = 1 / (rho0 * c0^2);
    kapd = 1 / (rho_d * c_d^2);
    f1   = 1 - kapd / kap0;
    f2   = 2 * (rho_d - rho0) / (2*rho_d + rho0);
    V    = (4/3) * pi * R^3;
    p2 = prms.^2;
    v2 = vrms(:,:,:,1).^2 + vrms(:,:,:,2).^2 + vrms(:,:,:,3).^2;
    U = V * (f1 * p2 / (2*rho0*c0^2) - 3*f2*rho0*v2/4);
    [Fx, Fy, Fz] = gradient(-U, dx, dx, dx);
    F = cat(4, Fx, Fy, Fz);
    Fg   = rho_d * V * 9.81;
    Fmax = max(Fz(:));
    fprintf('  f1=%.4f  f2=%.4f\n', f1, f2);
    fprintf('  Weight=%.3e N  maxFz=%.3e N\n', Fg, Fmax);
    if Fmax > Fg
        fprintf('  ** Levitation IS possible **\n');
    else
        fprintf('  ** WARNING: increase power **\n');
    end
end
