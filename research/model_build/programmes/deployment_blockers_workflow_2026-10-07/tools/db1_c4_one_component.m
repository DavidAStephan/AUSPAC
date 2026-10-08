% db1_c4_one_component.m -- ROW DB1.1 control C4: a ONE-component composite target with KNOWN h, so the sign relation between the
% EC part and the expectation part is read on a case where the algebra is unambiguous. Scratch, MATLAB-only, no model file.
%   companion: x_t = rho*x_{t-1} (one state, H = rho); host with ec and one AR lag, discount beta;
%   h minted by Dynare's OWN pac-tools/hVectors.m for kind 'll' (forecasts future LEVELS of x) and kind 'dl' (future CHANGES);
%   host: dy_t = ec*(w*x_{t-1} - y_{t-1}) + a1*dy_{t-1} + w*pe_t,  pe_t = h*x_{t-1};  pulse x_1 = 1.
%   EC-part_t = ec*w*x_{t-1};  pe-part_t = w*h*x_{t-1};  S = sum_{t=1..8} pe-part / sum EC-part  (= h/ec: the SIGN of h decides).
% Writes evidence/db1/c4_one_component.txt. Run by name with the Dynare matlab folder and pac-tools on the path.
here = fileparts(mfilename('fullpath')); out = fullfile(here, '..', 'evidence', 'db1', 'c4_one_component.txt');
dyn = '/Users/davidstephan/Applications/Dynare/7.0-arm64/matlab'; addpath(dyn); addpath(fullfile(dyn, 'pac-tools')); dynare_config;
fid = fopen(out, 'w'); p = @(varargin) fprintf(fid, varargin{:});
p('DB1.1 CONTROL C4 -- one-component composite target, h from Dynare pac-tools/hVectors.m (%s)\n', char(datetime('now','Format','yyyy-MM-dd HH:mm')));
cases = {0.8, 0.2006, 0.30, 0.98; 0.9, 0.5034, 0.80, 0.98; 0.5, 0.0960, 0.10, 0.98};   % rho, ec, a1, beta (consumption-, employment-, binv-like)
for c = 1:size(cases, 1)
    [rho, ec, a1, beta] = cases{c, :}; w = 1.0; H = rho;
    params = [ec, a1, beta];               % Dynare's pac params vector: [ec, ar(1..m-1), beta]
    h_ll = hVectors(params, H, [], 'll', 1); h_dl = hVectors(params, H, [], 'dl', 1);
    p('\ncase %d: rho %.2f ec %.4f a1 %.2f beta %.2f | h_ll %+.6f h_dl %+.6f\n', c, rho, ec, a1, beta, h_ll, h_dl);
    for kind = {'ll', 'dl'}
        h = h_ll; if strcmp(kind{1}, 'dl'), h = h_dl; end
        Tn = 40; x = zeros(Tn, 1); y = zeros(Tn, 1); dy = zeros(Tn, 1); ecp = zeros(Tn, 1); pep = zeros(Tn, 1);
        x(1) = 1; for t = 2:Tn, x(t) = rho*x(t-1); end
        for t = 2:Tn
            ecp(t) = ec*w*x(t-1); pep(t) = w*h*x(t-1);
            dy(t) = ecp(t) - ec*y(t-1) + a1*dy(t-1) + pep(t); y(t) = y(t-1) + dy(t);
        end
        S8 = sum(pep(2:9))/sum(ecp(2:9)); S20 = sum(pep(2:21))/sum(ecp(2:21));
        p('  kind %s: S8 %+.4f  S20 %+.4f  (sign of h: %s) | y at t=2,4,8,20: %+.4f %+.4f %+.4f %+.4f\n', kind{1}, S8, S20, ...
          char(string(sign(h))), y(2), y(4), y(8), y(20));
    end
end
p('\nREADING: the ll kind forecasts future LEVELS of a mean-reverting component, so its expectation part carries the SAME sign as\n');
p('the EC part (S > 0); the dl kind forecasts future CHANGES, which are opposite-signed for a mean-reverting component (S < 0).\n');
p('This is the sign relation the live decomposition is read against (R190: C4 must reproduce it, C1 mining is the live dl case).\n');
p('C4: DONE\n'); fclose(fid); type(out);
