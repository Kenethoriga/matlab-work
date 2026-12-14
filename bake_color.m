function C = bake_color(P, base, TP, amb)
% BAKE_COLOR  Compute pre-baked warm torch-lit vertex RGB colours with cool shadow fill.
%
%   Calculates inverse-square light falloff from every torch position in TP onto
%   each 3D vertex in P, blending warm amber torchlight with cool slate-blue
%   ambient fill so walls, ceilings, and stone tiles render rapidly without
%   expensive per-frame dynamic lighting.
%
%   Inputs:
%     P    - N-by-3 matrix of 3D vertex coordinates [x, y, z]
%     base - 1-by-3 base surface RGB colour vector in [0, 1]
%     TP   - K-by-3 matrix of torch flame positions [x, y, z]
%     amb  - Scalar ambient shadow fill intensity
%
%   Output:
%     C    - N-by-3 matrix of clamped vertex RGB colours in [0, 1]
%
%   Authors: Abdullahi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Accumulate inverse-square illumination intensity across all K torches
    n = size(P, 1);
    I = zeros(n, 1);

    for k = 1:size(TP, 1)
        d  = P - TP(k, :);
        d2 = sum(d .* d, 2);
        I  = I + 1.05 ./ (1 + 0.26 * d2);
    end

    % Cinematic contrast: warm amber torchlight + cool slate ambient shadows
    warmLight = [1.00, 0.72, 0.42] .* I;
    coolAmb   = [0.45, 0.55, 0.75] .* amb;

    % Modulate the surface base colour by total light and clamp to valid [0, 1] RGB
    C = base .* (warmLight + coolAmb);
    C = min(max(C, 0), 1);
end