function [V, F] = prim_revolve(rz, n)
% PRIM_REVOLVE  Spin a 2D profile around the vertical Z-axis to make a smooth round solid.
%
%   Works like a digital potter's wheel: takes a list of [radius, height] points
%   from bottom to top and sweeps them in a full circle across n segments to
%   build round pillars, urns, and pedestals. Repeating a profile point creates
%   a crisp sharp edge (such as the rim of a cylinder).
%
%   Inputs:
%     rz - M-by-2 matrix of [radius, z] profile points ordered from bottom to top
%     n  - Number of angular segments around the full circle (higher = smoother)
%
%   Outputs:
%     V  - (M*n)-by-3 matrix of 3D vertex coordinates [x, y, z]
%     F  - ((M-1)*n)-by-4 matrix of quadrilateral face indices connecting rings
%
%   Authors: Mohamed Abdi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Count profile rings (M) and generate n evenly spaced angles around 360 degrees
    M = size(rz, 1);
    t = linspace(0, 2*pi, n + 1);
    t(end) = [];  % Drop duplicate 2*pi angle so start and end share vertices seamlessly

    % Sweep each profile ring around the Z-axis to compute all 3D vertex positions
    V = zeros(M * n, 3);
    for i = 1:M
        V((i-1)*n + (1:n), :) = [rz(i,1) * cos(t(:)), rz(i,1) * sin(t(:)), rz(i,2) * ones(n, 1)];
    end

    % Stitch adjacent horizontal rings together into 4-sided quad faces
    F = zeros((M - 1) * n, 4);
    k = 0;
    for i = 1:M-1
        for j = 1:n
            j2 = mod(j, n) + 1;  % Wrap around from the last segment back to segment 1
            k = k + 1;
            F(k, :) = [(i-1)*n + j, (i-1)*n + j2, i*n + j2, i*n + j];
        end
    end
end