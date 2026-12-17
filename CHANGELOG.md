# Changelog

All notable changes to **Starlane** are documented in this file.

Format follows [Keep a Changelog](https://keepachangelog.com/). Versioning follows [Semantic Versioning](https://semver.org/).

---

## [1.0.52] — 2026-12-15

### Fixed
- **Wingman fire.** An escort's missiles no longer detonate on you or vanish when you drop chaff. They stay locked on the hostile. A scout or tug no longer drops to a dead stick and asks to be looted. Pirate-den turrets no longer hit the escort.
- **Patrol missiles.** A missile locked on another ship no longer clips you on the way past. Police and militia missiles no longer lock the capital of your station-defense job.
- **Customs.** The warning says customs scan whether the ship closing in is police or militia.
- **Escorts.** The convoy hauler is no longer deleted for flying through a station, which had failed the contract.
- **Freelane raids.** Focusing a raid in its own system clears the old gate instead of letting autopilot jump away.
- **Smuggle offers.** A weapons run is capped so it fits in the hidden hold. Seven weapons no longer sit on the board forever.
- **Freighter loan.** Taking the loan remembers the career you left and fits the freighter's own hangar, instead of filing your old parts under Freighter.
- **Notices.** Hangar fits and galaxy-map route pins show their result on screen.

---

## [1.0.51] — 2026-12-13

### Changed
- **Hostile kits.** Pirates, police, militia, and the Vael fit more guns, shields, and utilities as the pilot buys Mk amplifiers and hangar bays. Pirates lean on guns and speed, police on heavy guns and shields, militia between them, and the Vael the hottest fits. A stock ship still meets stock opponents. Freighters stay lightly armed. A hired wingman stays a step behind and climbs on the next jump.

---

## [1.0.50] — 2026-12-06

### Changed
- **README.** It describes how the game plays. Release notes stay in this changelog.
- **Source.** Ship spawning, shield hits, missile locks, station guns, cargo drops, and map markers each use one shared path. Unused helpers are gone. Flight, combat, jobs, the hangar, and saves are unchanged.

---

## [1.0.49] — 2026-12-06

### Fixed
- **Ion storms.** The storm no longer empties the capacitor in a few seconds or switches the power plant off. Energy leaks, guns stay slower, and a crossing still leaves a charge to fire. The core still runs the capacitor down if you stay.

---

## [1.0.48] — 2026-12-06

### Fixed
- **Utility descriptions.** Afterburner is an always-on thrust and top-speed bonus. Repair Nanites raise shield regeneration and add a little armor. Target Scanner adds energy. Live shots still use the gun’s own range.

---

## [1.0.47] — 2026-12-06

### Added
- **Weapon bays.** In the hangar, Primary and Secondary each start with one free bay. F buys another, up to four, for 1,500, then 3,500, then 7,000 credits. B chooses which bay Enter fits. Every fitted gun fires at once. Each gun pays its own energy and keeps its own rate of fire. Q and 1–4 still change the gun on hardpoint 1. Classic missiles stay a separate B mode.

---

## [1.0.46] — 2026-12-05

### Added
- **Utility bays.** In the hangar, Utility starts with one free bay. F buys another, up to four. B chooses which bay Enter fits. Every module in those bays works at the same time.

---

## [1.0.45] — 2026-12-05

### Fixed
- **Mission board.** Available jobs and active contracts each keep their own list. The job description sits under both, so it no longer covers the contracts you already took.

---

## [1.0.44] — 2026-12-05

### Added
- **Customs scans.** A patrol may scan a ship carrying hidden weapons, luxury goods, or electronics. The scan shows on the HUD. Leave range and it stops. A finished scan seizes that contraband and voids the matching smuggle job. A legal cargo run in the main hold is not a target.

---

## [1.0.43] — 2026-12-05

### Changed
- **Jobs explain themselves.** The Missions tab has a HOW box for the selected contract, and the focused job repeats those steps on the HUD. A cargo run tells you to buy the goods. Accepting one does not load the hold. The counter shows cargo aboard. At the destination with the goods aboard, the job says to press Enter.

---

## [1.0.42] — 2026-12-05

### Added
- **Combat salvage** — destroyed hostiles still drop credits and scrap, and often other cargo as well. A rare wreck leaves a hangar weapon or shield. Fit it at a station. A part you already own pays a few credits instead. Station guns do not hand over that gear.

---

## [1.0.41] — 2026-12-05

### Fixed
- **Station defense** — a wave credits only the retainer for the station it is attacking. Fort Kestrel's assault no longer advances Wing Barracks. A kill inside the other station's guns still counts for that station.
- **Autopilot** — H still stays on, and it now brakes into dock or jump range instead of flying through the waypoint and turning around. Press F once it is holding.

---

## [1.0.40] — 2026-12-05

### Fixed
- **Station defense counter** — kills from the assault count even outside the station guns. Destroying the bound capital fills the counter, and docking at that station pays the job. A kill somewhere else in the system still does not count. A quiet sky still does not pay.

---

## [1.0.39] — 2026-12-05

### Fixed
- **Station defense** — an open defense keeps a fight at the named station. Loading a save, jumping away, or losing the capital to station guns no longer leaves the job with nothing to shoot. The job still pays only for kills inside the station guns, or for destroying the capital bound to that defense. A quiet system does not pay.

---

## [1.0.38] — 2026-12-04

### Changed
- **Autopilot** — **H** toggles it on and leaves it flying toward NAV. **H** again turns it off. It still drops for hostiles, manual helm, a missing waypoint, or a freelane.

---

## [1.0.37] — 2026-12-04

### Fixed
- **Radiation belts** — shield and hull drain is slow enough to cross a field and finish a task inside it. Staying in the core still eats the ship. Nebula gas still only muddies scanners.

---

## [1.0.36] — 2026-12-04

### Added
- **Job focus** — accepting a contract focuses it. **T** on the mission board, **[ ]** in flight, or the job row on the system map selects which contract NAV follows. The waypoint aims at the next gate, then the drop-off. The focused job stays on the HUD with that hop.

---

## [1.0.35] — 2026-12-04

### Fixed
- **Militia Retainer briefing** — the contract now says kills count near the named station, or against the capital bound to that defense. It no longer says any kill during an assault counts.

---

## [1.0.34] — 2026-12-04

### Fixed
- **Lane mystery** — the Ancient Lane Core requires the echoes in order: Nyx, then Umbra, then Drift. Probing Null Segment first charts the site and does not reconstruct the core.

---

## [1.0.33] — 2026-12-04

### Fixed
- **Escort identity** — relaunch, clear, and turn-in follow the hauler’s contract. An older missing convoy stays recoverable after a new escort is accepted, and that new hauler cannot finish or clear the old job.
- **Career cargo confirm** — a second Enter confirms only the discard list just shown. Buying or selling cargo and returning to the same role asks again.
- **Station defense radius** — a kill counts only near the named station, inside that station’s defense range.

---

## [1.0.32] — 2026-12-04

### Fixed
- **Tracked contract** — accepting a job (or pressing **T** on the mission board) follows that one job. After every jump, nav aims at the next gate on the path, not whichever gate is closest. In the destination system it aims at the drop-off.
- **Escort saves** — the hauler is written with the contract and restored on load. An older log whose convoy is missing can **Enter** to relaunch the hauler or **X** to clear the job, with no pay and no penalty.
- **Station defense** — turn-in requires the stated kill count, or destruction of the capital bound to that defense. An empty system no longer pays, and no longer finishes the campaign.
- **Career fit** — each Hull Role remembers its hangar loadout, including owned guns. A swap onto a smaller hold lists the cargo that would be jettisoned and waits for a second Enter.

---

## [1.0.31] — 2026-07-20

### Added
- **Full visual pass (CPU CoreGraphics)** — richer combat FX, space, ships, and dock chrome without Metal
  - **Projectiles** — additive glow; kind-specific cores (laser tip, plasma blob, pulse dots, rail streak, missile diamond + exhaust)
  - **Particles** — soft additive cores; explosion flash + smoke; hit sparks; jump violet burst
  - **Thrust-linked engines** — glow and trail ramp with W/↑/autopilot; trails tint from hangar engine color
  - **Starfield depth** — cool / white / warm stars, rare bright giants
  - **Weather grade** — light full-screen tint + edge vignette in hazards (ships stay readable)
  - **Dock UI chrome** — faction header gradient, system-tint side rails, deeper vignette
  - **Shield fill + target brackets** — soft shield bubble; corner reticle instead of plain circle
- **Modular ship art polish** — panel seams, wing leading edges, thruster bells, cockpit specular, damage scorch

### Changed
- **Outfit vs Hangar ownership** clarified in UI and docs
  - Outfit = Mk **amplifiers**, cargo, ammo, services, **Hull Role / Career**
  - Hangar = modules, primary/secondary guns, livery
  - Drive / Shield / Power Mk renamed as amplifiers that **stack** on hangar modules
- **Hull Role / Career** (Outfit row) — Hybrid / Freighter / Interceptor; Mk kept; hangar loadout resets to class preset → re-fit owned parts after swap
- **B-mode (key 5)** — Classic missiles (Outfit ammo) **or** hangar secondary; separate secondary cooldown
- Livery is hangar-only (Outfit paint row removed)
- Documentation / Help / README / VOIDREACH / AppInfo aligned with hangar-first combat and 1.0.31 graphics

### Fixed
- Stale Outfit labels and help copy that still referred to Outfit paint or classic primary modes as the only guns

---

## [1.0.30] — 2026-07-20

### Added
- **Spacecraft Builder integration** — modular hangar inside Starlane
  - **Docked only** via Outfitter → **Ship Hangar**
  - Swap hull, wings, engines, weapons, shields, utility, livery (same catalog as Spacecraft Builder)
  - **Part install costs** (rarity × hardpoint); owned parts re-equip free
  - Live preview + stats; design saved with pilot and mirrored to shared hangar storage
- **New player ship graphics** — modular CG silhouettes (Scout / Interceptor / Gunship / Frigate / Needle + wing & engine variants) from the builder art pipeline

### Changed
- Player, ghost, and title hero ship use modular hangar art instead of the old fixed fighter outline
- **Hangar weapons fire in combat** — Space uses fitted primary; Q/1–4 cycle owned hangar guns
- Only **Pulse Laser** is free; Mass Driver / Plasma / Rail / Beam (and secondaries) cost hangar credits
- **Unified systems** — Outfit “Gun Amplifiers Mk” scales hangar guns; hangar frame parts add soft flight bonuses; HUD/status/How-to-Play/controls match hangar-first combat

---

## [1.0.29] — 2026-07-19

### Changed
- **NEWS / RADIO ticker** — compact centered strip (sized to headline, max ~520px) instead of a full-width bar; long lines ellipsize
- **Documentation** — README, HELP.md, VOIDREACH.md, in-app Help, and AppInfo brought up to date for dens, weapons, saves, and HUD polish

### Fixed
- (carried from 1.0.28) Save load after pulse/rail weapon fields; Outfitter scroll; top HUD stacking

---

## [1.0.28] — 2026-07-19

### Added
- **Player weapons** — **Pulse Array** (rapid twin bolts) and **Rail Lance** (long-range heavy slug); **Q** cycles; **1–4** select
- **Faction hulls** with new art and loadouts:
  - Pirates: **Bomber** (missile racks + plasma)
  - Police: **Enforcer** (heavy rail cruiser)
  - Militia: **Frigate** (armored rail wing)
  - Vael: **Stalker** (pulse hunter)
- **Faction-colored bolts** — pirates red, police blue, militia green, Vael teal

### Fixed
- **Save loading** — older flight logs failed to decode after pulse/rail weapon stats were added; `ShipStats` now fills missing fields with defaults

---

## [1.0.27] — 2026-07-19

### Added
- **Enemy bases / pirate dens** across the rim:
  - **Bloodwake Den** (Umbra) — Pirate Clan capital
  - **Raider's Scar** (Cinder)
  - **Mute Corsair** (Nyx)
  - **Hullbreaker Yard** (Drift)
- **Hostile dens** — turrets fire on law and on clean pilots; garrison patrols + occasional capitals
- **Dock rules** — dens welcome dirty / high pirate rep / protection; refuse clean pilots
- **Den markets & jobs** — cheap guns, black-market stock, freelane raids, “Bleed the Badge” law bounties
- **Map / HUD** — dens mark red on minimap & system map; proximity warnings

### Fixed
- Outfitter list scroll keeps Weapons / top rows fully visible
- Top-center HUD stack (campaign, weather, compass) no longer overlaps

---

## [1.0.26] — 2026-07-17

### Added
- **Freelane time trials** — enter a freelane at either terminus for an automatic end-to-end race
- **Personal bests** — times + ghost paths saved with your pilot
- **Ghost runner** — translucent gold ghost of your best lap; beat it for **Ghost Runner**
- **HUD race strip** — live time, PB delta, GHOST indicator
- Achievements: **Lane Racer** (5 PBs), **Ghost Runner** (beat your ghost)

---

## [1.0.25] — 2026-07-17

### Changed
- **Space weather polish** — stronger zone visibility (fills, borders, labels, particles) and much stronger in-zone gameplay effects
- **HUD weather strip** — live rates (e.g. shield damage/s, thrust %) without full-screen edge tint

### Fixed
- **Removed screen-edge weather vignette** — red/blue side bands no longer surround the playfield
- **Fullscreen cursor** — mouse pointer hidden while Starlane is key and full screen; restored on exit / Cmd-Tab

### Documentation
- README, in-app Help, and HELP.md brought up to date with 1.0.20–1.0.25 systems

---

## [1.0.24] — 2026-07-17

### Added
- **Environment zones** across every system — named nebulae, radiation belts, ion storms, dust clouds, cryo fields, grav sheer, EM blackouts
- **Gameplay effects** — damage, energy drain, thrust/turn penalties, scanner blackout, grav pull
- **Visuals** — radial fields, dust/ice motes, hazard rings; HUD weather strip; system map overlays

---

## [1.0.23] — 2026-07-17

### Changed
- **Larger systems** (~7× world scale) — free flight is a long haul; freelanes matter
- Freelane cruise speeds tuned for expanded layouts

### Fixed
- **Save load** — older pilots missing mine/chaff racks (and other post-1.0.20 fields) now load; defaults filled on restore

---

## [1.0.22] — 2026-07-17

### Added
- **Anomalies** — jump pockets, silent fields, lane echoes
- **Lane mystery** — Nyx → Umbra → Drift → Ancient Lane Core (bypass offline freelane rings; **L** boost)
- **Survey missions** — plant beacons at planets, wrecks, anomalies

---

## [1.0.21] — 2026-07-17

### Added
- **Wingman roles** — Gunner, Scout, Freighter Tug (Outfit −/+)
- **Mines & countermeasures** — **J** drop mines, **K** chaff (racks scale by hull)
- **Freelane raids** — dirty contracts to hit freighters on lanes

---

## [1.0.20] — 2026-07-17

### Added
- **Timed cargo** and **smuggling** (hidden hold)
- **Insurance** and **freighter loans**
- **Trade route pin** (**U**)
- **Station investment** tiers
- **Freeport 7 warehouse**

---

## [1.0.19] — 2026-07-16 … [1.0.0] — 2026-07-16

Earlier releases: Voidreach / Vael tech, reputation & wanted, hull classes, paint jobs, scanner, capital raids, station defenses, ironman, three-slot saves + autosave, galaxy/system maps, freelanes, and core sandbox loop. See git history for full detail on 1.0.0–1.0.19.

---

[1.0.31]: #1031---2026-07-20
[1.0.30]: #1030---2026-07-20
[1.0.29]: #1029---2026-07-19
[1.0.28]: #1028---2026-07-19
[1.0.27]: #1027---2026-07-19
[1.0.1]: #101---2026-07-16
[1.0.0]: #100---2026-07-16
