function p = auspac_paths(what)
% auspac_paths -- ROW DB7.1 (register §1.-747): the MATLAB side of the one config file (auspac/aux/auspac_env.sh). Reads AUSPAC_ROOT,
% AUSPAC_MATLAB and AUSPAC_DYNARE from the environment; unset, the defaults are the author's machine (the same literals as the env file,
% kept in these two files and nowhere else -- Check PATHS-LIVE).  p = auspac_paths('root' | 'dynare' | 'matlab')
switch what
  case 'root',   p = getenv('AUSPAC_ROOT');   if isempty(p), p = fileparts(fileparts(mfilename('fullpath'))); end
  case 'dynare', p = getenv('AUSPAC_DYNARE'); if isempty(p), p = '/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'; end
  case 'matlab', p = getenv('AUSPAC_MATLAB'); if isempty(p), p = '/Applications/MATLAB_R2026a.app/bin/matlab'; end
  otherwise, error('auspac_paths: unknown key %s', what);
end
end
