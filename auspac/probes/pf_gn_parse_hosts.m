function [G, meta] = pf_gn_parse_hosts(bwlines, hosts, trends)
% pf_gn_parse_hosts — THE G1 PARSE OF pf_gn_wedge_probe, IN ONE PLACE.
%
% WHY IT EXISTS (ladder row 0.8, WORKFLOW_UNBLOCK W0.4; register §1.-369 named the defect and did
% not repair it). pf_gn_wedge_probe's G1 loop asserted that EVERY PAC host carries a
% growth-neutrality term and so would ERROR on a STATIONARY host — the shape R22(β) gives the
% employment host (`AU_N_LEVEL` on the SIMPLE `kind=ll` target `AU_N_HAT`, no trend half, no GN
% term). The probe is in no automated path, so the defect blocked nothing; it would have blocked
% the first re-land of 3.8C. Extracted to a function so the probe and its stationary-host CONTROL
% call the SAME code: a control that re-implements the thing it checks is checking a copy.
%
% CALLS
%   G = pf_gn_parse_hosts(bwlines)                  DISCOVERY: hosts found with build_joint_mce's
%                                                   own host regex (the ec/target shape).
%   G = pf_gn_parse_hosts(bwlines, hosts, trends)   VALIDATION: the caller's host list, and each
%                                                   parsed trend half asserted equal to binfo's.
%
% RETURNS a struct array with .host .line .cc .trend .stationary, and `meta` carrying the counts.
% ⛔ A STATIONARY HOST IS RECORDED, NEVER SKIPPED: .cc = '' and .stationary = true, and meta.nstat
%    counts them, so a caller that forgets to guard gets an empty NAME rather than a silent pass.
%    ⚠ In MATLAB `contains(anything, '')` is TRUE, so an unguarded `contains(terms, G(k).cc)`
%    matches EVERY term. That is why the empty cc is flagged rather than left to speak for itself,
%    and the control demonstrates the behaviour instead of asserting it.
GNPAT = '([A-Za-z0-9_]+_growth_neutrality_correction)\*diff\((\w+)\(-1\)\)';
if nargin < 2 || isempty(hosts)
    % build_joint_mce.m:135-141's own host shape, so discovery and the model agree by construction.
    % ⛔⭐⭐ THE `isexp` FILTER IS LOAD-BEARING AND MY FIRST VERSION OMITTED IT — the control caught
    % it on its first run. Without it, discovery returned EIGHT "hosts": the six PAC hosts plus
    % `AU_M` and `AU_G`, which are production's growth-form ECMs (P64/P66, build_joint_mce.m:149-153
    % says so in its own words) and carry NO expectation term. They also carry no GN term, so the
    % naive repair would have labelled them STATIONARY PAC HOSTS and admitted two non-PAC equations
    % into the six-host table. ⇒ "NO GN TERM" DOES NOT IDENTIFY A STATIONARY PAC HOST; it identifies
    % that equation plus every ECM in the file. A host is a PAC host because it carries an
    % EXPECTATION term, and the GN term is a separate property of one.
    isexp = @(t) contains(t, 'pe_') || contains(t, 'pac_expectation_pac_') ...
              || contains(t, 'growth_neutrality_correction');
    hosts = {}; trends = {};
    for i = 1:numel(bwlines)
        L = bwlines{i};
        if ~contains(L, '=') || startsWith(strtrim(L), '['), continue; end
        lhs = strtrim(extractBefore(L, '='));
        if ~startsWith(lhs, 'diff(log('), continue; end
        rhs = extractAfter(L, '=');
        tk = regexp(rhs, '(\w+)\*\((\w+)\(-1\)-log\((\w+)\(-1\)\)\)', 'tokens', 'once');
        if isempty(tk), continue; end
        terms = strsplit(regexprep(strtrim(rhs), ';$', ''), '+');
        if ~any(cellfun(isexp, terms)), continue; end
        hosts{end+1} = tk{3}; %#ok<AGROW>
    end
end
G = struct('host', {}, 'line', {}, 'cc', {}, 'trend', {}, 'stationary', {});
for k = 1:numel(hosts)
    h = hosts{k};
    pat = ['^\s*diff\(log\(' h '\)\)\s*='];
    hit = find(~cellfun(@isempty, regexp(bwlines, pat, 'once')));
    assert(isscalar(hit), 'pf_gn_parse_hosts: host %s has %d equation lines', h, numel(hit));
    tk = regexp(bwlines{hit}, GNPAT, 'tokens', 'once');
    if isempty(tk)
        G(k) = struct('host', h, 'line', hit, 'cc', '', 'trend', '', 'stationary', true);
    else
        if nargin >= 3 && ~isempty(trends) && ~isempty(trends{k})
            assert(strcmp(tk{2}, trends{k}), ...
                'pf_gn_parse_hosts: parsed trend half %s != binfo.trend %s for host %s', ...
                tk{2}, trends{k}, h);
        end
        G(k) = struct('host', h, 'line', hit, 'cc', tk{1}, 'trend', tk{2}, 'stationary', false);
    end
end
meta = struct('n', numel(G), 'nstat', sum([G.stationary]), 'ngn', sum(~[G.stationary]));
end
