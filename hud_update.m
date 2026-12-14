function hud_update(H, G)
% HUD_UPDATE  Zero-overhead cached HUD refresh with bold classic typography,
%             victory ranks, wrong-answer flash & live recording timer.
%
%   Updates all 2D heads-up display (HUD) elements overlaid on the 3D scene
%   only when their underlying values change, preventing unnecessary graphics
%   redraws and keeping frame rates high.
%
%   Inputs:
%     H - Struct of graphics handles created by hud_create.m (text labels,
%         panels, chamber progress pips, intro/victory overlay & badges)
%     G - Master game state struct containing current chamber, puzzle data,
%         score ("Glory"), attempts, timer, camera mode, input & flags
%
%   Author(s): Ahmed Hussein
%   Project:   Amani: 3D Chamber Adventure
%   Date:      December 2026

    % Cache previous UI strings/states so set() is only called when values change
    persistent cache

    % Unpack core puzzle and player state flags
    P      = G.puzzle;
    solved = G.opening;
    atsign = G.at_sign && ~solved;
    gold   = [1.00 0.85 0.48];

    % Determine active chamber index (1..4, or 5 for final victory screen)
    ch = 1;
    if isfield(G, 'chamber'), ch = G.chamber; end
    rn  = {'I', 'II', 'III', 'IV'};
    mid = dotchar();

    % Initialize or reset cache if the axes handle changed (e.g., on restart)
    if isempty(cache) || ~isequal(cache.ax, H.ax)
        cache = struct('ax', H.ax, 'ch', -1, 'introVis', '', 'cardVis', '', ...
            'sub', '', 'quest', '', 'score', '', 'stats', '', 'view', '', ...
            'msg', '', 'walkVis', '', 'banVis', '', 'introN', -1, 'introCh', -1, ...
            'ans', '', 'hint', '', 'head', '', 'flashVis', 'off', 'recStr', '');
    end

    % Theme accent colour palette matched to each chamber's atmosphere
    accents = {
        [0.99 0.85 0.48],  % I:   Imperial Gold
        [1.00 0.52 0.22],  % II:  Molten Ember
        [0.72 0.56 1.00],  % III: Astral Violet
        [0.34 0.92 1.00],  % IV:  Glacial Cyan
        [0.99 0.85 0.48]   % Win: Radiant Gold
    };
    accent = accents{min(ch, 5)};

    % Apply chamber-specific accent colour to HUD borders and highlights once per room
    if cache.ch ~= ch
        cache.ch = ch;
        set(H.topLine1,    'Color',     accent);
        set(H.cardOuter,   'EdgeColor', accent);
        set(H.cardGem,     'FaceColor', accent, 'EdgeColor', accent);
        set(H.ansBox,      'EdgeColor', accent);
        set(H.scrollOuter, 'EdgeColor', accent);
        set(H.quest,       'Color',     accent);
    end

    %% 0. Live Recording Badge & Wrong-Answer Crimson Screen Flash
    % Format elapsed MM:SS timer when MP4 video recording is active
    isRec = isfield(G, 'recording') && G.recording;
    if isRec
        rt = 0;
        if isfield(G, 'recTime'), rt = G.recTime; end
        rStr = sprintf('REC MP4  %d:%02d', floor(rt / 60), floor(mod(rt, 60)));
    else
        rStr = '';
    end
    if ~strcmp(cache.recStr, rStr)
        cache.recStr = rStr;
        if isempty(rStr)
            set(H.recBadge, 'Visible', 'off');
        else
            set(H.recBadge, 'String', rStr, 'Visible', 'on');
        end
    end

    % Fade out the red border flash smoothly after an incorrect answer
    if isfield(G, 'shake_t') && G.shake_t > 0.01
        if ~strcmp(cache.flashVis, 'on')
            cache.flashVis = 'on';
            set(H.wrongFlash, 'Visible', 'on');
        end
        set(H.wrongFlash, 'FaceAlpha', min(0.32, 0.32 * G.shake_t));
    elseif ~strcmp(cache.flashVis, 'off')
        cache.flashVis = 'off';
        set(H.wrongFlash, 'Visible', 'off');
    end

    %% 1. Story Opening Screen & Victory Epilogue
    % Toggle full-screen story card visibility when entering a chamber or winning
    vis = onoff(G.intro);
    if ~strcmp(cache.introVis, vis)
        cache.introVis = vis;
        set(H.intro, 'Visible', vis);
    end

    if G.intro
        % Select story text, title, subtitle, and prompt for the current stage
        if ch >= 5 && isfield(H, 'storyTextWin')
            nl = char(10);
            rk = 'TEMPLE SEEKER';
            if isfield(G, 'rank'), rk = G.rank; end
            recLine = '';
            if isfield(G, 'bestScore') && G.bestScore > 0
                tag = '';
                if isfield(G, 'isNewBest') && G.isNewBest
                    tag = ['   ' mid '   NEW RECORD!'];
                end
                recLine = [nl sprintf('Personal Best: %d Glory   %s   Best Time: %d:%02d%s', ...
                    G.bestScore, mid, floor(G.bestTime / 60), floor(mod(G.bestTime, 60)), tag)];
            end
            txt = [H.storyTextWin nl nl ...
                sprintf('Final Glory: %d / 2000   %s   Attempts: %d   %s   Time: %d:%02d', ...
                G.score, mid, G.tries, mid, floor(G.time / 60), floor(mod(G.time, 60))) recLine];
            ttlStr   = 'THE HIDDEN VAULT UNLOCKED';
            subStr   = ['RANK:  ' rk];
            doneHint = 'PRESS  [ENTER]  TO  PLAY  AGAIN   |   [ESC]  TO  EXIT';
        elseif ch == 4 && isfield(H, 'storyText4')
            txt      = H.storyText4;
            ttlStr   = 'CHAMBER IV: CRYSTAL CAVERNS';
            subStr   = ['THE HIDDEN VAULT   ' mid '   LINEAR EQUATIONS'];
            doneHint = 'PRESS  [ENTER]  OR  [W]  TO  ENTER  THE  SANCTUM';
        elseif ch == 3 && isfield(H, 'storyText3')
            txt      = H.storyText3;
            ttlStr   = 'CHAMBER III: THE VOID';
            subStr   = ['THE ASTRAL GATE   ' mid '   COLLAPSE TO ZERO'];
            doneHint = 'PRESS  [ENTER]  OR  [W]  TO  STEP  INTO  THE  VOID';
        elseif ch == 2 && isfield(H, 'storyText2')
            txt      = H.storyText2;
            ttlStr   = 'CHAMBER II: THE INFERNO';
            subStr   = ['CRUCIBLE OF DETERMINANTS   ' mid '   2x2 MATRICES'];
            doneHint = 'PRESS  [ENTER]  OR  [W]  TO  ENTER  THE  INFERNO';
        else
            txt      = H.storyText;
            ttlStr   = 'THE TEMPLE OF NUMBERS';
            subStr   = ['CHAPTER I   ' mid '   THE GATE OF DIRECTION'];
            doneHint = 'PRESS  [ENTER]  OR  [W]  TO  BEGIN  YOUR  JOURNEY';
        end

        % Update story headers and scale font size to match current window height
        if cache.introCh ~= ch
            cache.introCh = ch;
            cache.introN  = -1;
            set([H.introTitle, H.introTitleBv, H.introTitleSh], 'String', ttlStr);
            set(H.introTitle, 'Color', accent);
            set(H.introSub,   'String', subStr);

            pos = getpixelposition(ancestor(H.ax, 'figure'));
            sc  = max(1.0, min(1.18, pos(4) / 540));
            if ch >= 5
                set([H.introBody, H.introBodySh], 'FontSize', round(14.0 * sc * 2) / 2);
            else
                bFS = getappdata(H.introBody, 'baseFS');
                if ~isempty(bFS)
                    set([H.introBody, H.introBodySh], 'FontSize', round(bFS * sc * 2) / 2);
                end
            end
        end

        % Reveal chapter intro text progressively like a typewriter (38 chars/sec)
        if ch >= 5
            n = numel(txt);
        else
            n = min(numel(txt), max(1, floor(G.intro_t * 38)));
        end
        if cache.introN ~= n
            cache.introN = n;
            set([H.introBody, H.introBodySh], 'String', txt(1:n));
            if n < numel(txt)
                set(H.introHint, 'String', 'PRESS  [SPACE]  TO  REVEAL  ALL   |   [ENTER]  TO  START');
            else
                set(H.introHint, 'String', doneHint);
            end
        end
        return
    end

    %% 2. Top Bar & Chamber Seals
    % Update current objective prompt based on player proximity and gate state
    if solved
        quest = 'Quest: Pass through the open gate';
    elseif atsign
        quest = 'Quest: Speak the answer to the gate';
    else
        quest = 'Quest: Approach the arcane sign';
    end

    subStr = ['Chamber ' rn{min(ch, 4)} '  ' mid '  ' P.place];
    if ~strcmp(cache.sub, subStr)
        cache.sub = subStr;
        set([H.sub, H.subSh], 'String', subStr);
    end
    if ~strcmp(cache.quest, quest)
        cache.quest = quest;
        set([H.quest, H.questSh], 'String', quest);
    end

    % Refresh Glory score, attempts counter, elapsed timer, and active camera label
    scStr = sprintf('GLORY %d', G.score);
    if ~strcmp(cache.score, scStr)
        cache.score = scStr;
        set([H.score, H.scoreBv, H.scoreSh], 'String', scStr);
    end

    stStr = sprintf('Attempts %d   %s   Time %d:%02d', ...
        G.tries, mid, floor(G.time / 60), floor(mod(G.time, 60)));
    if ~strcmp(cache.stats, stStr)
        cache.stats = stStr;
        set(H.stats, 'String', stStr);
    end

    names = {['Camera 1  ' mid '  Follow (Perspective)'], ...
             ['Camera 2  ' mid '  Top Map (Orthographic)'], ...
             ['Camera 3  ' mid '  Side View (Orthographic)'], ...
             ['Camera 4  ' mid '  Showcase Orbit (360°)']};
    vIdx = max(1, min(numel(names), G.view));
    if ~strcmp(cache.view, names{vIdx})
        cache.view = names{vIdx};
        set(H.view, 'String', cache.view);
    end

    % Colour the 4 chamber seal indicators: green = cleared, pulsing gold = active, dim = locked
    for k = 1:4
        if k < ch || (k == ch && solved)
            set(H.pip(k), 'FaceColor', [0.42 0.92 0.52]);
        elseif k == ch
            pulse = 0.85 + 0.15 * sin(G.frame * 0.12);
            set(H.pip(k), 'FaceColor', min(1, gold * pulse));
        else
            set(H.pip(k), 'FaceColor', [0.44 0.39 0.32]);
        end
    end

    %% 3. Question & Bold Math Dialogue Box
    % Show the riddle card only when Amani stands near the chamber sign
    cvis = onoff(atsign);
    if ~strcmp(cache.cardVis, cvis)
        cache.cardVis = cvis;
        set(H.cardParts, 'Visible', cvis);
    end
    if atsign
        topic = 'Vectors'; if isfield(P, 'topic'), topic = P.topic; end
        pref  = 'A . B =  '; if isfield(P, 'prefix'), pref = P.prefix; end

        % Populate riddle lines when entering a new puzzle
        cardKey = [P.place '|' P.line1 '|' P.line2];
        if ~strcmp(cache.head, cardKey)
            cache.head = cardKey;
            set(H.cHead,    'String', upper(P.place));
            set(H.cChamber, 'String', ['Chamber ' rn{min(ch, 4)} '  ' mid '  ' topic], 'Color', accent);
            set(H.cWhisper, 'String', P.whisper);
            set(H.cA,       'String', P.line1);
            set(H.cB,       'String', P.line2);
            set(H.cAsk,     'String', P.ask, 'Color', accent);
        end

        % Render typed player answer with a blinking text cursor
        cur = '|'; if mod(floor(G.frame / 18), 2) == 1, cur = ' '; end
        ansStr = [pref G.input cur];
        if ~strcmp(cache.ans, ansStr)
            cache.ans = ansStr;
            set(H.cAns, 'String', ansStr);
        end

        % Reveal the puzzle hint automatically after 2 incorrect attempts
        if G.wrong >= 2
            hintKey = P.hint;
        else
            hintKey = '';
        end
        if ~strcmp(cache.hint, hintKey)
            cache.hint = hintKey;
            if isempty(hintKey)
                set(H.cHint, 'String', '');
            else
                k = find(hintKey == ':', 1);
                if ~isempty(k)
                    set(H.cHint, 'String', {hintKey(1:k), strtrim(hintKey(k+1:end))});
                else
                    set(H.cHint, 'String', hintKey);
                end
            end
        end
    end

    %% 4. Prompts & Banners
    % Show walking prompt while exploring, and gate-unlocked banner while gate opens
    wvis = onoff(~solved && ~atsign);
    if ~strcmp(cache.walkVis, wvis)
        cache.walkVis = wvis;
        set(H.walk, 'Visible', wvis);
    end

    bvis = onoff(solved && G.open_t < 1);
    if ~strcmp(cache.banVis, bvis)
        cache.banVis = bvis;
        set([H.banner, H.bannerBevel, H.bannerShadow], 'Visible', bvis);
    end

    % Display temporary feedback toast messages (e.g., wrong-answer alerts)
    if ~strcmp(cache.msg, G.msg)
        cache.msg = G.msg;
        if isempty(G.msg)
            set(H.msg, 'Visible', 'off');
        else
            set(H.msg, 'String', G.msg, 'EdgeColor', G.msg_col, ...
                'Color', G.msg_col * 0.35 + 0.65, 'Visible', 'on');
        end
    end
end

function s = onoff(tf)
% ONOFF  Convert a logical true/false flag into MATLAB's 'on'/'off' property string.
    if tf, s = 'on'; else, s = 'off'; end
end