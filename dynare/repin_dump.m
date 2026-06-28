addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
cd('/Users/davidstephan/Documents/AUSPAC/dynare');
dynare au_pac.mod -DREGIME=0 nograph noclearall;
fid=fopen('repin_endo_names.txt','w'); for i=1:M_.endo_nbr, fprintf(fid,'%s\t%s\n', M_.endo_names{i}, M_.endo_names_long{i}); end; fclose(fid);
fid=fopen('repin_exo_names.txt','w'); sd=sqrt(diag(M_.Sigma_e)); for i=1:M_.exo_nbr, fprintf(fid,'%s\t%.6g\t%s\n', M_.exo_names{i}, sd(i), M_.exo_names_long{i}); end; fclose(fid);
fid=fopen('repin_param_values.txt','w'); for i=1:M_.param_nbr, fprintf(fid,'%s\t%.6g\n', M_.param_names{i}, M_.params(i)); end; fclose(fid);
fprintf('DUMP DONE endo=%d exo=%d params=%d\n', M_.endo_nbr, M_.exo_nbr, M_.param_nbr);
