function M = mtx_rotx(a)
% MTX_ROTX  Create a 4x4 rotation matrix around the X-axis by angle a (in radians).
%
%   Tilts or swings 3D shapes forward and backward around the horizontal X-axis
%   (used to swing Amani's arms and legs during her walking cycle, tilt the
%   planet rings in Chamber III, and angle lava streams down volcano slopes).
%
%   Input:
%     a - Rotation angle in radians
%
%   Output:
%     M - 4-by-4 X-axis rotation transformation matrix
%
%   Authors: Mohamed Abdi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Precompute cosine and sine of the rotation angle
    c = cos(a);
    s = sin(a);

    % Build the 4x4 X-axis rotation matrix
    M = [1 0 0 0; 0 c -s 0; 0 s c 0; 0 0 0 1];
end