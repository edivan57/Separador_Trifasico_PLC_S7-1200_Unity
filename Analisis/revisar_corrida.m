function R = revisar_corrida(archivo)

S = load(archivo);
if isfield(S, 'S'), S = S.S; end
FT = 1/0.3048;  N = 10000;
e = [S.hws(1:N) - S.hw(1:N), S.hbs(1:N) - S.hb(1:N), S.pgs(1:N) - S.pg(1:N)];
iae = 0.1*sum(abs(e)) .* [FT FT 1];
u = [S.vpw(1:N), S.vpc(1:N), S.vpg(1:N)];
tv = 100*sum(abs(diff(u)));
mp = [mp_ho(S, 500), mp_ho(S, 900)];
fprintf('%s\n', archivo);
fprintf('  IAE Hw / Ho [ft*s] / Pg [psi*s] = %.3f / %.3f / %.1f\n', iae);
fprintf('  TV uw / uo / ug [p.p.]          = %.0f / %.0f / %.0f (total %.0f)\n', tv, sum(tv));
fprintf('  Sobreimpulso de Ho a 500 / 900 s = %.1f / %.1f %%\n', mp);
R = struct('iae', iae, 'tv', tv, 'mp_ho', mp);
end

function m = mp_ho(S, t0)
k0 = round(t0/0.1) + 1;
A  = S.hbs(k0) - S.hbs(k0-1);
k  = k0:min(k0 + 999, numel(S.hb));
m  = 100/abs(A) * max(0, max(sign(A)*(S.hb(k) - S.hbs(k0))));
end
