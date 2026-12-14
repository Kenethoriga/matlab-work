function M = mtx_translate(tx, ty, tz)
% MTX_TRANSLATE  Create a 4x4 translation matrix to move a 3D object by (tx, ty, tz).
%
%   Shifts 3D vertex coordinates to a target position in the chamber along the
%   X (left/right), Y (forward/backward), and Z (up/down) axes before or after
%   rotation and scaling.
%
%   Inputs:
%     tx - Translation distance along the X-axis
%     ty - Translation distance along the Y-axis
%     tz - Translation distance along the Z-axis
%
%   Output:
%     M  - 4-by-4 translation transformation matrix
%
%   Authors: Mohamed Abdi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Build the 4x4 homogeneous translation matrix
    M = [1 0 0 tx; 0 1 0 ty; 0 0 1 tz; 0 0 0 1];
end