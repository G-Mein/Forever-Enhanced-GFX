# EnhancedGFX (WoW Forever)

Addon fuer WoW Forever (`1.60.1` / `Interface: 16001`) zur bequemen Steuerung versteckter und erweiterter Grafik-CVars ueber Schieberegler, Schalter und Auswahlmenues unter **Optionen -> AddOns -> EnhancedGFX** mit deutschen Erklaerungen zu Wirkung, Standardwert, Empfehlung und FPS-Einfluss.

## Installation & Start

- Zielpfad: `_forever_\Interface\AddOns\EnhancedGFX\`
- Im Spiel `/reload` ausfuehren (oder Addon in der Addon-Liste aktivieren)
- Oeffnen: **Esc -> Optionen -> AddOns -> EnhancedGFX**, per **Minimap-Symbol** (Linksklick: Einstellungen, Rechtsklick: Status, Ziehen: Position), **Addon-Compartment** oder `/egfx`

## Artwork & Minimap-Symbol

- `EnhancedGFX.png`: Hochaufloesendes Warcraft-Medaillon-Bild (`1024x1024`)
- `logo.tga`: Unkomprimierte `256x256` 32-Bit-BGRA-Textur mit runder Alpha-Maske fuer Minimap-Symbol, Addon-Liste (`IconTexture`) und Addon-Compartment
- Anzeige in **Optionen -> AddOns -> EnhancedGFX** (`Minimap-Symbol anzeigen`) oder per `/egfx minimap` schaltbar

## Kategorien (73 verifizierte CVars)

1. **Boden & Vegetation** (`groundEffectDensity`, `groundEffectDist`, `groundEffectFade`)
2. **Sichtweite & Details (LOD)** (`farclip`, `horizonStart`, `horizonClip`, `terrainLodDist`, `TerrainLodDiv`, `wmoLodDist`, `wmoDoodadDist`, `lodObjectFadeScale`, `lodObjectCullSize`, `lodObjectMinSize`, `lodObjectCullDist`, `doodadLodScale`, `entityLodDist`)
3. **Wasser & Reflexionen** (`reflectionMode`, `waterDetail`, `pbrLiquidDetail`, `rippleDetail`, `refraction`, `reflectionDownscale`)
4. **Licht, Schatten & Nebel** (`giQuality`, `graphicsLightMode`, `SSAO`, `sunShafts`, `volumeFog`, `volumeFogLevel`, `volumeFogInterior`, `bloomEnable`, `bloomUserMult`, `clusteredShading`, `specular`, `shadowMode`, `shadowTextureSize`, `shadowNumCascades`, `shadowSoft`, `shadowBlendCascades`, `entityShadowFadeScale`, `shadowRt`)
5. **Wetter, Partikel & Effekte** (`weatherDensity`, `particleDensity`, `particleMTDensity`, `particleOverrideScale`, `particulatesEnabled`, `projectedTextures`, `spellClutter`, `physicsLevel`, `ffxGlow`, `ffxDeath`, `ffxNether`, `Outline`, `OutlineEngineMode`, `outlineModeShowLootEffectWhenDisabled`)
6. **Schaerfe, Anti-Aliasing & Bild** (`ResampleAlwaysSharpen`, `ResampleSharpness`, `ResampleQuality`, `RenderScale`, `ffxAntiAliasingMode`, `CMAA2Quality`, `CMAA2ExtraSharpness`, `textureFilteringMode`, `worldBaseMip`, `terrainMipLevel`, `componentTextureLevel`, `worldPreloadHighResTextures`, `vrsValar`, `animFrameSkipLOD`, `Gamma`, `Contrast`, `Brightness`, `cameraDistanceMaxZoomFactor`, `violenceLevel`)

## Presets & Schutzfunktionen

- **Ultra+ (Empfohlen):** Alle 9 bekannten Forever-Ultra-Tweaks plus abgestimmte Sichtweite, GI, SSAO, Schatten, Partikel und FSR-Schaerfe.
- **Max Immersion (Extrem):** Maximale Sichtweiten, 4096px-Schatten und volle Zaubereffekte (ohne Raytracing/Supersampling).
- **Ausgewogen (Mittel-Hoch):** Deutlich besseres Bild bei moderater GPU-/CPU-Last.
- **Performance (FPS-Fokus):** Hohe Bildraten mit aktiver FSR-Schaerfe und 8x AF.
- **Backup & Reset:** Speichert beim ersten Start den Ausgangszustand (`EnhancedGFXDB.backup`); jederzeit wiederherstellbar.
- **Automatik:** Optionales Anwenden beim Login (inkl. 5s-Nachlauf), Schutz gegen Blizzard-Grafikpresets via `CVAR_UPDATE` und optionale Spiegelung auf 44 `RAID*`-CVars.

## Slash-Befehle

- `/egfx` oder `/enhancedgfx` -> Einstellungen oeffnen
- `/egfx preset <ultra|max|balanced|performance>` -> Preset anwenden
- `/egfx status` -> Anzahl unterstuetzter CVars, Overrides und Schutzflags
- `/egfx diff` -> Abweichungen vom WoW-Standard auflisten
- `/egfx info <cvar>` -> Erklaerung, aktueller Wert, Standard und Konsolenbefehl
- `/egfx backup` -> Backup wiederherstellen
- `/egfx reset` -> Alle verwalteten CVars auf WoW-Standard zuruecksetzen
- `/egfx minimap` -> Minimap-Symbol ein-/ausblenden
- `/egfx help` -> Befehlsuebersicht anzeigen
