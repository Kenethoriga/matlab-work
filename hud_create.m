function H = hud_create(fig)
% HUD_CREATE  High-legibility carved-stone & gold temple HUD with italic story
%             scrolls, balanced chamber scaling & clickable bottom controls.
%
%   Builds the full 2D heads-up display (HUD) overlay on top of the 3D
%   figure window, including the header bar, four chamber seal pips,
%   recording badge, Glory score counter, gilded riddle dialogue card,
%   clickable bottom shortcut bar, and animated story/victory scrolls.
%
%   Input:
%     fig - Parent MATLAB figure handle hosting the 3D scene
%
%   Output:
%     H   - Struct containing all 2D graphics handles and story text strings
%           used by hud_update.m
%
%   Author(s): Ahmed Hussein
%   Course:    3D Computer Graphics & Interactive Simulation
%   Project:   Amani: 3D Chamber Adventure
%   Date:      December 2026

    % Base temple colour palette and decorative separator symbol
    gold      = [0.99 0.85 0.48];
    goldB     = [0.56 0.36 0.12];
    goldD     = [0.62 0.48 0.22];
    parchment = [0.99 0.95 0.87];
    cyan      = [0.58 0.93 1.00];
    dark      = [0.032 0.029 0.038];
    mid       = dotchar();

    % Create full-window normalized overlay axes (HitTest off so 3D mouse orbit works)
    H.ax = axes('Parent', fig, 'Position', [0 0 1 1], 'XLim', [0 1], 'YLim', [0 1], ...
        'Visible', 'off', 'HitTest', 'off');
    hold(H.ax, 'on');

    % Handle groups used at the end for font family assignment and resizing
    titleGrp  = gobjects(0);
    scrollGrp = gobjects(0);
    hudGrp    = gobjects(0);
    mathGrp   = gobjects(0);

    %% 1. Wrong-Answer Crimson Screen Border Flash
    % Hollow rectangular frame around the viewport edges that flashes on wrong answers
    flashV = [0 0; 1 0; 1 1; 0 1; 0.012 0.076; 0.988 0.076; 0.988 0.872; 0.012 0.872];
    flashF = [1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
    H.wrongFlash = patch('Parent', H.ax, 'Vertices', flashV, 'Faces', flashF, ...
        'FaceColor', [0.95 0.12 0.10], 'FaceAlpha', 0.01, 'EdgeColor', 'none', ...
        'HitTest', 'off', 'Visible', 'off');

    %% 2. Top Header Ribbon, Bottom Bar & Corner Brackets
    % Draw dark stone background bars, gilded divider lines, and four corner ornaments
    rectp(H.ax, 0, 0.872, 1, 0.128, [0.026 0.023 0.032], 1.0, 'none');
    rectp(H.ax, 0, 0.924, 1, 0.076, [0.018 0.016 0.024], 1.0, 'none');
    rectp(H.ax, 0, 0,     1, 0.076, dark, 1.0, 'none');

    line(H.ax, [0.024 0.976], [0.924 0.924], 'Color', goldD * 0.65, 'LineWidth', 0.7);
    H.topLine1 = line(H.ax, [0 1], [0.872 0.872], 'Color', gold * 0.92, 'LineWidth', 1.8);
    H.topLine2 = line(H.ax, [0 1], [0.865 0.865], 'Color', goldD,       'LineWidth', 0.8);
    H.botLine  = line(H.ax, [0 1], [0.076 0.076], 'Color', goldD,       'LineWidth', 1.2);

    corner(H.ax, 0.006, 0.009,  1,  1, gold * 0.88, 0.020, 0.042);
    corner(H.ax, 0.994, 0.009, -1,  1, gold * 0.88, 0.020, 0.042);
    corner(H.ax, 0.006, 0.991,  1, -1, gold * 0.88, 0.020, 0.042);
    corner(H.ax, 0.994, 0.991, -1, -1, gold * 0.88, 0.020, 0.042);

    %% 3. Main Header, Subtitle & Quest
    % Beveled game title, current chamber subtitle, and active quest objective
    [tSh, tBv, H.title] = bevel_text(H.ax, 0.024, 0.960, ...
        'MATH TEMPLE RUN', 20.5, gold, goldB, 'left');
    titleGrp = [titleGrp, tSh, tBv, H.title];

    H.subSh = text(H.ax, 0.0252, 0.8965, '', 'Color', [0 0 0], ...
        'FontSize', 13.0, 'FontWeight', 'bold', 'Interpreter', 'none', 'HitTest', 'off');
    H.sub   = text(H.ax, 0.024,  0.898,  '', 'Color', parchment, ...
        'FontSize', 13.0, 'FontWeight', 'bold', 'Interpreter', 'none', 'HitTest', 'off');

    H.questSh = text(H.ax, 0.0235, 0.8405, '', 'Color', [0 0 0], ...
        'FontSize', 12.8, 'FontWeight', 'bold', 'Interpreter', 'none', 'HitTest', 'off');
    H.quest   = text(H.ax, 0.022,  0.842,  '', 'Color', gold, ...
        'FontSize', 12.8, 'FontWeight', 'bold', 'Interpreter', 'none', 'HitTest', 'off');
    hudGrp = [hudGrp, H.subSh, H.sub, H.questSh, H.quest];

    %% 4. Four Chamber Seals (Top Center) & Recording Indicator
    % Four diamond badges tracking progress across Chambers I-IV plus MP4 recording tag
    H.pip = gobjects(1, 4);
    px = [0.422 0.474 0.526 0.578];
    rn = {'I', 'II', 'III', 'IV'};
    for k = 1:4
        H.pip(k) = diamond(H.ax, px(k), 0.958, 0.021, 0.033, [0.44 0.39 0.32], gold);
        titleGrp(end+1) = text(H.ax, px(k), 0.958, rn{k}, 'Color', [0.05 0.04 0.04], ...
            'FontSize', 12.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', ...
            'Interpreter', 'none', 'HitTest', 'off');
    end
    hudGrp(end+1) = text(H.ax, 0.5, 0.898, 'THE FOUR SEALS  (IV IS THE HIDDEN VAULT)', ...
        'Color', [0.92 0.85 0.70], 'FontSize', 10.0, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');

    H.recBadge = text(H.ax, 0.725, 0.960, 'REC MP4  0:00', 'Color', [1.0 0.36 0.32], ...
        'FontSize', 10.8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', ...
        'BackgroundColor', [0.22 0.03 0.03], 'EdgeColor', [1.0 0.28 0.24], ...
        'Margin', 5, 'LineWidth', 1.3, 'Interpreter', 'none', 'HitTest', 'off', 'Visible', 'off');
    hudGrp(end+1) = H.recBadge;

    %% 5. Glory Counter, Stats & Camera Label
    % Top-right score readout, attempts/timer line, and active camera mode label
    [H.scoreSh, H.scoreBv, H.score] = bevel_text(H.ax, 0.976, 0.960, ...
        'GLORY 0', 20.0, [1.0 0.91 0.54], goldB, 'right');
    titleGrp = [titleGrp, H.scoreSh, H.scoreBv, H.score];

    H.stats = text(H.ax, 0.976, 0.898, '', 'Color', parchment, 'FontSize', 12.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'right', 'Interpreter', 'none', 'HitTest', 'off');
    hudGrp(end+1) = H.stats;

    H.view  = text(H.ax, 0.978, 0.098, '', 'Color', cyan, 'FontSize', 11.8, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'right', 'Interpreter', 'none', 'HitTest', 'off');
    hudGrp(end+1) = H.view;

    %% 6. Message, "Seal Broken" Banner & Walk Prompt (Clear of Quest Text)
    % Center-screen feedback toast, gate-unlock banner, and movement hint bar
    H.msg = text(H.ax, 0.5, 0.782, '', 'Color', parchment, 'FontSize', 13.0, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none', 'BackgroundColor', [0.045 0.042 0.052], ...
        'EdgeColor', gold * 0.85, 'Margin', 6, 'LineWidth', 1.4, 'HitTest', 'off', 'Visible', 'off');

    [H.bannerShadow, H.bannerBevel, H.banner] = bevel_text(H.ax, 0.500, 0.640, ...
        'THE SEAL IS BROKEN!', 26, gold, goldB, 'center');
    set([H.bannerShadow, H.bannerBevel, H.banner], 'Visible', 'off');
    titleGrp = [titleGrp, H.bannerShadow, H.bannerBevel, H.banner];

    H.walk = text(H.ax, 0.5, 0.128, ['Approach the arcane sign   ' mid '   W A S D  or  Arrow Keys'], ...
        'Color', parchment, 'FontSize', 13.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', ...
        'Interpreter', 'none', 'BackgroundColor', [0.045 0.042 0.052], 'EdgeColor', gold * 0.82, ...
        'Margin', 7, 'LineWidth', 1.4, 'HitTest', 'off');
    hudGrp = [hudGrp, H.msg, H.walk];

    %% 7. Gilded Riddle Tablet (Left Panel — Clean Minimal & Fullscreen Fit)
    % Left-side interactive puzzle card displayed when Amani approaches a sign
    x0 = 0.015; y0 = 0.092; w = 0.392; h = 0.550;
    cx = x0 + w / 2;
    P  = gobjects(1, 0);

    % Drop shadow, gradient tablet frame, and inner border
    P(end+1) = tablet(H.ax, x0 + 0.005, y0 - 0.008, w, h, 0.012, [0.01 0.01 0.012], 1.0, 'none', 0.5);
    H.cardOuter = grad_tablet(H.ax, x0, y0, w, h, 0.012, ...
        [0.145 0.122 0.098], [0.048 0.043 0.048], 1.0, gold * 0.92, 1.8);
    P(end+1) = H.cardOuter;

    H.cardInner = tablet(H.ax, x0 + 0.008, y0 + 0.010, w - 0.016, h - 0.020, ...
        0.008, 'none', 0.0, goldD * 0.85, 0.8);
    P(end+1) = H.cardInner;

    % Puzzle header, chamber topic, atmospheric whisper, and ornamental divider
    H.cHead = text(H.ax, cx, y0 + h - 0.040, '', 'Color', gold, 'FontSize', 15.2, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    titleGrp(end+1) = H.cHead; P(end+1) = H.cHead;

    H.cChamber = text(H.ax, cx, y0 + h - 0.078, '', 'Color', gold, 'FontSize', 11.2, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    hudGrp(end+1) = H.cChamber; P(end+1) = H.cChamber;

    H.cWhisper = text(H.ax, cx, y0 + h - 0.114, '', 'Color', [0.94 0.88 0.76], 'FontSize', 9.6, ...
        'FontWeight', 'bold', 'FontAngle', 'italic', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    scrollGrp(end+1) = H.cWhisper; P(end+1) = H.cWhisper;

    yd = y0 + h - 0.148;
    P(end+1) = line(H.ax, [x0 + 0.022, cx - 0.016], [yd yd], 'Color', goldD, 'LineWidth', 1.0);
    P(end+1) = line(H.ax, [cx + 0.016, x0 + w - 0.022], [yd yd], 'Color', goldD, 'LineWidth', 1.0);
    H.cardGem = diamond(H.ax, cx, yd, 0.006, 0.010, gold, gold);
    P(end+1) = H.cardGem;

    % Puzzle equations/vectors, question prompt, input box, and hint line
    H.cA = text(H.ax, cx, y0 + 0.334, '', 'Color', [1.0 0.98 0.93], 'FontSize', 15.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    H.cB = text(H.ax, cx, y0 + 0.272, '', 'Color', [0.95 0.97 1.00], 'FontSize', 15.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    mathGrp = [mathGrp, H.cA, H.cB];
    P = [P, H.cA, H.cB];

    H.cAsk = text(H.ax, cx, y0 + 0.210, '', 'Color', gold, 'FontSize', 12.4, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    hudGrp(end+1) = H.cAsk; P(end+1) = H.cAsk;

    lblEnter = text(H.ax, cx, y0 + 0.166, 'TYPE ANSWER  &  PRESS [ENTER]', ...
        'Color', [0.88 0.93 0.98], 'FontSize', 9.5, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    hudGrp(end+1) = lblEnter; P(end+1) = lblEnter;

    H.ansBox = grad_tablet(H.ax, x0 + 0.024, y0 + 0.072, w - 0.048, 0.070, 0.006, ...
        [0.03 0.055 0.08], [0.055 0.095 0.135], 1.0, gold * 0.92, 1.8);
    P(end+1) = H.ansBox;

    H.cAns = text(H.ax, cx, y0 + 0.107, '', 'Color', [1.0 0.98 0.92], 'FontSize', 18.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    mathGrp(end+1) = H.cAns; P(end+1) = H.cAns;

    H.cHint = text(H.ax, cx, y0 + 0.036, '', 'Color', [0.98 0.84 0.50], 'FontSize', 9.8, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    hudGrp(end+1) = H.cHint; P(end+1) = H.cHint;

    H.cardParts = P;

    %% 8. Clean Bottom Control Bar (Bold Readable Text + Mouse Click Zones)
    % Bottom hotkey legend paired with invisible clickable hitboxes for mouse users
    diamond(H.ax, 0.015, 0.038, 0.005, 0.009, gold, goldD);
    diamond(H.ax, 0.985, 0.038, 0.005, 0.009, gold, goldD);

    sep = [' ' mid ' '];
    barStr = ['MOVE [W A S D]' sep 'ANSWER [0-9]' sep 'CONFIRM [ENTER]' sep ...
              'CAMERA [V]' sep 'NEW RIDDLE [R]' sep 'MUTE [M]' sep ...
              'SNAPSHOT [P]' sep 'VIDEO [O]' sep 'EXIT [ESC]'];
    hBar = text(H.ax, 0.500, 0.038, barStr, 'Color', parchment, 'FontSize', 9.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    hudGrp(end+1) = hBar;

    clickZones = {
        0.280, 0.385, 'enter';
        0.402, 0.475, 'v';
        0.492, 0.590, 'r';
        0.608, 0.668, 'm';
        0.684, 0.770, 'p';
        0.786, 0.854, 'o';
        0.870, 0.942, 'escape';
    };
    for k = 1:size(clickZones, 1)
        x1 = clickZones{k,1}; x2 = clickZones{k,2}; cmd = clickZones{k,3};
        patch('Parent', H.ax, 'XData', [x1 x2 x2 x1], 'YData', [0.010 0.010 0.066 0.066], ...
            'FaceColor', [1 1 1], 'FaceAlpha', 0.001, 'EdgeColor', 'none', ...
            'HitTest', 'on', 'PickableParts', 'all', ...
            'ButtonDownFcn', @(~,~) queue_ui_cmd(fig, cmd));
    end

    %% 9. Story Opening Screens (Bold Italic Serif Text)
    % Full-screen narrative scroll copy for Chambers I-IV and the final victory epilogue
    nl = char(10);
    H.storyText = ['Long ago, the mathematicians of the Rift built a temple of stone' nl ...
        'and sealed every chamber behind a gate that listens for one thing:' nl ...
        'the right answer.' nl nl ...
        'You are Amani, an explorer who followed a torch-lit tunnel' nl ...
        'into the dark. Beyond four sealed gates lies the Crystal of Zero,' nl ...
        'the first number ever written.' nl nl ...
        'Walk to each sign, solve its puzzle, and the temple will let you pass.'];

    H.storyText2 = ['Beyond the Gate of Direction, the stone grows blistering hot.' nl ...
        'You descend into the Inferno — a volcanic rift where rivers of' nl ...
        'molten fire carve through blackened obsidian.' nl nl ...
        'Ahead stands the Iron Gate of the Crucible. Its molten seal' nl ...
        'demands the determinant of a 2x2 matrix to break.' nl nl ...
        'Cross the diagonals, subtract with care, and claim the second seal.'];

    H.storyText3 = ['Beyond the Crucible, the heat vanishes in an instant.' nl ...
        'The floor gives way to an endless, star-strewn chasm where' nl ...
        'broken obsidian stones drift in complete silence.' nl nl ...
        'Ahead floats the Astral Gate, orbiting a spinning singularity.' nl ...
        'Find the value of x that collapses the matrix determinant to zero,' nl ...
        'and the path to the Hidden Vault will open.'];

    H.storyText4 = ['Through the Astral Gate lies the temple''s deepest secret:' nl ...
        'a luminous cavern of towering cyan crystal spires, mossy' nl ...
        'ruins, and drifting golden fireflies.' nl nl ...
        'Before the final Sanctum Gate stands the Fourth Seal.' nl ...
        'Balance the linear equation on both sides to isolate x,' nl ...
        'and claim the Crystal of Zero within the Hidden Vault.'];

    H.storyTextWin = ['All four ancient seals have shattered before Amani''s intellect.' nl ...
        'Vectors, Determinants, Singularities, and Linear Equations' nl ...
        'yielded their secrets, unveiling the radiant Crystal of Zero.' nl nl ...
        'The Math Temple remembers your name forever, seeker.'];

    % Build decorative parchment scroll backdrop, title, body text, and prompt bar
    I = gobjects(1, 0);
    I(end+1) = rectp(H.ax, 0, 0, 1, 1, [0.015 0.012 0.016], 1.0, 'none');

    H.scrollOuter = grad_tablet(H.ax, 0.035, 0.040, 0.930, 0.920, 0.022, ...
        [0.095 0.078 0.068], [0.032 0.026 0.030], 1.0, gold, 2.4);
    I(end+1) = H.scrollOuter;
    I(end+1) = tablet(H.ax, 0.050, 0.060, 0.900, 0.880, 0.016, 'none', 0, goldD, 0.9);
    I(end+1) = diamond(H.ax, 0.075, 0.915, 0.008, 0.015, gold, gold);
    I(end+1) = diamond(H.ax, 0.925, 0.915, 0.008, 0.015, gold, gold);
    I(end+1) = diamond(H.ax, 0.075, 0.090, 0.008, 0.015, gold, gold);
    I(end+1) = diamond(H.ax, 0.925, 0.090, 0.008, 0.015, gold, gold);

    [H.introTitleSh, H.introTitleBv, H.introTitle] = bevel_text(H.ax, 0.500, 0.888, ...
        'THE TEMPLE OF NUMBERS', 23.0, gold, goldB, 'center');
    titleGrp = [titleGrp, H.introTitleSh, H.introTitleBv, H.introTitle];

    I(end+1) = line(H.ax, [0.16 0.455], [0.830 0.830], 'Color', goldD, 'LineWidth', 1.3);
    I(end+1) = line(H.ax, [0.545 0.84], [0.830 0.830], 'Color', goldD, 'LineWidth', 1.3);
    I(end+1) = diamond(H.ax, 0.5, 0.830, 0.012, 0.022, gold, gold);
    I(end+1) = diamond(H.ax, 0.468, 0.830, 0.005, 0.009, goldD, goldD);
    I(end+1) = diamond(H.ax, 0.532, 0.830, 0.005, 0.009, goldD, goldD);

    H.introSub = text(H.ax, 0.5, 0.782, ['CHAPTER I   ' mid '   THE GATE OF DIRECTION'], ...
        'Color', [0.96 0.85 0.62], 'FontSize', 15.0, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    hudGrp(end+1) = H.introSub;

    I(end+1) = grad_tablet(H.ax, 0.068, 0.198, 0.864, 0.544, 0.016, ...
        [0.13 0.105 0.085], [0.055 0.045 0.042], 1.0, gold * 0.88, 1.5);
    I(end+1) = tablet(H.ax, 0.078, 0.212, 0.844, 0.516, 0.012, 'none', 0, goldD * 0.75, 0.8);
    I(end+1) = line(H.ax, [0.28 0.72], [0.714 0.714], 'Color', goldD * 0.80, 'LineWidth', 0.9);
    I(end+1) = line(H.ax, [0.28 0.72], [0.226 0.226], 'Color', goldD * 0.80, 'LineWidth', 0.9);
    I(end+1) = diamond(H.ax, 0.5, 0.714, 0.005, 0.009, gold, gold);
    I(end+1) = diamond(H.ax, 0.5, 0.226, 0.005, 0.009, gold, gold);

    H.introBodySh = text(H.ax, 0.502, 0.695, '', 'Color', [0.02 0.01 0.01], 'FontSize', 17.5, ...
        'FontWeight', 'bold', 'FontAngle', 'italic', 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'top', 'Interpreter', 'none', 'HitTest', 'off');
    H.introBody = text(H.ax, 0.500, 0.698, '', 'Color', [0.99 0.94 0.80], 'FontSize', 17.5, ...
        'FontWeight', 'bold', 'FontAngle', 'italic', 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'top', 'Interpreter', 'none', 'HitTest', 'off');
    scrollGrp = [scrollGrp, H.introBodySh, H.introBody];

    I(end+1) = grad_tablet(H.ax, 0.18, 0.098, 0.64, 0.076, 0.008, ...
        [0.05 0.085 0.11], [0.03 0.05 0.07], 1.0, cyan * 0.88, 1.5);
    H.introHint = text(H.ax, 0.5, 0.136, 'PRESS  [ENTER]  OR  [W]  TO  CONTINUE', ...
        'Color', cyan, 'FontSize', 14.0, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none', 'HitTest', 'off');
    hudGrp(end+1) = H.introHint;

    H.intro = [I, H.introTitleSh, H.introTitleBv, H.introTitle, H.introSub, H.introBodySh, H.introBody, H.introHint];
    set(H.intro, 'Visible', 'off');

    %% 10. Apply Classic Wide Bold Font Stack + Balanced Window Scaling
    % Assign cross-platform serif/sans/monospace fonts and attach resize scaling callback
    try
        fonts = listfonts;
        fTitle  = pickfont(fonts, {'Palatino Linotype', 'Book Antiqua', 'Georgia', 'Times New Roman'});
        fScroll = pickfont(fonts, {'Georgia', 'Palatino Linotype', 'Book Antiqua', 'Times New Roman'});
        fHud    = pickfont(fonts, {'Segoe UI', 'Arial', 'Calibri', 'Helvetica'});
        fMath   = pickfont(fonts, {'Consolas', 'Courier New', 'Lucida Console'});

        allTxt = findall(H.ax, 'Type', 'text');
        set(allTxt, 'FontSmoothing', 'on');

        if ~isempty(fTitle),  set(titleGrp(ishandle(titleGrp)),   'FontName', fTitle);  end
        if ~isempty(fScroll), set(scrollGrp(ishandle(scrollGrp)), 'FontName', fScroll); end
        if ~isempty(fHud),    set(hudGrp(ishandle(hudGrp)),       'FontName', fHud);    end
        if ~isempty(fMath),   set(mathGrp(ishandle(mathGrp)),     'FontName', fMath);   end

        for k = 1:numel(allTxt)
            setappdata(allTxt(k), 'baseFS', get(allTxt(k), 'FontSize'));
        end
        rescale_hud_fonts(fig, H.ax);
        set(fig, 'SizeChangedFcn', @(~,~) rescale_hud_fonts(fig, H.ax));
    catch
    end
end

%% Local Helpers
function rescale_hud_fonts(fig, ax)
% RESCALE_HUD_FONTS  Proportionally scale all HUD text sizes when the window resizes.
    try
        if ~ishandle(fig) || ~ishandle(ax), return; end
        pos = getpixelposition(fig);
        scale = max(1.0, min(1.18, pos(4) / 540));
        allTxt = findall(ax, 'Type', 'text');
        for k = 1:numel(allTxt)
            baseFS = getappdata(allTxt(k), 'baseFS');
            if ~isempty(baseFS)
                set(allTxt(k), 'FontSize', round(baseFS * scale * 2) / 2);
            end
        end
    catch
    end
end

function queue_ui_cmd(fig, cmd)
% QUEUE_UI_CMD  Store a clicked bottom-bar shortcut command on the figure for the main loop.
    if ~isempty(cmd) && ishandle(fig)
        setappdata(fig, 'uiCmd', cmd);
    end
end

function [hSh, hBv, hMain] = bevel_text(ax, x, y, str, fsize, topCol, bevCol, align)
% BEVEL_TEXT  Create 3-layer engraved text (drop shadow, bevel edge, and main face).
    hSh   = text(ax, x + 0.0022, y - 0.0026, str, 'Color', [0 0 0], ...
        'FontSize', fsize, 'FontWeight', 'bold', 'HorizontalAlignment', align, 'Interpreter', 'none', 'HitTest', 'off');
    hBv   = text(ax, x + 0.0008, y - 0.0010, str, 'Color', bevCol, ...
        'FontSize', fsize, 'FontWeight', 'bold', 'HorizontalAlignment', align, 'Interpreter', 'none', 'HitTest', 'off');
    hMain = text(ax, x, y, str, 'Color', topCol, ...
        'FontSize', fsize, 'FontWeight', 'bold', 'HorizontalAlignment', align, 'Interpreter', 'none', 'HitTest', 'off');
end

function f = pickfont(fonts, wanted)
% PICKFONT  Return the first available system font from a prioritized preference list.
    f = '';
    for c = wanted
        if any(strcmp(fonts, c{1})), f = c{1}; return; end
    end
end

function h = rectp(ax, x, y, w, hgt, col, alpha, edge)
% RECTP  Draw a solid 2D rectangle patch in normalized HUD coordinates.
    h = patch('Parent', ax, 'XData', [x x+w x+w x], 'YData', [y y y+hgt y+hgt], ...
        'FaceColor', col, 'FaceAlpha', max(alpha, 0.001), 'EdgeColor', edge, 'HitTest', 'off');
end

function h = tablet(ax, x, y, w, hgt, c, col, alpha, edge, lw)
% TABLET  Draw a chamfered octagonal stone panel in normalized HUD coordinates.
    cy = c * 1.5;
    X = [x+c, x+w-c, x+w, x+w, x+w-c, x+c, x, x];
    Y = [y, y, y+cy, y+hgt-cy, y+hgt, y+hgt, y+hgt-cy, y+cy];
    h = patch('Parent', ax, 'XData', X, 'YData', Y, 'FaceColor', col, ...
        'FaceAlpha', max(alpha, 0.001), 'EdgeColor', edge, 'LineWidth', lw, 'HitTest', 'off');
end

function h = grad_tablet(ax, x, y, w, hgt, c, topCol, botCol, alpha, edge, lw)
% GRAD_TABLET  Draw a chamfered octagonal panel with vertical top-to-bottom colour shading.
    cy = c * 1.5;
    X = [x+c, x+w-c, x+w, x+w, x+w-c, x+c, x, x]';
    Y = [y, y, y+cy, y+hgt-cy, y+hgt, y+hgt, y+hgt-cy, y+cy]';
    t = (Y - y) / max(hgt, eps);
    C = botCol .* (1 - t) + topCol .* t;
    h = patch('Parent', ax, 'Vertices', [X Y], 'Faces', 1:8, 'FaceVertexCData', C, ...
        'FaceColor', 'interp', 'FaceAlpha', alpha, 'EdgeColor', edge, ...
        'LineWidth', lw, 'HitTest', 'off');
end

function h = diamond(ax, x, y, dx, dy, col, edge)
% DIAMOND  Draw a 4-point diamond ornament centered at (x, y).
    h = patch('Parent', ax, 'XData', [x x+dx x x-dx], 'YData', [y+dy y y-dy y], ...
        'FaceColor', col, 'EdgeColor', edge, 'LineWidth', 1.1, 'HitTest', 'off');
end

function corner(ax, x, y, sx, sy, col, lx, ly)
% CORNER  Draw an L-shaped gilded corner bracket at (x, y) oriented by signs (sx, sy).
    line(ax, [x x + sx * lx], [y y], 'Color', col, 'LineWidth', 1.6);
    line(ax, [x x], [y y + sy * ly], 'Color', col, 'LineWidth', 1.6);
end