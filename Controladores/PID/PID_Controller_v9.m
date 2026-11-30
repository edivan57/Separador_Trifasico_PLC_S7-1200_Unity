function mv = PID_Controller(ref, y, reset)
%#codegen
% ==========================================================
%   u(k) = u(k-1) + q0*e(k) + q1*e(k-1) + q2*e(k-2)
%
%   q0 =  Kp*( 1 + Ts/(2*Ti) +   Td/Ts )
%   q1 = -Kp*( 1 - Ts/(2*Ti) + 2*Td/Ts )
%   q2 =  Kp*Td/Ts
%
% La salida u ES la apertura de valvula, saturada en [0.01, 0.99].
% Las tres valvulas son de SALIDA (abrir hace BAJAR la PV), por eso
% el error se toma como e = y - ref (accion inversa).
%
% Entradas: ref = [hw_sp; hb_sp; pg_sp], y = [hw; hb; pg], reset
% Salida:   mv  = [vpw; vpc; vpg]
% ==========================================================

Ts = 0.1;                          % [s] periodo de ejecucion real

% ==========================================================
%          hw       hb       pg
Kp = [  42.47;  11.257;   5.194];    % v8: 53.93; 14.395; 2.673
Ti = [   7.821;  2.702;   1.050];    % antes 10.95 y 4.350

Td = [   0.00;   0.000;   0.000];

% ==========================================================
% LIMITES Y ARRANQUE
% ==========================================================
mv_min   = 0.01;
mv_max   = 0.99;
rate_max = [0.030; 0.030; 0.030];      % por llamada = 0.30 /s con Ts = 0.1
mv0      = [0.6846; 0.2532; 0.4889];   % aperturas de equilibrio

% ==========================================================
% COEFICIENTES
% ==========================================================
q0 =  Kp .* (1.0 + Ts./(2.0.*Ti) +       Td./Ts);
q1 = -Kp .* (1.0 - Ts./(2.0.*Ti) + 2.0.*Td./Ts);
q2 =  Kp .*  Td ./ Ts;

% ==========================================================
% MEMORIAS
% ==========================================================
persistent e1 e2 u last_mv inicializado

if isempty(inicializado) || reset ~= 0
    e1 = zeros(3,1);
    e2 = zeros(3,1);
    u  = mv0;
    last_mv = mv0;
    inicializado = true;
end

% ==========================================================
% LEY DE CONTROL
% ==========================================================
e = y(:) - ref(:);                      % accion inversa

u = u + q0.*e + q1.*e1 + q2.*e2;

for i = 1:3                             % saturacion con memoria saturada
    if u(i) > mv_max                    % (anti-windup de la forma incremental)
        u(i) = mv_max;
    elseif u(i) < mv_min
        u(i) = mv_min;
    end
end

% ==========================================================
% LIMITADOR DE VELOCIDAD
% ==========================================================
mv = u;
for i = 1:3
    d = u(i) - last_mv(i);
    if d > rate_max(i)
        mv(i) = last_mv(i) + rate_max(i);
    elseif d < -rate_max(i)
        mv(i) = last_mv(i) - rate_max(i);
    end
end

u = mv;          % M4: la memoria guarda la apertura aplicada (anti-windup frente a saturacion y limitador)
last_mv = mv;
e2 = e1;
e1 = e;

end