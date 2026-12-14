function run_debug(startChamber, skipIntro, lite)
% RUN_DEBUG  Universal debug runner and automated test launcher for Amani: 3D
%            Chamber Adventure (Math Temple Run). Supports jumping directly
%            into any chamber (1, 2, 3, 4+) & Victory Epilogue.
%
%   Provides developer hotkeys to jump between chambers, auto-solve riddles,
%   teleport past gates, inspect wireframe topology, switch camera views,
%   and record 20 FPS MP4 showcase videos without modifying game data.
%
%   Usage:
%     run_debug                 -> Starts in Chamber I, skips story intro
%     run_debug(3)              -> Starts directly in Chamber III (The Void)
%     run_debug(2, false)       -> Starts in Chamber II WITH story intro
%     run_debug(3, true, true)  -> Starts in Chamber III in lite geometry mode
%
%   Debug Hotkeys:
%     F1 - F4       : Jump directly to Chamber I, II, III, or IV
%     [  /  ]       : Jump to Previous / Next Chamber
%     F5            : Auto-solve active puzzle & open exit gate
%     F6            : Teleport Amani to the sign (or past an open gate)
%     V             : Cycle Camera 1-4 (includes 360° Showcase Orbit)
%     F             : Toggle wireframe mesh topology inspector
%     O             : Start / Stop 20 FPS MP4 showcase recording
%
%   Inputs:
%     startChamber - Optional starting chamber index (default: 1)
%     skipIntro    - Optional logical flag to bypass story scroll (default: true)
%     lite         - Optional logical flag for lighter meshes (default: false)
%
%   Authors: Abdullahi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Apply default arguments when optional parameters are omitted
    if nargin < 1 || isempty(startChamber), startChamber = 1;     end
    if nargin < 2 || isempty(skipIntro),    skipIntro    = true;  end
    if nargin < 3 || isempty(lite),         lite         = false; end

    here = fileparts(mfilename('fullpath'));
    addpath(here);
    rng('shuffle');

    %% 1. Detect Available Chambers & Create Debug Viewport
    % Automatically scan for build_chamber2..9.m so new chambers work seamlessly
    maxCh = 1;
    for c = 2:9
        if exist(sprintf('build_chamber%d', c), 'file') == 2
            maxCh = c;
        end
    end
    startChamber = max(1, min(maxCh, round(startChamber)));

    % Create centered 960x540 debug figure window
    fig = figure('Name', 'Math Temple Run [DEBUG]', 'NumberTitle', 'off', ...
        'Color', [0.02 0.015 0.012], 'MenuBar', 'none', 'ToolBar', 'none', 'Units', 'pixels');
    W = 960; Hgt = 540;
    scr = get(0, 'ScreenSize');
    set(fig, 'Position', [max(1, (scr(3) - W) / 2), max(1, (scr(4) - Hgt) / 2), W, Hgt]);
    set(fig, 'Units', 'normalized');
    try, set(fig, 'GraphicsSmoothing', 'on'); catch, end

    ax = axes('Parent', fig, 'Position', [0 0 1 1]);
    H  = hud_create(fig);

    %% 2. RAM-Buffered Video Capture & Initial Debug State
    isRec    = false;
    vidBuf   = {};
    vidTimes = [];
    vidCount = 0;
    vidPath  = '';
    vidRel   = '';
    vidStart = 0;
    lastVidT = -1;
    MAX_VID_FRAMES = 1500;  % Up to ~75 seconds at 20 FPS buffered in RAM

    % Initialize master debug game state and load the requested starting chamber
    G.view = 1; G.wireframe = false; G.score = 0; G.tries = 0; G.correct = 0; G.failed = 0;
    G.time = 0; G.frame = 0; G.switch_to = 0; G.shot = '';
    G.maxCh = maxCh;
    G.recording = false; G.recTime = 0;
    G.rank = 'TEMPLE SEEKER'; G.bestScore = 0; G.bestTime = 0; G.isNewBest = false;
    [S, G] = load_chamber(ax, H, G, startChamber, lite, skipIntro);
    setappdata(fig, 'G', G);
    setappdata(fig, 'uiCmd', '');

    set(fig, 'KeyPressFcn', @on_key, 'KeyReleaseFcn', @on_release, ...
        'CloseRequestFcn', @on_close);
    t0 = tic; tprev = 0;

    %% 3. Main Real-Time Debug Loop
    while ishandle(fig)
        t = toc(t0); dt = min(0.1, t - tprev); tprev = t;
        G = getappdata(fig, 'G');
        if isempty(G), break; end

        G.recording = isRec;
        if isRec
            G.recTime = max(0, t - vidStart);
        end

        % Support clickable bottom HUD bar buttons in debug mode
        uiCmd = getappdata(fig, 'uiCmd');
        if ~isempty(uiCmd)
            setappdata(fig, 'uiCmd', '');
            on_key([], struct('Key', uiCmd, 'Character', ''));
            G = getappdata(fig, 'G');
            if isempty(G) || ~ishandle(fig), break; end
        end

        % Instant debug chamber switch triggered via F1-F4 or [ / ]
        if G.switch_to > 0
            targetCh = max(1, min(G.maxCh, G.switch_to));
            G.switch_to = 0;
            [S, G] = load_chamber(ax, H, G, targetCh, lite, skipIntro);
            setappdata(fig, 'G', G);
            tprev = toc(t0);
            continue;
        end

        % Step explorer movement, camera smoothing, and gate animation
        G = step_state(G, dt);

        % Normal gate-walk transitions to the next available chamber & Victory Epilogue
        if G.opening && G.py >= 14.5 && G.chamber < G.maxCh
            try_sfx('transition');
            [S, G] = load_chamber(ax, H, G, G.chamber + 1, lite, skipIntro);
            setappdata(fig, 'G', G);
            tprev = toc(t0);
            continue;
        elseif G.opening && G.py >= 14.5 && G.chamber == G.maxCh
            try_sfx('transition');
            G = update_victory_stats(G, here);
            G.chamber   = 5;
            G.opening   = false;
            G.at_sign   = false;
            G.keys      = [0 0 0 0];
            G.intro     = true;
            G.intro_t   = 0;
            G.intro_len = 500;
            setappdata(fig, 'G', G);
            hud_update(H, G);
            tprev = toc(t0);
            continue;
        end

        % Render current 3D frame and HUD overlay
        G.frame = G.frame + 1;
        setappdata(fig, 'G', G);
        draw_frame(ax, S, H, G, t);

        if ~isempty(G.shot)
            save_shot(fig, here, G.shot);
            G.shot = ''; setappdata(fig, 'G', G);
        end
        drawnow;

        % Buffer frames in RAM at 20 FPS (zero disk/H.264 lag while playing)
        if isRec && (t - lastVidT >= 1/20)
            lastVidT = t;
            capture_video_frame(t - vidStart);
        end

        % Cap loop pacing around ~60 FPS when spare frame time remains
        spare = 1 / 60 - (toc(t0) - t);
        if spare > 0.002, pause(spare); end
    end

    %% 4. Nested Input Callbacks & Zero-Lag Video Helpers
    function on_key(~, ev)
    % ON_KEY  Handle standard gameplay controls plus F1-F6 debug shortcuts.
        Gcur = getappdata(fig, 'G');
        if isempty(Gcur), return; end
        key = ev.Key; ch = ev.Character;

        % Controls active while viewing a story scroll or the final victory screen
        if Gcur.intro
            if strcmp(key, 'escape')
                close(fig); return;
            elseif strcmp(key, 'o')
                toggle_video_rec();
                Gcur.recording = isRec;
            elseif Gcur.chamber == 5 && strcmp(key, 'space')
                Gcur.intro_t = 99;
            elseif Gcur.chamber == 5 && any(strcmp(key, {'return', 'enter'}))
                Gcur.score = 0; Gcur.tries = 0; Gcur.correct = 0; Gcur.failed = 0; Gcur.time = 0;
                Gcur.switch_to = 1;
            elseif Gcur.chamber ~= 5 && any(strcmp(key, {'return', 'enter', 'space'}))
                if Gcur.intro_t * 48 < Gcur.intro_len
                    Gcur.intro_t = 99;
                else
                    Gcur.intro = false;
                end
            end
            setappdata(fig, 'G', Gcur);
            return;
        end

        % Active 3D debug exploration and shortcut keys
        switch key
            case 'escape', close(fig); return;
            case 'f1',     Gcur.switch_to = 1;
            case 'f2',     Gcur.switch_to = 2;
            case 'f3',     Gcur.switch_to = 3;
            case 'f4',     Gcur.switch_to = 4;
            case 'leftbracket'
                Gcur.switch_to = max(1, Gcur.chamber - 1);
            case 'rightbracket'
                Gcur.switch_to = min(Gcur.maxCh, Gcur.chamber + 1);
            case 'f5'
                % Debug auto-solve: immediately unlock the gate and award +500 Glory
                Gcur.opening = true; Gcur.at_sign = false; Gcur.wrong = 0;
                Gcur.tries = Gcur.tries + 1; Gcur.correct = Gcur.correct + 1; Gcur.score = Gcur.score + 500;
                Gcur.msg = '[DEBUG] Auto-solved! Gate opening.'; Gcur.msg_col = [0.5 1 0.55]; Gcur.msg_t = 4;
                try_sfx('correct'); try_sfx('gate');
            case 'f6'
                % Debug teleport: warp Amani to the riddle sign or past an open gate
                if Gcur.opening
                    Gcur.px = 0; Gcur.py = 13.5;
                else
                    Gcur.px = 0; Gcur.py = 3.0; Gcur.at_sign = true;
                end
            case {'uparrow', 'w'},    Gcur.keys(1) = 1;
            case {'downarrow', 's'},  Gcur.keys(2) = 1;
            case {'leftarrow', 'a'},  Gcur.keys(3) = 1;
            case {'rightarrow', 'd'}, Gcur.keys(4) = 1;
            case {'return', 'enter'}, Gcur = submit_answer(Gcur);
            case 'backspace'
                if ~isempty(Gcur.input), Gcur.input(end) = []; end
            case 'v'
                Gcur.view = mod(Gcur.view, 4) + 1;
            case 'f'
                Gcur.wireframe = ~Gcur.wireframe;
                if Gcur.wireframe
                    Gcur.msg = '[DEBUG] Wireframe Topology Inspector: ON  (Press [F] to restore)';
                else
                    Gcur.msg = '[DEBUG] Wireframe Topology Inspector: OFF';
                end
                Gcur.msg_col = [0.58 0.93 1.00]; Gcur.msg_t = 3.0;
            case 'o'
                [recNow, savedLabel] = toggle_video_rec();
                Gcur.recording = recNow;
                if recNow
                    Gcur.msg = '[DEBUG] Recording MP4 showcase... Press [O] again to save.';
                    Gcur.msg_col = [1.0 0.42 0.38];
                    Gcur.msg_t = 4.0;
                else
                    Gcur.msg = ['[DEBUG] Video saved: ' savedLabel];
                    Gcur.msg_col = [0.45 1.0 0.55];
                    Gcur.msg_t = 6.5;
                    try_sfx('correct');
                end
                tprev = toc(t0);
            case 'r'
                Gcur.puzzle = puzzle_new(Gcur.chamber); Gcur.input = ''; Gcur.wrong = 0;
                Gcur.opening = false; Gcur.at_sign = false; Gcur.px = 0; Gcur.py = -3; Gcur.keys = [0 0 0 0];
                fprintf('[DEBUG] New riddle | Answer = %d\n', Gcur.puzzle.answer);
            case 'p'
                Gcur.shot = 'debug_shot';
            otherwise
                if ~isempty(ch) && any(ch == '0123456789-') && numel(Gcur.input) < 6 && ~Gcur.opening && Gcur.at_sign
                    Gcur.input = [Gcur.input ch];
                end
        end
        setappdata(fig, 'G', Gcur);
    end

    function on_release(~, ev)
    % ON_RELEASE  Clear movement directional flags when keys are released.
        Gcur = getappdata(fig, 'G');
        if isempty(Gcur), return; end
        switch ev.Key
            case {'uparrow', 'w'},    Gcur.keys(1) = 0;
            case {'downarrow', 's'},  Gcur.keys(2) = 0;
            case {'leftarrow', 'a'},  Gcur.keys(3) = 0;
            case {'rightarrow', 'd'}, Gcur.keys(4) = 0;
        end
        setappdata(fig, 'G', Gcur);
    end

    function on_close(~, ~)
    % ON_CLOSE  Save any active RAM video buffer to disk before closing the window.
        if isRec
            savedLabel = stop_video_rec();
            if ishandle(fig) && ~isempty(savedLabel)
                text(H.ax, 0.5, 0.5, ['VIDEO SAVED:  ' savedLabel], 'Color', [0.45 1.0 0.55], ...
                    'FontSize', 16, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', ...
                    'BackgroundColor', [0.02 0.02 0.03], 'EdgeColor', [0.45 1.0 0.55], ...
                    'Margin', 12, 'Interpreter', 'none');
                drawnow;
                pause(0.85);
            end
        end
        if ishandle(fig), delete(fig); end
    end

    function start_video_rec()
    % START_VIDEO_REC  Allocate RAM frame buffers for lag-free 20 FPS debug capture.
        if isRec, return; end
        recDir = fullfile(here, 'recordings');
        if ~exist(recDir, 'dir'), mkdir(recDir); end
        stamp   = datestr(now, 'yyyymmdd_HHMMSS');
        fname   = sprintf('MathTempleRun_Debug_%s.mp4', stamp);
        vidPath = fullfile(recDir, fname);
        vidRel  = fullfile('recordings', fname);

        vidBuf   = cell(1, MAX_VID_FRAMES);
        vidTimes = zeros(1, MAX_VID_FRAMES);
        vidCount = 0;
        vidStart = toc(t0);
        lastVidT = -1;
        isRec    = true;
        fprintf('>> [DEBUG] Recording showcase video started (20 FPS RAM buffered): %s\n', vidPath);
    end

    function capture_video_frame(relT)
    % CAPTURE_VIDEO_FRAME  Capture current figure frame and store even-dimension RGB in RAM.
        try
            if ~isRec || ~ishandle(fig), return; end
            fr = getframe(fig);
            [h, w, ~] = size(fr.cdata);
            if h > 800
                fr.cdata = fr.cdata(1:2:h, 1:2:w, :);
                [h, w, ~] = size(fr.cdata);
            end
            fr.cdata = fr.cdata(1:h - mod(h, 2), 1:w - mod(w, 2), :);

            vidCount = vidCount + 1;
            vidBuf{vidCount}   = fr.cdata;
            vidTimes(vidCount) = relT;

            if vidCount >= MAX_VID_FRAMES
                stop_video_rec();
            end
        catch
        end
    end

    function savedLabel = stop_video_rec()
    % STOP_VIDEO_REC  Encode buffered RAM frames into an MP4 (or AVI fallback) file.
        savedLabel = '';
        if ~isRec, return; end
        isRec = false;

        if vidCount == 0
            vidBuf = {};
            return;
        end

        if ishandle(fig) && isfield(H, 'msg') && ishandle(H.msg)
            set(H.msg, 'String', 'Encoding MP4 showcase... Please wait.', ...
                'EdgeColor', [1.0 0.85 0.48], 'Color', [1.0 0.92 0.65], 'Visible', 'on');
            drawnow;
        end

        try
            try
                vObj = VideoWriter(vidPath, 'MPEG-4');
                vObj.Quality = 95;
            catch
                vidPath = regexprep(vidPath, '\.mp4$', '.avi');
                vidRel  = regexprep(vidRel,  '\.mp4$', '.avi');
                vObj    = VideoWriter(vidPath, 'Motion JPEG AVI');
            end
            fpsOut = 20;
            vObj.FrameRate = fpsOut;
            open(vObj);

            [H0, W0, ~] = size(vidBuf{1});
            written = 0;
            for k = 1:vidCount
                if k < vidCount
                    tNext = vidTimes(k + 1);
                else
                    tNext = vidTimes(k) + 1/20;
                end
                targetFrames = max(written + 1, round(tNext * fpsOut));
                nRep = max(1, min(6, targetFrames - written));

                frameC = vidBuf{k};
                [fh, fw, ~] = size(frameC);
                if fh ~= H0 || fw ~= W0
                    ri = min(fh, max(1, round(linspace(1, fh, H0))));
                    ci = min(fw, max(1, round(linspace(1, fw, W0))));
                    frameC = frameC(ri, ci, :);
                end

                for rep = 1:nRep
                    writeVideo(vObj, frameC);
                end
                written = written + nRep;
            end
            close(vObj);
            savedLabel = vidRel;
            fprintf('>> [DEBUG] VIDEO SAVED SUCCESSFULLY: %s\n', vidPath);
        catch ME
            fprintf('>> [DEBUG] Video save failed: %s\n', ME.message);
        end

        vidBuf   = {};
        vidTimes = [];
        vidCount = 0;
    end

    function [recNow, savedLabel] = toggle_video_rec()
    % TOGGLE_VIDEO_REC  Toggle debug MP4 recording on or off when [O] is pressed.
        savedLabel = '';
        if ~isRec
            start_video_rec();
        else
            savedLabel = stop_video_rec();
        end
        recNow = isRec;
    end

end

%% Local Helper Functions
% ------------------------------------------------------------------------
function [S, G] = load_chamber(ax, H, G, ch, lite, skipIntro)
% LOAD_CHAMBER  Clear axes, build chamber ch (1..maxCh), and print answer to console.
    cla(ax);
    apply_wireframe_mode([], false);
    G.chamber = ch;
    G.open_t = 0; G.opening = false; G.at_sign = false;
    G.input = ''; G.wrong = 0; G.shake_t = 0;
    G.px = 0; G.heading = 0; G.phase = 0; G.moving = false; G.cheer = false;
    G.keys = [0 0 0 0]; G.camx = 0; G.msg_t = 99;
    G.intro = ~skipIntro; G.intro_t = 0;

    % Dynamically call build_scene (Chamber 1) or build_chamberN (Chamber 2+)
    if ch == 1
        S = build_scene(ax, lite);
        G.py = -4.0; G.camy = -10.5;
        G.msg_col = [1.00 0.85 0.50];
    else
        builder = str2func(sprintf('build_chamber%d', ch));
        S = builder(ax, lite);
        if ch == 3
            G.py = -3.0; G.camy = -9.5;
            G.msg_col = [0.62 0.90 1.00];
        elseif ch == 2
            G.py = -4.0; G.camy = -10.5;
            G.msg_col = [1.00 0.55 0.25];
        else
            G.py = -4.0; G.camy = -10.5;
            G.msg_col = [0.35 0.92 1.00];
        end
    end

    % Match story intro length if available
    stField = sprintf('storyText%d', ch);
    if ch == 1
        G.intro_len = numel(H.storyText);
    elseif isfield(H, stField)
        G.intro_len = numel(H.(stField));
    else
        G.intro_len = 1;
    end

    G.puzzle = puzzle_new(ch);
    G.msg = sprintf('[DEBUG] Chamber %d/%d | F1-F%d or [/] jump | F5 solve | F6 warp', ...
        ch, G.maxCh, G.maxCh);
    fprintf('[DEBUG] Chamber %d/%d loaded | Answer = %d | Hotkeys: F1-F%d, [/], F5=Solve, F6=Warp\n', ...
        ch, G.maxCh, G.puzzle.answer, G.maxCh);
end

% ------------------------------------------------------------------------
function G = update_victory_stats(G, here)
% UPDATE_VICTORY_STATS  Assign final player rank and update persistent highscore.mat.
    if G.score >= 1800
        G.rank = 'GRAND ARCHITECT OF ZERO';
    elseif G.score >= 1200
        G.rank = 'KEEPER OF THE SEALS';
    else
        G.rank = 'TEMPLE SEEKER';
    end

    G.bestScore = G.score;
    G.bestTime  = G.time;
    G.isNewBest = true;

    hsFile = fullfile(here, 'highscore.mat');
    try
        if exist(hsFile, 'file') == 2
            D = load(hsFile);
            if isfield(D, 'bestScore') && isfield(D, 'bestTime')
                if G.score > D.bestScore || (G.score == D.bestScore && G.time < D.bestTime)
                    G.bestScore = G.score;
                    G.bestTime  = G.time;
                    G.isNewBest = true;
                else
                    G.bestScore = D.bestScore;
                    G.bestTime  = D.bestTime;
                    G.isNewBest = false;
                end
            end
        end
        bestScore = G.bestScore; %#ok<NASGU>
        bestTime  = G.bestTime;  %#ok<NASGU>
        save(hsFile, 'bestScore', 'bestTime');
    catch
    end
end

% ------------------------------------------------------------------------
function G = step_state(G, dt)
% STEP_STATE  Advance gate animation, camera follow, explorer movement & wall limits.
    if G.opening
        G.open_t = min(1, G.open_t + dt / 3.4);
    else
        G.open_t = max(0, G.open_t - dt / 2.4);
    end
    G.shake_t = max(0, G.shake_t - dt * 1.6);
    if G.intro, G.intro_t = G.intro_t + dt; end
    if ~G.opening && ~G.intro && G.chamber <= 4, G.time = G.time + dt; end
    G.cheer = G.opening && G.open_t < 1;

    % Smooth camera tracking with puzzle-sign focus and wrong-answer shake
    tx = 0.6 * G.px;
    ty = G.py - 6.5;
    if G.at_sign && ~G.opening
        tx = tx + 0.75; ty = ty + 1.10;
    elseif G.opening && G.open_t < 1
        ty = ty - 1.45 * sin(pi * G.open_t);
    end
    k = min(1, 4 * dt);
    G.camx = G.camx + (tx - G.camx) * k;
    G.camy = G.camy + (ty - G.camy) * k;
    if G.shake_t > 0
        G.camx = G.camx + 0.16 * sin(G.frame * 1.9) * G.shake_t;
    end

    % Update explorer position, turning angle, and walking phase
    if ~G.intro && G.chamber <= 4
        d = [G.keys(4) - G.keys(3), G.keys(1) - G.keys(2)];
        G.moving = any(d ~= 0);
        if G.moving
            d = d / norm(d);
            G.px = G.px + 4.2 * d(1) * dt;
            G.py = G.py + 4.2 * d(2) * dt;
            target = atan2(-d(1), d(2));
            diff = mod(target - G.heading + pi, 2*pi) - pi;
            G.heading = G.heading + diff * min(1, 12 * dt);
            G.phase = G.phase + 9 * dt;
        end
    else
        G.moving = false;
    end

    % Clamp horizontal X position within each chamber's walkable bridge/floor width
    if G.chamber == 2 || G.chamber == 4
        G.px = max(-1.65, min(1.65, G.px));
    elseif G.chamber == 3
        G.px = max(-2.10, min(2.10, G.px));
    else
        G.px = max(-3.8, min(3.8, G.px));
    end

    % Stop Amani at the riddle sign (STOP_Y) until the exit gate is unlocked
    STOP_Y = 3.0;
    if ~G.opening
        if G.py >= STOP_Y
            G.py = STOP_Y; G.moving = false;
            if ~G.at_sign
                G.at_sign = true;
                G.msg = sprintf('[DEBUG] Answer is %d. Type it + Enter, or press F5.', G.puzzle.answer);
                G.msg_col = [1 0.85 0.5]; G.msg_t = 99;
            end
        end
    else
        G.at_sign = false;
    end

    % Enforce forward/backward Y bounds depending on whether the gate is open
    if G.open_t < 0.9
        G.py = max(-8.5, min(8.6, G.py));
    else
        G.py = max(-8.5, min(17, G.py));
        if G.py > 9.3 && G.py < 10.7
            G.px = max(-2.2, min(2.2, G.px));
        end
    end

    G.msg_t = G.msg_t - dt;
    if G.msg_t < 0 && ~G.opening
        G.msg = ''; G.msg_t = 99;
    end
end

% ------------------------------------------------------------------------
function draw_frame(ax, S, H, G, t)
% DRAW_FRAME  Update 3D kinematics, camera view, in-world sign text & 2D HUD.
    if ~G.intro
        update_scene(S, G, t);
        apply_wireframe_mode(ax, isfield(G, 'wireframe') && G.wireframe);
        view_set(ax, S, G.view, G);
        P = G.puzzle;
        if isfield(S, 'panelText') && numel(S.panelText) >= 4
            ttl = P.place; if isfield(P, 'title'), ttl = P.title; end
            set(S.panelText(1), 'String', ttl);
            set(S.panelText(2), 'String', P.line1);
            set(S.panelText(3), 'String', P.line2);
            set(S.panelText(4), 'String', P.ask);
        end
    end
    hud_update(H, G);
end

% ------------------------------------------------------------------------
function apply_wireframe_mode(ax, wf)
% APPLY_WIREFRAME_MODE  Toggle cyan wireframe edge lines across all 3D meshes.
    persistent lastAx lastWf
    if isempty(ax)
        lastAx = [];
        lastWf = false;
        return;
    end
    if isequal(lastAx, ax) && isequal(lastWf, wf)
        return;
    end
    lastAx = ax;
    lastWf = wf;

    objs = [findobj(ax, 'Type', 'patch'); findobj(ax, 'Type', 'surface')];
    for k = 1:numel(objs)
        h = objs(k);
        if ~ishandle(h), continue; end
        if ~isappdata(h, 'origEdge')
            setappdata(h, 'origEdge', get(h, 'EdgeColor'));
            setappdata(h, 'origLW',   get(h, 'LineWidth'));
        end
        if wf
            set(h, 'EdgeColor', [0.35 0.92 1.00], 'LineWidth', 0.6);
        else
            set(h, 'EdgeColor', getappdata(h, 'origEdge'), ...
                   'LineWidth', getappdata(h, 'origLW'));
        end
    end
end

% ------------------------------------------------------------------------
function G = submit_answer(G)
% SUBMIT_ANSWER  Check typed player input against G.puzzle.answer and unlock gate.
    if G.opening || ~G.at_sign, return; end
    v = str2double(G.input);
    if isnan(v)
        G.msg = 'Type a number first.'; G.msg_col = [1 0.5 0.4]; G.msg_t = 3;
    elseif v == G.puzzle.answer
        pts = max(100, 500 - 50 * G.wrong);
        G.tries = G.tries + 1; G.correct = G.correct + 1; G.score = G.score + pts;
        G.opening = true; G.wrong = 0;
        G.msg = sprintf('The seal breaks!  +%d glory.', pts);
        G.msg_col = [0.5 1 0.55]; G.msg_t = 99;
        try_sfx('correct'); try_sfx('gate');
    else
        G.wrong = G.wrong + 1; G.tries = G.tries + 1; G.failed = G.failed + 1;
        G.shake_t = 1; G.input = '';
        G.msg = 'Wrong answer. Try again.'; G.msg_col = [1 0.4 0.35]; G.msg_t = 4;
        try_sfx('wrong');
    end
end

function try_sfx(kind)
% TRY_SFX  Safely trigger a sound effect via sfx_play.m if present.
    if exist('sfx_play', 'file') == 2, sfx_play(kind); end
end

function save_shot(fig, here, name)
% SAVE_SHOT  Save a timestamped PNG screenshot into the screenshots/ folder.
    d = fullfile(here, 'screenshots');
    if ~exist(d, 'dir'), mkdir(d); end
    f = fullfile(d, sprintf('%s_%s.png', name, datestr(now, 'HHMMSS')));
    print(fig, '-dpng', '-r110', f);
    fprintf('Saved %s\n', f);
end