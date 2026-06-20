% build_house_price_extended.m
% Extend house_price_spliced (ABS 6416 RPPI, hedonic 8-cap-cities, DISCONTINUED after
% 2021Q4) with ABS 6432 mean dwelling price (Australia, A83728647F, $'000) growth, so the
% sample covers the 2022-24 rate-hike (the user-cost identification episode). Chain-link:
% keep the RPPI level to 2021Q4, then grow by the mean-price quarterly growth thereafter.
% Writes data/house_price_spliced_ext.csv (non-destructive). Quality: overlap growth corr.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, 'pac_blocks', 'matlab_io'));        % to_yq

% --- ABS 6432 mean price (Australia) ---
f = fullfile(here, 'abs_rba', 'abs_6432_643201.xlsx');
C = readcell(f, 'Sheet', 'Data1');
jc = find(string(C(10,:)) == "A83728647F", 1);             % Mean price; Australia
assert(~isempty(jc), 'mean-price Australia column not found');
dr = 11:size(C,1);
dd = reshape([C{dr,1}], [], 1);                            % datetime vector
yq_mp = to_yq(dd);
mp = nan(numel(dr),1);
for i = 1:numel(dr), v = C{dr(i), jc}; if isnumeric(v) && ~any(ismissing(v)), mp(i) = double(v); end; end
ok = isfinite(yq_mp) & isfinite(mp); yq_mp = yq_mp(ok); mp = mp(ok);
[yq_mp, o] = sort(yq_mp); mp = mp(o);

% --- existing spliced RPPI ---
T = readtable(fullfile(here, 'house_price_spliced.csv'), 'VariableNamingRule', 'preserve');
yq_ph = to_yq(T.date); ph = double(T.ph_spliced);
ok = isfinite(yq_ph) & isfinite(ph); yq_ph = yq_ph(ok); ph = ph(ok);
[yq_ph, o] = sort(yq_ph); ph = ph(o);

% --- overlap quality check (growth-rate correlation) ---
[ov, ia, ib] = intersect(yq_ph, yq_mp);
gph = diff(log(ph(ia))); gmp = diff(log(mp(ib)));
rr = corr(gph, gmp);
fprintf('overlap n=%d (%dQ%d..%dQ%d), growth corr(RPPI, 6432 mean price) = %.3f\n', ...
    numel(ov), floor((ov(1)-1)/4), mod(ov(1)-1,4)+1, floor((ov(end)-1)/4), mod(ov(end)-1,4)+1, rr);

% --- chain-splice mean-price growth onto the RPPI after its last obs ---
last_yq = yq_ph(end);
jlast = find(yq_mp == last_yq, 1);
assert(~isempty(jlast), 'no 6432 obs at the RPPI end quarter (%d)', last_yq);
idx = find(yq_mp > last_yq);
ph_ext = zeros(numel(idx),1); prev = ph(end);
for k = 1:numel(idx)
    jj = idx(k);
    prev = prev * (mp(jj) / mp(jj-1));     % chain-link by mean-price growth
    ph_ext(k) = prev;
end
yq_all = [yq_ph; yq_mp(idx)];
ph_all = [ph; ph_ext];

% --- write CSV (date = quarter-end month, matching the original yyyy-mm-01 convention) ---
yr = floor((yq_all-1)/4); q = mod(yq_all-1,4)+1; mon = q*3;
dstr = strings(numel(yq_all),1);
for i = 1:numel(yq_all), dstr(i) = sprintf('%04d-%02d-01', yr(i), mon(i)); end
Tout = table(dstr, ph_all, 'VariableNames', {'date','ph_spliced'});
outf = fullfile(here, 'house_price_spliced_ext.csv');
writetable(Tout, outf);
fprintf('wrote %s : n=%d, %dQ%d..%dQ%d (extended %d quarters past %dQ%d)\n', outf, numel(yq_all), ...
    floor((yq_all(1)-1)/4), mod(yq_all(1)-1,4)+1, floor((yq_all(end)-1)/4), mod(yq_all(end)-1,4)+1, ...
    numel(idx), floor((last_yq-1)/4), mod(last_yq-1,4)+1);
fprintf('last 6 obs: '); for i = numel(ph_all)-5:numel(ph_all), fprintf('%dQ%d=%.1f ', yr(i), q(i), ph_all(i)); end; fprintf('\n');
