classdef acoustic_field
    properties
        array
        medium
        res
    end
    methods
        function obj = acoustic_field(arr, med)
            if nargin < 2
                med = struct('rho0', 1.225, 'c0', 343);
            end
            obj.array  = arr;
            obj.medium = med;
            obj.res    = arr.wavelength / 10;
        end
        function [X, Y, Z, Pabs, Pcx] = field_2D(obj, plane, spos, bnd, rs)
            if nargin < 5, rs = obj.res; end
            if nargin < 4, bnd = [-0.04 0.04 -0.04 0.04]; end
            v1 = bnd(1):rs:bnd(2);
            v2 = bnd(3):rs:bnd(4);
            [V1, V2] = meshgrid(v1, v2);
            switch plane
                case 'xz'
                    X = V1; Z = V2; Y = spos * ones(size(X));
                case 'xy'
                    X = V1; Y = V2; Z = spos * ones(size(X));
                case 'yz'
                    Y = V1; Z = V2; X = spos * ones(size(Y));
            end
            pts = [X(:), Y(:), Z(:)];
            Pcx = reshape(obj.array.pressure_at(pts), size(X));
            Pabs = abs(Pcx);
        end
        function [prms, vrms] = rms_fields_3D(obj, xr, yr, zr, rs)
            if nargin < 5, rs = obj.res; end
            x = xr(1):rs:xr(2);
            y = yr(1):rs:yr(2);
            z = zr(1):rs:zr(2);
            [X, Y, Z] = ndgrid(x, y, z);
            pts = [X(:), Y(:), Z(:)];
            N = size(pts, 1);
            fprintf('  Computing at %d points\n', N);
            pc   = obj.array.pressure_at(pts);
            prms = abs(pc) / sqrt(2);
            dx   = rs;
            rho0 = obj.medium.rho0;
            om   = obj.array.omega;
            vrms = zeros(N, 3);
            for d = 1:3
                pp = pts; pm = pts;
                pp(:,d) = pp(:,d) + dx/2;
                pm(:,d) = pm(:,d) - dx/2;
                dp = (obj.array.pressure_at(pp) - obj.array.pressure_at(pm)) / dx;
                vc = -dp / (1i * rho0 * om);
                vrms(:,d) = abs(vc) / sqrt(2);
            end
            nx = length(x); ny = length(y); nz = length(z);
            prms = reshape(prms, [nx ny nz]);
            vrms = cat(4, ...
                reshape(vrms(:,1), [nx ny nz]), ...
                reshape(vrms(:,2), [nx ny nz]), ...
                reshape(vrms(:,3), [nx ny nz]));
        end
        function export_to_openfoam(obj, casedir, xr, yr, zr, rs, drop)
            if nargin < 6, rs = obj.res; end
            if nargin < 7
                drop = struct('rho_d', 998, 'c_d', 1481, 'R', 1e-3);
            end
            [prms, vrms] = obj.rms_fields_3D(xr, yr, zr, rs);
            [~, F] = gorkov(prms, vrms, obj.medium, rs, drop);
            x = xr(1):rs:xr(2);
            y = yr(1):rs:yr(2);
            z = zr(1):rs:zr(2);
            write_of_vector(casedir, 'acousticForce', x, y, z, F);
            write_of_scalar(casedir, 'acousticPressure', x, y, z, prms);
            fprintf('  Exported to %s/0/\n', casedir);
        end
    end
end
