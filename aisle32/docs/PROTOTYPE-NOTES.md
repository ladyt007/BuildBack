# First prototype: what existed (to rebuild)

The source was lost with the previous workspace, so treat this as a spec reconstructed from the chat. Everything here is small enough to rebuild in a session or two.

## Project layout (Godot 4, GDScript)
```
aisle32/
  project.godot
  scripts/
    game_state.gd      autoload: settings, kid_name, parent_name, favorites list, smiles,
                       days_done, calm_mode, smell_effects, register_morning_win(),
                       go_to(scene_path), save_settings(), make_theme()
    sfx.gd             autoload: chiptune effects and a looping tune generated in code
                       (names used: "win", "warn", "pop", "faint")
    ui_kit.gd          helpers: flat() stylebox, button(), full_rect()
    character_builder.gd   builds blocky low-poly characters from boxes (box(size,color,offset))
    cart.gd            CharacterBody3D, forgiving slightly floaty steering
    main_menu.gd, customize.gd, brush_teeth.gd, store_level.gd, ...
  scenes/
    main_menu.tscn, customize.tscn, morning.tscn (script brush_teeth), store_level.tscn
```
Scenes are minimal: one root node with a script attached; the scripts build their UI and world in code.

## Look
- Store level: 3D world rendered into a SubViewport of 426x240 inside a SubViewportContainer with stretch=true, stretch_shrink=3, texture filter nearest, MSAA off. Gives the chunky retro look.
- Camera FOV 70, far 90. Sky color #9ad1e6. Ambient white at 0.7, one directional sun at 0.85, rotated (-55, 35, 0).
- UI palette: teal buttons #2a9d8f (hover #34b3a3, pressed #1f7a70, border #16534c), cream panels #fff8e7, dark text #2d3142, rounded corners (18 to 24 px), thick bottom border for a chunky look.
- Static world pieces are StaticBody3D boxes on collision layer 8.

## Scenes and mechanics built
- Main menu and customize screen: child as boy or girl; parent as Mom, Dad, Grandma, Grandpa, Aunt or Uncle; skin tone, hair style/color, clothes; cart skins.
- Morning level (brush_teeth.gd): two rows of teeth, each with a yellowish plaque layer (alpha scaled by "dirt", reduced in calm mode). Player drags a toothbrush to scrub teeth clean. When all clean, a Go button pulses. Pressing Go: if clean, Mom happy, "Good morning, <kid>! Minty fresh!", register_morning_win(), go to store. If not clean and smell effects on and calm mode off, play the green vapor puff gag (7 expanding green circles drifting to Mom, she faints, "Oops! Let's try that again.", Try again button reloads the scene). Otherwise Mom says "Hmm! Let's brush a little more first."
- Store level: Sherry walks with moods and stops; player pushes cart behind her (push up to go); HUD with smiles meter; avoid shoppers and her heels.
- Dinner/cleanup scene: choose from favorite foods, tap the plate to take bites, then wipe sticky spots; marks the day done (days_done += 1).
- Hand-washing and other home scenes were planned.

## Accessibility behaviors to keep
- No hard timers early, pause anytime, calm mode, reduced motion, per-channel volume, no flashing.
- Parent/teacher view lists which routines were practiced.

## Suggested rebuild order
1. Project skeleton, autoloads, theme, main menu.
2. Character builder plus customize screen.
3. Morning teeth-brushing scene with the vapor gag and retry.
4. Store level: cart, Sherry mood state machine, shoppers, smiles meter.
5. Item Retrieval and a simple budget.
6. Trunk packing puzzle.
7. Home phase: unload, fridge cleanout, fridge pack.
8. Parent settings (list, budget, sensory) and parent gate.
9. Android export test, then iOS.
