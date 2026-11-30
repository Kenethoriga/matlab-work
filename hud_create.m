function H = hud_create(fig)
% HUD_CREATE  High-contrast carved-stone & gold temple HUD with a 4-tier
%             responsive typography system (Title, Scroll, HUD Sans, Math Mono).

    gold      = [0.98 0.83 0.46];
    goldD     = [0.62 0.48 0.22];
    parchment = [0.99 0.95 0.86];
    cyan      = [0.62 0.93 1.00];
    dark      = [0.035 0.032 0.042];
    mid       = dotchar();

    H.ax = axes('Parent', fig, 'Position', [0 0 1 1], 'XLim', [0 1], 'YLim', [0 1], ...
        'Visible', 'off', 'HitTest', 'off');
    hold(H.ax, 'on');

    % Track typography groups for automatic font styling & responsive scaling
    titleGrp  = gobjects(0);
    scrollGrp = gobjects(0);
    hudGrp    = gobjects(0);
    mathGrp   = gobjects(0);

    %% 1. Top Ribbon, Bottom Bar & Corner Brackets (Opaque for High FPS)
    rectp(H.ax, 0, 0.874, 1, 0.126, [0.028 0.025 0.034], 1.0, 'none');
    rectp(H.ax, 0, 0.924, 1, 0.076, [0.020 0.018 0.026], 1.0, 'none');
    rectp(H.ax, 0, 0,     1, 0.072, dark, 1.0, 'none');

    H.topLine1 = line(H.ax, [0 1], [0.874 0.874], 'Color', gold * 0.92, 'LineWidth', 1.8);
    H.topLine2 = line(H.ax, [0 1], [0.867 0.867], 'Color', goldD,       'LineWidth', 0.8);
    H.botLine  = line(H.ax, [0 1], [0.072 0.072], 'Color', goldD,       'LineWidth', 1.2);

    corner(H.ax, 0.008, 0.010,  1,  1, gold * 0.88, 0.034, 0.058);
    corner(H.ax, 0.992, 0.010, -1,  1, gold * 0.88, 0.034, 0.058);
    corner(H.ax, 0.008, 0.990,  1, -1, gold * 0.88, 0.034, 0.058);
    corner(H.ax, 0.992, 0.990, -1, -1, gold * 0.88, 0.034, 0.058);

    %% 2. Carved Title, Subtitle & Quest (With Drop Shadows)
    tSh = text(H.ax, 0.0225, 0.9535, 'M A T H   T E M P L E   R U N', 'Color', [0 0 0], ...
        'FontSize', 16.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    H.title = text(H.ax, 0.020, 0.956, 'M A T H   T E M P L E   R U N', 'Color', gold, ...
        'FontSize', 16.5, 'FontWeight', 'bold', 'Interpreter', 'none');
    titleGrp = [titleGrp, tSh, H.title];

    H.subSh = text(H.ax, 0.0215, 0.9015, '', 'Color', [0 0 0], ...
        'FontSize', 11.0, 'FontWeight', 'bold', 'Interpreter', 'none');
    H.sub   = text(H.ax, 0.020,  0.903,  '', 'Color', parchment, ...
        'FontSize', 11.0, 'FontWeight', 'bold', 'Interpreter', 'none');

    H.questSh = text(H.ax, 0.0215, 0.8405, '', 'Color', [0 0 0], ...
        'FontSize', 11.2, 'FontWeight', 'bold', 'Interpreter', 'none');
    H.quest   = text(H.ax, 0.020,  0.842,  '', 'Color', gold, ...
        'FontSize', 11.2, 'FontWeight', 'bold', 'Interpreter', 'none');
    hudGrp = [hudGrp, H.subSh, H.sub, H.questSh, H.quest];

    %% 3. Four Chamber Seals (Top Center)
    H.pip = gobjects(1, 4);
    px = [0.425 0.475 0.525 0.575];
    rn = {'I', 'II', 'III', 'IV'};
    for k = 1:4
        H.pip(k) = diamond(H.ax, px(k), 0.950, 0.021, 0.036, [0.44 0.39 0.32], gold);
        titleGrp(end+1) = text(H.ax, px(k), 0.950, rn{k}, 'Color', [0.05 0.04 0.04], ...
            'FontSize', 10.5, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    end
    hudGrp(end+1) = text(H.ax, 0.5, 0.893, 'THE FOUR SEALS  (IV IS THE HIDDEN VAULT)', ...
        'Color', [0.88 0.80 0.64], 'FontSize', 8.5, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none');

    %% 4. Score, Stats & Camera Badge
    H.scoreSh = text(H.ax, 0.9815, 0.9535, '', 'Color', [0 0 0], 'FontSize', 15.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'right', 'Interpreter', 'none');
    H.score   = text(H.ax, 0.980,  0.955,  '', 'Color', [1.0 0.90 0.52], 'FontSize', 15.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'right', 'Interpreter', 'none');
    titleGrp = [titleGrp, H.scoreSh, H.score];

    H.stats = text(H.ax, 0.980, 0.903, '', 'Color', parchment, 'FontSize', 10.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'right', 'Interpreter', 'none');
    H.view  = text(H.ax, 0.980, 0.098, '', 'Color', cyan, 'FontSize', 9.8, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'right', 'Interpreter', 'none', ...
        'BackgroundColor', [0.03 0.03 0.04], 'EdgeColor', goldD * 0.8, 'Margin', 4);
    hudGrp = [hudGrp, H.stats, H.view];

    %% 5. Message, "Seal Broken" & Walk Prompts
    H.msg = text(H.ax, 0.5, 0.802, '', 'Color', parchment, 'FontSize', 12.0, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none', 'BackgroundColor', [0.05 0.045 0.05], ...
        'EdgeColor', gold * 0.85, 'Margin', 8, 'LineWidth', 1.4, 'Visible', 'off');

    H.bannerShadow = text(H.ax, 0.503, 0.637, 'T H E   S E A L   I S   B R O K E N !', 'Color', [0 0 0], ...
        'FontSize', 26, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'Visible', 'off');
    H.banner = text(H.ax, 0.500, 0.640, 'T H E   S E A L   I S   B R O K E N !', 'Color', gold, ...
        'FontSize', 26, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none', 'Visible', 'off');
    titleGrp = [titleGrp, H.banner, H.bannerShadow];

    H.walk = text(H.ax, 0.5, 0.125, ['Approach the arcane sign   ' mid '   W A S D or Arrow Keys'], ...
        'Color', parchment, 'FontSize', 11.8, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', ...
        'Interpreter', 'none', 'BackgroundColor', [0.05 0.045 0.05], 'EdgeColor', gold * 0.82, 'Margin', 8, 'LineWidth', 1.3);
    hudGrp = [hudGrp, H.msg, H.walk];

    %% 6. Gilded Riddle & Answer Tablet (Left Panel)
    x0 = 0.020; y0 = 0.098; w = 0.326; h = 0.492;
    cx = x0 + w / 2;
    P  = gobjects(1, 0);

    P(end+1) = tablet(H.ax, x0 + 0.005, y0 - 0.008, w, h, 0.012, [0.01 0.01 0.012], 1.0, 'none', 0.5);
    H.cardOuter = grad_tablet(H.ax, x0, y0, w, h, 0.012, ...
        [0.14 0.12 0.10], [0.05 0.045 0.048], 1.0, gold * 0.92, 1.8);
    P(end+1) = H.cardOuter;

    H.cardInner = tablet(H.ax, x0 + 0.008, y0 + 0.010, w - 0.016, h - 0.020, ...
        0.008, 'none', 0.0, goldD * 0.85, 0.8);
    P(end+1) = H.cardInner;

    H.cHead = text(H.ax, cx, y0 + h - 0.040, '', 'Color', gold, 'FontSize', 13.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    titleGrp(end+1) = H.cHead; P(end+1) = H.cHead;

    H.cChamber = text(H.ax, cx, y0 + h - 0.072, '', 'Color', cyan, 'FontSize', 10.0, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    hudGrp(end+1) = H.cChamber; P(end+1) = H.cChamber;

    H.cWhisper = text(H.ax, cx, y0 + h - 0.104, '', 'Color', [0.92 0.85 0.72], 'FontSize', 9.2, ...
        'FontAngle', 'italic', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    scrollGrp(end+1) = H.cWhisper; P(end+1) = H.cWhisper;

    yd = y0 + h - 0.132;
    P(end+1) = line(H.ax, [x0 + 0.022, cx - 0.016], [yd yd], 'Color', goldD, 'LineWidth', 1.0);
    P(end+1) = line(H.ax, [cx + 0.016, x0 + w - 0.022], [yd yd], 'Color', goldD, 'LineWidth', 1.0);
    H.cardGem = diamond(H.ax, cx, yd, 0.006, 0.010, gold, gold);
    P(end+1) = H.cardGem;

    % Tabular monospace math lines so matrices & equations align sharply
    H.cA = text(H.ax, cx, y0 + 0.305, '', 'Color', [1.0 0.98 0.92], 'FontSize', 13.8, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    H.cB = text(H.ax, cx, y0 + 0.252, '', 'Color', [0.90 0.95 1.00], 'FontSize', 13.2, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    mathGrp = [mathGrp, H.cA, H.cB];
    P = [P, H.cA, H.cB];

    H.cAsk = text(H.ax, cx, y0 + 0.198, '', 'Color', gold, 'FontSize', 11.2, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    hudGrp(end+1) = H.cAsk; P(end+1) = H.cAsk;

    lblEnter = text(H.ax, cx, y0 + 0.156, 'TYPE ANSWER  &  PRESS [ENTER]', ...
        'Color', [0.76 0.88 0.94], 'FontSize', 8.6, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none');
    hudGrp(end+1) = lblEnter; P(end+1) = lblEnter;

    H.ansBox = grad_tablet(H.ax, x0 + 0.024, y0 + 0.074, w - 0.048, 0.066, 0.006, ...
        [0.03 0.055 0.08], [0.055 0.095 0.135], 1.0, cyan * 0.95, 1.6);
    P(end+1) = H.ansBox;

    H.cAns = text(H.ax, cx, y0 + 0.107, '', 'Color', [1.0 0.98 0.92], 'FontSize', 16.5, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    mathGrp(end+1) = H.cAns; P(end+1) = H.cAns;

    H.cHint = text(H.ax, cx, y0 + 0.036, '', 'Color', [0.98 0.84 0.50], 'FontSize', 9.0, ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'Interpreter', 'none');
    hudGrp(end+1) = H.cHint; P(end+1) = H.cHint;

    H.cardParts = P;

    %% 7. Carved-Gold Bottom Key Guide
    line(H.ax, [0 1], [0.065 0.065], 'Color', goldD * 0.70, 'LineWidth', 0.7);
    diamond(H.ax, 0.028, 0.034, 0.006, 0.010, gold, goldD);
    diamond(H.ax, 0.972, 0.034, 0.006, 0.010, gold, goldD);

    sep = ['   ' mid '   '];
    H.help = text(H.ax, 0.5, 0.034, ...
        ['MOVE [W A S D]' sep 'ANSWER [0-9]' sep 'CONFIRM [ENTER]' sep ...
         'CAMERA [V]' sep 'NEW RIDDLE [R]' sep 'SNAPSHOT [P]' sep 'EXIT [ESC]'], ...
        'Color', [0.98 0.88 0.62], 'FontSize', 9.8, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none');
    hudGrp(end+1) = H.help;

    %% 8. Story Opening Screens (Chambers I - IV & Victory Epilogue)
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

    I = gobjects(1, 0);
    I(end+1) = rectp(H.ax, 0, 0, 1, 1, [0.015 0.012 0.016], 1.0, 'none');

    H.scrollOuter = grad_tablet(H.ax, 0.055, 0.065, 0.890, 0.870, 0.022, ...
        [0.095 0.078 0.068], [0.032 0.026 0.030], 1.0, gold, 2.2);
    I(end+1) = H.scrollOuter;
    I(end+1) = tablet(H.ax, 0.070, 0.085, 0.860, 0.830, 0.016, 'none', 0, goldD, 0.9);
    I(end+1) = diamond(H.ax, 0.095, 0.880, 0.008, 0.015, gold, gold);
    I(end+1) = diamond(H.ax, 0.905, 0.880, 0.008, 0.015, gold, gold);
    I(end+1) = diamond(H.ax, 0.095, 0.120, 0.008, 0.015, gold, gold);
    I(end+1) = diamond(H.ax, 0.905, 0.120, 0.008, 0.015, gold, gold);

    H.introTitleSh = text(H.ax, 0.5025, 0.842, 'T H E   T E M P L E   O F   N U M B E R S', ...
        'Color', [0 0 0], 'FontSize', 21.0, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none');
    H.introTitle = text(H.ax, 0.500, 0.845, 'T H E   T E M P L E   O F   N U M B E R S', ...
        'Color', gold, 'FontSize', 21.0, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none');
    titleGrp = [titleGrp, H.introTitleSh, H.introTitle];

    I(end+1) = line(H.ax, [0.18 0.455], [0.785 0.785], 'Color', goldD, 'LineWidth', 1.2);
    I(end+1) = line(H.ax, [0.545 0.82], [0.785 0.785], 'Color', goldD, 'LineWidth', 1.2);
    I(end+1) = diamond(H.ax, 0.5, 0.785, 0.012, 0.022, gold, gold);
    I(end+1) = diamond(H.ax, 0.468, 0.785, 0.005, 0.009, goldD, goldD);
    I(end+1) = diamond(H.ax, 0.532, 0.785, 0.005, 0.009, goldD, goldD);

    H.introSub = text(H.ax, 0.5, 0.735, ['CHAPTER I   ' mid '   THE GATE OF DIRECTION'], ...
        'Color', [0.94 0.82 0.58], 'FontSize', 12.0, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none');
    hudGrp(end+1) = H.introSub;

    I(end+1) = grad_tablet(H.ax, 0.095, 0.225, 0.810, 0.480, 0.016, ...
        [0.13 0.105 0.085], [0.055 0.045 0.042], 1.0, gold * 0.85, 1.3);
    I(end+1) = tablet(H.ax, 0.105, 0.238, 0.790, 0.454, 0.012, 'none', 0, goldD * 0.7, 0.7);
    I(end+1) = line(H.ax, [0.30 0.70], [0.680 0.680], 'Color', goldD * 0.75, 'LineWidth', 0.8);
    I(end+1) = line(H.ax, [0.30 0.70], [0.252 0.252], 'Color', goldD * 0.75, 'LineWidth', 0.8);
    I(end+1) = diamond(H.ax, 0.5, 0.680, 0.005, 0.009, gold, gold);
    I(end+1) = diamond(H.ax, 0.5, 0.252, 0.005, 0.009, gold, gold);

    H.introBodySh = text(H.ax, 0.502, 0.654, '', 'Color', [0.02 0.01 0.01], 'FontSize', 15.8, ...
        'FontAngle', 'italic', 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'top', 'Interpreter', 'none');
    H.introBody = text(H.ax, 0.500, 0.657, '', 'Color', [0.98 0.91 0.74], 'FontSize', 15.8, ...
        'FontAngle', 'italic', 'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'top', 'Interpreter', 'none');
    scrollGrp = [scrollGrp, H.introBodySh, H.introBody];

    I(end+1) = grad_tablet(H.ax, 0.24, 0.125, 0.52, 0.072, 0.008, ...
        [0.05 0.085 0.11], [0.03 0.05 0.07], 1.0, cyan * 0.85, 1.3);
    H.introHint = text(H.ax, 0.5, 0.161, 'PRESS  [ENTER]  OR  [W]  TO  CONTINUE', ...
        'Color', cyan, 'FontSize', 10.8, 'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', 'Interpreter', 'none');
    hudGrp(end+1) = H.introHint;

    H.intro = [I, H.introTitleSh, H.introTitle, H.introSub, H.introBodySh, H.introBody, H.introHint];
    set(H.intro, 'Visible', 'off');

    %% 9. Apply 4-Tier Typography & Responsive Normalized Font Scaling
    try
        fonts = listfonts;
        H.fonts.title  = pickfont(fonts, {'Cinzel', 'Trajan Pro', 'Palatino Linotype', 'Sylfaen', 'Constantia', 'Georgia'});
        H.fonts.scroll = pickfont(fonts, {'Book Antiqua', 'Palatino Linotype', 'Constantia', 'Georgia', 'Times New Roman'});
        H.fonts.hud    = pickfont(fonts, {'Segoe UI', 'Bahnschrift', 'Candara', 'Calibri', 'Arial'});
        H.fonts.math   = pickfont(fonts, {'Consolas', 'Cascadia Code', 'Lucida Console', 'Courier New'});

        apply_font_group(titleGrp,  H.fonts.title);
        apply_font_group(scrollGrp, H.fonts.scroll);
        apply_font_group(hudGrp,    H.fonts.hud);
        apply_font_group(mathGrp,   H.fonts.math);
    catch
    end
end

%% Local Helpers
function apply_font_group(handles, fontName)
    for k = 1:numel(handles)
        h = handles(k);
        if ishandle(h)
            pt = get(h, 'FontSize');
            if ~isempty(fontName)
                set(h, 'FontName', fontName);
            end
            set(h, 'FontUnits', 'normalized', 'FontSize', pt / 405);
        end
    end
end

function f = pickfont(fonts, wanted)
    f = '';
    for c = wanted
        if any(strcmp(fonts, c{1})), f = c{1}; return; end
    end
end

function h = rectp(ax, x, y, w, hgt, col, alpha, edge)
    h = patch('Parent', ax, 'XData', [x x+w x+w x], 'YData', [y y y+hgt y+hgt], ...
        'FaceColor', col, 'FaceAlpha', max(alpha, 0.001), 'EdgeColor', edge, 'HitTest', 'off');
end

function h = tablet(ax, x, y, w, hgt, c, col, alpha, edge, lw)
    cy = c * 1.5;
    X = [x+c, x+w-c, x+w, x+w, x+w-c, x+c, x, x];
    Y = [y, y, y+cy, y+hgt-cy, y+hgt, y+hgt, y+hgt-cy, y+cy];
    h = patch('Parent', ax, 'XData', X, 'YData', Y, 'FaceColor', col, ...
        'FaceAlpha', max(alpha, 0.001), 'EdgeColor', edge, 'LineWidth', lw, 'HitTest', 'off');
end

function h = grad_tablet(ax, x, y, w, hgt, c, topCol, botCol, alpha, edge, lw)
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
    h = patch('Parent', ax, 'XData', [x x+dx x x-dx], 'YData', [y+dy y y-dy y], ...
        'FaceColor', col, 'EdgeColor', edge, 'LineWidth', 1.1, 'HitTest', 'off');
end

function corner(ax, x, y, sx, sy, col, lx, ly)
    line(ax, [x x + sx * lx], [y y], 'Color', col, 'LineWidth', 1.6);
    line(ax, [x x], [y y + sy * ly], 'Color', col, 'LineWidth', 1.6);
end