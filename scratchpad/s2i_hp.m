addpath('/Users/davidstephan/Documents/AUSPAC/data');
[dt,v] = get_series('A84423050A');
firstvalid = find(~isnan(v),1,'first');
lastvalid  = find(~isnan(v),1,'last');
fprintf('valid range: %s to %s (n=%d)\n', datestr(dt(firstvalid)), datestr(dt(lastvalid)), lastvalid-firstvalid+1);

% local hp_trend copy
function trend = hp_trend_loc(y, lambda)
    y = y(:); n = length(y); trend = nan(n,1);
    valid_idx = find(~isnan(y));
    if length(valid_idx) < 4, return; end
    i_lo = valid_idx(1); i_hi = valid_idx(end);
    span = i_lo:i_hi; y_span = y(span);
    nanmask_span = isnan(y_span);
    if any(nanmask_span)
        idx = find(~nanmask_span);
        y_span = interp1(idx, y_span(idx), 1:length(y_span), 'linear')';
    end
    n_span = length(y_span);
    e = ones(n_span,1);
    D2 = spdiags([e,-2*e,e], 0:2, n_span-2, n_span);
    A = speye(n_span) + lambda*(D2'*D2);
    trend(span) = A \ y_span;
end
nb = hp_trend_loc(v, 1e5);
gap = v - nb;
% restrict to 1993Q2 (index) .. 2026Q1
i93q2 = find(year(dt)==1993 & quarter(dt)==2,1);
i26q1 = find(year(dt)==2026 & quarter(dt)==1,1);
i24q4 = find(year(dt)==2024 & quarter(dt)==4,1);
sub_full = gap(i93q2:i26q1);
sub_2024 = gap(i93q2:i24q4);
fprintf('132-obs (1993Q2-2026Q1): mean=%.4f max=%.4f at %s min=%.4f\n', mean(sub_full), max(sub_full), datestr(dt(i93q2 + find(sub_full==max(sub_full),1) -1)), min(sub_full));
fprintf('127-obs (1993Q2-2024Q4): mean=%.4f max=%.4f min=%.4f\n', mean(sub_2024), max(sub_2024), min(sub_2024));
fprintf('gap at 2026Q1 = %.4f  (u=%.4f, nairu=%.4f)\n', gap(i26q1), v(i26q1), nb(i26q1));
fprintf('gap at 2020Q2 = %.4f\n', gap(find(year(dt)==2020&quarter(dt)==2,1)));
fprintf('gap at 1993Q4 = %.4f\n', gap(find(year(dt)==1993&quarter(dt)==4,1)));
