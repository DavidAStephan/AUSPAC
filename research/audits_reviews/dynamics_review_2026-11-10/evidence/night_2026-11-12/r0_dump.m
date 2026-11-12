% r0_dump -- R0, every endogenous variable, shocked minus no-shock, at a quarter grid. CWD = auspac/model (devws). ENV: DUMP_OUT, DUMP_CERTS, DEV_IMPULSES
root = fileparts(pwd); addpath(root); addpath(fullfile(root, 'parity')); addpath(fullfile(root, 'probes'));
global M_ options_
out = getenv('DUMP_OUT'); impf = getenv('DEV_IMPULSES'); certs = strsplit(getenv('DUMP_CERTS'), ',');
txt = fileread(impf); tok = regexp(txt, '(?m)^ARM (eps_\w+)\s+(\S*)\s*kind=(\w+)\s+exo=\{([^}]*)\} impulse=(\S+)', 'tokens');
dynare('consumption_joint', 'stochastic', 'nopreprocessoroutput', 'notime');
options_.dynatol.f = 1e-9; options_.dynatol.x = 1e-12; options_.simul.maxit = 200;
RT = 120; evalc('[init, innov0, exon, last] = auspac_baseline(RT);'); s0 = simul_backward_model(init, RT, innov0);
G = [1 2 3 4 6 8 12 16 20 28 40 60 80 120]; f = fopen(out, 'w'); names = cellstr(M_.endo_names);
for k = 1:numel(tok)
    t = tok{k}; if ~ismember(t{1}, certs), continue, end
    exo = strtrim(strsplit(t{4}, ',')); ix = find(ismember(exon, exo)); imp = str2double(t{5}); T = size(innov0.data, 1);
    switch t{3}, case 'res', sh = [1; zeros(T-1,1)]; case 'level', sh = ones(T,1); otherwise, error('kind %s', t{3}); end
    X1 = innov0.data; X1(:, ix) = X1(:, ix) + imp * sh; s1 = simul_backward_model(init, RT, dseries(X1, last+1, exon));
    fprintf(f, '# %s kind=%s imp=%g ; columns Q%s ; value = shocked - noshock (raw units), last column = noshock level at Q1\n', t{1}, t{3}, imp, sprintf('%d ', G));
    for j = 1:numel(names)
        if ~ismember(names{j}, s1.name), continue, end
        d = s1{names{j}}.data - s0{names{j}}.data; b = s0{names{j}}.data; n0 = numel(d) - RT;
        if max(abs(d)) < 1e-10, continue, end
        fprintf(f, '%s %-28s', t{1}, names{j}); fprintf(f, ' %+.5g', d(n0 + G)); fprintf(f, ' | %.5g\n', b(n0 + 1));
    end
end
fclose(f); disp('R0 DUMP: DONE');
