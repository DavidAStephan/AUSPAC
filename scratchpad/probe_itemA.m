% probe_itemA.m -- no-Dynare-compile probe reproducing the panel-construction block of
% forecast_currentvintage.m (post 2026-07-26 A1+A2 fix) to print the AC-A1..A5 acceptance values.
ROOT='/Users/davidstephan/Documents/AUSPAC';
Tb=readtable(fullfile(ROOT,'dataset.csv')); Te=readtable(fullfile(ROOT,'data','extended_dataset.csv'));
dates=datetime(Tb.date,'InputFormat','yyyy-MM-dd'); datesE=datetime(Te.date,'InputFormat','yyyy-MM-dd');
assert(isequal(dates,datesE), 'dataset.csv and extended_dataset.csv are not date-aligned');
RAW=[ Tb.au_ygap, Tb.au_pi, Tb.au_irate, Tb.us_ygap, Tb.us_pi, Te.au_pi_w, ...
      [NaN;diff(log(Te.au_consumption))]*100, [NaN;diff(log(Te.au_gfcf_nondwelling))]*100, Te.au_i10/4, nan(height(Tb),1) ];
names={'yhat_au','pi_au','i_au','yhat_us','pi_us','pi_w','dln_c','dln_ib','i_10y','dy_bar_gap'};

lines=strsplit(fileread(fullfile(ROOT,'data','rba_h1_gdp_2026q1.csv')),'\n'); gd=[]; gv=[];
for i=1:numel(lines)
    tok=regexp(strtrim(lines{i}),'^(\d{2})/(\d{2})/(\d{4}),([0-9]+)','tokens','once');
    if ~isempty(tok), gd(end+1,1)=str2double(tok{3})*4+ceil(str2double(tok{2})/3); gv(end+1,1)=str2double(tok{4}); end
end
y=100*log(gv); Hf=zeros(size(y))*NaN;
X=[ones(numel(y),1) [nan(8,1);y(1:end-8)] [nan(9,1);y(1:end-9)] [nan(10,1);y(1:end-10)] [nan(11,1);y(1:end-11)]];
ok=all(~isnan([y X]),2); b=X(ok,:)\y(ok); Hf(ok)=y(ok)-X(ok,:)*b;
gq=@(yr,q) Hf(gd==yr*4+q);

NEW_START = datetime(2025,1,1);
cashA=[4.233 3.987 3.717 3.600 3.797];
i10A =[4.442 4.275 4.288 4.456 4.811];
cpiA =[0.90  0.70  1.20  0.80  1.20 ];
nNEW = numel(cashA);
NEWQ = NEW_START + calquarters(0:nNEW-1);
gapA = arrayfun(@(d) gq(year(d), quarter(d)), NEWQ);

ai = find(dates < NEWQ(1), 1, 'last');
anchor_date = dates(ai);
ay_anchor   = RAW(ai,1);
ham_anchor  = gq(year(anchor_date), quarter(anchor_date));

NEWvals = [ ay_anchor + (gapA(:) - ham_anchor), cpiA(:), cashA(:)/4, i10A(:)/4 ];
NEWcols = [1 2 3 9];
overlap_fired = false;
for j = 1:nNEW
    k = find(dates == NEWQ(j), 1);
    if isempty(k)
        dates(end+1,1) = NEWQ(j); %#ok<AGROW>
        RAW(end+1,:) = nan(1,size(RAW,2));
        k = numel(dates);
    else
        for c = [3 9]
            if ~isnan(RAW(k,c))
                d = abs(RAW(k,c) - NEWvals(j, NEWcols==c));
                if d < 1e-3, overlap_fired = overlap_fired; else, overlap_fired = true; end
                fprintf('overlap check %s col %d (%s): |%.6f - %.6f| = %.6g  %s\n', datestr(NEWQ(j)), c, names{c}, RAW(k,c), NEWvals(j,NEWcols==c), d, ternary(d<1e-3,'OK','FAIL'));
            end
        end
    end
    RAW(k, NEWcols) = NEWvals(j,:);
end

fprintf('\n--- AC-A1 ---\n');
fprintf('size(RAW,1) = %d (expect 133)\n', size(RAW,1));
fprintf('dates(end) = %s (expect 2026Q1)\n', datestr(dates(end)));
fprintf('numel(unique(dates)) = %d ; numel(dates) = %d (expect equal)\n', numel(unique(dates)), numel(dates));

fprintf('\n--- AC-A2 ---\n');
fprintf('anchor_date = %s\n', datestr(anchor_date));
fprintf('ay_anchor = %.4f\n', ay_anchor);
fprintf('ham_anchor = gq(%d,%d) = %.4f\n', year(anchor_date), quarter(anchor_date), ham_anchor);
fprintf('spliced 2026Q1 gap = %.4f\n', NEWvals(end,1));

fprintf('\n--- AC-A4 units guard ---\n');
i_au_mean = mean(RAW(~isnan(RAW(:,3)),3));
fprintf('mean(i_au) = %.4f (i_ss=1.0491, |diff|=%.4f, tol 0.6)\n', i_au_mean, abs(i_au_mean-1.0491));

function o = ternary(c,a,b), if c, o=a; else, o=b; end, end
