function auspac_bar(ok, fmt, varargin)
% auspac_bar -- E1 of the forecast evaluation (register §1.-715): a BUILD CONTROL whose bar is a magnitude MEASURED ON THE RECORD SAMPLE
% ("arm L: the patched history differs from the retired form by at least the T0 bar"; a disclosure's correlation band). Without
% AUSPAC_DATA_END it is exactly assert(ok, fmt, ...). Under a cut-off a shorter sample can sit below a full-sample bar without anything
% being wrong (the code path is the one the record proves, control C1), so a miss is PRINTED as an advisory and counted by the
% evaluation harness (grep 'E1 ADVISORY'), never silently dropped. Model-correctness walls (identities, replication) never use this.
if ok, return, end
[k0, lab] = auspac_data_end();
if ~isfinite(k0), error(fmt, varargin{:}); end
fprintf('E1 ADVISORY (AUSPAC_DATA_END=%s): %s\n', lab, sprintf(fmt, varargin{:}));
end
