function s = a_meas_verdict(r)
%A_MEAS_VERDICT  STOP-7 band verdict for a width/yardstick ratio profile.
    if any(r<0.67 | r>1.50), s='FAIL'; else, s='PASS'; end
end
