function M = mtx_rotz(a)
% MTX_ROTZ  Create a 4x4 rotation matrix around the vertical Z-axis by angle a (in radians).
%
%   Turns 3D objects left or right around the vertical Z-axis (used for
%   Amani's walking facing direction, swinging chamber gates open on their
%   hinges, and rotating floating crystals).
%
%   Input:
%     a - Rotation angle in radians (counter-clockwise when viewed from above)
%
%   Output:
%     M - 4-by-4 Z-axis rotation transformation matrix
%
%   Authors: Mohamed Abdi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Precompute cosine and sine of the rotation angle
    c = cos(a);
    s = sin(a);

    % Build the 4x4 Z-axis rotation matrix
    M = [c -s 0 0; s c 0 0; 0 0 1 0; 0 0 0 1];
end