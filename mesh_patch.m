function h = mesh_patch(ax, M, lighting, spec)
% MESH_PATCH  Render a combined 3D mesh struct as a single fast MATLAB patch.
%
%   Takes a merged chamber or object mesh struct and draws it inside the
%   target 3D axes with smooth color interpolation, lighting, and surface
%   reflections.
%
%   Inputs:
%     ax       - Target MATLAB axes handle where the 3D scene is displayed
%     M        - Mesh struct with fields:
%                  M.V (N-by-3 vertex coordinates)
%                  M.F (K-by-3 or K-by-4 face index matrix)
%                  M.C (N-by-3 per-vertex RGB color values)
%     lighting - Shading mode string (e.g., 'gouraud' or 'flat')
%     spec     - Specular highlight strength (0 to 1; higher = shinier)
%
%   Output:
%     h        - Graphics handle to the created MATLAB patch object
%
%   Author:    Ahmed Hussein
%   Course:    3D Computer Graphics & Interactive Simulation
%   Project:   Amani: 3D Chamber Adventure
%   Date:      December 2026

    % Draw the entire combined mesh as one patch object for smooth FPS
    h = patch('Parent', ax, ...
        'Vertices',         M.V, ...          % 3D corner coordinates
        'Faces',            M.F, ...          % Triangle/quad face connections
        'FaceVertexCData',  M.C, ...          % Pre-baked RGB vertex colors
        'FaceColor',        'interp', ...     % Smoothly blend colors across faces
        'EdgeColor',        'none', ...       % Hide wireframe edges for clean look
        'FaceLighting',     lighting, ...     % Apply Gouraud/flat surface shading
        'AmbientStrength',  0.40, ...         % Base ambient light visibility
        'DiffuseStrength',  0.88, ...         % Directional light scattering
        'SpecularStrength', spec, ...         % Surface shine (e.g., crystals vs. stone)
        'SpecularExponent', 22, ...           % Sharpness of light highlights
        'BackFaceLighting', 'reverselit', ... % Keep inner/back faces properly lit
        'Clipping',         'off');           % Prevent walls/objects clipping near camera
end