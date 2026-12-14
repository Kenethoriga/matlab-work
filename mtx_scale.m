function M = mtx_scale(sx, sy, sz)
% MTX_SCALE  Create a 4x4 scaling matrix to resize a 3D shape along X, Y, and Z.
%
%   Stretches or shrinks 3D vertex coordinates around the origin by independent
%   scale factors along each axis before placing the shape into a chamber.
%
%   Inputs:
%     sx - Scale factor along the X-axis (width)
%     sy - Scale factor along the Y-axis (depth)
%     sz - Scale factor along the Z-axis (height)
%
%   Output:
%     M  - 4-by-4 diagonal scaling transformation matrix
%
%   Authors: Mohamed Abdi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Build the 4x4 diagonal scaling matrix
    M = [sx 0 0 0; 0 sy 0 0; 0 0 sz 0; 0 0 0 1];
end