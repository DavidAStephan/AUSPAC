function s = ternary_s(applies, flag, yes, no, na)
% ternary_s -- R285 (register §1.-922): the K5a-neg print -- na when the test does not apply, else yes/no on flag.
if ~applies, s = na; elseif flag, s = yes; else, s = no; end
end
