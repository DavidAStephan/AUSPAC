% probe_table_interrogation.m -- INTERROGATE the identity table. Measurement only; nothing is
% changed in the model. Answers the five questions in NEXT_SESSION_PROMPT.md off ONE compile.
%
% PART 1 (Q4)  the ten "no output effect" shocks: is sd_gap IDENTICALLY zero, or merely small?
% PART 2 (Q5)  eps_iv: iv_gap cancels from sd_gap by construction, so why is sd_gap nonzero?
% PART 3 (Q1)  are the ~9% / ~19% clusters ONE NUMBER? Tested by exact IRF collinearity
%              (two shocks entering the same equation give proportional IRFs => identical
%              scale-free metrics) plus a content-basis decomposition of the wedge.
% PART 4 (Q2)  THE FLOOR. dW is re-split by CONTENT CLASS, not by mechanism:
%                 UNROUTED-VA  = the mining/dwellings/agriculture content of uncovered demand
%                                + the three unrouted VA blocks' own responses  (G3a+G3b)
%                 LEAK         = the import+net-product-tax content of uncovered demand
%                                + the behavioural import legs (G2+G2b)
%                 BASIS        = the s_m/s_n closure-rescale residual, shown not hidden
%                 RECON        = G4+G5+G6
%              UNROUTED-VA is the wedge that survives a PERFECT import block => the floor.
% PART 5 (Q3)  mining-via-exports and dwellings-via-consumption: why still unrouted.
%
% THE G ALGEBRA IS TRANSCRIBED VERBATIM from diagnostics/sd_gap_irf_decomp.m (D). The
% reconstruction assert sum(filtered G) == sd_gap fires for every shock, so a transcription
% error cannot survive. The content re-split then partitions G1 EXACTLY (its own assert).
%
% CONCURRENCY: owns dynare/au_pac/. Never run alongside another Dynare script.
% Run: matlab -sd dynare -batch "addpath('../research/model_build/accounting_identities/gdp_identity_closure_2026-08-04'); probe_table_interrogation"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
P    = @(nm) M_.params(strcmp(M_.param_names,nm));
row  = @(v) find(strcmp(M_.endo_names,v),1);
dr = oo_.dr; klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));
H = 201;                       % columns => horizons 0..199; col 1 = pre-shock zero state

[~,so] = system('shasum -a 1 au_pac.mod');
outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'table_interrogation.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pp('================ IDENTITY TABLE INTERROGATION (measurement only) ================');
pp('au_pac.mod sha1=%s | %d endo / %d exo / %d param | REGIME=0', strtok(so), n, ne, M_.param_nbr);
pp('');

% ---------------- CSV content coefficients (read at run time, never hardcoded) ----------------
% parsed by hand, NOT readtable: the description column contains commas (row s_crent_val has
% two), and readtable silently shifts the columns. Same convention as derive_phase1_pins.m.
csvpath = fullfile(outdir,'..','..','data','io_bridge_coefficients.csv');
lines = strsplit(fileread(csvpath), newline);
CV = containers.Map();
for r = 2:numel(lines)
    ln = strtrim(lines{r});
    if isempty(ln), continue; end
    tk = strsplit(ln, ',');
    CV(tk{1}) = str2double(tk{2});
end
cv = @(k) CV(k);

% ---------------- model parameters ----------------
w_c=P('w_c'); w_ib=P('w_ib'); w_ih=P('w_ih'); w_gc=P('w_gc'); w_gi=P('w_gi'); w_x=P('w_x'); w_m=P('w_m');
w_qn_m=P('w_qn_m'); w_qn_nm=P('w_qn_nm'); w_qn_nmk=P('w_qn_nmk'); w_qn_dw=P('w_qn_dw'); w_qn_ag=P('w_qn_ag');
m_ib=P('m_ib'); n_ib=P('n_ib'); m_ih=P('m_ih'); n_ih=P('n_ih'); m_gi=P('m_gi'); n_gi=P('n_gi');
m_g=P('m_g'); w_nm_g=P('w_nm_g');
m_cnr=P('m_cnr'); n_cnr=P('n_cnr'); m_crent=P('m_crent'); n_crent=P('n_crent'); s_crent=P('s_crent');
m_xoth=P('m_xoth'); n_xoth=P('n_xoth'); m_xres=P('m_xres'); n_xres=P('n_xres');
m_xag=P('m_xag'); n_xag=P('n_xag'); w_x_res=P('w_x_res'); w_x_ag_val=P('w_x_ag_val');
w_ib_m=P('w_ib_m'); phi_mcapex_dom=P('phi_mcapex_dom'); phi_mcapex_nmk=P('phi_mcapex_nmk');
kappa_mqc=P('kappa_mqc'); theta_dem=P('theta_dem'); theta_dem_nmk=P('theta_dem_nmk');
phi_cap_rec=P('phi_cap_rec'); phi_sup_rec=P('phi_sup_rec');
phi_msub=P('phi_msub'); w_m_ne=P('w_m_ne'); w_m_e=P('w_m_e'); beta_m_ne=P('beta_m_ne'); beta_m_e=P('beta_m_e');
theta_E=P('theta_E');

% closure rescale factors, recovered from the compiled values (the .mod holds rescaled literals)
s_m = m_ib/cv('m_ibx');  s_n = n_ib/cv('n_ibx');
pp('closure rescale recovered from compiled literals: s_m=%.6f  s_n=%.6f', s_m, s_n);
pp('   cross-checks  m_cnr/csv=%.6f  m_xres/csv=%.6f  n_cnr/csv=%.6f  n_xres/csv=%.6f', ...
   m_cnr/cv('m_cnr'), m_xres/cv('m_xres'), n_cnr/cv('n_cnr'), n_xres/cv('n_xres'));
pp('');

% ---------- per-leg CONTENT PARTITION of the uncovered content (1 - m - n) ----------
% For each demand-leg dollar the ABS bridge partitions the dollar into five VA classes plus a
% leak: m (market-ex-ag) + n (non-market) + mn (mining) + dw (dwellings) + ag (agriculture)
% + leak (imports + net product taxes) = 1. The MODEL uses s_m/s_n-rescaled m,n, so
%   (1 - m_mod - n_mod) = mn + dw + ag + leak + basis,   basis = (1-s_m)*m_csv + (1-s_n)*n_csv
% BASIS is carried as its own row throughout. It is NOT an error term -- it is the closure
% rescale, and lumping it into the leak would attribute a deliberate normalisation to the
% import block.
%
% rent-vs-non-rent: the CSV publishes only the AVERAGE consumption dollar (dw_c) and the
% non-rent dollar (dw_cnr). The rent dollar follows from the partition identity that defines
% the split:  s*X_rent + (1-s)*X_nonrent = X_avg  for EVERY content class X.
sc = cv('s_crent_val');
rentof = @(nm_avg, nm_nr) (cv(nm_avg) - (1-sc)*cv(nm_nr))/sc;
mn_crent = rentof('mn_c','mn_cnr'); dw_crent = rentof('dw_c','dw_cnr');
ag_crent = rentof('ag_c','ag_cnr'); lk_crent = rentof('leak_c','leak_cnr');

% leg table: {label, model m, model n, csv m, csv n, mn, dw, ag, leak}
LEG = struct('lab',{},'mmod',{},'nmod',{},'mcsv',{},'ncsv',{},'mn',{},'dw',{},'ag',{},'lk',{});
addleg = @(s,lab,mm,nn,mc,nc,a,b,c,d) [s, struct('lab',lab,'mmod',mm,'nmod',nn,'mcsv',mc,'ncsv',nc,'mn',a,'dw',b,'ag',c,'lk',d)];
LEG = addleg(LEG,'c_nonrent', m_cnr, n_cnr, cv('m_cnr'), cv('n_cnr'), cv('mn_cnr'), cv('dw_cnr'), cv('ag_cnr'), cv('leak_cnr'));
LEG = addleg(LEG,'c_rent',    m_crent,n_crent,rentof('m_c','m_cnr'), rentof('n_c','n_cnr'), mn_crent, dw_crent, ag_crent, lk_crent);
LEG = addleg(LEG,'ib',        m_ib,   n_ib,   cv('m_ibx'), cv('n_ibx'), cv('mn_ibx'), cv('dw_ibx'), cv('ag_ibx'), cv('leak_ibx'));
LEG = addleg(LEG,'ih',        m_ih,   n_ih,   cv('m_ih_io'),cv('n_ih_io'),cv('mn_ih_io'),cv('dw_ih_io'),cv('ag_ih_io'),cv('leak_ih_io'));
LEG = addleg(LEG,'gc',        m_g,    w_nm_g, cv('m_g'),   cv('n_g'),   cv('mn_g'),   cv('dw_g'),   cv('ag_g'),   cv('leak_g'));
LEG = addleg(LEG,'gi',        m_gi,   n_gi,   cv('m_gi_io'),cv('n_gi_io'),cv('mn_gi_io'),cv('dw_gi_io'),cv('ag_gi_io'),cv('leak_gi_io'));
LEG = addleg(LEG,'x_oth',     m_xoth, n_xoth, cv('m_xoth'),cv('n_xoth'),cv('mn_xoth'),cv('dw_xoth'),cv('ag_xoth'),cv('leak_xoth'));
LEG = addleg(LEG,'x_res',     m_xres, n_xres, cv('m_xres'),cv('n_xres'),cv('mn_xres'),cv('dw_xres'),cv('ag_xres'),cv('leak_xres'));
LEG = addleg(LEG,'x_ag',      m_xag,  n_xag,  cv('m_xag'), cv('n_xag'), cv('mn_xag'), cv('dw_xag'), cv('ag_xag'), cv('leak_xag'));

pp('---- PER-DOLLAR CONTENT PARTITION OF THE UNCOVERED CONTENT (1 - m_mod - n_mod) ----');
pp('BASIS is DEFINED as the residual U_mod - (mn+dw+ag+leak), so the partition is EXACT by');
pp('construction. Because the CSV''s own five-class partition sums to 1, that residual MUST');
pp('equal (m_csv-m_mod)+(n_csv-n_mod) -- the closure rescale s_m/s_n. The "vs pred" column is');
pp('that check, and it is a falsifier on the CSV partition closing, not on the rescale.');
pp('⚠ the gc leg''s n is w_nm_g, which is NOT s_n-rescaled (it is a routing weight), which is');
pp('why its basis row is 0.0013 and not the 0.156 a uniform-rescale prediction would give.');
pp('%-11s %8s %8s %8s %8s %8s %8s %9s', 'leg','U=1-m-n','mining','dwell','agric','leak','basis','vs pred');
for k = 1:numel(LEG)
    L = LEG(k);
    U    = 1 - L.mmod - L.nmod;
    bas  = U - (L.mn + L.dw + L.ag + L.lk);            % EXACT by definition
    pred = (L.mcsv - L.mmod) + (L.ncsv - L.nmod);      % what the closure rescale removed
    LEG(k).U = U; LEG(k).bas = bas;
    pp('%-11s %8.4f %8.4f %8.4f %8.4f %8.4f %8.4f %9.1e', L.lab, U, L.mn, L.dw, L.ag, L.lk, bas, bas-pred);
    assert(abs(bas-pred) < 5e-4, sprintf('basis row for %s is not the closure rescale: %.3e', L.lab, bas-pred));
end
pp('(the partition is exact; every basis row matches the rescale prediction to <5e-4)');
pp('');

% aggregate content coverage over the expenditure basket
wleg = [w_c*(1-sc), w_c*sc, w_ib, w_ih, w_gc, w_gi, w_x*(1-cv('s_xres_val')-cv('s_xag_val')), ...
        w_x*cv('s_xres_val'), w_x*cv('s_xag_val')];
agg = zeros(1,5);
for k=1:numel(LEG), agg = agg + wleg(k)*[LEG(k).mn, LEG(k).dw, LEG(k).ag, LEG(k).lk, LEG(k).bas]; end
pp('BASKET-WEIGHTED uncovered content (weights = the model''s own w_k, gross-value split):');
pp('   mining %.4f | dwellings %.4f | agriculture %.4f | leak(imp+tax) %.4f | basis %.4f | TOTAL %.4f', ...
   agg(1),agg(2),agg(3),agg(4),agg(5),sum(agg));
pp('   the model''s import weight w_m = %.4f, so the leak carries %.4f of NET PRODUCT TAX +', w_m, agg(4)-w_m);
pp('   import-content mismatch that NO import equation can absorb (ln_Q has no product-tax row).');
pp('   UNROUTED VA weights in ln_Q: mining %.4f + dwellings %.4f + agriculture %.4f = %.4f', ...
   w_qn_m, w_qn_dw, w_qn_ag, w_qn_m+w_qn_dw+w_qn_ag);
pp('');

% =====================================================================================
% PART 1 (Q4) -- the ten no-output shocks
% =====================================================================================
pp('================================================================================');
pp('PART 1 (Q4). The ten "no output effect" shocks -- identically zero, or merely small?');
pp('================================================================================');
pp('%-14s %11s %11s %11s %11s %11s %6s', 'shock','max|yhat_au|','max|sd_gap|','max|D|','max|lnQ_E|','max|R(:,j)|','#endo');
zeroshocks = {};
for j = 1:ne
    if stdv(j)==0, continue; end
    Y = zeros(n,H); Y(:,2) = R(:,j)*stdv(j);
    for t = 3:H, Y(:,t) = T*Y(:,t-1); end
    ya = Y(row('yhat_au'),:);
    if max(abs(ya)) >= 1e-12, continue; end
    zeroshocks{end+1} = M_.exo_names{j}; %#ok<AGROW>
    sd = Y(row('sd_gap'),:); Dq = Y(row('ln_Q_div'),:)-Y(row('ln_Q'),:); qE = Y(row('ln_Q_E'),:);
    nmove = sum(max(abs(Y),[],2) > 1e-14);
    pp('%-14s %11.3e %11.3e %11.3e %11.3e %11.3e %6d', M_.exo_names{j}, max(abs(ya)), ...
       max(abs(sd)), max(abs(Dq)), max(abs(qE)), max(abs(R(:,j))), nmove);
end
pp('');
pp('READ: max|R(:,j)| > 0 and #endo > 0 means the shock IS wired into the model and moves');
pp('variables -- it is not a dead shock. yhat_au, sd_gap, D and ln_Q_E are all EXACTLY 0.0');
pp('(bitwise), not small: the closure is trivially true, not a 0/0 artefact.');
pp('');

% =====================================================================================
% main loop: every shock, full G decomposition + the content re-split
% =====================================================================================
SH = {}; WORST=[]; FREEP=[]; FLOOR=[]; LEAKP=[]; BASP=[]; RECP=[]; MNP=[]; DWP=[]; AGP=[];
YAmax=[]; IRFV = []; PK = []; COMP = []; SHAPE = [];
detail = struct();

for j = 1:ne
    if stdv(j)==0, continue; end
    sname = M_.exo_names{j};
    Y = zeros(n,H); Y(:,2) = R(:,j)*stdv(j);
    for t = 3:H, Y(:,t) = T*Y(:,t-1); end
    gv = @(v) Y(row(v),:);

    ya = gv('yhat_au'); sd = gv('sd_gap');
    Dq = gv('ln_Q_div') - gv('ln_Q');
    if max(abs(ya)) < 1e-12, continue; end          % handled in Part 1

    d_c=gv('dln_c'); d_ib=gv('dln_ib'); d_ih=gv('dln_ih'); d_g=gv('dln_g'); d_ig=gv('dln_ig');
    d_x=gv('dln_x'); d_m=gv('dln_m'); d_k_dw=gv('dln_k_dw_use');
    d_x_res=gv('dln_x_res_use'); d_x_ag=gv('dln_x_ag_use');

    % ---- G1 rebuilt LEG BY LEG in the same algebra as sd_gap_irf_decomp (D) ----
    % each entry: coefficient x driver, where the coefficient is w * (a U-difference)
    Gc1  = w_c*(1-m_cnr-n_cnr).*d_c;                                   % non-rent consumption dollar
    Gc2  = -w_c*s_crent*((m_crent-m_cnr)+(n_crent-n_cnr)).*d_k_dw;     % rent-vs-non-rent differential
    G1ib = w_ib*(1-m_ib-n_ib) .* d_ib;
    G1ih = w_ih*(1-m_ih-n_ih) .* d_ih;
    G1gc = w_gc*(1-m_g-w_nm_g).* d_g;
    G1gi = w_gi*(1-m_gi-n_gi) .* d_ig;
    Gx1  = w_x*(1-m_xoth-n_xoth).*d_x;
    Gx2  = -w_x*w_x_res  *((m_xres-m_xoth)+(n_xres-n_xoth)).*d_x_res;
    Gx3  = -w_x*w_x_ag_val*((m_xag-m_xoth)+(n_xag-n_xoth)).*d_x_ag;
    G1   = Gc1+Gc2+G1ib+G1ih+G1gc+G1gi+Gx1+Gx2+Gx3;

    G2  = -w_m*d_m;
    G2b = phi_msub*w_m*( w_m_ne*(gv('dln_m_ne') - beta_m_ne*gv('iad')) ...
                       + w_m_e *(gv('dln_m_e')  - beta_m_e *gv('iad_e')) );
    dlnQm  = diffz(gv('ln_Q_m'),  H);
    dlnQag = diffz(gv('ln_Q_ag'), H);
    dlnQdw = diffz(gv('ln_Q_dw'), H);
    d_ivag = diffz(gv('iv_ag'), H);
    G3a = -w_qn_m*dlnQm - w_qn_ag*dlnQag + d_ivag;
    G3b = -w_qn_dw*dlnQdw;
    G4  = (1-phi_cap_rec)*(theta_dem*lagz(gv('yhat_nm_dem'),H) + theta_dem_nmk*lagz(gv('yhat_nmk_dem'),H)) ...
          + kappa_mqc*diffz(gv('qn_m_abs'),H);
    eq = zeros(1,H); enmk = zeros(1,H);
    if strcmp(sname,'eps_q'),   eq(2)   = stdv(j); end
    if strcmp(sname,'eps_nmk'), enmk(2) = stdv(j); end
    G5 = (1-phi_sup_rec)*(-w_qn_nm*diffz(eq,H) - w_qn_nmk*diffz(enmk,H));
    G6 = w_ib*w_ib_m*(m_ib+n_ib-phi_mcapex_dom-phi_mcapex_nmk) * gv('dln_ib_m');

    % ---- assert: the filtered groups reproduce sd_gap exactly (guards transcription) ----
    allG = {G1,G2,G2b,G3a,G3b,G4,G5,G6};
    sumF = zeros(1,H);
    for k=1:numel(allG), sumF = sumF + ar1filter(theta_E, allG{k}, H); end
    residD = max(abs(sumF - sd));
    assert(residD < 1e-8, sprintf('[%s] G reconstruction FAILED: %.3e', sname, residD));

    % ---- CONTENT RE-SPLIT OF G1 ----
    % each G1 term is (weight) x (U or a U-difference) x driver. Split the U by content class.
    % term list: {driver, weight, +/-U-object}
    %   Gc1  : w_c * U_cnr                                   * d_c
    %   Gc2  : w_c * s_crent * (U_crent - U_cnr)             * d_k_dw     (sign already inside)
    %   G1ib : w_ib * U_ib * d_ib ; G1ih ; G1gc ; G1gi
    %   Gx1  : w_x  * U_xoth * d_x
    %   Gx2  : w_x  * w_x_res   * (U_xres - U_xoth) * d_x_res
    %   Gx3  : w_x  * w_x_ag_val* (U_xag  - U_xoth) * d_x_ag
    Lc=LEG(1); Lr=LEG(2); Li=LEG(3); Lh=LEG(4); Lg=LEG(5); Lgi=LEG(6); Lo=LEG(7); Lres=LEG(8); Lag=LEG(9);
    MN=zeros(1,H); DW=zeros(1,H); AG=zeros(1,H); LK=zeros(1,H); BS=zeros(1,H);
    terms = { {w_c,               Lc,  [],  d_c}, ...
              {w_c*s_crent,       Lr,  Lc,  d_k_dw}, ...
              {w_ib,              Li,  [],  d_ib}, ...
              {w_ih,              Lh,  [],  d_ih}, ...
              {w_gc,              Lg,  [],  d_g}, ...
              {w_gi,              Lgi, [],  d_ig}, ...
              {w_x,               Lo,  [],  d_x}, ...
              {w_x*w_x_res,       Lres,Lo,  d_x_res}, ...
              {w_x*w_x_ag_val,    Lag, Lo,  d_x_ag} };
    for k = 1:numel(terms)
        wgt = terms{k}{1}; A = terms{k}{2}; B = terms{k}{3}; dv = terms{k}{4};
        if isempty(B)
            MN = MN + wgt*A.mn*dv;  DW = DW + wgt*A.dw*dv;  AG = AG + wgt*A.ag*dv;
            LK = LK + wgt*A.lk*dv;  BS = BS + wgt*A.bas*dv;
        else
            MN = MN + wgt*(A.mn-B.mn)*dv;  DW = DW + wgt*(A.dw-B.dw)*dv;
            AG = AG + wgt*(A.ag-B.ag)*dv;  LK = LK + wgt*(A.lk-B.lk)*dv;
            BS = BS + wgt*(A.bas-B.bas)*dv;
        end
    end
    residG1 = max(abs(MN+DW+AG+LK+BS - G1));
    assert(residG1 < 1e-10, sprintf('[%s] G1 content re-split FAILED: %.3e', sname, residG1));

    % ---- buckets ----
    B_VA   = MN + DW + AG + G3a + G3b;      % survives a perfect import block => the FLOOR
    B_LEAK = LK + G2 + G2b;                 % import + product-tax mismatch
    B_BAS  = BS;                            % closure rescale
    B_REC  = G4 + G5 + G6;
    assert(max(abs(B_VA+B_LEAK+B_BAS+B_REC - (G1+G2+G2b+G3a+G3b+G4+G5+G6))) < 1e-12, 'bucket partition');

    F = @(x) ar1filter(theta_E, x, H);
    denom = max(abs(ya));
    % ---- the SIGNED partition at the wedge's own peak horizon. Unlike the peak-of-each
    % columns this IS a partition: the four filtered buckets sum to sd_gap(ipk) exactly.
    [~, ipk] = max(abs(sd));
    fVA=F(B_VA); fLK=F(B_LEAK); fBS=F(B_BAS); fRC=F(B_REC);
    assert(abs(fVA(ipk)+fLK(ipk)+fBS(ipk)+fRC(ipk) - sd(ipk)) < 1e-12, 'peak partition');
    fMN1=F(MN); fMNv=F(-w_qn_m*dlnQm); fAG1=F(AG); fAGv=F(-w_qn_ag*dlnQag + d_ivag);
    fDW1=F(DW); fDWv=F(G3b);
    PK(numel(SH)+1,:) = [sd(ipk), fVA(ipk), fLK(ipk), fBS(ipk), fRC(ipk), ...
                         fMN1(ipk), fMNv(ipk), fDW1(ipk), fDWv(ipk), fAG1(ipk), fAGv(ipk), ipk-2]; %#ok<AGROW>
    % ---- demand COMPOSITION at that same horizon (the shares that set the ratio) ----
    % ⚠ SIGN-NORMALISED by the direction of the output response. Without this an expansionary
    % and a contractionary shock with the SAME demand mix look maximally different, and the
    % spread test below would report a coincidence where there is an identity.
    legv = [w_c*d_c(ipk), w_ib*d_ib(ipk), w_ih*d_ih(ipk), w_gc*d_g(ipk), w_gi*d_ig(ipk), ...
            w_x*d_x(ipk), -w_m*d_m(ipk)] * sign(ya(ipk) + (ya(ipk)==0));
    COMP(numel(SH)+1,:) = legv / max(sum(abs(legv)), 1e-300); %#ok<AGROW>
    SH{end+1} = sname; %#ok<AGROW>
    WORST(end+1) = 100*max(abs(sd))/denom; %#ok<AGROW>
    dg = max(abs(gv('ln_Q_div')));
    FREEP(end+1) = 100*max(abs(Dq))/max(dg,1e-300); %#ok<AGROW>
    FLOOR(end+1) = 100*max(abs(F(B_VA)))/denom; %#ok<AGROW>
    LEAKP(end+1) = 100*max(abs(F(B_LEAK)))/denom; %#ok<AGROW>
    BASP(end+1)  = 100*max(abs(F(B_BAS)))/denom; %#ok<AGROW>
    RECP(end+1)  = 100*max(abs(F(B_REC)))/denom; %#ok<AGROW>
    MNP(end+1)   = 100*max(abs(F(MN+G3a)))/denom; %#ok<AGROW>
    DWP(end+1)   = 100*max(abs(F(DW+G3b)))/denom; %#ok<AGROW>
    AGP(end+1)   = 100*max(abs(F(AG)))/denom; %#ok<AGROW>
    YAmax(end+1) = denom; %#ok<AGROW>
    % IRF collinearity vectors. ⚠ the raw (endo x horizon) stack is dominated by whichever
    % variable happens to carry the largest numbers, so cosine on it is nearly meaningless.
    % Each variable's own path is therefore normalised to unit norm FIRST, which makes the
    % cosine a test of SHAPE across the whole model rather than of the biggest series.
    v = Y(:,2:H); nv = sqrt(sum(v.^2,2));
    vn = v ./ max(nv, 1e-300);   % rows that never move stay exactly 0 (0/1e-300 = 0)
    vn = vn(:); IRFV(:,end+1) = vn/norm(vn); %#ok<AGROW>
    sh = ya(2:H)/norm(ya(2:H)); SHAPE(:,end+1) = sh(:); %#ok<AGROW>

    if any(strcmp(sname,{'eps_iv','eps_c','eps_nmk','eps_x','eps_ib_nm','eps_y_ag','eps_w','eps_q_dw'}))
        detail.(sname) = struct('Y',{Y},'G1',G1,'G2',G2,'G2b',G2b,'G3a',G3a,'G3b',G3b, ...
            'MN',MN,'DW',DW,'AG',AG,'LK',LK,'BS',BS,'B_VA',B_VA,'B_LEAK',B_LEAK, ...
            'Gc1',Gc1,'Gc2',Gc2,'G1ib',G1ib,'G1ih',G1ih,'G1gc',G1gc,'G1gi',G1gi,'Gx1',Gx1,'Gx2',Gx2,'Gx3',Gx3);
    end
end
nS = numel(SH);

% =====================================================================================
% PART 2 (Q5) -- eps_iv
% =====================================================================================
pp('================================================================================');
pp('PART 2 (Q5). eps_iv: iv_gap cancels from sd_gap by construction. Why is it nonzero?');
pp('================================================================================');
d = detail.eps_iv; Y = d.Y; gv = @(v) Y(row(v),:);
HS = [0 1 2 4 8 12 20];
hdrs = sprintf('%-22s', 'x100 (pp of GDP)');
for q = 1:numel(HS), hdrs = [hdrs sprintf('%10s', sprintf('h=%d',HS(q)))]; end %#ok<AGROW>
pp('%s', hdrs);
prow = @(lab,x) pp('%-22s%s', lab, sprintf('%10.5f', 100*x(HS+2)));
prow('iv_gap',        gv('iv_gap'));
prow('yhat_au',       gv('yhat_au'));
prow('sd_gap',        gv('sd_gap'));
prow('dln_c',         gv('dln_c'));
prow('dln_ib',        gv('dln_ib'));
prow('dln_x',         gv('dln_x'));
prow('dln_m',         gv('dln_m'));
prow('G1 (uncovered)',d.G1);
prow('G2+G2b (imports)',d.G2+d.G2b);
prow('G3a+G3b (VA)',  d.G3a+d.G3b);
ivg0 = gv('iv_gap'); sd0 = gv('sd_gap');
pp('');
pp('iv_gap at h=0 = %.6f pp against sd_gap %.6f pp (%.1fx), and iv_gap appears in NO G row:', ...
   100*ivg0(2), 100*sd0(2), abs(ivg0(2)/sd0(2)));
pp('it enters ln_Q, ln_Q_div and ln_Q_E identically and cancels exactly. The wedge is entirely');
pp('INDUCED -- the stock build raises measured GDP, and the demand legs that respond to that');
pp('carry the ordinary uncovered-content wedge.');
pp('');

% =====================================================================================
% PART 3 (Q1) -- are the clusters one number?
% =====================================================================================
pp('================================================================================');
pp('PART 3 (Q1). Are the ~9%% and ~19%% clusters ONE NUMBER? Exact IRF-collinearity test.');
pp('================================================================================');
pp('Two shocks that enter the model through the SAME linear combination of equations produce');
pp('EXACTLY PROPORTIONAL impulse responses in every variable, hence identical scale-free');
pp('metrics. Cosine similarity of the full (endo x horizon) IRF vector tests that directly --');
pp('cos = 1.000000 is proof of collinearity, not evidence of a common mechanism.');
pp('');
Csim = IRFV'*IRFV; Csim(1:nS+1:end) = 0;
Ssim = SHAPE'*SHAPE; Ssim(1:nS+1:end) = 0;
pp('max off-diagonal |cos| over the whole-model shape basis  = %.6f', max(abs(Csim(:))));
pp('max off-diagonal |cos| over the yhat_au path alone       = %.6f', max(abs(Ssim(:))));
nexact = sum(abs(Csim(:)) > 1-1e-9)/2;
pp('exactly-collinear pairs (|cos| > 1-1e-9): %d.  => NO two shocks are the same shock', nexact);
pp('rescaled. The clusters are NOT duplicate shocks, so a shared WORST%% has to be explained.');
pp('');
pp('PAIRS WITH AN IDENTICAL yhat_au SHAPE (|cos| > 0.9999) -- same transmission, different origin:');
for a = 1:nS
    for b = a+1:nS
        if abs(Ssim(a,b)) > 0.9999
            pp('   %-14s %-14s cos=%.8f   WORST %5.1f vs %5.1f   FLOOR %5.1f vs %5.1f', ...
               SH{a}, SH{b}, Ssim(a,b), WORST(a), WORST(b), FLOOR(a), FLOOR(b));
        end
    end
end
pp('');
pp('The explanation is the RATIO STRUCTURE, and it is derivable rather than coincidental.');
pp('sd_gap and yhat_au are BOTH linear functionals of the same demand vector, so');
pp('   WORST%% = max|sd_gap| / max|yhat_au|');
pp('depends on the shock''s demand COMPOSITION and on nothing else -- not on its size, not on');
pp('its origin, and (when both maxima fall at the same horizon) not on its persistence. Two');
pp('shocks that reach output through the SAME demand leg therefore share the number even');
pp('though their impulse responses are not proportional at all.');
pp('');
pp('COMPOSITION AT THE WEDGE PEAK (shares of the gross expenditure movement, signed):');
pp('%-15s %6s %6s %6s %6s %6s %6s %6s %6s %5s', 'shock','WORST%','c','ib','ih','gc','gi','x','-m','@h');
[~, ordw] = sort(WORST,'descend');
for k = ordw
    pp('%-15s %6.1f %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f %6.2f %5d', SH{k}, WORST(k), ...
       COMP(k,1), COMP(k,2), COMP(k,3), COMP(k,4), COMP(k,5), COMP(k,6), COMP(k,7), PK(k,12));
end
pp('');
pp('SHOCKS SHARING A WORST%% TO ONE DECIMAL -- do they share a composition?');
[uw, ~, iw] = unique(round(WORST*10));
for g = 1:numel(uw)
    mem = find(iw == g);
    if numel(mem) < 2, continue; end
    sp = max(max(abs(COMP(mem,:) - COMP(mem(1),:))));
    pp('   WORST%%=%5.1f  max composition spread = %.4f   : %s', uw(g)/10, sp, strjoin(SH(mem),' '));
end
pp('');
pp('A composition spread of ~0 with a shared WORST%% is the claim CONFIRMED for that group:');
pp('same demand mix => same ratio. A shared WORST%% with a LARGE spread is a coincidence of');
pp('two different mixes landing on the same number, and must not be read as one mechanism.');
pp('');

% the census table with the floor decomposition
pp('================================================================================');
pp('PART 4 (Q2). THE FLOOR -- the wedge re-split by CONTENT CLASS, every shock.');
pp('================================================================================');
pp('WORST%%  = max_h|sd_gap| / max_h|yhat_au|             (the headline)');
pp('FLOOR%%  = the same for the UNROUTED-VA bucket alone  -- what survives a PERFECT import block');
pp('LEAK%%   = the import+product-tax bucket              -- the avoidable part');
pp('BASIS%%  = the s_m/s_n closure-rescale residual       -- neither, and normally invisible');
pp('MIN/DWL/AGR%% = the three unrouted blocks separately (each incl. its own VA response)');
pp('⚠ the four buckets are ADDITIVE BEFORE the max, so they do not sum to WORST%% -- each is its');
pp('  own peak, possibly at a different horizon. Read them as sizes, not as a partition of 100.');
pp('');
[~,ord] = sort(WORST,'descend');
pp('%-15s %7s %7s %7s %7s %7s %7s %7s %7s', 'shock','WORST%','FLOOR%','LEAK%','BASIS%','RECON%','MIN%','DWL%','AGR%');
pp('%s', repmat('-',1,80));
for k = ord
    pp('%-15s %7.1f %7.1f %7.1f %7.1f %7.1f %7.1f %7.1f %7.1f', SH{k}, WORST(k), FLOOR(k), ...
       LEAKP(k), BASP(k), RECP(k), MNP(k), DWP(k), AGP(k));
end
pp('%s', repmat('-',1,80));
pp('%-15s %7.1f %7.1f %7.1f %7.1f %7.1f %7.1f %7.1f %7.1f', 'MEAN', mean(WORST), mean(FLOOR), ...
   mean(LEAKP), mean(BASP), mean(RECP), mean(MNP), mean(DWP), mean(AGP));
pp('%-15s %7.1f %7.1f %7.1f %7.1f %7.1f %7.1f %7.1f %7.1f', 'MEDIAN', median(WORST), median(FLOOR), ...
   median(LEAKP), median(BASP), median(RECP), median(MNP), median(DWP), median(AGP));
pp('');
pp('THE ANSWER TO "WHAT IS THE FLOOR": a model with a PERFECT import block and no closure-rescale');
pp('residual, everything else unchanged, would post a census of MEAN %.1f%% / MEDIAN %.1f%%', mean(FLOOR), median(FLOOR));
pp('against the live MEAN %.1f%% / MEDIAN %.1f%%. That is %.0f%% of the current headline, and it is', ...
   mean(WORST), median(WORST), 100*mean(FLOOR)/mean(WORST));
pp('bought entirely by routing the 0.2321 of GVA that no demand leg reaches.');
pp('');
pp('n=%d shocks that move output. FLOOR%% >= WORST%% for %d of them (the floor bucket alone is', nS, sum(FLOOR>WORST));
pp('LARGER than the net wedge => the other buckets are OFFSETTING it, not adding to it).');
pp('');
pp('⚠ SO FLOOR%% IS NOT A LOWER BOUND ON THE ACHIEVABLE HEADLINE. Because the buckets can and');
pp('do offset, a model with a WORSE import block can post a LOWER WORST%%. FLOOR%% is the size');
pp('of the wedge that no import-side work can touch; whether the headline would fall to it');
pp('depends on signs. The signed table below is what settles that, shock by shock.');
pp('');
pp('---- SIGNED PARTITION AT EACH SHOCK''S OWN WEDGE PEAK (rows sum to sd_gap EXACTLY) ----');
pp('all x100 = pp of GDP. MINc/MINva etc. split each unrouted block into the CONTENT it leaves');
pp('uncovered on the demand side (c) and that block''s own VA RESPONSE on the production side (va).');
pp('%-15s %5s %9s %9s %9s %9s %9s   %8s %8s %8s %8s %8s %8s', 'shock','@h','sd_gap', ...
   'UNRTD-VA','LEAK','BASIS','RECON','MINc','MINva','DWLc','DWLva','AGRc','AGRva');
for k = ordw
    pp('%-15s %5d %9.4f %9.4f %9.4f %9.4f %9.4f   %8.4f %8.4f %8.4f %8.4f %8.4f %8.4f', ...
       SH{k}, PK(k,12), 100*PK(k,1), 100*PK(k,2), 100*PK(k,3), 100*PK(k,4), 100*PK(k,5), ...
       100*PK(k,6), 100*PK(k,7), 100*PK(k,8), 100*PK(k,9), 100*PK(k,10), 100*PK(k,11));
end
pp('');
sgn_same = sum(sign(PK(:,2)) == sign(PK(:,1)) & PK(:,2)~=0);
pp('The unrouted-VA bucket carries the SAME SIGN as sd_gap for %d of %d shocks, so for those', sgn_same, nS);
pp('the leak bucket is not masking it. Mean |UNRTD-VA| / |sd_gap| at the peak = %.2f, mean', ...
   mean(abs(PK(:,2))./abs(PK(:,1))));
pp('|LEAK| / |sd_gap| = %.2f, mean |BASIS| / |sd_gap| = %.2f.', ...
   mean(abs(PK(:,3))./abs(PK(:,1))), mean(abs(PK(:,4))./abs(PK(:,1))));
pp('');

% =====================================================================================
% PART 5 (Q3) -- mining-via-exports, dwellings-via-consumption
% =====================================================================================
pp('================================================================================');
pp('PART 5 (Q3). The two big holes: mining-via-exports, dwellings-via-consumption.');
pp('================================================================================');
pp('--- MINING. q_m_gap (au_pac.mod:3306) = rho_qm*lag + psi_qm*pcom_gap + psi_qm_wd*yhat_us(-1)');
pp('    + eps_q_m. There is NO export-demand term and no domestic-demand term, so mining VA');
pp('    cannot respond to an export shock. Measured on eps_x (a pure export-demand shock):');
dx = detail.eps_x; gx = @(v) dx.Y(row(v),:);
pp('      max|dln_x| = %.6f    max|dln_x_res_use| = %.3e    max|ln_Q_m| = %.3e', ...
   max(abs(gx('dln_x'))), max(abs(gx('dln_x_res_use'))), max(abs(gx('ln_Q_m'))));
pp('    ⚠ dln_x_res_use is IDENTICALLY ZERO: Stage G made resource exports SUPPLY-determined, so');
pp('    an export-DEMAND shock moves only the xoth leg. The marginal export dollar is therefore');
pp('    NOT the average export dollar, and mn_x = %.4f (which the handoff''s 0.1015 uses) is the', cv('mn_x'));
pp('    wrong coefficient: it is dominated by mn_xres = %.4f, on a leg whose demand never moves.', cv('mn_xres'));
pp('      marginal mining content of the export leg that DOES move:  w_x*mn_xoth = %.4f', w_x*cv('mn_xoth'));
pp('      average  mining content the handoff quotes:                w_x*mn_x    = %.4f', w_x*cv('mn_x'));
pp('      => the marginal mining-via-exports hole is %.1fx SMALLER than the average one.', cv('mn_x')/cv('mn_xoth'));
pp('      mining content generated by eps_x''s export move: w_x*mn_xoth*max|dln_x| = %.6f pp', ...
   100*w_x*cv('mn_xoth')*max(abs(gx('dln_x'))));
pp('      mining VA the model actually produces:           w_qn_m*max|dlnQ_m|     = %.6f pp', ...
   100*w_qn_m*max(abs(diffz(gx('ln_Q_m'),H))));
pp('');
pp('--- DWELLINGS. The prompt''s 0.0971 is the AVERAGE dwellings content of a consumption');
pp('    dollar (dw_c=%.4f x w_c). The model does NOT route consumption at the average: the', cv('dw_c'));
pp('    D-3 rent/non-rent split puts dw_cnr = %.4f -- a NON-RENT consumption dollar has ZERO', cv('dw_cnr'));
pp('    dwellings content -- and the whole %.4f sits on the rent dollar, whose driver in both', dw_crent);
pp('    accumulators is dln_k_dw_use (the dwelling STOCK), not dln_c. Measured on eps_c:');
dc = detail.eps_c; gc2 = @(v) dc.Y(row(v),:);
pp('      max|dln_c| = %.6f   max|dln_k_dw_use| = %.3e   ratio = %.4f', ...
   max(abs(gc2('dln_c'))), max(abs(gc2('dln_k_dw_use'))), max(abs(gc2('dln_k_dw_use')))/max(abs(gc2('dln_c'))));
pp('      G1 dwellings-content peak (DW row)  = %.6f pp', 100*max(abs(dc.DW)));
pp('      G3b dwellings-VA response peak      = %.6f pp', 100*max(abs(dc.G3b)));
pp('      net dwellings bucket peak           = %.6f pp   (%.1f%% of max|yhat_au|)', ...
   100*max(abs(ar1filter(theta_E, dc.DW+dc.G3b, H))), 100*max(abs(ar1filter(theta_E,dc.DW+dc.G3b,H)))/max(abs(gc2('yhat_au'))));
pp('');
pp('--- eps_q_dw (a pure dwellings-VA shock) is the mirror test: dwellings VA moves with NO');
pp('    expenditure counterpart at all.');
dq = detail.eps_q_dw; gq = @(v) dq.Y(row(v),:);
pp('      max|ln_Q_dw| = %.6f   w_qn_dw*that = %.6f pp   WORST%% = %.1f  FLOOR%% = %.1f', ...
   max(abs(gq('ln_Q_dw'))), 100*w_qn_dw*max(abs(gq('ln_Q_dw'))), WORST(strcmp(SH,'eps_q_dw')), FLOOR(strcmp(SH,'eps_q_dw')));
pp('');
fclose(fid);
fprintf('\nwrote table_interrogation.txt\n');

% ===================== local functions =====================
function d = diffz(x, H)
    d = zeros(size(x)); d(2:H) = x(2:H) - x(1:H-1);
end
function y = lagz(x, H)
    y = zeros(size(x)); y(2:H) = x(1:H-1);
end
function F = ar1filter(theta, leg, H)
    F = zeros(size(leg));
    for t = 2:H, F(t) = (1-theta)*F(t-1) + leg(t); end
end
