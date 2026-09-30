% startup.m -- MATLAB path bootstrap for the archive/ tree.
%
% WHY THIS EXISTS (2026-07-27 restructure)
%   archive/ used to be flat: every script sat next to au_pac.mod, so
%       matlab -sd archive -batch "check_bk"
%   resolved because the start directory is always searched first. Scripts now live in
%   gates/ pins/ paper/ forecast/ diagnostics/, which are NOT searched automatically.
%   MATLAB runs startup.m from its start directory, so this file restores every documented
%   invocation without changing a single call site.
%
% THE CWD CONVENTION IS UNCHANGED AND LOAD-BEARING
%   Scripts still run with CWD = archive/, because the Dynare preprocessor must find au_pac.mod
%   here and writes au_pac/ and +au_pac/ alongside it. Consequently every file a script writes
%   is addressed from archive/ with an explicit subfolder prefix, e.g.
%       fopen('gates/check_bk_report.txt','w')      not  fopen('check_bk_report.txt','w')
%   Reads of .mat inputs stay bare -- load() searches the MATLAB path, which this file sets up.
%   If you add a script, follow that convention: prefix what you WRITE, leave what you LOAD.

here = fileparts(mfilename('fullpath'));
for d = {'gates','pins','paper','forecast','diagnostics','aux','pf','pf/pf_scenarios'}
    p = fullfile(here, d{1});
    if isfolder(p) && ~contains([path pathsep], [p pathsep])
        addpath(p);
    end
end
clear here d p
