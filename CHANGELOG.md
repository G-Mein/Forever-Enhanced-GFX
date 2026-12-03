# Changelog

## 1.2.0 - 2026-12-03

### Hinzugefuegt
- Vollstaendige 5-Sprachen-Lokalisierung (`Locale.lua` + TOC `Notes-*`) fuer Englisch (`enUS`/`enGB`), Deutsch (`deDE`), Spanisch (`esES`/`esMX`), Franzoesisch (`frFR`) und Russisch (`ruRU`).
- Explizite Profil-Speicherung und -Wiederherstellung (`EnhancedGFXDB.userProfile`) ueber Buttons (`Profil speichern` / `Profil laden`) und Slash-Befehle (`/egfx save`, `/egfx load`).
- 1-Klick-Deaktivierung fuer Wetter-, Nebel- und Atmosphaere-Effekte (`weatherDensity`, `SkyCloudLOD`, `volumeFog`, `volumeFogLevel`, `volumeFogInterior`, `ffxGlow`, `ffxDeath`, `ffxNether`, `sunShafts`, `bloomEnable`) per Button und `/egfx clearweather`.
- Neuer verifizierter CVar `SkyCloudLOD` (Himmel & Wolken-Detail) symmetrisch in allen 4 Presets.
- CurseForge-Packaging vorbereitet (`.pkgmeta`, `EnhancedGFX.png` als optimiertes `512x512`-Logo, vorbereitete `X-Website`/`X-Curse-Project-ID`-Header in `EnhancedGFX.toc`).

### Geaendert
- Einheitliche Slider-UX ueber alle 9 intern invertierten Regler (`lodObjectCullSize`, `lodObjectMinSize`, `reflectionDownscale`, `ResampleSharpness`, `worldBaseMip`, `terrainMipLevel`, `componentTextureLevel`, `vrsValar`, `spellClutter`): links = performanteste/niedrigste Stufe, rechts = beste/hoechste Qualitaet.

## 1.1.0 - 2026-11-24

### Hinzugefuegt
- Eigenes Warcraft-Medaillon-Artwork `EnhancedGFX.png` (`1024x1024`) und konvertierte `256x256` 32-Bit-BGRA-Textur `logo.tga` mit runder Alpha-Maske (embedded via `IconTexture`).
- Verschiebbares Minimap-Symbol (`Minimap.lua`, `EnhancedGFXMinimapButton`) fuer alle 14 `GetMinimapShape()`-Formen mit Linksklick (Einstellungen), Rechtsklick (Status), Tooltip und `OnHide`-Drag-Cleanup.
- Blizzard Addon-Compartment-Unterstuetzung (`EnhancedGFX_OnAddonCompartmentClick`/`Enter`/`Leave`), Einstellungs-Checkbox `Minimap-Symbol anzeigen` (`showMinimapButton`) und Slash-Befehl `/egfx minimap`.

## 1.0.0 - 2026-11-24

### Hinzugefuegt
- Neues WoW-Forever-Addon `EnhancedGFX` (`Interface: 16001`) mit nativer Blizzard-Settings-Integration (`Data.lua`, `Engine.lua`, `Options.lua`, `EnhancedGFX.lua`).
- 6 Unterkategorien mit 73 gegen `Wow.exe` (`1.60.1.71037`) verifizierten Grafik-CVars und 44 `RAID*`-Spiegel-CVars inkl. deutscher Tooltips, Invertierungs-Hinweisen, Konsolenbefehlen und FPS-Einschaetzung.
- 4 1-Klick-Presets (`ultra`, `max`, `balanced`, `performance`), Erststart-Backup (`EnhancedGFXDB.backup`) und Reset auf WoW-Standard.
- Login-Reapply (sofort + 5s), debounced Preset-Schutz (`CVAR_UPDATE`), Combat-Lockdown-Queue (`PLAYER_REGEN_ENABLED`) und Slash-Befehle (`/egfx`, `/enhancedgfx`).
