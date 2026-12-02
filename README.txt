================================================================================
MATH TEMPLE RUN — Complete 4-Chamber Edition
SCS3301 Computer Graphics, University of Nairobi
Authors: <add group member names>
================================================================================

HOW TO RUN (MATLAB — no toolboxes required)
--------------------------------------------------------------------------------
1. Open MATLAB and set the Current Folder to this project directory.
2. Click the green Run icon (or run Play_Game / run_project in the Command Window):
       run_project
3. Walk Amani toward each chamber's arcane sign, type the numeric answer to the
   riddle, and press Enter to unseal all four gates.

Optional launch modes:
- Lightweight mode (slower PCs; coarser geometry, reduced particles):
        run_project('lite')
- Jump directly to a specific chamber (ch = 1, 2, 3, or 4) for testing:
        run_debug(2)
- Automated screenshots (saved to the screenshots/ folder):
        run_project('shots')
- Record an MP4 showcase video from launch (saved to recordings/):
        run_project('video')

WINDOW SIZE
--------------------------------------------------------------------------------
Default window size is 960 x 540 pixels (editable via W and Hgt near the top of
run_project.m). HUD fonts automatically scale proportionally if you maximize or
resize the window. For the smoothest frame rate during video recording, keep
the window at its default 960 x 540 size.

CONTROLS (Keyboard & Clickable Bottom HUD Bar)
--------------------------------------------------------------------------------
  W A S D / Arrow Keys   Walk the explorer (camera follows smoothly)
  0-9 and -              Type your numeric answer
  Backspace              Delete last character
  Space                  Reveal the full story scroll text immediately
  Enter                  Start/continue chapter, or submit your answer
  R                      Generate a new non-repeating riddle & re-seal gate
  V                      Cycle camera view:
                           1. Follow (perspective)
                           2. Top map (orthographic)
                           3. Side view (orthographic)
  M                      Mute / unmute background music
  P                      Save a PNG snapshot to screenshots/
  O                      Start / stop 20 FPS MP4 video recording (recordings/)
  Esc                    Quit the game (auto-saves active video if recording)

Note: CONFIRM [ENTER], CAMERA [V], NEW RIDDLE [R], MUTE [M], SNAPSHOT [P],
VIDEO [O], and EXIT [ESC] along the bottom HUD bar can also be clicked directly
with the mouse.

TECHNICAL IMPLEMENTATION (What the Project Demonstrates)
--------------------------------------------------------------------------------
1. Four-Chamber 3D Scene Modelling (build_scene.m, build_chamber2.m,
   build_chamber3.m, build_chamber4.m)
     Built entirely from patch / surf primitives (prim_*.m) and MATLAB light():
     - Chamber I (Temple Corridor): Procedural rock walls & ceiling (rock_noise.m)
       with warm-vs-cool baked lighting (bake_color.m), royal crimson runner
       carpet with gold trim, carved columns, rune tablets, banners, floating
       cyan rune crystal, and astrolabe portal.
     - Chamber II (The Inferno): Sunken molten lava chasm, crimson volcanic
       ground, 7 faceted open-crater volcanoes with an erupting caldera jet and
       lava bombs, spiked gothic obsidian archway, and iron braziers.
     - Chamber III (The Void): Multi-tone starfield, swirling cosmic vortex,
       ringed gas giant, ice moon, streaking comet, spinning 3-ring singularity,
       floating asteroids, and shattered astral arches.
     - Chamber IV (Crystal Caverns): Luminous glacial mist, cascading waterfall
       feeding a winding ice river, glacial light beams, multi-shard cyan and
       sapphire crystal clusters, mossy ruins, golden spore orbs, and the
       Hidden Vault portal.

2. Custom 4x4 Transformation Matrices (mtx_*.m)
     All transforms use our own homogeneous matrices (mtx_translate, mtx_scale,
     mtx_rotx, mtx_roty, mtx_rotz, mtx_apply) — no makehgtform or hgtransform.
     Used to animate flames, floating crystals, the explorer's limbs, the
     3-ring singularity, and the temple gates.

3. Articulated Explorer Character (build_explorer.m, update_scene.m)
     Hierarchical body rig (body -> thigh -> shin; body -> upper arm -> forearm)
     with bending knees and elbows, walking animation, celebratory cheer animation
     when breaking a seal, and collision against closed gates. Styled with a
     royal teal tunic, crimson scarf, leather belt with gold buckle, cross-body
     strap, feathered explorer hat, leather backpack with gold clasps and bedroll,
     and cuffed boots/gloves.

4. 3-Level Transform Hierarchy (update_scene.m)
     Each temple gate uses:   world = M_gate * M_leaf * M_bolt
     - Level 1: Gate frame placed in the chamber.
     - Level 2: Door leaves pivoting around their hinges: T(h) * Rz(a) * T(-h).
     - Level 3: Sliding iron/gold bolts moving with each door leaf.

5. Interactive Math Puzzles, Audio & Feedback (puzzle_new.m, sfx_play.m, bgm_play.m)
     Typing an answer at the sign and pressing Enter checks the riddle:
     - Chamber I:   3D Vector Dot Product (A . B) — 200 Glory
     - Chamber II:  2x2 Matrix Determinant (det(M) = ad - bc) — 400 Glory
     - Chamber III: Singular 2x2 Matrix (solve for x so det(M) = 0) — 600 Glory
     - Chamber IV:  Linear Equations (solve for x) — 800 Glory
     - Correct: bolt slides back, gate leaves swing open, seal turns green,
       "THE SEAL IS BROKEN!" banner appears, sound effects play, and Amani
       can walk through to the next chamber.
     - Wrong: warning message appears, camera shakes, a crimson screen-border
       flash triggers, and a step-by-step hint unlocks after two misses.
     - Audio: Synthesized per-chamber stereo ambient loops (bgm_play.m, also
       supports custom chamber1..4.mp3/.wav files) plus synthesized sound
       effects (sfx_play.m), toggleable anytime with M.

6. Cameras, Randomization & Built-In Video Capture (view_set.m, run_project.m)
     Switchable perspective and orthographic cameras (V key), non-repeating
     randomized math riddles across all four chambers (R key), and an
     integrated VideoWriter MP4 recorder (O key or run_project('video')).

STORY, RANKS & HIGH SCORES
--------------------------------------------------------------------------------
In "The Temple of Numbers," you play as Amani, an explorer following a torch-lit
corridor in search of the Crystal of Zero. Bold italic chapter scrolls introduce
each stage of the journey (press Space to reveal all text or Enter to begin):
- Chamber I:   The Gate of Direction (3D Vectors)
- Chamber II:  The Inferno — Crucible of Determinants (2x2 Matrices)
- Chamber III: The Void — The Astral Gate (Singularity / Collapse to Zero)
- Chamber IV:  Crystal Caverns — The Hidden Vault (Linear Equations)

Breaking all four seals unlocks the Victory Epilogue, reveals the Crystal of
Zero, awards a Glory Rank title, and saves your personal best score and time to
highscore.mat:
- 1,800 – 2,000 Glory:   Grand Architect of Zero
- 1,200 – 1,799 Glory:   Keeper of the Seals
- Below 1,200 Glory:     Temple Seeker

USER INTERFACE & SCORING (hud_create.m, hud_update.m)
--------------------------------------------------------------------------------
Carved-gold & dark-stone temple HUD with dynamic per-chamber color themes:
- Gold corner brackets, top/bottom trim bars, and 3-layer chiseled bevel
  headers with drop shadows.
- High-legibility wide bold typography stack (Palatino Linotype titles, Georgia
  italic scrolls, Segoe UI HUD banners, and Consolas math equations) with
  automatic proportional rescaling on window resize/maximize (SizeChangedFcn).
- Active chamber name, quest prompt, attempts counter, timer, live recording
  timer badge (REC MP4), and progressive GLORY scoring (2,000 max total; -10%
  per wrong attempt, 20% minimum floor):
    Chamber I   (3D Vectors):       200 Glory  (-20 per miss, min  40)
    Chamber II  (Determinants):     400 Glory  (-40 per miss, min  80)
    Chamber III (Singular Matrix):  600 Glory  (-60 per miss, min 120)
    Chamber IV  (Linear Equations): 800 Glory  (-80 per miss, min 160)
    Total:                        2,000 Glory  (minimum total:     400)
- Four Roman-numeral diamond seals (I–IV); the active seal pulses gold and
  turns emerald green when broken.
- Gradient stone-tablet riddle card on the left with thick, high-contrast
  equations and a gold-trimmed answer input slot.
- Clickable bottom control bar separated by dotchar.m (falls back to '*' in
  Octave).

PERFORMANCE OPTIMIZATION
--------------------------------------------------------------------------------
- Static geometry is merged into single patches (mesh_add.m, mesh_patch.m)
  to minimize MATLAB draw calls.
- Vectorized vertex math (bake_color.m, mtx_apply.m), unlit background
  surfaces (FaceLighting = 'none'), and shader pre-warming during chamber load
  keep WebGL rendering fast and prevent stutter when starting a chapter.
- Lock-free keyboard input handling and cached HUD updates (hud_update.m)
  only update graphics properties when values actually change.
- Zero-lag RAM-buffered video capture: pressing [O] buffers frames in memory
  at 20 FPS with no disk/H.264 stalls during gameplay, then encodes a 95%
  quality MP4 with 1:1 real-time frame pacing and even H.264 dimensions when
  recording stops.

PROJECT FILES
--------------------------------------------------------------------------------
  Play_Game.m                 One-click launcher script for MATLAB's Run button
  run_project.m               Main entry point (game loop, transitions, video)
  run_debug.m                 Direct chamber launcher for testing (1–4)
  build_scene.m               Chamber I: Temple corridor, columns & gate
  build_chamber2.m            Chamber II: The Inferno volcanic chasm & gate
  build_chamber3.m            Chamber III: The Void cosmic cavern & gate
  build_chamber4.m            Chamber IV: Crystal Caverns & Sanctum gate
  build_explorer.m            Articulated explorer character (Amani)
  update_scene.m              Per-frame animation & 3-level gate transforms
  view_set.m                  Perspective & orthographic camera setups
  hud_create.m / hud_update.m Carved-gold temple HUD & high-legibility cards
  puzzle_new.m                Randomized math riddle generator (Chambers I–IV)
  bgm_play.m                  Synthesized per-chamber ambient background music
  sfx_play.m                  Synthesized audio feedback & transition cues
  bake_color.m, rock_noise.m  Procedural cave geometry & warm/cool lighting
  mtx_*.m                     Custom 4x4 homogeneous transform matrices
  prim_*.m                    3D primitives (box, cylinder, sphere, capsule,
                              crystal, surface of revolution)
  mesh_add.m, mesh_patch.m    Mesh merging and patch rendering helpers
  dotchar.m                   Cross-platform separator character helper
  highscore.mat               Auto-generated personal best Glory & time record
  recordings/                 Output folder for MP4 showcase videos ([O] key)
  screenshots/                Output folder for PNG snapshots ([P] key)

AI & EXTERNAL ASSISTANCE DISCLOSURE
--------------------------------------------------------------------------------
Parts of this project (code refactoring, visual polish, and UI refinement)
were developed with assistance from AI tools. This will be acknowledged in the
final report, and every group member can explain their respective modules.