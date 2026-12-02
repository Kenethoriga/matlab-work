function view_set(ax, S, v, G)
% VIEW_SET  Choose one of four cameras.
%   1 = follow camera behind the explorer, perspective
%   2 = top-down map view, orthographic
%   3 = side view, orthographic
%   4 = showcase orbit around the explorer (360°), perspective
% Authors: <add group member names>

    ch = 1;
    if isfield(G, 'chamber'), ch = G.chamber; end
    fr = 0;
    if isfield(G, 'frame'), fr = G.frame; end

    hideL = false;
    hideR = (v == 3);

    switch v
        case 1
            set(ax, 'CameraViewAngleMode', 'manual');
            set(ax, 'Projection', 'perspective');
            campos(ax, [G.camx, G.camy, 3.4]);
            camtarget(ax, [G.camx, G.camy + 14.5, 1.8]);
            camup(ax, [0 0 1]);
            camva(ax, 58);

        case 2
            set(ax, 'Projection', 'orthographic');
            campos(ax, [0, 6.5, 60]);
            camtarget(ax, [0, 6.5, 0]);
            camup(ax, [0 1 0]);
            set(ax, 'CameraViewAngleMode', 'auto');

        case 3
            set(ax, 'Projection', 'orthographic');
            campos(ax, [60, 6.5, 3]);
            camtarget(ax, [0, 6.5, 3]);
            camup(ax, [0 0 1]);
            set(ax, 'CameraViewAngleMode', 'auto');

        case 4  % Showcase Orbit (360° Inside Every Chamber)
            ang = fr * 0.032;
            R   = 3.9;
            camPos = [G.px + R * sin(ang), G.py - R * cos(ang), 3.4];
            camTgt = [G.px, G.py, 1.35];
            set(ax, 'CameraViewAngleMode', 'manual', ...
                'Projection', 'perspective', ...
                'CameraPosition', camPos, 'CameraTarget', camTgt, ...
                'CameraUpVector', [0 0 1], 'CameraViewAngle', 50);

            if ch == 1
                hideR = camPos(1) >  3.6;
                hideL = camPos(1) < -3.6;
            end
    end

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