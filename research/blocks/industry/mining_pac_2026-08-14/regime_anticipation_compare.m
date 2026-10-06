% regime_anticipation_compare.m -- what does the backward-VAR approximation cost?
%   matlab -batch "addpath('research/blocks/industry/mining_pac_2026-08-14'); regime_anticipation_compare"
% Reads regime0_irf.mat / regime1_irf.mat written by regime_anticipation_run.

HERE = fileparts(mfilename('fullpath'));
R0 = load(fullfile(HERE,'regime0_irf.mat'));
R1 = load(fullfile(HERE,'regime1_irf.mat'));

OUT = fullfile(HERE,'regime_anticipation.txt');
fid = fopen(OUT,'w');
say = @(L) fprintf([repmat('%s',1,1)], L) + 0*fprintf(fid,'%s',L);

say(sprintf(['ANTICIPATION: REGIME=0 (backward belief VAR, frozen h-vector)  vs  REGIME=1 (full MCE)\n' ...
  'What the backward-VAR approximation costs, under PERMANENT shocks. Unit impulses.\n' ...
  'REGIME=0 endo=%d ; REGIME=1 endo=%d (MCE drops the belief-VAR b_* block).\n\n'], ...
  R0.endo_nbr, R1.endo_nbr));

shk = R0.shocks;
for s = 1:numel(shk)
    nm = shk{s};
    if ~isfield(R0,nm) || ~isfield(R1,nm), continue, end
    a = R0.(nm); b = R1.(nm);
    say(sprintf('================ %s ================\n', nm));

    % --- consumption block ---
    say(sprintf('%-26s %14s %14s %12s\n','CONSUMPTION','REGIME=0','REGIME=1','diff'));
    rows = {'c_hat','ln_c_level','pac_expectation_pac_c','pv_yh','yh_ratio_hat'};
    for r = 1:numel(rows)
        v0 = a.(rows{r}); v1 = b.(rows{r});
        say(sprintf('  %-24s %14.6f %14.6f %12.6f\n', [rows{r} ' @Q399'], v0(399), v1(399), v1(399)-v0(399)));
    end
    % long-run EC ratio
    if abs(a.c_hat(399))>1e-10 && abs(b.c_hat(399))>1e-10
        say(sprintf('  %-24s %14.4f %14.4f\n','ln_c_level/c_hat @Q399', ...
            a.ln_c_level(399)/a.c_hat(399), b.ln_c_level(399)/b.c_hat(399)));
    end
    % --- speed of adjustment: quarters to x% of own long run ---
    for frac = [0.5 0.9]
        q0 = firstcross(a.ln_c_level, frac); q1 = firstcross(b.ln_c_level, frac);
        say(sprintf('  qtrs to %2.0f%% of own LR   %14s %14s\n', frac*100, qs(q0), qs(q1)));
    end
    % --- peak gap between the two consumption paths ---
    d = b.ln_c_level - a.ln_c_level; [~,ip] = max(abs(d));
    say(sprintf('  max |path gap| in ln_c_level   %.6f @Q%d   (%.1f%% of REGIME=0 long run)\n', ...
        d(ip), ip, 100*d(ip)/max(abs(a.ln_c_level(399)),eps)));

    % --- mining, for contrast ---
    say(sprintf('%-26s %14s %14s %12s\n','MINING (contrast)','REGIME=0','REGIME=1','diff'));
    for r = {'ib_m_hat','ln_ib_m_cyc','pac_expectation_pac_ib_m'}
        v0 = a.(r{1}); v1 = b.(r{1});
        say(sprintf('  %-24s %14.6f %14.6f %12.6f\n', [r{1} ' @Q399'], v0(399), v1(399), v1(399)-v0(399)));
    end
    if abs(a.ib_m_hat(399))>1e-10 && abs(b.ib_m_hat(399))>1e-10
        say(sprintf('  %-24s %14.4f %14.4f\n','ln_ib_m_cyc/ib_m_hat @Q399', ...
            a.ln_ib_m_cyc(399)/a.ib_m_hat(399), b.ln_ib_m_cyc(399)/b.ib_m_hat(399)));
    end
    say(sprintf('\n'));
end
fclose(fid);
fprintf('written: %s\n', OUT);

function q = firstcross(x, frac)
    lr = x(399);
    if abs(lr) < 1e-10, q = NaN; return, end
    idx = find(abs(x) >= abs(frac*lr) & sign(x)==sign(lr), 1, 'first');
    if isempty(idx), q = NaN; else, q = idx; end
end
function s = qs(q)
    if isnan(q), s = 'n/a'; else, s = sprintf('Q%d', q); end
end
