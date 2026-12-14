function view_set(ax, S, v, G)
% VIEW_SET  Configure the active 3D camera mode and wall/ceiling visibility.
%
%   Switches the 3D axes between four distinct viewing angles while
%   automatically hiding obstructing ceilings or side walls so the
%   explorer (Amani) and exit gate remain clearly visible.
%
%   Camera Modes:
%     1 = Follow camera behind the explorer (perspective)
%     2 = Top-down map view (orthographic)
%     3 = Side view (orthographic)
%     4 = Showcase orbit around the explorer in 360° (perspective)
%
%   Inputs:
%     ax - Target MATLAB 3D axes handle
%     S  - Scene struct containing ceiling (S.ceil) and side wall (S.wallL, S.wallR) handles
%     v  - Active camera mode index (1..4)
%     G  - Master game state struct containing explorer position, camera smoothing & frame count
%
%   Authors: Mohamed Abdi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Read current chamber number and animation frame counter from game state
    ch = 1;
    if isfield(G, 'chamber'), ch = G.chamber; end
    fr = 0;
    if isfield(G, 'frame'), fr = G.frame; end

    % By default keep both side walls visible, except hide right wall in side view (v == 3)
    hideL = false;
    hideR = (v == 3);

    %% 1. Position Camera & Set Projection Mode
    switch v
        case 1  % Follow Camera (Perspective)
            % Tracks smoothly behind and slightly above Amani looking down the chamber
            set(ax, 'CameraViewAngleMode', 'manual');
            set(ax, 'Projection', 'perspective');
            campos(ax, [G.camx, G.camy, 3.4]);
            camtarget(ax, [G.camx, G.camy + 14.5, 1.8]);
            camup(ax, [0 0 1]);
            camva(ax, 58);

        case 2  % Top-Down Map View (Orthographic)
            % Looks straight down from above so the entire chamber layout is visible
            set(ax, 'Projection', 'orthographic');
            campos(ax, [0, 6.5, 60]);
            camtarget(ax, [0, 6.5, 0]);
            camup(ax, [0 1 0]);
            set(ax, 'CameraViewAngleMode', 'auto');

        case 3  % Side View (Orthographic)
            % Looks horizontally across the chamber from the right side
            set(ax, 'Projection', 'orthographic');
            campos(ax, [60, 6.5, 3]);
            camtarget(ax, [0, 6.5, 3]);
            camup(ax, [0 0 1]);
            set(ax, 'CameraViewAngleMode', 'auto');

        case 4  % Showcase Orbit (360° Perspective Around Explorer)
            % Circles continuously around Amani's current position at radius R
            ang = fr * 0.032;
            R   = 3.9;
            camPos = [G.px + R * sin(ang), G.py - R * cos(ang), 3.4];
            camTgt = [G.px, G.py, 1.35];
            set(ax, 'CameraViewAngleMode', 'manual', ...
                'Projection', 'perspective', ...
                'CameraPosition', camPos, 'CameraTarget', camTgt, ...
                'CameraUpVector', [0 0 1], 'CameraViewAngle', 50);

            % In Chamber I, hide left/right walls when the orbiting camera swings outside them
            if ch == 1
                hideR = camPos(1) >  3.6;
                hideL = camPos(1) < -3.6;
            end
    end

    %% 2. Toggle Ceiling & Side-Wall Visibility to Prevent Camera Occlusion
    % Show ceiling only in perspective modes (1 and 4); hide in orthographic map/side views
    vis = {'off', 'on'};
    if isfield(S, 'ceil') && ~isempty(S.ceil) && all(ishandle(S.ceil))
        set(S.ceil, 'Visible', vis{(v == 1 || v == 4) + 1});
    end
    if isfield(S, 'wallL') && ~isempty(S.wallL) && all(ishandle(S.wallL))
        set(S.wallL, 'Visible', vis{(~hideL) + 1});
    end
    if isfield(S, 'wallR') && ~isempty(S.wallR) && all(ishandle(S.wallR))
        set(S.wallR, 'Visible', vis{(~hideR) + 1});
    end
end