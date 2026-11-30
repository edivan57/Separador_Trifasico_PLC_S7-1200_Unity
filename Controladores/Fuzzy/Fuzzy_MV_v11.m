function mv = Fuzzy_MV(u_fis, reset)
% Convierte las 3 salidas del FIS en aperturas de valvula.
%
%   u_fis = [u_vpw; u_vpc; u_vpg]   (salida del FIS, rango [-1,1])
%   mv    = [vpw;   vpc;   vpg  ]   saturadas en [0.01, 0.99]
%
% Debe ejecutarse a Ts = 0.1 s (subsistema Fuzzy_ con Sample time = 0.1).
%
%#codegen

% ---------------- Ganancias de integracion ----------------
% v11: resintonia con el modelo corregido, Kcv_v10 * K_ref/K_corr (0.7874 / 0.7819 / 1.943)
Kcv = [3.15; 1.955; 4.372];    % por muestra de 0.1 s (v10: 4.0; 2.5; 2.25)

% ---------------- Limites de la apertura ----------------
MV_MIN = 0.01;
MV_MAX = 0.99;

cv0 = [MV_MIN; MV_MIN; MV_MIN];   % arranque desde el minimo, como el script

% ---------------- Limitador de velocidad (opcional) ----------------
% Desactivado por defecto para no alterar la respuesta validada.
% Poner en true si reaparece el chattering de vpg: recorta los saltos
% grandes (se midieron incrementos de hasta 0.154 en una sola ejecucion)
RATE_ENABLE = true;
RATE_MAX    = [0.10; 0.10; 0.03];   % por muestra de 0.1 s

% ---------------- Estados persistentes ----------------
persistent cv cv_ant initialized

if isempty(initialized) || reset ~= 0
    cv     = cv0;
    cv_ant = cv0;
    initialized = true;
end

% ---------------- Integracion del mando difuso ----------------
cv = cv + Kcv .* u_fis(:);

% Anti-windup: el acumulador se limita al mismo rango que la apertura
for i = 1:3
    if cv(i) > MV_MAX
        cv(i) = MV_MAX;
    elseif cv(i) < MV_MIN
        cv(i) = MV_MIN;
    end
end

% ---------------- Limitador de velocidad ----------------
if RATE_ENABLE
    for i = 1:3
        d = cv(i) - cv_ant(i);
        if d > RATE_MAX(i)
            cv(i) = cv_ant(i) + RATE_MAX(i);
        elseif d < -RATE_MAX(i)
            cv(i) = cv_ant(i) - RATE_MAX(i);
        end
    end
end

cv_ant = cv;

% ---------------- Salida ----------------
mv = cv;

end