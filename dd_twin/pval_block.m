function v = pval_block(root, blockreport, nm)
% pval_block — read an estimated parameter by name out of a block's own evidence
% report, for parameters that exist in the ESTIMATION model but not in the JOINT
% simulation model.
%
% WHY THIS EXISTS. cherrypick() copies only the tagged equations and the parameters
% they use, so the joint model never carries a block's PERCEIVED companion law — the
% var_model declaration that the PAC expectation is minted from stays behind in the
% estimation .mod. pval() therefore (correctly) asserts on names like
% au_i_gap_ar_L1 or au_ib_m_o_drift when called with CWD = dd_twin/model. Measured
% twice on 2026-08-20, both times taking down a parity script AFTER its walls had
% been evaluated and BEFORE its report token was written — which is precisely the
% failure the token discipline exists to make visible.
%
%   root        dd_twin/ root
%   blockreport file name under blocks/, e.g. 'mining_block_report.txt'
%   nm          parameter name as printed in that report

p = fullfile(root, 'blocks', blockreport);
assert(isfile(p), 'pval_block: %s not found — run the block first', p);
tok = regexp(fileread(p), [regexptranslate('escape', nm) '\s*=\s*([-+][0-9.eE]+)'], 'tokens', 'once');
assert(~isempty(tok), 'pval_block: %s does not report a value for %s', blockreport, nm);
v = str2double(tok{1});
end
