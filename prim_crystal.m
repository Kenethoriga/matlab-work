function [V, F] = prim_crystal(rx, ry, rz)
% PRIM_CRYSTAL  Generate a faceted 3D octahedron (diamond) with separate vertices per face.
%
%   Builds an 8-sided diamond crystal stretched to radii (rx, ry, rz) along
%   the X, Y, and Z axes. Each triangular face receives its own unshared set
%   of 3 vertices (24 vertices total across 8 faces) so flat shading creates
%   crisp, gem-like facets (used for Chamber IV's cyan spires, floating gems,
%   and the Crystal of Zero).
%
%   Inputs:
%     rx - Half-width radius along the X-axis
%     ry - Half-depth radius along the Y-axis
%     rz - Half-height radius along the Z-axis
%
%   Outputs:
%     V  - 24-by-3 matrix of 3D vertex coordinates [x, y, z] (unshared per face)
%     F  - 8-by-3 matrix of triangular face indices
%
%   Authors: Abdullahi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Define the 6 outer diamond tips (+/-X, +/-Y, +/-Z) scaled by (rx, ry, rz)
    B = [1 0 0; -1 0 0; 0 1 0; 0 -1 0; 0 0 1; 0 0 -1] .* repmat([rx ry rz], 6, 1);

    % Define the 8 triangular faces (4 upper pyramid faces + 4 lower pyramid faces)
    T = [5 1 3; 5 3 2; 5 2 4; 5 4 1; 6 3 1; 6 2 3; 6 4 2; 6 1 4];

    % Duplicate vertices per face (24 total) so each facet gets sharp flat lighting
    V = B(reshape(T.', 1, []), :);
    F = reshape(1:24, 3, 8).';
end