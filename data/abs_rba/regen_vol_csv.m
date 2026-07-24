% regen_vol_csv.m -- regenerate abs_5206_vol.csv from abs_5206_vol.xlsx (Data1, verbatim),
% preserving the exact layout load_abs_csv_col expects: 10 header rows (names, Unit,
% Series Type, Data Type, Frequency, Collection Month, Series Start, Series End, No. Obs,
% Series ID) then d/MM/yyyy day-first date rows. Written for the 2026Q1 vintage refresh;
% rerun after any future vol.xlsx swap.
here = fileparts(mfilename('fullpath'));
C = readcell(fullfile(here,'abs_5206_vol.xlsx'), 'Sheet','Data1');
fid = fopen(fullfile(here,'abs_5206_vol.csv'), 'w');
for r = 1:size(C,1)
    row = strings(1, size(C,2));
    for c = 1:size(C,2)
        x = C{r,c};
        if isa(x,'missing') || (isnumeric(x) && isempty(x))
            row(c) = "";
        elseif isdatetime(x)
            row(c) = string(sprintf('%d/%02d/%04d', day(x), month(x), year(x)));
        elseif isnumeric(x)
            row(c) = string(sprintf('%.10g', x));
        else
            s = string(x);
            if contains(s, ",") || contains(s, '"')
                s = '"' + replace(s, '"', '""') + '"';
            end
            row(c) = s;
        end
    end
    fprintf(fid, '%s\n', strjoin(row, ','));
end
fclose(fid);
fprintf('regen_vol_csv: wrote %d rows x %d cols\n', size(C,1), size(C,2));
