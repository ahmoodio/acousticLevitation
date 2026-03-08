classdef transducer_array
    properties
        positions
        normals
        phases
        amplitudes
        frequency
        radius
        num_transducers
    end
    properties (Constant)
        c0 = 343.0;
    end
    properties (Dependent)
        wavelength
        wavenumber
        omega
    end
    methods
        function obj = transducer_array(cfg)
            if nargin<1, cfg=struct(); end
            obj.frequency = gf(cfg,'frequency',40000);
            obj.radius    = gf(cfg,'radius',5e-3);
            switch gf(cfg,'type','opposing')
                case 'opposing'
                    obj = obj.build_opposing(cfg);
                case 'single_sided'
                    obj = obj.build_single_sided(cfg);
                case 'custom'
                    obj.positions       = cfg.positions;
                    obj.normals         = cfg.normals;
                    obj.phases          = cfg.phases;
                    obj.amplitudes      = cfg.amplitudes;
                    obj.num_transducers = size(cfg.positions,1);
            end
        end
        function v = get.wavelength(o)
            v = o.c0 / o.frequency;
        end
        function v = get.wavenumber(o)
            v = 2*pi / o.wavelength;
        end
        function v = get.omega(o)
            v = 2*pi * o.frequency;
        end
        function p = pressure_at(obj, pts)
            k = obj.wavenumber;
            a = obj.radius;
            M = size(pts,1);
            p = zeros(M,1);
            for t = 1:obj.num_transducers
                rt = obj.positions(t,:);
                nt = obj.normals(t,:);
                A  = obj.amplitudes(t);
                ph = obj.phases(t);
                dv = pts - rt;
                r  = sqrt(sum(dv.^2, 2));
                ct = (dv * nt') ./ max(r, 1e-15);
                ct = max(ct, 0);
                st = sqrt(max(1 - ct.^2, 0));
                kas = k * a * st;
                D = ones(M,1);
                idx = abs(kas) > 1e-10;
                D(idx) = 2*besselj(1, kas(idx)) ./ kas(idx);
                contrib = A .* D .* exp(1i*(k*r + ph)) ./ max(r, 1e-15);
                contrib(ct <= 0) = 0;
                p = p + contrib;
            end
        end
        function obj = optimise_phases(obj, target)
            k = obj.wavenumber;
            for iter = 1:30
                pc = obj.pressure_at(target);
                for t = 1:obj.num_transducers
                    d = norm(obj.positions(t,:) - target);
                    obj.phases(t) = obj.phases(t) - angle(pc) + k*d;
                end
                obj.phases = mod(obj.phases + pi, 2*pi) - pi;
            end
        end
    end
    methods (Access = private)
        function obj = build_opposing(obj, c)
            ns  = gf(c,'n_side',6);
            sp  = gf(c,'spacing',10.5e-3);
            gap = gf(c,'gap',0.05);
            A0  = gf(c,'amplitude',3.0);
            [X,Y] = meshgrid((-(ns-1)/2:(ns-1)/2)*sp);
            n = numel(X);
            pb = [X(:), Y(:), -gap/2*ones(n,1)];
            nb = repmat([0 0 1], n, 1);
            pt = [X(:), Y(:),  gap/2*ones(n,1)];
            nt = repmat([0 0 -1], n, 1);
            obj.positions       = [pb; pt];
            obj.normals         = [nb; nt];
            obj.num_transducers = 2*n;
            obj.amplitudes      = A0 * ones(2*n, 1);
            obj.phases          = [zeros(n,1); pi*ones(n,1)];
        end
        function obj = build_single_sided(obj, c)
            ns = gf(c,'n_side',10);
            sp = gf(c,'spacing',10.5e-3);
            A0 = gf(c,'amplitude',8.0);
            [X,Y] = meshgrid((-(ns-1)/2:(ns-1)/2)*sp);
            n = numel(X);
            obj.positions       = [X(:), Y(:), zeros(n,1)];
            obj.normals         = repmat([0 0 1], n, 1);
            obj.num_transducers = n;
            obj.amplitudes      = A0 * ones(n,1);
            f1 = gf(c,'focus1',[0 0 0.04]);
            f2 = gf(c,'focus2',[0 0 0.06]);
            k  = obj.wavenumber;
            p1 = zeros(n,1);
            p2 = zeros(n,1);
            for i = 1:n
                p1(i) = -k * norm(obj.positions(i,:) - f1);
                p2(i) = -k * norm(obj.positions(i,:) - f2) + pi;
            end
            obj.phases = angle(exp(1i*p1) + exp(1i*p2));
        end
    end
end
function v = gf(s, f, d)
    if isfield(s, f)
        v = s.(f);
    else
        v = d;
    end
end
