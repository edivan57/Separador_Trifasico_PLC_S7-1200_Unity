function xin = Fuzzy_Preprocess(ref, y, reset)
%   ref = [hw_sp; hb_sp; pg_sp]    y = [hw; hb; pg]
%   xin = [e_hw; de_hw; e_hb; de_hb; e_pg; de_pg]  -> FIS de 6 entradas
%
% Puerto reset: 0 = operacion normal, distinto de 0 = reinicia estados.
%#codegen

% ---------------- Escalas de entrada al FIS ----------------
%             hw     hb     pg
Ke  = [  0.30;  0.60;  0.09];    % escala del error
Kde = [ 22.00; 12.00;  3.00];    % escala de la derivada

% ---------------- Estados persistentes ----------------
persistent e_ant initialized

if isempty(initialized) || reset ~= 0
    e_ant = zeros(3,1);
    initialized = true;
end

% ---------------- Error (PV - SP) ----------------
e = y(:) - ref(:);

% ---------------- Derivada discreta (por muestra) ----------------
de    = e - e_ant;
e_ant = e;

% ---------------- Escalamiento ----------------
xin = zeros(6,1);
xin(1) = e(1)*Ke(1);   xin(2) = de(1)*Kde(1);
xin(3) = e(2)*Ke(2);   xin(4) = de(2)*Kde(2);
xin(5) = e(3)*Ke(3);   xin(6) = de(3)*Kde(3);

% ---------------- Saturacion de las entradas del FIS ----------------
% ACTIVADA (M5): sin saturar, si una entrada sale de [-1,1] ninguna MF dispara y el
% FIS devuelve el punto medio (0): el controlador dejaria de actuar con errores grandes.
SAT_XIN = true;

if SAT_XIN
    for i = 1:6
        if xin(i) > 1.0
            xin(i) = 1.0;
        elseif xin(i) < -1.0
            xin(i) = -1.0;
        end
    end
end

end