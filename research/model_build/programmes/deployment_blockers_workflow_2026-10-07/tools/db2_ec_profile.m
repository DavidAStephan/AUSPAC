function out = db2_ec_profile(model, eqname, eparams, ecname, ec_native, ec_ported, dbase, range, outfile)
% db2_ec_profile -- ROW DB2.4 (register §1.-76x; workflow §4): THE PROFILE OF THE NLS OBJECTIVE OVER THE EC SPEED, for one PAC host, run
% INSIDE the block's own estimation context (a clone-only hook right after the native NLS). For each ec on a grid from the native value to
% 2 x the ported value (the two values themselves included), the EC speed is held, the host's other coefficients (the AR lag, the short-run
% leg) are re-estimated by the same NLS, and the sum of squared residuals is recorded. The 95 % likelihood set is the Gaussian profile set
% {ec : T * log(SSR(ec)/SSR_min) <= 3.841} (chi-square(1)); the output says whether the PORTED value lies inside it -- i.e. whether the AU
% data REJECT the port or merely fail to identify the speed. Control: the grid's SSR minimum must sit at (or beside) the native estimate.
% The caller's M_.params and oo_.pac.(model) are restored, so the block continues exactly as if the profile had not run.
global M_ oo_
p0 = M_.params; pac0 = oo_.pac.(model); rngs = rng; Mpac0 = M_.pac.(model);   % the block's RNG stream is seeded once: the extra NLS calls must not move it (the later conditional fits start from it)
ep = rmfield(eparams, ecname);
lo = min(ec_native, ec_ported); hi = max(2*ec_ported, ec_native*1.05); if hi <= lo, hi = lo*2 + 1e-6; end
grid = unique([linspace(lo, hi, 21), ec_native, ec_ported]);
ssr = nan(size(grid)); lag = nan(size(grid)); names = fieldnames(ep);
for k = 1:numel(grid)
    set_param_value(ecname, grid(k)); M_.params(strcmp(M_.param_names, ecname)) = grid(k);
    try
        pac.update.expectation(model);
        evalc('pac.estimate.nls(eqname, ep, dbase, range, ''annealing'')');
        ssr(k) = oo_.pac.(model).ssr;
        pn = oo_.pac.(model).parnames; b = oo_.pac.(model).estimator; lag(k) = b(find(contains(pn, '_pac_L1'), 1));
    catch err
        ssr(k) = NaN; fprintf('db2_ec_profile %s: grid %.4f failed (%s)\n', model, grid(k), err.message);
    end
end
T = length(range);   % a dates range: length(), not numel()
[smin, imin] = min(ssr); lr = T*log(ssr/smin); inset = lr <= 3.841;
fin = isfinite(lr); ec_lo = min(grid(inset & fin)); ec_hi = max(grid(inset & fin));
% is the ported value inside the set? (interpolate lr at ec_ported on the grid)
lr_port = interp1(grid(fin), lr(fin), ec_ported, 'linear', NaN); port_in = isfinite(lr_port) && lr_port <= 3.841;
fid = fopen(outfile, 'w');
fprintf(fid, 'EC PROFILE -- ROW DB2.4 | host %s (%s) | ec parameter %s | native %.6f | ported %.6f | T %d | run stamp %s\n', model, eqname, ecname, ec_native, ec_ported, T, datestr(now, 'yyyy-mm-dd HH:MM'));
fprintf(fid, 'grid from min(native, ported) to max(2 x ported, 1.05 x native), 21 points + the two values; at each point the EC speed is HELD and the other host coefficients re-estimated by the block''s own NLS (annealing).\n');
fprintf(fid, '%10s %14s %12s %10s %s\n', 'ec', 'SSR', 'T*log(SSR/min)', 'lag', 'in 95 % set');
for k = 1:numel(grid), fprintf(fid, '%10.5f %14.8e %12.3f %10.5f %s%s%s\n', grid(k), ssr(k), lr(k), lag(k), ternary_(inset(k), 'yes', 'no'), ternary_(abs(grid(k)-ec_native) < 1e-12, '  <- native', ''), ternary_(abs(grid(k)-ec_ported) < 1e-12, '  <- ported', '')); end
fprintf(fid, 'SSR minimum on the grid at ec %.5f (native %.5f; the minimum %s the native estimate -- control %s)\n', grid(imin), ec_native, ternary_(abs(grid(imin)-ec_native) <= (hi-lo)/20 + 1e-12, 'is at or beside', 'is NOT beside'), ternary_(abs(grid(imin)-ec_native) <= (hi-lo)/20 + 1e-12, 'PASS', 'FAIL'));
fprintf(fid, '95 %% likelihood set on the grid: [%.5f, %.5f]; the PORTED value %.5f is %s (T*log ratio at the port %.3f vs 3.841)\n', ec_lo, ec_hi, ec_ported, ternary_(port_in, 'INSIDE -- the data do not reject it', 'OUTSIDE -- the data reject it at 5 %'), lr_port);
fprintf(fid, 'EC PROFILE: DONE\n'); fclose(fid);
M_.params = p0; oo_.pac.(model) = pac0; M_.pac.(model) = Mpac0; rng(rngs);   % restore the caller's state exactly, the RNG stream included (first run: the clone's joint moved e61ec734 vs 8234b53d because the stream had)
out = struct('grid', grid, 'ssr', ssr, 'lr', lr, 'lag', lag, 'set', [ec_lo ec_hi], 'ported_inside', port_in, 'argmin', grid(imin));
fprintf('db2_ec_profile %s: set [%.4f, %.4f], ported %.4f %s, argmin %.4f (native %.4f)\n', model, ec_lo, ec_hi, ec_ported, ternary_(port_in, 'INSIDE', 'OUTSIDE'), grid(imin), ec_native);
end
function v = ternary_(c, a, b), if c, v = a; else, v = b; end, end
