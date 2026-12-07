# Starlane

**Version 1.0.49**

A Freelancer-style space adventure for macOS. Pilot across the frontier — trade, ride freelanes, race your own ghost, fight pirates, raid dens, take contracts, chart anomalies, and outfit a modular ship that can survive Cinder and beyond.

See [CHANGELOG.md](CHANGELOG.md) for full release notes. In-app **Help → Starlane Help** and [docs/HELP.md](docs/HELP.md) cover controls and systems.

## Highlights

- **Ship Hangar (Spacecraft Builder)** — modular hulls, wings, engines, weapons, shields, utility, livery
- **Outfit Mk amplifiers** — Gun / Drive / Shield / Power / Hold stack on hangar modules
- **Hull Role / Career** — Hybrid · Freighter · Interceptor (big cargo & combat tradeoffs)
- **Large systems** — free flight is a long haul; **freelanes** are the fast path
- **Hangar combat weapons** — Space primary · Q/1–4 owned guns · B secondary / missiles · **5** toggles B-mode
- **Faction fleets** — pirate / police / militia / Vael hulls with distinct guns and colors
- **Enemy bases** — pirate dens with turrets, garrisons, den markets, and dirty jobs
- **Graphics polish** — additive combat FX, thrust-linked engines, colored starfields, weather grade, dock chrome
- **Freelane time trials** — personal bests and a gold **ghost** of your best lap
- **Stations** — trade, missions, outfitter, repairs, investment, Freeport 7 warehouse
- **Combat** — hangar guns, classic missiles, mines, countermeasures
- **Contracts** — bounties (scan first), timed cargo, smuggling, escorts, freelane raids, surveys
- **Space weather** — nebulae, radiation, ion storms, dust, cryo, grav sheer, EM blackout
- **Exploration** — planets, wrecks, anomalies, lane mystery → Ancient Lane Core
- **Progression** — reputation/wanted, wingman roles, insurance, freighter loans, achievements
- **Saves** — 3 slots + autosave on dock in `~/Documents/Starlane/`

## What’s new in 1.0.49

- **Ion storms.** The capacitor leaks instead of dumping. Weapons stay slower, and a crossing still leaves a charge to fire. Sitting in the core runs the energy down.

## What’s new in 1.0.48

- **Utility descriptions.** Afterburner, Repair Nanites, and Target Scanner now say what they actually do. Afterburner is always-on thrust and top speed. Repair Nanites raise shield regeneration. Target Scanner adds energy, and shots still use the gun’s own range.

## What’s new in 1.0.47

- **Weapon bays.** Open Primary or Secondary in the ship hangar. One bay is free. F buys another, up to four. B picks the bay, Enter fits a gun there, and every fitted gun fires at once. Q and 1–4 still change hardpoint 1.

## What’s new in 1.0.46

- **Utility bays.** Open Utility in the ship hangar. One bay is free. F buys another, up to four. B picks the bay, Enter fits a module there, and every fitted utility works at once.

## What’s new in 1.0.45

- **Mission board.** New jobs and active contracts stay in their own lists. The description sits underneath, so it no longer covers the jobs you already took.

## What’s new in 1.0.44

- **Customs can read a hidden hold.** Haul weapons, luxury goods, or electronics as contraband and a patrol may scan the ship. A bar shows the scan. Break range and it stops. If it finishes, those goods are seized and that smuggle job is void. A normal cargo run in the main hold is left alone.

## What’s new in 1.0.43

- **Jobs say how to finish them.** Select a contract and the Missions tab explains it. A cargo run means buy the goods on Trade, fly them to the named station, and press Enter. The station does not load the hold for you.

## What’s new in 1.0.42

- **Wrecks carry more than scrap.** Hostiles you destroy drop other cargo along with the usual credits and salvage. Once in a while the canister includes a hangar weapon or shield. Fit it in the hangar. A duplicate pays credits. A kill by station guns does not include that gear.

## What’s new in 1.0.41

- **One assault, one station.** Kills from the wave count only for the retainer at the station under attack.
- **Autopilot arrives.** H still flies you to NAV, then brakes into dock or jump range. Press F there. H again stops.

## What’s new in 1.0.40

- **Defense kills register.** Ships from the assault count toward the job, and destroying its capital fills the counter. Dock at that station and the contract pays. An empty system still does not.

## What’s new in 1.0.39

- **Defend the station has a fight.** If the job is still open, the capital and its escorts come back to that station. You finish it by destroying that capital, or hostiles inside the station guns, then docking. An empty sky does not pay.

## What’s new in 1.0.38

- **Autopilot stays on.** Press **H** to fly toward NAV. Press **H** again to stop. You do not have to hold the key.

## What’s new in 1.0.37

- **Radiation is a hazard, not a wall.** Shields drop while you cross a field, and the core still kills a ship that stays. You can fight, mine, or pass through.

## What’s new in 1.0.36

- **Focus one job.** Accept it, press **T** on the board, or **[ ]** in flight. NAV follows that job’s next gate, then the place you turn it in. The system map lists your jobs at the top.

## What’s new in 1.0.35

- **Militia Retainer copy matches the fight.** Kills count near the named station, or against the capital bound to that defense.

## What’s new in 1.0.34

- **Lane echoes stay in order.** Probe Nyx, then Umbra, then Drift. Finding Null Segment first does not award the Ancient Lane Core.

## What’s new in 1.0.33

- **Each escort keeps its own hauler.** A missing convoy from an older log stays on Relaunch / Clear after you accept another escort.
- **Cargo confirm stays current.** Enter confirms the discard list you were just shown. A changed list asks again.
- **Defense kills are near the station.** Credit matches the station’s defense range, as the briefing says.

## What’s new in 1.0.32

- **One tracked job** — **T** on the mission board. Nav follows its next gate after each jump, then the real drop-off.
- **Escorts survive a save.** A missing convoy from an older log can be relaunched (**Enter**) or cleared (**X**).
- **Defense pays for the fight** — the kill count, or the capital tied to that contract.
- **Careers remember their hangar fit.** A smaller hold shows the cargo overflow before you confirm.

## What’s new in 1.0.31

- **Full visual pass** — projectile glows, soft particles, explosion flash, thrust-reactive engines, richer modular ship art, colored stars, weather screen grade, dock chrome
- **Outfit vs Hangar** — clear split: Outfit amps/ammo/services/career · Hangar modules & guns · B-mode classic missiles ↔ hangar secondary (**5**)
- **Hull Role / Career** labeling — Mk kept; re-fit hangar parts after career swap

**1.0.30** — Spacecraft Builder hangar · modular player art · hangar guns in combat  
**1.0.29** — Compact NEWS ticker · docs refresh  
**1.0.28** — Faction Bomber / Enforcer / Frigate / Stalker  

Full history: [CHANGELOG.md](CHANGELOG.md).

## Outfit vs Hangar

| Where | What you buy |
|-------|----------------|
| **Outfit** | Mk amplifiers (gun / drive / shield / power / cargo), repair, wingman, **Hull Role / Career**, fine, missiles, insurance, loan, protection, mines, chaff, **Ship Hangar** entry |
| **Ship Hangar** (docked only) | Hull frame, wings, engines, **primary gun**, **secondary**, shields, utility, **livery** |

- **Space** fires the hangar primary. **Q / 1–4** cycle owned hangar guns (Pulse Laser free).
- **B** fires classic missiles **or** hangar secondary; press **5** to toggle.
- Career swap keeps Mk levels and **remembers each role’s hangar fit**. A smaller hold lists cargo that would be jettisoned and asks for a second Enter. If that list changes, it asks again.

## Ship Hangar

**Only while docked** (Outfit → Ship Hangar). Parts cost credits; owned parts re-equip free.

1. Dock → **Outfit** → **Ship Hangar**
2. **←/→** hardpoint · **↑/↓** browse · **Enter** buy/fit · **R** randomize · **Esc** finish
3. Your ship in space, ghost races, and the title screen use the hangar design

Standalone companion: `../spacecraft-builder` (same parts catalog & art).

## Freelane time trials

1. Approach either **end** of a freelane and press **F**
2. A **time trial** starts automatically toward the far terminus
3. Finish clean for a time; improve it to set a **PB** and record a **ghost**
4. Next run on the same lane/direction races that ghost

Early exit (**S**), pirate hijack, or ring dump **voids** the trial. Mid-lane entry is a normal freelane ride (no race).

## Build & run

```bash
cd starlane
chmod +x build-app.sh
./build-app.sh
open ~/Applications/Starlane.app
```

Or debug:

```bash
swift run
```

Requires **macOS 13+** and **Swift 5.9+**.

Launches in **full screen** by default; the mouse cursor is hidden while the game is focused in full screen (clicks still work).

**After code changes:** always run `./build-app.sh` (or `swift run`) so you are not on a stale `Starlane.app`.

## Controls (essentials)

| Action | Keys |
|--------|------|
| Fly | WASD / arrows |
| Fire primary | Space (hangar gun) |
| Switch hangar gun | **Q** · **1–4** (owned guns; free Pulse Laser only at start) |
| B-mode fire | **B** (classic missiles or hangar secondary) |
| Toggle B-mode | **5** |
| Mine / chaff | J / K |
| Target | T / Tab |
| Scan | Hold I |
| Dock / jump / freelane | F or E |
| Exit freelane | Hold S |
| Freelane boost | L (Ancient Lane Core) |
| Nav / autopilot | V · C · **H** toggles autopilot and brakes at NAV |
| Pin trade route | U |
| System / galaxy map | Z · G |
| Photo mode | Y / O |
| Pause / mute | P · M |
| Save / load | ⌘S / ⌘L |

Full control list: **Settings → Controls…** or **Help → Starlane Help**.

## Systems

**Frontier:** Solara, Vesper, Ironreach, Cinder, Azurel, Nyx, Helion, Drift, Kestrel, Umbra  

**Outer sector:** Voidreach (hidden wormhole from Nyx) — see [docs/VOIDREACH.md](docs/VOIDREACH.md)

**Pirate dens (red on map):** Bloodwake Den (Umbra), Raider’s Scar (Cinder), Mute Corsair (Nyx), Hullbreaker Yard (Drift)

## Project layout

| Path | Purpose |
|------|---------|
| `Sources/Starlane/` | Game source (Swift / AppKit) |
| `docs/HELP.md` | Player help (mirrored in-app) |
| `docs/VOIDREACH.md` | Outer sector notes |
| `CHANGELOG.md` | Version history |
| `AppInfo.plist` | Bundle version (`CFBundleShortVersionString`) |
| `build-app.sh` | Release build → `~/Applications/Starlane.app` |

## License / credit

Personal project — a Freelancer-inspired sandbox for macOS.
