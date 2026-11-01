% t0f_export -- the government deflator's history series to CSV for t0g_estimate.py. CWD = auspac/model.
db = dseries(fullfile(fileparts(pwd),'data','dbase_updated.mat'));
V = {'AU_PI_G','AU_PI_W_NMK','AU_PIBAR','AU_PI_AU','AU_P_QG_L','AU_P_STAR_L','AU_P_QNM_L','res_AU_PI_G'};
d = db.dates; f = fopen(getenv('T0G_OUT'),'w'); fprintf(f,'year,sub,%s\n',strjoin(V,','));
X = zeros(length(d),numel(V)); for i = 1:numel(V), X(:,i) = db{V{i}}.data; end
y = d.year; q = d.subperiod; for t = 1:length(d), fprintf(f,'%d,%d,%s\n',y(t),q(t),strjoin(arrayfun(@(v) sprintf('%.12g',v),X(t,:),'UniformOutput',false),',')); end
fclose(f); fprintf('T0G EXPORT: DONE\n');
