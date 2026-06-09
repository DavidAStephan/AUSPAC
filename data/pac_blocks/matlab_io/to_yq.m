function yq = to_yq(x)
%TO_YQ  Quarter key yq = year*4 + quarter (the project convention used by qavg
%   and the estimate_*.m intersect joins). Accepts:
%     - datetime (scalar or vector)
%     - 'YYYY-Qn' / 'YYYYQn' strings (ABS labour-account TIME_PERIOD)
%     - date strings ('yyyy-MM-dd', 'dd/MM/yyyy', 'dd-MMM-yyyy', 'MMM-yyyy', ...)
%     - cellstr / string array of any of the above
%   Returns a column vector; entries that cannot be parsed come back NaN.
if isdatetime(x)
    yq = year(x(:))*4 + quarter(x(:));
    return;
end
if isnumeric(x)
    dt = datetime(x(:), 'ConvertFrom', 'datenum');
    yq = year(dt)*4 + quarter(dt);
    return;
end
if ischar(x), x = {x}; end
x = string(x(:));
n = numel(x); yq = nan(n, 1);
fmts = {'yyyy-MM-dd', 'dd/MM/yyyy', 'dd-MMM-yyyy', 'MMM-yyyy', 'yyyyMMdd', 'MM/dd/yyyy'};
for i = 1:n
    s = strtrim(x(i));
    if s == "" || ismissing(s), continue; end
    tok = regexp(s, '^(\d{4})[-_ ]?[Qq]([1-4])$', 'tokens', 'once');
    if ~isempty(tok)
        yq(i) = str2double(tok{1})*4 + str2double(tok{2});
        continue;
    end
    dt = NaT;
    for f = 1:numel(fmts)
        dt = datetime(s, 'InputFormat', fmts{f});
        if ~isnat(dt), break; end
    end
    if isnat(dt)
        try, dt = datetime(s); catch, dt = NaT; end %#ok<NOCOM>
    end
    if ~isnat(dt), yq(i) = year(dt)*4 + quarter(dt); end
end
end
