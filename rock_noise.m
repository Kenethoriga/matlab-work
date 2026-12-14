function N = rock_noise(A, B, seed)
% ROCK_NOISE  Generate smooth, repeatable bumpy rock relief in [-1, 1].
%
%   Blends 6 layered sine waves with deterministic frequencies and phase
%   offsets derived from a numeric seed so Chamber I's cavern walls and
%   vaulted ceiling look like natural carved stone and stay identical on
%   every run.
%
%   Inputs:
%     A    - First 2D grid coordinate array (e.g., scaled Y along the corridor)
%     B    - Second 2D grid coordinate array (e.g., scaled Z wall height or X width)
%     seed - Numeric seed selecting the wave pattern for each wall or ceiling
%
%   Output:
%     N    - Array matching the size of A with smooth relief values in [-1, 1]
%
%   Authors: Abdullahi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Accumulate 6 octaves of deterministic sine waves with decreasing weight (1/k)
    N = zeros(size(A));
    for k = 1:6
        f1 = 0.4 + 1.6 * hash01(seed * 10 + k);
        f2 = 0.4 + 1.6 * hash01(seed * 10 + k + 50);
        ph = 2 * pi * hash01(seed * 10 + k + 99);
        N = N + sin(f1 * A + f2 * B + ph) / k;
    end

    % Normalize and clamp the combined relief strictly into [-1, 1]
    N = max(-1, min(1, N / 1.8));
end

function r = hash01(x)
% HASH01  Deterministic pseudo-random helper returning a repeatable value in [0, 1).
    r = mod(sin(x * 12.9898) * 43758.5453, 1);
end