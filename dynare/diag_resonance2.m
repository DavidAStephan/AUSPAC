% diag_resonance2.m — SCHUR-based resonance diagnosis for au_pac REGIME=0 (VAR-dl backward model).
%
% PUZZLE: in the LINEAR backward model y(t)=T*y(t-1)+R*eps(t), all shocks share (T,R), yet a 100bp
% monetary shock stays sane (yhat_au ~ -0.68%) while a 1pp govt shock -> +30%ish and a 10% commodity
% shock -> s_gap -100%+. WHY? Hypothesis: the blow-up is a single STATIONARY slow ("resonant") mode;
% monetary is throttled into it (belief lambda_i_belief=0.1 taming) while demand/commodity excite it hard.
%
% WHY SCHUR not eig: T is DEFECTIVE — it carries many repeated unit eigenvalues (the I(1) levels). eig()
% then returns a rank-deficient/ill-conditioned V and V\I = NaN (this killed diag_resonance.m). The REAL
% Schur form T = U*S*U' (U orthonormal, S quasi-upper-triangular) ALWAYS exists and is numerically stable.
% ordschur lets us reorder S so the strictly-STATIONARY block (|eig|<1-tol) sits in the leading rows; the
% leading columns of U then span an invariant STABLE subspace, on which we can do a clean modal analysis
% (the unit-root subspace is split off and — confirmed — carries V_yhat_au=0, so it cannot blow up the gap).
%
% METHOD
%   1. Build T,R exactly like check_bk_var.m (sparse Dynare 7.0 dynamic_g1, REGIME=0).
%   2. Real Schur + ordschur: split STABLE (|eig|<1-tol_unit) from UNIT (|eig|>=1-tol_unit).
%   3. Within the STABLE block, diagonalise the (well-conditioned) sub-pencil to get clean modes,
%      eigenvalues mu_k, half-lives, right/left vectors. Map each mode to its (T,R)-space loadings.
%   4. RESONANT MODE = the stable mode(s) with the largest |mu| that also OBSERVE yhat_au / s_gap
%      (largest |C_y * v_k| where C_y picks yhat_au). Report half-life + diag_eig_mode-style variable map.
%   5. Per shock j (economic size sz): excitation of mode k = w_k' * R(:,j) * sz  (left-vector projection,
%      = the modal coordinate's impulse). Contribution to the yhat_au / s_gap PEAK = observability *
%      excitation * mode propagation at the peak quarter. Tabulate vs the realised IRF peak.
%   6. Cross-checks: (a) reconstruct each IRF from the modal sum and confirm it matches T-propagation;
%      (b) measure the IRF tail geometric decay rate (resonant timescale) directly, independent of Schur.
%
% Run:
%   /Applications/MATLAB_R2026a.app/bin/matlab -sd /Users/davidstephan/Documents/AUSPAC/dynare \
%       -batch "diag_resonance2"

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
dynare au_pac.mod -DREGIME=0 nograph

% ---------------------------------------------------------------- build T,R (check_bk_var.m convention)
n  = M_.endo_nbr; ne = M_.exo_nbr;
ss = zeros(n,1);
if isfield(oo_,'steady_state') && numel(oo_.steady_state)==n, ss = oo_.steady_state(:); end
yy0 = repmat(ss,3,1); x0 = zeros(1,ne);
g1  = full(au_pac.dynamic_g1(yy0, x0, M_.params, ss, ...
        M_.dynamic_g1_sparse_rowval, M_.dynamic_g1_sparse_colval, M_.dynamic_g1_sparse_colptr));
Jm1  = g1(:,        1 :   n);
J0   = g1(:,    n + 1 : 2*n);
Jp1  = g1(:,  2*n + 1 : 3*n);
Jexo = g1(:,  3*n + 1 : 3*n + ne);
assert(max(abs(Jp1(:))) < 1e-10, 'REGIME=0 must be purely backward (max|Jp1|=%.2e)', max(abs(Jp1(:))));
T = -(J0 \ Jm1);
R = -(J0 \ Jexo);

iy = find(strcmp(M_.endo_names,'yhat_au'),1);
is = find(strcmp(M_.endo_names,'s_gap'),1);
Cy = zeros(1,n); Cy(iy)=1;     % observability rows
Cs = zeros(1,n); Cs(is)=1;

% shocks at ECONOMIC normalisation (gen_var_irf_charts convention): {name, size}
sh = {'eps_i',0.25; 'eps_g',1.0; 'eps_pcom',10.0; 'eps_q',1.0; 'eps_q_us',1.0; 'eps_wdr',1.0};

% ---------------------------------------------------------------- 1. realised IRFs (ground truth)
H = 600;
nm_irf = struct();
fprintf('\n================= REALISED IRFs (T-propagation, economic scale) =================\n');
fprintf('  %-9s %6s %12s %5s %12s %5s %12s\n','shock','size','yhat_au pk','@Q','s_gap pk','@Q','yhat_au end');
realpk = zeros(size(sh,1),4);   % [yhat_pk yhat_q sgap_pk sgap_q]
IRFy = cell(size(sh,1),1); IRFs = cell(size(sh,1),1);
for s=1:size(sh,1)
    j=find(strcmp(M_.exo_names,sh{s,1}),1);
    if isempty(j), fprintf('  %-9s absent\n',sh{s,1}); continue; end
    Y=zeros(n,H); Y(:,1)=R(:,j)*sh{s,2}; for t=2:H, Y(:,t)=T*Y(:,t-1); end
    y=Y(iy,:)*100; sg=Y(is,:)*100;
    [yp,yq]=max(abs(y)); [sp,sq]=max(abs(sg));
    realpk(s,:)=[y(yq) yq sg(sq) sq];
    IRFy{s}=y; IRFs{s}=sg;
    fprintf('  %-9s %6.2f %+11.3f%% %4d %+11.3f%% %4d %+11.3f%%\n', sh{s,1}, sh{s,2}, y(yq),yq, sg(sq),sq, y(end));
end

% ---------------------------------------------------------------- 2. REAL SCHUR + ordschur split
[U,S] = schur(T,'real');                 % T = U*S*U', U orthonormal
ev = ordeig(S);                          % eigenvalues in Schur order (handles 2x2 blocks)
tol_unit = 1e-6;
isunit = abs(ev) >= 1 - tol_unit;        % unit-root / explosive subspace
select_stable = ~isunit;                 % put STABLE block first
[U,S] = ordschur(U,S,select_stable);
ev = ordeig(S);
ns = sum(~ (abs(ev)>=1-tol_unit));       % size of leading stable block
% recompute the unit/stable masks in the REORDERED basis
isunit = abs(ev) >= 1-tol_unit;
ns = find(isunit,1) - 1; if isempty(ns), ns = n; end   % first unit row -> stable block = 1:ns

fprintf('\n================= SCHUR SPLIT =================\n');
fprintf('  n=%d  stable modes(|eig|<1-%.0e)=%d  unit/expl modes=%d  max|eig|=%.6f\n', ...
        n, tol_unit, ns, n-ns, max(abs(ev)));

% --- invariant subspaces ---
Us = U(:,1:ns);          % stable invariant subspace (orthonormal columns)
Ss = S(1:ns,1:ns);       % stable block (quasi-triangular, n_s x n_s)
% Confirm the unit subspace does NOT observe yhat_au (the brief's claim): project Cy onto unit subspace
Uu = U(:,ns+1:n);
obs_unit_y = norm(Cy*Uu); obs_unit_s = norm(Cs*Uu);
obs_stab_y = norm(Cy*Us); obs_stab_s = norm(Cs*Us);
fprintf('  |Cy*Uunit|=%.3e  |Cy*Ustable|=%.4f   (yhat_au lives in the STABLE subspace if 2nd>>1st)\n', obs_unit_y, obs_stab_y);
fprintf('  |Cs*Uunit|=%.3e  |Cs*Ustable|=%.4f   (s_gap  lives in the STABLE subspace if 2nd>>1st)\n', obs_unit_s, obs_stab_s);

% ---------------------------------------------------------------- 3. EXACT Schur subspace decomposition
% The 230x230 stable block has CLUSTERED eigenvalues (e.g. a near-defective pair ~0.566) so eig() of it is
% ill-conditioned (near-parallel eigenvectors -> huge spurious modal contributions). We avoid eig entirely
% and work with the EXACT real-Schur form: T = U*S*U'. Propagation in Schur coordinates z=U'y is
% z(t)=S*z(t-1)+U'R eps, EXACT and well-conditioned (S quasi-triangular, U orthonormal). The "modal"
% statements below come from ordschur, which isolates a chosen invariant subspace as a small leading block.
ev_all = ordeig(S);                       % eigenvalues per Schur diagonal entry (handles 2x2 blocks)
absmu  = abs(ev_all);
hl_all = log(0.5)./log(min(absmu, 1-eps));

% List the most persistent STABLE modes (read straight off the Schur diagonal; no eigenvectors needed)
[~,po]=sort(absmu,'descend'); po = po(absmu(po) < 1-tol_unit);   % stable only, by persistence
fprintf('\n================= TOP STATIONARY (STABLE) MODES (Schur diagonal, by persistence) =================\n');
fprintf('  %-4s %9s %20s %9s\n','rank','|mu|','mu','half-life');
for k=1:min(20,numel(po))
    m=po(k);
    fprintf('  %-4d %9.5f  %+9.5f%+9.5fi %9.1f\n', k, absmu(m), real(ev_all(m)), imag(ev_all(m)), hl_all(m));
end

% Observability of each Schur direction on yhat_au / s_gap (this IS well-conditioned: U orthonormal).
% cY(k) = Cy*U(:,k) = how much yhat_au reads Schur-coordinate k. (Schur coords are not modes, but a
% large |cY(k)| at a persistent diagonal entry flags a resonant direction.)
cY = (Cy*U).';  cS = (Cs*U).';
fprintf('\n  Most yhat_au-OBSERVABLE persistent stable Schur directions (|mu|>0.5):\n');
cand = find(absmu>0.5 & absmu<1-tol_unit);
[~,oy]=sort(abs(cY(cand)).*absmu(cand),'descend');
for k=1:min(8,numel(cand)), m=cand(oy(k)); fprintf('     |mu|=%.5f hl=%6.1fq  |Cy*U|=%.4f\n', absmu(m), hl_all(m), abs(cY(m))); end
fprintf('  Most s_gap-OBSERVABLE persistent stable Schur directions (|mu|>0.5):\n');
[~,os]=sort(abs(cS(cand)).*absmu(cand),'descend');
for k=1:min(8,numel(cand)), m=cand(os(k)); fprintf('     |mu|=%.5f hl=%6.1fq  |Cs*U|=%.4f\n', absmu(m), hl_all(m), abs(cS(m))); end

% --- Build EXACT invariant subspaces by PERSISTENCE BAND via ordschur ---
% Rather than guess one "resonant mode", split the stable spectrum into persistence bands and, for each,
% read off the EXACT invariant subspace (ordschur puts the selected modes contiguously first, dim = #selected
% regardless of the original spread). Propagate each band's subspace EXACTLY (z=Pb'y, z(t)=Sb z(t-1)+Pb'R eps)
% and measure its contribution to the yhat_au/s_gap PEAK. This cleanly separates a "slow resonant tail"
% (|mu|~0.9-1.0) from a "fast transient" (|mu|<0.7) and attributes each shock's peak to a band — no eig().
% ONE common ordered Schur basis, sorted into contiguous persistence bands. With a SINGLE basis the bands
% are a block partition of the same z=Ub'y coordinates, so y(t)=sum_b Ub(:,blk_b)*z_b(t) is EXACTLY additive
% (propagate the full z=Sb*z+Ub'r once, slice into block rows). (Independent per-band ordschur calls give
% non-orthogonal subspaces that do NOT sum to the total — avoided here.)
bands = [1.0 Inf; 0.97 1.0; 0.90 0.97; 0.80 0.90; 0.70 0.80; 0.0 0.70];   % [lo hi) on |mu|; top=unit/expl
nb = size(bands,1);
band_lbl = arrayfun(@(b) sprintf('[%.2f,%.2f)',bands(b,1),bands(b,2)), 1:nb, 'uni',0);
band_lbl{1} = 'unit[~1.0]';
bandid = zeros(n,1);
for b=1:nb
    if isinf(bands(b,2)), sel = absmu>=1-tol_unit;
    else,                 sel = (absmu>=bands(b,1)) & (absmu<bands(b,2)) & (absmu<1-tol_unit); end
    bandid(sel)=b;
end
% ordschur with an INTEGER clusters vector -> orders clusters ascending; we want band 1 (unit) first, so
% sort by -bandid is not allowed (needs logical/contiguous). Use sequential selection: highest band id last.
% Build the order by stable-sorting band ids ascending == bands in order 1..nb already (band 1 unit first).
[Uo,So] = ordschur(U,S,(nb+1)-bandid);            % cluster index decreasing in bandid => band 1 ends up first
% verify the contiguous block boundaries in the reordered basis
evo = abs(ordeig(So));
bid_o = zeros(n,1);
for b=1:nb
    if isinf(bands(b,2)), sel = evo>=1-tol_unit;
    else,                 sel = (evo>=bands(b,1)) & (evo<bands(b,2)) & (evo<1-tol_unit); end
    bid_o(sel)=b;
end
% contiguous block index ranges (band 1..nb, in order)
kbs = arrayfun(@(b) sum(bid_o==b), 1:nb)';
brange = cell(nb,1); c=0; for b=1:nb, brange{b}=(c+1):(c+kbs(b)); c=c+kbs(b); end

% The slow gap-loading resonance: from the observability table the gap-relevant slow modes sit at
% |mu|~0.78-0.93. We report the per-band split (single common basis) and the gap-band variable map.
fprintf('\n================= STABLE-SUBSPACE PERSISTENCE-BAND DIMENSIONS (single ordered basis) =================\n');
for b=1:nb, fprintf('     band %-13s : %3d modes\n', band_lbl{b}, kbs(b)); end

% Variable participation of the GAP-LOADING slow bands ([0.70,0.90)) -> which vars span the resonance that
% actually drives yhat_au/s_gap (the wide [0.70,1) subspace touches nearly every price/wage level, so it is
% un-discriminating; the gap accumulators live in the |mu|~0.77-0.89 cluster).
gapblk = [brange{4} brange{5}];                  % |mu| in [0.70,0.90)
Pgap = Uo(:,gapblk);
part = sqrt(sum(Pgap.^2,2)); part = part/max(part);
[~,vo]=sort(part,'descend');
fprintf('\n  GAP-RESONANCE variable participation (|mu| in [0.70,0.90), ||row||, normalised, top 20):\n');
for t=1:20, v=vo(t); if part(v)<1e-2, break; end; fprintf('       %-26s % .4f\n', M_.endo_names{v}, part(v)); end

% ---------------------------------------------------------------- 4. PER-BAND PEAK ATTRIBUTION (EXACT, additive)
% Propagate the FULL state once in the single ordered Schur basis z(t)=So*z(t-1)+Uo'r, then slice z into the
% contiguous band blocks. Contribution of band b to gap g at quarter q = (Cg*Uo(:,blk_b)) * z(blk_b,q).
% Because it's one common basis, the band contributions sum EXACTLY to the realised gap (validated below).
CyUo = Cy*Uo; CsUo = Cs*Uo;
fprintf('\n================= PER-BAND ATTRIBUTION of each shock''s yhat_au PEAK (EXACT, sums to total) =================\n');
fprintf('  %-9s %8s | ', 'shock','peak%'); for b=1:nb, fprintf('%12s ', band_lbl{b}); end; fprintf('%10s\n','SUM');
for s=1:size(sh,1)
    j=find(strcmp(M_.exo_names,sh{s,1}),1); if isempty(j), continue; end
    sz=sh{s,2}; r=R(:,j)*sz; yq=realpk(s,2);
    z=zeros(n,1); z=Uo'*r; for t=2:yq, z=So*z; end          % z at the peak quarter
    fprintf('  %-9s %+7.2f | ', sh{s,1}, realpk(s,1)); tot=0;
    for b=1:nb
        if kbs(b)==0, fprintf('%12s ','-'); continue; end
        cb = CyUo(brange{b})*z(brange{b})*100; tot=tot+cb;
        fprintf('%+11.3f ', cb);
    end
    fprintf('%+10.3f\n', tot);
end
fprintf('\n================= PER-BAND ATTRIBUTION of each shock''s s_gap PEAK (EXACT, sums to total) =================\n');
fprintf('  %-9s %8s | ', 'shock','peak%'); for b=1:nb, fprintf('%12s ', band_lbl{b}); end; fprintf('%10s\n','SUM');
for s=1:size(sh,1)
    j=find(strcmp(M_.exo_names,sh{s,1}),1); if isempty(j), continue; end
    sz=sh{s,2}; r=R(:,j)*sz; sq=realpk(s,4);
    z=Uo'*r; for t=2:sq, z=So*z; end
    fprintf('  %-9s %+7.2f | ', sh{s,1}, realpk(s,3)); tot=0;
    for b=1:nb
        if kbs(b)==0, fprintf('%12s ','-'); continue; end
        cb = CsUo(brange{b})*z(brange{b})*100; tot=tot+cb;
        fprintf('%+11.3f ', cb);
    end
    fprintf('%+10.3f\n', tot);
end

% ---------------------------------------------------------------- 5. RESONANT (slow |mu|>=0.70) SHARE OF PEAK
% EXACT additive version: resonant contribution = sum of the slow stable band blocks (2..5 = |mu| in [0.70,1))
% from the single ordered Schur basis -> consistent with the per-band table and cross-check A. "excit" is the
% energy the shock injects into those slow bands. shr = resonant %% of the realised peak.
slowblk = [brange{2} brange{3} brange{4} brange{5}];     % |mu| in [0.70,1.00) (excludes unit & fast)
fprintf('\n================= RESONANT-SUBSPACE (slow |mu| in [0.70,1)) SHARE OF PEAK (EXACT, additive) =================\n');
fprintf('  %-9s %9s | %-30s | %-30s\n','shock','slow-en.','-------- yhat_au --------','--------- s_gap ---------');
fprintf('  %-9s %9s | %10s %9s %5s | %10s %9s %5s\n','','(inj.)','res.contr','realpk','shr','res.contr','realpk','shr');
for s=1:size(sh,1)
    j=find(strcmp(M_.exo_names,sh{s,1}),1); if isempty(j), continue; end
    sz=sh{s,2}; r=R(:,j)*sz; z0=Uo'*r; yq=realpk(s,2); sq=realpk(s,4);
    zy=z0; for t=2:yq, zy=So*zy; end; zs=z0; for t=2:sq, zs=So*zs; end
    cYpk=CyUo(slowblk)*zy(slowblk)*100; cSpk=CsUo(slowblk)*zs(slowblk)*100;
    shY=100*cYpk/realpk(s,1); shS=100*cSpk/realpk(s,3);
    fprintf('  %-9s %9.4f | %+9.3f%% %+8.3f%% %4.0f%% | %+9.3f%% %+8.3f%% %4.0f%%\n', ...
        sh{s,1}, norm(z0(slowblk)), cYpk, realpk(s,1), shY, cSpk, realpk(s,3), shS);
end
fprintf('\n  inj. = ||impulse projected onto the slow |mu| in [0.70,1) blocks|| (energy into the slow subspace).\n');
fprintf('  shr = slow-subspace contribution as %% of realised peak.  (Low shr => the peak is a FAST transient.)\n');

% ---------------------------------------------------------------- 5b. CONTROLLABILITY: per-shock energy by band
% Direct test of the THROTTLING hypothesis: how much L2 energy does each shock's (economically-sized) impulse
% inject into each persistence band's invariant subspace? ||Pb'*R(:,j)*sz||. Monetary should inject little
% into the slow gap-loading bands (belief lambda_i_belief=0.1 taming) relative to demand/commodity shocks.
fprintf('\n================= CONTROLLABILITY: energy each shock injects per persistence band =================\n');
fprintf('  %-9s %10s | ', 'shock','tot impulse'); for b=1:nb, fprintf('%11s ', band_lbl{b}); end; fprintf('\n');
for s=1:size(sh,1)
    j=find(strcmp(M_.exo_names,sh{s,1}),1); if isempty(j), continue; end
    sz=sh{s,2}; r=R(:,j)*sz; z0=Uo'*r;            % impulse in the single ordered Schur basis
    fprintf('  %-9s %10.4f | ', sh{s,1}, norm(r));
    for b=1:nb
        if kbs(b)==0, fprintf('%11s ','-'); continue; end
        fprintf('%11.4f ', norm(z0(brange{b})));   % energy landing in band b's block
    end
    fprintf('\n');
end
fprintf('  (||Uo(:,blk_b)''*R(:,j)*size|| = the shock''s impulse energy that lands in band b''s subspace.)\n');

% ---------------------------------------------------------------- 6. CROSS-CHECK A: subspace split is EXACT
% Reconstruct the FULL yhat_au IRF as slow-resonant(|mu| in [0.70,1)) + remainder(fast+unit) from the SINGLE
% ordered Schur basis Uo/So; residual vs T-propagation must be ~0 (machine precision). Same basis as the
% per-band table, so yres here == sum of the slow bands there.
fprintf('\n================= CROSS-CHECK A: resonant + remainder == T-propagation (EXACT) =================\n');
for s=1:size(sh,1)
    j=find(strcmp(M_.exo_names,sh{s,1}),1); if isempty(j), continue; end
    sz=sh{s,2}; r=R(:,j)*sz;
    z = zeros(n,H); z(:,1)=Uo'*r; for t=2:H, z(:,t)=So*z(:,t-1); end
    Yz = Uo*z;                                   % == T-propagated Y (orthonormal transform)
    yfull = (Cy*Yz)*100;
    yres  = CyUo(slowblk)*z(slowblk,:)*100;       % slow-resonant part (|mu| in [0.70,1))
    yrem  = yfull - yres;                          % fast-stable + unit-root remainder
    yq=realpk(s,2);
    err = max(abs(yfull - IRFy{s}));
    fprintf('  %-9s peak %+8.3f%% = resonant %+8.3f%% + remainder %+8.3f%%  |reconstr.err|=%.2e\n', ...
        sh{s,1}, yfull(yq), yres(yq), yrem(yq), err);
end

% ---------------------------------------------------------------- 6. CROSS-CHECK B: IRF tail decay rate
% Independent of Schur: fit the geometric decay of |yhat_au IRF| over the tail to recover the resonant |mu|.
fprintf('\n================= CROSS-CHECK B: empirical IRF tail decay rate (resonant timescale) =================\n');
for s=1:size(sh,1)
    j=find(strcmp(M_.exo_names,sh{s,1}),1); if isempty(j), continue; end
    y=abs(IRFy{s}); sg=abs(IRFs{s});
    % use a window well past the peak where one mode dominates (Q200..Q400), avoid the level-drift floor
    w=200:400;
    ry_emp = median(y(w(2:end))./max(y(w(1:end-1)),realmin));
    rs_emp = median(sg(w(2:end))./max(sg(w(1:end-1)),realmin));
    fprintf('  %-9s  yhat_au tail ratio/q=%.5f (hl %5.0fq) ; s_gap tail ratio/q=%.5f (hl %5.0fq)\n', ...
        sh{s,1}, ry_emp, log(0.5)/log(max(ry_emp,realmin)), rs_emp, log(0.5)/log(max(rs_emp,realmin)));
end
fprintf('  (compare these to the resonant |mu| above; agreement confirms the slow mode is the tail)\n');

fprintf('\n[diag_resonance2] done.\n');
