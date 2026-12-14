function S = build_chamber2(ax, lite)
% BUILD_CHAMBER2  Build Chamber II: The Inferno (Volcanic Canyon, Molten Chasm,
%                 Sculpted Volcanoes, Baked Vertex Shading & High FPS).
%
%   Constructs the volcanic rift environment featuring a fiery horizon sky dome,
%   a molten magma chasm with winding lava rivers, jagged obsidian canyon cliffs,
%   five sculpted volcanoes with active lava streams and an erupting hero caldera,
%   a stepped obsidian causeway with six ornate iron-and-bronze fire braziers,
%   the Gothic Inferno exit gate with pre-baked 3D vertex shading, the floating
%   lava crystal, and drifting golden embers.
%
%   Inputs:
%     ax   - Target MATLAB 3D axes handle where Chamber II is rendered
%     lite - Logical flag; true uses coarser terrain/cliff grids for faster rendering
%
%   Output:
%     S    - Scene state struct containing graphics handles and rest-pose
%            vertices (V0) for all animated props, eruption jet, flames,
%            gate leaves & Amani
%
%   Authors: Abdullahi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Default to full visual detail when lite argument is omitted
    if nargin < 2, lite = false; end
    S.lite = lite;

    % Configure 3D world bounds, true 1:1:1 aspect ratio, and dark crimson background
    set(ax, 'XLim', [-18 18], 'YLim', [-15 34], 'ZLim', [-2 18], ...
        'DataAspectRatio', [1 1 1], 'Projection', 'perspective', ...
        'Color', [0.10 0.015 0.015], 'Visible', 'off', ...
        'SortMethod', 'depth', 'Clipping', 'off');
    hold(ax, 'on');

    % Six brazier torch positions flanking the obsidian causeway
    TP = [-2.25  1.0 2.50;  2.25  1.0 2.50;
          -2.25  6.0 2.50;  2.25  6.0 2.50;
          -2.25 14.0 2.50;  2.25 14.0 2.50];
    S.TP = TP;

    % Cohesive Obsidian, Bronze, Gold & Molten Magma Palette (RGB values in [0, 1])
    basaltDk  = [0.10 0.032 0.038];
    volcRock  = [0.19 0.052 0.052];
    obsidian  = [0.09 0.068 0.082];
    basaltMd  = [0.17 0.095 0.102];
    stoneTrim = [0.25 0.145 0.140];
    iron      = [0.21 0.175 0.185];
    bronze    = [0.66 0.400 0.170];
    gold      = [0.99 0.800 0.300];
    crimson   = [0.90 0.130 0.030];
    lavaHot   = [1.00 0.460 0.050];
    lavaGold  = [1.00 0.860 0.260];

    %% 1. Atmospheric Fiery Horizon Sky Dome (10x6 Grid)
    % Curved distant backdrop shaded with a warm orange horizon and caldera glow
    [sx, sz] = meshgrid(linspace(-30, 30, 10), linspace(-2, 20, 6));
    sy = 31.0 - 0.012 * (sx.^2);
    tZ = max(0, min(1, (sz + 2) / 22));
    horizonGlow = exp(-((tZ - 0.22) / 0.24).^2);
    calderaGlow = exp(-((sx / 9.0).^2 + ((tZ - 0.25) / 0.22).^2));

    Csky = zeros([size(sx), 3]);
    Csky(:, :, 1) = min(1, 0.14 + 0.72 * horizonGlow + 0.28 * calderaGlow);
    Csky(:, :, 2) = min(1, 0.02 + 0.24 * (horizonGlow.^1.3) + 0.34 * calderaGlow);
    Csky(:, :, 3) = min(1, 0.03 + 0.03 * horizonGlow + 0.06 * calderaGlow);
    S.sky = surf(ax, sx, sy, sz, Csky, 'FaceColor', 'interp', ...
        'EdgeColor', 'none', 'FaceLighting', 'none', 'Clipping', 'off');
    S.ceil = S.sky;

    %% 2. Detailed Molten Lava Chasm & Volcanic Crust Floor
    % Sculpt undulating volcanic banks flanking a winding molten magma river
    step = 1.5 + 0.7 * lite;
    [Xf, Yf] = meshgrid(-22:step:22, -15:step:29);
    absX = abs(Xf);

    bankT = max(0, min(1, (absX - 4.2) / 3.8));
    ridge = 0.38 * sin(Xf * 0.65 + Yf * 0.42) + 0.22 * cos(Xf * 1.1 - Yf * 0.55);
    Zf    = -1.35 + 1.65 * (bankT.^1.25) + 0.28 * max(0, absX - 8.0) + ridge .* bankT;

    % Winding main magma river under the bridge + flanking lava streams & glowing veins
    meander   = 1.45 * sin(Yf * 0.26);
    mainRiver = exp(-(((Xf - meander) / 3.4).^2));
    sideL     = exp(-(((Xf - (-7.2 + 1.3 * sin(Yf * 0.32))) / 1.75).^2));
    sideR     = exp(-(((Xf - ( 7.4 + 1.3 * cos(Yf * 0.29))) / 1.75).^2));
    veins     = 0.35 * max(0, sin(Xf * 0.95) .* cos(Yf * 0.75)) .* (1 - bankT * 0.7);
    lava      = min(1, max(max(mainRiver, max(sideL, sideR)), veins));
    coreHot   = lava.^2.3;

    Cf = zeros([size(Xf), 3]);
    Cf(:, :, 1) = min(1, 0.26 * (1 - lava) + 0.98 * lava);
    Cf(:, :, 2) = min(1, 0.04 * (1 - lava) + 0.32 * lava + 0.50 * coreHot);
    Cf(:, :, 3) = min(1, 0.04 * (1 - lava) + 0.03 * lava + 0.20 * coreHot);

    S.floor = surf(ax, Xf, Yf, Zf, Cf, 'FaceColor', 'interp', ...
        'EdgeColor', 'none', 'FaceLighting', 'none');

    %% 3. Jagged Obsidian Canyon Cliffs (Encloses Left & Right Flanks)
    % Build steep craggy cliff walls on both sides lit from below by molten lava bounce
    nyW = 14 - 4 * lite;
    nzW = 7  - 2 * lite;
    [Yw, Zw] = meshgrid(linspace(-14, 27, nyW), linspace(-1.2, 11.5, nzW));
    wH = max(0, min(1, (Zw + 1.2) / 12.7));
    for sd = [-1 1]
        crag = 1.25 * sin(Yw * 0.34 + sd * 0.8) + 0.75 * cos(Yw * 0.72 - Zw * 0.55) ...
             + 0.42 * sin(Yw * 1.45 + Zw * 1.1);
        Xw = sd * (12.2 + 2.4 * wH + crag);

        lavaBounce = exp(-max(0, Zw + 0.5) / 3.4);
        ridgeLit   = max(0, -sd * sin(Yw * 0.72 - Zw * 0.55));
        Cw = zeros([size(Xw), 3]);
        Cw(:, :, 1) = min(1, 0.11 + 0.46 * lavaBounce + 0.08 * ridgeLit);
        Cw(:, :, 2) = min(1, 0.03 + 0.15 * lavaBounce + 0.03 * ridgeLit);
        Cw(:, :, 3) = min(1, 0.04 + 0.03 * lavaBounce + 0.03 * ridgeLit);

        hW = surf(ax, Xw, Yw, Zw, Cw, 'FaceColor', 'interp', ...
            'EdgeColor', 'none', 'FaceLighting', 'none');
        if sd == -1, S.wallL = hW; else, S.wallR = hW; end
    end

    %% 4. Sculpted Volcanoes & Gothic Foreground Archway (Baked 3D Shading)
    % Combine five volcanoes and the entrance arch into one static mesh with baked lighting
    Bg = empty_mesh();

    % [x, y, baseRadius, height, isCenterHero]
    volcanoes = [
         0.0, 26.2, 8.4, 9.2, 1;   % Center erupting hero caldera
        -8.6, 23.8, 5.6, 7.6, 0;   % Back-left peak
         8.6, 23.8, 5.6, 7.8, 0;   % Back-right peak
       -12.5, 13.5, 4.8, 7.2, 0;   % Mid-left flank volcano
        12.5, 13.8, 4.8, 7.4, 0;   % Mid-right flank volcano
    ];

    for k = 1:size(volcanoes, 1)
        vx = volcanoes(k,1); vy = volcanoes(k,2);
        rad = volcanoes(k,3); hgt = volcanoes(k,4);
        isHero = volcanoes(k,5) > 0;
        cRad = rad * 0.25;
        nSeg = (8 - 2 * lite) + 2 * isHero;

        bodyCol = volcRock;
        if isHero, bodyCol = basaltDk; end

        % Multi-tiered faceted volcanic cone
        prof = [0 0; rad 0; rad*0.72 hgt*0.36; rad*0.44 hgt*0.74; 0 hgt*0.70];
        [Vb, Fb] = prim_revolve(prof, nSeg);
        Bg = mesh_add(Bg, Vb, Fb, bodyCol, mtx_translate(vx, vy, -0.40));

        % Glowing crimson-orange crater rim
        [Vc, Fc] = prim_revolve([0 hgt*0.70; rad*0.44 hgt*0.74; cRad hgt; cRad*0.58 hgt*0.92; 0 hgt*0.88], nSeg);
        Bg = mesh_add(Bg, Vc, Fc, crimson, mtx_translate(vx, vy, -0.40));

        % Molten gold summit pool
        [Vp, Fp] = prim_cylinder(cRad * 0.74, 0.14, max(6, nSeg));
        Bg = mesh_add(Bg, Vp, Fp, lavaGold, mtx_translate(vx, vy, hgt - 0.38));

        % Tapered magma streams nestled flush along the volcano slopes
        if isHero
            angs = [-0.36, 0.0, 0.36];
        elseif vx < 0
            angs = [0.62, 1.18];
        else
            angs = [-0.62, -1.18];
        end
        slopeLen = hypot(rad - cRad, hgt);
        tilt     = atan2(rad - cRad, hgt);
        midR     = 0.5 * (rad + cRad);
        for a = angs
            [Vl, Fl] = prim_box(0.26 + 0.10*isHero, 0.14, slopeLen * 0.88);
            Ml = mtx_translate(vx, vy, -0.35) * mtx_rotz(a) * ...
                 mtx_translate(0, -midR * 0.96, hgt * 0.49) * mtx_rotx(-tilt);
            Bg = mesh_add(Bg, Vl, Fl, lavaHot, Ml);
        end
    end

    % Foreground Spiked Gothic Obsidian Archway (y = 1.4, Clear Sightlines)
    ay = 1.4;
    for sd = [-1 1]
        Bg = add_box(Bg, [sd*3.15 ay 0.35],        [1.25 1.35 0.70], basaltDk);
        Bg = add_box(Bg, [sd*3.15 ay 3.55],        [0.90 1.02 6.20], basaltMd);
        Bg = add_box(Bg, [sd*2.68 ay 3.55],        [0.12 0.14 5.90], gold * 0.92);
        Bg = add_box(Bg, [sd*3.15 ay - 0.52 3.55], [0.14 0.08 5.20], crimson);
        Bg = add_box(Bg, [sd*3.15 ay 6.72],        [1.12 1.22 0.38], stoneTrim);
        [Vs, Fs] = prim_revolve([0 0; 0.38 0; 0.14 1.05; 0 1.65], 4);
        Bg = mesh_add(Bg, Vs, Fs, basaltDk, mtx_translate(sd*3.15, ay, 6.90));
    end
    Bg = add_box(Bg, [-1.58 ay 6.78],        [3.15 0.74 0.48], basaltMd);
    Bg = add_box(Bg, [ 1.58 ay 6.78],        [3.15 0.74 0.48], basaltMd);
    Bg = add_box(Bg, [ 0.00 ay 7.02],        [1.15 0.86 0.78], obsidian);
    Bg = add_box(Bg, [ 0.00 ay - 0.44 7.02], [0.38 0.08 0.38], lavaGold);

    % Pre-bake directional lighting and warm lava underglow into vertex RGBs
    Bg = shade_mesh(Bg, [0.15 0.85 0.55], 1.0);
    S.citadel = mesh_patch(ax, Bg, 'none', 0.0);

    %% 4b. Volcano Eruption Jet & Lava Bombs
    % Create pulsing lava plume and 10 ballistic magma sparks above the hero caldera
    vy = volcanoes(1, 2);
    S.erupt.origin = [0, vy, 8.85];
    [Vj, Fj] = prim_revolve([0 0; 1.15 0; 0.88 2.0; 0.46 3.5; 0 4.2], 5);
    S.erupt.jetV0 = Vj;
    S.erupt.jetH  = patch('Parent', ax, 'Vertices', Vj, 'Faces', Fj, ...
        'FaceColor', lavaHot, 'EdgeColor', lavaGold, 'LineWidth', 0.8, ...
        'FaceLighting', 'none', 'Clipping', 'off');

    nb = 10;
    ang = 2 * pi * mod(sin((1:nb) * 12.9898) * 43758.5453, 1);
    spd = 2.4 + 4.4 * mod(sin((1:nb) * 78.233)  * 43758.5453, 1);
    S.erupt.vx    = spd .* cos(ang);
    S.erupt.vy    = spd .* sin(ang);
    S.erupt.vz    = 6.8 + 4.4 * mod(sin((1:nb) * 37.719) * 43758.5453, 1);
    S.erupt.ph    = 3.0 * mod(sin((1:nb) * 4.1414) * 43758.5453, 1);
    S.erupt.bombs = plot3(ax, zeros(1, nb), vy * ones(1, nb), 8.9 * ones(1, nb), ...
        '.', 'MarkerSize', 9, 'Color', lavaGold);

    % Hidden placeholder handles maintained for update_scene compatibility
    S.erupt.light   = light('Parent', ax, 'Position', [0 vy 11], 'Style', 'local', 'Visible', 'off');
    [Vs, Fs]        = prim_sphere(0.1, 4);
    S.erupt.smokeV0 = Vs;
    S.erupt.smoke   = gobjects(1, 6);
    for k = 1:6
        S.erupt.smoke(k) = patch('Parent', ax, 'Vertices', Vs, 'Faces', Fs, 'Visible', 'off');
    end

    %% 5. Stepped Obsidian Causeway & Detailed Iron Braziers (Baked 3D Shading)
    St = empty_mesh();
    % Main bridge slab + gold bevel trim + glowing central magma rune strip
    St = add_box(St, [0 5.0 -0.14],    [3.92 27.5 0.24], basaltDk);
    St = add_box(St, [0 5.0  0.01],    [3.56 27.5 0.08], obsidian);
    St = add_box(St, [0 5.0  0.055],   [2.90 27.5 0.02], basaltMd);
    St = add_box(St, [-1.84 5.0 0.08], [0.16 27.5 0.16], stoneTrim);
    St = add_box(St, [ 1.84 5.0 0.08], [0.16 27.5 0.16], stoneTrim);
    St = add_box(St, [-1.84 5.0 0.17], [0.08 27.5 0.04], gold * 0.92);
    St = add_box(St, [ 1.84 5.0 0.17], [0.08 27.5 0.04], gold * 0.92);
    St = add_box(St, [0 5.0 0.068],    [0.10 26.8 0.02], lavaHot * 0.90);

    % Heavy bridge support piers & stone curb blocks
    for yp = [-5.0, 2.0, 9.5, 16.0]
        St = add_box(St, [0 yp -0.92], [3.40 0.85 1.55], basaltDk);
        for sd = [-1 1]
            St = add_box(St, [sd*1.84 yp 0.24], [0.24 0.32 0.24], iron);
        end
    end

    % 6 Ornate Iron & Bronze Fire Braziers
    for k = 1:size(TP, 1)
        bx = TP(k, 1); by = TP(k, 2);
        St = add_box(St, [bx by 0.16], [0.64 0.64 0.32], basaltDk);
        St = add_box(St, [bx by 0.36], [0.46 0.46 0.12], stoneTrim);
        St = add_box(St, [bx by 1.24], [0.18 0.18 1.68], iron);
        St = add_box(St, [bx by 1.24], [0.22 0.22 0.14], gold * 0.85);
        St = add_box(St, [bx by 2.12], [0.44 0.44 0.12], bronze);
        St = add_box(St, [bx by 2.28], [0.62 0.62 0.22], bronze);
        St = add_box(St, [bx by 2.38], [0.44 0.44 0.06], lavaHot);
    end

    St = shade_mesh(St, [0.20 0.60 0.75], 0.95);
    S.statics = mesh_patch(ax, St, 'none', 0.0);

    %% 6. 4-Sided Low-Poly Brazier Flames
    % Batch all 6 animated flames into one patch with crimson-to-gold vertex gradient
    [Vflame, Fflame] = prim_revolve([0 -0.06; 0.20 0.06; 0.13 0.30; 0 0.56], 4);
    t = (Vflame(:, 3) - min(Vflame(:, 3))) / max(1e-6, max(Vflame(:, 3)) - min(Vflame(:, 3)));
    Cflame = crimson .* (1 - t) + lavaGold .* t;

    nf = size(TP, 1); nv = size(Vflame, 1); nF = size(Fflame, 1);
    Vall = zeros(nf * nv, 3); Fall = zeros(nf * nF, 4); Call = zeros(nf * nv, 3);
    for k = 1:nf
        Vall((k-1)*nv + (1:nv), :) = Vflame;
        Fall((k-1)*nF + (1:nF), :) = Fflame + (k-1) * nv;
        Call((k-1)*nv + (1:nv), :) = Cflame;
    end
    S.flame.V0 = Vflame; S.flame.n = nf; S.flame.nv = nv;
    S.flame.h = patch('Parent', ax, 'Vertices', Vall, 'Faces', Fall, 'FaceVertexCData', Call, ...
        'FaceColor', 'interp', 'EdgeColor', 'none', 'FaceLighting', 'none', 'Clipping', 'off');

    %% 7. Minimal Lights (2 Total -> Fast Amani Lighting)
    % Because environment meshes use pre-baked vertex shading, only 2 lights are needed
    light('Parent', ax, 'Position', [0 -6 10], 'Style', 'infinite', 'Color', [0.72 0.66 0.74]);
    S.torchLights  = light('Parent', ax, 'Position', [0 4 4], 'Style', 'local', 'Visible', 'off');
    S.gateLight    = light('Parent', ax, 'Position', [0 13.5 2.6], 'Style', 'local', 'Color', [0 0 0]);
    S.crystalLight = S.torchLights;

    %% 8. Glowing Portal & Carved Gothic Inferno Gate (Baked 3D Shading)
    % Glowing golden destination sphere behind the gate at Y = 19.0
    [V, F] = prim_sphere(0.95, 6);
    S.portal = patch('Parent', ax, 'Vertices', mtx_apply(mtx_translate(0, 19.0, 2.3), V), ...
        'Faces', F, 'FaceColor', lavaGold, 'EdgeColor', 'none', ...
        'FaceLighting', 'none', 'Clipping', 'off');

    % Obsidian gate jambs, horned pillar caps, lintel beam, and keystone block
    Fr = empty_mesh();
    for sd = [-1 1]
        Fr = add_box(Fr, [sd*3.02 0 0.25],     [1.24 1.32 0.50], basaltDk);
        Fr = add_box(Fr, [sd*2.98 0 2.75],     [1.04 1.14 5.10], obsidian);
        Fr = add_box(Fr, [sd*2.46 -0.54 2.75], [0.10 0.10 4.80], gold);
        Fr = add_box(Fr, [sd*2.98 -0.58 2.75], [0.15 0.08 4.40], lavaHot);
        Fr = add_box(Fr, [sd*3.52 0 1.85],     [0.34 0.82 3.50], basaltMd);
        [Vh, Fh] = prim_revolve([0 0; 0.42 0; 0.15 0.88; 0 1.42], 4);
        Fr = mesh_add(Fr, Vh, Fh, basaltDk, mtx_translate(sd*3.05, 0, 5.78) * mtx_roty(sd * 0.16));
    end
    Fr = add_box(Fr, [0 0 5.38],     [7.6 1.24 0.92], basaltMd);
    Fr = add_box(Fr, [0 -0.60 4.96], [7.2 0.12 0.12], gold);
    Fr = add_box(Fr, [0 -0.62 5.78], [7.8 0.12 0.10], lavaGold);
    Fr = add_box(Fr, [0 -0.62 5.38], [1.18 0.14 1.06], basaltDk);

    Fr = shade_mesh(Fr, [0.15 -0.65 0.72], 0.85);
    S.gate.frame.V0 = Fr.V;
    S.gate.frame.h  = mesh_patch(ax, struct('V', mtx_apply(mtx_translate(0,10,0), Fr.V), ...
        'F', Fr.F, 'C', Fr.C), 'none', 0.0);

    % Crucible Sunburst Medallion mounted on the lintel keystone
    [V, F] = prim_cylinder(0.44, 0.10, 12);
    V = mtx_apply(mtx_translate(0, -0.72, 5.38) * mtx_rotx(pi/2), V);
    S.rune = patch('Parent', ax, 'Vertices', mtx_apply(mtx_translate(0,10,0), V), 'Faces', F, ...
        'FaceColor', lavaHot, 'EdgeColor', lavaGold, 'LineWidth', 1.4, ...
        'FaceLighting', 'none', 'Clipping', 'off');

    % Left and right hinged iron gate leaves and sliding gold locking bolts
    for side = {'L', 'R'}
        sd = 1; if side{1} == 'L', sd = -1; end
        Lf = empty_mesh();
        Lf = add_box(Lf, [sd*1.25 0 2.45],     [2.44 0.30 4.80], iron);
        Lf = add_box(Lf, [sd*1.25 -0.16 2.45], [2.16 0.06 0.24], stoneTrim);
        Lf = add_box(Lf, [sd*1.25 -0.17 3.62], [1.88 0.08 1.48], lavaHot);
        Lf = add_box(Lf, [sd*1.25 -0.19 3.62], [1.68 0.08 1.30], obsidian);
        Lf = add_box(Lf, [sd*1.25 -0.17 1.28], [1.88 0.08 1.44], crimson);
        Lf = add_box(Lf, [sd*1.25 -0.19 1.28], [1.68 0.08 1.26], obsidian);
        Lf = add_box(Lf, [sd*0.08 -0.22 2.45], [0.12 0.10 4.70], gold);
        Lf = shade_mesh(Lf, [0.15 -0.65 0.72], 0.75);
        S.gate.(['leaf' side{1}]).V0 = Lf.V;
        S.gate.(['leaf' side{1}]).h  = mesh_patch(ax, Lf, 'none', 0.0);

        Bt = empty_mesh();
        Bt = add_box(Bt, [sd*0.40 -0.34 2.45], [0.94 0.16 0.18], gold);
        Bt = shade_mesh(Bt, [0.15 -0.65 0.72], 0.60);
        S.gate.(['bolt' side{1}]).V0 = Bt.V;
        S.gate.(['bolt' side{1}]).h  = mesh_patch(ax, Bt, 'none', 0.0);
    end

    %% 9. Hidden Panel Compatibility, Floating Crystal, Explorer & Embers
    % Hidden text handles maintained for uniform draw_frame compatibility
    S.panelText = gobjects(1, 4);
    for k = 1:4
        S.panelText(k) = text(ax, 2.55, 4.28, 2.70, '', 'Visible', 'off');
    end

    % Spinning molten crystal hovering above the riddle sign area
    [V, F] = prim_crystal(0.45, 0.45, 0.88);
    S.crystal.V0 = V;
    S.crystal.h  = patch('Parent', ax, 'Vertices', V, 'Faces', F, 'FaceColor', lavaHot, ...
        'EdgeColor', lavaGold, 'LineWidth', 1.2, 'FaceLighting', 'none', 'Clipping', 'off');

    % Build the articulated hero explorer Amani
    S = build_explorer(ax, S);

    % 14 rising golden embers animated by update_scene.m
    ne = 14;
    S.ember.x0 = -7 + 14 * mod(sin((1:ne) * 12.9898) * 43758.5453, 1);
    S.ember.y0 = -8 + 28 * mod(sin((1:ne) * 78.233)  * 43758.5453, 1);
    S.ember.z0 =  7      * mod(sin((1:ne) * 37.719)  * 43758.5453, 1);
    S.ember.ph = 6.28    * mod(sin((1:ne) * 4.1414)  * 43758.5453, 1);
    S.ember.h  = plot3(ax, S.ember.x0, S.ember.y0, S.ember.z0, '.', 'Color', lavaGold, 'MarkerSize', 7.5);

    % Hidden halo handle maintained for uniform scene struct layout across chambers
    [V, F] = prim_sphere(0.1, 4);
    S.halo.V0 = V; S.halo.nv = size(V, 1);
    S.halo.h  = patch('Parent', ax, 'Vertices', repmat(V, nf, 1), 'Faces', F, 'Visible', 'off');
end

%% Local Mesh Helpers
function M = empty_mesh()
% EMPTY_MESH  Return an empty mesh struct ready for mesh_add calls.
    M = struct('V', [], 'F', [], 'C', []);
end

function M = add_box(M, c, sz, col)
% ADD_BOX  Create a box of size sz=[dx dy dz], translate to center c, and append to M.
    [V, F] = prim_box(sz(1), sz(2), sz(3));
    M = mesh_add(M, V, F, col, mtx_translate(c(1), c(2), c(3)));
end

function M = shade_mesh(M, lightDir, lavaStrength)
% SHADE_MESH  Pre-bake 3D directional highlights & molten lava underglow into vertex RGB.
    if isempty(M.V) || size(M.C, 1) ~= size(M.V, 1), return; end

    % Compute face normals from the first three vertices of each polygon
    v1 = M.V(M.F(:,1), :);
    v2 = M.V(M.F(:,2), :);
    v3 = M.V(M.F(:,3), :);
    fn = cross(v2 - v1, v3 - v1, 2);
    fn = fn ./ (sqrt(sum(fn.^2, 2)) + 1e-8);

    % Average connected face normals onto each vertex
    nv = size(M.V, 1);
    vn = zeros(nv, 3);
    for c = 1:size(M.F, 2)
        idx = M.F(:, c);
        vn(:,1) = vn(:,1) + accumarray(idx, fn(:,1), [nv, 1]);
        vn(:,2) = vn(:,2) + accumarray(idx, fn(:,2), [nv, 1]);
        vn(:,3) = vn(:,3) + accumarray(idx, fn(:,3), [nv, 1]);
    end
    vn = vn ./ (sqrt(sum(vn.^2, 2)) + 1e-8);

    % Combine directional key light with soft overhead ambient fill
    ld = lightDir(:) / (norm(lightDir) + 1e-8);
    diff    = max(0, vn * ld);
    topFill = 0.5 + 0.5 * vn(:,3);
    shade   = 0.52 + 0.48 * diff + 0.14 * topFill;

    % Add warm orange-red bounce light on downward-facing surfaces close to the lava
    nearLava = exp(-max(0, M.V(:,3)) / 3.4);
    under    = max(0, 0.35 - 0.65 * vn(:,3)) .* nearLava;

    C = M.C .* shade;
    C(:,1) = C(:,1) + lavaStrength * (0.26 * under + 0.05 * nearLava);
    C(:,2) = C(:,2) + lavaStrength * (0.08 * under + 0.02 * nearLava);
    M.C = max(0, min(1, C));
end