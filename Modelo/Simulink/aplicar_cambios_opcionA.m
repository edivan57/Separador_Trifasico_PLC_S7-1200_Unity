function aplicar_cambios_opcionA(mdl, ganancias)

switch lower(ganancias)
    case 'nuevas',     Kp = '[  42.47;  11.257;   5.194]'; Kcv = '[3.15; 1.955; 4.372]';
    case 'originales', Kp = '[  53.93;  14.395;   2.673]'; Kcv = '[4.0; 2.5; 2.25]';
    otherwise, error('aplicar_cambios_opcionA:ganancias', 'Use ''nuevas'' u ''originales''.');
end
load_system(mdl);
ch = sfroot().find('-isa', 'Stateflow.EMChart');
hecho = {};
for k = 1:numel(ch)
    if ~startsWith(ch(k).Path, [mdl '/']), continue; end
    sc = ch(k).Script; sc0 = sc;
    % PID: ganancias y M4
    if ~isempty(regexp(sc, '^[ \t]*Kp\s*=', 'once', 'lineanchors'))
        sc = regexprep(sc, '^([ \t]*)Kp\s*=\s*\[[^\]]*\];', ['$1Kp = ' Kp ';'], 'lineanchors', 'once');
        hecho{end+1} = ['Kp = ' Kp]; %#ok<AGROW>
        if isempty(regexp(sc, '^[ \t]*u\s*=\s*mv;', 'once', 'lineanchors'))
            if isempty(regexp(sc, '^[ \t]*last_mv\s*=\s*mv;', 'once', 'lineanchors'))
                error('aplicar_cambios_opcionA:M4', 'No encontre "last_mv = mv;" en %s', ch(k).Path);
            end
            sc = regexprep(sc, '^([ \t]*)last_mv\s*=\s*mv;', ...
                 '$1u = mv;          % M4: la memoria guarda la apertura aplicada\n$1last_mv = mv;', 'lineanchors', 'once');
            hecho{end+1} = 'M4: u = mv; agregado'; %#ok<AGROW>
        else
            hecho{end+1} = 'M4: ya estaba'; %#ok<AGROW>
        end
    end
    % Fuzzy_MV: Kcv
    if ~isempty(regexp(sc, '^[ \t]*Kcv\s*=', 'once', 'lineanchors'))
        sc = regexprep(sc, '^([ \t]*)Kcv\s*=\s*\[[^\]]*\];', ['$1Kcv = ' Kcv ';'], 'lineanchors', 'once');
        hecho{end+1} = ['Kcv = ' Kcv]; %#ok<AGROW>
    end
    % Fuzzy_Preprocess: M5
    if ~isempty(regexp(sc, '^[ \t]*SAT_XIN\s*=', 'once', 'lineanchors'))
        sc = regexprep(sc, '^([ \t]*)SAT_XIN\s*=\s*\w+;', '$1SAT_XIN = true;', 'lineanchors', 'once');
        hecho{end+1} = 'M5: SAT_XIN = true'; %#ok<AGROW>
    end
    if ~strcmp(sc, sc0), ch(k).Script = sc; end
end
if isempty(hecho)
    error('aplicar_cambios_opcionA:nada', 'No encontre Kp, Kcv ni SAT_XIN en %s', mdl);
end
save_system(mdl);
fprintf('%s (%s): %s\n', mdl, ganancias, strjoin(hecho, ' | '));
end
