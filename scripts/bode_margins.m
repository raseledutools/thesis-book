% bode_margins.m
% Loop gain T1(s) = Gc*Gvd*H/Vp, crossover frequency and margins
% in the buck, nominal and boost modes.
clear; close all; clc;
if exist('OCTAVE_VERSION', 'builtin'), pkg load control; end

mode = {'Buck', 'Nominal', 'Boost'};
Vin  = [14    12    10];
D    = [0.49  0.52  0.57];
Vp   = [3.08  8.49  13.90];                     % simulated carrier peaks (V)

[Gc, H] = kfactor_design();
w = 2*pi*logspace(1, 5, 2000);

figure; 
for k = 1:3
  Gvd = transfer_functions(Vin(k), D(k));
  T = Gc*Gvd*H/Vp(k);
  [gm, pm, w1, w2] = margin(T);                 % two crossover outputs
  fprintf('%-8s fc = %.2f kHz, GM = %.2f dB, PM = %.2f deg\n', ...
         mode{k}, w2/(2*pi*1e3), 20*log10(gm), pm);
  [mag, ph] = bode(T, w);
  subplot(2,1,1); semilogx(w/(2*pi), 20*log10(squeeze(mag))); hold on;
  subplot(2,1,2); semilogx(w/(2*pi), squeeze(ph));            hold on;
end
subplot(2,1,1); grid on; ylabel('Magnitude (dB)'); legend(mode);
subplot(2,1,2); grid on; ylabel('Phase (deg)'); xlabel('Frequency (Hz)');
