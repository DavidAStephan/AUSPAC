% dh2_belief_conventions -- DH2a: conditional scenarios under two belief conventions (R132), R0, the live rebase baseline.
%   N (naive):      invert the live residual only (fc1's convention).
%   P (partnered):  invert the live residual with its belief_partner tied 1:1 INSIDE the loop (the certified arms' convention).
% C-EQ (a WALL of this instrument): a partnered one-quarter +0.25 %/q path on AU_I_GAP must equal the directly fired arm
%   (res_AU_I_GAP and res_bs_i_gap +0.25 in Q1 -- shock_defs.m's eps_i) to 1e-9 on every printed variable, in the same run.
%   Disclosure beside it: the arm's GDP/u/CPI peaks against the live class_table_report.txt R0 column (a different run, 4 dp).
% Run from the repo root. Writes evidence/dh2/belief_conventions.txt.
repo = pwd; root = fullfile(repo, 'auspac');
addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'); dynare_config; set(0, 'DefaultFigureVisible', 'off');
addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'model'));
out = fullfile(repo, 'research', 'model_build/programmes/dd_form_deployment_hardening_2026-09-28', 'evidence', 'dh2', 'belief_conventions.txt');
ctab = fileread(fullfile(root, 'probes', 'class_table_report.txt'));
cd(fullfile(root, 'model')); global M_ options_ oo_ %#ok<GVMIS>
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
fid = fopen(out, 'w'); c1 = onCleanup(@() fclose(fid)); rep = @(varargin) fprintf(fid, varargin{:});
rep('dh2_belief_conventions | %s | model %s\n', char(datetime('now','Format','yyyy-MM-dd HH:mm:ss')), strtrim(evalc('system(''git hash-object consumption_joint.mod'');')));
H = 60; Q = [1 2 4 8 12 20 40];
[init, innov0, exon, last, desc] = auspac_baseline(H); s0 = simul_backward_model(init, H, innov0); rs = (last+1):(last+H);
rep('baseline: res_carry %s, trend %d, H %d\n', desc.res_carry, desc.trend, H);
sim = @(X) simul_backward_model(init, H, dseries(X, last+1, exon));
V = {'AU_YER','AU_PI_AU','AU_I_AU','AU_U_GAP','AU_S_GAP','AU_BS_I_GAP','AU_BS_PI_GAP','AU_BS_U_GAP'};
dev = @(s) [100*(log(s.AU_YER(rs).data) - log(s0.AU_YER(rs).data)), ...
            movsum(s.AU_PI_AU(rs).data - s0.AU_PI_AU(rs).data, [3 0]), ...
            4*(s.AU_I_AU(rs).data - s0.AU_I_AU(rs).data), s.AU_U_GAP(rs).data - s0.AU_U_GAP(rs).data, ...
            s.AU_S_GAP(rs).data - s0.AU_S_GAP(rs).data, s.AU_BS_I_GAP(rs).data - s0.AU_BS_I_GAP(rs).data, ...
            s.AU_BS_PI_GAP(rs).data - s0.AU_BS_PI_GAP(rs).data, s.AU_BS_U_GAP(rs).data - s0.AU_BS_U_GAP(rs).data];
lab = {'GDP % dev','CPI y/y pp','policy rate pp ann','u-gap pp','S_GAP (FX, %)','belief i_gap','belief pi_gap','belief u_gap'};
P = struct('name', {'(i) policy rate +100bp ann, 1 q', '(ii) policy rate +100bp ann, 4 q', '(iii) FX 10% appreciation, 1 q', ...
                    '(iv) commodity price +10%, 8 q', '(v) world demand +1%, 8 q'}, ...
           'var',   {'AU_I_GAP', 'AU_I_GAP', 'AU_S_GAP', 'AU_PCOM_L', 'AU_WDR_L'}, ...
           'instr', {'res_AU_I_GAP', 'res_AU_I_GAP', 'res_AU_S_GAP', 'res_AU_PCOM', 'AU_WDR_L'}, ...
           'd',     {0.25, 0.25, -10, 0.10, 0.01}, 'nc', {1, 4, 1, 8, 8}, 'exo', {false, false, false, false, true});
ok = true; R = struct();
for k = 1:numel(P)
    p = P(k); jl = find(strcmp(exon, p.instr)); prt = belief_partner(p.instr); jp = [];
    if ~isempty(prt), jp = find(strcmp(exon, prt{1})); end
    rep('\n==== %s  (instrument %s; partner %s)\n', p.name, p.instr, ifelse_(isempty(jp), 'none', strjoin(prt, ',')));
    for conv = {'N', 'P'}
        X = innov0.data; X0 = X; usep = strcmp(conv{1}, 'P') && ~isempty(jp);
        if p.exo
            X(1:p.nc, jl) = X(1:p.nc, jl) + p.d; s1 = sim(X); hit = 0; its = 0;
        else
            target = s0.(p.var)(rs).data; target(1:p.nc) = target(1:p.nc) + p.d; its = 0;
            for q = 1:p.nc
                for it = 1:30
                    s = sim(X); e = target(q) - s.(p.var)(rs(q)).data; its = its + 1;
                    if abs(e) < 1e-12, break, end
                    X(q, jl) = X(q, jl) + e; if usep, X(q, jp) = X(q, jp) + e; end
                end
            end
            s1 = sim(X); hit = max(abs(s1.(p.var)(rs(1:p.nc)).data - target(1:p.nc)));
        end
        dX = X - X0; moved = find(any(dX ~= 0, 1)); allowed = [jl jp(usep)];
        S2 = hit < 1e-10; S3 = isempty(setdiff(moved, allowed)) && all(all(dX(p.nc+1:end, :) == 0));
        Dv = dev(s1); R.(sprintf('p%d%s', k, conv{1})) = Dv; ok = ok && S2 && S3 && all(isfinite(Dv(:)));
        rep('  -- convention %s: path hit max miss %.2e (S2 %d); only %s moved inside the window (S3 %d); %d solves\n', conv{1}, hit, S2, ...
            strjoin(exon(allowed), '+'), S3, its);
        rep('     %-20s%s   | peak (argmax|.| Q1-40)\n', 'quarter', sprintf('%9s', strcat('Q', string(Q))));
        for v = 1:numel(lab)
            [~, im] = max(abs(Dv(1:40, v))); rep('     %-20s%s   | %+8.4f @Q%d\n', lab{v}, sprintf('%+9.4f', Dv(Q, v)), Dv(im, v), im);
        end
        rep('     innovations Q1..Q%d on %s: %s\n', p.nc, p.instr, mat2str(dX(1:p.nc, jl)', 5));
    end
end
% ---- C-EQ: the directly fired eps_i arm (shock_defs: res_AU_I_GAP + belief_partner, 0.25 in Q1)
jl = find(strcmp(exon, 'res_AU_I_GAP')); jp = find(strcmp(exon, belief_partner('res_AU_I_GAP')));
X = innov0.data; X(1, [jl jp]) = X(1, [jl jp]) + 0.25; A = dev(sim(X));
X = innov0.data; X(1, jl) = X(1, jl) + 0.25; An = dev(sim(X));
ceq = max(abs(A(:) - R.p1P(:))); ceqn = max(abs(An(:) - R.p1N(:)));
rep('\n==== C-EQ (wall): partnered path (i) vs the directly fired eps_i arm: max |diff| %.3e over %d cells : %d\n', ceq, numel(A), ceq < 1e-9);
rep('     control: naive path (i) vs the live-only fire: max |diff| %.3e : %d\n', ceqn, ceqn < 1e-9);
ok = ok && ceq < 1e-9 && ceqn < 1e-9;
% ---- disclosure: the arm's peaks vs the live class table (a different run; 4 dp; its baseline stamp printed)
stamp = regexp(ctab, 'run stamp: ([^\n]+)', 'tokens', 'once');
rep('\n==== DISCLOSURE: the arm vs class_table_report.txt eps_i R0 (class table run %s)\n', stamp{1});
blk = regexp(ctab, '-- eps_i \(.*?(?=\n-- eps_)', 'match', 'once');
for c = {{'gdp_pct', 1, 1}, {'unemployment_rate_pp', 4, 1}, {'cpi_inflation_yy_pp', 2, 1}}
    t = regexp(blk, ['\n\s+' c{1}{1} '\s+\S+\s+([-+]\d+\.\d+) @Q(\d+)'], 'tokens', 'once');
    [~, im] = max(abs(A(1:160 - 100, c{1}{2})));
    rep('     %-22s class table %s @Q%s | this run %+8.4f @Q%d | diff %+.4f\n', c{1}{1}, t{1}, t{2}, A(im, c{1}{2}), im, A(im, c{1}{2}) - str2double(t{1}));
end
rep('\nDH2 BELIEF CONVENTIONS: %s\n', ifelse_(ok, 'ALL WALLS PASS', 'A WALL FAILED'));
fprintf('dh2 -> %s\n', out);
function v = ifelse_(c, a, b), if c, v = a; else, v = b; end, end
