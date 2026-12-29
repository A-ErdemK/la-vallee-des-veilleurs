# Changelog

Versions follow [Semantic Versioning](https://semver.org).

## [3.0.1] - 2026-12-29

### Fixed
- The game no longer stays frozen in the background after it is closed. This works around a Godot 4.8 shutdown hang ([godotengine/godot#126038](https://github.com/godotengine/godot/issues/126038)); progress and settings are written first.
- Health bars no longer cover the pause menu during a fight.
- The equipment screen fits on screen when the large text option is on.

## [3.0.0] - 2026-12-29

### Changed
- Sky, stone, ground, grass and water rebuilt, with reflections on the water and mountains in the mist.
- Combat relit: hit lighting, colour grading and a three-quarter camera.
- Sharper image during fights.
- Simpler interface, with equipment shown as 3D objects.

## [2.0.0] - 2026-12-28

### Added
- Six colossal guardians. Each has its own arena, filmed entrance, rule and second phase.
- New, more realistic fire.

### Changed
- The fires in the valley are now places to rest. Fights happen in the guardians' own arenas.

## [1.4.0] - 2026-12-27

### Added
- Health, stamina and healing.
- Four blades with their own combos, relics and blade tempering.
- Jump, charged jump, running and post-dodge attacks.
- Two-phase bosses that counter and punish careless healing.
- Rematches at relit fires.
- Japanese voices, with French as an option.

## [1.3.0] - 2026-12-27

### Added
- Remappable controls and a larger text option.
- One embroidered flame on the cape for each relit fire.

### Fixed
- Effects no longer recompile in the middle of a fight.

## [1.2.0] - 2026-12-27

### Added
- Author credit on the ending screen and in the program details.

## [1.1.0] - 2026-12-27

### Changed
- Fire forms are announced without a banner.
- Saves are written to a separate file first, then swapped in.
- Unplugging the gamepad pauses the game.

## [1.0.0] - 2026-12-26

First complete version: the open valley, five fires, the summit duel and the ending.
