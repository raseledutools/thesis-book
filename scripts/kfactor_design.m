% kfactor_design.m
% Type-III compensator of the thesis.
% (a) Compensator used in the Simulink models.
% (b) Poles and zeros of the hardware network of reference [4].
function [Gc, H] = kfactor_design()
  if exist('OCTAVE_VERSION', 'builtin'), pkg load control; end

  H  = 2.5/12;                                  % Vref/|Vout|
  Gc = tf([2500 9.42e7 8.8725e10], [1 1.0053e5 2.526e9 0]);

  if nargout == 0
    R1 = 10e3;  R2 = 4.34e3;  R3 = 42.46;
    C1 = 0.63e-9;  C2 = 90e-9;  C3 = 52e-9;
    fz = [1/(R2*C2), 1/((R1 + R3)*C3)]/(2*pi);
    fp = [(C1 + C2)/(R2*C1*C2), 1/(R3*C3)]/(2*pi);
    fprintf('H = %.4f\n', H);
    fprintf('Simulink Gc zeros (Hz): %s\n', mat2str(sort(abs(zero(Gc))')/(2*pi), 4));
    fprintf('Simulink Gc poles (Hz): %s\n', mat2str(sort(abs(pole(Gc))')/(2*pi), 4));
    fprintf('Network of [4] zeros (Hz): %s\n', mat2str(fz, 4));
    fprintf('Network of [4] poles (Hz): %s\n', mat2str(fp, 4));
  end
end
