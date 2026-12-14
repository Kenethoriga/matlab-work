function [V, F] = prim_cylinder(r, h, n)
% PRIM_CYLINDER  Generate a closed 3D cylinder along the Z-axis, centred at the origin.
%
%   Builds a flat-capped cylinder of radius r and total height h by revolving
%   a 6-point [radius, height] profile around the vertical Z-axis via
%   prim_revolve.m. Duplicate corner points create crisp 90-degree edges at
%   the top and bottom rims (used for pillars, handles, belts, and pedestals).
%
%   Inputs:
%     r - Cylinder radius
%     h - Total cylinder height (spanning from -h/2 to +h/2 along Z)
%     n - Number of circular segments around the perimeter (higher = smoother)
%
%   Outputs:
%     V - N-by-3 matrix of 3D vertex coordinates [x, y, z]
%     F - M-by-4 matrix of quadrilateral face indices
%
%   Authors: Abdullahi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Revolve a closed profile from bottom center -> outer rim -> top center
    [V, F] = prim_revolve([0 -h/2; r -h/2; r -h/2; r h/2; r h/2; 0 h/2], n);
end