function info = regenerar_mpc_caja_scl(fuente, scl_actual, scl_nuevo, mpc_actual)


if nargin < 1 || isempty(fuente), fuente = 'TPSEP_MPC_v12.mat'; end
if nargin < 2 || isempty(scl_actual), scl_actual = 'Simulacion_Trifasico_MPC_v8_M6_caja_S71200.scl'; end
if nargin < 3 || isempty(scl_nuevo), scl_nuevo = 'Simulacion_Trifasico_MPC_v12_M6_caja_S71200.scl'; end
if nargin < 4 || isempty(mpc_actual)
    mpc_actual = {'TPSEP_MPC_diseno_P_M6.mat', 'TPSEP_MPC_v8_.mat', 'TPSEP_MPC_v8.mat'};
end
if ischar(mpc_actual), mpc_actual = {mpc_actual}; end
tol = 1e-9;

txt = fileread(scl_actual);
if ~isempty(strfind(txt, char([13 10]))), eol = char([13 10]); else, eol = char(10); end   % respeta CRLF
C = constantes_decl(txt);
if isempty(C), error('regenerar_mpc_caja_scl:sin_constantes', 'No encontre constantes ARRAY ... := [...] en %s.', scl_actual); end
iu = buscar(C, 'MPC_3_b_uoff');  ir = buscar(C, 'MPC_3_b_myoff');
if isempty(iu) || isempty(ir), error('regenerar_mpc_caja_scl:uoff', 'El SCL actual no tiene MPC_3_b_uoff o MPC_3_b_myoff.'); end
ny = numel(C(ir).valores);
fprintf('\nSCL actual: %s (%d constantes)\n', scl_actual, numel(C));

[~, ~, ext] = fileparts(fuente);
mapa = struct('campo', {}, 'variante', {}, 'err', {});
if strcmpi(ext, '.scl')
    % ---------- Modo 1: SCL generado por PLC Coder con el MPC nuevo ----------
    tg = fileread(fuente);
    G = arreglos_generado(tg);
    nuevos = cell(numel(C), 1);
    for i = 1:numel(C)
        n = numel(C(i).valores);
        if ~isfield(G, C(i).nombre)
            error('regenerar_mpc_caja_scl:falta', 'El SCL generado no tiene %s.', C(i).nombre);
        end
        w = G.(C(i).nombre);
        if numel(w) == n
            nuevos{i} = w(:);  mapa(i) = struct('campo', C(i).nombre, 'variante', 'mismo nombre', 'err', NaN);
        elseif mod(numel(w), n) == 0 && mod(n, ny) == 0
            nz = n/ny;  nb = numel(w)/n;
            R = reshape(sum(reshape(w(:), ny, nb, nz), 2), ny, nz);
            nuevos{i} = R(:);  mapa(i) = struct('campo', C(i).nombre, 'variante', sprintf('suma de %d bloques del horizonte', nb), 'err', NaN);
            fprintf('  Aviso: %s tiene %d valores en el SCL generado; se sumo a lo largo del horizonte.\n', C(i).nombre, numel(w));
        else
            error('regenerar_mpc_caja_scl:tamano', '%s tiene %d valores en el SCL generado y %d en el de cotas.', C(i).nombre, numel(w), n);
        end
    end
    lm = ultima_apertura_inicial(tg);
    if isempty(lm), lm = nuevos{iu}; end
    origen_nuevo = fuente;  origen_actual = '(no aplica)';
else
    % ---------- Modo 2: .mat con mpc1, con getCodeGenerationData ----------
    B = cargar_mpc(fuente);
    LB = candidatos_de(B);
    ok = false;  informe = '';
    for c = 1:numel(mpc_actual)
        if exist(mpc_actual{c}, 'file') ~= 2, continue; end
        A = cargar_mpc(mpc_actual{c});
        LA = candidatos_de(A);
        [mapa, ok, informe] = mapear(C, LA, A.ny, tol);
        fprintf('Con %s se reproducen %d de %d constantes del SCL actual.\n', mpc_actual{c}, sum([mapa.err] <= tol), numel(C));
        if ok, origen_actual = mpc_actual{c}; break; end
    end
    if ~ok
        error('regenerar_mpc_caja_scl:mapa', ['Ningun MPC de la lista reproduce todas las constantes del SCL actual; ' ...
              'no se escribio nada.\n%s\nPase como cuarto argumento el .mat que produjo el SCL, o use el modo .scl.'], informe);
    end
    if A.ny ~= B.ny || A.P ~= B.P
        error('regenerar_mpc_caja_scl:dimension', 'El MPC nuevo tiene otra dimension (ny %d/%d, P %d/%d).', A.ny, B.ny, A.P, B.P);
    end
    nuevos = cell(numel(C), 1);
    for i = 1:numel(C)
        F = valor_de(LB, mapa(i).campo);
        w = transformar(F, mapa(i).variante, B.ny);
        if numel(w) ~= numel(C(i).valores)
            error('regenerar_mpc_caja_scl:tamano', '%s: el MPC nuevo da %d valores y el SCL tiene %d.', C(i).nombre, numel(w), numel(C(i).valores));
        end
        nuevos{i} = w(:);
    end
    lm = B.lastmove;
    if isempty(lm), lm = nuevos{iu}; end
    origen_nuevo = fuente;
end

% Constantes enteras (indices de restricciones): deben quedar iguales, porque el codigo las supone
for i = 1:numel(C)
    if any(strcmp(C(i).tipo, {'DINT', 'INT', 'SINT'})) && ~isequal(round(nuevos{i}(:)), round(C(i).valores(:)))
        error('regenerar_mpc_caja_scl:estructura', ['%s cambio con el MPC nuevo: la estructura de restricciones ya no es ' ...
              'la del SCL de cotas. No se escribio nada.'], C(i).nombre);
    end
end

uoff_old = C(iu).valores(:);  uoff_new = nuevos{iu}(:);  lm = lm(:);
if numel(lm) ~= numel(uoff_new), lm = uoff_new; end

% ---------- Reemplazos: valores iniciales y literales del codigo ----------
rep = struct('ini', {}, 'fin', {}, 'texto', {});
for i = 1:numel(C)
    sangria = '        ';
    rep(end+1) = struct('ini', C(i).ini, 'fin', C(i).fin, 'texto', lista(nuevos{i}, C(i).tipo, sangria, eol)); %#ok<AGROW>
end
[s_l, e_l, lit] = regexp(txt, '(?<![\w.])\d+\.\d+(?:[eE][-+]?\d+)?', 'start', 'end', 'match');
nlit = 0;
for k = 1:numel(lit)
    if any(s_l(k) >= [C.ini] & s_l(k) <= [C.fin]), continue; end
    x = str2double(lit{k});
    j = find(abs(x - uoff_old) <= 1e-12*max(1, abs(uoff_old)), 1);
    if isempty(j), continue; end
    % linea del literal: si es la carga inicial de last_mv_DSTATE[i], va la ultima apertura inicial
    a = find(txt(1:s_l(k)) == char(10), 1, 'last');  if isempty(a), a = 0; end
    linea = txt(a+1:s_l(k));
    t = regexp(linea, 'last_mv_DSTATE\[(\d+)\]\s*:=\s*$', 'tokens', 'once');
    if ~isempty(t), valor = lm(str2double(t{1}) + 1); else, valor = uoff_new(j); end
    rep(end+1) = struct('ini', s_l(k), 'fin', e_l(k), 'texto', fmt(valor, 'REAL')); %#ok<AGROW>
    nlit = nlit + 1;
end
[~, orden] = sort([rep.ini], 'descend');
out = txt;
for k = orden
    out = [out(1:rep(k).ini-1) rep(k).texto out(rep(k).fin+1:end)];
end

% ---------- Cabecera ----------
[~, base_act, ext_act] = fileparts(scl_actual);  [~, base_new, ext_new] = fileparts(scl_nuevo);
out = strrep_once(out, [base_act ext_act], [base_new ext_new]);
nota = sprintf([' * REGENERADO (%s) con regenerar_mpc_caja_scl.m: constantes del MPC de %s.\n' ...
                ' * Constantes anteriores: %s. El codigo es el mismo; cambian solo los valores iniciales de\n' ...
                ' * las constantes y los literales de la apertura nominal.\n'], ...
               datestr(now, 'yyyy-mm-dd'), origen_nuevo, scl_actual);
nota = strrep(nota, char(10), eol);
p = strfind(out, char(10));
out = [out(1:p(1)) nota out(p(1)+1:end)];

fid = fopen(scl_nuevo, 'w');
if fid < 0, error('regenerar_mpc_caja_scl:escritura', 'No pude escribir %s.', scl_nuevo); end
fwrite(fid, out, 'char');  fclose(fid);

% ---------- Comprobaciones ----------
C2 = constantes_decl(out);
err_rt = 0;
for i = 1:numel(C)
    i2 = buscar(C2, C(i).nombre);
    err_rt = max(err_rt, max(abs(C2(i2).valores(:) - nuevos{i}(:)) ./ max(1, abs(nuevos{i}(:)))));
end
esq_a = esqueleto(txt);  esq_b = esqueleto(out);
mismo_codigo = strcmp(esq_a, esq_b);

fprintf('\n%-22s %-34s %-28s %10s %12s\n', 'Constante', 'Sale de', 'Orden', 'Err. actual', 'Cambio max.');
for i = 1:numel(C)
    cambio = max(abs(nuevos{i}(:) - C(i).valores(:)) ./ max(1, abs(C(i).valores(:))));
    if isnan(mapa(i).err), e = '-'; else, e = sprintf('%.1e', mapa(i).err); end
    fprintf('%-22s %-34s %-28s %10s %12.3g\n', C(i).nombre, mapa(i).campo, mapa(i).variante, e, cambio);
end
fprintf('\nApertura nominal (uoff):    %s -> %s %%\n', mat2str(100*uoff_old', 5), mat2str(100*uoff_new', 5));
fprintf('Ultima apertura inicial:    %s %%\n', mat2str(100*lm', 5));
fprintf('Literales del codigo cambiados: %d\n', nlit);
fprintf('Lectura del archivo escrito: error relativo max %.1e\n', err_rt);
if mismo_codigo
    fprintf('Codigo: identico al del SCL actual salvo numeros y cabecera.\n');
else
    warning('regenerar_mpc_caja_scl:codigo', 'El codigo del SCL nuevo difiere del actual en algo mas que numeros. Reviselo.');
end
fprintf('Escrito: %s\n', scl_nuevo);
fprintf('MPC que produjo el SCL actual: %s\n', origen_actual);

info = struct('mapa', mapa, 'uoff_anterior', uoff_old, 'uoff_nueva', uoff_new, 'ultima_apertura', lm, ...
              'literales', nlit, 'mismo_codigo', mismo_codigo, 'archivo', scl_nuevo);
end

% =====================================================================================================
function C = constantes_decl(txt)
pat = '(\w+)\s*:\s*ARRAY\s*\[\s*(\d+)\s*\.\.\s*(\d+)\s*\]\s*OF\s*(\w+)\s*:=\s*\[([^\]]*)\]';
[tok, ext] = regexp(txt, pat, 'tokens', 'tokenExtents');
C = struct('nombre', {}, 'tipo', {}, 'valores', {}, 'ini', {}, 'fin', {});
for i = 1:numel(tok)
    t = tok{i};  e = ext{i};
    partes = regexp(strtrim(t{5}), '[,\s]+', 'split');
    partes = partes(~cellfun(@isempty, partes));
    v = str2double(partes);
    n = str2double(t{3}) - str2double(t{2}) + 1;
    if numel(v) ~= n || any(isnan(v))
        error('regenerar_mpc_caja_scl:lectura', 'No pude leer los %d valores de %s.', n, t{1});
    end
    C(end+1) = struct('nombre', t{1}, 'tipo', upper(t{4}), 'valores', v(:), 'ini', e(5,1), 'fin', e(5,2)); %#ok<AGROW>
end
end

function i = buscar(C, nombre)
i = find(strcmp({C.nombre}, nombre), 1);
end

function G = arreglos_generado(txt)
% Constantes de un SCL de PLC Coder: valores iniciales de la declaracion y asignaciones
% elemento a elemento (bloque need_init). Solo se usan las que tienen el nombre de una constante.
txt = regexprep(txt, '\(\*[\s\S]*?\*\)', '');
G = struct();
D = constantes_decl(txt);
for i = 1:numel(D), G.(D(i).nombre) = D(i).valores; end
tok = regexp(txt, '(\w+)\[(\d+)\]\s*:=\s*(-?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?)\s*;', 'tokens');
for k = 1:numel(tok)
    nom = tok{k}{1};
    if isfield(G, nom) && ~isfield(G, [nom '__asig']), continue; end   % ya tiene valor inicial
    idx = str2double(tok{k}{2}) + 1;  val = str2double(tok{k}{3});
    if ~isfield(G, nom), G.(nom) = []; G.([nom '__asig']) = true; end
    v = G.(nom);  v(idx, 1) = val;  G.(nom) = v;
end
end

function lm = ultima_apertura_inicial(txt)
tok = regexp(txt, 'last_mv_DSTATE\[(\d+)\]\s*:=\s*(-?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?)\s*;', 'tokens');
lm = [];
for k = 1:numel(tok)
    i = str2double(tok{k}{1}) + 1;
    if isempty(lm) || numel(lm) < i || lm(i) == 0, lm(i, 1) = str2double(tok{k}{2}); end
end
end

function R = cargar_mpc(archivo)
S = load(archivo);
if isfield(S, 'prueba_cfg')          % solo para probar el script sin el toolbox
    R = struct('cfg', S.prueba_cfg, 'st', S.prueba_st, 'x0', [], 'ny', S.prueba_ny, 'P', S.prueba_P, ...
               'lastmove', S.prueba_st.LastMove(:), 'archivo', archivo);
    return
end
if ~isfield(S, 'mpc1'), error('regenerar_mpc_caja_scl:mpc1', '%s no tiene mpc1.', archivo); end
m = S.mpc1;  x0 = [];
if isfield(S, 'xmpc0'), x0 = S.xmpc0; end
if isempty(x0)
    [cfg, st] = getCodeGenerationData(m);
else
    try
        [cfg, st] = getCodeGenerationData(m, 'InitialState', x0);
    catch
        [cfg, st] = getCodeGenerationData(m);
    end
end
lm = [];
if ~isempty(x0), try, lm = x0.LastMove(:); catch, lm = []; end, end
if isempty(lm), try, lm = st.LastMove(:); catch, lm = []; end, end
R = struct('cfg', cfg, 'st', st, 'x0', x0, 'ny', numel(m.OV), 'P', m.PredictionHorizon, 'lastmove', lm, 'archivo', archivo);
end

function L = candidatos_de(R)
L = struct('nombre', {}, 'valor', {});
L = agregar(L, R.cfg, 'cfg.');
L = agregar(L, R.st, 'st.');
try
    x = [R.st.Plant(:); R.st.Disturbance(:); R.st.Noise(:)];
    L(end+1) = struct('nombre', 'st.[Plant;Disturbance;Noise]', 'valor', x);
catch
end
if ~isempty(R.x0)
    try
        x = [R.x0.Plant(:); R.x0.Disturbance(:); R.x0.Noise(:)];
        L(end+1) = struct('nombre', 'xmpc0.[Plant;Disturbance;Noise]', 'valor', x);
    catch
    end
end
end

function L = agregar(L, S, pref)
if ~isstruct(S), return; end
f = fieldnames(S);
for k = 1:numel(f)
    v = S.(f{k});
    if (isnumeric(v) || islogical(v)) && ~isempty(v)
        L(end+1) = struct('nombre', [pref f{k}], 'valor', double(full(v))); %#ok<AGROW>
    end
end
end

function [mapa, ok, informe] = mapear(C, L, ny, tol)
% Para cada constante del SCL, el campo (y el orden) de getCodeGenerationData que la reproduce.
% Entre los que la reproducen, se prefiere el de nombre parecido (p. ej. Kx para MPC_3_b_Kx).
mapa = struct('campo', {}, 'variante', {}, 'err', {});
informe = '';
for i = 1:numel(C)
    v = C(i).valores(:);  n = numel(v);  esc = max(1, max(abs(v)));
    pista = pista_de(C(i).nombre);
    cand = struct('campo', {}, 'variante', {}, 'err', {}, 'pista', {});
    for k = 1:numel(L)
        V = variantes(L(k).valor, n, ny);
        for q = 1:numel(V)
            err = max(abs(V(q).w - v)) / esc;
            es_pista = ~isempty(pista) && ~isempty(strfind(lower(L(k).nombre), pista));
            cand(end+1) = struct('campo', L(k).nombre, 'variante', V(q).nombre, 'err', err, 'pista', es_pista); %#ok<AGROW>
        end
    end
    if isempty(cand)
        mapa(i) = struct('campo', '(ninguno)', 'variante', '-', 'err', Inf); %#ok<AGROW>
    else
        e = [cand.err];  buenos = find(e <= tol);
        if ~isempty(buenos)
            conpista = buenos([cand(buenos).pista]);
            if ~isempty(conpista), buenos = conpista; end
            [~, m] = min(e(buenos));  sel = buenos(m);
        else
            [~, sel] = min(e);
        end
        mapa(i) = rmfield(cand(sel), 'pista'); %#ok<AGROW>
    end
    if mapa(i).err > tol
        informe = sprintf('%s  %s: el candidato mas cercano es %s (%s), error %.2e\n', informe, C(i).nombre, ...
                          mapa(i).campo, mapa(i).variante, mapa(i).err);
    end
end
ok = all([mapa.err] <= tol);
end

function p = pista_de(nombre)
n = lower(nombre);
if ~isempty(strfind(n, 'initialcond')), p = 'plant'; return; end
t = regexp(n, '_b_(\w+)$', 'tokens', 'once');
if isempty(t), p = ''; else, p = t{1}; end
if strcmp(p, 'myoff'), p = 'yoff'; end
end

function V = variantes(F, n, ny)
V = struct('nombre', {}, 'w', {});
if isempty(F), return; end
[r, c] = size(F);
if numel(F) == n
    V(end+1) = struct('nombre', 'directo', 'w', F(:));
    if r > 1 && c > 1, Ft = F.'; V(end+1) = struct('nombre', 'traspuesto', 'w', Ft(:)); end
end
if mod(r, ny) == 0 && r > ny && ny*c == n
    R = reshape(sum(reshape(F, ny, r/ny, c), 2), ny, c);  Rt = R.';
    V(end+1) = struct('nombre', 'suma horizonte (filas)', 'w', R(:));
    V(end+1) = struct('nombre', 'suma horizonte (filas), trasp.', 'w', Rt(:));
end
if mod(c, ny) == 0 && c > ny && ny*r == n
    Ft = F.';  R = reshape(sum(reshape(Ft, ny, c/ny, r), 2), ny, r);  Rt = R.';
    V(end+1) = struct('nombre', 'suma horizonte (columnas)', 'w', R(:));
    V(end+1) = struct('nombre', 'suma horizonte (columnas), trasp.', 'w', Rt(:));
end
end

function w = transformar(F, variante, ny)
[r, c] = size(F);
switch variante
    case 'directo', w = F(:);
    case 'traspuesto', Ft = F.'; w = Ft(:);
    case 'suma horizonte (filas)', R = reshape(sum(reshape(F, ny, r/ny, c), 2), ny, c); w = R(:);
    case 'suma horizonte (filas), trasp.', R = reshape(sum(reshape(F, ny, r/ny, c), 2), ny, c); Rt = R.'; w = Rt(:);
    case 'suma horizonte (columnas)', Ft = F.'; R = reshape(sum(reshape(Ft, ny, c/ny, r), 2), ny, r); w = R(:);
    case 'suma horizonte (columnas), trasp.', Ft = F.'; R = reshape(sum(reshape(Ft, ny, c/ny, r), 2), ny, r); Rt = R.'; w = Rt(:);
    otherwise, error('regenerar_mpc_caja_scl:variante', 'Variante desconocida: %s', variante);
end
end

function F = valor_de(L, nombre)
k = find(strcmp({L.nombre}, nombre), 1);
if isempty(k), error('regenerar_mpc_caja_scl:campo', 'El MPC nuevo no tiene %s.', nombre); end
F = L(k).valor;
end

function s = lista(w, tipo, sangria, eol)
partes = cell(1, numel(w));
for k = 1:numel(w), partes{k} = fmt(w(k), tipo); end
lineas = {};
for k = 1:6:numel(partes)
    lineas{end+1} = strjoin(partes(k:min(k+5, numel(partes))), ','); %#ok<AGROW>
end
s = strjoin(lineas, [',' eol sangria]);
end

function s = fmt(x, tipo)
if any(strcmp(tipo, {'DINT', 'INT', 'SINT'})), s = sprintf('%d', round(x)); return; end
if ~isfinite(x), error('regenerar_mpc_caja_scl:no_finito', 'Constante no finita: %g', x); end
if x == 0, s = '0.0'; return; end
for p = 15:17
    s = sprintf(['%.' num2str(p) 'g'], x);
    if str2double(s) == x, break; end
end
s = regexprep(s, 'e\+?(-?)0*(\d)', 'E$1$2');
if isempty(strfind(s, '.'))
    k = strfind(s, 'E');
    if isempty(k), s = [s '.0']; else, s = [s(1:k(1)-1) '.0' s(k(1):end)]; end
end
end

function e = esqueleto(t)
% Texto sin comentarios y con todos los numeros cambiados por #: sirve para comparar el codigo
t = regexprep(t, '\(\*[\s\S]*?\*\)', '');
t = regexprep(t, '(?<![\w.])-?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?', '#');
t = regexprep(t, '\s+', '');
e = t;
end

function s = strrep_once(s, a, b)
k = strfind(s, a);
if ~isempty(k), s = [s(1:k(1)-1) b s(k(1)+numel(a):end)]; end
end
