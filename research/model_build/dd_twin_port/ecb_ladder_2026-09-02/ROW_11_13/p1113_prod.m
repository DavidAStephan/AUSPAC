% p1113_prod -- ROW 11.13 (register §1.-417), PRODUCTION SIDE. MEASUREMENT ONLY; dynare/ read-only
% (compiling REGIME=0 writes only its own gitignored build artefacts -- the production default).
% The m4_prod_sgap_legs_probe.m state-space idiom (T=-(J0\Jm1), R=-(J0\Jexo) from au_pac.dynamic_g1 at
% SS, valid because REGIME=0 is backward), on eps_i and eps_s, normalised exactly as make_shock_csvs.m
% (i_au Q1 = 0.25; 100*s_gap+s_bar Q1 = -10). The counterfactual alpha_s_rlong = 0 re-evaluates g1 with
% that one parameter changed (the leg is SS-neutral, so ss is unchanged -- asserted by the leg's form).
% Production UNITS: s_gap FRACTION, everything in the bracket PERCENT/q. The x100 bridge to the auspac's
% PERCENT AU_S_GAP is applied VISIBLY where printed.
%   matlab -batch "run('<repo>/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13/p1113_prod.m')"
here = fileparts(mfilename('fullpath'));
repo = fileparts(fileparts(fileparts(fileparts(fileparts(here)))));
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd(fullfile(repo, 'dynare'));
run(fullfile(repo, 'dynare', 'startup.m'));
global M_ oo_ options_ %#ok<GVMIS>
dynare au_pac.mod -DREGIME=0 nograph nolog noclearall fast
assert_ss_resid(M_, oo_, 'tol', 1e-6, 'label', 'p1113_prod(R0)');
here = '/Users/davidstephan/Documents/AUSPAC/research/model_build/dd_twin_port/ecb_ladder_2026-09-02/ROW_11_13';   % dynare clears the workspace
fid = fopen(fullfile(here, 'p1113_prod_report.txt'), 'w');
rep = @(varargin) fprintf(fid, varargin{:});
rep('ROW 11.13 PRODUCTION PROBE, REGIME=0, run stamp %s\n', char(datetime('now')));
modTxt = fileread('au_pac.mod');
rep('flags read from source: PVMODE_iuip==0 %d, COMFX==0 %d\n\n', ...
    ~isempty(regexp(modTxt, '@#define PVMODE_iuip\s*=\s*0', 'once')), ~isempty(regexp(modTxt, '@#define COMFX\s*=\s*0', 'once')));
n = M_.endo_nbr; ne = M_.exo_nbr; ss = oo_.dr.ys;
pn = cellstr(M_.param_names); ip = @(nm) find(strcmp(pn, nm), 1);
rowf = @(v) find(strcmp(M_.endo_names, v), 1); colf = @(s) find(strcmp(M_.exo_names, s), 1);
par0 = M_.params;
rho = par0(ip('rho_s')); a_uip = par0(ip('alpha_s_uip')); a_pi = par0(ip('alpha_s_pi'));
b_tot = par0(ip('beta_s_tot')); a_rl = par0(ip('alpha_s_rlong')); a_nfa = par0(ip('alpha_s_nfa'));
rep('rho_s %.6f alpha_s_uip %.6f alpha_s_pi %.6f beta_s_tot %.6f alpha_s_rlong %.6f alpha_s_nfa %.6f (M_.params)\n\n', ...
    rho, a_uip, a_pi, b_tot, a_rl, a_nfa);
need = {'s_gap','s_bar','pv_i_uip','pv_i','pi_au_gap','pi_us_gap','pcom_gap','i_10y_eh','cp_gap','pi_c', ...
        'ibar_us','ustp_gap','pi_us','nfa_gdp','nfa_bar','i_au','tp'};
H = 200; lagd = @(x) [0; x(1:end-1)];
for shk = {'eps_i', 'eps_s'}
    ix = colf(shk{1}); assert(~isempty(ix), '%s not an exogenous', shk{1});
    res = struct();
    for v = [a_rl, 0]
        M_.params = par0; M_.params(ip('alpha_s_rlong')) = v;
        g1 = full(au_pac.dynamic_g1(repmat(ss, 3, 1), zeros(1, ne), M_.params, ss, ...
                  M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
        Jm1 = g1(:, 1:n); J0 = g1(:, n+1:2*n); Jexo = g1(:, 3*n+1:3*n+ne);
        T_ = -(J0 \ Jm1); R_ = -(J0 \ Jexo);
        X = zeros(n, H); X(:,1) = R_(:, ix); for h = 2:H, X(:,h) = T_ * X(:,h-1); end
        Pv = struct(); for k = 1:numel(need), Pv.(need{k}) = X(rowf(need{k}), :)'; end
        if strcmp(shk{1}, 'eps_i'), base = Pv.i_au(1); tgt = 0.25; else, base = 100*Pv.s_gap(1) + Pv.s_bar(1); tgt = -10; end
        if v == a_rl, sc = tgt / base; end        % normalise ONCE at the ported value, reuse (same impulse)
        fnn = fieldnames(Pv); for k = 1:numel(fnn), Pv.(fnn{k}) = sc * Pv.(fnn{k}); end
        RER = 100*Pv.s_gap + Pv.s_bar;                       % PERCENT, the certified column
        f.uip   = -a_uip * Pv.pv_i_uip;
        f.pi    =  a_pi  * (Pv.pi_au_gap - Pv.pi_us_gap);
        f.tot   = -b_tot * Pv.pcom_gap;
        f.r_10y = -v * lagd(Pv.i_10y_eh - Pv.cp_gap);          % = pv_i + tp + eps_10y deviations
        f.r_pic = +v * lagd(Pv.pi_c);
        f.r_us  = +v * (lagd(Pv.ibar_us) + lagd(Pv.ustp_gap) - lagd(Pv.pi_us));
        f.nfa   = -(1 - rho) * a_nfa * lagd(Pv.nfa_gdp - Pv.nfa_bar);
        fn = fieldnames(f); flows = zeros(H,1); for k = 1:numel(fn), flows = flows + f.(fn{k}); end
        shockflow = Pv.s_gap - rho*lagd(Pv.s_gap) - flows;
        cum = struct(); cs = zeros(H,1);
        for k = 1:numel(fn)
            c = zeros(H,1); x = f.(fn{k}); c(1) = x(1); for q = 2:H, c(q) = rho*c(q-1) + x(q); end; cum.(fn{k}) = c;
        end
        cs(1) = shockflow(1); for q = 2:H, cs(q) = rho*cs(q-1) + shockflow(q); end
        tc = cs; for k = 1:numel(fn), tc = tc + cum.(fn{k}); end
        if strcmp(shk{1}, 'eps_i'), [tr, tq] = min(RER(1:60)); else, tq = 8; tr = RER(8); end
        rep('=== %s alpha_s_rlong = %.4f : scale %.6g, base %.6f ; RER %s %+.6f @Q%d ; identity max|cum-s_gap| %.2e ; shockflow Q2..H max %.2e\n', ...
            shk{1}, v, sc, sc*base, ternary(strcmp(shk{1},'eps_i'),'trough','@Q8'), tr, tq, max(abs(tc - Pv.s_gap)), max(abs(shockflow(2:end))));
        rep('   RER path Q1/Q2/Q4/Q6/Q8/Q12/Q16/Q20 = %+.4f %+.4f %+.4f %+.4f %+.4f %+.4f %+.4f %+.4f\n', RER([1 2 4 6 8 12 16 20]));
        rep('   cumulated legs @Q%d x100 (PERCENT, auspac units; %% of s_gap):\n', tq);
        for k = 1:numel(fn), rep('     %-6s %+.6f (%+6.1f %%)\n', fn{k}, 100*cum.(fn{k})(tq), 100*cum.(fn{k})(tq)/Pv.s_gap(tq)); end
        rep('     %-6s %+.6f (%+6.1f %%)\n', 'shock', 100*cs(tq), 100*cs(tq)/Pv.s_gap(tq));
        rl = cum.r_10y + cum.r_pic + cum.r_us;
        if v ~= 0
            rep('   rlong leg @Q%d x100 %+.6f, of which (i_10y_eh-cp_gap) %+.1f %% | -(pi_c) %+.1f %% | US %+.1f %%\n', tq, 100*rl(tq), ...
                100*cum.r_10y(tq)/rl(tq), 100*cum.r_pic(tq)/rl(tq), 100*cum.r_us(tq)/rl(tq));
        end
        rep('   pi_c Q1/Q2/Q4/Q8/Q12 = %+.5f %+.5f %+.5f %+.5f %+.5f ; pv_i Q1/Q4/Q8 = %+.5f %+.5f %+.5f\n', Pv.pi_c([1 2 4 8 12]), Pv.pv_i([1 4 8]));
        rep('   Q3 pass-through sum(pi_c Q1..8)/mean(RER Q1..8) = %+.5f\n', sum(Pv.pi_c(1:8))/mean(RER(1:8)));
        rep('   eigen: spectral radius of T = %.8f\n\n', max(abs(eig(T_))));
        res.(sprintf('v%d', v > 0)) = RER;
    end
    if strcmp(shk{1}, 'eps_i')
        rep('  Q2 AMPLIFICATION trough(ported)/trough(zeroed) = %.4f\n\n', min(res.v1(1:60)) / min(res.v0(1:60)));
    else
        rep('  Q2 PERSISTENCE sum RER Q2..Q20 ported/zeroed = %.4f\n\n', sum(res.v1(2:20)) / sum(res.v0(2:20)));
    end
end
M_.params = par0;
fclose(fid);
fprintf('p1113_prod: DONE\n');
function s = ternary(c, a, b), if c, s = a; else, s = b; end, end
