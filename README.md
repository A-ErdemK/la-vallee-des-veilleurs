<p align="center">
  <img src="docs/media/banner.jpg" alt="La Vallée des Veilleurs: a lone watcher faces a giant with a blue lantern" width="100%">
</p>

<h1 align="center">La Vallée des Veilleurs</h1>

<p align="center">
  <b>Six giants stopped believing in fire. Bring it back to them.</b><br>
  A third-person action game about boss fights, made with Godot 4.8.<br>
  <sub>Voices: <a href="https://elevenlabs.io">elevenlabs.io</a></sub>
</p>

<p align="center">
  <a href="../../releases/latest"><img alt="Latest release" src="https://img.shields.io/badge/download-Windows-c8501e?style=for-the-badge"></a>
  <img alt="Godot 4.8" src="https://img.shields.io/badge/Godot-4.8-478cbf?style=for-the-badge&logo=godotengine&logoColor=white">
  <a href="../../releases/latest"><img alt="Latest version" src="https://img.shields.io/github/v/release/A-ErdemK/la-vallee-des-veilleurs?style=for-the-badge&label=version&color=2b2b33"></a>
  <a href="../../actions/workflows/check.yml"><img alt="Check status" src="https://img.shields.io/github/actions/workflow/status/A-ErdemK/la-vallee-des-veilleurs/check.yml?branch=main&style=for-the-badge&label=check"></a>
  <a href="LICENSE"><img alt="Code licence: MIT" src="https://img.shields.io/badge/code-MIT-2b2b33?style=for-the-badge"></a>
</p>

<p align="center">
  <a href="https://a-erdemk.github.io/la-vallee-des-veilleurs/"><b>Website</b></a> ·
  <a href="../../releases/latest"><b>Download</b></a> ·
  <a href="#controls">Controls</a> ·
  <a href="#run-it-from-source">Run from source</a> ·
  <a href="CHANGELOG.md">Changelog</a>
</p>

<p align="center">
  <img src="docs/media/trailer.gif" alt="Extract from the trailer: jumping over a shockwave, dodging and striking back" width="100%">
</p>

Watch the [full trailer, with sound](https://a-erdemk.github.io/la-vallee-des-veilleurs/#trailer), on the game's website.

## The game

Five fires used to guard the valley. The First Watcher blew them out so he would never have to see one die. You arrive with the last lit lantern.

Relight each fire, then answer for it: every flame has a colossal guardian waiting behind it, and the last one stands at the top of the tower.

- **Six bosses, six arenas.** Each guardian has its own ground, its own rule to learn and a second phase.
- **Readable, punishing combat.** Stamina, dodges, jump attacks, guard breaks and a limited number of heals.
- **Four blades** with their own combos, plus relics that change your health, stamina or healing.
- **An open valley** to run, climb, swim and glide through between fights, with secrets off the path.
- **Rematches.** A relit fire lets you challenge its guardian again, stronger each time.
- **Keyboard and mouse or gamepad**, with every key remappable.

The menus and subtitles are in French. The voices are Japanese by default, with a French option.

## The guardians

| | | |
|:---:|:---:|:---:|
| ![The Ferryman](docs/media/boss-1.jpg) | ![The Great Reaper](docs/media/boss-2.jpg) | ![The Bell-Ringer](docs/media/boss-3.jpg) |
| **The Ferryman**<br>Le Passeur | **The Great Reaper**<br>Le Grand Faucheur | **The Bell-Ringer**<br>La Sonneuse |
| ![The Ash-Bearer](docs/media/boss-4.jpg) | ![The Last Patrolman](docs/media/boss-5.jpg) | ![The First Watcher](docs/media/boss-6.jpg) |
| **The Ash-Bearer**<br>Le Porte-Cendre | **The Last Patrolman**<br>Le Dernier Rondier | **The First Watcher**<br>Le Premier Veilleur |

## Screenshots

![The valley](docs/media/valley.jpg)

| | |
|:---:|:---:|
| ![Fire dive](docs/media/shot-1.jpg) | ![Jumping over a shockwave](docs/media/shot-2.jpg) |
| ![Burning statues](docs/media/shot-3.jpg) | ![Mid-air duel](docs/media/shot-4.jpg) |

The images and the trailer are filmed inside the game with a free camera, and the trailer is colour graded. The models, arenas, attacks and effects are the ones you play with.

## Controls

| Action | Keyboard and mouse | Gamepad (Xbox layout) |
|---|---|---|
| Move | `W` `A` `S` `D` | Left stick |
| Camera | Mouse | Right stick |
| Attack | Left click | `RB` |
| Fire form | Right click | `LB` |
| Dodge, dash in flight | `Ctrl` | `B` |
| Jump, hold to glide | `Space` | `A` |
| Sprint | `Shift` | `RT` |
| Lock on | `Q` | Right stick click |
| Heal | `R` | `LT` |
| Interact | `E` | `X` |
| Call the wind | `F` | `Y` |
| Equipment | `Tab` | `Back` |
| Photo mode | `P` | D-pad up |
| Pause and settings | `Esc` | `Start` |

Keys follow their physical position, so an AZERTY keyboard moves with `Z` `Q` `S` `D` and locks on with `A`, without any setup.

Only have five minutes? Press `F` on the title screen to go straight to the final duel. It never touches your save.

## Play

1. Download the zip from the [latest release](../../releases/latest).
2. Extract the whole folder and keep the two `Vallee` files side by side.
3. Run `Vallee.exe`. There is nothing to install.

The game is not signed, so Windows may show a SmartScreen warning the first time.

**Requirements:** Windows 10 or 11, 64-bit, with a Vulkan-capable graphics card. It was built and tuned on a laptop with integrated graphics. Keep the charger plugged in, and lower the settings under Esc, Image if it stutters.

## Run it from source

1. Install [Godot 4.8](https://godotengine.org/download) (standard build).
2. Clone the repository and open `project.godot`.
3. Wait for the first import, then press `F5`.

To build the Windows version, install the export templates and run this from the project folder, once a `build` folder exists:

```
godot --path . --export-release Windows build/Vallee.exe
```

Do not add `--headless`: the effects are baked during export and need a graphics card. Without them the game stutters the first time each effect appears.

## Project layout

| Folder | Contents |
|---|---|
| `scripts/` | Game code in GDScript. `jeu.gd` is the entry point, `joueur.gd` the player, `colosse.gd` the base shared by the giants |
| `shaders/` | Fire, water, sky, grass, cloth and impact effects |
| `modeles/` | Characters, guardians and arenas |
| `sons/` | Music layers, sound effects and voices |
| `textures/`, `polices/` | Textures and fonts |

## Credits and licence

Created by **Erdem K**.

The code is under the [MIT licence](LICENSE). The art, music, voices, story and name are not: see [ASSETS.md](ASSETS.md). Third-party work and tools are listed in [CREDITS.md](CREDITS.md).

Found a bug? [Open an issue](../../issues/new/choose). To propose a fix, read [CONTRIBUTING.md](CONTRIBUTING.md). For a security problem, see [SECURITY.md](SECURITY.md).
