function [V, F] = prim_box(w, d, h)
% PRIM_BOX  Generate a 3D rectangular box centred on the origin.
%
%   Builds a solid 6-sided box of width w, depth d, and height h. Each of the
%   six faces receives its own separate set of 4 corner vertices (24 vertices
%   total) so flat lighting stays crisp along every 90-degree edge rather than
%   smearing across corners (used for temple blocks, pillars, stairs, gates,
%   and vest/backpack panels).
%
%   Inputs:
%     w - Box width along the X-axis
%     d - Box depth along the Y-axis
%     h - Box height along the Z-axis
%
%   Outputs:
%     V - 24-by-3 matrix of 3D vertex coordinates [x, y, z] (unshared per face)
%     F - 6-by-4 matrix of quadrilateral face indices
%
%   Authors: Abdullahi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Compute the 8 outer corner positions of a unit cube and scale by [w, d, h]
    c = [-1 -1 -1; 1 -1 -1; 1 1 -1; -1 1 -1; -1 -1 1; 1 -1 1; 1 1 1; -1 1 1] / 2;
    c = c .* repmat([w d h], 8, 1);

    % Define the 6 quad faces (bottom, top, front, back, left, right)
    idx = [1 4 3 2; 5 6 7 8; 1 2 6 5; 3 4 8 7; 1 5 8 4; 2 3 7 6];

    % Duplicate corner vertices per face (24 total) so each side lights cleanly
    V = c(reshape(idx.', 1, []), :);
    F = reshape(1:24, 4, 6).';
end