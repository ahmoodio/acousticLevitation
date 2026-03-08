clear; close all; clc;
dd = fullfile('..','openfoam','acousticLevitationCase',...
              'postProcessing','dropletPosition');
if ~isfolder(dd)
    warning('No postProcessing data found. Run OpenFOAM first.');
    return
end
tds = dir(dd);
tds = tds([tds.isdir] & ~ismember({tds.name}, {'.','..'}));
t = []; x = []; y = []; z = []; vol = [];
for i = 1:numel(tds)
    fp = fullfile(dd, tds(i).name, 'position.dat');
    if ~isfile(fp), continue; end
    d = dlmread(fp);
    t   = [t;   d(:,1)];
    x   = [x;   d(:,2)];
    y   = [y;   d(:,3)];
    z   = [z;   d(:,4)];
    if size(d,2) >= 5
        vol = [vol; d(:,5)];
    end
end
[t, si] = sort(t);
x = x(si); y = y(si); z = z(si);
if ~isempty(vol), vol = vol(si); end
figure('Position', [100 100 1400 800]);
subplot(2,2,1);
plot(t*1e3, z*1e3, 'b', 'LineWidth', 1.5);
xlabel('t [ms]'); ylabel('z [mm]'); title('Vertical'); grid on;
subplot(2,2,2);
plot(t*1e3, x*1e3, 'r', t*1e3, y*1e3, 'g', 'LineWidth', 1.5);
xlabel('t [ms]'); ylabel('[mm]'); legend('x','y'); title('Lateral'); grid on;
subplot(2,2,3);
plot3(x*1e3, y*1e3, z*1e3, 'b', 'LineWidth', 1.5);
xlabel('x'); ylabel('y'); zlabel('z'); title('3D Trajectory');
grid on; axis equal;
subplot(2,2,4);
if ~isempty(vol)
    Re = (3*vol/(4*pi)).^(1/3);
    plot(t*1e3, Re*1e3, 'k', 'LineWidth', 1.5);
    xlabel('t [ms]'); ylabel('R [mm]'); title('Effective Radius'); grid on;
end
sgtitle('Acoustic Levitation Post-Processing');
saveas(gcf, 'droplet_trajectory.png');
if numel(t) > 100
    zd = z - mean(z);
    dt_avg = mean(diff(t));
    fs = 1/dt_avg;
    Nf = 2^nextpow2(numel(zd));
    Zf = fft(zd, Nf);
    fa = fs * (0:Nf/2-1) / Nf;
    Ps = 2 * abs(Zf(1:Nf/2)) / numel(zd);
    figure;
    plot(fa, Ps, 'b', 'LineWidth', 1.5);
    xlabel('f [Hz]'); ylabel('Amplitude [m]');
    title('Oscillation Spectrum'); xlim([0 500]); grid on;
    saveas(gcf, 'oscillation_spectrum.png');
end
fprintf('Post-processing complete.\n');
