function Play_Mac_Optimized(target, varargin)
% PLAY_MAC_OPTIMIZED  Dedicated Apple Silicon (M2-Series) runtime optimizer &
%                     cross-platform launcher for Math Temple Run.
%                     Leaves all existing project files untouched.
%
% Usage:
%   Play_Mac_Optimized              -> Launch game with M2 Retina/Metal tuning
%   Play_Mac_Optimized('lite')      -> Force lightweight mesh mode
%   Play_Mac_Optimized('video')     -> Launch & record 20 FPS MP4 showcase
%   Play_Mac_Optimized('debug')     -> Launch run_debug(1) with M2 tuning
%   Play_Mac_Optimized(3)           -> Jump directly to Chamber 3 via run_debug(3)

    if nargin < 1 || isempty(target)
        target = 'play';
    end

    here = fileparts(mfilename('fullpath'));
    addpath(here);

    cleanupObjs = {}; %#ok<NASGU>
    forceLite   = false;

    if ismac
        profile = detect_m2_environment();
        fprintf('>> [macOS Profile] Chip: %s | Arch: %s | LowPower: %d | SW-GL: %d\n', ...
            profile.chip, profile.arch, profile.lowPower, profile.swOpenGL);

        % 1. Save & override root graphics defaults to bypass 4x Retina MSAA & subpixel lag
        origFigSmooth  = get(groot, 'DefaultFigureGraphicsSmoothing');
        origTextSmooth = get(groot, 'DefaultTextFontSmoothing');
        set(groot, 'DefaultFigureGraphicsSmoothing', 'off');
        set(groot, 'DefaultTextFontSmoothing',     'off');

        % 2. Re-apply M2 Metal/Retina optimizations after every chamber cla(ax) reset
        tmr = timer( ...
            'ExecutionMode', 'fixedSpacing', ...
            'Period',        0.30, ...
            'BusyMode',      'drop', ...
            'TimerFcn',      @(~,~) tune_m2_render_pipeline());

        cleanupObjs = { ...
            onCleanup(@() restore_groot(origFigSmooth, origTextSmooth)), ...
            onCleanup(@() stop_and_delete_timer(tmr)) ...
        };
        start(tmr);

        % 3. Scenario routing for M2 MacBook Air / Pro:
        %    - Native M2 (maca64) + Hardware GL + Normal Power -> Full visuals ('play')
        %    - Rosetta 2 (maci64) OR Low Power Mode OR SW GL   -> Auto-switch to 'lite'
        if profile.isRosetta || profile.lowPower || profile.swOpenGL
            forceLite = true;
            if ischar(target) && strcmpi(strtrim(target), 'play')
                fprintf('>> Applying M2 power/Rosetta safeguard: switching to lite geometry.\n');
                target = 'lite';
            end
        end
    end

    % 4. Dispatch cleanly to run_debug or run_project
    if isnumeric(target)
        if forceLite && numel(varargin) < 2
            if isempty(varargin)
                varargin = {true, true};
            else
                varargin{2} = true;
            end
        end
        run_debug(target, varargin{:});
    elseif ischar(target) && strcmpi(strtrim(target), 'debug')
        run_debug(varargin{:});
    else
        run_project(target);
    end
end

% ------------------------------------------------------------------------
function profile = detect_m2_environment()
% Probes macOS hardware, architecture (maca64 vs maci64), battery Low Power
% Mode, and OpenGL renderer without requiring any MATLAB toolboxes.
    profile.arch      = computer('arch');
    profile.isRosetta = strcmpi(profile.arch, 'maci64');
    profile.chip      = 'Apple Silicon / Mac';
    profile.isM2      = false;
    profile.lowPower  = false;
    profile.swOpenGL  = false;

    try
        [st, out] = system('sysctl -n machdep.cpu.brand_string');
        if st == 0 && ~isempty(strtrim(out))
            profile.chip = strtrim(out);
            profile.isM2 = contains(profile.chip, 'M2', 'IgnoreCase', true);
        end
    catch
    end

    try
        [st, pOut] = system('pmset -g');
        if st == 0 && contains(pOut, 'lowpowermode')
            tok = regexp(pOut, 'lowpowermode\s+(\d+)', 'tokens', 'once');
            if ~isempty(tok) && strcmp(tok{1}, '1')
                profile.lowPower = true;
            end
        end
    catch
    end

    try
        gl = opengl('data');
        if isfield(gl, 'Software') && gl.Software
            profile.swOpenGL = true;
        end
    catch
    end
end

% ------------------------------------------------------------------------
function tune_m2_render_pipeline()
% Optimizes active Math Temple Run figures for Apple Metal's OpenGL translation:
%   1. Keeps Retina GraphicsSmoothing & FontSmoothing off (saves ~75% fill-rate).
%   2. Converts translucent 3D floor shadow discs to opaque so Metal skips
%      per-triangle depth alpha-sorting, while leaving 2D Liquid-Glass HUD intact.
    try
        figs = findall(groot, 'Type', 'figure');
        for f = 1:numel(figs)
            fig = figs(f);
            if ~ishandle(fig), continue; end
            nm = get(fig, 'Name');
            if ~contains(nm, 'Math Temple Run'), continue; end

            if strcmp(get(fig, 'GraphicsSmoothing'), 'on')
                set(fig, 'GraphicsSmoothing', 'off');
            end

            txts = findall(fig, 'Type', 'text');
            for k = 1:numel(txts)
                h = txts(k);
                if ishandle(h) && ~isappdata(h, 'm2Tuned')
                    set(h, 'FontSmoothing', 'off');
                    setappdata(h, 'm2Tuned', true);
                end
            end

            axs = findall(fig, 'Type', 'axes');
            for a = 1:numel(axs)
                ax = axs(a);
                if ~ishandle(ax), continue; end
                zl = get(ax, 'ZLim');
                if numel(zl) == 2 && (zl(2) - zl(1)) > 2.5   % 3D world axes only
                    patches = findobj(ax, 'Type', 'patch');
                    for p = 1:numel(patches)
                        hp = patches(p);
                        if ~ishandle(hp) || isappdata(hp, 'm2Tuned'), continue; end
                        fa = get(hp, 'FaceAlpha');
                        zd = get(hp, 'ZData');
                        if isnumeric(fa) && fa < 1 && ~isempty(zd) && (max(zd(:)) - min(zd(:))) < 0.05
                            set(hp, 'FaceAlpha', 1.0);
                        end
                        setappdata(hp, 'm2Tuned', true);
                    end
                end
            end
        end
    catch
    end
end

function restore_groot(figSmooth, textSmooth)
    try
        set(groot, 'DefaultFigureGraphicsSmoothing', figSmooth);
        set(groot, 'DefaultTextFontSmoothing',     textSmooth);
    catch
    end
end

function stop_and_delete_timer(tmr)
    try
        if isvalid(tmr)
            stop(tmr);
            delete(tmr);
        end
    catch
    end
end