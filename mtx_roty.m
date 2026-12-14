function M = mtx_roty(a)
% MTX_ROTY  Create a 4x4 rotation matrix around the Y-axis by angle a (in radians).
%
%   Tilts 3D shapes forward or backward around the Y-axis before placing them
%   into a chamber (such as angling crystal clusters or rocky surfaces).
%
%   Input:
%     a - Rotation angle in radians
%
%   Output:
%     M - 4-by-4 rotation transformation matrix
%
%   Authors: Mohamed Abdi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Precompute cosine and sine of the rotation angle
    c = cos(a);
    s = sin(a);

    % Build the 4x4 Y-axis rotation matrix
    M = [c 0 s 0; 0 1 0 0; -s 0 c 0; 0 0 0 1];
end