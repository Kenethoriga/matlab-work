function S = build_chamber2(ax, lite)
% BUILD_CHAMBER2  Chamber II: The Inferno (Red Volcanic Ground, 7 Flanking &
%                 Horizon Volcanoes, Gothic Obsidian Arch & Ultra-Light FPS).

    if nargin < 2, lite = false; end
    S.lite = lite;

    set(ax, 'XLim', [-18 18], 'YLim', [-14 34], 'ZLim', [-2 18], ...
        'DataAspectRatio', [1 1 1], 'Projection', 'perspective', ...
        'Color', [0.14 0.015 0.015], 'Visible', 'off', ...
        'SortMethod', 'depth', 'Clipping', 'off');
    hold(ax, 'on');

    TP = [-2.25  1.0 2.50;  2.25  1.0 2.50;
          -2.25  6.0 2.50;  2.25  6.0 2.50;
          -2.25 14.0 2.50;  2.25 14.0 2.50];
    S.TP = TP;

    % Palette (Dark Obsidian Architecture Contrasted Against Red Ground)
    basaltDk  = [0.12 0.030 0.035];
    volcRock  = [0.24 0.050 0.045];
    obsidian  = [0.10 0.065 0.075];
    basaltMd  = [0.16 0.080 0.085];
    iron      = [0.22 0.175 0.180];
    bronze    = [0.64 0.380 0.160];
    gold      = [0.98 0.780 0.280];
    crimson   = [0.92 0.120 0.025];
    lavaHot   = [1.00 0.480 0.050];
    lavaGold  = [1.00 0.840 0.220];

    %% 1. Fiery Crimson-to-Amber Sky Backdrop (6x4 Grid)
    [sx, sz] = meshgrid(linspace(-28, 28, 6), linspace(-2, 19, 4));
    sy = 27.5 - 0.014 * (sx.^2);
    tZ = max(0, min(1, (sz + 2) / 21));
    horizonGlow = exp(-((tZ - 0.24) / 0.28).^2);
    calderaGlow = exp(-((sx / 9.5).^2 + ((tZ - 0.26) / 0.24).^2));

    Csky = zeros([size(sx), 3]);
    Csky(:, :, 1) = min(1, 0.22 + 0.68 * horizonGlow + 0.25 * calderaGlow);
    Csky(:, :, 2) = min(1, 0.03 + 0.22 * (horizonGlow.^1.4) + 0.30 * calderaGlow);
    Csky(:, :, 3) = min(1, 0.04 + 0.03 * horizonGlow + 0.05 * calderaGlow);
    S.sky = surf(ax, sx, sy, sz, Csky, 'FaceColor', 'interp', ...
        'EdgeColor', 'none', 'FaceLighting', 'none', 'Clipping', 'off');

    S.ceil  = S.sky;
    S.wallL = gobjects(0);
    S.wallR = gobjects(0);

    %% 2. Red Volcanic Ground & Glowing Magma Channels (Coarse Grid)
    step = 3.5 + 1.0 * lite;
    [Xf, Yf] = meshgrid(-22:step:22, -12:step:26);
    absX = abs(Xf);

    bankT = max(0, min(1, (absX - 4.4) / 3.4));
    hills = 0.45 * sin(Xf * 0.52 + Yf * 0.34);
    Zf    = -1.35 + 1.75 * (bankT.^1.2) + 0.15 * max(0, absX - 7.5) + hills .* bankT;

    % Winding bright magma streams cutting through a deep red volcanic crust
    meander   = 1.6 * sin(Yf * 0.24);
    mainRiver = exp(-(((Xf - meander) / 4.2).^2));
    sideL     = exp(-(((Xf - (-8.8 + 1.8 * sin(Yf * 0.28))) / 2.2).^2));
    sideR     = exp(-(((Xf - ( 9.0 + 1.8 * cos(Yf * 0.25))) / 2.2).^2));
    lava      = min(1, max(mainRiver, max(sideL, sideR)));
    coreHot   = lava.^2.2;

    % Rich crimson-red base ground + bright orange-gold magma rivers
    Cf = zeros([size(Xf), 3]);
    Cf(:, :, 1) = min(1, 0.54 * (1 - lava) + 0.98 * lava);
    Cf(:, :, 2) = min(1, 0.05 * (1 - lava) + 0.30 * lava + 0.48 * coreHot);
    Cf(:, :, 3) = min(1, 0.03 * (1 - lava) + 0.03 * lava + 0.16 * coreHot);

    S.floor = surf(ax, Xf, Yf, Zf, Cf, 'FaceColor', 'interp', ...
        'EdgeColor', 'none', 'FaceLighting', 'none');

    %% 3. 7 Volcano Mountains (Horizon Range + Left & Right Side Volcanoes)
    Bg = empty_mesh();

    % [x, y, baseRadius, height, isCenterHero]
    volcanoes = [
         0.0, 23.4, 7.6, 8.2, 1;   % Center erupting caldera
        -8.2, 21.2, 5.0, 7.0, 0;   % Back-left volcano
         8.2, 21.2, 5.0, 7.2, 0;   % Back-right volcano
       -11.4, 12.2, 4.6, 7.2, 0;   % Mid-left side volcano
        11.4, 12.5, 4.6, 7.4, 0;   % Mid-right side volcano
       -10.8,  2.5, 4.2, 6.4, 0;   % Front-left side volcano
        10.8,  2.8, 4.2, 6.6, 0;   % Front-right side volcano
    ];

    for k = 1:size(volcanoes, 1)
        vx = volcanoes(k,1); vy = volcanoes(k,2);
        rad = volcanoes(k,3); hgt = volcanoes(k,4);
        isHero = volcanoes(k,5) > 0;
        cRad = rad * 0.28;
        nSeg = 5 + isHero;

        bodyCol = volcRock;
        if isHero, bodyCol = basaltDk; end

        % Faceted volcanic cone
        [Vb, Fb] = prim_revolve([0 0; rad 0; rad*0.48 hgt*0.72; 0 hgt*0.68], nSeg);
        Bg = mesh_add(Bg, Vb, Fb, bodyCol, mtx_translate(vx, vy, -0.35));

        % Red-hot crater rim
        [Vc, Fc] = prim_revolve([0 hgt*0.70; rad*0.48 hgt*0.72; cRad hgt; cRad*0.55 hgt*0.94; 0 hgt*0.90], nSeg);
        Bg = mesh_add(Bg, Vc, Fc, crimson, mtx_translate(vx, vy, -0.35));

        % Molten summit pool
        [Vp, Fp] = prim_cylinder(cRad * 0.76, 0.14, 6);
        Bg = mesh_add(Bg, Vp, Fp, lavaGold, mtx_translate(vx, vy, hgt - 0.35));

        % Lava streams angled toward the bridge so side volcanoes show magma flows
        if isHero
            angs = [-0.42, 0.0, 0.42];
        elseif vx < 0
            angs = [0.65, 1.25];    % Flow down the inner right-facing slope
        else
            angs = [-0.65, -1.25];  % Flow down the inner left-facing slope
        end
        slopeLen = hypot(rad - cRad, hgt);
        tilt     = atan2(rad - cRad, hgt);
        midR     = 0.5 * (rad + cRad);
        for a = angs
            [Vl, Fl] = prim_box(0.34 + 0.12*isHero, 0.22, slopeLen * 0.90);
            Ml = mtx_translate(vx, vy, -0.3) * mtx_rotz(a) * ...
                 mtx_translate(0, -midR * 0.94, hgt * 0.48) * mtx_rotx(-tilt);
            Bg = mesh_add(Bg, Vl, Fl, lavaHot, Ml);
        end
    end

    % Foreground Spiked Gothic Obsidian Archway (y = 2.0)
    ay = 2.0;
    for sd = [-1 1]
        Bg = add_box(Bg, [sd*3.35 ay 2.8], [0.92 1.05 8.4], basaltMd);
        Bg = add_box(Bg, [sd*2.88 ay 3.4], [0.12 0.14 6.8], gold * 0.90);
        Bg = add_box(Bg, [sd*3.35 ay - 0.54 3.4], [0.16 0.08 6.2], crimson);
        [Vs, Fs] = prim_revolve([0 0; 0.42 0; 0.16 1.1; 0 1.7], 4);
        Bg = mesh_add(Bg, Vs, Fs, basaltDk, mtx_translate(sd*3.35, ay, 7.0));
    end
    Bg = add_box(Bg, [-1.65 ay 7.15], [3.50 0.72 0.52], basaltMd);
    Bg = add_box(Bg, [ 1.65 ay 7.15], [3.50 0.72 0.52], basaltMd);
    Bg = add_box(Bg, [ 0.00 ay 7.42], [1.20 0.84 0.76], obsidian);
    Bg = add_box(Bg, [ 0.00 ay - 0.44 7.42], [0.42 0.08 0.42], lavaGold);

    S.citadel = mesh_patch(ax, Bg, 'none', 0.0);

    %% 3b. Lightweight Volcano Eruption Jet & Lava Bombs
    vy = volcanoes(1, 2);
    S.erupt.origin = [0, vy, 7.9];
    [Vj, Fj] = prim_revolve([0 0; 1.10 0; 0.85 1.8; 0.45 3.2; 0 3.8], 4);
    S.erupt.jetV0 = Vj;
    S.erupt.jetH  = patch('Parent', ax, 'Vertices', Vj, 'Faces', Fj, ...
        'FaceColor', lavaHot, 'EdgeColor', lavaGold, 'LineWidth', 0.8, ...
        'FaceLighting', 'none', 'Clipping', 'off');

    nb = 10;
    ang = 2 * pi * mod(sin((1:nb) * 12.9898) * 43758.5453, 1);
    spd = 2.4 + 4.4 * mod(sin((1:nb) * 78.233)  * 43758.5453, 1);
    S.erupt.vx    = spd .* cos(ang);
    S.erupt.vy    = spd .* sin(ang);
    S.erupt.vz    = 6.5 + 4.4 * mod(sin((1:nb) * 37.719) * 43758.5453, 1);
    S.erupt.ph    = 3.0 * mod(sin((1:nb) * 4.1414) * 43758.5453, 1);
    S.erupt.bombs = plot3(ax, zeros(1, nb), vy * ones(1, nb), 8.0 * ones(1, nb), ...
        '.', 'MarkerSize', 9, 'Color', lavaGold);

    S.erupt.light   = light('Parent', ax, 'Position', [0 vy 10], 'Style', 'local', 'Visible', 'off');
    [Vs, Fs]        = prim_sphere(0.1, 4);
    S.erupt.smokeV0 = Vs;
    S.erupt.smoke   = gobjects(1, 6);
    for k = 1:6
        S.erupt.smoke(k) = patch('Parent', ax, 'Vertices', Vs, 'Faces', Fs, 'Visible', 'off');
    end

    %% 4. Unlit Obsidian Bridge & Iron Braziers (Zero Shader Overhead)
    St = empty_mesh();
    St = add_box(St, [0 5.0 -0.10],    [3.80 26.5 0.22], obsidian);
    St = add_box(St, [0 5.0  0.03],    [3.48 26.5 0.06], basaltMd);
    St = add_box(St, [-1.80 5.0 0.08], [0.14 26.5 0.14], iron);
    St = add_box(St, [ 1.80 5.0 0.08], [0.14 26.5 0.14], iron);
    St = add_box(St, [-1.80 5.0 0.16], [0.08 26.5 0.04], gold * 0.90);
    St = add_box(St, [ 1.80 5.0 0.16], [0.08 26.5 0.04], gold * 0.90);
    St = add_box(St, [0 5.0 0.062],    [0.12 26.0 0.02], lavaHot * 0.85);
    for yp = [-3.0, 12.5]
        St = add_box(St, [0 yp -0.85], [3.20 0.85 1.45], basaltDk);
    end

    for k = 1:size(TP, 1)
        bx = TP(k, 1); by = TP(k, 2);
        St = add_box(St, [bx by 0.16], [0.58 0.58 0.32], obsidian);
        St = add_box(St, [bx by 1.25], [0.16 0.16 1.90], iron);
        St = add_box(St, [bx by 2.26], [0.56 0.56 0.22], bronze);
    end
    S.statics = mesh_patch(ax, St, 'none', 0.0);

    %% 5. 4-Sided Low-Poly Brazier Flames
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

    %% 6. Minimal Lights (2 Total -> Fast Amani Lighting)
    light('Parent', ax, 'Position', [0 -6 10], 'Style', 'infinite', 'Color', [0.65 0.62 0.72]);
    S.torchLights  = light('Parent', ax, 'Position', [0 4 4], 'Style', 'local', 'Visible', 'off');
    S.gateLight    = light('Parent', ax, 'Position', [0 13.5 2.6], 'Style', 'local', 'Color', [0 0 0]);
    S.crystalLight = S.torchLights;

    %% 7. Glowing Portal & Unlit Gothic Inferno Gate
    [V, F] = prim_sphere(0.92, 6);
    S.portal = patch('Parent', ax, 'Vertices', mtx_apply(mtx_translate(0, 18.5, 2.3), V), ...
        'Faces', F, 'FaceColor', lavaGold, 'EdgeColor', 'none', ...
        'FaceLighting', 'none', 'Clipping', 'off');

    Fr = empty_mesh();
    for sd = [-1 1]
        Fr = add_box(Fr, [sd*2.96 0 2.65],    [1.02 1.12 5.30], obsidian);
        Fr = add_box(Fr, [sd*2.46 -0.54 2.65], [0.10 0.10 4.80], gold);
        Fr = add_box(Fr, [sd*2.96 -0.58 2.65], [0.16 0.08 4.40], lavaHot);
        [Vh, Fh] = prim_revolve([0 0; 0.44 0; 0.16 0.9; 0 1.45], 4);
        Fr = mesh_add(Fr, Vh, Fh, basaltDk, mtx_translate(sd*3.05, 0, 5.75) * mtx_roty(sd * 0.18));
    end
    Fr = add_box(Fr, [0 0 5.36],     [7.5 1.22 0.92], basaltMd);
    Fr = add_box(Fr, [0 -0.60 4.94], [7.2 0.12 0.12], gold);
    Fr = add_box(Fr, [0 -0.62 5.76], [7.7 0.12 0.10], lavaGold);
    S.gate.frame.V0 = Fr.V;
    S.gate.frame.h  = mesh_patch(ax, struct('V', mtx_apply(mtx_translate(0,10,0), Fr.V), ...
        'F', Fr.F, 'C', Fr.C), 'none', 0.0);

    [V, F] = prim_cylinder(0.42, 0.10, 10);
    V = mtx_apply(mtx_translate(0, -0.74, 5.34) * mtx_rotx(pi/2), V);
    S.rune = patch('Parent', ax, 'Vertices', mtx_apply(mtx_translate(0,10,0), V), 'Faces', F, ...
        'FaceColor', lavaHot, 'EdgeColor', lavaGold, 'LineWidth', 1.2, ...
        'FaceLighting', 'none', 'Clipping', 'off');

    for side = {'L', 'R'}
        sd = 1; if side{1} == 'L', sd = -1; end
        Lf = empty_mesh();
        Lf = add_box(Lf, [sd*1.25 0 2.45],     [2.44 0.30 4.80], iron);
        Lf = add_box(Lf, [sd*1.25 -0.17 3.60], [1.90 0.08 1.50], lavaHot);
        Lf = add_box(Lf, [sd*1.25 -0.19 3.60], [1.72 0.08 1.34], obsidian);
        Lf = add_box(Lf, [sd*1.25 -0.17 1.30], [1.90 0.08 1.45], crimson);
        Lf = add_box(Lf, [sd*1.25 -0.19 1.30], [1.72 0.08 1.28], obsidian);
        Lf = add_box(Lf, [sd*0.08 -0.22 2.45], [0.12 0.10 4.70], gold);
        S.gate.(['leaf' side{1}]).V0 = Lf.V;
        S.gate.(['leaf' side{1}]).h  = mesh_patch(ax, Lf, 'none', 0.0);

        Bt = empty_mesh();
        Bt = add_box(Bt, [sd*0.38 -0.34 2.45], [0.90 0.16 0.16], gold);
        S.gate.(['bolt' side{1}]).V0 = Bt.V;
        S.gate.(['bolt' side{1}]).h  = mesh_patch(ax, Bt, 'none', 0.0);
    end

    %% 8. Hidden Panel Compatibility, Floating Crystal, Explorer & Embers
    S.panelText = gobjects(1, 4);
    for k = 1:4
        S.panelText(k) = text(ax, 2.55, 4.28, 2.70, '', 'Visible', 'off');
    end

    [V, F] = prim_crystal(0.45, 0.45, 0.86);
    S.crystal.V0 = V;
    S.crystal.h  = patch('Parent', ax, 'Vertices', V, 'Faces', F, 'FaceColor', lavaHot, ...
        'EdgeColor', lavaGold, 'LineWidth', 1.1, 'FaceLighting', 'none', 'Clipping', 'off');

    S = build_explorer(ax, S);

    ne = 12;
    S.ember.x0 = -7 + 14 * mod(sin((1:ne) * 12.9898) * 43758.5453, 1);
    S.ember.y0 = -8 + 28 * mod(sin((1:ne) * 78.233)  * 43758.5453, 1);
    S.ember.z0 =  7      * mod(sin((1:ne) * 37.719)  * 43758.5453, 1);
    S.ember.ph = 6.28    * mod(sin((1:ne) * 4.1414)  * 43758.5453, 1);
    S.ember.h  = plot3(ax, S.ember.x0, S.ember.y0, S.ember.z0, '.', 'Color', lavaGold, 'MarkerSize', 7.0);

    [V, F] = prim_sphere(0.1, 4);
    S.halo.V0 = V; S.halo.nv = size(V, 1);
    S.halo.h  = patch('Parent', ax, 'Vertices', repmat(V, nf, 1), 'Faces', F, 'Visible', 'off');
end

function M = empty_mesh()
    M = struct('V', [], 'F', [], 'C', []);
end

function M = add_box(M, c, sz, col)
    [V, F] = prim_box(sz(1), sz(2), sz(3));
    M = mesh_add(M, V, F, col, mtx_translate(c(1), c(2), c(3)));
end