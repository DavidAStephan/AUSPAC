function kind_audit_companion(modname, pacname)
% kind_audit_companion -- the EXACT test for the `kind` hazard, no simulation.
%
%   matlab -sd dynare/aux -batch "addpath(<here>); kind_audit_companion('aux_consumption','pac_c')"
%
% Under kind='ll' the PAC expectation is  h'z  with
%     h' = A(1)A(beta) * (stuff) * (I - kron(G, M'))^{-1} * (target selector)
% Every term decays iff the companion M is a strict contraction. So:
%
%   max|eig(M)| < 1  =>  every expectation term dies  =>  'll' CANNOT rescale the long run.
%   max|eig(M)| = 1  =>  the expectation term on that direction is PERMANENT. If the target
%                        loads it, the long-run EC is rescaled (register §1.-46: x -> 2*target).
%
% This is the property that distinguishes the mining block from the rest, and it is a fact about
% the COMPANION, so it is decidable here rather than by IRF archaeology.

addpath('/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab');
evalin('base', sprintf('dynare %s.mod nograph', modname));
M_ = evalin('base','M_'); oo_ = evalin('base','oo_');

pm = M_.pac.(pacname);
vname = pm.auxiliary_model_name;
Mc = oo_.(pm.auxiliary_model_type).(vname).CompanionMatrix;
vm = M_.(pm.auxiliary_model_type).(vname);

% The companion carries a CONSTANT row when the VAR has intercepts (n = #states + 1), and that
% contributes an eigenvalue of EXACTLY 1 which is NOT an economic unit root. Strip it before
% judging. Cross-check: check_belief_sync reports max|eig(Phi)| = 0.9850 for esat_consumption,
% which is the stripped figure -- so this split is verified against an existing repo tool.
vl0   = cellstr(vm.list_of_variables_in_companion_var);
nvar  = numel(vl0);
hasc  = (length(Mc) == nvar + 1);
if hasc, Mecon = Mc(2:end, 2:end); else, Mecon = Mc; end

e_all = eig(Mc);
e     = eig(Mecon);
sr    = max(abs(e));
nunit = sum(abs(abs(e)-1) < 1e-8);
fprintf('@@AUDIT   [constant row present=%d ; full max|eig|=%.10f ; ECONOMIC max|eig|=%.10f]\n', hasc, max(abs(e_all)), sr);

k = '<inferred>'; if isfield(pm,'kind') && ~isempty(pm.kind), k = pm.kind; end

fprintf('@@AUDIT %-22s %-11s aux=%-20s kind=%-11s n=%3d  max|eig(M)|=%.10f  #unit_roots=%d  %s\n', ...
    modname, pacname, vname, k, length(Mc), sr, nunit, ...
    verdict(sr, k));

% If there is a unit root, name the states involved so the finding is actionable.
if nunit > 0
    % Name the states in the unit-root direction: the right-eigenvector's support.
    [V, D] = eig(Mecon);
    for q = 1:length(D)
        if abs(abs(D(q,q))-1) < 1e-8
            w = abs(V(:,q)); w = w/max(w);
            nm = vl0(w > 1e-6);
            fprintf('@@AUDIT     unit-root direction loads: %s\n', strjoin(nm, ', '));
        end
    end
end
end

function s = verdict(sr, k)
if sr < 1 - 1e-8
    s = 'SAFE: strict contraction, ''ll'' cannot rescale the long run';
elseif strcmp(k,'dl') || strcmp(k,'dd')
    s = 'unit root present, but kind is NOT ''ll'' -- handled';
else
    s = '*** HAZARD: unit root under ''ll'' ***';
end
end
