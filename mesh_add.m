function M = mesh_add(M, V, F, col, M4)
% MESH_ADD  Add a shape to a mesh so many shapes can be drawn as ONE patch
%           (much faster in MATLAB than hundreds of separate patches).
%
%   Inputs:
%     M    - Mesh struct (start with M = struct('V', [], 'F', [], 'C', []))
%     V, F - Vertices and quad faces of the shape to append
%     col  - RGB colour row vector [r g b] applied to all vertices of the shape
%     M4   - Optional 4x4 transformation matrix applied first (via mtx_*)
%
%   Output:
%     M    - Updated mesh struct with appended vertices, shifted face indices,
%            and vertex colours
%
%   Author:  Ahmed Hussein
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Apply optional placement/rotation/scaling transform before merging
    if nargin > 4 && ~isempty(M4)
        V = mtx_apply(M4, V);
    end

    % Count existing vertices so the new shape's face indices point to its own vertices
    off = size(M.V, 1);

    % Append vertices, offset face indices, and assign per-vertex RGB colour
    M.V = [M.V; V];
    M.F = [M.F; F + off];
    M.C = [M.C; repmat(col, size(V, 1), 1)];
end