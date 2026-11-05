classdef auspac_md < handle
% auspac_md -- a message digest (MD5 / SHA-1) that works with or WITHOUT the Java VM (Tier D design Phase 3, 2026-11-05;
% research/model_build/programmes/dev_loop_2026-11-05/DESIGN.md). A drop-in for java.security.MessageDigest.getInstance(alg) at the
% repo's nine digest sites (model hashes, PF cache keys): md = auspac_md('MD5'); md.update(bytes); ...; h = typecast(md.digest(), 'uint8').
% WITH the JVM it DELEGATES to java.security.MessageDigest, so every hash is byte-identical to before. WITHOUT it (matlab -nojvm, which
% saves about 2 GB of resident memory on this 8 GB machine) it accumulates the bytes and digests them with the system tool (macOS md5 /
% shasum; md5sum / sha1sum elsewhere). The two routes digest the same byte stream, so they return the same value (selftest: auspac_md.selftest).
    properties (Access = private)
        alg; jmd; buf = zeros(0, 1, 'uint8');
    end
    methods
        function obj = auspac_md(alg)
            assert(any(strcmpi(alg, {'MD5', 'SHA-1'})), 'auspac_md: only MD5 and SHA-1 are supported (got %s)', alg);
            obj.alg = upper(alg);
            if usejava('jvm'), obj.jmd = java.security.MessageDigest.getInstance(obj.alg); end
        end
        function update(obj, bytes)
            if ~isempty(obj.jmd), obj.jmd.update(bytes); return, end
            if ischar(bytes), bytes = uint8(bytes); end
            if isa(bytes, 'int8'), bytes = typecast(bytes(:), 'uint8'); end
            obj.buf = [obj.buf; uint8(bytes(:))];
        end
        function d = digest(obj)
            if ~isempty(obj.jmd), d = obj.jmd.digest(); return, end
            f = [tempname '.bin']; fid = fopen(f, 'w'); fwrite(fid, obj.buf, 'uint8'); fclose(fid); c = onCleanup(@() delete(f));
            if strcmp(obj.alg, 'MD5'), cmds = {sprintf('md5 -q "%s"', f), sprintf('md5sum "%s"', f)};
            else, cmds = {sprintf('shasum -a 1 "%s"', f), sprintf('sha1sum "%s"', f)}; end
            hex = '';
            for k = 1:numel(cmds)
                [st, out] = system(cmds{k});
                if st == 0, tok = regexp(strtrim(out), '^([0-9a-fA-F]+)', 'tokens', 'once'); if ~isempty(tok), hex = lower(tok{1}); break, end, end
            end
            assert(~isempty(hex), 'auspac_md: no system digest tool answered for %s', obj.alg);
            d = uint8(sscanf(hex, '%2x'));
            obj.buf = zeros(0, 1, 'uint8');
        end
    end
    methods (Static)
        function selftest()
            % The JVM and system routes must agree on the same bytes (run WITH the JVM; it forces the system route for the comparison).
            assert(usejava('jvm'), 'auspac_md.selftest needs the JVM (it compares the two routes)');
            b = uint8(mod((0:99999)', 251));
            for a = {'MD5', 'SHA-1'}
                j = java.security.MessageDigest.getInstance(a{1}); j.update(b(1:500)); j.update(b(501:end)); hj = sprintf('%02x', typecast(j.digest(), 'uint8'));
                m = auspac_md(a{1}); m.jmd = []; m.update(b(1:500)); m.update(b(501:end)); hs = sprintf('%02x', typecast(m.digest(), 'uint8'));
                assert(strcmp(hj, hs), 'auspac_md.selftest: %s differs (java %s, system %s)', a{1}, hj, hs);
                fprintf('auspac_md.selftest %s: java = system = %s\n', a{1}, hj);
            end
            fprintf('AUSPAC_MD SELFTEST: PASS\n');
        end
    end
end
