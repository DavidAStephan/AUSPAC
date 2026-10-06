function C = shock_cert_derived(C)
% shock_cert_derived — DERIVED certified columns, in ONE place (ladder row 0.1, 2026-09-02;
% research/model_build/dd_twin_port/ecb_ladder_2026-09-02/PREREG_0_1_SHOCK_LEGS.md).
%
% The certified CSVs (research/comparators/standard_shocks_2026-08-19/csv, make_shock_csvs.m) carry the
% QUARTERLY CPI-inflation deviation `cpi_inflation_qtr_pp` (production's pi_au, %/q). The RBA's
% own comparator band (-0.10..-0.25 pp per +100 bp) and MARTIN quote YEAR-ENDED inflation, so a
% year-ended leg is needed to read either off the twin. For a log-difference rate the year-ended
% deviation is EXACTLY the 4-quarter sum of the quarterly deviations, and the SAME transform is
% applied on the twin side (shock_legs.m, row 'cpi_inflation_yy_pp'), so the two sides remain the
% same object. Units: pp, NOT annualised x4 -- a sum of four quarterly rates IS the year-ended rate.
%
% ⚠ This is a DERIVATION of a certified column, not a new certificate: nothing here re-runs
% production and nothing here can disagree with the CSV -- if the CSV moves, this moves with it.
if ~ismember('cpi_inflation_qtr_pp', C.Properties.VariableNames)
    error('shock_cert_derived: the certified table has no cpi_inflation_qtr_pp column');
end
C.cpi_inflation_yy_pp = yy4(C.cpi_inflation_qtr_pp);
% CONTROL L01-C1 (can be seen to fail): a constant quarterly deviation c must give [c 2c 3c 4c 4c ...].
c = 0.37; t = yy4(c*ones(9,1)); e = c*[1 2 3 4 4 4 4 4 4]';
assert(max(abs(t - e)) < 1e-12, 'shock_cert_derived: CONTROL L01-C1 FAILED -- the 4-quarter window is mis-aligned');
end

function y = yy4(q)
% 4-quarter trailing sum with a ZERO pre-shock history (the deviation is 0 before the impulse),
% so y(1)=q(1), y(2)=q(1)+q(2), ..., y(t)=q(t)+q(t-1)+q(t-2)+q(t-3). Builtins only.
q = q(:); n = numel(q); y = zeros(n,1);
for t = 1:n, y(t) = sum(q(max(1,t-3):t)); end
end
