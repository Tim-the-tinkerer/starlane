# Starlane

**Version 1.0.52**

A Freelancer-style space adventure for macOS. Fly a modular ship across stations, freelanes, and open systems. Trade, take contracts, fight, and chart what the lanes leave unmarked.

How to play is in [docs/HELP.md](docs/HELP.md) and in the app under **Help → Starlane Help**. Release history is in [CHANGELOG.md](CHANGELOG.md).

## How a run goes

Dock to trade, take work, and fit the ship. Systems are large. Freelanes are the fast path between rings, and jump gates connect systems. The galaxy map can pin a trade route. The system map shows the local stations, rings, and hazards.

Credits come from cargo, contracts, salvage, and the occasional rare part in a wreck canister. Reputation and wanted level decide who will dock you and who will fire. The pilot log keeps lifetime stats and achievements.

Saves are three slots plus an autosave when you dock, in `~/Documents/Starlane/`.

## The frontier

**Systems:** Solara, Vesper, Ironreach, Cinder, Azurel, Nyx, Helion, Drift, Kestrel, Umbra.

**Voidreach** is a hidden outer sector through a wormhole in Nyx. Notes are in [docs/VOIDREACH.md](docs/VOIDREACH.md).

**Pirate dens** are red on the map: Bloodwake Den (Umbra), Raider’s Scar (Cinder), Mute Corsair (Nyx), Hullbreaker Yard (Drift). Their turrets fire on law and on clean pilots. You can dock when you are dirty enough, when pirate reputation is at least 15, or when you have bought protection. Dens sell cheap weapons and offer dirty jobs.

Pirates, police, militia, and the Vael each fly their own hulls and guns. As the ship gains Mk amplifiers and extra hangar bays, those factions fit more guns, thicker shields, and their own utilities. Pirates lean on guns and speed, police on heavy guns and shields, militia between them, and the Vael the hottest fits. A stock ship still meets stock opponents. Freighters stay lightly armed. A hired wingman stays a step behind. Their missiles stay on the ship they locked, and a scout or tug keeps flying after a hit. A convoy hauler is not cleared for reaching a station. A smuggle offer fits in the hidden hold. At maximum wanted, lawful docks turn you away. Umbra, the dens, and black markets still trade.

## Stations

Dock with **F** or **E**. The tabs are Status, Trade, Warehouse (Freeport 7 only), Missions, Outfit, and Undock.

- **Status** shows the ship, both holds, insurance, and any loan. Repair and station investment are here.
- **Trade** buys and sells cargo. You load a cargo contract yourself.
- **Outfit** sells Mk amplifiers, repair, a wingman, Hull Role, missiles, mines, chaff, insurance, a freighter loan, protection, and the Ship Hangar.
- **Missions** keeps open jobs and active contracts in separate lists. The box under both explains the selected job and how to finish it.

## The ship

Outfit and the Ship Hangar change different things.

| Where | What you buy |
|-------|----------------|
| **Outfit** | Mk amplifiers for the gun, drive, shield, power plant, and cargo hold. Repair, wingman, Hull Role, missiles, mines, chaff, insurance, loan, protection. |
| **Ship Hangar** | Hull, wings, engines, primary guns, secondaries, shields, utility, and livery. Docked only, opened from Outfit. |

Mk levels stay when you change Hull Role. The roles are Hybrid, Freighter, and Interceptor. Each role remembers its own hangar fit. The first flight of a role uses that role’s starter fit. Moving onto a smaller hold lists the cargo that would be thrown out and waits for a second Enter before it discards anything.

### Hangar

Owned parts refit for free.

- **← / →** move between hardpoints. **↑ / ↓** browse the list. **Enter** buys or fits. **R** randomizes. **Esc** returns to the station.
- Primary, Secondary, and Utility each start with one bay. **F** buys the next bay, up to four, for 1,500 credits, then 3,500, then 7,000. **B** chooses which bay Enter fits.
- Every fitted bay works at the same time. One part occupies one bay.
- **Space** fires every fitted primary that can pay for its shot. Each gun keeps its own cooldown.
- **Q** and **1–4** change the gun on the first primary hardpoint. The Pulse Laser is free.
- **B** fires classic missiles, or every fitted secondary, depending on the mode. **5** switches mode. Classic missiles are one rack and draw ammo bought in Outfit.

The Afterburner is always-on thrust and a small top-speed bonus. Repair Nanites raise shield regeneration. The Target Scanner adds a little energy. A shot still travels as far as its own gun reaches.

The hangar design is the ship in flight, on the title screen, and in ghost races. The companion project `../spacecraft-builder` shares the parts catalog and the art.

## Work

Accepting a job focuses it. **T** on the mission board focuses the job you have selected. In flight, **[** and **]** cycle the focused job. NAV then aims at the next jump gate on the route, and at the drop-off after you arrive. **V** and **N** cycle beacons and set NAV aside until **[** or **]** returns to the job. **T** and **Tab** in flight still cycle combat targets.

The selected job’s steps stay on the Missions tab. The focused job repeats them on the HUD.

- A cargo run is buy the goods, fly them to the named station, and press Enter.
- A timed cargo run fails when the goods spoil.
- A smuggle job uses the hidden hold. Weapons, luxury goods, and electronics stowed there are contraband. A nearby patrol may start a scan. The HUD shows it filling. Leaving range drains the scan. Docking or jumping cancels it. A finished scan seizes that contraband and voids the matching smuggle job. Customs reads the hidden hold.
- A bounty pays for a target you scanned first.
- An escort keeps its own hauler across a save. When an older log still has the job and the hauler is gone, the Missions tab can relaunch it with Enter or clear it with X. That pays nothing and adds no penalty.
- A station defense is a fight at the named station. Destroy the capital bound to that job, or enough hostiles from that assault, including hostiles inside the station guns. Then dock there and the contract pays. Kills from one station’s wave stay with that station. A quiet system leaves the job open.

## Lanes, weather, and charting

Press **F** at either end of a freelane to race a time trial to the far ring. A clean finish records the time. A faster run replaces your personal best and leaves a gold ghost for the next attempt. An early exit or a pirate hijack voids the trial. Joining a lane in the middle is an ordinary freelane ride. Hold **S** to drop off.

Hazards are drawn on the system map and named on the HUD.

- A nebula muddies sensors.
- Radiation eats shields, then hull. A crossing is possible. The core of a belt is a place to leave.
- An ion storm leaks energy and slows the guns. A crossing still leaves a charge to fire. The core runs the capacitor down if you stay.
- Dust cuts thrust and top speed. A cryo field cuts the turn rate. Grav sheer pulls the ship off its heading. An EM blackout takes the scanners offline.

Lane echoes follow a set order: Nyx, then Umbra, then Drift. Completing that sequence grants the Ancient Lane Core. **L** spends the core on a freelane boost.

Ships you destroy drop credits, scrap, and often other cargo. A rare canister carries a hangar weapon or shield. Fit a new part at a station. A part you already own pays credits. That gear comes from your own kill.

## Build and run

Starlane needs macOS 13 or later and Swift 5.9 or later. It opens full screen. The cursor hides while the game is focused, and clicks still register.

```bash
cd starlane
chmod +x build-app.sh
./build-app.sh
open ~/Applications/Starlane.app
```

`./build-app.sh` builds the release binary, assembles `Starlane.app`, ad-hoc signs it, and installs `~/Applications/Starlane.app`. Run it after source changes so the installed app matches the tree.

A debug run:

```bash
swift run
```

`Starlane --self-test` runs the contract and world checks, then exits.

## Controls

| Action | Keys |
|--------|------|
| Fly | W A S D, or the arrows |
| Fire primaries | Space |
| First primary hardpoint | Q, or 1–4 |
| Secondary fire | B |
| Classic missiles or hangar secondaries | 5 |
| Mine / chaff | J / K |
| Target | T or Tab |
| Scan | Hold I |
| Dock, jump, or enter a freelane | F or E |
| Leave a freelane | Hold S |
| Freelane boost | L |
| Focus a job | [ ] in flight, T on the mission board |
| Cycle beacons / clear NAV | V or N / C |
| Autopilot | H toggles. It flies toward NAV and brakes into range. H again stops |
| Pin a trade route | U |
| System map / galaxy map | Z / G |
| Photo mode | Y or O |
| Pause / mute | P / M |
| Save / load | ⌘S / ⌘L |

The full list is under **Settings → Controls…** and **Help → Starlane Help**.

## Project

| Path | Purpose |
|------|---------|
| `Sources/Starlane/` | Game source (Swift, AppKit) |
| `docs/HELP.md` | Player help, copied into the app by `build-app.sh` |
| `docs/VOIDREACH.md` | Outer sector |
| `CHANGELOG.md` | Release history |
| `AppInfo.plist` | Bundle version |
| `build-app.sh` | Release build and install |

Personal project. A Freelancer-inspired sandbox for macOS.
