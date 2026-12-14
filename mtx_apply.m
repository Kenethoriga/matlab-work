function P = mtx_apply(M, V)
% MTX_APPLY  Apply a 4x4 transformation matrix M to a list of 3D points V.
%
%   Moves, rotates, or resizes every 3D point in V at once using the 4x4
%   transformation matrix built by mtx_translate, mtx_rotx/y/z, or mtx_scale.
%
%   Inputs:
%     M - 4-by-4 transformation matrix
%     V - N-by-3 matrix of 3D vertex coordinates [x, y, z]
%
%   Output:
%     P - N-by-3 matrix of transformed 3D coordinates [x, y, z]
%
%   Authors: Mohamed Abdi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Add a fourth column of 1s so translations and rotations apply together
    n = size(V, 1);
    H = [V, ones(n, 1)] * M.';

    % Convert back to standard 3D [x, y, z] coordinates
    P = H(:, 1:3) ./ H(:, 4);
end