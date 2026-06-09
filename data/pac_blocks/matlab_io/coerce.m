function [d, v] = coerce(draw, vraw)
%COERCE  Clean a raw (date, value) pair of columns into aligned datetime/double,
%   dropping rows where either is unparseable. Verbatim from the coerce() local
%   function in estimate_rer_commodity.m. Handles datetime, Excel serial dates,
%   and 'dd-MMM-yyyy'/'MMM-yyyy'/free-form date strings; numeric or string values.
n = numel(draw); d = NaT(n,1); v = nan(n,1);
for i = 1:n
    x = draw(i); if iscell(x), x = x{1}; end
    if isdatetime(x), d(i) = x;
    elseif isnumeric(x) && ~isnan(x), d(i) = datetime(x, 'ConvertFrom', 'excel');
    elseif ischar(x) || isstring(x)
        dd = datetime(x, 'InputFormat', 'dd-MMM-yyyy');
        if isnat(dd), dd = datetime(x, 'InputFormat', 'MMM-yyyy'); end
        if isnat(dd), try, dd = datetime(x); catch, end; end %#ok<NOCOM>
        d(i) = dd;
    end
    y = vraw(i); if iscell(y), y = y{1}; end
    if isnumeric(y), v(i) = y; elseif ischar(y) || isstring(y), v(i) = str2double(y); end
end
m = ~isnat(d) & ~isnan(v); d = d(m); v = v(m);
end
