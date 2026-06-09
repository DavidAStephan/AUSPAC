function r = auspac_root()
%AUSPAC_ROOT  Absolute repo root, derived from this file's location.
%   This file lives at <root>/data/pac_blocks/matlab_io/auspac_root.m, so the
%   root is four fileparts up (strip filename, matlab_io, pac_blocks, data).
%   Mirrors the Python `ROOT = Path(__file__).resolve().parents[2]`.
r = fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));
end
