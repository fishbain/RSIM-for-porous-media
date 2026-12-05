function Z = kriging_pykrige(kind, x, y, z, Xq, Yq)
%KRIGING_PYKRIGE  Ordinary or universal kriging through the PyKrige bridge.
%
%   Z = KRIGING_PYKRIGE('ordinary'|'universal', x, y, z, Xq, Yq)
%
%   Requires a working MATLAB-Python bridge (see pyenv) with PyKrige
%   installed. Callers are expected to wrap this in try/catch: if the bridge
%   or the package is missing, the corresponding baseline is simply skipped.

if max(z) - min(z) == 0
    z(1) = z(1) + 1e-12;   % PyKrige cannot fit a constant field
end

switch lower(string(kind))
    case "universal"
        Z = pyrun(["from pykrige.uk import UniversalKriging", ...
                   "UK = UniversalKriging(x,y,z,variogram_model='linear',drift_terms=['regional_linear'])", ...
                   "zgrid, ss = UK.execute('grid', Xq, Yq)"], ...
                   "zgrid", x=x, y=y, z=z, Xq=Xq, Yq=Yq);
    case "ordinary"
        Z = pyrun(["from pykrige.ok import OrdinaryKriging", ...
                   "OK = OrdinaryKriging(x,y,z,variogram_model='linear',verbose=False,enable_plotting=False)", ...
                   "zgrid, ss = OK.execute('grid', Xq, Yq)"], ...
                   "zgrid", x=x, y=y, z=z, Xq=Xq, Yq=Yq);
    otherwise
        error('kriging_pykrige:badKind', 'kind must be ''ordinary'' or ''universal''.');
end
Z = double(Z);
end
