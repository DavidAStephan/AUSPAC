% probe_identity_table.m -- the three-column identity table, every shock.
%   (1) shock
%   (2) %% deviation in the identity between DEMAND and GVA
%   (3) the ABSOLUTE difference between them, in pp of GDP
%
% DEFINITIONS, stated because the two columns answer different questions and the whole
% programme has been bitten by conflating them:
%   sd_gap = yhat_E - yhat_au = ln_Q_E - ln_Q  -- the demand-side aggregate minus the GVA-side
%            aggregate. This IS the identity failure.
%   col (3) = max_h |sd_gap(h)| x 100, in pp of GDP. The absolute size of the failure.
%   col (2) = col(3) / max_h |yhat_au(h)| x 100. Scale-free, so the calibrated stderr cancels.
%
% ⚠ COLUMN (3) IS 1-STD SCALED AND THEREFORE DEPENDS ON THE CALIBRATED stderr, which column (2)
% deliberately cancels. The programme's scope note excludes stderr from RANKING for exactly that
% reason -- a shock with a tiny stderr and a 90%% accounting error is still a first-order defect.
% Column (3) is here to answer the complementary question ("is this big enough to matter in pp?"),
% not to re-rank. Read the pair, never either alone.
%
% Also emitted: the raw wedge D = ln_Q_div - ln_Q, i.e. the accounting failure BEFORE the theta_E
% filter and before Stage A's cap_rec_E mirror. sd_gap understates D badly on supply shocks
% (eps_nmk: sd_gap 0.0018 against D 0.1542).

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
clear oo_ M_;
dynare au_pac.mod -DREGIME=0 nograph

n = M_.endo_nbr; ne = M_.exo_nbr;
row = @(v) find(strcmp(M_.endo_names,v),1);
dr = oo_.dr; klag = dr.order_var(M_.nstatic + (1:M_.nspred));
T = zeros(n,n);  T(dr.order_var, klag) = dr.ghx;
R = zeros(n,ne); R(dr.order_var, :)    = dr.ghu;
stdv = sqrt(diag(M_.Sigma_e));
H = 201;

[~,so] = system('shasum -a 1 au_pac.mod');
outdir = fileparts(mfilename('fullpath'));
fid = fopen(fullfile(outdir,'identity_table.txt'),'w');
pp = @(varargin) fprintf(fid,'%s\n',sprintf(varargin{:})) + fprintf('%s\n',sprintf(varargin{:}));

pp('IDENTITY: DEMAND-SIDE vs GVA-SIDE GDP, every shock');
pp('au_pac.mod sha1=%s | dims %d endo / %d exo / %d param | REGIME=0 | 1-std shocks, h=0..199', ...
   strtok(so), n, ne, M_.param_nbr);
pp(' ');
pp('  col2 = max_h |sd_gap| / max_h |yhat_au|, %%   (scale-free; stderr cancels)');
pp('  col3 = max_h |sd_gap| x100, pp of GDP        (1-std scaled; DEPENDS on stderr)');
pp('  sd_gap = yhat_E - yhat_au = demand-side GDP gap minus GVA-side GDP gap');
pp(' ');

names = {}; pct = []; ppd = []; dwedge = [];
for j = 1:ne
    if stdv(j) == 0, continue; end
    Y = zeros(n,H); Y(:,2) = R(:,j)*stdv(j);
    for t = 3:H, Y(:,t) = T*Y(:,t-1); end
    g = @(v) Y(row(v),:);
    ya = g('yhat_au'); sd = g('sd_gap');
    D  = g('ln_Q_div') - g('ln_Q');
    names{end+1} = M_.exo_names{j}; %#ok<AGROW>
    ppd(end+1)   = 100*max(abs(sd)); %#ok<AGROW>
    dwedge(end+1)= 100*max(abs(D)); %#ok<AGROW>
    if max(abs(ya)) < 1e-12
        pct(end+1) = NaN; %#ok<AGROW>
    else
        pct(end+1) = 100*max(abs(sd))/max(abs(ya)); %#ok<AGROW>
    end
end

[~,ord] = sort(ppd, 'descend');
pp('%-18s %14s %16s %14s', 'shock', '% deviation', 'abs diff (pp)', '[raw D, pp]');
pp('%s', repmat('-', 1, 66));
for k = ord
    if isnan(pct(k))
        pp('%-18s %14s %16.5f %14.5f', names{k}, 'n/a', ppd(k), dwedge(k));
    else
        pp('%-18s %13.1f%% %16.5f %14.5f', names{k}, pct(k), ppd(k), dwedge(k));
    end
end
pp('%s', repmat('-', 1, 66));
ok = ~isnan(pct);
pp('%-18s %13.1f%% %16.5f %14.5f', 'MEAN', mean(pct(ok)), mean(ppd), mean(dwedge));
pp('%-18s %13.1f%% %16.5f %14.5f', 'MEDIAN', median(pct(ok)), median(ppd), median(dwedge));
pp('%-18s %13s %16.5f %14.5f', 'SUM', '-', sum(ppd), sum(dwedge));
pp(' ');
pp('n = %d shocks with nonzero stderr (%d of them move output; %d do not and are n/a).', ...
   numel(names), sum(ok), sum(~ok));
pp(' ');
pp('⚠ The two columns disagree by construction and BOTH are needed. A large %% on a tiny pp is a');
pp('real accounting defect on a shock that happens to be calibrated small -- it must not be');
pp('dismissed. A small %% on a large pp is a shock whose identity holds relatively but whose');
pp('absolute wedge still moves the aggregate. The [raw D] column is the failure BEFORE theta_E');
pp('damping and before Stage A''s cap_rec_E mirror; where it far exceeds sd_gap, the headline');
pp('columns are flattering the model (eps_nmk is the extreme case).');
fclose(fid);
fprintf('\nwrote identity_table.txt\n');
