# MineWays 2.0

**Made by Digo**

MineWays 2.0 is inspired by [Mineways](https://www.mineways.com/). The main difference is that it supports builds and constructions made with mods, not just vanilla Minecraft.

MineWays 2.0 is a desktop application that converts parts of a Minecraft world (including worlds that use mods) into a 3D model in the **OBJ + MTL** format, together with the textures it needs. The exported model can be opened in Blender, Blockbench and most other 3D programs.

It can also be used simply as a block viewer: load a mod or a resource pack, click any block in the list and see its 3D model with the real textures.

---

## Table of contents

1. [What the app does](#what-the-app-does)
2. [Requirements](#requirements)
3. [Running and building](#running-and-building)
4. [Quick start](#quick-start)
5. [User interface guide](#user-interface-guide)
6. [Loading content](#loading-content)
7. [Loading a world and choosing a region](#loading-a-world-and-choosing-a-region)
8. [The 3D viewer](#the-3d-viewer)
9. [Exporting](#exporting)
10. [Export options in detail](#export-options-in-detail)
11. [What the exported files contain](#what-the-exported-files-contain)
12. [Supported features](#supported-features)
13. [Limits and known limitations](#limits-and-known-limitations)
14. [Troubleshooting](#troubleshooting)
15. [Project structure](#project-structure)
16. [How it works internally](#how-it-works-internally)
17. [Credits](#credits)

---

## What the app does

- Reads Minecraft assets (blockstates, block models and textures) from `.jar`, `.zip` and `.mrpack` files, including archives nested inside other archives.
- Lists every block it finds and lets you inspect each one in 3D.
- Reads Minecraft worlds (Anvil `.mca` region files) from a folder or from a `.zip`.
- Lets you pick a rectangular area of the world, either by typing coordinates or by dragging on a top-down map.
- Builds a mesh of that area, hiding faces that cannot be seen, applying biome colors, soft ambient-occlusion shading, fluids and special blocks.
- Exports the mesh as `model.obj` + `model.mtl` + a `textures/` folder inside a single `.zip`.

## Requirements

- **To use the app:** Windows (the build script produces a portable `.exe`). The source also runs on macOS and Linux through Electron.
- **To run from source or build it:** [Node.js](https://nodejs.org/) with npm. The dev dependencies (`electron` 33 and `electron-builder` 25) are installed automatically by `npm install`.
- **Minecraft assets:** the base game textures and models are bundled in `vanilla.zip` (Minecraft 1.21.1). For other versions, or for mods, add the corresponding `.jar` files inside the app.

## Running and building

All commands are run from the project folder.

| Goal | Command |
| --- | --- |
| Install dependencies | `npm install` |
| Run the app in development | `npm start` |
| Build the portable Windows app | `npm run build` |
| Build on Windows with one click | double-click `build.bat` |

`build.bat` installs the dependencies, prepares the `winCodeSign` tool that `electron-builder` needs on Windows (it downloads it once and caches it in `%LOCALAPPDATA%\electron-builder\Cache`), runs the build and finally prints where the result is. The finished program is written to `dist\MineWays-2.0.exe`.

The build only packages `main.js`, `preload.js`, `index.html`, `vanilla.zip`, the `js`, `css` and `lib` folders and the icon files (see the `build.files` list in `package.json`).

## Quick start

1. Start MineWays 2.0. The base Minecraft assets load automatically and the block list fills up.
2. Click **Add files** and select the `.jar` files of the mods used in your world (and any resource pack you want to use). You can also drag the files into the window.
3. Click **Open world folder** and choose the world folder (the one that contains the `region` folder), or add a world `.zip` with **Add files**.
4. In the **World loaded** panel, choose the dimension and type the area (X, Y, Z ranges) or click **Select on map** and drag a rectangle.
5. Click **Load region**. The model appears in the viewer.
6. Click **Export OBJ + textures**. A `.zip` file is downloaded.

## User interface guide

### Title bar and header

- The window has custom controls (close, minimize, maximize), displayed in the style of the operating system.
- **Add files** opens a file picker for `.zip`, `.jar` and `.mrpack` files. Several files can be selected at once.
- **Open world folder** opens a folder picker for a saved world (the folder that contains `region`).

### Left sidebar

- **World loaded** panel (visible only when a world was found):
  - **Dimension** selector – every `region` folder found is listed (for example the overworld, `DIM-1` for the Nether and `DIM1` for the End).
  - **X / Y / Z** fields – "from" and "to" values of the area, in block coordinates.
  - **Select on map** – opens the top-down map to pick the area visually.
  - **Soft shading (AO)** – darkens corners and creases for a more realistic look.
  - **Skip blocks** – a regular expression; blocks whose name matches it are not drawn. Example: `stone|dirt` hides every block whose id contains `stone` or `dirt`.
  - **Load region** – reads the chunks and builds the model.
- **Blocks** counter – number of blocks (blockstates) found.
- **Namespace filter** – hidden until blocks are loaded; narrows the list to one mod or to `minecraft`.
- **Search** – filters the list by text (block name or mod name).
- **Block list** – click a block to view it. Only the first 500 matches are listed; use the search to narrow down.

### Viewer area

- The 3D canvas, with a hint line at the top and a bottom bar.
- The bottom bar shows information about what you selected, the **Export options** menu and the **Export OBJ + textures** button.
- A status bar at the very bottom shows the latest message or progress.
- A thin progress strip at the top of the window animates while the app is busy.

## Loading content

Anything can be loaded in any order, and several times. Everything is merged into one index; **the first file that provides a given asset wins**, so load higher-priority packs first.

What the app looks for inside every archive:

| Path inside the archive | Purpose |
| --- | --- |
| `assets/<namespace>/blockstates/*.json` | which model each block state uses |
| `assets/<namespace>/models/**/*.json` | block and item models |
| `assets/<namespace>/models/**/*.geo` and `assets/<namespace>/geo/*.geo.json` | geometry models (Bedrock-style) used by some mods |
| `assets/<namespace>/textures/**/*.png` | textures |
| `assets/<namespace>/textures/**/*.png.mcmeta` | animation data for textures |
| `data/<namespace>/worldgen/biome/*.json` | biome colors (grass, foliage, water) |
| `region/r.X.Z.mca` | world region files |

Other details:

- Archives found inside archives (for example a mod that bundles other mods) are opened automatically.
- `.class` files are scanned on demand (only for mods that have blocks without a JSON model): the model layers built in code (`createBodyLayer` / `LayerDefinition`) are read by a small bytecode interpreter.
- Block entries are keyed as `namespace:name`, exactly as in the game.
- To get the blocks and textures of the base game for a version other than 1.21.1, add the Minecraft client `.jar` (`.minecraft/versions/<version>/<version>.jar`).
- Resource packs are just archives with the same `assets` structure, so adding one provides replacement textures when it is loaded before the pack you want to override.

## Loading a world and choosing a region

### Supported worlds

- Java Edition worlds in the Anvil format with named block palettes (Minecraft **1.13 and newer**). Older worlds that store numeric block IDs are rejected with a message.
- Chunk compression types GZip, Zlib (deflate) and uncompressed are supported. Chunks stored with the external/LZ4 format are skipped.
- Both the modern chunk layout (`sections`, `block_states`) and the older 1.13–1.17 layout (`Level`, `Sections`, `Palette`) are read, including the older packed-array format that crosses 64-bit words.
- Block entities are read to find banners and camouflaged blocks.

### Typing the area

Fill in the six numbers in the world panel. Defaults are set from the first region file found: a 64 × 64 area in X/Z and a Y range from -64 to 128. The area is inclusive on both ends.

If the numbers are invalid, or the "to" value is smaller than the "from" value, you get an *Invalid bounds* message. The area may not exceed about **30 million blocks** (width × height × depth).

### Picking the area on the map

Click **Select on map**. The map draws a top-down view of every region file of the selected dimension (colored from the top-most block of each column, with simple shading by height). Larger worlds take longer; the status bar shows progress. Controls:

| Action | Result |
| --- | --- |
| Left-drag | draw the selection rectangle |
| Left-drag a corner handle | resize the existing selection |
| Hold **Shift** while dragging | snap the selection to whole chunks (16 × 16) |
| Middle or right mouse button drag | pan the map |
| Mouse wheel | zoom in and out |
| Double-click | zoom to fit all regions |

The map shows a grid (every block when zoomed in, then every chunk, then every 64 blocks and every region border), coordinate labels, and a text label with the selection size in blocks and chunks. **Use selection** copies the X and Z values into the fields, and **Close** returns without changes. The **Y** limits are not chosen on the map; edit them in the fields afterwards (the Y upper limit also controls how high the map looks).

## The 3D viewer

### Viewing a single block

Click a block in the list. The app builds its model and shows it, including:

- every element and face, with texture UV mapping, rotation and `uvlock`;
- tall blocks (doors, tall plants), shown with both halves;
- beds, shown as head + foot;
- animated textures, which play in the viewer;
- biome-tinted blocks, using default colors.

The bottom bar says how many elements the model has, and whether an approximation was used (see [How block models are found](#how-block-models-are-found)). If textures are missing, it tells you to drop the Minecraft `.jar`; missing textures are drawn as the classic purple/black checkerboard.

### Camera controls

| Action | Result |
| --- | --- |
| Left-drag | rotate |
| Middle or right drag (or Shift + left drag) | pan |
| Mouse wheel | zoom (toward the cursor) |
| Double-click | reset the view |
| `R` | reset the view |
| `G` | show or hide the bounding box and grid |

### Inspecting a loaded world

After loading a region, a simple **click** (without dragging) on a face selects the block under the cursor:

- a red outline marks the block;
- the status bar and the bottom bar show the block coordinates, name, properties, camouflage (if any), the shape used, the texture of the clicked face, which blocks are behind it, how many faces were generated, the texture size, whether it is animated or has transparency, and the face color and UV;
- a preview of the clicked texture appears at the right (click it to dismiss);
- the block name is copied to the clipboard;
- **Alt + click** selects the block *behind* the previous one, so you can look through glass, leaves and so on.

The same text is also written to the developer console.

## Exporting

Click **Export OBJ + textures** (enabled when something is loaded). The app builds the textures, compacts the mesh, then downloads a `.zip` named after the block (for example `oak_stairs.zip`) or the region (`world_<x>_<z>.zip`). The final status line shows how many vertices, UVs and faces were written, the atlas size and the file size.

Open the zip's `model.obj` in any 3D program. Keep `model.mtl` and the `textures` folder next to it.

## Export options in detail

Open **Export options** next to the export button.

| Option | Default | Description |
| --- | --- | --- |
| **Merge textures into a single atlas** | on | Packs every texture into one `atlas.png` (with a 1-pixel border extension to prevent color bleeding). Easier to use in other software. When off, each texture becomes its own PNG and its own material. |
| **Export all animation frames** | off | For animated blocks (water, lava, fire…). When on, every frame is exported as an extra atlas/texture and an extra `model_fN.mtl` is written, so you can swap materials per frame. Up to 64 frames. When off, only one frame is used. |
| **Animation frame** | 0 | Which frame to use when "export all frames" is off. `0` is the first frame. |
| **Optimize for Blockbench (maximum)** | on | Prepares a lean mesh: faces stay as quads, ambient occlusion is disabled, hidden and duplicate faces are removed, vertex colors are reduced to a few variations per texture and the zip is compressed more. |
| **Max texture size (px)** | 16 | Pixels per block. A texture is only shrunk while every face that uses it keeps at least this many pixels per block, so 64×64 chest textures and mod texture sheets stay sharp while large resource-pack block textures are reduced. `16` matches the game; `0` keeps the original resolution. |
| **FramedBlocks frame** | on | Draws the wooden frame over the camouflaged texture on FramedBlocks. |
| **Swap camouflages of double blocks** | off | For two-part framed blocks, swaps which camouflage goes on which half. |
| **Model scale** | 1 | Multiplier for the coordinates. `1` means one block equals one unit. |

Notes:

- **Soft shading (AO)** (in the world panel) is applied to the loaded mesh and is exported as vertex data only when "Optimize for Blockbench" is off.
- Biome tinting is baked into the texture color per face group.

## What the exported files contain

```
<name>.zip
├── model.obj          the mesh (vertices, UVs, faces grouped by material)
├── model.mtl          materials (one per texture, or one for the atlas)
├── model_f1.mtl …     extra material files, only with "all animation frames"
└── textures/
    ├── atlas.png      the packed atlas (when atlas is on)
    ├── atlas_f1.png … extra frames
    └── <name>.png     individual textures (when atlas is off)
```

- Transparent textures get a `map_d` entry so the alpha channel is used.
- Animated textures are exported using the chosen frame.
- Texture colors that were tinted by biome are baked into separate texture tiles.

## Supported features

### Models

- Vanilla/Forge/Fabric blockstates: `variants`, `multipart`, weighted random variants, and Forge `forge_marker` blockstates.
- Block models with parents, texture variables, element rotation (with rescale), face rotation, `cullface`, `tintindex` and `uvlock`.
- Built-in models: `cube`, `cube_all`, `cube_column`, `cube_bottom_top`, `orientable`, `cross`, `tinted_cross`.
- Geometry (`.geo`/`.geo.json`) models used by some mods.
- Random variants are chosen from several seeds so large areas look varied instead of repetitive.

### Special blocks

- **Fluids:** water and lava, with level-based heights, sloped surfaces that follow neighbors, correct side-face cropping and waterlogged blocks (including seagrass, kelp and bubble columns). The top surface slopes together with the side walls, so there are no overhangs.
- **Entity-style models** that have no block model of their own: chests (single, double, trapped, ender), shulker boxes, beds, standing and wall signs, hanging signs, banners (including their patterns and colors), mob heads and skulls (skeleton, wither skeleton, zombie, creeper, player, piglin, dragon), decorated pots, and modded chests and beds. Chest-type models (single, double, trapped, ender, copper and mod chests) follow the game's upside-down model layout, so lid, latch and tripwire hook are placed correctly.
- **Camouflage blocks:** blocks from mods such as FramedBlocks and Copycat. The camouflage block stored in the block entity is read and used for the faces; double blocks can use two different camouflages. The mod's own shape is kept when possible; otherwise a vanilla shape is used as an analog (slab, stairs, fence, wall, door, trapdoor, pane, bars, carpet, ladder, torch, lever and more).

### Rendering and mesh

- Hidden faces are removed: faces against opaque neighbors, and faces between neighboring blocks of the same transparent material (glass, ice, leaves, water, lava, slime, honey, spawners and portals). Connected glass therefore forms one continuous surface, including camouflaged glass.
- Optional soft ambient occlusion.
- Biome colors for grass, foliage and water, smoothed across a 5 × 5 area so there are no hard edges between biomes. Colors come from the loaded biome data and the `colormap/grass.png` and `colormap/foliage.png` textures.
- Fixed colors for spruce and birch leaves and lily pads, as in the game.
- Textures are shared and reused; animated textures are supported.

### Interface

- Custom window controls, animated transitions, drag-and-drop of files anywhere on the window, toast notifications and a progress strip.
- Light and dark appearance that follow the system setting.

## How block models are found

When a block is baked, the app tries these sources in order and stops at the first one that produces geometry:

1. The normal blockstate and its models.
2. For camouflage/copycat blocks whose model is just a cube, a vanilla look-alike shape (slab, stairs…).
3. A model built in code: the decorated pot, or a mod model layer found in the mod's `.class` files whose name matches the block (the texture is matched by name under `textures/entity` or `textures/block`).
4. The item model of the same name.
5. A built-in entity model (chests, beds, signs…).
6. A geometry (`.geo`) model.
7. An approximate FramedBlocks shape (slab, stairs or panel).
8. A cube guessed from textures named like the block (`_side`, `_top`, `_front`, `_bottom`, `_on`, `_off`).

The bottom bar names the approximation that was used (for example *vanilla block shape (oak_stairs)* or *cube approximated from textures (the real model is mod code)*). Blocks that do not provide anything to draw are listed in the debug output as *with nothing to draw*.

## Limits and known limitations

- A world area may contain at most about 30 million blocks. Large areas need a lot of memory; export smaller regions if the app becomes slow.
- Worlds from before Minecraft 1.13 (numeric IDs) are not supported.
- Blocks whose shape is created by mod code are read from `LayerDefinition` model layers when the class name or layer name matches the block name; renderers that build shapes in other ways are approximated or drawn as a cube. The orientation of such models follows the vanilla block entity convention and the `facing` property.
- Per-state tint overrides from mods and any special shader effects are not reproduced.
- Entity-style blocks (banners, signs, heads…) use the built-in definitions, so unusual modded versions may look different.
- The atlas may not exceed 16384 pixels in height; if it does, the app asks you to export a smaller region, reduce the texture size or turn off the atlas.
- Animated textures are exported as a single frame unless "Export all animation frames" is on.
- Each 4 × 4 × 4 biome cell is used for tinting; the exact per-block biome blending of the game is approximated.

## Troubleshooting

| Problem | What to do |
| --- | --- |
| The block list is empty | Click **Add files** and add mod `.jar` files. The base game is loaded automatically in the packaged app. |
| Textures look purple/black | The texture is missing. Add the Minecraft `.jar` or the mod that provides it. |
| A block is shown as a plain cube | Its real model is defined by mod code that could not be matched to the block (no model layer with a similar name, or no texture under `textures/entity` or `textures/block`). See [How block models are found](#how-block-models-are-found). |
| *Invalid bounds* | Check that every field has a number and that each "to" value is greater than or equal to its "from" value. |
| *Region too large* | Select a smaller area. |
| *Worlds older than 1.13 are not supported* | Open and save the world in a modern Minecraft version first. |
| *atlas too large* | Export a smaller region, lower **Max texture size**, or turn off the atlas. |
| A camouflaged block is plain or wrong | Check the debug output (developer console) for the lines about camouflage; the mod's block entity data must be present in the world. |
| Water or leaves look the wrong color | Add the Minecraft `.jar` so the color maps and biome data can be read. |
| The exported model is huge | Turn on **Optimize for Blockbench**, set a small **Max texture size** and skip blocks you do not need with the **Skip blocks** field. |

## Project structure

```
mineways/
├── main.js            Electron main process: creates the window and handles its controls
├── preload.js         exposes the safe API (window controls, bundled vanilla.zip) to the page
├── index.html         the whole user interface and the script/style includes
├── vanilla.zip        base Minecraft 1.21.1 assets
├── package.json       app metadata, scripts and electron-builder configuration
├── build.bat          one-click Windows build
├── build/             icons (png, ico, svg)
├── lib/               third-party libraries: three.min.js, jszip.min.js and the Inter fonts
├── css/
│   ├── theme.css      base theme and layout
│   ├── mono.css       the monochrome / glass look
│   ├── bar.css        bottom bar and window title bar styling
│   └── animation.css  animations and transitions
└── js/
    ├── base.js        shared helpers, global state, window controls, toasts, progress strip
    ├── files.js       reading archives, drag and drop, file inputs, world file discovery
    ├── list.js        block list, filter and search
    ├── models.js      blockstate and model resolution, built-in models, texture loading logic
    ├── textures.js    texture loading, animation metadata, transparency detection
    ├── geometry.js    face generation from model elements, UV and rotation math
    ├── special.js     entity-style models (chests, beds, signs, banners, heads…)
    ├── jclass.js      `.class` file reader
    ├── jvm.js         bytecode interpreter that extracts model layers
    ├── code.js        model layers from mod code and the decorated pot
    ├── geo.js         geometry (.geo) model support
    ├── shapes.js      vanilla analogs, FramedBlocks shapes and the cube guess
    ├── camouflage.js  camouflage detection and application (FramedBlocks, Copycat)
    ├── bake.js        the pipeline that turns a block + properties into faces
    ├── biomes.js      biome colors and color maps
    ├── viewer.js      Three.js scene, camera, block viewer and region loader with inspection
    ├── nbt.js         NBT parser, chunk reader and decompression
    ├── world.js       region loading, face emission, culling, fluids, AO
    ├── map.js         top-down map and area selection
    ├── export.js      atlas building, mesh compaction and OBJ/MTL writing
    └── init.js        loads the bundled Minecraft assets at startup
```

All source files are intentionally written compactly, on a single line each, and without comments.

## How it works internally

1. **Indexing.** Every archive is scanned; entries are indexed by `namespace:path` in separate tables for blockstates, models, textures, geometry, animation metadata and biomes. Nothing is decoded until needed.
2. **Baking a block.** `bake` takes a block name, its properties and a random seed. It resolves the blockstate, loads the model chain (parents and textures), and produces a list of quads with positions, UVs, a cull direction and a tint kind. Results are cached.
3. **Camouflage.** For camouflaged blocks the camouflage block is baked too, and its faces replace the host's faces direction by direction (two camouflages for double blocks, split by which half of the block each element is in).
4. **Reading the world.** Region files are decompressed chunk by chunk and parsed as NBT. Block palettes are unpacked into a flat grid of palette indexes; biomes are stored on a coarse 4 × 4 × 4 grid; banner and camouflage block entities are collected.
5. **Emitting faces.** Each solid grid cell emits its baked quads, skipping faces that are hidden by opaque neighbors or by neighbors of the same transparent material. Fluids are cropped to their surface height and sloped toward their neighbors. Biome colors are smoothed and applied per face; AO is computed from neighbor occlusion.
6. **Viewing.** Faces are grouped by texture into Three.js meshes. Clicks use a raycaster to find the block and face under the cursor.
7. **Exporting.** Faces are grouped by texture and color variation; tiles are cropped, tinted and packed into an atlas; vertices and UVs are de-duplicated; degenerate, hidden or duplicate faces are removed in Blockbench mode; the OBJ, MTL and textures are zipped.

## Credits

- Created by **Digo**.
- Uses [three.js](https://threejs.org/) for rendering, [JSZip](https://stuk.github.io/jszip/) for archives, [Electron](https://www.electronjs.org/) and electron-builder for the desktop app, and the [Inter](https://rsms.me/inter/) font.
- Minecraft is a trademark of Mojang Studios. This project is not affiliated with or endorsed by Mojang or Microsoft. Minecraft assets (`vanilla.zip`) are used to display and convert content you own; respect the licenses of the mods and packs you load.
