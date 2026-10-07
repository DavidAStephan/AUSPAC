function run_isolated(script_path)
% run_isolated -- ROW NL5-D1: run a script in ITS OWN function workspace, so its locals do not
% leak into the caller's shared script workspace (run_pilot.m chains every block via a bare script
% call, so they all share ONE workspace; build_sector_layer.m's short generic names -- n, g, m, k,
% q, x, i, ... -- would otherwise collide with a sibling block's own locals on the PRE-FISCAL pass,
% which now runs it a second time, before fiscal, where it never ran before this row).
run(script_path);
end
