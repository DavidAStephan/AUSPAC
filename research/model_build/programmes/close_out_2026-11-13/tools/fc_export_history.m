% fc_export_history -- export the fiscal histories the FC rows estimate on (programme CO follow-up, 2026-11-14). READ-ONLY on the model:
% reads auspac/data/dbase_updated.mat (the history the blocks and the baseline use) and writes one csv named by FC_OUT.
%   FC_OUT=<file> $AUSPAC_MATLAB -batch "addpath('<dynare>'); dynare_config; addpath('<tools>'); fc_export_history"   (CWD = repo root)
outf = getenv('FC_OUT'); assert(~isempty(outf), 'fc_export_history: FC_OUT is required');
db = dseries(fullfile('auspac', 'data', 'dbase_updated.mat'));
want = {'AU_Y_GAP', 'AU_U_GAP', 'AU_TAU_GST_GAP', 'AU_TAU_CIT_GAP', 'AU_TAU_PAYG_GAP', 'AU_TAU_G_GAP', 'AU_TAU_G_RES', 'AU_TR_H_REAL_GAP', 'AU_TR_H_FISC', ...
        'AU_B_G', 'AU_W_G_GAP', 'AU_YEN', 'AU_YER', 'AU_HH_COR', 'AU_YH_DIS_REP', 'AU_WT_H_REAL_GAP', 'AU_PROP_H_REAL_GAP', 'AU_YH_INC_AGG', 'res_AU_TR_H', 'AU_REV_RES_GAP'};
have = want(ismember(want, db.name)); miss = setdiff(want, have);
fid = fopen(outf, 'w'); fprintf(fid, 'date,%s\n', strjoin(have, ','));
X = zeros(db.nobs, numel(have)); for k = 1:numel(have), X(:, k) = db{have{k}}.data; end
for t = 1:db.nobs, fprintf(fid, '%s', char(db.dates(t))); fprintf(fid, ',%.12g', X(t, :)); fprintf(fid, '\n'); end
fclose(fid); fprintf('FC EXPORT: %d series, %d quarters (%s to %s); missing: %s\n', numel(have), db.nobs, char(db.dates(1)), char(db.dates(end)), strjoin(miss, ' '));
