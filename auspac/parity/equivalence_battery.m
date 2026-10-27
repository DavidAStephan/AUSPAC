% equivalence_battery — THE EQUIVALENCE TEST (driver research/sessions_archive/NEXT_SESSION_dd_twin_IRF_EQUIVALENCE.md
% §0/§1; rule research/model_build/dd_twin_port/dd_twin_irf_equiv_2026-08-24/DECISION_RULE_P51.md, pre-registered).
%
% For EVERY leg of ALL TEN certified shocks: AUSPAC-R0 vs the certified ll-R0 CSV, adjudicated as
%   INSIDE            inside the RULED certificate band (sign exact, |dq| <= DQ, |ln ratio| <= LX)
%   NEAR(chain)       outside it but inside the DIAGNOSTIC band (reported, never INSIDE)
%   ATTRIBUTED(PD-n)  a RATIFIED permanent difference licenses every missed tier
%   ATTRIBUTED(unported:blk)  a PORT row licenses every missed tier AND the block is DERIVED (P51 §4)
%   NULL              the certified column has no AUSPAC counterpart (NAMED)
%   DEFECT            none of the above — the product of this driver
%
% EXTENSION, NOT A FORK (driver §2): shock_defs('equivalence') / shock_run_arm / shock_base_of /
% shock_legs / auspac_baseline are the battery's own helpers. The band and the ledger are READ
% (auspac/aux/equivalence_ledger.txt), never typed here. Writes NOTHING in the sealed record.
%
% CWD CONTRACT: CWD = auspac/model/, called BY NAME with parity/ on the path. Judge by
% equivalence_report.txt's final token after the run settles, never the exit code (§1.-66).

assert(isfile(fullfile(pwd, 'consumption_joint.mod')), 'equivalence_battery: CWD must be auspac/model');
root    = fileparts(pwd); repo = fileparts(root);
csvdir  = fullfile(repo, 'research', 'comparators/standard_shocks_2026-08-19', 'csv');
ledgerf = fullfile(root, 'aux', 'equivalence_ledger.txt');
report  = fullfile(root, 'parity', 'equivalence_report.txt');
legcsv  = fullfile(root, 'parity', 'equivalence_legs.csv');
assert(isfolder(csvdir) && isfile(ledgerf));

fid  = fopen(report, 'w');  frep = @(varargin) fprintf(fid, varargin{:});
frep('AUSPAC EQUIVALENCE TEST — all ten certified shocks, every leg adjudicated\n');
frep('driver research/NEXT_SESSION_dd_twin_IRF_EQUIVALENCE.md; rule DECISION_RULE_P51.md (pre-registered)\n');
frep('run stamp: %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')));

% ---- the anchor (verified, never assumed) ----
ANCHOR = '81152876c356c591092d579de017fe671ace2b20';
[st, out] = system(sprintf('cd %s && git hash-object archive/au_pac.mod', repo));
anchor_ok = (st == 0) && strcmp(strtrim(out), ANCHOR);
frep('\nCERTIFIED ANCHOR: git hash-object archive/au_pac.mod = %s ; ANCHOR HOLDS : %s\n', strtrim(out), string(anchor_ok));
assert(anchor_ok, 'equivalence_battery: the reference vintage MOVED — stop (driver §2).');
[~, twh] = system(sprintf('cd %s && git hash-object auspac/model/consumption_joint.mod', repo));
frep('AUSPAC .mod: git hash-object = %s\n', strtrim(twh));

% ---- THE RULED BAND (BAND_PROPOSAL.md §4, ruled 2026-08-24) — typed ONCE, here, and echoed ----
LX_CERT = log(1 + 0.07);  DQ_CERT = 1;      % B-STRICT: the certificate band
LX_CHAIN= log(1 + 0.36);  DQ_CHAIN= 8;      % B-CHAIN : diagnostic only
NEGL = negl_floor(); NEGL_ESC = 5e-2; PHQ = 0.95;   % P40 C2/C3, value unchanged; the floor is
% now READ from auspac/parity/negl_floor.m (row KE2, §1.-378) rather than typed -- it was typed in
% THREE files and row KE2 was about to add four more, which is the typed-constant defect this
% session paid for at C-H9's vintage literal and pf_termpe's 1e-6.
KNIFE = 0.95;                               % ladder row 0.7: the KNIFE-EDGE lobe ratio = the §1.-299 clause-3(b) number. PRINTS ONLY.
frep('\nTHE RULED BAND: CERTIFICATE = sign exact & |dq| <= %d & |ln(auspac/cert)| <= %.4f (=7 %%)\n', DQ_CERT, LX_CERT);
frep('                DIAGNOSTIC  = sign exact & |dq| <= %d & |ln(auspac/cert)| <= %.4f (=36 %%) -> NEAR(chain)\n', DQ_CHAIN, LX_CHAIN);
frep('                permanent shocks: level-at-horizon test, no phase term (P40 C2)\n');

% ---- THE LEDGER (READ) ----
L = read_ledger(ledgerf);
frep('\nTHE LEDGER (READ from %s): %d entries — %d RATIFIED, %d PORT\n', ledgerf, numel(L), ...
     sum(strcmp({L.status},'RATIFIED')), sum(strcmp({L.status},'PORT')));

% ---- AUSPAC baseline and the shared machinery ----
IX = readtable(fullfile(csvdir, 'shock_index.csv'), 'TextType', 'string');
T  = 200;
[init, innov0, exon, last, bdesc] = auspac_baseline(T);
sim0 = auspac_simul_bw(init, T, innov0);   % ROW RV1.5 (2026-10-27): the SAME solver and fallback chain as the shocked arms (shock_run_arm.m)
rs   = (last+1):(last+T);
[LEGS, SHADOW] = shock_legs(rs);   % SHADOW: ladder row 0.1 -- printed beside a NULL leg, never scored
S    = shock_defs('equivalence');
frep('\nAUSPAC BASELINE (READ): T = %d from %s ; res_carry ''%s''/%d ; trend %s\n', T, char(last+1), ...
     bdesc.res_carry, bdesc.res_window, string(bdesc.trend));

% launch-quarter expenditure shares for the GDP decomposition (P51 §4(b)) — DERIVED
Y0 = sim0.AU_YER(last+1).data;
SH = struct('consumption_pct', sim0.AU_HH_COR(last+1).data/Y0, ...
            'business_investment_pct', (sim0.AU_IB_M(last+1).data+sim0.AU_IB_NM(last+1).data)/Y0, ...
            'dwelling_investment_pct', sim0.AU_IH(last+1).data/Y0, ...
            'govt_consumption_pct', sim0.AU_G(last+1).data/Y0, ...
            'exports_pct', sim0.AU_X(last+1).data/Y0, ...
            'imports_pct', -sim0.AU_M(last+1).data/Y0, ...
            'govt_investment_pct', sim0.AU_IG(last+1).data/Y0);   % ladder row 1.2a: AU_IG is in the identity
frep('GDP DECOMPOSITION SHARES (launch quarter, auspac, used on BOTH sides — disclosed): C %.3f IB %.3f IH %.3f G %.3f X %.3f M %.3f\n', ...
     SH.consumption_pct, SH.business_investment_pct, SH.dwelling_investment_pct, SH.govt_consumption_pct, SH.exports_pct, -SH.imports_pct);

% leg -> OWNING BLOCK (AUSPAC object's block; 'ported' = at full fidelity; identities/derived handled in P51 §4)
OWN = containers.Map( ...
 {'gdp_pct','consumption_pct','business_investment_pct','dwelling_investment_pct','govt_consumption_pct', ...
  'exports_pct','imports_pct','unemployment_rate_pp','unemployment_gap_pp','cpi_inflation_qtr_pp', ...
  'policy_rate_ann_pp','policy_rate_qtr_pp','real_exchange_rate_pct', ...
  'govt_investment_pct','cpi_inflation_yy_pp'}, ...
 {'identity','ported:consumption','ib_nm','housing','fiscal','exports','imports','employment','employment','pQ', ...
  'policy','policy','financial', ...
  'fiscal','pQ'});   % ladder row 0.1: the two legs un-NULLed / added on 2026-09-02
BLOCKS = {'mining','ib_nm','employment','housing','pQ','wages','exports','imports','fiscal','policy','financial','supply','belief-architecture','consumption-remainder','yhat_nm'};

tot = struct('inside',0,'near',0,'pd',0,'up',0,'null',0,'negl',0,'esc',0,'defect',0,'legs',0,'objm',0);
UPC = containers.Map(BLOCKS, num2cell(zeros(1,numel(BLOCKS))));
DEF = {}; ROWS = {}; LOB = {};   % LOB: §3.1 biphasic sweep, REPORT-ONLY (nothing here reaches a verdict)
CB = struct();                   % ladder row 0.2: per-shock (auspac, cert) reference values for the class-band block, REPORT-ONLY

for k = 1:numel(S)
    sh = S(k);
    if ~sh.primary, continue, end                       % primary arms only (P40 C5)
    ixr = IX(strcmp(IX.shock, sh.cert), :); target = ixr.target_size;
    frep('\n\n================================================================================\n');
    frep('%s — %s\n', upper(sh.cert), sh.label);
    frep('================================================================================\n');
    frep('  certified normalisation : %s -> %+.4f ; auspac instrument %s [%s]\n', string(ixr.normalised_to), target, strjoin(sh.exo,' + '), sh.kind);
    C = readtable(fullfile(csvdir, [sh.cert '.csv'])); C = C(C.regime == 0, :); HC = height(C);
    C = shock_cert_derived(C);   % ladder row 0.1: appends cpi_inflation_yy_pp (carries CONTROL L01-C1)

    % two-pass normalisation (P40 §2(3))
    % ⚠⚠ THE PASS-1 PROBE SCALE STEPS DOWN (P66). It was fixed at 1.0, which is not an
    % economic shock but a probe for the base — and a unit innovation is only safe while every
    % host damps it. P66 ported production's own government ECM, where rho_g = 0.85 multiplies
    % the GROWTH DEVIATION against an error correction of only b0_g = 0.05, so a unit res_AU_G
    % compounds roughly 1/(1-0.85) before the EC bites and the backward solver dies inside
    % Dynare rather than returning a flag. The MAP IS PRODUCTION'S OWN and is not the problem;
    % the probe was. The ladder is the §1.-90/§1.-94 pattern already used for the mega-shock:
    % step down until the run returns finite, and REPORT the scale used rather than hiding it.
    % A base measured at a smaller probe is BETTER conditioned, not worse — the pass that
    % follows rescales to the certified target either way.
    p1 = 1.0; s1 = []; 
    while true
        try
            [s1try, ~] = shock_run_arm(sh, p1, innov0, exon, init, T, last);
            if all(isfinite(s1try.AU_YER(rs).data)), s1 = s1try; break; end
        catch
        end
        p1 = p1 / 100;
        if p1 < 1e-8
            frep('  ⛔ PASS-1 PROBE FAILED at every scale down to 1e-8 — reported, not worked around\n');
            break
        end
    end
    if isempty(s1)
        frep('  ⛔ NO FINITE PASS-1 RUN; this shock contributes no legs (P51 K3 class)\n'); continue
    end
    if p1 ~= 1.0
        frep('  ⚠ pass-1 probe scale STEPPED DOWN to %.0e (the host is nonlinear at 1.0; P66)\n', p1);
    end
    b1 = shock_base_of(sh.base_kind, s1, sim0, rs, last) / p1;   % base is per UNIT probe
    if abs(b1) < 1e-12
        frep('  ⛔ NORMALISATION BASE %.3e BELOW THE 1e-12 FLOOR — MEASURED STRUCTURAL FACT, no legs (P51 K3)\n', b1); continue
    end
    % P40 §2(3)'s two-pass, EXTENDED to up to four passes (P51 addendum, recorded in the findings memo:
    % eps_g's first run landed 4.5 % off at pass 2 — AUSPAC is nonlinear in a 3 %-of-GDP impulse).
    % Passes stop as soon as the K3 wall (1 %) is met; the seven battery shocks already met it at pass 2.
    scale = target / b1; npass = 1; b2 = b1;
    while true
        [s1, dbg] = shock_run_arm(sh, scale, innov0, exon, init, T, last);
        b2 = shock_base_of(sh.base_kind, s1, sim0, rs, last); npass = npass + 1;
        normerr = abs(b2 - target)/abs(target);
        frep('  normalisation pass %d: scale %+.6g -> achieved %+.6g (err %.3f %%)\n', npass, scale, b2, 100*normerr);
        if normerr < 0.01 || npass >= 4, break, end
        scale = scale * target / b2;
    end
    frep('  normalisation: base(pass1) %+.6g ; final err %.3f %% (rule P40 K3 wall 1 %%: %s) ; %s\n', ...
         b1, 100*normerr, string(normerr < 0.01), dbg);
    if normerr >= 0.01
        frep('  ⚠⚠ K3: TIER-3 (magnitude) verdicts on this shock are NOT LIKE-FOR-LIKE; sign and phase survive a monotone rescale.\n');
    end

    % ---- pass A: every leg's raw measurement ----
    % CONTROL L01-C2 (ladder row 0.1): AUSPAC-side year-ended leg IS the 4-quarter sum of the
    % AUSPAC-side quarterly leg, to 1e-12 -- the two rows of the map are built from the same dpi.
    jq = find(strcmp(LEGS(:,1),'cpi_inflation_qtr_pp'),1); jy = find(strcmp(LEGS(:,1),'cpi_inflation_yy_pp'),1);
    if ~isempty(jq) && ~isempty(jy)
        xq = LEGS{jq,3}(s1, sim0); xy = LEGS{jy,3}(s1, sim0);
        xe = arrayfun(@(t) sum(xq(max(1,t-3):t)), (1:numel(xq))');
        assert(max(abs(xy - xe)) < 1e-12, 'CONTROL L01-C2 FAILED on %s: auspac y/y is not the 4-sum of auspac qtr', sh.cert);
    end
    M = struct();
    for j = 1:size(LEGS,1)
        cname = LEGS{j,1}; cv = C.(cname); [~, cq] = max(abs(cv)); cp = cv(cq); clr = cv(end);
        m = struct('cname',cname,'null',isempty(LEGS{j,3}),'cert',NaN,'cq',cq,'auspac',NaN,'tq',NaN, ...
                   'ph_un',false,'negl',false,'esc',false,'sign',false,'dq',NaN,'lr',NaN,'need','', ...
                   'inside',false,'near',false,'auspacpath',[],'certpath',cv,'objm',false);
        if m.null, M.(cname) = m; continue, end
        % C4 (rule P40, reused unchanged): the one shock-specific object break — production's
        % u_meas_rep is a CYCLICAL deviation that excludes the NAIRU shift itself.
        m.objm = strcmp(sh.cert, 'eps_ustar') && strcmp(cname, 'unemployment_rate_pp');
        x = LEGS{j,3}(s1, sim0); [~, tq] = max(abs(x)); tp = x(tq); tlr = x(end);
        m.ph_un = (cq >= PHQ*HC);
        if m.ph_un, cref = clr; tref = tlr; else, cref = cp; tref = tp; end
        m.cert = cref; m.auspac = tref; m.tq = tq; m.auspacpath = x;
        m.negl = abs(cref) < NEGL; m.esc = m.negl && abs(tref) > NEGL_ESC;
        m.sign = (tref ~= 0) && (sign(tref) == sign(cref));
        m.dq   = tq - cq;
        if m.sign, m.lr = log(abs(tref)/abs(cref)); else, m.lr = NaN; end
        need = '';
        if ~m.sign, need = [need '1']; end
        if ~m.ph_un && abs(m.dq) > DQ_CERT, need = [need '2']; end
        if ~m.sign || abs(m.lr) > LX_CERT, need = [need '3']; end
        m.need = need;
        m.inside = isempty(need) && ~m.negl;
        m.near   = ~m.inside && m.sign && (m.ph_un || abs(m.dq) <= DQ_CHAIN) && abs(m.lr) <= LX_CHAIN;
        M.(cname) = m;
    end

    % ---- pass B: adjudication in P51 §1 precedence, with §4's derivation ----
    frep('\n  %-30s %-22s %-22s %-6s %-5s %-8s %s\n', 'certified leg', 'CERTIFIED (R0)', 'AUSPAC', 'sign', 'dq', 'ln-ratio', 'VERDICT');
    frep('  (row 0.7) a trailing "| r 0.978 KNIFE-EDGE" = AUSPAC path is biphasic with lobes within 5 %% (ratio >= %.2f):\n', KNIFE);
    frep('  the reported extremum can hop lobes on a small move. IT CHANGES NO VERDICT, TIER, COUNT OR CSV ROW - P51 unchanged.\n');
    frep('  %s\n', repmat('-',1,118));
    for j = 1:size(LEGS,1)
        cname = LEGS{j,1}; m = M.(cname); tot.legs = tot.legs + 1;
        if m.null
            tot.null = tot.null + 1; v = 'NULL'; why = 'no auspac counterpart, NAMED';
            frep('  %-30s %+10.6f @Q%-4d      <NULL>                                     NULL LEG, NAMED\n', cname, C.(cname)(m.cq), m.cq);
            % ladder row 0.1: the SHADOW read -- the ruled substitute, PRINTED and NOT SCORED (R2 open)
            sj = find(strcmp(SHADOW(:,1), cname), 1);
            if ~isempty(sj)
                xs = SHADOW{sj,3}(s1, sim0); [~, sq] = max(abs(xs));
                frep('  %30s   shadow %-44s %+10.6f @Q%-4d  REPORTED, NOT SCORED\n', '', SHADOW{sj,2}, xs(sq), sq);
            end
            ROWS(end+1,:) = {sh.cert, cname, NaN, m.cq, NaN, NaN, '', NaN, NaN, v, why}; %#ok<SAGROW>
            continue
        end
        if m.objm
            tot.objm = tot.objm + 1; v = 'OBJECT-MISMATCH/UNAVAILABLE'; why = 'P40 C4: production u_meas_rep is a cyclical deviation excluding the NAIRU shift; no comparable auspac object';
            frep('  %-30s %+10.6f %-11s %+10.6f @Q%-4d %-6s %-5s %-8s %s\n', cname, m.cert, qtag(m,HC), m.auspac, m.tq, '', '', '', v);
            ROWS(end+1,:) = {sh.cert, cname, m.cert, m.cq, m.auspac, m.tq, '', m.dq, m.lr, v, why}; %#ok<SAGROW>
            LOB{end+1,1} = lobe_row(sh.cert, cname, m, v, DQ_CERT, LX_CERT, NEGL); %#ok<SAGROW>
            continue
        end
        if m.negl
            tot.negl = tot.negl + 1; v = 'CERT-NEGLIGIBLE'; why = 'certified |peak| < 1e-2';
            if m.esc, tot.esc = tot.esc + 1; v = 'CERT-NEGLIGIBLE ⛔ ESCALATED'; why = 'production says nothing happens, AUSPAC says something does'; end
            frep('  %-30s %+10.6f %-11s %+10.6f @Q%-4d %-6s %-5s %-8s %s\n', cname, m.cert, qtag(m,HC), m.auspac, m.tq, '', '', '', v);
            ROWS(end+1,:) = {sh.cert, cname, m.cert, m.cq, m.auspac, m.tq, '', m.dq, m.lr, v, why}; %#ok<SAGROW>
            LOB{end+1,1} = lobe_row(sh.cert, cname, m, v, DQ_CERT, LX_CERT, NEGL); %#ok<SAGROW>
            continue
        end
        if m.inside
            tot.inside = tot.inside + 1; v = 'INSIDE'; why = 'inside the certificate band';
        else
            [v, why, blk] = adjudicate(sh.cert, cname, m, M, L, OWN, SH, DQ_CERT);
            switch v
              case 'ATTRIBUTED(PD)',  tot.pd = tot.pd + 1;
              case 'ATTRIBUTED(UP)',  tot.up = tot.up + 1; UPC(blk) = UPC(blk) + 1; v = sprintf('ATTRIBUTED(unported:%s)', blk);
              case 'DEFECT',          tot.defect = tot.defect + 1; DEF{end+1} = sprintf('%s / %-28s tiers %s missed (cert %+.6f @Q%d, auspac %+.6f @Q%d) — %s', sh.cert, cname, m.need, m.cert, m.cq, m.auspac, m.tq, why); %#ok<SAGROW>
            end
            if strncmp(v,'ATTRIBUTED',10), v = sprintf('%s %s', v, sprintf('[%s]', blk)); end
            if m.near, tot.near = tot.near + 1; v = [v ' · NEAR(chain)']; end
        end
        lb = lobe_row(sh.cert, cname, m, v, DQ_CERT, LX_CERT, NEGL);   % row 0.7: ONE lobe measurement, printed AND stored
        frep('  %-30s %+10.6f %-11s %+10.6f @Q%-4d %-6s %-5s %-8s %s%s\n', cname, m.cert, qtag(m,HC), m.auspac, m.tq, ...
             ternary(m.sign,'ok','MISS'), dqtag(m), lrtag(m), v, kelab(lb, KNIFE));
        if ~m.inside, frep('  %30s   tiers missed %-4s : %s\n', '', m.need, wrapt(why, 80, 38)); end
        % ladder row 2.1: a registered SHADOW is printed beside a SCORED leg as well (the CORE read on
        % the CPI legs) -- REPORTED, NOT SCORED: nothing below this line reads xs2.
        sj2 = find(strcmp(SHADOW(:,1), cname), 1);
        if ~isempty(sj2)
            xs2 = SHADOW{sj2,3}(s1, sim0); [~, sq2] = max(abs(xs2));
            frep('  %30s   shadow %-44s %+10.6f @Q%-4d  REPORTED, NOT SCORED\n', '', SHADOW{sj2,2}, xs2(sq2), sq2);
        end
        ROWS(end+1,:) = {sh.cert, cname, m.cert, m.cq, m.auspac, m.tq, m.need, m.dq, m.lr, v, why}; %#ok<SAGROW>
        LOB{end+1,1} = lb; %#ok<SAGROW>
    end
    % ladder row 0.2: keep every scored leg's reference values (peak, or level-at-horizon on a permanent shock)
    for j = 1:size(LEGS,1)
        mm = M.(LEGS{j,1}); if mm.null, continue, end
        CB.(sh.cert).(LEGS{j,1}) = struct('auspac', mm.auspac, 'tq', mm.tq, 'cert', mm.cert, 'cq', mm.cq, 'ph_un', mm.ph_un);
    end
end

% ---- the null-port shock (eps_ibar_us) is not in shock_defs: NAMED here from the ledger ----
frep('\n\n================================================================================\n');
frep('EPS_IBAR_US — NULL PORT (shock_battery_report.txt''s derived verdict; ledger UP-financial-null)\n');
frep('================================================================================\n');
frep('  the whole shock is ATTRIBUTED(unported:financial): no foreign rate anywhere in AUSPAC (0/0, control fires 2).\n');
UPC('financial') = UPC('financial') + 1; tot.up = tot.up + 1;
ROWS(end+1,:) = {'eps_ibar_us','*',NaN,NaN,NaN,NaN,'123',NaN,NaN,'ATTRIBUTED(unported:financial) [financial]','NULL PORT — the foreign leg of UIP is unported (UP-financial-null)'};

% ---- summary + token ----
frep('\n\n================================================================================\nSUMMARY\n================================================================================\n');
frep('  legs evaluated %d ; NULL %d ; CERT-NEGLIGIBLE %d (escalated %d) ; OBJECT-MISMATCH %d\n', tot.legs, tot.null, tot.negl, tot.esc, tot.objm);
frep('  INSIDE (certificate band)            : %d\n', tot.inside);
frep('  NEAR(chain) (diagnostic band only)   : %d\n', tot.near);
frep('  ATTRIBUTED to a RATIFIED entry       : %d\n', tot.pd);
frep('  ATTRIBUTED to an UNPORTED block      : %d\n', tot.up);
for b = 1:numel(BLOCKS), if UPC(BLOCKS{b}) > 0, frep('      %-24s %d\n', BLOCKS{b}, UPC(BLOCKS{b})); end, end
frep('  ⛔ DEFECT                             : %d\n', tot.defect);
for q = 1:numel(DEF), frep('      %s\n', DEF{q}); end
frep('\n  ⛔ WHAT THIS DOES NOT CLAIM: DIAGNOSTIC mode (driver §0). An ATTRIBUTED(unported) leg is a\n');
frep('     recorded claim against a PORT row, not a certificate; the per-block counts are the ratchet\n');
frep('     the port sessions must drive down. Nothing here is conformance evidence for production (R6).\n');
bl = ''; for b = 1:numel(BLOCKS), if UPC(BLOCKS{b}) > 0, bl = [bl sprintf('%s %d, ', BLOCKS{b}, UPC(BLOCKS{b}))]; end, end %#ok<AGROW>
frep('\nEQUIVALENCE (DIAGNOSTIC): INSIDE %d; NEAR %d; ATTRIBUTED-LEDGER %d; ATTRIBUTED-UNPORTED %d [%s]; NULL %d; DEFECT %d\n', ...
     tot.inside, tot.near, tot.pd, tot.up, strtrim(regexprep(bl, ', $', '')), tot.null, tot.defect);
% ===================================================================================
% LADDER ROW 0.2 (2026-09-02): THE CLASS-BAND COMPARATOR BLOCK — WARNINGS ONLY, NO FLAG
% ===================================================================================
% Bands READ from parity/class_bands.txt (transcribed from the 2026-09-02 ECB-audit, D §2), in
% the certified leg's own units at the certified normalisation. INSIDE / OUTSIDE / NA is PRINTED
% beside AUSPAC's and production's reference values and NOTHING is computed from it: this block
% cannot change a verdict, a token, a ratchet or a pin (CLAUDE.md, comparator bands are warnings).
% The test for which kind a number is: does a gate compute pass/fail from it? Here, nothing does.
frep('\n\n================================================================================\n');
frep('CLASS BANDS (ladder row 0.2) — the reference-model range per leg, D §2. WARNINGS, NO FLAG.\n');
frep('================================================================================\n');
frep('  band = range spanned by FR-BDF 2019/2026, ECB-BASE, ECB-(RE)BASE, MARTIN, DINGO, RSH on that\n');
frep('  leg (parity/class_bands.txt). A leg OUTSIDE its band is a disclosure obligation, not a defect;\n');
frep('  auspac and PRODUCTION are both shown so an inherited miss is visible as inherited.\n');
frep('  ⚠ a band on cpi_inflation_yy_pp is the YEAR-ENDED object and is never applied to the q/q leg.\n\n');
frep('  %-13s %-24s %-18s %-22s %-9s %-22s %s\n', 'shock', 'leg', 'class band', 'AUSPAC', 'verdict', 'PRODUCTION (cert)', 'verdict');
frep('  %s\n', repmat('-',1,118));
cbf = fullfile(root, 'parity', 'class_bands.txt');
cbL = strsplit(fileread(cbf), newline); ncb = 0; nout = 0; nout_p = 0;
for q = 1:numel(cbL)
    ln = strtrim(cbL{q}); if isempty(ln) || ln(1) == '#', continue, end
    pp = strtrim(strsplit(ln, '|')); if numel(pp) < 5, continue, end
    csh = pp{1}; cleg = pp{2}; lo = str2double(pp{3}); hi = str2double(pp{4});
    base = regexprep(cleg, '@.*$', ''); tagb = regexprep(cleg, '^[^@]*', '');
    if strcmp(base, 'i10y_ann_pp'), continue, end     % read by monetary_irf.m, not a certified leg
    bandtxt = sprintf('%s..%s', num2str(lo), num2str(hi));
    if ~isfield(CB, csh) || ~isfield(CB.(csh), base)
        frep('  %-13s %-24s %-18s %-22s %-9s %-22s %s\n', csh, cleg, bandtxt, '(not scored)', 'NA', '', 'NA'); continue
    end
    r = CB.(csh).(base); ncb = ncb + 1;
    vt = band_verdict(r.auspac, lo, hi); vp = band_verdict(r.cert, lo, hi);
    if strcmp(vt, 'OUTSIDE'), nout = nout + 1; end
    if strcmp(vp, 'OUTSIDE'), nout_p = nout_p + 1; end
    frep('  %-13s %-24s %-18s %+10.4f @Q%-8d %-9s %+10.4f @Q%-8d %s%s\n', csh, cleg, bandtxt, r.auspac, r.tq, vt, r.cert, r.cq, vp, ternary(isempty(tagb), '', ['  <- ' tagb(2:end) ' band']));
end
frep('\n  %d leg-bands read; AUSPAC outside %d, PRODUCTION outside %d. NO FLAG IS COMPUTED FROM THIS BLOCK.\n', ncb, nout, nout_p);

% ===================================================================================
% §3.1 THE BIPHASIC LOBE SWEEP — DIAGNOSTIC, REPORT-ONLY, AND IT SCORES NOTHING
% ===================================================================================
% Driver research/sessions_archive/NEXT_SESSION_dd_twin_RATE_LEG.md §3.1, itself the recommendation
% register §1.-165(4) made and did NOT take. THE PROBLEM IT MEASURES:
%
%   this harness reports the max|.| quarter. On a BIPHASIC path — one lobe positive,
%   one negative — the reported extremum can switch lobes while the path barely moves,
%   and the table then says SIGN MISS or a large phase jump for a response that did not
%   invert. §1.-165 measured exactly that on eps_c/business_investment_pct: the two
%   lobes sat within 4.4 %, P67D deepened the tail 8 %, and the argmax crossed.
%   NOTHING in the harness distinguished "the response inverted" from "the reported
%   extremum switched lobes". This section does, for EVERY certified leg.
%
% ⛔ IT IS PRINTED AFTER THE TOKEN AND IT CHANGES NO VERDICT, NO TIER, NO COUNT AND NO
%   ROW OF equivalence_legs.csv. A METRIC CHANGE IS THE PRINCIPAL'S (driver §0/§7.1);
%   this measures and recommends. The evidence that it is inert is the token itself,
%   which must be byte-identical to P67D's.
%
% WHAT IS COMPUTED, per leg, on the SAME paths the verdicts were read from:
%   AUSPAC hump  = max(x) @q       AUSPAC tail = min(x) @q       ratio = min|.|/max|.|
%   FRAGILE    = biphasic AND ratio >= 0.80, i.e. the argmax is NEAR-DEGENERATE: an 20 %
%                move in either lobe can flip which one is reported.
%   alt-lobe   = AUSPAC lobe whose sign MATCHES the certified reference.
%   gain       = which CURRENTLY-MISSED tiers that alternate lobe would satisfy.
%   ⭑ CROSS-CANDIDATE = FRAGILE and the alternate lobe recovers tier 1 or tier 2.
%     Those, and only those, are legs where the reported sign/phase miss may be a lobe
%     crossing rather than a structural difference.
% ⚠ AN ALTERNATE LOBE EXISTING IS NOT A PASS. If the lobes are far apart AUSPAC really
%   does have a dominant opposite-signed response and the miss is structural — which is
%   why the flag requires the RATIO, not merely the existence of the other lobe.
% ⚠ Permanent shocks are scored at the HORIZON LEVEL, not at a peak (P40 C2), so no lobe
%   verdict can apply to them; they are marked LEVEL-AT-HORIZON and reported anyway.
frep('\n\n================================================================================\n');
frep('§3.1 BIPHASIC LOBE SWEEP — DIAGNOSTIC ONLY, SCORES NOTHING (driver §3.1)\n');
frep('================================================================================\n');
frep('  FRAGILE = biphasic and the two lobes sit within 20 %% of each other (ratio >= 0.80).\n');
frep('  gain    = the tiers the ALTERNATE (cert-signed) auspac lobe would satisfy, of those now missed.\n');
frep('  ⭑ CROSS-CANDIDATE = FRAGILE and the alternate lobe recovers tier 1 or tier 2.\n\n');
frep('  %-13s %-30s %8s %-11s %-11s %6s %-11s %-5s %s\n', 'shock', 'leg', 'missed', 'auspac hump', 'auspac tail', 'ratio', 'alt lobe', 'gain', 'FLAG');
frep('  %s\n', repmat('-',1,128));
nb = 0; nfrag = 0; ncross = 0; ncertbi = 0; ncertfrag = 0; CROSS = {}; RISK = {}; UNREP = {};
for q = 1:size(LOB,1)
    r = LOB{q,1};
    if r.bi, nb = nb + 1; end
    if r.fragile, nfrag = nfrag + 1; end
    if r.certbi, ncertbi = ncertbi + 1; end
    if r.certfragile, ncertfrag = ncertfrag + 1; end
    if r.cross, ncross = ncross + 1; CROSS{end+1} = r; end %#ok<SAGROW>
    % ⭑ THE WIDER COUNT, AND IT IS THE ONE THAT MATTERS MOST. Fragility is a threshold and a
    % threshold is a choice; THIS is not. A leg with '1' in its gain is one where AUSPAC
    % CARRIES a response of the certified sign and the max|.| metric reports the other lobe
    % instead. Whether that is "a lobe crossing" or "a genuinely dominant opposite response"
    % is what the ratio decides — but the fact that the cert-signed response EXISTS is a
    % measurement, independent of any threshold, and a TIER-1 miss never says so.
    if any(r.gain == '1'), UNREP{end+1} = r; end %#ok<SAGROW>
    % ⭑ THE FORWARD-LOOKING HALF. A leg whose tier 1 currently PASSES but whose lobes are
    % within 20 % is one where the NEXT step can deepen one lobe by a few percent and the
    % table will report a SIGN FLIP that never happened — which is precisely what P67D did
    % to eps_c. These are the legs to check FIRST when a step appears to break a sign.
    if r.fragile && ~any(r.need == '1') && ~r.ph_un, RISK{end+1} = r; end %#ok<SAGROW>
    if ~r.bi && isempty(r.gain), continue, end          % one-signed and nothing to say
    frep('  %-13s %-30s %8s %+8.5f@%-2d %+8.5f@%-2d %6s %+8.5f@%-2d %-5s %s\n', ...
         r.shock, r.leg, ternary(isempty(r.need),'-',r.need), r.hp, r.hq, r.tp, r.tq, ...
         ternary(isnan(r.ratio),'  -  ',sprintf('%5.3f',r.ratio)), r.alt, r.altq, ...
         ternary(isempty(r.gain),'-',r.gain), r.flag);
end
frep('\n  SWEPT %d legs (every non-NULL leg of all ten certified shocks).\n', size(LOB,1));
frep('    auspac path BIPHASIC                          : %d\n', nb);
frep('    auspac path FRAGILE (lobes within 20 %%)        : %d\n', nfrag);
frep('    ⭑ CROSS-CANDIDATE (fragile AND recovers T1/T2): %d\n', ncross);
frep('    ⚠ AT RISK (tier 1 passes today, lobes within 20 %%): %d\n', numel(RISK));
frep('    ⭑ TIER-1 MISSES CARRYING AN UNREPORTED CERT-SIGNED LOBE (threshold-free): %d\n', numel(UNREP));
frep('    T1b — tier-1 misses labelled INVERTED / LOBE-ORDER / not-applicable: %d / %d / %d\n', ...
     sum(cellfun(@(r) strcmp(r.t1lab,'INVERTED'),   LOB)), ...
     sum(cellfun(@(r) strcmp(r.t1lab,'LOBE-ORDER'), LOB)), ...
     sum(cellfun(@(r) strcmp(r.t1lab,'T1b-NA'),     LOB)));
frep('    certified path biphasic / fragile           : %d / %d\n', ncertbi, ncertfrag);
if isempty(CROSS)
    frep('\n  ⭑ NO LEG BESIDES THE ONES LISTED ABOVE IS A CROSS-CANDIDATE. On this measurement the\n');
    frep('    eps_c case is NOT representative: the reported TIER-1/TIER-2 counts elsewhere are not\n');
    frep('    inflated by lobe crossings, and §1.-165(4)''s "eps_c is unlikely to be the only affected\n');
    frep('    leg" is REFUTED by measurement rather than carried forward as an assumption.\n');
else
    frep('\n  ⛔ THE CROSS-CANDIDATES — on these legs the reported tier is NOT what its label implies.\n');
    frep('  ⚠ SPLIT BY VERDICT, because they do NOT all cost the same: only a DEFECT row is a scored\n');
    frep('    count this driver is trying to drive to zero. A CERT-NEGLIGIBLE leg is one where\n');
    frep('    PRODUCTION says nothing happens, so a lobe crossing there changes no scored tier and\n');
    frep('    the escalation flag it already carries is the honest reading.\n');
    nd = 0;
    for q = 1:numel(CROSS)
        r = CROSS{q}; if strncmp(r.verdict,'DEFECT',6), nd = nd + 1; end
        frep('    %-13s %-30s reported %+8.5f @Q%-3d ; alt lobe %+8.5f @Q%-3d ; cert %+8.5f @Q%-3d ; lobes within %5.1f %% ; recovers tier(s) %-3s ; %s\n', ...
             r.shock, r.leg, r.rep, r.repq, r.alt, r.altq, r.cert, r.certq, 100*(1-r.ratio), r.gain, r.verdict);
    end
    frep('    ⭑ OF THESE, %d ARE SCORED DEFECTs — the reported TIER-1 sign miss on each is a LOBE\n', nd);
    frep('      CROSSING, not an inversion, and AUSPAC DOES carry a cert-signed response there.\n');
    frep('      ⚠ IT DOES NOT MAKE THEM PASS. Tier 3 (magnitude) is judged on the SAME alternate\n');
    frep('      lobe and is reported above; a leg can have the right sign in the right quarter and\n');
    frep('      still be several times too small, which is a DIFFERENT and still-open defect.\n');
end
% ---- T1b, on the SCORED DEFECTs only: which sign misses are real (§1.-167) ----
DL = LOB(cellfun(@(r) strncmp(r.verdict,'DEFECT',6) && ~isempty(r.t1lab), LOB));
if ~isempty(DL)
    frep('\n  ⭑⭑⭑ T1b — EVERY SCORED **DEFECT** WHOSE TIER-1 MISS IS LABELLED, and the label is the\n');
    frep('    difference between "AUSPAC responds the other way" and "the metric read the other lobe":\n');
    frep('    %-13s %-30s %-11s %-11s %-13s %s\n', 'shock', 'leg', 'cert @ its pk', 'auspac @ THAT q', 'auspac max|.|', 'T1 LABEL');
    for q = 1:numel(DL)
        r = DL{q};
        frep('    %-13s %-30s %+8.5f@%-2d %+8.5f     %+8.5f@%-2d %s\n', r.shock, r.leg, ...
             r.cert, r.certq, r.t1b_val, r.rep, r.repq, r.t1lab);
    end
    frep('    ⭑ INVERTED %d / LOBE-ORDER %d. ⛔ A LOBE-ORDER LABEL IS NOT A PASS — the leg still misses\n', ...
         sum(cellfun(@(r) strcmp(r.t1lab,'INVERTED'), DL)), sum(cellfun(@(r) strcmp(r.t1lab,'LOBE-ORDER'), DL)));
    frep('      tier 1 as SCORED and stays a DEFECT; what the label buys is that a port aimed at it is\n');
    frep('      aimed at a MAGNITUDE or SHAPE object, not at a sign reversal that is not there.\n');
end
if ~isempty(UNREP)
    frep('\n  ⭑ EVERY TIER-1 MISS WHOSE AUSPAC PATH CARRIES A CERT-SIGNED LOBE ANYWAY (no threshold —\n');
    frep('    the ratio column is what separates "a lobe crossing" from "a dominant opposite response"):\n');
    frep('    %-13s %-30s %-11s %-11s %6s %-8s %s\n', 'shock', 'leg', 'reported', 'cert-signed', 'ratio', 'recovers', 'verdict');
    for q = 1:numel(UNREP)
        r = UNREP{q};
        frep('    %-13s %-30s %+8.5f@%-2d %+8.5f@%-2d %6.3f %-8s %s\n', r.shock, r.leg, ...
             r.rep, r.repq, r.alt, r.altq, r.ratio, r.gain, r.verdict);
    end
end
if ~isempty(RISK)
    frep('\n  ⚠ AT RISK — tier 1 PASSES today, but the lobes are within 20 %%, so the NEXT step can\n');
    frep('    deepen one lobe a few per cent and the table will report a SIGN FLIP THAT DID NOT\n');
    frep('    HAPPEN. That is exactly what P67D did to eps_c. Check these FIRST when a step\n');
    frep('    appears to break a sign:\n');
    for q = 1:numel(RISK)
        r = RISK{q};
        frep('    %-13s %-30s hump %+8.5f @Q%-3d vs tail %+8.5f @Q%-3d (within %.1f %%) ; %s\n', ...
             r.shock, r.leg, r.hp, r.hq, r.tp, r.tq, 100*(1-r.ratio), r.verdict);
    end
end
frep('\n  ⭑ RECOMMENDATION (the change itself is the principal''s, driver §7.1): report beside every\n');
frep('    leg whether AUSPAC path is biphasic and how close the lobes are, so a lobe crossing is\n');
frep('    VISIBLE AS ONE. The cheapest form is this table, kept and read at every step; the stronger\n');
frep('    form scores the CERT-SIGNED lobe on tiers 1-2 whenever the path is FRAGILE, which would\n');
frep('    change what the harness scores on and is therefore NOT taken here.\n');
frep('  ⚠ STATED LIMIT: this reads the SIGN STRUCTURE of a path, not its shape. Two paths with the\n');
frep('    same two lobes can still differ everywhere between them, and a leg that is NOT fragile can\n');
frep('    still be wrong. It removes one specific false reading; it certifies nothing.\n');

fclose(fid);

% ---- the sweep, machine-readable (a SEPARATE file — equivalence_legs.csv is untouched) ----
LR = cell(size(LOB,1), 23);
for q = 1:size(LOB,1)
    r = LOB{q,1};
    LR(q,:) = {r.shock, r.leg, r.verdict, r.need, r.ph_un, r.rep, r.repq, r.cert, r.certq, ...
               r.hp, r.hq, r.tp, r.tq, r.ratio, r.certratio, r.alt, r.altq, r.gain, r.bi, r.flag, ...
               r.t1b_val, r.t1b, r.t1lab};
end
Tl = cell2table(LR, 'VariableNames', {'shock','leg','verdict','tiers_missed','level_at_horizon', ...
     'reported','reported_q','cert','cert_q','auspac_hump','auspac_hump_q','auspac_tail','auspac_tail_q', ...
     'auspac_lobe_ratio','cert_lobe_ratio','alt_lobe','alt_lobe_q','alt_gain','biphasic','flag', ...
     'auspac_at_cert_peak','t1b_sign_ok','t1_label'});
writetable(Tl, fullfile(root, 'parity', 'biphasic_legs.csv'));

% ---- machine-readable legs ----
Tb = cell2table(ROWS, 'VariableNames', {'shock','leg','cert','cert_q','auspac','auspac_q','tiers_missed','dq','lr','verdict','why'});
writetable(Tb, legcsv);
fprintf('equivalence_battery: report %s ; legs %s\n', report, legcsv);
type(report);

% ===================================================================== local functions
function L = read_ledger(f)
L = struct('id',{},'status',{},'tiers',{},'legs',{},'shocks',{},'cap',{},'block',{},'text',{});
txt = splitlines(fileread(f));
for i = 1:numel(txt)
    t = strtrim(txt{i}); if isempty(t) || t(1) == '#', continue, end
    p = strtrim(split(t, '|')); assert(numel(p) == 8, 'equivalence_ledger.txt: bad row %d', i);
    L(end+1) = struct('id',p{1},'status',p{2},'tiers',p{3},'legs',{split_list(p{4})},'shocks',{split_list(p{5})}, ...
                      'cap',str2double(p{6}),'block',p{7},'text',p{8}); %#ok<AGROW>
end
end
function c = split_list(s), if isempty(s), c = {}; else, c = strtrim(split(s, ','))'; end, end
function ok = licenses(e, shock, leg, need, lr)
ok = (any(strcmp(e.shocks,'*')) || any(strcmp(e.shocks,shock))) && (any(strcmp(e.legs,'*')) || any(strcmp(e.legs,leg)));
if ~ok, return, end
for t = need, if ~any(e.tiers == t), ok = false; return, end, end
if any(need == '3') && ~isnan(e.cap) && (isnan(lr) || abs(lr) > e.cap), ok = false; end
end
function [v, why, blk] = adjudicate(shock, leg, m, M, L, OWN, SH, DQ)
% P51 §1 precedence with §4's derivation. Returns 'ATTRIBUTED(PD)' | 'ATTRIBUTED(UP)' | 'DEFECT'.
blk = '';
% 3. a RATIFIED entry licensing every missed tier
for e = L(strcmp({L.status},'RATIFIED'))
    if licenses(e, shock, leg, m.need, m.lr), v = 'ATTRIBUTED(PD)'; blk = e.id; why = sprintf('%s: %s', e.id, e.text); return, end
end
% 4. derive the candidate block(s), in order
cands = {}; how = '';
own = OWN(leg);
switch leg
  case 'gdp_pct'
    comps = {'consumption_pct','business_investment_pct','dwelling_investment_pct','govt_consumption_pct','govt_investment_pct','exports_pct','imports_pct'};
    q = m.cq; if m.ph_un, q = numel(m.certpath); end
    contrib = zeros(1,numel(comps));
    for c = 1:numel(comps)
        mc = M.(comps{c}); if isnan(mc.auspac), continue, end
        contrib(c) = SH.(comps{c}) * (mc.auspacpath(q) - mc.certpath(q));
    end
    [~, o] = sort(abs(contrib), 'descend');
    how = sprintf('GDP decomposition at Q%d: ', q);
    for c = o, how = [how sprintf('%s %+.3f; ', strrep(comps{c},'_pct',''), contrib(c))]; end %#ok<AGROW>
    for c = o(1:min(2,end))
        cands{end+1} = block_of(comps{c}, shock, OWN); %#ok<AGROW>
    end
  case {'unemployment_rate_pp','unemployment_gap_pp'}
    g = M.gdp_pct;
    if g.inside, cands = {'employment'}; how = 'GDP is INSIDE, so the miss is the labour block''s own (Okun)';
    else, [~, ~, gb] = adjudicate(shock, 'gdp_pct', g, M, L, OWN, SH, DQ); cands = {gb, 'employment'}; how = sprintf('inherits gdp_pct (Okun) -> %s', gb); end
  case {'policy_rate_ann_pp','policy_rate_qtr_pp'}
    u = M.unemployment_gap_pp; p = M.cpi_inflation_qtr_pp;
    if (u.inside || u.negl || u.objm) && (p.inside || p.negl || p.objm), cands = {'policy','belief-architecture'}; how = 'both Taylor inputs INSIDE/negligible, so the rule or the perceived law';
    else
        wu = ternary(u.inside || u.negl || u.objm, 0, abs(nz(u.lr)) + 10*~u.sign); wp = ternary(p.inside || p.negl, 0, abs(nz(p.lr)) + 10*~p.sign);
        if wu >= wp, [~,~,ub] = adjudicate(shock,'unemployment_gap_pp',u,M,L,OWN,SH,DQ); cands = {ub,'policy'}; how = sprintf('inherits the worse Taylor input unemployment_gap_pp -> %s', ub);
        else, cands = {'pQ','policy'}; how = 'inherits the worse Taylor input cpi_inflation_qtr_pp -> pQ'; end
    end
  case 'consumption_pct'      % the PORTED block: the mapping-defect detector (P51 §4(e))
    ins = {'gdp_pct','unemployment_gap_pp','policy_rate_qtr_pp','cpi_inflation_qtr_pp'};
    worst = ''; ww = 0;
    for c = 1:numel(ins), mi = M.(ins{c}); if mi.inside || mi.negl || mi.objm, continue, end
        w = abs(nz(mi.lr)) + 10*~mi.sign + 0.1*abs(nz(mi.dq)); if w > ww, ww = w; worst = ins{c}; end, end
    if isempty(worst)
        if strcmp(m.need, '3'), cands = {'consumption-remainder'}; how = 'every input INSIDE; magnitude alone misses -> the block''s own unported remainders';
        else, v = 'DEFECT'; why = sprintf('PORTED block misses tiers %s while EVERY input (gdp, u_gap, policy rate, cpi) is INSIDE — a mapping defect in the ported block', m.need); return; end
    else
        [~,~,wb] = adjudicate(shock, worst, M.(worst), M, L, OWN, SH, DQ); cands = {wb, 'consumption-remainder', 'wages'};
        how = sprintf('ported block; worst input %s -> %s', worst, wb);
    end
  otherwise
    cands = {block_of(leg, shock, OWN)}; how = sprintf('owned by block %s', cands{1});
end
% 5. a PORT row for a candidate block licensing every missed tier
for c = 1:numel(cands)
    for e = L(strcmp({L.status},'PORT'))
        if strcmp(e.block, cands{c}) && licenses(e, shock, leg, m.need, m.lr)
            v = 'ATTRIBUTED(UP)'; blk = e.block; why = sprintf('%s (%s) — %s', e.id, how, e.text); return
        end
    end
end
% also: shock-scoped PORT rows on '*' legs (the instrument object itself differs)
for e = L(strcmp({L.status},'PORT'))
    if any(strcmp(e.legs,'*')) && ~any(strcmp(e.shocks,'*')) && licenses(e, shock, leg, m.need, m.lr)
        v = 'ATTRIBUTED(UP)'; blk = e.block; why = sprintf('%s (shock-scoped: the instrument object differs) — %s', e.id, e.text); return
    end
end
v = 'DEFECT'; blk = '';
why = sprintf('no ratified entry and no PORT row licenses tiers %s for candidate block(s) {%s}; %s', m.need, strjoin(cands, ', '), how);
end
function b = block_of(leg, shock, OWN)
b = OWN(leg);
if strcmp(leg,'business_investment_pct') && strcmp(shock,'eps_tot_perm'), b = 'mining'; end
if strncmp(b,'ported:',7), b = 'consumption-remainder'; end
if strcmp(b,'identity'), b = 'supply'; end
end
function s = qtag(m, HC), if m.ph_un, s = sprintf('Q%d level', HC); else, s = sprintf('peak @Q%d', m.cq); end, end
function s = dqtag(m), if m.ph_un, s = 'n/a'; else, s = sprintf('%+d', m.dq); end, end
function s = lrtag(m), if isnan(m.lr), s = 'n/a'; else, s = sprintf('%+.3f', m.lr); end, end
function x = nz(x), if isnan(x), x = 0; end, end
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
function s = wrapt(t, w, ind)
words = split(t, ' '); s = ''; line = '';
for i = 1:numel(words)
    if numel(line) + numel(words{i}) + 1 > w, s = [s line newline repmat(' ',1,ind)]; line = ''; end %#ok<AGROW>
    line = [line words{i} ' ']; %#ok<AGROW>
end
s = [s strtrim(line)];
end
function r = lobe_row(shock, leg, m, v, DQ, LX, NEGL)
% lobe_row — §3.1's per-leg lobe measurement. PURE: it reads m and returns a struct, and
% NOTHING it returns is read by any verdict, tier, count or CSV row of the scoring path.
x  = m.auspacpath(:);  cv = m.certpath(:);
[hp, hq] = max(x);   [tp, tq] = min(x);
[chp, ~] = max(cv);  [ctp, ~] = min(cv);
mx = max(abs(hp), abs(tp)); mn = min(abs(hp), abs(tp));
r  = struct('shock', shock, 'leg', leg, 'verdict', v, 'need', m.need, 'ph_un', m.ph_un, ...
            'rep', m.auspac, 'repq', m.tq, 'cert', m.cert, 'certq', m.cq, ...
            'hp', hp, 'hq', hq, 'tp', tp, 'tq', tq, 'ratio', NaN, 'certratio', NaN, ...
            'alt', NaN, 'altq', NaN, 'gain', '', 'bi', false, 'certbi', false, ...
            'fragile', false, 'certfragile', false, 'cross', false, 'flag', '', ...
            't1b', false, 't1b_val', NaN, 't1b_ok', false, 't1lab', '');
% BIPHASIC: both signs present, and the SMALLER lobe is above the harness's own negligibility
% floor — a 1e-9 excursion of the other sign is numerical noise, not a lobe.
r.bi = (hp > 0) && (tp < 0) && (mn > NEGL);
if r.bi && mx > 0, r.ratio = mn/mx; end
cmn = min(abs(chp), abs(ctp)); cmx = max(abs(chp), abs(ctp));
r.certbi = (chp > 0) && (ctp < 0) && (cmn > NEGL);
if r.certbi && cmx > 0, r.certratio = cmn/cmx; end
r.fragile     = r.bi     && r.ratio     >= 0.80;
r.certfragile = r.certbi && r.certratio >= 0.80;
% the ALTERNATE lobe = AUSPAC lobe carrying the CERTIFIED sign
if ~isnan(m.cert) && m.cert ~= 0
    if m.cert > 0, r.alt = hp; r.altq = hq; else, r.alt = tp; r.altq = tq; end
end
% which CURRENTLY-MISSED tiers that lobe would satisfy (a fact, not a verdict)
if ~m.ph_un && ~isnan(r.alt) && ~isempty(m.need) && sign(r.alt) == sign(m.cert) && abs(r.alt) > NEGL
    if any(m.need == '1'), r.gain = [r.gain '1']; end
    if any(m.need == '2') && abs(r.altq - m.cq) <= DQ, r.gain = [r.gain '2']; end
    if any(m.need == '3') && abs(log(abs(r.alt)/abs(m.cert))) <= LX, r.gain = [r.gain '3']; end
end
r.cross = r.fragile && (any(r.gain == '1') || any(r.gain == '2'));
% ⭑⭑⭑ T1b — THE SIGN AT PRODUCTION'S OWN PEAK QUARTER (register §1.-167, a principal decision
% delegated and taken). The scored tier 1 asks "does AUSPAC's max|.| carry the certified sign",
% which is DISCONTINUOUS on a biphasic path: an epsilon move flips which lobe is reported and the
% table says SIGN MISS for a response that did not invert. T1b asks the continuous question
% instead — AT THE QUARTER PRODUCTION PEAKS, does AUSPAC have production's sign? — and it is
% used ONLY to LABEL a tier-1 miss, never to score one:
%     INVERTED    T1b also misses. AUSPAC genuinely responds the other way. A real sign defect.
%     LOBE-ORDER  T1b passes. AUSPAC carries production's sign where production peaks, and the
%                 max|.| statistic reports the other lobe. A magnitude/shape defect wearing a
%                 sign defect's label — which is what misdirected the driver's whole STEP 3.
% ⚠ NOT A SOFTENING. T1b is STRICTER than tier 1 in the other direction (a twin peaking with the
% right sign in the wrong place can still miss production's sign at production's quarter), and it
% is reported for EVERY leg so both directions are visible. It changes NO count, tier, verdict,
% token or row of equivalence_legs.csv. Whether tier 1 should BECOME T1b is a metric change and is
% NOT taken: the trigger to revisit is stated in §1.-167 — when the residual DEFECTs are all
% LOBE-ORDER, the label is doing the scoring anyway and the change becomes free.
% ⭐⭐⭐ THE SIGN TEST INHERITS THIS FUNCTION'S OWN NEGLIGIBILITY FLOOR (row KE1, 2026-09-08,
% register §1.-377). Until now `r.t1b` was a RAW SIGN COMPARISON whose only guard was EXACTLY zero:
% +1e-9 passed, -1e-9 was a clause-3 kill. Meanwhile this same file sets NEGL = 1e-2 at :44 and
% computes `m.negl = abs(cref) < NEGL` at :180 -- the certified peak is so small that PRODUCTION
% SAYS NOTHING HAPPENS -- and the VERDICT already honours it (those legs carry no tier-1 flag).
% ⛔ SO ONE FUNCTION WAS APPLYING THE FLOOR TO ITS VERDICT AND WITHHOLDING IT FROM THE FIELD THE
% KILL CLAUSE READS. Measured: ten legs, certified peaks 3.7e-04 .. 6.6e-03, four of them sitting
% at t1b_sign_ok = 1 with NO label, so a flip hit clause 3's CATCH-ALL kill -- a whole stage
% reverted on a leg where production's own response is 0.0004.
% ⛔ CERT SIDE ONLY, AND THAT IS THE POINT: `m.negl` reads the CERTIFIED path, which no AUSPAC change
% can move, so there is NO LOOPHOLE. A AUSPAC-side floor would create one -- drive a leg to zero and
% it can never be killed -- and is deliberately NOT built here (filed as a ruling question).
if ~m.ph_un && ~isnan(m.cert) && m.cert ~= 0 && m.cq >= 1 && m.cq <= numel(x) && ~m.negl
    r.t1b_val = x(m.cq);
    r.t1b     = (r.t1b_val ~= 0) && (sign(r.t1b_val) == sign(m.cert));
    r.t1b_ok  = true;
elseif m.negl
    % The leg LEAVES the sign-scored set. The label is set here, OUTSIDE the tier-1 guard below,
    % because a negligible leg by construction does NOT miss tier 1 -- so `T1b-NA` is unreachable
    % for it and the label would stay empty, which is precisely the state that hits clause 3's
    % catch-all. clause3_scan.py recognises T1b-NEGL explicitly.
    r.t1b_val = x(min(max(m.cq,1),numel(x)));
    r.t1b     = false;
    r.t1b_ok  = false;
    r.t1lab   = 'T1b-NEGL';
end
% ⚠ T1b-NEGL MUST SURVIVE THIS GUARD (row KE1, found by its own prediction K1 missing 4 of 10).
% Four negligible legs DO miss tier 1 (tiers_missed = 13), so this block fired and overwrote
% T1b-NEGL with T1b-NA -- benign today, because those legs sit at 0 and a kill needs 1 -> 0, but a
% LIVE HAZARD one step removed: a 0 -> 1 improvement followed by a 1 -> 0 would carry T1b-NA into
% clause 3's CATCH-ALL and kill spuriously. The negligibility label is the more specific fact and
% wins.
if ~isempty(m.need) && any(m.need == '1') && ~strcmp(r.t1lab, 'T1b-NEGL')
    if ~r.t1b_ok,    r.t1lab = 'T1b-NA';
    elseif r.t1b,    r.t1lab = 'LOBE-ORDER';
    else,            r.t1lab = 'INVERTED';
    end
end
f = {};
if r.bi,          f{end+1} = 'biphasic';        end
if r.fragile,     f{end+1} = 'FRAGILE';         end
if r.certfragile, f{end+1} = 'cert-fragile';    end
if r.cross,       f{end+1} = '⭑ CROSS-CANDIDATE'; end
if ~isempty(r.t1lab), f{end+1} = ['T1:' r.t1lab]; end
if m.ph_un,       f{end+1} = 'LEVEL-AT-HORIZON'; end
r.flag = strjoin(f, ' ');
end
function v = band_verdict(x, lo, hi)
% ladder row 0.2: INSIDE if lo <= x <= hi with an open side where the file says NA; NA if x is not finite.
if ~isfinite(x), v = 'NA'; return, end
okl = isnan(lo) || x >= lo; okh = isnan(hi) || x <= hi;
if okl && okh, v = 'INSIDE'; else, v = 'OUTSIDE'; end
end
function s = kelab(r, KNIFE)
% kelab -- ladder row 0.7 (INSTRUMENT, CONFINED): the KNIFE-EDGE label. Same measurement as the
% §3.1 annex's lobe_row/FRAGILE class (r.bi, r.ratio), read at the stricter KNIFE = 0.95 threshold
% (the §1.-299-refined clause 3(b) number). Computes NOTHING NEW: `r` is lobe_row's own struct,
% already built once per leg (E3/E4 of apply_0_7.py). PRINTS ONLY -- changes no verdict, tier,
% count or CSV row (P51 unchanged). ·LAH marks a permanent shock's level-at-horizon read (P40 C2).
if ~(r.bi && isfinite(r.ratio) && r.ratio >= KNIFE)
    s = '';
else
    s = sprintf('  | r %.3f KNIFE-EDGE%s', r.ratio, ternary(r.ph_un, '·LAH', ''));
end
end
