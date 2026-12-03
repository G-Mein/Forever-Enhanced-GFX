# EnhancedGFX (WoW Forever)

Addon for WoW Forever (`1.60.1` / `Interface: 16001`) to conveniently control hidden and advanced graphics CVars via sliders, checkboxes, and dropdowns under **Options -> AddOns -> EnhancedGFX**, complete with clear explanations of effect, default value, recommendation, and FPS impact.

- **Repository:** https://github.com/G-Mein/Forever-Enhanced-GFX
- **Languages (5 Locales):** English (`enUS`/`enGB`, default), German (`deDE`), Spanish (`esES`/`esMX`), French (`frFR`), and Russian (`ruRU`), including localized TOC notes.

## Installation & Getting Started

- Install via the CurseForge App, or copy the `EnhancedGFX` folder into `<WoW>\_forever_\Interface\AddOns\EnhancedGFX\`
- Run `/reload` in-game (or enable the addon in the AddOns list)
- Open via **Esc -> Options -> AddOns -> EnhancedGFX**, the **Minimap Button** (Left-click: Settings, Right-click: Status, Drag: Reposition), **Addon Compartment**, or `/egfx`

## Artwork, UX & Packaging

- `EnhancedGFX.png`: Optimized Warcraft medallion logo (`512x512` PNG, CurseForge-ready)
- `logo.tga`: Uncompressed `256x256` 32-bit BGRA texture with circular alpha mask for minimap button, AddOns list (`IconTexture`), and Addon Compartment
- Minimap button visibility can be toggled in **Options -> AddOns -> EnhancedGFX** (`Show Minimap Button`) or via `/egfx minimap`
- **Unified Slider UX:** Every slider (including internally inverted CVars such as `lodObjectCullSize`, `lodObjectMinSize`, `ResampleSharpness`, `worldBaseMip`, `spellClutter`, etc.) places performance/lowest on the left and highest quality on the right.
- **CurseForge Packaging:** `.pkgmeta` (`package-as: EnhancedGFX`, `manual-changelog: CHANGELOG.md`) and `X-Website` are configured; after CurseForge project creation, uncomment `X-Curse-Project-ID` in `EnhancedGFX.toc`.

## Categories (74 Verified CVars)

1. **Ground & Vegetation** (`groundEffectDensity`, `groundEffectDist`, `groundEffectFade`)
2. **View Distance & Details (LOD)** (`farclip`, `horizonStart`, `horizonClip`, `terrainLodDist`, `TerrainLodDiv`, `wmoLodDist`, `wmoDoodadDist`, `lodObjectFadeScale`, `lodObjectCullSize`, `lodObjectMinSize`, `lodObjectCullDist`, `doodadLodScale`, `entityLodDist`)
3. **Water & Reflections** (`reflectionMode`, `waterDetail`, `pbrLiquidDetail`, `rippleDetail`, `refraction`, `reflectionDownscale`)
4. **Lighting, Shadows & Fog** (`giQuality`, `graphicsLightMode`, `SSAO`, `sunShafts`, `volumeFog`, `volumeFogLevel`, `volumeFogInterior`, `bloomEnable`, `bloomUserMult`, `clusteredShading`, `specular`, `shadowMode`, `shadowTextureSize`, `shadowNumCascades`, `shadowSoft`, `shadowBlendCascades`, `entityShadowFadeScale`, `shadowRt`)
5. **Weather, Particles & Effects** (`weatherDensity`, `SkyCloudLOD`, `particleDensity`, `particleMTDensity`, `particleOverrideScale`, `particulatesEnabled`, `projectedTextures`, `spellClutter`, `physicsLevel`, `ffxGlow`, `ffxDeath`, `ffxNether`, `Outline`, `OutlineEngineMode`, `outlineModeShowLootEffectWhenDisabled`)
6. **Sharpness, Anti-Aliasing & Image** (`ResampleAlwaysSharpen`, `ResampleSharpness`, `ResampleQuality`, `RenderScale`, `ffxAntiAliasingMode`, `CMAA2Quality`, `CMAA2ExtraSharpness`, `textureFilteringMode`, `worldBaseMip`, `terrainMipLevel`, `componentTextureLevel`, `worldPreloadHighResTextures`, `vrsValar`, `animFrameSkipLOD`, `Gamma`, `Contrast`, `Brightness`, `cameraDistanceMaxZoomFactor`, `violenceLevel`)

## Presets & Safety Features

- **Ultra+ (Recommended):** All 9 proven Forever Ultra tweaks plus balanced view distance, GI, SSAO, shadows, particles, and FSR sharpening.
- **Max Immersion (Extreme):** Maximum view distances, 4096px shadows, and full spell effects (without raytracing or supersampling).
- **Balanced (Medium-High):** Noticeably sharper visuals with moderate GPU/CPU load.
- **Performance (FPS Focus):** High frame rates with active FSR sharpening and 8x AF.
- **Custom Profile & Disable Weather/Fog:** Save your current graphics settings in 1 click (`Save Profile` / `/egfx save`) into `EnhancedGFXDB.userProfile` and restore anytime (`Load Profile` / `/egfx load`); disable weather, fog, clouds, glow, and bloom in 1 click (`Disable Weather & Fog` / `/egfx clearweather`).
- **Backup & Reset:** Captures your initial state on first launch (`EnhancedGFXDB.backup`); restorable at any time.
- **Automation:** Optional login reapply (including 5s follow-up), protection against Blizzard graphics presets via `CVAR_UPDATE`, and optional mirroring to 44 `RAID*` CVars.

## Slash Commands

- `/egfx` or `/enhancedgfx` -> Open settings
- `/egfx preset <ultra|max|balanced|performance>` -> Apply preset
- `/egfx save` -> Save current graphics settings as custom profile
- `/egfx load` -> Load saved custom profile
- `/egfx clearweather` -> Disable weather, fog, clouds, glow, and bloom in one click
- `/egfx status` -> Show supported CVar count, overrides, and protection flags
- `/egfx diff` -> List deviations from WoW defaults
- `/egfx info <cvar>` -> Show description, current value, default, and console command
- `/egfx backup` -> Restore initial backup
- `/egfx reset` -> Reset all managed CVars to WoW defaults
- `/egfx minimap` -> Show/hide minimap button
- `/egfx help` -> Display command overview
