% h7_ch8_negative_probe.m -- LADDER ROW 4c-H7: C-H8's STRUCTURAL NEGATIVE, EXECUTED.
%
% WHY. hyb_monetary_irf.m:101-102 prints, beside C-H8:
%     "SEEN TO FAIL (not executed -- structural): inserting one space into the anchor line
%      at build_joint_mce.m's regexp would break (i) loudly, at the match itself."
% That sentence has stood since 4c-H1 and was named as owed at §1.-337 and §1.-341. §1.-337 also
% DEMOTED C-R7, which exercises the byte COMPARATOR and not the regeneration path.
%
% ⛔ THE FIRST THING THIS PROBE DOES IS TEST THE SENTENCE'S OWN PREMISE. The anchor it names sits
% inside `if opts.anchor` (build_joint_mce.m:214) and ANCHOR_DEFAULT = false (:78), while C-H8(i)
% calls build_joint_mce() WITH NO ARGS. So the named perturbation may never be reached at all.
%
% HOW, without touching one tracked byte. Every arm runs a RENAMED COPY of build_joint_mce.m in a
% TEMP ROOT carrying its own copies of the two inputs it reads, so `root` (derived from the copy's
% own path) points at the temp tree and `dst` is a temp file. dd_twin/model/ is never written.
%
% ⭐ THE POSITIVE ARM IS THE HARNESS'S OWN REFERENCE TEST, and it is an ASSERT: if the UNPERTURBED
% copy in the temp root does not reproduce the tracked consumption_joint_mce.mod byte-for-byte,
% the harness is the wrong reference and every negative below would be measuring my scaffolding
% rather than the generator (the §1.-359 / row 5.3c lesson).
%
% USAGE: matlab -sd dd_twin -batch "run('probes/h7_ch8_negative_probe.m')"

root   = fileparts(fileparts(mfilename('fullpath')));      % dd_twin/
srcGen = fullfile(root, 'model', 'build_joint_mce.m');
srcMod = fullfile(root, 'model', 'consumption_joint.mod');
refMod = fullfile(root, 'model', 'consumption_joint_mce.mod');
objJson = fullfile(root, '..', 'dd_twin', 'ported', 'model_object.json');
outF   = fullfile(root, 'probes', 'h7_ch8_negative_report.txt');
fid    = fopen(outF, 'w');
frep   = @(varargin) fprintf(fid, varargin{:});

frep('dd-twin ROW 4c-H7 -- C-H8''s STRUCTURAL NEGATIVE, EXECUTED (tag H7P, PROBE-ONLY)\n');
frep('rule: research/lean/ROW_4c-H7.md. No .mod edit, no battery owed, no wall/pin/ratchet.\n');
frep('run stamp: %s\n\n', char(datetime('now','Format','yyyy-MM-dd''T''HH:mm:ss')));

genTxt = fileread(srcGen);
refTxt = fileread(refMod);

% ---- the temp root -------------------------------------------------------------------------
base = tempname; mkdir(fullfile(base, 'dd_twin', 'model'));
mkdir(fullfile(base, 'archive', 'aux'));
copyfile(srcMod,  fullfile(base, 'dd_twin', 'model', 'consumption_joint.mod'));
copyfile(objJson, fullfile(base, 'dd_twin', 'ported', 'model_object.json'));
addpath(fullfile(base, 'dd_twin', 'model'));
cleanup = onCleanup(@() rmpath(fullfile(base, 'dd_twin', 'model')));
frep('TEMP ROOT: %s  (dd_twin/model/ is never written by this probe)\n\n', base);

% ---- the four arms -------------------------------------------------------------------------
% name | what is perturbed | the literal replaced | its replacement | expectation
ARMS = { ...
 'pos',   'nothing (the harness''s own reference test)', {}, 'byte-IDENTICAL'; ...
 'named', 'THE ANCHOR THE SENTENCE NAMES (:217, inside `if opts.anchor`)', ...
          {'])au_omega_pibar(?!', '])au_omega_ pibar(?!'}, 'UNKNOWN -- this is the premise test'; ...
 'endap', 'the equation-append anchor (:209)', ...
          {'''end;\s*$''', '''end;;\s*$'''}, 'byte-DIFFERENT, SILENT'; ...
 'vardc0','⭐ the var-declaration anchor (:202) WITH THE PRE-4c-H7 ASSERT RESTORED', ...
          {'''^var\n''', '''^vvar\n''', 'contains(txt2, vblock)', 'contains(txt2, newvars{1})'}, ...
          'byte-DIFFERENT and SILENT -- the defect this row found'; ...
 'vardc', 'the var-declaration anchor (:202), assert AS FIXED BY THIS ROW', ...
          {'''^var\n''', '''^vvar\n'''}, 'ERROR (loud)' };

res = struct('name', {}, 'ok', {}, 'note', {});
for a = 1:size(ARMS, 1)
    nm = ARMS{a, 1};
    fn = ['bjm_h7_' nm];
    txt = genTxt;
    reps = ARMS{a, 3};
    for r = 1:2:numel(reps)
        assert(contains(txt, reps{r}), ...
            'h7: the literal to perturb (%s) is NOT in build_joint_mce.m -- the arm is vacuous', reps{r});
        txt = strrep(txt, reps{r}, reps{r+1});
    end
    txt = regexprep(txt, '^function info = build_joint_mce\(opts\)', ...
                    ['function info = ' fn '(opts)'], 'once', 'lineanchors');
    fh = fopen(fullfile(base, 'dd_twin', 'model', [fn '.m']), 'w'); fwrite(fh, txt); fclose(fh);
    rehash path;
    dst = fullfile(base, 'dd_twin', 'model', 'consumption_joint_mce.mod');
    if exist(dst, 'file'), delete(dst); end
    ok = NaN; note = '';
    try
        feval(fn);
        if exist(dst, 'file')
            wtxt = fileread(dst);
            ok = strcmp(wtxt, refTxt);
            note = sprintf('wrote %d bytes (%+d vs the tracked %d); byte-identical: %d', ...
                           numel(wtxt), numel(wtxt) - numel(refTxt), numel(refTxt), ok);
        else
            ok = false; note = 'the call returned but wrote NO file';
        end
    catch ME
        ok = false; note = ['ERROR (loud): ' regexprep(ME.message, '\s+', ' ')];
    end
    res(end+1) = struct('name', {nm}, 'ok', {ok}, 'note', {note}); %#ok<SAGROW>
    frep('ARM %-7s %s\n', nm, ARMS{a, 2});
    frep('        expectation: %-44s  RESULT: %s\n', ARMS{a, 4}, note);
    frep('\n');
end

g = @(n) res(strcmp({res.name}, n));
pos = g('pos'); named = g('named'); endap = g('endap'); vardc = g('vardc'); vardc0 = g('vardc0');

frep('%s\n', repmat('-', 1, 94));
frep('CONTROLS\n');
frep('%s\n', repmat('-', 1, 94));
frep('  C-H7a REFERENCE (ASSERT): the UNPERTURBED copy in the temp root reproduces the tracked\n');
frep('        consumption_joint_mce.mod byte-for-byte : %d\n', pos.ok);
assert(pos.ok == 1, ['h7: the temp-root harness does NOT reproduce the tracked file, so every ' ...
    'negative arm below would measure the scaffolding, not the generator. ' ...
    'STOPPED rather than reported.']);
frep('        => the harness is the generator, not scaffolding. Negative arms are readable.\n');
frep('  C-H7b PREMISE: perturbing the anchor hyb_monetary_irf.m:101-102 NAMES leaves the no-args\n');
frep('        output byte-identical : %d   (1 = the printed sentence is FALSE)\n', named.ok);
frep('  C-H7c THE REAL NEGATIVE: perturbing an anchor that IS on the no-args path breaks C-H8(i)\n');
frep('        end;-append anchor  -> byte-identical %d (0 = C-H8(i) would report FALSE)\n', endap.ok);
frep('  C-H7d THE ASSERT AT :208 DID NOT TEST WHAT IT SAID, AND BOTH STATES ARE MEASURED HERE.\n');
frep('        Before this row it read contains(txt2, newvars{1}), which the SPLICE at :165 already\n');
frep('        guarantees (and :166 already asserts), so a skipped DECLARATION passed it:\n');
frep('          arm vardc0 (pre-4c-H7 assert restored) : %s\n', vardc0.note);
frep('          arm vardc  (assert as fixed by this row): %s\n', vardc.note);
frep('        ⛔ SCOPE: a LOUD error aborts build_joint_mce BEFORE hyb_monetary_irf computes\n');
frep('        ch8a, so "makes (i) report FALSE" is true of the endap arm and NOT of vardc --\n');
frep('        vardc is caught one step earlier, by the generator itself, which is the point.\n');
frep('        ⭐ The `pos` arm being byte-identical is the control that the fix changes NOTHING\n');
frep('        on the unperturbed path.\n');
frep('\n');
frep('%s\n', repmat('=', 1, 94));
verdict = (pos.ok == 1) && (named.ok == 1) && (endap.ok == 0) && (vardc0.ok == 0) && (vardc.ok == 0);
frep('ROW 4c-H7: harness faithful %d | named anchor INERT on the C-H8 path %d | two real anchors\n', ...
     pos.ok, named.ok);
frep('           on the no-args path break the no-args output %d/%d  ==> %s\n', ...
     double(endap.ok == 0) + double(vardc0.ok == 0) + double(vardc.ok == 0), 3, string(verdict));
fclose(fid);
disp(fileread(outF));
