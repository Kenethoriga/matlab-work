function [V, F] = prim_capsule(r, len, n)
% PRIM_CAPSULE  Generate a smooth 3D rounded capsule along the vertical Z-axis
%               (a cylinder of length len capped with a half-sphere on each end).
%
%   Builds pill-shaped limb segments of total height (len + 2*r) centred at
%   the origin by tracing bottom and top quarter-circle arcs around a straight
%   middle shaft and sweeping the profile 360 degrees via prim_revolve.m
%   (used for Amani's torso, thighs, shins, arms, and ponytail).
%
%   Inputs:
%     r   - Capsule radius (and radius of both hemispherical end caps)
%     len - Length of the straight cylindrical middle section
%     n   - Number of circular segments around the perimeter (higher = smoother)
%
%   Outputs:
%     V   - N-by-3 matrix of 3D vertex coordinates [x, y, z]
%     F   - M-by-4 matrix of quadrilateral face indices
%
%   Authors: Abdullahi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Sample angles for the bottom hemisphere (-pi/2 to 0) and top hemisphere (0 to +pi/2)
    p = linspace(-pi/2, 0, 5);
    q = linspace(0, pi/2, 5);

    % Combine bottom dome, vertical cylinder wall, and top dome into one [radius, z] profile
    rz = [r * cos(p(:)), -len/2 + r * sin(p(:)); ...
          r * cos(q(:)),  len/2 + r * sin(q(:))];

    % Revolve the profile around the Z-axis to produce vertices V and quad faces F
    [V, F] = prim_revolve(rz, n);
end