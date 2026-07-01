function [name, found] = model_data_lookup(file, reader, key)
%MODEL_DATA_LOOKUP  Reverse map a raw (file, reader, key) read to its consolidated series name in
%   data/model_data_manifest.csv, so the shared ABS readers can source from the model-data CSVs
%   (single source of truth) instead of the ABS/RBA/FRED files. Returns found=false if not consolidated.
%
%   Bypassed when the global AUSPAC_MODELDATA_RAW is true (set by build_model_data.m, which BUILDS the CSVs
%   from the raw files and so must read them directly).
    name=''; found=false;
    global AUSPAC_MODELDATA_RAW %#ok<GVMIS>
    if ~isempty(AUSPAC_MODELDATA_RAW) && AUSPAC_MODELDATA_RAW, return; end
    persistent M
    if isempty(M)
        mf = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'model_data_manifest.csv');
        if exist(mf,'file')~=2, return; end
        M = readtable(mf, 'TextType','string');
        for c=string(M.Properties.VariableNames), v=M.(c); if isstring(v), v(ismissing(v))=""; M.(c)=v; end; end
    end
    [~,b,e]=fileparts(char(file)); bn=string([b e]);
    j = find(endsWith(M.file, bn) & M.reader==string(reader) & M.key==string(key), 1);
    if ~isempty(j), name=char(M.name(j)); found=true; end
end
