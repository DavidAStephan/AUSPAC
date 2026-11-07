function s = ydom_launch_shares(L)
% ydom_launch_shares -- ROW NL4-E3 (R101(d)/R114): AU_YHAT_DOM's weights, read at LAUNCH-QUARTER
% REAL expenditure shares D_j(k)/AU_YER(k), replacing production's fixed sample shares
% (supply.mod's au_w_*, which stay READ elsewhere -- AU_Q_DIV_L at the FULL weight, the three
% division tilts -- and are UNCHANGED by this row). ONE definition, called by data/build_dbase.m
% (which builds the AU_YHAT_DOM/AU_YHAT_NM HISTORY on these shares) and by blocks/supply.m (which
% sets the compiled au_ldsh_* parameters and runs CONTROL C-E3 against them). Lives in AUSPAC
% ROOT, not blocks/ -- on the pilot path (the NL5-D1 lesson: run_pilot.m:99 addpath(root) precedes
% :111 addpath(fullfile(root,'blocks'))), so both callers reach it.
%
% L: a struct with numeric COLUMN fields HH_COR, IB, IH, G, IG, X, M, IB_M, YER (ROW IS3, register §1.-1139: both callers pass X = AU_X_NR, the
% non-resource non-farm exports AU_YHAT_DOM reads, so s.x = au_ldsh_x is that slice's share) -- the nine dbase
% histories research/model_build/programmes/nonlinear_scope_2026-09-26/nl4_e3_t0.m's own T0 probe reads and prints (its
% LAUNCH SHARES line is this function's own convention, inlined there since T0 makes NO model
% change; verified to reproduce that line's 6 d.p. values before this file was written).
%
% Launch index: the LAST quarter every one of the nine is finite. Asserted to equal
% find(isfinite(L.IB_M),1,'last') -- the auspac_baseline launch convention (register 1.-628):
% AU_IB_M (mining capex) is the shortest-history series of the nine, so if the two disagree the
% "last-9-finite" quarter is not the launch quarter the rest of the pilot uses.
fields9 = {'HH_COR', 'IB', 'IH', 'G', 'IG', 'X', 'M', 'IB_M', 'YER'};
mask = true(size(L.YER));
for f9 = fields9
    assert(isfield(L, f9{1}), 'ydom_launch_shares: L is missing field %s', f9{1});
    mask = mask & isfinite(L.(f9{1}));
end
kAll = find(mask, 1, 'last');
kIBM = find(isfinite(L.IB_M), 1, 'last');
assert(kAll == kIBM, ['ydom_launch_shares: launch index (all-9-finite, %d) does not equal ' ...
    'find(isfinite(IB_M),1,''last'') (%d) -- STOP, the launch quarter has moved off the auspac_baseline convention'], ...
    kAll, kIBM);
k = kAll;
YERk = L.YER(k);
s = struct();
s.c   = L.HH_COR(k) / YERk;
s.ibt = L.IB(k)     / YERk;
s.ih  = L.IH(k)     / YERk;
s.gc  = L.G(k)      / YERk;
s.gi  = L.IG(k)     / YERk;
s.x   = L.X(k)      / YERk;
s.m   = L.M(k)      / YERk;
s.ibm = L.IB_M(k)   / YERk;
fn = fieldnames(s);
for fi = 1:numel(fn)
    v = s.(fn{fi});
    assert(v > 0 && v < 1, 'ydom_launch_shares: share %s = %.6f not in (0,1) -- STOP', fn{fi}, v);
end
s.k = k;
end
