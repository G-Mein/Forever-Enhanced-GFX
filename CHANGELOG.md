# Changelog - EnhancedGFX

## 1.2.1 - 2026-12-03

### Changed
- Translated `README.md` and `CHANGELOG.md` to English as the primary documentation language.

## 1.2.0 - 2026-12-03

### Added
- Full 5-language localization (`Locale.lua` + TOC `Notes-*`) for English (`enUS`/`enGB`), German (`deDE`), Spanish (`esES`/`esMX`), French (`frFR`), and Russian (`ruRU`).
- Explicit custom profile save and load (`EnhancedGFXDB.userProfile`) via buttons (`Save Profile` / `Load Profile`) and slash commands (`/egfx save`, `/egfx load`).
- One-click weather, fog, and atmosphere disable (`weatherDensity`, `SkyCloudLOD`, `volumeFog`, `volumeFogLevel`, `volumeFogInterior`, `ffxGlow`, `ffxDeath`, `ffxNether`, `sunShafts`, `bloomEnable`) via button and `/egfx clearweather`.
- New verified CVar `SkyCloudLOD` (Sky & Cloud Detail) added symmetrically across all 4 presets.
- CurseForge packaging support (`.pkgmeta`, optimized `512x512` `EnhancedGFX.png` logo, `X-Website` and prepared `X-Curse-Project-ID` header in `EnhancedGFX.toc`).

### Changed
- Unified slider UX direction across all 9 internally inverted sliders (`lodObjectCullSize`, `lodObjectMinSize`, `reflectionDownscale`, `ResampleSharpness`, `worldBaseMip`, `terrainMipLevel`, `componentTextureLevel`, `vrsValar`, `spellClutter`): left = best performance / lowest, right = highest quality.

## 1.1.0 - 2026-11-24

### Added
- Custom Warcraft medallion artwork `EnhancedGFX.png` (`1024x1024`) and converted `256x256` 32-bit BGRA texture `logo.tga` with circular alpha mask (embedded via `IconTexture`).
- Draggable minimap button (`Minimap.lua`, `EnhancedGFXMinimapButton`) supporting all 14 `GetMinimapShape()` shapes with left-click (settings), right-click (status), tooltip, and `OnHide` drag cleanup.
- Blizzard Addon Compartment support (`EnhancedGFX_OnAddonCompartmentClick`/`Enter`/`Leave`), settings checkbox `Show Minimap Button` (`showMinimapButton`), and `/egfx minimap` slash command.

## 1.0.0 - 2026-11-24

### Added
- Initial WoW Forever addon `EnhancedGFX` (`Interface: 16001`) with native Blizzard Settings integration (`Data.lua`, `Engine.lua`, `Options.lua`, `EnhancedGFX.lua`).
- 6 subcategories with 73 graphics CVars verified against `Wow.exe` (`1.60.1.71037`) and 44 mirrored `RAID*` CVars, including tooltips, inversion notes, console commands, and FPS impact estimates.
- 4 one-click presets (`ultra`, `max`, `balanced`, `performance`), first-launch backup (`EnhancedGFXDB.backup`), and WoW default reset.
- Login reapply (immediate + 5s), debounced preset guard (`CVAR_UPDATE`), combat-lockdown queue (`PLAYER_REGEN_ENABLED`), and slash commands (`/egfx`, `/enhancedgfx`).
