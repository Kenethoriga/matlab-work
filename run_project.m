function run_project(mode)
% RUN_PROJECT  Master entry point and real-time game loop for Amani: 3D Chamber
%              Adventure (Math Temple Run) across Chambers I, II (The Inferno),
%              III (The Void) & IV (Crystal Caverns - The Hidden Vault).
%
%   Initializes the 3D viewport, builds each chamber on demand, manages
%   keyboard/mouse controls, steps player movement and collision limits,
%   handles chamber transitions and MP4 video recording, and saves high
%   scores to highscore.mat.
%
%   Usage:
%     run_project            -> Play the game (type answer, press Enter)
%     run_project('lite')    -> Lighter geometry for slower computers
%     run_project('shots')   -> Save showcase screenshots and exit
%     run_project('video')   -> Record a 20 FPS MP4 showcase into recordings/
%
%   Input:
%     mode - Optional launch mode string ('play', 'lite', 'shots', or 'video')
%
%   Author(s): Ahmed Hussein
%   Course:    3D Computer Graphics & Interactive Simulation
%   Project:   Amani: 3D Chamber Adventure
%   Date:      December 2026

    % Default to standard full-detail play mode if no argument is passed
    if nargin < 1, mode = 'play'; end
    here = fileparts(mfilename('fullpath'));
    addpath(here);
    rng('shuffle');

    %% 1. Window, 3D Axes & Initial Scene Setup
    % Create centered 960x540 borderless figure window
    fig = figure('Name', 'Math Temple Run', 'NumberTitle', 'off', ...
        'Color', [0.02 0.015 0.012], 'MenuBar', 'none', 'ToolBar', 'none', 'Units', 'pixels');
    W = 960; Hgt = 540;
    scr = get(0, 'ScreenSize');
    set(fig, 'Position', [max(1, (scr(3) - W) / 2), max(1, (scr(4) - Hgt) / 2), W, Hgt]);
    set(fig, 'Units', 'normalized');

    % Build Chamber I (The Ancient Temple) and initialize the 2D HUD overlay
    ax = axes('Parent', fig, 'Position', [0 0 1 1]);
    lite = strcmp(mode, 'lite');
    S = build_scene(ax, lite);
    H = hud_create(fig);

    %% 2. Lock-Free Input & RAM-Buffered Video Recording State
    keys     = [0 0 0 0];   % [W/Up, S/Down, A/Left, D/Right]
    introCmd = 0;           % 0 = none, 1 = reveal full scroll, 2 = start chapter
    isRec    = false;
    vidBuf   = {};
    vidTimes = [];
    vidCount = 0;
    vidPath  = '';
    vidRel   = '';
    vidStart = 0;
    lastVidT = -1;
    MAX_VID_FRAMES = 1500;  % Up to ~75 seconds at 20 FPS buffered in RAM

    % Initialize master game state struct and pre-compile graphics shaders
    G = init_state(H);
    apply_wireframe_mode([], false);
    warm_up_scene(ax, S, G);   % Compile shaders during load (zero lag on Enter)
    setappdata(fig, 'G', G);
    setappdata(fig, 'uiCmd', '');

    % If launched in automated screenshot mode, capture showcase PNGs and exit
    if strcmp(mode, 'shots')
        make_screenshots(fig, ax, S, H, here);
        close(fig);
        return;
    end

    t0 = tic; tprev = 0;

    % Automatically begin recording if launched with 'video' mode
    if strcmp(mode, 'video')
        start_video_rec();
        G.recording = isRec;
        G.msg = 'Recording MP4 showcase... Press [O] anytime to stop & save.';
        G.msg_col = [1.0 0.45 0.40]; G.msg_t = 5;
        setappdata(fig, 'G', G);
    end

    % Register keyboard press/release and window close callbacks, then start BGM
    set(fig, 'KeyPressFcn', @on_key, 'KeyReleaseFcn', @on_release, ...
        'CloseRequestFcn', @on_close);
    try_bgm(1);

    %% 3. Main Real-Time Simulation & Rendering Loop
    while ishandle(fig)
        % Measure clamped frame delta-time (dt) so OS pauses never cause tunneling
        t = toc(t0);
        dt = min(0.16, max(0.001, t - tprev));
        tprev = t;

        G = getappdata(fig, 'G');
        if isempty(G), break; end

        % Process clickable bottom HUD shortcut buttons
        uiCmd = getappdata(fig, 'uiCmd');
        if ~isempty(uiCmd)
            setappdata(fig, 'uiCmd', '');
            handle_action(uiCmd, '');
            G = getappdata(fig, 'G');
            if isempty(G) || ~ishandle(fig), break; end
        end

        % Handle story scroll skip ([Space]) or chapter start ([Enter]/[W])
        if introCmd == 1
            G.intro_t = 99;
            introCmd  = 0;
        elseif introCmd == 2
            introCmd = 0;
            if G.chamber == 5
                G.restart = true;
            else
                G.intro = false;
            end
        end
        G.keys      = keys;
        G.recording = isRec;
        if isRec
            G.recTime = max(0, t - vidStart);
        end

        % Full game restart back to Chamber I after completing the final vault
        if isfield(G, 'restart') && G.restart
            cla(ax);
            apply_wireframe_mode([], false);
            S = build_scene(ax, lite);
            keys = [0 0 0 0]; introCmd = 0;
            G = init_state(H);
            G.recording = isRec;
            warm_up_scene(ax, S, G);
            setappdata(fig, 'G', G);
            try_bgm(1);
            tprev = toc(t0);
            continue;
        end

        % Advance explorer movement, camera smoothing, gate animation & timers
        G = step_state(G, dt);

        %% 4. Chamber Progression & Scene Transitions
        % ---- Transition: Chamber I -> Chamber II (The Inferno) ----
        if G.chamber == 1 && G.opening && G.py >= 14.5
            try_sfx('transition');
            [fadeBox, fadeTxt] = fade_out(fig, H, ['CHAMBER II  ' dotchar() '  THE INFERNO'], [1.0 0.65 0.25]);
            if ~ishandle(fig), break; end

            G.chamber = 2;
            cla(ax);
            apply_wireframe_mode([], false);
            S = build_chamber2(ax, lite);
            keys = [0 0 0 0]; introCmd = 0;
            G = reset_chamber_state(G, -4.0, -10.5, 2, H);
            G.msg = 'Walk the obsidian path to the Inferno Gate.';
            G.msg_col = [1 0.55 0.25]; G.msg_t = 99;

            warm_up_scene(ax, S, G);
            setappdata(fig, 'G', G);
            hud_update(H, G);
            try_bgm(2);
            fade_in(fig, fadeBox, fadeTxt);
            tprev = toc(t0);
            continue;
        end

        % ---- Transition: Chamber II -> Chamber III (The Void) ----
        if G.chamber == 2 && G.opening && G.py >= 14.5
            try_sfx('transition');
            [fadeBox, fadeTxt] = fade_out(fig, H, ['CHAMBER III  ' dotchar() '  THE VOID'], [0.62 0.90 1.00]);
            if ~ishandle(fig), break; end

            G.chamber = 3;
            cla(ax);
            apply_wireframe_mode([], false);
            S = build_chamber3(ax, lite);
            keys = [0 0 0 0]; introCmd = 0;
            G = reset_chamber_state(G, -3.0, -9.5, 3, H);
            G.msg = 'Cross the floating stones toward the Astral Gate.';
            G.msg_col = [0.62 0.90 1.00]; G.msg_t = 99;

            warm_up_scene(ax, S, G);
            setappdata(fig, 'G', G);
            hud_update(H, G);
            try_bgm(3);
            fade_in(fig, fadeBox, fadeTxt);
            tprev = toc(t0);
            continue;
        end

        % ---- Transition: Chamber III -> Chamber IV (Crystal Caverns) ----
        if G.chamber == 3 && G.opening && G.py >= 14.5
            try_sfx('transition');
            [fadeBox, fadeTxt] = fade_out(fig, H, ['CHAMBER IV  ' dotchar() '  CRYSTAL CAVERNS'], [0.35 0.92 1.00]);
            if ~ishandle(fig), break; end

            G.chamber = 4;
            cla(ax);
            apply_wireframe_mode([], false);
            S = build_chamber4(ax, lite);
            keys = [0 0 0 0]; introCmd = 0;
            G = reset_chamber_state(G, -4.0, -10.5, 4, H);
            G.msg = 'Follow the mossy bridge to the Crystal Sanctum.';
            G.msg_col = [0.35 0.92 1.00]; G.msg_t = 99;

            warm_up_scene(ax, S, G);
            setappdata(fig, 'G', G);
            hud_update(H, G);
            try_bgm(4);
            fade_in(fig, fadeBox, fadeTxt);
            tprev = toc(t0);
            continue;
        end

        % ---- Transition: Chamber IV -> Victory Epilogue ----
        if G.chamber == 4 && G.opening && G.py >= 14.5
            try_sfx('transition');
            [fadeBox, fadeTxt] = fade_out(fig, H, ['THE HIDDEN VAULT  ' dotchar() '  UNSEALED'], [0.98 0.84 0.44]);
            if ~ishandle(fig), break; end

            G = update_victory_stats(G, here);
            G.chamber = 5;
            G.opening = false;
            G.at_sign = false;
            keys      = [0 0 0 0];
            introCmd  = 0;
            G.keys    = keys;
            G.intro   = true;
            G.intro_t = 0;
            G.intro_len = 500;

            setappdata(fig, 'G', G);
            hud_update(H, G);
            try_bgm(5);
            fade_in(fig, fadeBox, fadeTxt);
            tprev = toc(t0);
            continue;
        end

        %% 5. Scene Render, Screenshot & RAM Video Frame Capture
        G.frame = G.frame + 1;
        setappdata(fig, 'G', G);
        draw_frame(ax, S, H, G, t);

        % Save on-demand PNG snapshot if [P] was pressed
        if isfield(G, 'shot') && ~isempty(G.shot)
            save_shot(fig, here, G.shot);
            G.shot = ''; setappdata(fig, 'G', G);
        end

        % Single flush: updates display and drains all pending keyboard events
        drawnow;

        % Buffer frames in RAM at 20 FPS (zero disk/H.264 lag while playing)
        if isRec && (t - lastVidT >= 1/20)
            lastVidT = t;
            capture_video_frame(t - vidStart);
        end
    end

    %% 6. Nested Callbacks & Zero-Lag RAM Video Helpers
    function on_key(~, ev)
    % ON_KEY  Forward figure key-press events to the unified action handler.
        handle_action(ev.Key, ev.Character);
    end

    function handle_action(key, ch)
    % HANDLE_ACTION  Process keyboard and HUD click commands for intro screens,
    %                movement, puzzle input, camera modes, audio, and recording.
        Gcur = getappdata(fig, 'G');
        if isempty(Gcur), return; end

        % Controls active while reading a chamber story scroll or victory screen
        if Gcur.intro
            if strcmp(key, 'escape')
                close(fig);
            elseif strcmp(key, 'm')
                try_bgm('mute');
            elseif strcmp(key, 'o')
                toggle_video_rec();
                Gcur.recording = isRec;
                setappdata(fig, 'G', Gcur);
            elseif strcmp(key, 'space')
                if Gcur.chamber ~= 5
                    if Gcur.intro_t * 38 < Gcur.intro_len
                        introCmd = 1;
                    else
                        introCmd = 2;
                    end
                end
            elseif any(strcmp(key, {'return', 'enter'}))
                introCmd = 2;
            elseif any(strcmp(key, {'w', 'uparrow'})) && Gcur.chamber ~= 5
                introCmd = 2;
                keys(1) = 1;
            end
            return;
        end

        % Active 3D chamber exploration and puzzle-solving controls
        switch key
            case 'escape'
                close(fig); return;
            case {'uparrow', 'w'}
                keys(1) = 1; return;
            case {'downarrow', 's'}
                keys(2) = 1; return;
            case {'leftarrow', 'a'}
                keys(3) = 1; return;
            case {'rightarrow', 'd'}
                keys(4) = 1; return;
            case {'return', 'enter'}
                Gcur = submit_answer(Gcur);
            case 'backspace'
                if ~isempty(Gcur.input), Gcur.input(end) = []; end
            case 'v'
                Gcur.view = mod(Gcur.view, 4) + 1;
            case 'f'
                Gcur.wireframe = ~Gcur.wireframe;
                if Gcur.wireframe
                    Gcur.msg = 'Wireframe Topology Inspector: ON  (Press [F] to restore shading)';
                else
                    Gcur.msg = 'Wireframe Topology Inspector: OFF';
                end
                Gcur.msg_col = [0.58 0.93 1.00]; Gcur.msg_t = 3.0;
            case 'm'
                isMuted = try_bgm('mute');
                if isMuted
                    Gcur.msg = 'Audio muted. Press [M] to unmute.';
                else
                    Gcur.msg = 'Audio unmuted.';
                end
                Gcur.msg_col = [0.62 0.93 1.00]; Gcur.msg_t = 2.5;
            case 'o'
                [recNow, savedLabel] = toggle_video_rec();
                Gcur.recording = recNow;
                if recNow
                    Gcur.msg = 'Recording MP4 showcase... Press [O] again to save.';
                    Gcur.msg_col = [1.0 0.42 0.38];
                    Gcur.msg_t = 4.0;
                else
                    Gcur.msg = ['Video saved: ' savedLabel];
                    Gcur.msg_col = [0.45 1.0 0.55];
                    Gcur.msg_t = 6.5;
                    try_sfx('correct');
                end
                tprev = toc(t0);
            case 'r'
                oldAns = Gcur.puzzle.answer;
                Gcur.puzzle = roll_new_puzzle(Gcur.chamber, oldAns);
                Gcur.input = ''; Gcur.wrong = 0;
                Gcur.opening = false; Gcur.at_sign = false;
                Gcur.px = 0; Gcur.py = -4; keys = [0 0 0 0]; Gcur.keys = keys;
                Gcur.msg = 'A new riddle forms and the gate seals itself again. Return to the sign.';
                Gcur.msg_col = [1 0.85 0.5]; Gcur.msg_t = 4;
            case 'p'
                Gcur.shot = 'screenshot';
            otherwise
                if ~isempty(ch) && any(ch == '0123456789-') && numel(Gcur.input) < 6 && ~Gcur.opening && Gcur.at_sign
                    Gcur.input = [Gcur.input ch];
                end
        end
        setappdata(fig, 'G', Gcur);
    end

    function on_release(~, ev)
    % ON_RELEASE  Clear directional movement flags when keys are released.
        switch ev.Key
            case {'uparrow', 'w'},    keys(1) = 0;
            case {'downarrow', 's'},  keys(2) = 0;
            case {'leftarrow', 'a'},  keys(3) = 0;
            case {'rightarrow', 'd'}, keys(4) = 0;
        end
    end

    function on_close(~, ~)
    % ON_CLOSE  Flush any active RAM video recording to disk and stop audio on exit.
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
        try_bgm(0);
        if ishandle(fig), delete(fig); end
    end

    function start_video_rec()
    % START_VIDEO_REC  Allocate RAM frame buffers for lag-free 20 FPS MP4 capture.
        if isRec, return; end
        recDir = fullfile(here, 'recordings');
        if ~exist(recDir, 'dir'), mkdir(recDir); end
        stamp   = datestr(now, 'yyyymmdd_HHMMSS');
        fname   = sprintf('MathTempleRun_%s.mp4', stamp);
        vidPath = fullfile(recDir, fname);
        vidRel  = fullfile('recordings', fname);

        vidBuf   = cell(1, MAX_VID_FRAMES);
        vidTimes = zeros(1, MAX_VID_FRAMES);
        vidCount = 0;
        vidStart = toc(t0);
        lastVidT = -1;
        isRec    = true;
        fprintf('>> Recording showcase video started (20 FPS RAM buffered): %s\n', vidPath);
    end

    function capture_video_frame(relT)
    % CAPTURE_VIDEO_FRAME  Grab current figure frame and store even-dimension RGB in RAM.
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
    % STOP_VIDEO_REC  Encode buffered RAM frames into a time-accurate MP4/AVI file.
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
            fprintf('>> VIDEO SAVED SUCCESSFULLY: %s\n', vidPath);
        catch ME
            fprintf('>> Video save failed: %s\n', ME.message);
        end

        vidBuf   = {};
        vidTimes = [];
        vidCount = 0;
    end

    function [recNow, savedLabel] = toggle_video_rec()
    % TOGGLE_VIDEO_REC  Start or stop showcase video recording when [O] is pressed.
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
function apply_wireframe_mode(ax, wf)
% APPLY_WIREFRAME_MODE  Toggle cyan wireframe edge overlay across 3D patches/surfaces.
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

function warm_up_scene(ax, S, G)
% WARM_UP_SCENE  Pre-render one initial frame during chamber load to compile shaders.
    update_scene(S, G, 0);
    view_set(ax, S, G.view, G);
    drawnow;
end

function P = roll_new_puzzle(ch, prevAns)
% ROLL_NEW_PUZZLE  Generate a fresh puzzle for chamber ch, avoiding repeat answers.
    P = puzzle_new(ch);
    if nargin >= 2 && ~isempty(prevAns)
        for k = 1:8
            if P.answer ~= prevAns, break; end
            P = puzzle_new(ch);
        end
    end
end

function G = init_state(H)
% INIT_STATE  Create the initial master game state struct for Chamber I.
    G.chamber = 1;
    G.open_t = 0; G.opening = false; G.view = 1; G.wireframe = false;
    G.input = ''; G.wrong = 0; G.shake_t = 0;
    G.px = 0; G.py = -4; G.heading = 0; G.phase = 0; G.moving = false; G.cheer = false;
    G.at_sign = false;
    G.score = 0; G.tries = 0; G.time = 0;
    G.intro = true; G.intro_t = 0;
    G.intro_len = numel(H.storyText);
    G.keys = [0 0 0 0];
    G.camx = 0; G.camy = -10.5; G.frame = 0;
    G.msg = 'Follow the torches to the sign, seeker.'; G.msg_col = [1 0.85 0.5]; G.msg_t = 99;
    G.puzzle = roll_new_puzzle(1);
    G.restart = false;
    G.recording = false;
    G.recTime = 0;
    G.rank = 'TEMPLE SEEKER';
    G.bestScore = 0;
    G.bestTime = 0;
    G.isNewBest = false;
end

function G = reset_chamber_state(G, startY, camY, ch, H)
% RESET_CHAMBER_STATE  Reset explorer position, gate state, and riddle for chamber ch.
    G.open_t = 0; G.opening = false; G.at_sign = false;
    G.input = ''; G.wrong = 0; G.shake_t = 0;
    G.px = 0; G.py = startY; G.heading = 0; G.phase = 0; G.moving = false; G.cheer = false;
    G.camx = 0; G.camy = camY;
    G.keys = [0 0 0 0];
    G.puzzle = roll_new_puzzle(ch);
    G.intro = true; G.intro_t = 0;
    fld = sprintf('storyText%d', ch);
    if isfield(H, fld)
        G.intro_len = numel(H.(fld));
    else
        G.intro_len = numel(H.storyText);
    end
end

function G = update_victory_stats(G, here)
% UPDATE_VICTORY_STATS  Assign final player rank and persist best score to highscore.mat.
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
% STEP_STATE  Advance gate animation, explorer movement, camera smoothing & wall limits.
    % Smoothly open or close the chamber gate progress parameter open_t in [0, 1]
    if G.opening
        G.open_t = min(1, G.open_t + dt / 3.2);
    else
        G.open_t = max(0, G.open_t - dt / 2.4);
    end
    G.shake_t = max(0, G.shake_t - dt * 1.6);
    if G.intro, G.intro_t = G.intro_t + dt; end
    if ~G.opening && ~G.intro && G.chamber <= 4, G.time = G.time + dt; end
    G.cheer = G.opening && G.open_t < 1;

    % Update explorer planar movement, facing yaw, and walking gait phase
    if ~G.intro && G.chamber <= 4
        d = [G.keys(4) - G.keys(3), G.keys(1) - G.keys(2)];
        G.moving = any(d ~= 0);
        if G.moving
            d = d / norm(d);
            G.px = G.px + 5.4 * d(1) * dt;
            G.py = G.py + 5.4 * d(2) * dt;
            target = atan2(-d(1), d(2));
            diff = mod(target - G.heading + pi, 2*pi) - pi;
            G.heading = G.heading + diff * min(1, 18 * dt);
            G.phase = G.phase + 11 * dt;
        end
    else
        G.moving = false;
    end

    % Exponential camera follow target with puzzle-sign offset and wrong-answer shake
    tx = 0.6 * G.px;
    ty = G.py - 6.5;
    if G.at_sign && ~G.opening
        tx = tx + 0.75;
        ty = ty + 1.10;
    elseif G.opening && G.open_t < 1
        ty = ty - 1.45 * sin(pi * G.open_t);
    end
    k = min(1, 12 * dt);
    G.camx = G.camx + (tx - G.camx) * k;
    G.camy = G.camy + (ty - G.camy) * k;
    if G.shake_t > 0
        G.camx = G.camx + 0.16 * sin(G.frame * 1.9) * G.shake_t;
    end

    % Clamp horizontal X movement to the playable walkway width of each chamber
    if G.chamber == 2 || G.chamber == 4
        G.px = max(-1.65, min(1.65, G.px));
    elseif G.chamber == 3
        G.px = max(-2.10, min(2.10, G.px));
    else
        G.px = max(-3.8, min(3.8, G.px));
    end

    % Halt Amani at the arcane riddle sign (STOP_Y) until the gate is unlocked
    STOP_Y = 3.0;
    if ~G.opening
        if G.py >= STOP_Y
            G.py = STOP_Y;
            G.moving = false;
            if ~G.at_sign
                G.at_sign = true;
                G.msg = 'The gate whispers. Speak your answer, then press Enter.';
                G.msg_col = [1 0.85 0.5]; G.msg_t = 99;
            end
        end
    else
        G.at_sign = false;
    end

    % Clamp forward/backward Y limits based on whether the exit gate has opened
    if G.open_t < 0.9
        G.py = max(-8.5, min(8.6, G.py));
    else
        G.py = max(-8.5, min(17, G.py));
        if G.py > 9.3 && G.py < 10.7
            G.px = max(-2.2, min(2.2, G.px));
        end
    end

    % Display chamber transition toast as Amani walks through the open threshold
    if G.py > 11 && G.opening && G.msg_t > 50
        if G.chamber == 1
            G.msg = 'Stepping into Chamber II: The Inferno...';
            G.msg_col = [1 0.55 0.25]; G.msg_t = 4;
        elseif G.chamber == 2
            G.msg = 'Crossing into Chamber III: The Void...';
            G.msg_col = [0.62 0.90 1.00]; G.msg_t = 4;
        elseif G.chamber == 3
            G.msg = 'Descending into Chamber IV: The Crystal Caverns...';
            G.msg_col = [0.35 0.92 1.00]; G.msg_t = 4;
        else
            G.msg = 'Claiming the Crystal of Zero in the Hidden Vault...';
            G.msg_col = [0.5 1 0.55]; G.msg_t = 4;
        end
    end

    % Count down temporary status banner messages
    G.msg_t = G.msg_t - dt;
    if G.msg_t < 0 && ~G.opening
        G.msg = ''; G.msg_t = 99;
        if G.at_sign
            G.msg = 'Speak your answer, then press Enter.'; G.msg_col = [1 0.85 0.5];
        end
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
function G = submit_answer(G)
% SUBMIT_ANSWER  Validate player numeric input against G.puzzle.answer and award Glory.
    if G.opening, return; end
    if ~G.at_sign
        G.msg = 'Approach the sign first, seeker.'; G.msg_col = [1 0.5 0.4]; G.msg_t = 3;
        return;
    end
    v = str2double(G.input);
    if isnan(v)
        G.msg = 'The gate hears nothing. Type a number first.'; G.msg_col = [1 0.5 0.4]; G.msg_t = 3;
    elseif v == G.puzzle.answer
        basePts = [200, 400, 600, 800];
        base    = basePts(max(1, min(4, G.chamber)));
        pts     = max(round(base * 0.20), base - round(base * 0.10) * G.wrong);

        G.tries = G.tries + 1; G.score = G.score + pts;
        G.opening = true; G.wrong = 0;
        G.msg = sprintf('The seal breaks!  +%d glory.  The old stone remembers you.', pts);
        G.msg_col = [0.5 1 0.55]; G.msg_t = 99;
        try_sfx('correct');
        try_sfx('gate');
    else
        G.wrong = G.wrong + 1; G.tries = G.tries + 1; G.shake_t = 1; G.input = '';
        G.msg = 'The gate stays silent. Think again, seeker.';
        if G.wrong >= 2, G.msg = 'Still silent. A faint voice offers a clue below.'; end
        G.msg_col = [1 0.4 0.35]; G.msg_t = 5;
        try_sfx('wrong');
    end
end

% ------------------------------------------------------------------------
function try_sfx(kind)
% TRY_SFX  Safely trigger a sound effect via sfx_play.m if available.
    try
        if exist('sfx_play', 'file') == 2
            sfx_play(kind);
        end
    catch
    end
end

function out = try_bgm(cmd)
% TRY_BGM  Safely control background music via bgm_play.m if available.
    out = false;
    try
        if exist('bgm_play', 'file') == 2
            out = bgm_play(cmd);
        end
    catch
    end
end

% ------------------------------------------------------------------------
function [boxH, txtH] = fade_out(fig, H, label, col)
% FADE_OUT  Smoothly fade the screen to black while displaying the next chamber title.
    if nargin < 4, col = [1.0 0.72 0.28]; end
    boxH = patch('Parent', H.ax, 'XData', [0 1 1 0], 'YData', [0 0 1 1], ...
        'FaceColor', [0.02 0.01 0.01], 'FaceAlpha', 0, 'EdgeColor', 'none', 'HitTest', 'off');
    txtH = text(H.ax, 0.5, 0.5, label, 'Color', col, 'FontSize', 22, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'Visible', 'off');
    for a = linspace(0, 1, 8)
        if ~ishandle(fig), return; end
        set(boxH, 'FaceAlpha', a);
        if a > 0.5, set(txtH, 'Visible', 'on'); end
        drawnow;
    end
    pause(0.15);
end

function fade_in(fig, boxH, txtH)
% FADE_IN  Fade the black transition curtain back out to reveal the new chamber.
    if ishandle(txtH), delete(txtH); end
    for a = linspace(1, 0, 8)
        if ~ishandle(fig), return; end
        if ishandle(boxH), set(boxH, 'FaceAlpha', a); end
        drawnow;
    end
    if ishandle(boxH), delete(boxH); end
end

% ------------------------------------------------------------------------
function save_shot(fig, here, name)
% SAVE_SHOT  Export a timestamped PNG screenshot into the screenshots/ folder.
    d = fullfile(here, 'screenshots');
    if ~exist(d, 'dir'), mkdir(d); end
    f = fullfile(d, sprintf('%s_%s.png', name, datestr(now, 'HHMMSS')));
    print(fig, '-dpng', '-r110', f);
    fprintf('Saved %s\n', f);
end

% ------------------------------------------------------------------------
function make_screenshots(fig, ax, S, H, here)
% MAKE_SCREENSHOTS  Capture a standard sequence of showcase views for documentation.
    d = fullfile(here, 'screenshots');
    if ~exist(d, 'dir'), mkdir(d); end
    G = getappdata(fig, 'G');
    G.intro = false;
    G.msg = ''; G.msg_t = 99;
    shots = {
        'm2_1_closed',           0.00, 1, '';
        'm2_2_bolt_sliding',     0.22, 1, '';
        'm2_3_gate_half_open',   0.65, 1, '';
        'm2_4_gate_open',        1.00, 1, '';
        'm2_5_top_view_ortho',   0.65, 2, '';
        'm2_6_side_view_ortho',  0.65, 3, ''};
    for k = 1:size(shots, 1)
        G.open_t = shots{k, 2}; G.view = shots{k, 3};
        G.px = 0; G.py = -2; G.moving = true; G.frame = 0; G.phase = 1.2; G.heading = 0; G.cheer = false;
        if k == 2, G.cheer = true; end
        G.at_sign = (k == 1);
        if k == 1, G.py = 3.0; G.moving = false; end
        if k == 3, G.py = 5; G.cheer = true; end
        if k == 4, G.py = 12.5; G.phase = 2.4; end
        G.opening = G.open_t > 0;
        if k == 1
            G.msg = 'The gate whispers. Speak your answer, then press Enter.'; G.msg_col = [1 0.85 0.5];
        elseif k == 4
            G.msg = 'The seal breaks!  +200 glory.  The old stone remembers you.'; G.msg_col = [0.5 1 0.55];
        else
            G.msg = '';
        end
        G.camx = 0.6 * G.px; G.camy = G.py - 6.5;
        draw_frame(ax, S, H, G, 1.3);
        drawnow;
        print(fig, '-dpng', '-r110', fullfile(d, [shots{k, 1} '.png']));
        fprintf('Saved %s\n', fullfile(d, [shots{k, 1} '.png']));
    end
end