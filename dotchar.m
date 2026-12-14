function c = dotchar()
% DOTCHAR  Return the small centred dot used as a separator in on-screen HUD text.
%          (Falls back to a plain asterisk '*' when running in GNU Octave.)
%
%   Provides a cross-platform text separator symbol used across HUD labels,
%   subtitles, stats, and story banners in hud_create.m and hud_update.m.
%
%   Output:
%     c - Single-character separator string (middle dot char(183) in MATLAB,
%         or '*' in Octave where extended ASCII glyphs may not render)
%
%   Author(s): Ahmed Hussein
%   Course:    3D Computer Graphics & Interactive Simulation
%   Project:   Amani: 3D Chamber Adventure
%   Date:      December 2026

    % Check whether the code is running inside GNU Octave or standard MATLAB
    if exist('OCTAVE_VERSION', 'builtin')
        c = '*';          % Safe ASCII fallback for Octave
    else
        c = char(183);    % Unicode middle dot (·) for MATLAB HUD text
    end
end