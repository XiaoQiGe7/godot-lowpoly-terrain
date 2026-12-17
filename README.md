# Terrace Lab · Low-poly landscapes for Godot

English · [简体中文](README.zh-CN.md) · [Changelog](CHANGELOG.md) · [MIT License](LICENSE)

Generate a landscape from a seed, fly from a mountain lake to the coast, then change the forest without moving the river. Terrace Lab is a standalone **Godot 4** project written in GDScript. It generates its meshes at runtime and needs no external art packs, plugins or .NET setup.

![A generated river valley with snow-covered ridges, woodland and a lake draining into the sea](docs/images/valley.jpg)

## Run it

1. Open **Godot 4.7.1** and import [project.godot](project.godot). The project uses the GL Compatibility renderer.
2. Press **F5** to launch [RandomLandscape](Scenes/RandomLandscape.tscn). The runtime UI is in Simplified Chinese. The labels below match the controls in the sidebar.
3. In **基础** (Basic), set **地形** (Terrain) to **混合地貌** (Mixed terrain), **生态** (Biome) to **自然分区** (Natural regions), and **地形种子** (Terrain seed) to `1743`. Click **生成** (Generate).
4. Open **地貌** (Regions), choose **木桥、土路与营地** under **渡口** (Crossing), and generate again. Use **只换森林** to reroll the forest while keeping the same terrain and watercourse.

This is a landscape preview, not an editor plugin or a playable game. It does not provide character navigation or fluid simulation.

## Same terrain, different biomes

These four views use the same terrain seed and camera. Changing the biome changes the ground palette, canopy, understory and shoreline plants, not the height field.

| Taiga | Cherry grove |
|---|---|
| ![Evergreen conifers around the lake](docs/images/taiga.jpg) | ![Pink flowering trees by the same lake](docs/images/cherry.jpg) |
| **Desert** | **Palm coast** |
| ![Cacti and dry scrub](docs/images/desert.jpg) | ![Palms on sandy banks](docs/images/palms.jpg) |

- **12 terrain types, 32 layouts.** Try plains, hills, mountains, canyons, islands, plateaus, volcanoes, karst, fjords, deltas, dunes or mixed terrain. With mixed terrain, seeds `1743`, `1744` and `1745` give a lake-fed channel, a confluence and a branching river mouth respectively.
- **12 biome options.** Choose one of ten individual biomes, the original four-way blend, or natural regions driven by elevation, local water level, moisture and terrain type.
- **Mixed terrain.** Adjust the relative lengths of mountain, gorge, hill, plain and coastal sections along a river. The weights do not specify exact land area. The water surface follows a downhill profile with a level lake section.
- **Optional crossings.** The generator looks for suitable banks, checks the slopes of the approaches and places two camps. If no site fits, the landscape stays unchanged. Try a different valley seed or lower the relief.

![A wooden footbridge, dirt paths and two riverside camps](docs/images/crossing.jpg)

## Controls

| Input | Action |
|---|---|
| Left drag / wheel | Orbit / zoom |
| `N` / `R` | Reroll unlocked seeds / reset camera |
| `C` / `Esc` | Toggle free flight / return to orbit |
| Right drag / middle drag in flight | Look / pan |
| `WASD`, `Q` / `E` in flight | Move, descend / ascend |
| Wheel / `Shift` in flight | Adjust speed / hold for 3× speed |
| `H` / `F3` | Toggle sidebar / performance overlay |

## Reproduce a landscape

**锁定** locks a seed, not the resulting coordinates. Trees and crossings are still checked against the new ground when terrain changes. In mixed terrain, **只换山谷**, **只换湖泊** and **只换森林** reroll the valley, lake or forest separately.

**应用预设** applies one of four vegetation presets immediately. **高级** (Advanced) controls the fraction of eligible tree sites, patch size, crown scale, height variation, shrub density and local roughness. Click **生成** after manual adjustments.

By default, tree and rock counts are per 128 × 128 m. With a forest width of 384 m, a tree setting of 180 targets 1,620 trees. Water and steep slopes can limit placement. The header shows actual and target counts. The fixed-count option preserves the original distribution mode.

**保存** (Save) writes the current settings to `user://random_landscape_recipe.json`, replacing the previous recipe. **载入** (Load) regenerates it. Camera position and seed locks are not saved. Older unversioned recipes retain their classic layout rules.

## Source and checks

- [World](Scripts/World/) — scene controller, terrain, climate and water profiles
- [Vegetation](Scripts/Vegetation/) and [Structures](Scripts/Structures/) — plant geometry, spatial batches, bridge and camps
- [Camera](Scripts/Camera/), [UI](Scripts/UI/), [Common](Scripts/Common/) and [Shaders](Shaders/) — flight controls, recipes, mesh helpers and materials
- [Tests](Tests/) — regression checks and a repeatable benchmark

Run from the project root with `godot` on your PATH. Tests write their own JSON file and screenshots under `artifacts/`, not to your saved recipe.

```sh
godot --headless --path . --script res://Tests/RandomLandscapeChecks.gd
godot --windowed --resolution 1280x720 --path . --script res://Tests/RandomLandscapeChecks.gd -- biomes
godot --windowed --resolution 1280x720 --path . --script res://Tests/RandomLandscapeChecks.gd -- lod
godot --windowed --resolution 1920x1080 --disable-vsync --path . --script res://Tests/LandscapeBenchmark.gd
```

Other focused checks: `-- layouts`, `-- combinations` and `-- crossings`. The benchmark samples 150 frames after a 35-frame warm-up per camera path. Frame intervals are not GPU-only timings. The F3 overlay reports tree counts by detail and shadow settings, not the number of visible trees.

See the [roadmap (Chinese)](ROADMAP.md) for current scope and possible next steps.

## License

The project code and accompanying documentation are available under the [MIT License](LICENSE). The screenshots were rendered from this project without external art packs. Godot and third-party asset packs are not bundled or licensed by this repository. If you distribute a binary containing the engine, follow [Godot's license requirements](https://godotengine.org/license/).
