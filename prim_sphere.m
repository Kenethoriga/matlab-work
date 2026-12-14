function [V, F] = prim_sphere(r, n)
% PRIM_SPHERE  Generate a smooth 3D sphere of radius r (n segments around, n/2 up).
%
%   Traces a semicircular arc from the south pole (-pi/2) to the north pole (+pi/2)
%   and sweeps it 360 degrees around the vertical Z-axis using prim_revolve.m to
%   build rounded joints, torch flames, glowing gems, and floating orbs.
%
%   Inputs:
%     r - Sphere radius
%     n - Number of horizontal segments around the equator (higher = smoother)
%
%   Outputs:
%     V - N-by-3 matrix of 3D vertex coordinates [x, y, z]
%     F - M-by-4 matrix of quadrilateral face indices
%
%   Authors: Abdullahi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Choose vertical ring count (at least 4) and sample latitudes from bottom to top
    m = max(4, round(n / 2));
    p = linspace(-pi/2, pi/2, m + 1);

    % Revolve the semicircular [radius, height] profile around the Z-axis
    [V, F] = prim_revolve([r * cos(p(:)), r * sin(p(:))], n);
end