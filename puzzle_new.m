function P = puzzle_new(chamber)
% PUZZLE_NEW  Generate a randomized math riddle for each temple chamber:
%               Chamber I   (3D Vector Dot Products)
%               Chamber II  (2x2 Matrix Determinants)
%               Chamber III (The Void: Matrix Singularity, det = 0)
%               Chamber IV  (Crystal Caverns: Linear Equations)
%
%   Builds a fresh puzzle struct with clean integer solutions, on-screen
%   display strings, answer prefix formatting, and a step-by-step hint
%   revealed automatically after two incorrect attempts.
%
%   Input:
%     chamber - Active chamber index (1..4; defaults to 1 if omitted)
%
%   Output:
%     P       - Puzzle struct containing display text (title, place, topic,
%               whisper, line1, line2, ask, prefix), numeric solution
%               (ans / answer), and step-by-step clue (hint)
%
%   Authors: Abdullahi
%   Course:  3D Computer Graphics & Interactive Simulation
%   Project: Amani: 3D Chamber Adventure
%   Date:    December 2026

    % Default to Chamber I if no chamber number is passed
    if nargin < 1, chamber = 1; end

    if chamber == 4
        %% Chamber IV: Crystal Caverns (Linear Equations with x on Both Sides)
        % Pick a clean integer target solution x and coefficients so (a - c) > 0
        x       = randi([2, 12]);
        c       = randi([1, 4]);
        a       = c + randi([2, 5]);
        diffVal = (a - c) * x;

        % Randomly choose one of three sign variations (e.g., 5x - 6 = 2x + 15)
        form = randi(3);
        if form == 1
            % Form: a*x - b = c*x + d
            b     = randi([1, max(1, diffVal - 1)]);
            d     = diffVal - b;
            eqStr = sprintf('%dx - %d = %dx + %d', a, b, c, d);
            P.hint = sprintf('Hint: (%d - %d)x = %d + %d  ->  %dx = %d', ...
                a, c, d, b, a - c, d + b);
        elseif form == 2
            % Form: a*x + b = c*x + d
            b     = randi([2, 14]);
            d     = diffVal + b;
            eqStr = sprintf('%dx + %d = %dx + %d', a, b, c, d);
            P.hint = sprintf('Hint: (%d - %d)x = %d - %d  ->  %dx = %d', ...
                a, c, d, b, a - c, d - b);
        else
            % Form: a*x - b = c*x - d
            d     = randi([2, 12]);
            b     = diffVal + d;
            eqStr = sprintf('%dx - %d = %dx - %d', a, b, c, d);
            P.hint = sprintf('Hint: (%d - %d)x = %d - %d  ->  %dx = %d', ...
                a, c, b, d, a - c, b - d);
        end

        % Populate riddle display fields and solution for Chamber IV
        P.title   = 'CHAMBER IV: CRYSTAL CAVERNS';
        P.place   = 'The Crystal Sanctum';
        P.topic   = 'Linear Equations';
        P.whisper = '"Gather the x terms on one side and constants on the other."';
        P.line1   = sprintf('Equation: %s', eqStr);
        P.line2   = 'Group x terms, then divide';
        P.ask     = 'Solve for  x';
        P.prefix  = 'x =  ';
        P.ans     = x;
        P.answer  = x;

    elseif chamber == 3
        %% Chamber III: The Void (Matrix Singularity, det(M) = 0)
        % Choose proportional entries b = a*k so x = c*k is always an exact integer
        k = randi([2, 4]);
        a = randi([2, 5]);
        b = a * k;
        c = randi([2, 5]);
        ansVal = c * k;

        % Populate riddle display fields and solution for Chamber III
        P.title   = 'CHAMBER III: THE VOID';
        P.place   = 'The Astral Gate';
        P.topic   = 'Singularity (det = 0)';
        P.whisper = '"Balance the diagonals to collapse space to zero."';
        P.line1   = sprintf('M = [ %2d,  %2d ]', a, b);
        P.line2   = sprintf('    [ %2d,   x ]', c);
        P.ask     = 'Find x so  det(M) = 0';
        P.prefix  = 'x =  ';
        P.ans     = ansVal;
        P.answer  = P.ans;
        P.hint    = sprintf('Hint: %d*x = %d*%d, so x = %d / %d', a, b, c, b * c, a);

    elseif chamber == 2
        %% Chamber II: The Inferno (2x2 Matrix Determinants)
        % Sample random integers in [-6, 6] and ensure the determinant is non-zero
        a = randi([-6, 6]); b = randi([-6, 6]);
        c = randi([-6, 6]); d = randi([-6, 6]);
        while (a*d - b*c) == 0
            a = randi([-6, 6]); d = randi([-6, 6]);
        end

        % Populate riddle display fields and solution for Chamber II
        P.title   = 'CHAMBER II: DETERMINANTS';
        P.place   = 'The Inferno Gate';
        P.topic   = '2x2 Determinants';
        P.whisper = '"Cross the diagonals of fire, then take their difference."';
        P.line1   = sprintf('M = [ %2d,  %2d ]', a, b);
        P.line2   = sprintf('    [ %2d,  %2d ]', c, d);
        P.ask     = 'Find the determinant  det(M)';
        P.prefix  = 'det(M) =  ';
        P.ans     = a * d - b * c;
        P.answer  = P.ans;
        P.hint    = sprintf('Hint: det(M) = (%d*%d) - (%d*%d)', a, d, b, c);

    else
        %% Chamber I: The Ancient Temple (3D Vector Dot Products)
        % Generate two random 3D integer vectors A and B and compute A . B
        A = randi([-6, 6], 1, 3);
        B = randi([-6, 6], 1, 3);

        % Populate riddle display fields and solution for Chamber I
        P.title   = 'CHAMBER I: VECTORS';
        P.place   = 'The Gate of Direction';
        P.topic   = 'Vectors';
        P.whisper = '"Multiply what matches, add what is left."';
        P.line1   = sprintf('A = (%d, %d, %d)', A(1), A(2), A(3));
        P.line2   = sprintf('B = (%d, %d, %d)', B(1), B(2), B(3));
        P.ask     = 'Find the dot product  A . B';
        P.prefix  = 'A . B =  ';
        P.ans     = dot(A, B);
        P.answer  = P.ans;
        P.hint    = sprintf('Hint: (%d*%d) + (%d*%d) + (%d*%d)', ...
            A(1), B(1), A(2), B(2), A(3), B(3));
    end
end