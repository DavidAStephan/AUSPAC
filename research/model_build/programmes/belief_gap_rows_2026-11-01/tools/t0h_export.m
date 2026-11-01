% t0h_export -- the rule's history series to CSV for t0h_rule.py. CWD = auspac/model.
db = dseries(fullfile(fileparts(pwd),'data','dbase_updated.mat'));
V = {'AU_I_GAP','AU_PI_GAP','AU_PIBAR','AU_U_GAP','AU_PIW_GAP','AU_W','AU_PQ_NM'};
d = db.dates; f = fopen(getenv('T0H_OUT'),'w'); fprintf(f,'year,sub,%s\n',strjoin(V,','));
X = zeros(length(d),numel(V)); for i = 1:numel(V), X(:,i) = db{V{i}}.data; end
y = d.year; q = d.subperiod; for t = 1:length(d), fprintf(f,'%d,%d,%s\n',y(t),q(t),strjoin(arrayfun(@(v) sprintf('%.12g',v),X(t,:),'UniformOutput',false),',')); end
fclose(f); fprintf('T0H EXPORT: DONE\n');
