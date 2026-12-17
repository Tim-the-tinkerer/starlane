# Starlane Help

**Version 1.0.52**

A Freelancer-style space adventure — trade, fight, dock, and freelane across the frontier.

## Controls

| Action | Keys |
|--------|------|
| Turn | A/D or ←/→ |
| Thrust / Brake | W/S or ↑/↓ |
| Fire primary | Space — every fitted hangar primary (each pays its own energy) |
| Switch gun | **Q** cycles hardpoint 1 among owned guns · **1–4** quick-select that hardpoint |
| B-mode fire | **B** — classic missiles **or** every fitted hangar secondary |
| Toggle B-mode | **5** — switch Classic missiles ↔ Hangar secondary |
| Target | T or Tab |
| Scan / identify | Hold **I** (in range) — cargo, faction, wanted |
| Drop mine | **J** (Outfit mine stock) |
| Countermeasures | **K** (break missile locks) |
| Freelane boost | **L** (Ancient Lane Core) |
| Focus a job | **[ ]** in flight · **T** on the mission board. NAV follows that job’s next gate, then the drop-off |
| Nav waypoint | V or N (leaves the job until **[ ]**) |
| Clear nav | C |
| Autopilot | **H** toggles flight toward NAV and brakes into dock or jump range. **H** again stops. Drops on hostiles, manual helm, or a freelane |
| System map | Z or X (click destination; Enter to travel) |
| Galaxy map | G |
| Photo / free camera | Y or O (WASD · −/+ speed · Esc exit) |
| Dock / Jump | F or E (near station or gate) |
| Trade lane | F near freelane ring (manual only) |
| Exit trade lane | Hold S (or F while cruising) |
| Pin trade route | **U** (Galaxy map sell station, or clear in flight) |
| Survey / anomaly | **R** or **F** near target |
| Mine asteroid / salvage | R (or F near rock / wreck) |
| Pause | P or Escape |
| Mute | M |
| Save / Load | ⌘S / ⌘L (3 slots + autosave) |
| New game | ⌘N |

**Fullscreen:** the mouse cursor is hidden while Starlane is focused in full screen (clicks still work).

## Stations

When docked, use **1–6** or **←/→** to switch tabs (Warehouse only at Freeport 7):

1. **Status** — ship, cargo, hidden hold, insurance/loan; repair / invest (Enter when hull full)
2. **Trade** — buy (Enter) / sell (F); −/+ quantity
3. **Warehouse** — Freeport 7 only — deposit (Enter) / withdraw (F)
4. **Missions** — accept and turn in. Accepting a job focuses it. **T** focuses the selected job. In flight, **[ ]** cycles the focused job and NAV follows its next gate, then the drop-off. **X** clears an escort whose hauler was missing from an old save. **Enter** relaunches that hauler. A new escort does not hide or finish the older one.
5. **Outfit** — Mk amplifiers, wingman, **Hull Role / Career**, missiles, mines, chaff, insurance, loan, protection, **Ship Hangar** (livery is hangar-only)
6. **Undock**

## How systems fit together

| System | What it does |
|--------|----------------|
| **Ship Hangar** (docked Outfit) | Buy & fit **guns**, frame parts, livery — **this is your combat primary** |
| **Hull Role / Career** (Outfit) | Hybrid / Freighter / Interceptor — big cargo & combat role; **Mk kept**; each role remembers its hangar fit. A smaller hold shows cargo overflow and needs a second Enter. A changed discard list asks again |
| **Gun Amplifiers Mk** (Outfit) | Scales hangar primary damage (not a separate gun type) |
| **Drive / Shield / Power Amplifiers Mk** | Stack on hangar Engines / Shields / Utility energy |
| **Cargo Hold Mk** | Hold size only (no hangar cargo slot) |
| **Hangar hull/wings/engine/shield** | Soft **frame bonuses** on top of Mk stats (not the same as career) |
| **Missiles (Outfit)** | Ammo for **B** in classic mode (and seeker pods if racks have stock) |
| **B-mode (key 5)** | **Classic missiles** **or** **hangar secondary** |
| **Mines / Chaff (Outfit)** | **J** / **K** stock (hangar Proximity Mines secondary can also deploy on B) |

## Ship Hangar (docked only)

Open **Outfit → Ship Hangar**. Parts cost credits; **owned** parts refit free.

| Control | Action |
|---------|--------|
| ← / → | Hardpoint (Hull · Wings · Engines · Primary · Secondary · Shields · Utility · Livery) |
| ↑ / ↓ | Browse |
| Enter | Buy / fit |
| **F** on Primary, Secondary, or Utility | Buy the next bay (1 free, up to 4) |
| **B** on Primary, Secondary, or Utility | Choose which bay Enter fits |
| R | Randomize (pays for unowned) |
| Esc | Finish → station |

Every fitted bay works at the same time. The first bay is free. The next costs 1,500 cr, then 3,500, then 7,000. The same part cannot sit in two bays. Afterburner is always-on thrust and top speed. Repair Nanites raise shield regeneration. Target Scanner adds energy, and shots still use the gun’s own range. Space fires every primary that can pay its shot. In hangar B-mode, B fires every secondary the same way. Q and 1–4 still change the gun on hardpoint 1. Classic missiles stay their own B mode.

### Primary guns (Space / Q / 1–4)

| Gun | Cost | Role |
|-----|------|------|
| **Pulse Laser** | free | Default |
| **Mass Driver** | 1,800 cr | Hard slugs |
| **Plasma Repeater** | 2,600 cr | Plasma orbs |
| **Rail Lance** | 4,200 cr | Heavy long shot |
| **Focus Beam** | 5,500 cr | Rapid energy pulses |

### B-key modes (**5** toggles)

| Mode | Behavior |
|------|----------|
| **Classic missiles** | Rack ammo + lock (**T**). Buy reloads in Outfit. |
| **Hangar secondary** | Every fitted secondary (seekers / scatter / torpedo / mines). Buy bays and fit them in the hangar. |

HUD shows `B:MSL n/10` or `B:Seeker Pods` (etc.). If hangar mode has nothing fitted, press **5** to return to classic missiles.

### Faction ships you'll meet

| Faction | Hulls | Guns |
|---------|-------|------|
| **Pirates** | Raider, Gunship, **Bomber** | Red lasers / plasma; bombers rack missiles |
| **Police** | Patrol, Interceptor, **Enforcer** | Blue lasers / pulse; enforcers rail |
| **Militia** | Cutter, **Frigate** | Green bolts / rail frigate |
| **Vael** | Skimmer, Stalker, Warden | Teal plasma / pulse stalkers |

Those hulls keep that gun feel. As your Mk amplifiers and hangar bays go up, the same factions add guns, shields, and utilities. Pirates favor extra guns and speed. Police favor heavier guns and thicker shields. Militia sits between them. Vael run the hottest kits. Freighters stay lightly armed. A hired wingman stays a step behind the hostiles. Their missiles follow the hostile they locked, and a scout or tug keeps its engines after a hit. Pirate dens do not fire on the escort. A scan that finds extra guns lists them on the target panel.

## Contracts & scan

- **Job steps** — select a contract on the Missions tab. Available jobs and active contracts each have their own list. The HOW box under both says what the selected job is and how to finish it. The focused job repeats those steps on the HUD.
- **Cargo run** — buy the goods yourself on Trade. Accepting does not load them. Dock at the named station with them in the hold and press Enter. The counter is cargo aboard, not kills.
- **⏱ Live cargo** — food/medical timed runs; late = spoil + fail
- **🔒 Smuggle** — weapons, luxury goods, or electronics in the **hidden hold**. The offer fits that hold. A nearby patrol may scan. The warning says customs scan. Break range and the scan stops. A finished scan seizes those goods and voids that job. A legal cargo run in the main hold is not a customs target.
- **Bounties** — hold **I** first; unscanned kills do not pay
- **Freelane raids** — dirty docks / dens; hit freighters on lanes; law responds
- **Survey probes** — plant beacon at planet/wreck/anomaly (R), dock to report
- **Insurance** — Outfitter; death respawns at last dock (fee, cargo lost). Not on Ironman
- **Loan** — finance a freighter; 400 cr per dock or face repo
- **Station defense** — the assault stays at the named station until you destroy its capital, or enough hostiles from that assault (or inside the station guns). Kills from one station's wave do not advance a retainer at another station. The counter fills when the capital goes down. Dock that station and the job pays. A stolen kill or an empty sky does not pay

## Space weather

Colored regions in open space (also on the system map). HUD strip shows active effects; a light screen grade/vignette tints hazards without hiding ships.

| Zone | Effect |
|------|--------|
| **Nebula** | Sensors degraded |
| **Radiation** | Continuous shield/hull damage — transit quickly |
| **Ion storm** | Energy leaks and weapons fire slower. You can still shoot. Do not park in the core |
| **Dust cloud** | Thrust & top speed reduced |
| **Cryo field** | Turn rate reduced |
| **Grav sheer** | Pulls your vector off course |
| **EM blackout** | Scanners offline |

Freelanes still work inside weather. A radiation field drains shields, then hull: you can cross one, and you should not sit in the core. An ion storm leaks energy and slows the guns. A crossing still leaves a charge to fire. The core runs the capacitor down if you stay. Prefer lanes or a detour around red belts.

## Exploration & mystery

- **Anomalies** — jump pockets, silent fields, lane echoes (Nyx / Umbra / Drift / Cinder…)
- **Lane mystery** — probe echoes in order: Nyx → Umbra → Drift → **Ancient Lane Core** (bypass offline freelane rings; **L** boost). A later echo does not skip the earlier ones.
- **Combat salvage** — hostiles you destroy drop credits, scrap, and often other cargo. A rare canister carries a hangar weapon or shield. Fit it while docked. A part you already own pays credits. Station guns do not include that gear.
- **Wrecks & blueprints** — salvage scrap and ship mods
- **Voidreach** — outer sector via hidden wormhole in Nyx (see [VOIDREACH.md](VOIDREACH.md))

## Wingmen & hull roles

- Outfit **−/+** on wingman row: **Gunner**, **Scout**, **Freighter Tug** (painted like you)
- **Hull Role / Career** (Outfit): Hybrid · Freighter · Interceptor — mines/chaff racks and missile punch scale by career
- Hangar **Hull** is a modular frame (look + soft stats), not the same as career

## Faction notes

- **Kestrel / Militia** — wingman discounts, defense retainers when rep is high
- **Umbra** — black market stock when dirty; pirate protection for a fee
- **Pirate dens** — red enemy bases on the map
  - **Bloodwake Den** (Umbra), **Raider’s Scar** (Cinder), **Mute Corsair** (Nyx), **Hullbreaker Yard** (Drift)
  - Turrets fire on law and on clean pilots
  - Dock if dirty, pirate rep ≥ 15, or under protection
  - Cheap weapons, den missions (raids, bleed the badge)
- **Max wanted** — law docks refuse; use Umbra / dens / black markets

## HUD

- **Top center** — campaign / missions, weather, race timer, compass (stacked, no overlap)
- **Bottom** — compact centered **NEWS** / **RADIO** tickers (not full-width); control hints
- **Flash toasts** — lower band so they don’t cover the story strip
- **Combat FX** — glowing bolts, soft particles, thrust-linked engine plumes (visual only)

## Gameplay loop

1. Buy low, sell high (pin routes with **U** on the galaxy map).
2. **Use freelanes** — systems are large; free flight is slow. **F** at a ring.
   - **Time trials:** enter a freelane at either **end** for an automatic race to the other end. Beat your PB; race a gold **ghost** of your best run. Early exit / hijack voids the trial.
3. Mine ore, scan and fight, take contracts.
4. Chart systems, planets, wrecks, and anomalies.
5. Watch NEWS for markets, raids, and discoveries.
6. Outfit Mk amps + hangar guns for riskier routes (Cinder, Umbra, dens, Voidreach).

## Systems

**Frontier (10):** Solara · Vesper · Ironreach · Cinder · Azurel · Nyx · Helion · Drift · Kestrel · Umbra  

**Outer:** Voidreach (wormhole from Nyx)

## Saves

- **3 manual slots** + **autosave on every dock**
- Folder: `~/Documents/Starlane/`
- Older saves load with safe defaults for new fields (mines, investments, hangar loadout, secondary mode, etc.)

## Story (light campaign)

1. Freelane License — ride a freelane, dock Freeport 7  
2. First Bounty — kill 2 pirates, dock any station  
3. Shadow Markets — jump to Umbra and dock  
4. Lane War — destroy a capital (or finish station defense)  

**Ironman** — death wipes ironman saves; finish story for Ironman Ace.
