import Foundation

/// One freelane echo. The core is reconstructed only after these are probed in order.
struct LaneEcho: Equatable {
    var step: Int
    var system: String
    var site: String
}

/// Where a tracked contract wants the pilot to go.
struct JobDestination: Equatable {
    var system: String
    var station: String?
    /// Planet, wreck, or anomaly name in `system`.
    var site: String?
    /// In the destination system, do not aim at a station (freelane raid).
    var holdInSystem: Bool
}

/// Saved escort hauler. Older logs omit this and can relaunch or clear the job.
struct EscortConvoyState: Codable, Equatable {
    var missionID: UUID
    var haulerName: String
    var hull: Float
    var maxHull: Float
    var shield: Float
    var maxShield: Float
    var hullType: String
    var speed: Float
    var radius: Float
}

/// Routing, defense payout, cargo overflow, and career-fit rules shared by play and `--self-test`.
enum ContractRules {
    static func destination(for kind: MissionKind) -> JobDestination? {
        switch kind {
        case .delivery(_, _, let station, let system):
            return JobDestination(system: system, station: station, site: nil, holdInSystem: false)
        case .escort(let station, let system, _):
            return JobDestination(system: system, station: station, site: nil, holdInSystem: false)
        case .stationDefense(let station, let system, _):
            return JobDestination(system: system, station: station, site: nil, holdInSystem: false)
        case .explore(let system):
            return JobDestination(system: system, station: nil, site: nil, holdInSystem: false)
        case .survey(let name, let system, _):
            return JobDestination(system: system, station: nil, site: name, holdInSystem: false)
        case .freelaneRaid(_, let system, _):
            return JobDestination(system: system, station: nil, site: nil, holdInSystem: true)
        case .bounty, .patrol:
            return nil
        }
    }

    /// A smuggle offer has to fit in an empty hidden hold. Seven weapons is 14 mass and cannot.
    static func clampedSmuggleUnits(
        rolled: Int, unitMass: Float, capacity: Float = 12, low: Int = 3, high: Int = 7
    ) -> Int {
        let fit = max(1, Int(capacity / max(unitMass, 0.01)))
        let hi = max(1, min(high, fit))
        let lo = min(max(1, low), hi)
        return min(max(rolled, lo), hi)
    }

    /// First gate on a shortest path. Ignores which gate is physically closest.
    static func nextGate(toward dest: String, from start: String, in systems: [String: StarSystem]) -> JumpGate? {
        if dest == start { return nil }
        guard systems[dest] != nil, let origin = systems[start] else { return nil }
        var queue = [start]
        var seen: Set<String> = [start]
        var via: [String: (system: String, gate: UUID)] = [:]
        var index = 0
        while index < queue.count {
            let name = queue[index]
            index += 1
            for gate in systems[name]?.gates ?? [] {
                let next = gate.destinationSystem
                if seen.contains(next) { continue }
                seen.insert(next)
                via[next] = (name, gate.id)
                if next == dest {
                    var cursor = dest
                    guard var step = via[cursor] else { return nil }
                    while step.system != start {
                        cursor = step.system
                        guard let back = via[cursor] else { return nil }
                        step = back
                    }
                    return origin.gates.first { $0.id == step.gate }
                }
                queue.append(next)
            }
        }
        return nil
    }

    /// Kill count, or the capital that was bound to this defense. A quiet system is not success.
    static func defenseReady(progress: Int, target: Int, boundCapitalDefeated: Bool) -> Bool {
        progress >= target || boundCapitalDefeated
    }

    /// A hostile counts only inside the named station's defense ring. The ring edge does not count.
    static func defenseKillCounts(distance: Float, range: Float) -> Bool {
        range > 0 && distance < range
    }

    /// The assault's own ships count wherever they fall. A stray kill still has to be inside the ring.
    static func defenseKillCredits(inRing: Bool, isContractTarget: Bool) -> Bool {
        inRing || isContractTarget
    }

    /// Wave credit belongs to the station that wave is attacking, not every retainer in the system.
    static func defenseWaveCredits(shipInWave: Bool, waveStation: String?, missionStation: String) -> Bool {
        shipInWave && waveStation == missionStation
    }

    enum AutopilotDrive: Equatable {
        case thrust
        case creep
        case coast
        case brake
    }

    /// How H flies the last stretch. Brake into the dock or jump bubble instead of sailing through it.
    static func autopilotDrive(
        distance: Float,
        speedAlongAim: Float,
        headingError: Float,
        interactionRange: Float,
        brakeAccel: Float,
        speed: Float
    ) -> AutopilotDrive {
        let range = max(1, interactionRange)
        let settle = min(40, max(18, range * 0.22))
        let aligned = abs(headingError) < 0.5
        if distance <= range {
            if speed > settle * 1.4 || speedAlongAim > settle { return .brake }
            if speedAlongAim < -25 { return .thrust }
            return .coast
        }
        let accel = max(1, brakeAccel)
        if speedAlongAim > settle {
            let stopDist = (speedAlongAim * speedAlongAim - settle * settle) / (2 * accel)
            if distance < range + stopDist + 60 {
                return aligned ? .brake : .coast
            }
        }
        if distance < range * 2.5, speedAlongAim < settle + 30 {
            return aligned ? .creep : .coast
        }
        return .thrust
    }

    /// Destroying the bound capital fills the counter. The job no longer sits at 0/4 after the fight.
    static func defenseProgressAfterCapital(progress: Int, target: Int) -> Int {
        max(progress, target)
    }

    /// The named capital is gone and the job is still open. Spawn the fight again. Do not pay for the gap.
    static func defenseNeedsWave(progress: Int, target: Int, boundCapitalDefeated: Bool, boundCapitalAlive: Bool) -> Bool {
        !defenseReady(progress: progress, target: target, boundCapitalDefeated: boundCapitalDefeated)
            && !boundCapitalAlive
    }

    /// Just outside the turret ring, so the station guns do not erase the objective.
    static func defenseWaveDistance(defenseRange: Float) -> Float {
        max(0, defenseRange) + 240
    }

    /// Guns leave the contracted wave alone while the pilot is there to fight it.
    static func stationHoldsFireForDefenseWave(playerDistance: Float, defenseRange: Float) -> Bool {
        playerDistance < defenseRange + 900
    }

    /// "or destroy Void Tyrant." A retainer that only says "the capital" has no name yet.
    static func defenseCapitalName(in description: String) -> String? {
        let marker = "or destroy "
        guard let start = description.range(of: marker) else { return nil }
        let rest = description[start.upperBound...]
        guard let dot = rest.firstIndex(of: ".") else { return nil }
        let name = rest[..<dot].trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, !name.lowercased().hasPrefix("the capital") else { return nil }
        return name
    }

    /// A missing convoy still needs recovery when some other contract's hauler is the one in space.
    static func escortNeedsRecovery(missionID: UUID, liveMissionID: UUID?, haulerAlive: Bool) -> Bool {
        guard haulerAlive, let liveMissionID else { return true }
        return liveMissionID != missionID
    }

    /// Turn-in, payout, and despawn may touch only the hauler bound to this contract.
    static func escortHaulerOwns(missionID: UUID, liveMissionID: UUID?, haulerAlive: Bool) -> Bool {
        haulerAlive && liveMissionID == missionID
    }

    /// Nyx, then Umbra, then Drift. Probing a later echo does not skip.
    static let laneEchoes: [LaneEcho] = [
        LaneEcho(step: 1, system: "Nyx", site: "Lane Echo Alpha"),
        LaneEcho(step: 2, system: "Umbra", site: "Quiet Fracture"),
        LaneEcho(step: 3, system: "Drift", site: "Null Segment"),
    ]

    /// The echo that must be probed next. Nil once all three are logged.
    static func nextLaneEcho(after stage: Int) -> LaneEcho? {
        laneEchoes.first { $0.step == stage + 1 }
    }

    /// Which active job `[` / `]` lands on. An empty log has nothing to focus.
    static func nextFocusIndex(current: Int?, count: Int, delta: Int) -> Int? {
        guard count > 0 else { return nil }
        guard let current, current >= 0, current < count else {
            return delta >= 0 ? 0 : count - 1
        }
        let raw = current + delta
        return (raw % count + count) % count
    }

    /// New stage when this probe is the next echo. A later site leaves the stage unchanged.
    static func laneMysteryAdvance(stage: Int, step: Int) -> Int? {
        guard let next = nextLaneEcho(after: stage), step == next.step else { return nil }
        return next.step
    }

    /// Ask again when the role or the discard list is not the one last shown. An empty list needs no ask.
    static func cargoConfirmNeeded(
        pendingClass: String?,
        pendingDrop: [Commodity: Int],
        choice: String,
        drop: [Commodity: Int]
    ) -> Bool {
        guard !drop.isEmpty else { return false }
        return pendingClass != choice || pendingDrop != drop
    }

    /// Units that would not fit. Stable order: later commodity names leave first.
    static func jettison(cargo: [Commodity: Int], capacity: Float) -> [Commodity: Int] {
        var remaining = cargo
        var mass: Float = 0
        for (commodity, count) in cargo {
            mass += Float(count) * commodity.unitMass
        }
        guard mass > capacity + 0.01 else { return [:] }
        var dropped: [Commodity: Int] = [:]
        let order = Commodity.allCases.sorted { $0.rawValue > $1.rawValue }
        while mass > capacity + 0.01 {
            guard let commodity = order.first(where: { (remaining[$0] ?? 0) > 0 }) else { break }
            remaining[commodity, default: 0] -= 1
            if remaining[commodity] == 0 { remaining.removeValue(forKey: commodity) }
            dropped[commodity, default: 0] += 1
            mass -= commodity.unitMass
        }
        return dropped
    }

    /// Saved hangar slots the pilot still owns. Missing memory uses the career preset.
    static func fit(
        saved: [String: String]?,
        preset: [String: String],
        owned: Set<String>,
        free: Set<String>
    ) -> [String: String] {
        guard let saved, !saved.isEmpty else { return preset }
        var result = preset
        let allowed = owned.union(free)
        for (slot, id) in saved where allowed.contains(id) {
            result[slot] = id
        }
        return result
    }

    static func cargoList(_ amounts: [Commodity: Int]) -> String {
        Commodity.allCases.compactMap { commodity in
            guard let count = amounts[commodity], count > 0 else { return nil }
            return "\(count) \(commodity.rawValue)"
        }.joined(separator: ", ")
    }

    /// Cargo and a hangar part left by a credited hostile kill, on top of credits and scrap.
    struct CombatSalvage: Equatable {
        var commodity: Commodity?
        var units: Int
        var partID: String?
        var duplicateCredits: Int

        static let none = CombatSalvage(commodity: nil, units: 0, partID: nil, duplicateCredits: 0)
    }

    /// Weapons and shields a wreck can leave. Weights sum to 100. Starter laser and starter shields stay out.
    static let combatPartWeights: [(id: String, weight: Int)] = [
        ("wpn_cannon", 24),
        ("wpn_plasma", 16),
        ("shd_heavy", 18),
        ("sec_missiles", 12),
        ("sec_mines", 8),
        ("wpn_rail", 8),
        ("shd_phase", 7),
        ("wpn_beam", 4),
        ("sec_torpedo", 3),
    ]

    /// Extra hold cargo, and rarely a hangar weapon or shield the pilot does not already own.
    /// A copy of a part they own pays a fraction of its install price instead.
    /// `roll` is any integer. Cargo uses `roll % 100`. The part uses `(roll / 100) % 1000`.
    /// `pick` chooses the commodity, the stack, and which part.
    static func combatSalvage(
        dropCredits: Int,
        dropScrap: Int,
        creditKill: Bool,
        isHostile: Bool,
        isWingman: Bool,
        isCapital: Bool,
        isAlien: Bool,
        roll: Int,
        pick: Int,
        ownedPartIDs: Set<String>
    ) -> CombatSalvage {
        guard creditKill, isHostile, !isWingman else { return .none }
        guard dropCredits > 0 || dropScrap > 0 else { return .none }

        let rollSpan = 100_000
        let r = ((roll % rollSpan) + rollSpan) % rollSpan
        let cargoGate = r % 100
        let partGate = (r / 100) % 1000
        let pickSpan = 100_000
        let p = ((pick % pickSpan) + pickSpan) % pickSpan

        let cargoChance = isCapital ? 90 : (isAlien ? 82 : 72)
        var commodity: Commodity?
        var units = 0
        if cargoGate < cargoChance {
            let band = p % 100
            if isAlien {
                switch band {
                case 0..<30: commodity = .ore
                case 30..<60: commodity = .electronics
                case 60..<85: commodity = .medical
                default: commodity = .luxury
                }
            } else {
                switch band {
                case 0..<16: commodity = .food
                case 16..<32: commodity = .ore
                case 32..<48: commodity = .fuelCells
                case 48..<66: commodity = .electronics
                case 66..<82: commodity = .weapons
                case 82..<93: commodity = .medical
                default: commodity = .luxury
                }
            }
            let unitRoll = (p / 100) % 10
            if isCapital {
                units = 4 + (unitRoll % 4)
            } else if dropScrap >= 5 {
                units = 2 + (unitRoll % 3)
            } else {
                units = 1 + (unitRoll % 2)
            }
        }

        let partChance = isCapital ? 80 : (isAlien ? 40 : 18)
        var partID: String?
        var duplicateCredits = 0
        if partGate < partChance {
            let total = max(1, combatPartWeights.reduce(0) { $0 + $1.weight })
            var cursor = (p / 1_000) % total
            var chosen = combatPartWeights[0].id
            for entry in combatPartWeights {
                if cursor < entry.weight {
                    chosen = entry.id
                    break
                }
                cursor -= entry.weight
            }
            if ownedPartIDs.contains(chosen) {
                if let part = PartsCatalog.part(id: chosen) {
                    duplicateCredits = max(80, PartsCatalog.installCost(for: part) / 10)
                } else {
                    duplicateCredits = 80
                }
            } else {
                partID = chosen
            }
        }

        return CombatSalvage(
            commodity: commodity,
            units: units,
            partID: partID,
            duplicateCredits: duplicateCredits
        )
    }

    struct JobGuide: Equatable {
        /// What this contract is.
        var what: String
        /// What the pilot does next.
        var steps: String
    }

    /// True when a haul can be handed over at this dock.
    static func deliveryReady(
        have: Int,
        amount: Int,
        hereStation: String?,
        hereSystem: String?,
        destStation: String,
        destSystem: String
    ) -> Bool {
        guard amount > 0, let hereStation, let hereSystem else { return false }
        return have >= amount && hereStation == destStation && hereSystem == destSystem
    }

    /// Board and HUD copy. Saved briefings stay as offered. This is derived from the contract.
    static func jobGuide(
        kind: MissionKind,
        smuggle: Bool,
        timed: Bool,
        requiresScan: Bool,
        progress: Int,
        target: Int,
        cargoHave: Int,
        ready: Bool,
        needsRecovery: Bool,
        hereStation: String?,
        hereSystem: String?
    ) -> JobGuide {
        switch kind {
        case .delivery(let commodity, let amount, let destStation, let destSystem):
            let goods = commodity.rawValue
            let atDest = hereStation == destStation && hereSystem == destSystem
            let stocked = cargoHave >= amount
            if smuggle {
                let what = "Smuggle run. Accepting puts the goods in the hidden hold."
                let steps = stocked && atDest
                    ? "The hidden hold has the \(amount) \(goods). Press Enter to hand them over."
                    : "Keep \(amount) \(goods) in the hidden hold. A patrol may scan. Break range. Dock at \(destStation) in \(destSystem) and press Enter."
                return JobGuide(what: what, steps: steps)
            }
            if timed {
                let steps = stocked && atDest
                    ? "Press Enter before the clock ends. This station takes the \(goods) and pays the job."
                    : "Buy \(amount) \(goods) on Trade. Dock at \(destStation) in \(destSystem) and press Enter before the clock ends."
                return JobGuide(
                    what: "Timed haul. You buy the goods. A late delivery spoils and the job fails.",
                    steps: steps
                )
            }
            if stocked && atDest {
                return JobGuide(
                    what: "Haul. The \(amount) \(goods) are in your hold.",
                    steps: "Press Enter. This station takes the \(goods) and pays the job."
                )
            }
            if atDest {
                let what = "Haul. Nothing was loaded when you accepted."
                let steps = cargoHave > 0
                    ? "Hold has \(cargoHave) of \(amount) \(goods). Buy the rest on Trade, then press Enter."
                    : "Buy \(amount) \(goods) on Trade, then press Enter. Selling them first leaves the job unpaid."
                return JobGuide(what: what, steps: steps)
            }
            return JobGuide(
                what: "Haul. You buy the cargo. It is not loaded for you.",
                steps: "Buy \(amount) \(goods) on Trade. Dock at \(destStation) in \(destSystem) with them in the hold, then press Enter."
            )
        case .bounty(let faction, _):
            let who = faction == .police ? "police or militia" : factionName(faction)
            if ready {
                return JobGuide(
                    what: "Bounty. The count is full.",
                    steps: "Press Enter at this dock to be paid."
                )
            }
            if requiresScan {
                return JobGuide(
                    what: "Bounty. Only a ship you scanned counts.",
                    steps: "Hold I on a \(who) ship, then destroy it. \(progress)/\(target). Dock and press Enter when the count is full."
                )
            }
            return JobGuide(
                what: "Bounty. These kills count with no scan.",
                steps: "Destroy \(target) \(who) ships. \(progress)/\(target) so far. Dock and press Enter when the count is full."
            )
        case .patrol:
            if ready {
                return JobGuide(what: "Patrol. The count is full.", steps: "Press Enter at this dock to be paid.")
            }
            return JobGuide(
                what: "Patrol. Any hostile you destroy counts.",
                steps: "Destroy \(target) hostiles. \(progress)/\(target) so far. Dock and press Enter when the count is full."
            )
        case .explore(let system):
            if hereSystem == system {
                return JobGuide(
                    what: "Scout job. You are in \(system).",
                    steps: "Dock at any station here and press Enter to file the report."
                )
            }
            return JobGuide(
                what: "Scout job. Reach the system and file a report.",
                steps: "Jump to \(system), dock at any station, then press Enter on this job."
            )
        case .stationDefense(let stationName, let system, _):
            if ready {
                return JobGuide(
                    what: "Station defense. The fight is finished.",
                    steps: "Dock at \(stationName) in \(system). The job pays on arrival. Enter collects it too."
                )
            }
            return JobGuide(
                what: "Station defense. An empty sky pays nothing.",
                steps: "At \(stationName), count its assault, hostiles inside its guns, or its capital. \(progress)/\(target). Dock there to be paid."
            )
        case .escort(let destStation, let destSystem, let haulerName):
            if needsRecovery {
                return JobGuide(
                    what: "Escort. \(haulerName) is not in space.",
                    steps: "Press Enter to launch \(haulerName) again. Press X to clear the job. No pay."
                )
            }
            if ready {
                return JobGuide(
                    what: "Escort. \(haulerName) made the trip.",
                    steps: "Press Enter at \(destStation) to be paid."
                )
            }
            return JobGuide(
                what: "Escort. \(haulerName) must survive the trip.",
                steps: "Fly \(haulerName) to \(destStation) in \(destSystem). Dock there with the hauler."
            )
        case .freelaneRaid(let laneName, let system, _):
            if ready {
                return JobGuide(what: "Freelane raid. The tally is full.", steps: "Dock and press Enter to be paid.")
            }
            return JobGuide(
                what: "Freelane raid on \(laneName). You hit cargo ships. Law answers.",
                steps: "In \(system), destroy \(target) freighters on a freelane. \(progress)/\(target). Dock and press Enter when full."
            )
        case .survey(let targetName, let system, let surveyKind):
            if progress >= target {
                return JobGuide(
                    what: "Survey. The beacon is planted.",
                    steps: "Dock and press Enter to file the report."
                )
            }
            return JobGuide(
                what: "Survey. Plant a beacon, then file the report.",
                steps: "Press R at the \(surveyKind.label) \(targetName) in \(system). Then dock and press Enter."
            )
        }
    }

    private static func factionName(_ faction: Faction) -> String {
        switch faction {
        case .pirate: return "pirate"
        case .police: return "police"
        case .militia: return "militia"
        case .trader: return "trader"
        case .alien: return "Vael"
        }
    }

    /// Hidden-hold goods a customs scan can seize. A legal cargo run stays in the main hold.
    static let customsGoods: Set<Commodity> = [.weapons, .luxury, .electronics]
    /// A patrol inside this distance can start or continue a scan.
    static let customsScanRange: Float = 320
    /// Seconds a patrol must keep the ship in range before the scan finishes.
    static let customsScanDuration: Float = 4.5
    /// The scanning ship closes to about this distance and holds, without firing.
    static let customsHoldDistance: Float = 180
    /// Seconds before the same approach can be rolled again after a pass.
    static let customsMissCooldown: Float = 16
    /// Seconds after the pilot breaks a scan before another can start.
    static let customsBreakCooldown: Float = 8
    /// Seconds after a seizure before another scan can start.
    static let customsSeizureCooldown: Float = 18

    /// Contraband still in the hidden hold. The main hold is not an argument.
    static func customsContraband(hidden: [Commodity: Int]) -> [Commodity: Int] {
        var out: [Commodity: Int] = [:]
        for (good, count) in hidden where customsGoods.contains(good) && count > 0 {
            out[good] = count
        }
        return out
    }

    /// Chance out of 1000 that a patrol starts a scan. Zero when the ship is clean.
    static func customsScanChance(contrabandUnits: Int, smuggleActive: Bool, wantedLevel: Int) -> Int {
        guard contrabandUnits > 0 || smuggleActive else { return 0 }
        var chance = 180
        if smuggleActive { chance += 120 }
        chance += min(300, max(0, contrabandUnits) * 15)
        chance += max(0, wantedLevel) * 80
        return min(700, chance)
    }

    /// `roll` is 0..<1000. A finished scan that still finds these goods always seizes them.
    static func customsShouldScan(contrabandUnits: Int, smuggleActive: Bool, wantedLevel: Int, roll: Int) -> Bool {
        let chance = customsScanChance(
            contrabandUnits: contrabandUnits,
            smuggleActive: smuggleActive,
            wantedLevel: wantedLevel
        )
        guard chance > 0 else { return false }
        return roll >= 0 && roll < chance
    }

    /// Fills toward 1 while the patrol holds range, and drains back to 0 outside it.
    static func customsProgress(current: Float, dt: Float, inRange: Bool, duration: Float) -> Float {
        let span = max(duration, 0.01)
        if inRange {
            return min(1, max(0, current) + dt / span)
        }
        return max(0, current - dt / span)
    }

    struct MissionBoardSplit: Equatable {
        var offerHeight: Float
        var activeHeight: Float
    }

    /// Available jobs and active contracts each get a band. The HOW box sits under both.
    static func missionBoardSplit(listHeight: Float, offerCount: Int, activeCount: Int) -> MissionBoardSplit {
        let list = max(0, listHeight)
        let header: Float = 22
        let row: Float = 48
        let note: Float = 22
        func block(_ count: Int) -> Float {
            header + (count <= 0 ? note : row * Float(count))
        }
        let offerWant = block(offerCount)
        let activeWant = block(activeCount)
        if offerWant + activeWant <= list {
            return MissionBoardSplit(offerHeight: offerWant, activeHeight: activeWant)
        }
        let offerRows = offerCount <= 0 ? 0 : min(2, offerCount)
        let offerFloor = min(offerWant, header + (offerCount <= 0 ? note : row * Float(max(1, offerRows))))
        let activeH = min(activeWant, max(0, list - min(offerFloor, list)))
        if activeH < header, list > 0 {
            let half = list * 0.45
            return MissionBoardSplit(offerHeight: list - half, activeHeight: half)
        }
        return MissionBoardSplit(offerHeight: list - activeH, activeHeight: activeH)
    }

    /// First visible row so `selected` stays inside a window of `visible` rows.
    static func missionBoardFirstRow(selected: Int, count: Int, visible: Int) -> Int {
        guard count > 0, visible > 0 else { return 0 }
        let sel = min(max(0, selected), count - 1)
        let maxFirst = max(0, count - visible)
        return min(max(0, sel - visible + 1), maxFirst)
    }

    /// Guns, shields, and utilities a faction fields against the pilot's current ship.
    /// Tier 0 is the stock hull. Traders never leave that. A wingman is one step milder.
    struct FactionFit: Equatable {
        var guns: [String]
        var utilities: [String]
        var hullScale: Float
        var shieldScale: Float
        var speedScale: Float
        var damageScale: Float
        /// Fraction of a catalog gun's damage, fired with the hull's own volley. 0 keeps the classic shot only.
        var extraDamageScale: Float
        var shieldRegenScale: Float
        var missileBonus: Int

        static let stock = FactionFit(
            guns: [], utilities: [],
            hullScale: 1, shieldScale: 1, speedScale: 1,
            damageScale: 1, extraDamageScale: 0,
            shieldRegenScale: 1, missileBonus: 0
        )
    }

    /// How far hostile kits have climbed. Stock Mk 1 and one bay of each kind is 0.
    /// Full Mk 5 with one bay is not the ceiling. Four primary guns plus full amplifiers is 4.
    static func threatTier(
        weapon: Int, shield: Int, engine: Int, energy: Int,
        primaryBays: Int, secondaryBays: Int, utilityBays: Int
    ) -> Int {
        func level(_ n: Int) -> Int { min(5, max(1, n)) }
        func bays(_ n: Int) -> Int { min(4, max(1, n)) }
        let mkSum = (level(weapon) - 1) + (level(shield) - 1) + (level(engine) - 1) + (level(energy) - 1)
        let extraPrimaries = bays(primaryBays) - 1
        let extraOther = (bays(secondaryBays) - 1) + (bays(utilityBays) - 1)
        let points = mkSum * 2 + extraPrimaries * 8 + extraOther * 2
        if points < 8 { return 0 }
        if points < 20 { return 1 }
        if points < 34 { return 2 }
        if points < 48 { return 3 }
        return 4
    }

    /// Faction kit for a freshly spawned hull. Does not read the player or the save.
    static func factionFit(faction: Faction, capital: Bool, wingman: Bool, tier: Int) -> FactionFit {
        let clamped = min(4, max(0, tier))
        if wingman { return wingmanFit(clamped) }
        if faction == .trader { return .stock }
        if capital { return capitalFit(clamped) }
        if clamped == 0 { return .stock }
        return finalize(rawKit(faction: faction, tier: clamped), missileBonus: clamped)
    }

    private struct RawKit {
        var guns: [String]
        var utilities: [String]
        var hull: Float
        var shield: Float
        var speed: Float
        var damage: Float
        var extra: Float
    }

    /// Afterburner is a top-speed bump. Nanites raise shield regen. Plating adds hull. No scanner range.
    private static func finalize(_ raw: RawKit, missileBonus: Int) -> FactionFit {
        var hull = raw.hull
        var speed = raw.speed
        var regen: Float = 1
        if raw.utilities.contains("util_armor") { hull *= 1.08 }
        if raw.utilities.contains("util_afterburner") { speed *= 1.04 }
        if raw.utilities.contains("util_drone") { regen = 1.12 }
        return FactionFit(
            guns: raw.guns,
            utilities: raw.utilities,
            hullScale: hull,
            shieldScale: raw.shield,
            speedScale: speed,
            damageScale: raw.damage,
            extraDamageScale: raw.guns.isEmpty ? 0 : raw.extra,
            shieldRegenScale: regen,
            missileBonus: missileBonus
        )
    }

    private static func rawKit(faction: Faction, tier: Int) -> RawKit {
        let step = min(4, max(1, tier))
        switch faction {
        case .pirate:
            let guns = [
                ["wpn_laser"],
                ["wpn_laser", "wpn_cannon"],
                ["wpn_laser", "wpn_cannon", "wpn_plasma"],
                ["wpn_cannon", "wpn_plasma", "wpn_rail"],
            ][step - 1]
            let utils = step >= 3
                ? ["util_afterburner", "util_drone"]
                : ["util_afterburner"]
            return RawKit(
                guns: guns, utilities: utils,
                hull: [1.40, 1.90, 2.50, 3.20][step - 1],
                shield: [1.25, 1.55, 1.95, 2.40][step - 1],
                speed: [1.04, 1.08, 1.12, 1.16][step - 1],
                damage: [1.05, 1.10, 1.18, 1.26][step - 1],
                extra: 0.30
            )
        case .police:
            let guns = [
                ["wpn_cannon"],
                ["wpn_rail"],
                ["wpn_rail", "wpn_cannon"],
                ["wpn_rail", "wpn_cannon"],
            ][step - 1]
            let utils = step >= 3
                ? ["util_drone", "util_armor"]
                : ["util_drone"]
            return RawKit(
                guns: guns, utilities: utils,
                hull: [1.45, 2.00, 2.70, 3.45][step - 1],
                shield: [1.60, 2.30, 3.20, 4.20][step - 1],
                speed: [1.00, 1.02, 1.03, 1.04][step - 1],
                damage: [1.06, 1.12, 1.20, 1.30][step - 1],
                extra: 0.34
            )
        case .militia:
            let guns = [
                ["wpn_laser"],
                ["wpn_cannon", "wpn_laser"],
                ["wpn_cannon", "wpn_laser"],
                ["wpn_rail", "wpn_cannon"],
            ][step - 1]
            let utils = step == 1
                ? ["util_armor"]
                : ["util_armor", "util_drone"]
            return RawKit(
                guns: guns, utilities: utils,
                hull: [1.42, 1.95, 2.60, 3.30][step - 1],
                shield: [1.42, 1.95, 2.60, 3.35][step - 1],
                speed: [1.02, 1.04, 1.06, 1.08][step - 1],
                damage: [1.05, 1.12, 1.18, 1.26][step - 1],
                extra: 0.30
            )
        case .alien:
            let guns = [
                ["wpn_plasma"],
                ["wpn_plasma", "wpn_beam"],
                ["wpn_plasma", "wpn_beam", "wpn_laser"],
                ["wpn_beam", "wpn_plasma", "wpn_rail"],
            ][step - 1]
            var utils = ["util_afterburner"]
            if step >= 2 { utils.append("util_drone") }
            if step >= 4 { utils.append("util_armor") }
            return RawKit(
                guns: guns, utilities: utils,
                hull: [1.50, 2.15, 2.90, 3.70][step - 1],
                shield: [1.48, 2.10, 2.85, 3.65][step - 1],
                speed: [1.05, 1.10, 1.14, 1.18][step - 1],
                damage: [1.08, 1.16, 1.26, 1.38][step - 1],
                extra: 0.28
            )
        case .trader:
            return RawKit(guns: [], utilities: [], hull: 1, shield: 1, speed: 1, damage: 1, extra: 0)
        }
    }

    /// One step under the hostile tier, and a lighter plate than the militia kit it borrows.
    private static func wingmanFit(_ playerTier: Int) -> FactionFit {
        let milder = max(0, playerTier - 1)
        if milder == 0 { return .stock }
        var fit = finalize(rawKit(faction: .militia, tier: milder), missileBonus: min(2, milder))
        if fit.guns.count > 1 { fit.guns.removeLast() }
        if fit.guns.isEmpty { fit.extraDamageScale = 0 }
        fit.hullScale = 1 + (fit.hullScale - 1) * 0.72
        fit.shieldScale = 1 + (fit.shieldScale - 1) * 0.72
        fit.damageScale = 1 + (fit.damageScale - 1) * 0.65
        fit.extraDamageScale *= 0.65
        fit.speedScale = 1 + (fit.speedScale - 1) * 0.85
        return fit
    }

    /// Capitals keep the heavy volley. Extra mounts stay few, and the plate is thicker than a raider.
    private static func capitalFit(_ tier: Int) -> FactionFit {
        if tier == 0 { return .stock }
        var raw = rawKit(faction: .pirate, tier: tier)
        raw.utilities.removeAll { $0 == "util_afterburner" }
        if !raw.utilities.contains("util_armor") { raw.utilities.append("util_armor") }
        if tier >= 4 {
            raw.guns = ["wpn_plasma", "wpn_cannon"]
        } else if tier >= 2 {
            raw.guns = ["wpn_plasma"]
        } else {
            raw.guns = []
        }
        raw.extra *= 0.75
        raw.hull *= 1.15
        raw.shield *= 1.20
        return finalize(raw, missileBonus: min(4, tier))
    }

    /// Enemy-sourced shots hurt the player. A wingman's round does not.
    /// A missile locked on another ship does not clip the pilot on the way past.
    /// Pirate missiles track the player and still connect. Pirate and police lasers still do.
    static func enemyShotHitsPlayer(missile: Bool, tracksPlayer: Bool, lockedOnNPC: Bool, ownerIsWingman: Bool) -> Bool {
        if ownerIsWingman { return false }
        if missile, !tracksPlayer, lockedOnNPC { return false }
        return true
    }

    /// Who a missile may lock. Law patrols skip the station-defense wave so they cannot
    /// erase the bound capital. A wingman may still lock that wave.
    static func hostileMissileLockAllowed(isHostile: Bool, isWingman: Bool, defenseWave: Bool, forLaw: Bool) -> Bool {
        guard isHostile, !isWingman else { return false }
        if forLaw, defenseWave { return false }
        return true
    }

    static func runSelfTest() -> Int {
        var failed = 0
        func check(_ name: String, _ ok: Bool) {
            if ok {
                print("ok  \(name)")
            } else {
                print("FAIL \(name)")
                failed += 1
            }
        }

        let systems = GalaxyBuilder.build()
        let solaraNeighbors = Set(systems["Solara"]?.gates.map(\.destinationSystem) ?? [])

        let driftHop = nextGate(toward: "Drift", from: "Solara", in: systems)
        check("Solara→Drift leaves via Ironreach", driftHop?.destinationSystem == "Ironreach")
        check("Solara→Drift does not pick Vesper", driftHop?.destinationSystem != "Vesper")
        check("Solara→Drift does not pick Helion", driftHop?.destinationSystem != "Helion")

        let direct = nextGate(toward: "Drift", from: "Ironreach", in: systems)
        check("Ironreach→Drift is the Drift gate", direct?.destinationSystem == "Drift")
        check("already there has no gate", nextGate(toward: "Solara", from: "Solara", in: systems) == nil)

        let voidHop = nextGate(toward: "Voidreach", from: "Solara", in: systems)
        check("Solara→Voidreach first hop is a Solara neighbor", voidHop.map { solaraNeighbors.contains($0.destinationSystem) } == true)
        let nyxVoid = nextGate(toward: "Voidreach", from: "Nyx", in: systems)
        check("Nyx→Voidreach uses the wormhole", nyxVoid?.isWormhole == true)

        check("Null Segment first does not finish the mystery", laneMysteryAdvance(stage: 0, step: 3) == nil)
        check("Quiet Fracture first does not skip Nyx", laneMysteryAdvance(stage: 0, step: 2) == nil)
        check("Nyx starts the thread", laneMysteryAdvance(stage: 0, step: 1) == 1)
        check("Drift before Umbra does not skip", laneMysteryAdvance(stage: 1, step: 3) == nil)
        check("Umbra is the second echo", laneMysteryAdvance(stage: 1, step: 2) == 2)
        check("Drift closes the pattern", laneMysteryAdvance(stage: 2, step: 3) == 3)
        check("a logged pattern does not advance again", laneMysteryAdvance(stage: 3, step: 3) == nil)
        check("an earlier echo does not rewind", laneMysteryAdvance(stage: 2, step: 1) == nil)
        check("no job means no focus", nextFocusIndex(current: nil, count: 0, delta: 1) == nil)
        check("first focus is the first job", nextFocusIndex(current: nil, count: 3, delta: 1) == 0)
        check("focus wraps backward onto the last job", nextFocusIndex(current: nil, count: 3, delta: -1) == 2)
        check("focus steps to the next job", nextFocusIndex(current: 0, count: 3, delta: 1) == 1)
        check("focus wraps past the last job", nextFocusIndex(current: 2, count: 3, delta: 1) == 0)
        check("focus wraps back to the last job", nextFocusIndex(current: 0, count: 3, delta: -1) == 2)

        let stock = ShipStats()
        let pool = stock.maxHull + stock.maxShield
        let belts = systems.values.flatMap(\.environmentZones).filter { $0.kind == .radiation }
        var hardestName = ""
        var hardestCross: Float = 0
        var hardestCamp: Float = 0
        for zone in belts {
            let cross = EnvironmentZone.radiationCrossingDamage(zone: zone, shipSpeed: stock.maxSpeed)
            check("\(zone.name) crossing stays under a stock hull", cross < pool - 20)
            if cross > hardestCross {
                hardestCross = cross
                hardestName = zone.name
                let core = EnvironmentZone.radiationDamagePerSec(strength: zone.strength(at: zone.position))
                hardestCamp = core > 0 ? pool / core : 0
            }
        }
        check("\(hardestName) still burns shields on a crossing", hardestCross > stock.maxShield * 0.35)
        check("\(hardestName) core allows a task", hardestCamp > 40)
        check("\(hardestName) core is not a place to stay", hardestCamp < 90)
        let storms = systems.values.flatMap(\.environmentZones).filter { $0.kind == .ionStorm }
        check("the frontier has ion storms", storms.isEmpty == false)
        var stormCrossName = ""
        var stormCross: Float = -999
        var stormCoreName = ""
        var stormCore: Float = 999
        for zone in storms {
            let cross = EnvironmentZone.ionCrossingDrain(
                zone: zone, shipSpeed: stock.maxSpeed, energyRegen: stock.energyRegen
            )
            check("\(zone.name) crossing leaves a weapon charge", cross < stock.maxEnergy - 40)
            if cross > stormCross {
                stormCross = cross
                stormCrossName = zone.name
            }
            let camp = EnvironmentZone.ionCoreSeconds(
                zone: zone, maxEnergy: stock.maxEnergy, energyRegen: stock.energyRegen
            )
            if camp < stormCore {
                stormCore = camp
                stormCoreName = zone.name
            }
        }
        check("\(stormCrossName) still spends capacitor on a crossing", stormCross > stock.maxEnergy * 0.25)
        check("\(stormCoreName) core allows a fight", stormCore > 40)
        check("\(stormCoreName) core is not a place to park", stormCore < 90)
        for echo in laneEchoes {
            let site = systems[echo.system]?.anomalies.first { $0.name == echo.site }
            check(
                "\(echo.site) is echo \(echo.step) in \(echo.system)",
                site?.kind == .laneEcho && site?.mysteryStep == echo.step
            )
        }
        for (name, system) in systems {
            for site in system.anomalies where site.kind == .laneEcho {
                let onChain = laneEchoes.contains {
                    $0.system == name && $0.site == site.name && $0.step == site.mysteryStep
                }
                check("\(name)/\(site.name) is on the echo chain", onChain)
            }
        }

        for name in systems.keys where name != "Solara" {
            let hop = nextGate(toward: name, from: "Solara", in: systems)
            check("path Solara→\(name)", hop.map { solaraNeighbors.contains($0.destinationSystem) } == true)
        }

        check("defense needs kills", defenseReady(progress: 0, target: 4, boundCapitalDefeated: false) == false)
        check("defense pays the kill count", defenseReady(progress: 4, target: 4, boundCapitalDefeated: false))
        check("defense pays the bound capital", defenseReady(progress: 0, target: 4, boundCapitalDefeated: true))
        check("partial defense is not done", defenseReady(progress: 3, target: 4, boundCapitalDefeated: false) == false)
        check("kill inside the ring counts", defenseKillCounts(distance: 400, range: 480))
        check("kill on the ring does not count", defenseKillCounts(distance: 480, range: 480) == false)
        check("kill across the system does not count", defenseKillCounts(distance: 2000, range: 720) == false)
        check("capital spawn outside a short ring does not count", defenseKillCounts(distance: 550, range: 480) == false)
        check("a station with no ring credits nothing", defenseKillCounts(distance: 10, range: 0) == false)
        check(
            "a missing capital still owes the fight",
            defenseNeedsWave(progress: 0, target: 4, boundCapitalDefeated: false, boundCapitalAlive: false)
        )
        check(
            "a living capital is the fight",
            defenseNeedsWave(progress: 0, target: 4, boundCapitalDefeated: false, boundCapitalAlive: true) == false
        )
        check(
            "a fallen capital does not respawn the job",
            defenseNeedsWave(progress: 0, target: 4, boundCapitalDefeated: true, boundCapitalAlive: false) == false
        )
        check(
            "a filled kill count does not respawn the job",
            defenseNeedsWave(progress: 4, target: 4, boundCapitalDefeated: false, boundCapitalAlive: false) == false
        )
        check("the wave waits outside the guns", defenseWaveDistance(defenseRange: 560) > 560)
        check(
            "guns hold while the pilot is at the station",
            stationHoldsFireForDefenseWave(playerDistance: 240, defenseRange: 560)
        )
        check(
            "guns fire when the pilot has left",
            stationHoldsFireForDefenseWave(playerDistance: 2000, defenseRange: 560) == false
        )
        check(
            "briefing keeps the capital's name",
            defenseCapitalName(in: "Destroy 4 hostiles near Solara Relay, or destroy Void Tyrant.") == "Void Tyrant"
        )
        check(
            "a retainer does not invent a capital name",
            defenseCapitalName(in: "Stand ready — destroy 4 hostiles near Solara Relay, or the capital bound to this defense.") == nil
        )
        check("an assault kill counts outside the guns", defenseKillCredits(inRing: false, isContractTarget: true))
        check("a stray kill outside the guns does not count", defenseKillCredits(inRing: false, isContractTarget: false) == false)
        check("a kill inside the guns still counts", defenseKillCredits(inRing: true, isContractTarget: false))
        check(
            "Fort Kestrel's wave credits Fort Kestrel",
            defenseWaveCredits(shipInWave: true, waveStation: "Fort Kestrel", missionStation: "Fort Kestrel")
        )
        check(
            "Fort Kestrel's wave does not credit Wing Barracks",
            defenseWaveCredits(shipInWave: true, waveStation: "Fort Kestrel", missionStation: "Wing Barracks") == false
        )
        check(
            "a ship outside the wave credits no retainer",
            defenseWaveCredits(shipInWave: false, waveStation: "Fort Kestrel", missionStation: "Fort Kestrel") == false
        )
        let brake: Float = 176
        check(
            "autopilot thrusts on a long leg",
            autopilotDrive(distance: 8000, speedAlongAim: 300, headingError: 0.1, interactionRange: 150, brakeAccel: brake, speed: 300) == .thrust
        )
        check(
            "autopilot brakes before a station",
            autopilotDrive(distance: 400, speedAlongAim: 360, headingError: 0.1, interactionRange: 150, brakeAccel: brake, speed: 360) == .brake
        )
        check(
            "autopilot creeps into dock range",
            autopilotDrive(distance: 200, speedAlongAim: 20, headingError: 0, interactionRange: 150, brakeAccel: brake, speed: 20) == .creep
        )
        check(
            "autopilot holds inside dock range",
            autopilotDrive(distance: 80, speedAlongAim: 10, headingError: 0, interactionRange: 150, brakeAccel: brake, speed: 15) == .coast
        )
        check(
            "autopilot brakes if it is still fast inside the bubble",
            autopilotDrive(distance: 80, speedAlongAim: 200, headingError: 0, interactionRange: 150, brakeAccel: brake, speed: 200) == .brake
        )
        check(
            "autopilot brakes a sideways slide through the bubble",
            autopilotDrive(distance: 80, speedAlongAim: 10, headingError: 0, interactionRange: 150, brakeAccel: brake, speed: 220) == .brake
        )
        check(
            "autopilot brakes before a gate",
            autopilotDrive(distance: 280, speedAlongAim: 360, headingError: 0, interactionRange: 110, brakeAccel: brake, speed: 360) == .brake
        )
        check(
            "autopilot turns in before thrusting past",
            autopilotDrive(distance: 220, speedAlongAim: 300, headingError: 1.2, interactionRange: 150, brakeAccel: brake, speed: 300) == .coast
        )
        check("the capital fills a zero counter", defenseProgressAfterCapital(progress: 0, target: 4) == 4)
        check("the capital does not lower a full counter", defenseProgressAfterCapital(progress: 4, target: 4) == 4)

        let escortA = UUID()
        let escortB = UUID()
        check("missing convoy needs recovery", escortNeedsRecovery(missionID: escortA, liveMissionID: nil, haulerAlive: false))
        check("another hauler does not cover a missing convoy", escortNeedsRecovery(missionID: escortA, liveMissionID: escortB, haulerAlive: true))
        check("own live hauler needs no recovery", escortNeedsRecovery(missionID: escortA, liveMissionID: escortA, haulerAlive: true) == false)
        check("own id with a dead hauler still needs recovery", escortNeedsRecovery(missionID: escortA, liveMissionID: escortA, haulerAlive: false))
        check("turn-in matches this contract's hauler", escortHaulerOwns(missionID: escortA, liveMissionID: escortA, haulerAlive: true))
        check("another hauler cannot turn this contract in", escortHaulerOwns(missionID: escortA, liveMissionID: escortB, haulerAlive: true) == false)
        check("a dead hauler cannot turn in", escortHaulerOwns(missionID: escortA, liveMissionID: escortA, haulerAlive: false) == false)

        check(
            "first overflow asks",
            cargoConfirmNeeded(pendingClass: nil, pendingDrop: [:], choice: "interceptor", drop: [.food: 10])
        )
        check(
            "the same discard list confirms",
            cargoConfirmNeeded(
                pendingClass: "interceptor", pendingDrop: [.food: 10],
                choice: "interceptor", drop: [.food: 10]
            ) == false
        )
        check(
            "a changed discard list asks again",
            cargoConfirmNeeded(
                pendingClass: "interceptor", pendingDrop: [.food: 10],
                choice: "interceptor", drop: [.food: 4, .ore: 2]
            )
        )
        check(
            "an empty discard list does not ask",
            cargoConfirmNeeded(
                pendingClass: "interceptor", pendingDrop: [.food: 10],
                choice: "interceptor", drop: [:]
            ) == false
        )
        check(
            "a different role asks",
            cargoConfirmNeeded(
                pendingClass: "freighter", pendingDrop: [.food: 10],
                choice: "interceptor", drop: [.food: 10]
            )
        )

        let overflow = jettison(cargo: [.food: 30], capacity: 20)
        check("interceptor overflow drops 10 food", overflow == [.food: 10])
        check("cargo that fits is kept", jettison(cargo: [.food: 30], capacity: 70).isEmpty)
        let mixed = jettison(cargo: [.food: 10, .ore: 10], capacity: 20)
        let mixedMass = mixed.reduce(Float(0)) { $0 + Float($1.value) * $1.key.unitMass }
        check("mixed overflow sheds 10 mass", mixedMass == 10)

        let preset = ["weapon": "wpn_laser", "secondary": "sec_none", "hull": "hull_needle"]
        let saved = ["weapon": "wpn_rail", "secondary": "sec_missiles", "hull": "hull_frigate"]
        let owned: Set<String> = ["wpn_rail", "sec_missiles", "hull_frigate"]
        let kept = fit(saved: saved, preset: preset, owned: owned, free: ShipDesign.freeStarterPartIDs)
        check("role remembers owned guns", kept["weapon"] == "wpn_rail" && kept["secondary"] == "sec_missiles")
        let lost = fit(saved: saved, preset: preset, owned: [], free: ShipDesign.freeStarterPartIDs)
        check("unowned guns fall back to the preset", lost["weapon"] == "wpn_laser" && lost["secondary"] == "sec_none")
        check("no memory uses the preset", fit(saved: nil, preset: preset, owned: owned, free: []) == preset)

        let mission = Mission(
            id: UUID(), title: "Defend Freeport 7", description: "Hold the dock.",
            kind: .stationDefense(stationName: "Freeport 7", system: "Solara", killsNeeded: 4),
            reward: 900, progress: 0, target: 4, completed: false,
            offeredAtStation: "Freeport 7", offeredAtSystem: "Solara"
        )
        do {
            let encoded = try JSONEncoder().encode(mission)
            var object = try JSONSerialization.jsonObject(with: encoded) as? [String: Any] ?? [:]
            object.removeValue(forKey: "boundCapitalID")
            object.removeValue(forKey: "boundCapitalDefeated")
            let stripped = try JSONSerialization.data(withJSONObject: object)
            let decoded = try JSONDecoder().decode(Mission.self, from: stripped)
            check(
                "old defense log is not already won",
                defenseReady(
                    progress: decoded.progress,
                    target: decoded.target,
                    boundCapitalDefeated: decoded.boundCapitalDefeated == true
                ) == false
            )
        } catch {
            check("old defense log decodes (\(error))", false)
        }

        let convoy = EscortConvoyState(
            missionID: mission.id, haulerName: "Bulk Runner",
            hull: 80, maxHull: 110, shield: 20, maxShield: 40,
            hullType: HullType.bulkHauler.rawValue, speed: 95, radius: 24
        )
        let snap = GameSnapshot(
            player: Player(), currentSystemName: "Solara", activeMissions: [mission],
            savedAt: Date(), slotLabel: nil, ironmanMode: false,
            trackedMissionID: mission.id, escortConvoy: convoy
        )
        do {
            let encoded = try JSONEncoder().encode(snap)
            let round = try JSONDecoder().decode(GameSnapshot.self, from: encoded)
            check("convoy round-trips with the contract", round.escortConvoy == convoy && round.trackedMissionID == mission.id)
            var object = try JSONSerialization.jsonObject(with: encoded) as? [String: Any] ?? [:]
            object.removeValue(forKey: "trackedMissionID")
            object.removeValue(forKey: "escortConvoy")
            let stripped = try JSONSerialization.data(withJSONObject: object)
            let old = try JSONDecoder().decode(GameSnapshot.self, from: stripped)
            let stranded = old.activeMissions.contains { if case .escort = $0.kind { return true }; return false }
                || old.activeMissions.contains { if case .stationDefense = $0.kind { return true }; return false }
            check("older log keeps the contract and omits the convoy", old.escortConvoy == nil && old.trackedMissionID == nil && stranded)
        } catch {
            check("snapshot decode (\(error))", false)
        }

        let partWeight = combatPartWeights.reduce(0) { $0 + $1.weight }
        check("combat part weights cover the roll", partWeight == 100)
        let partIDs = Set(combatPartWeights.map(\.id))
        let starters = ShipDesign.freeStarterPartIDs
        var catalogOK = true
        for id in partIDs {
            guard let part = PartsCatalog.part(id: id), !starters.contains(id) else {
                catalogOK = false
                break
            }
            switch part.slot {
            case .weapon, .secondary, .shield: break
            default: catalogOK = false
            }
        }
        check("combat parts are hangar weapons or shields", catalogOK)
        var seenParts: Set<String> = []
        for cursor in 0..<partWeight {
            let drop = combatSalvage(
                dropCredits: 200, dropScrap: 4,
                creditKill: true, isHostile: true, isWingman: false,
                isCapital: false, isAlien: false,
                roll: 0, pick: cursor * 1_000, ownedPartIDs: []
            )
            if let id = drop.partID { seenParts.insert(id) }
        }
        check("every listed part can drop", seenParts == partIDs)

        let fighterCargo = combatSalvage(
            dropCredits: 200, dropScrap: 3,
            creditKill: true, isHostile: true, isWingman: false,
            isCapital: false, isAlien: false,
            roll: 50_000, pick: 0, ownedPartIDs: []
        )
        check(
            "a pirate drops cargo that is not scrap",
            fighterCargo.commodity == .food && fighterCargo.units == 1 && fighterCargo.partID == nil
        )
        let capitalCargo = combatSalvage(
            dropCredits: 900, dropScrap: 10,
            creditKill: true, isHostile: true, isWingman: false,
            isCapital: true, isAlien: false,
            roll: 50_000, pick: 0, ownedPartIDs: []
        )
        check("a capital drops a larger hold stack", capitalCargo.units == 4 && capitalCargo.units > fighterCargo.units)
        let quiet = combatSalvage(
            dropCredits: 0, dropScrap: 0,
            creditKill: true, isHostile: true, isWingman: false,
            isCapital: false, isAlien: false,
            roll: 0, pick: 0, ownedPartIDs: []
        )
        check("a hull with no salvage drops nothing else", quiet == .none)
        let uncredited = combatSalvage(
            dropCredits: 200, dropScrap: 4,
            creditKill: false, isHostile: true, isWingman: false,
            isCapital: true, isAlien: false,
            roll: 0, pick: 0, ownedPartIDs: []
        )
        check("a station kill drops no cargo or gear", uncredited == .none)
        let wingman = combatSalvage(
            dropCredits: 200, dropScrap: 4,
            creditKill: true, isHostile: true, isWingman: true,
            isCapital: false, isAlien: false,
            roll: 0, pick: 0, ownedPartIDs: []
        )
        check("a wingman drops no cargo or gear", wingman == .none)
        let civilian = combatSalvage(
            dropCredits: 200, dropScrap: 4,
            creditKill: true, isHostile: false, isWingman: false,
            isCapital: false, isAlien: false,
            roll: 0, pick: 0, ownedPartIDs: []
        )
        check("a civilian kill is not combat salvage", civilian == .none)
        let missed = combatSalvage(
            dropCredits: 200, dropScrap: 4,
            creditKill: true, isHostile: true, isWingman: false,
            isCapital: true, isAlien: false,
            roll: 99_999, pick: 0, ownedPartIDs: []
        )
        check("a missed roll adds no cargo or gear", missed == .none)
        let cannon = combatSalvage(
            dropCredits: 200, dropScrap: 3,
            creditKill: true, isHostile: true, isWingman: false,
            isCapital: false, isAlien: false,
            roll: 0, pick: 0, ownedPartIDs: []
        )
        check("a rare fighter roll can leave a mass driver", cannon.partID == "wpn_cannon" && cannon.duplicateCredits == 0)
        let ownedCannon = combatSalvage(
            dropCredits: 200, dropScrap: 3,
            creditKill: true, isHostile: true, isWingman: false,
            isCapital: false, isAlien: false,
            roll: 0, pick: 0, ownedPartIDs: ["wpn_cannon"]
        )
        check(
            "an owned part pays credits instead",
            ownedCannon.partID == nil && ownedCannon.duplicateCredits == 180
        )
        let missedPart = combatSalvage(
            dropCredits: 200, dropScrap: 3,
            creditKill: true, isHostile: true, isWingman: false,
            isCapital: false, isAlien: false,
            roll: 5_000, pick: 0, ownedPartIDs: partIDs
        )
        check("a fighter misses the part roll a capital still hits", missedPart.partID == nil && missedPart.duplicateCredits == 0)
        let capitalPart = combatSalvage(
            dropCredits: 900, dropScrap: 10,
            creditKill: true, isHostile: true, isWingman: false,
            isCapital: true, isAlien: false,
            roll: 5_000, pick: 0, ownedPartIDs: []
        )
        check("a capital still rolls a part on that same gate", capitalPart.partID == "wpn_cannon")
        var alienFood = 0
        var alienScrap = 0
        var pirateScrap = 0
        for band in 0..<100 {
            let alien = combatSalvage(
                dropCredits: 200, dropScrap: 3,
                creditKill: true, isHostile: true, isWingman: false,
                isCapital: false, isAlien: true,
                roll: 50_000, pick: band, ownedPartIDs: []
            )
            if alien.commodity == .food { alienFood += 1 }
            if alien.commodity == .scrap { alienScrap += 1 }
            let pirate = combatSalvage(
                dropCredits: 200, dropScrap: 3,
                creditKill: true, isHostile: true, isWingman: false,
                isCapital: false, isAlien: false,
                roll: 50_000, pick: band, ownedPartIDs: []
            )
            if pirate.commodity == .scrap || pirate.commodity == nil { pirateScrap += 1 }
        }
        check("vael cargo is not food or scrap", alienFood == 0 && alienScrap == 0)
        check("pirate cargo is never scrap", pirateScrap == 0)

        let haulHere = jobGuide(
            kind: .delivery(commodity: .weapons, amount: 6, destStation: "Reef Anchorage", destSystem: "Azurel"),
            smuggle: false, timed: false, requiresScan: false,
            progress: 0, target: 6, cargoHave: 0, ready: false, needsRecovery: false,
            hereStation: "Reef Anchorage", hereSystem: "Azurel"
        )
        check(
            "a weapons haul at the drop-off says to buy, then Enter",
            haulHere.what.contains("Nothing was loaded")
                && haulHere.steps.contains("Buy 6 Weapons on Trade")
                && haulHere.steps.contains("Enter")
        )
        let haulShort = jobGuide(
            kind: .delivery(commodity: .weapons, amount: 6, destStation: "Reef Anchorage", destSystem: "Azurel"),
            smuggle: false, timed: false, requiresScan: false,
            progress: 0, target: 6, cargoHave: 2, ready: false, needsRecovery: false,
            hereStation: "Reef Anchorage", hereSystem: "Azurel"
        )
        check("a short hold says how many weapons are still needed", haulShort.steps.contains("2 of 6"))
        let haulReady = jobGuide(
            kind: .delivery(commodity: .weapons, amount: 6, destStation: "Reef Anchorage", destSystem: "Azurel"),
            smuggle: false, timed: false, requiresScan: false,
            progress: 0, target: 6, cargoHave: 6, ready: false, needsRecovery: false,
            hereStation: "Reef Anchorage", hereSystem: "Azurel"
        )
        check(
            "a stocked haul at the drop-off says to press Enter",
            haulReady.steps.contains("Press Enter") && haulReady.steps.contains("Buy") == false
        )
        check(
            "delivery is ready only at the named dock with the goods",
            deliveryReady(
                have: 6, amount: 6, hereStation: "Reef Anchorage", hereSystem: "Azurel",
                destStation: "Reef Anchorage", destSystem: "Azurel"
            )
                && deliveryReady(
                    have: 6, amount: 6, hereStation: "Freeport 7", hereSystem: "Solara",
                    destStation: "Reef Anchorage", destSystem: "Azurel"
                ) == false
                && deliveryReady(
                    have: 5, amount: 6, hereStation: "Reef Anchorage", hereSystem: "Azurel",
                    destStation: "Reef Anchorage", destSystem: "Azurel"
                ) == false
        )
        let haulAway = jobGuide(
            kind: .delivery(commodity: .weapons, amount: 6, destStation: "Reef Anchorage", destSystem: "Azurel"),
            smuggle: false, timed: false, requiresScan: false,
            progress: 0, target: 6, cargoHave: 0, ready: false, needsRecovery: false,
            hereStation: "Freeport 7", hereSystem: "Solara"
        )
        check(
            "a haul still names the drop-off when you are elsewhere",
            haulAway.what.contains("not loaded")
                && haulAway.steps.contains("Reef Anchorage")
                && haulAway.steps.contains("Azurel")
        )
        let hidden = jobGuide(
            kind: .delivery(commodity: .weapons, amount: 4, destStation: "Fort Kestrel", destSystem: "Kestrel"),
            smuggle: true, timed: false, requiresScan: false,
            progress: 0, target: 4, cargoHave: 4, ready: false, needsRecovery: false,
            hereStation: "Bloodwake Den", hereSystem: "Umbra"
        )
        check("a smuggle run names the hidden hold", hidden.what.contains("hidden hold") && hidden.steps.contains("hidden hold"))
        check(
            "a smuggle run says a patrol may scan and range breaks it",
            hidden.steps.contains("patrol") && hidden.steps.contains("Break range")
        )
        let hiddenBay = customsContraband(hidden: [
            .weapons: 6, .luxury: 2, .electronics: 1, .ore: 4, .food: 3, .scrap: 5, .medical: 1,
        ])
        check(
            "customs reads hidden weapons, luxury, and electronics",
            hiddenBay[.weapons] == 6 && hiddenBay[.luxury] == 2 && hiddenBay[.electronics] == 1
                && hiddenBay[.ore] == nil && hiddenBay[.food] == nil && hiddenBay[.scrap] == nil
        )
        check(
            "a legal hold is not a customs target",
            customsContraband(hidden: [:]).isEmpty
                && customsContraband(hidden: [.ore: 8, .weapons: 0, .food: 6]).isEmpty
        )
        check(
            "an empty hold with no smuggle job is never scanned",
            customsShouldScan(contrabandUnits: 0, smuggleActive: false, wantedLevel: 5, roll: 0) == false
        )
        check(
            "six hidden weapons and a smuggle job can start a scan",
            customsScanChance(contrabandUnits: 6, smuggleActive: true, wantedLevel: 0) == 390
                && customsShouldScan(contrabandUnits: 6, smuggleActive: true, wantedLevel: 0, roll: 0)
                && customsShouldScan(contrabandUnits: 6, smuggleActive: true, wantedLevel: 0, roll: 389)
        )
        check(
            "the same hold can be passed over",
            customsShouldScan(contrabandUnits: 6, smuggleActive: true, wantedLevel: 0, roll: 390) == false
                && customsShouldScan(contrabandUnits: 6, smuggleActive: true, wantedLevel: 0, roll: 999) == false
        )
        check(
            "a customs scan is never guaranteed",
            customsScanChance(contrabandUnits: 40, smuggleActive: true, wantedLevel: 5) == 700
                && customsShouldScan(contrabandUnits: 40, smuggleActive: true, wantedLevel: 5, roll: 700) == false
        )
        check(
            "customs progress fills in range and drains outside it",
            customsProgress(current: 0, dt: 4.5, inRange: true, duration: 4.5) == 1
                && customsProgress(current: 0.25, dt: 1.125, inRange: true, duration: 4.5) == 0.5
                && customsProgress(current: 0.5, dt: 2.25, inRange: false, duration: 4.5) == 0
        )
        let shortBoard = missionBoardSplit(listHeight: 400, offerCount: 2, activeCount: 1)
        check(
            "a short board fits the offers and the active job",
            shortBoard.offerHeight == 118 && shortBoard.activeHeight == 70
                && shortBoard.offerHeight + shortBoard.activeHeight <= 400
        )
        let longBoard = missionBoardSplit(listHeight: 386, offerCount: 8, activeCount: 2)
        check(
            "a long board still leaves the active jobs a band",
            longBoard.activeHeight == 118 && longBoard.offerHeight == 268
                && longBoard.offerHeight + longBoard.activeHeight == 386
        )
        let crowded = missionBoardSplit(listHeight: 300, offerCount: 1, activeCount: 6)
        check(
            "active contracts keep a band when the board is crowded",
            crowded.activeHeight == 230 && crowded.offerHeight == 70
                && crowded.offerHeight + crowded.activeHeight == 300
        )
        check(
            "the mission list scrolls the selected job into view",
            missionBoardFirstRow(selected: 0, count: 8, visible: 4) == 0
                && missionBoardFirstRow(selected: 5, count: 8, visible: 4) == 2
                && missionBoardFirstRow(selected: 7, count: 8, visible: 4) == 4
        )
        let live = jobGuide(
            kind: .delivery(commodity: .food, amount: 5, destStation: "Freeport 7", destSystem: "Solara"),
            smuggle: false, timed: true, requiresScan: false,
            progress: 0, target: 5, cargoHave: 0, ready: false, needsRecovery: false,
            hereStation: "Helios Depot", hereSystem: "Solara"
        )
        check("a timed haul says the cargo spoils", live.what.contains("spoils") && live.steps.contains("Buy 5 Food"))
        let scanned = jobGuide(
            kind: .bounty(targetFaction: .pirate, count: 4),
            smuggle: false, timed: false, requiresScan: true,
            progress: 1, target: 4, cargoHave: 0, ready: false, needsRecovery: false,
            hereStation: nil, hereSystem: "Solara"
        )
        check("a scanned bounty says to hold I", scanned.steps.contains("Hold I") && scanned.steps.contains("1/4"))
        let law = jobGuide(
            kind: .bounty(targetFaction: .police, count: 3),
            smuggle: false, timed: false, requiresScan: false,
            progress: 0, target: 3, cargoHave: 0, ready: false, needsRecovery: false,
            hereStation: nil, hereSystem: "Umbra"
        )
        check(
            "a law bounty names police or militia and skips the scan",
            law.steps.contains("police or militia") && law.steps.contains("Hold I") == false
        )
        let defense = jobGuide(
            kind: .stationDefense(stationName: "Fort Kestrel", system: "Kestrel", killsNeeded: 4),
            smuggle: false, timed: false, requiresScan: false,
            progress: 0, target: 4, cargoHave: 0, ready: false, needsRecovery: false,
            hereStation: nil, hereSystem: "Kestrel"
        )
        check(
            "a defense names its station and an empty sky",
            defense.what.contains("empty sky")
                && defense.steps.contains("Fort Kestrel")
                && defense.steps.contains("any assault") == false
        )
        let lostHauler = jobGuide(
            kind: .escort(destStation: "Reef Anchorage", destSystem: "Azurel", haulerName: "Bulk Runner"),
            smuggle: false, timed: false, requiresScan: false,
            progress: 0, target: 1, cargoHave: 0, ready: false, needsRecovery: true,
            hereStation: "Freeport 7", hereSystem: "Solara"
        )
        check(
            "a missing hauler says Enter relaunches and X clears",
            lostHauler.steps.contains("Enter") && lostHauler.steps.contains("X") && lostHauler.steps.contains("Bulk Runner")
        )

        check(
            "the next utility bay has a price until the rack is full",
            PartsCatalog.utilityBayCost(owned: 1) == 1_500
                && PartsCatalog.utilityBayCost(owned: 2) == 3_500
                && PartsCatalog.utilityBayCost(owned: 3) == 7_000
                && PartsCatalog.utilityBayCost(owned: 4) == nil
        )
        check(
            "one bay ignores extra utilities",
            PartsCatalog.utilityModules(primary: "util_reactor", extra: ["util_armor"], bayCount: 1)
                == ["util_reactor"]
        )
        check(
            "a new bay starts empty",
            PartsCatalog.utilityModules(primary: "util_reactor", extra: [], bayCount: 3)
                == ["util_reactor", "util_none", "util_none"]
        )
        check(
            "a second bay keeps the first module",
            PartsCatalog.fitUtility(modules: ["util_reactor", "util_none"], bay: 1, partID: "util_armor")
                == ["util_reactor", "util_armor"]
        )
        check(
            "the same utility cannot fill two bays",
            PartsCatalog.fitUtility(modules: ["util_reactor", "util_none"], bay: 1, partID: "util_reactor")
                == ["util_none", "util_reactor"]
        )
        check(
            "a remembered extra bay drops copies and unowned parts",
            PartsCatalog.utilityExtras(
                saved: ["util_armor", "util_armor", "util_scanner"],
                bayCount: 3,
                owned: ["util_armor", "util_scanner"]
            ) == ["util_armor", "util_scanner"]
                && PartsCatalog.utilityExtras(saved: ["util_armor"], bayCount: 1, owned: ["util_armor"]).isEmpty
        )
        var stacked = ShipDesign.default
        stacked.loadout[.utility] = "util_reactor"
        stacked.extraUtilities = ["util_armor", "util_drone"]
        let stackedIDs = stacked.fittedUtilityParts().map(\.id)
        let stackedStats = stacked.computeStats()
        let stockStats = ShipDesign.default.computeStats()
        check(
            "fitted utilities all count at once",
            stackedIDs == ["util_reactor", "util_armor", "util_drone"]
                && stackedStats.hasRepair
                && stackedStats.armor >= stockStats.armor + 70
        )
        let afterburner = PartsCatalog.part(id: "util_afterburner")?.desc ?? ""
        let nanites = PartsCatalog.part(id: "util_drone")?.desc ?? ""
        let scanner = PartsCatalog.part(id: "util_scanner")?.desc ?? ""
        check(
            "afterburner is described as a passive flight bonus",
            afterburner.localizedCaseInsensitiveContains("thrust")
                && afterburner.localizedCaseInsensitiveContains("shift") == false
        )
        check(
            "repair nanites are described as shield regeneration",
            nanites.localizedCaseInsensitiveContains("shield")
                && nanites.localizedCaseInsensitiveContains("hull") == false
        )
        check(
            "the target scanner does not promise a longer live shot",
            scanner.localizedCaseInsensitiveContains("gun")
                && scanner.localizedCaseInsensitiveContains("highlight") == false
                && scanner.localizedCaseInsensitiveContains("extends") == false
        )

        check(
            "the next weapon bay has the same price until the rack is full",
            PartsCatalog.hardpointCost(owned: 1) == 1_500
                && PartsCatalog.hardpointCost(owned: 2) == 3_500
                && PartsCatalog.hardpointCost(owned: 3) == 7_000
                && PartsCatalog.hardpointCost(owned: 4) == nil
        )
        check(
            "one primary hardpoint ignores extra guns",
            PartsCatalog.hardpointModules(
                primary: "wpn_laser", extra: ["wpn_cannon"], count: 1, emptyID: "wpn_none"
            ) == ["wpn_laser"]
        )
        check(
            "a new primary bay starts unarmed",
            PartsCatalog.hardpointModules(
                primary: "wpn_laser", extra: [], count: 3, emptyID: "wpn_none"
            ) == ["wpn_laser", "wpn_none", "wpn_none"]
        )
        check(
            "a second primary bay keeps the first gun",
            PartsCatalog.fitHardpoint(
                modules: ["wpn_laser", "wpn_none"], bay: 1, partID: "wpn_cannon", emptyID: "wpn_none"
            ) == ["wpn_laser", "wpn_cannon"]
        )
        check(
            "the same primary cannot fill two bays",
            PartsCatalog.fitHardpoint(
                modules: ["wpn_laser", "wpn_none"], bay: 1, partID: "wpn_laser", emptyID: "wpn_none"
            ) == ["wpn_none", "wpn_laser"]
        )
        check(
            "a remembered extra gun drops copies and unowned parts",
            PartsCatalog.hardpointExtras(
                saved: ["wpn_cannon", "wpn_cannon", "wpn_rail"],
                count: 3,
                owned: ["wpn_cannon", "wpn_rail"],
                emptyID: "wpn_none"
            ) == ["wpn_cannon", "wpn_rail"]
                && PartsCatalog.hardpointExtras(
                    saved: ["wpn_cannon"], count: 1, owned: ["wpn_cannon"], emptyID: "wpn_none"
                ).isEmpty
        )
        check(
            "a second secondary bay keeps the first weapon",
            PartsCatalog.fitHardpoint(
                modules: ["sec_missiles", "sec_none"], bay: 1, partID: "sec_spread", emptyID: "sec_none"
            ) == ["sec_missiles", "sec_spread"]
                && PartsCatalog.fitHardpoint(
                    modules: ["sec_missiles", "sec_none"], bay: 1, partID: "sec_missiles", emptyID: "sec_none"
                ) == ["sec_none", "sec_missiles"]
        )
        var guns = ShipDesign.default
        guns.extraPrimaries = ["wpn_cannon"]
        guns.loadout[.secondary] = "sec_spread"
        let gunIDs = guns.fittedPrimaryParts().map(\.id)
        let secIDs = guns.fittedSecondaryParts().map(\.id)
        let gunStats = guns.computeStats()
        check(
            "fitted guns all count at once",
            gunIDs == ["wpn_laser", "wpn_cannon"]
                && secIDs == ["sec_spread"]
                && gunStats.dps > stockStats.dps + 60
                && gunStats.mass >= stockStats.mass + 9
        )
        var duplicate = ShipDesign.default
        duplicate.extraPrimaries = ["wpn_laser"]
        duplicate.extraSecondaries = ["sec_none"]
        check(
            "an extra copy of the fitted gun does not count twice",
            duplicate.fittedPrimaryParts().map(\.id) == ["wpn_laser"]
                && duplicate.fittedSecondaryParts().isEmpty
                && abs(duplicate.computeStats().mass - stockStats.mass) < 0.01
                && abs(duplicate.computeStats().dps - stockStats.dps) < 0.01
        )
        let oldJSON = #"{"name":"Old Hull","loadout":{"weapon":"wpn_cannon","secondary":"sec_none"}}"#
        let oldDesign = try? JSONDecoder().decode(ShipDesign.self, from: Data(oldJSON.utf8))
        check(
            "an older design still has one primary and one secondary",
            oldDesign?.extraPrimaries.isEmpty == true
                && oldDesign?.extraSecondaries.isEmpty == true
                && oldDesign?.extraUtilities.isEmpty == true
                && oldDesign?.loadout[.weapon] == "wpn_cannon"
                && oldDesign?.primaryModules(hardpointCount: 1) == ["wpn_cannon"]
        )

        check(
            "a stock ship meets stock opponents",
            threatTier(weapon: 1, shield: 1, engine: 1, energy: 1, primaryBays: 1, secondaryBays: 1, utilityBays: 1) == 0
        )
        check(
            "mid amplifiers and a couple of bays are tier 2",
            threatTier(weapon: 3, shield: 3, engine: 3, energy: 3, primaryBays: 2, secondaryBays: 2, utilityBays: 1) == 2
        )
        check(
            "max amplifiers and full bays are tier 4",
            threatTier(weapon: 5, shield: 5, engine: 5, energy: 5, primaryBays: 4, secondaryBays: 4, utilityBays: 4) == 4
        )
        check(
            "four guns without amplifiers are a real step up",
            threatTier(weapon: 1, shield: 1, engine: 1, energy: 1, primaryBays: 4, secondaryBays: 1, utilityBays: 1) == 2
        )
        check(
            "full amplifiers and one bay are not the ceiling",
            threatTier(weapon: 5, shield: 5, engine: 5, energy: 5, primaryBays: 1, secondaryBays: 1, utilityBays: 1) == 2
        )
        check(
            "out of range levels still resolve",
            threatTier(weapon: 0, shield: 0, engine: 0, energy: 0, primaryBays: 0, secondaryBays: 0, utilityBays: 0) == 0
                && threatTier(weapon: 9, shield: 9, engine: 9, energy: 9, primaryBays: 9, secondaryBays: 9, utilityBays: 9) == 4
        )

        let factions: [Faction] = [.pirate, .police, .militia, .alien]
        let allowedGuns: Set<String> = ["wpn_laser", "wpn_cannon", "wpn_plasma", "wpn_rail", "wpn_beam"]
        let allowedUtils: Set<String> = ["util_afterburner", "util_drone", "util_armor"]
        var kitsLegal = true
        for faction in factions {
            for tier in 0...4 {
                let fit = factionFit(faction: faction, capital: false, wingman: false, tier: tier)
                if !fit.guns.allSatisfy({ allowedGuns.contains($0) && (PartsCatalog.part(id: $0)?.damage ?? 0) > 0 }) {
                    kitsLegal = false
                }
                if !fit.utilities.allSatisfy(allowedUtils.contains) || fit.utilities.contains("util_scanner") {
                    kitsLegal = false
                }
                if fit.shieldRegenScale != 1 && abs(fit.shieldRegenScale - 1.12) > 0.001 { kitsLegal = false }
                if fit.utilities.contains("util_drone") != (abs(fit.shieldRegenScale - 1.12) < 0.001) {
                    kitsLegal = false
                }
                if fit.extraDamageScale < 0 || fit.extraDamageScale > 0.4 { kitsLegal = false }
                if fit.guns.isEmpty != (fit.extraDamageScale == 0) { kitsLegal = false }
                if tier == 0, fit != .stock { kitsLegal = false }
            }
            let trader = factionFit(faction: .trader, capital: false, wingman: false, tier: 4)
            if trader != .stock { kitsLegal = false }
        }
        check("faction guns are real catalog parts with no scanner or hull-repair kit", kitsLegal)

        let pirate0 = factionFit(faction: .pirate, capital: false, wingman: false, tier: 0)
        let pirate2 = factionFit(faction: .pirate, capital: false, wingman: false, tier: 2)
        let pirate4 = factionFit(faction: .pirate, capital: false, wingman: false, tier: 4)
        let police2 = factionFit(faction: .police, capital: false, wingman: false, tier: 2)
        let police4 = factionFit(faction: .police, capital: false, wingman: false, tier: 4)
        let vael0 = factionFit(faction: .alien, capital: false, wingman: false, tier: 0)
        let vael4 = factionFit(faction: .alien, capital: false, wingman: false, tier: 4)
        let wing0 = factionFit(faction: .militia, capital: false, wingman: true, tier: 0)
        let wing1 = factionFit(faction: .militia, capital: false, wingman: true, tier: 1)
        let wing4 = factionFit(faction: .militia, capital: false, wingman: true, tier: 4)
        let capital0 = factionFit(faction: .pirate, capital: true, wingman: false, tier: 0)
        let capital4 = factionFit(faction: .pirate, capital: true, wingman: false, tier: 4)
        check(
            "pirate tier 4 fields more guns than a stock pirate",
            pirate0.guns.isEmpty && pirate4.guns.count > pirate0.guns.count
        )
        check(
            "police shields outclass pirate shields at the same tier",
            police2.shieldScale > pirate2.shieldScale && police4.shieldScale > pirate4.shieldScale
        )
        check(
            "pirates field more guns and more speed than police",
            pirate4.guns.count > police4.guns.count && pirate4.speedScale > police4.speedScale
        )
        check(
            "vael tier 4 is hotter than a stock vael",
            vael4.guns.count > vael0.guns.count
                && vael4.damageScale > vael0.damageScale + 0.3
                && vael4.hullScale > vael0.hullScale
                && vael4.guns.contains("wpn_beam")
        )
        check(
            "traders stay a single unupgraded hull at every tier",
            (0...4).allSatisfy { factionFit(faction: .trader, capital: false, wingman: false, tier: $0) == .stock }
        )
        check(
            "a wingman stays a step behind hostiles and still carries missiles",
            wing0 == .stock && wing1 == .stock
                && wing4.guns.count < pirate4.guns.count
                && wing4.shieldScale < police4.shieldScale
                && wing4.missileBonus > 0
        )
        check(
            "a capital stays stock at tier 0 and thicker than a raider later",
            capital0 == .stock
                && capital4.hullScale > pirate4.hullScale
                && capital4.guns.count < pirate4.guns.count
                && !capital4.utilities.contains("util_afterburner")
        )
        check(
            "afterburner is a speed bonus and nanites only raise shield regen",
            pirate4.utilities.contains("util_afterburner")
                && pirate4.speedScale > 1.16
                && pirate4.utilities.contains("util_drone")
                && abs(pirate4.shieldRegenScale - 1.12) < 0.001
        )
        check(
            "a pirate missile and a pirate laser still hit the player",
            enemyShotHitsPlayer(missile: true, tracksPlayer: true, lockedOnNPC: false, ownerIsWingman: false)
                && enemyShotHitsPlayer(missile: false, tracksPlayer: false, lockedOnNPC: false, ownerIsWingman: false)
        )
        check(
            "a police laser that clips the player still hits",
            enemyShotHitsPlayer(missile: false, tracksPlayer: false, lockedOnNPC: false, ownerIsWingman: false)
        )
        check(
            "a missile locked on another ship does not clip the player",
            enemyShotHitsPlayer(missile: true, tracksPlayer: false, lockedOnNPC: true, ownerIsWingman: false) == false
        )
        check(
            "a wingman missile does not hit the player",
            enemyShotHitsPlayer(missile: true, tracksPlayer: false, lockedOnNPC: true, ownerIsWingman: true) == false
        )
        check(
            "law may not missile-lock a defense-wave capital",
            hostileMissileLockAllowed(isHostile: true, isWingman: false, defenseWave: true, forLaw: true) == false
        )
        check(
            "law may still missile-lock a normal pirate",
            hostileMissileLockAllowed(isHostile: true, isWingman: false, defenseWave: false, forLaw: true)
        )
        check(
            "a wingman may missile-lock the defense wave",
            hostileMissileLockAllowed(isHostile: true, isWingman: false, defenseWave: true, forLaw: false)
        )
        check(
            "a missile lock never picks a wingman or a civilian",
            hostileMissileLockAllowed(isHostile: true, isWingman: true, defenseWave: false, forLaw: false) == false
                && hostileMissileLockAllowed(isHostile: false, isWingman: false, defenseWave: false, forLaw: true) == false
        )
        check(
            "seven weapons still fit in the hidden hold",
            clampedSmuggleUnits(rolled: 7, unitMass: 2) == 6
                && Float(clampedSmuggleUnits(rolled: 7, unitMass: 2)) * 2 <= 12
        )
        check(
            "luxury and a small weapons run keep their rolled size",
            clampedSmuggleUnits(rolled: 7, unitMass: 1) == 7
                && clampedSmuggleUnits(rolled: 3, unitMass: 2) == 3
        )

        if failed == 0 {
            print("self-test passed")
        } else {
            print("self-test failed: \(failed)")
        }
        return failed
    }
}
