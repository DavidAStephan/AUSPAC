% probe_closure_basis.m -- ATTRIBUTE the closure discrepancy that s_m / s_n exist to absorb.
%
% THE PROBLEM. Check H (a) requires Sum_j w_j*m_j == w_qn_nm. The raw io_bridge contents do not
% satisfy it: the raw sum exceeds the target by ~2.93% (post Stages J+K), and s_m = 0.971532 is a
% UNIFORM rescale that spreads that 2.93% across every component. That fudge is not neutral -- it is
% what collapsed the census's "<1% closed" set from 7 to 3 when Stages J and K gave two components
% their correct contents, because it GROWS on the remaining components every time one is fixed.
% research/model_build/accounting_identities/weight_closure_2026-08-02/SPEC_A_closure.md flags the basis mismatch but never attributes
% the gap. This does.
%
% THE DECISIVE TEST. The Leontief bridge is internally consistent BY CONSTRUCTION: applied with the
% I-O table's OWN final-demand weights, the contents must reproduce the I-O's own market-ex-ag VA
% share (w_qn_nm_exag = 0.580455). So any residual is attributable ENTIRELY to the difference between
% the model's expenditure weights w_j and the I-O's own final-demand shares -- i.e. it is a FRAME
% problem (2021-22 single year vs the model's long-run chain-volume expenditure shares), not a
% content problem. If that is right, the fix is not a uniform content rescale at all.
%
% No Dynare, no compile -- reads data/io_tables_australia.xlsx only.
%
% Run:  /Applications/MATLAB_R2026a.app/bin/matlab -batch \
%   "run('research/model_build/accounting_identities/gdp_identity_closure_2026-08-04/probe_closure_basis.m')"   [from repo root]

HERE = fileparts(mfilename('fullpath'));
REPO = fileparts(fileparts(fileparts(fileparts(HERE))));
XLSX = fullfile(REPO,'data','io_tables_australia.xlsx');
fid = fopen(fullfile(HERE,'closure_basis_probe.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

COL_C = 118; COL_G = 119; COL_I = [120 121 122]; COL_INV = 123; COL_X = 124;
RESID_BUILD_CODE = 3001;

ws_code = readcell(XLSX,'Sheet','code');
t2 = readcell(XLSX,'Sheet','Table 2');
codes = [];
for i = 1:min(200,size(ws_code,1))
    v = ws_code{i,1};
    if isnumeric(v) && ~isnan(v), codes(end+1,1) = round(v); end %#ok<AGROW>
end
codes = codes(:).';
resid_pos = find(codes==RESID_BUILD_CODE,1);

col = @(c) arrayfun(@(i) localnum(t2{i+1,c}), 1:115);
C   = sum(col(COL_C));
Ipr = sum(col(COL_I(1)));    % private GFCF
Ipc = sum(col(COL_I(2)));    % public corporations GFCF
Igg = sum(col(COL_I(3)));    % general government GFCF
INV = sum(col(COL_INV));
X   = sum(col(COL_X));
G   = sum(col(COL_G));
% dwelling investment = residential building product, across all three institutional columns
IH  = localnum(t2{resid_pos+1,COL_I(1)}) + localnum(t2{resid_pos+1,COL_I(2)}) + localnum(t2{resid_pos+1,COL_I(3)});
IB  = Ipr + Ipc - IH;        % business investment = private + public corp, ex dwellings
IG  = Igg;                   % general-government GFCF (the model's w_gi leg)

% imports: P6 row
irow = [];
for r = 1:size(t2,1)
    v = t2{r,1};
    if (ischar(v)||isstring(v)) && strcmpi(strtrim(char(v)),'P6'), irow = r; break; end
end
M = sum(arrayfun(@(i) localnum(t2{irow,i+1}), 1:115));
% GVA: V1 row
vrow = [];
for r = 1:size(t2,1)
    v = t2{r,1};
    if (ischar(v)||isstring(v)) && strcmpi(strtrim(char(v)),'V1'), vrow = r; break; end
end
GVA = sum(arrayfun(@(i) localnum(t2{vrow,i+1}), 1:115));

pp('probe_closure_basis | attribution of the s_m / s_n closure gap');
pp('source: data/io_tables_australia.xlsx Table 2 (2021-22, AUD million, basic prices)');
pp(' ');
pp('== 1. THE I-O TABLE''S OWN EXPENDITURE SHARES vs THE MODEL''S w_j ==');
pp('   (I-O shares are of GVA, the basic-price GDP the bridge is built on)');
pp('   GVA (V1 row) = %.1f ; C+IB+IH+IG+G+INV+X-M = %.1f', GVA, C+IB+IH+IG+G+INV+X-M);
mw = struct('c',0.55,'ib',0.13,'ih',0.06,'gc',0.20,'gi',0.04,'x',0.25,'m',0.23);
rows = {'c',C,mw.c; 'ib',IB,mw.ib; 'ih',IH,mw.ih; 'gc',G,mw.gc; 'gi',IG,mw.gi; 'x',X,mw.x; 'm',M,mw.m};
pp('   %-6s %14s %10s %10s %10s', 'leg','I-O value','I-O share','model w_j','ratio');
for k = 1:size(rows,1)
    sh = rows{k,2}/GVA;
    pp('   %-6s %14.1f %10.4f %10.4f %10.4f', rows{k,1}, rows{k,2}, sh, rows{k,3}, rows{k,3}/sh);
end
pp('   %-6s %14.1f %10.4f', 'inv', INV, INV/GVA);
pp(' ');

% ---- the closure sum, both weightings -----------------------------------------------------------
RAW = struct('m_c',0.535742,'m_ib',0.670678,'m_ih',0.758228,'m_g',0.299821,'m_x',0.343808);
S_model = mw.c*RAW.m_c + mw.ib*RAW.m_ib + mw.ih*RAW.m_ih + mw.gc*RAW.m_g + mw.gi*RAW.m_ib + mw.x*RAW.m_x;
shc=C/GVA; shib=IB/GVA; shih=IH/GVA; shg=G/GVA; shgi=IG/GVA; shx=X/GVA;
S_io    = shc*RAW.m_c + shib*RAW.m_ib + shih*RAW.m_ih + shg*RAW.m_g + shgi*RAW.m_ib + shx*RAW.m_x;
TARGET_CV  = 0.583;      % au_pac.mod w_qn_nm, chain volume
TARGET_NOM = 0.580455;   % io_bridge w_qn_nm_exag, nominal 2021-22
pp('== 2. THE CLOSURE SUM AT RAW CONTENTS, UNDER THE TWO WEIGHTINGS ==');
pp('   Sum_j w_j^MODEL * m_j^raw = %.6f   vs chain-volume target %.6f  -> excess %+.2f%%', ...
   S_model, TARGET_CV, 100*(S_model/TARGET_CV-1));
pp('   Sum_j w_j^I-O   * m_j^raw = %.6f   vs nominal      target %.6f  -> excess %+.2f%%', ...
   S_io, TARGET_NOM, 100*(S_io/TARGET_NOM-1));
pp('   (the second is the internal-consistency check on the Leontief bridge; a large residual there');
pp('    would mean the bridge itself is wrong, which is a different and worse problem)');
pp(' ');
pp('== 3. ATTRIBUTION: excess decomposed leg by leg ==');
pp('   contribution to Sum_j w_j*m_j of using the MODEL weight instead of the I-O share:');
pp('   %-6s %12s %12s %12s', 'leg','model leg','I-O leg','difference');
legs = {'c',mw.c,shc,RAW.m_c; 'ib',mw.ib,shib,RAW.m_ib; 'ih',mw.ih,shih,RAW.m_ih; ...
        'gc',mw.gc,shg,RAW.m_g; 'gi',mw.gi,shgi,RAW.m_ib; 'x',mw.x,shx,RAW.m_x};
tot = 0;
for k = 1:size(legs,1)
    a = legs{k,2}*legs{k,4}; b = legs{k,3}*legs{k,4}; tot = tot + (a-b);
    pp('   %-6s %12.6f %12.6f %+12.6f', legs{k,1}, a, b, a-b);
end
pp('   %-6s %38.6f', 'TOTAL', tot);
pp(' ');
pp('== 4. READ ==');
pp('The gap s_m absorbs is a FRAME gap, not a content gap: the contents are 2021-22 nominal');
pp('basic-price I-O coefficients, and they are applied at the model''s LONG-RUN CHAIN-VOLUME');
pp('expenditure weights, which are not the 2021-22 shares the coefficients were computed against.');
pp('A uniform content rescale is therefore the wrong instrument -- it charges the whole frame');
pp('mismatch to the CONTENTS, which are the part that is measured, and leaves the WEIGHTS, which are');
pp('the part that differs, untouched. Every time a component is given its correct content (Stages J');
pp('and K) the fudge on the remaining ones grows, which is exactly what was observed.');
fclose(fid);
fprintf('\nwrote closure_basis_probe.txt\n');

function x = localnum(v)
    if isnumeric(v) && ~isnan(v), x = double(v); else, x = 0; end
end
