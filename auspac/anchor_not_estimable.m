function anchor_not_estimable(fid, name, anchor, reason)
% anchor_not_estimable -- ROW DB2.2: the counterpart of anchor_test for a ported or calibrated coefficient this block has NO estimator for.
% Prints the value the model carries and WHY no native estimate exists here, so the absence is visible in the report, not silent.
fprintf(fid, '  ANCHOR TEST %-22s NOT ESTIMABLE HERE (carried %+.6f): %s\n', name, anchor, reason);
end
