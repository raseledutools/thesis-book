% transfer_functions.m
% Small-signal state-space averaged model of the inverting buck-boost
% converter (Chapter II equations) with the values of the Simulink models.
% Usage: [Gvd, Gvg, op] = transfer_functions(Vin, D)
function [Gvd, Gvg, op] = transfer_functions(Vin, D)
  if nargin < 2, Vin = 12; D = 0.52; end
  if exist('OCTAVE_VERSION', 'builtin'), pkg load control; end

  L = 150e-6;  C = 470e-6;  R = 10;            % power stage
  rin = 0;  rm = 0.001;  rL = 0;  rD = 0.001;  % parasitic resistances (ohm)
  rC = 1e-6;  Vfd = 0.8;                       % capacitor ESR, diode drop

  Dp = 1 - D;
  r3 = R/(R + rC);
  r1 = rin + rm + rL;
  r2 = rL + rD + r3*rC;

  A1 = [-r1/L 0; 0 -1/((R + rC)*C)];
  A2 = [-r2/L -r3/L; r3/C -1/((R + rC)*C)];
  B1 = [1/L 0; 0 0];
  B2 = [0 -1/L; 0 0];
  C1 = [0 r3];
  C2 = [r3*rC r3];

  A = D*A1 + Dp*A2;  B = D*B1 + Dp*B2;  Co = D*C1 + Dp*C2;
  U = [Vin; Vfd];
  X = -A\(B*U);

  Bd = (A1 - A2)*X + (B1 - B2)*U;
  Ed = (C1 - C2)*X;

  Gvd = tf(ss(A, Bd, Co, Ed));
  Gvg = tf(ss(A, B(:,1), Co, 0));

  op.IL   = X(1);
  op.Vout = Co*X;
  op.fz_rhp = (R*Dp^2 - D*(D*r1 + Dp*r2))/(2*pi*D*L);
end
