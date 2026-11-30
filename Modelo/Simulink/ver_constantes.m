function ver_constantes(modelos)

if nargin < 1 || isempty(modelos)
    modelos = {'Simulacion_Trifasico_PID_v8', 'Simulacion_Trifasico_Fuzzy_v10'};
end
if ischar(modelos), modelos = {modelos}; end
pat = '[^\n]*(Kp\s*=|Ti\s*=|\<u\s*=\s*mv;|last_mv\s*=\s*mv;|Kcv\s*=|Ke\s*=|Kde\s*=|SAT_XIN\s*=|mv0\s*=)[^\n]*';
for m = 1:numel(modelos)
    mdl = modelos{m};
    load_system(mdl);
    fprintf('\n===== %s =====\n', mdl);
    ch = sfroot().find('-isa', 'Stateflow.EMChart');
    for k = 1:numel(ch)
        if ~startsWith(ch(k).Path, [mdl '/']), continue; end
        l = regexp(ch(k).Script, pat, 'match');
        if isempty(l), continue; end
        l = strtrim(l);
        fprintf('%s\n', ch(k).Path);
        fprintf('    %s\n', l{:});
    end
end
end
