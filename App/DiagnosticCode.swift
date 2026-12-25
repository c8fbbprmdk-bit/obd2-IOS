import Foundation

enum CodeSystem: String, CaseIterable, Identifiable {
    case engine = "Engine"
    case emissions = "Emissions"
    case electrical = "Electrical"
    case transmission = "Transmission"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .engine: return "engine.combustion"
        case .emissions: return "leaf"
        case .electrical: return "bolt.fill"
        case .transmission: return "gearshape.2"
        }
    }
}

enum CodeUrgency: String {
    case soon = "Inspect soon"
    case prompt = "Diagnose promptly"
    case urgent = "Avoid driving"
}

struct DiagnosticCode: Identifiable, Hashable {
    let code: String
    let title: String
    let system: CodeSystem
    let urgency: CodeUrgency
    let summary: String
    let likelyFix: String
    let explanation: String
    let checks: [String]
    let otherCauses: [String]
    let drivingAdvice: String

    var id: String { code }

    var shareText: String {
        """
        \(code) — \(title)

        Likely repair path: \(likelyFix)
        \(explanation)

        Checks before replacing parts:
        \(checks.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n"))

        Driving guidance: \(drivingAdvice)

        Generic OBD-II guidance from Codewise, not a confirmed diagnosis. Verify with service information for your exact vehicle.
        """
    }
}

enum CodeCatalog {
    static let popularCodes = ["P0420", "P0171", "P0300", "P0456", "P0128", "P0011"]

    static func find(_ code: String) -> DiagnosticCode? {
        let normalized = normalize(code)
        return all.first { $0.code == normalized }
    }

    static func normalize(_ input: String) -> String {
        String(input.filter { !$0.isWhitespace }).uppercased()
    }

    static func isValidCode(_ input: String) -> Bool {
        let characters = Array(normalize(input))
        return characters.count == 5
            && "PBCU".contains(characters[0])
            && "0123".contains(characters[1])
            && characters.dropFirst(2).allSatisfy { "0123456789ABCDEF".contains($0) }
    }

    static func search(_ query: String, system: CodeSystem? = nil) -> [DiagnosticCode] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let compact = normalize(trimmed)
        let words = trimmed.lowercased().split(whereSeparator: { $0.isWhitespace }).map(String.init)
        let isCodePrefix = !compact.isEmpty && compact.count <= 5
            && "PBCU".contains(compact.first!)
            && compact.dropFirst().allSatisfy { "0123456789ABCDEF".contains($0) }

        return all.filter { item in
            guard system == nil || item.system == system else { return false }
            if trimmed.isEmpty { return true }
            if isCodePrefix { return item.code.hasPrefix(compact) }
            let searchable = ([item.code, item.title, item.summary, item.likelyFix, item.system.rawValue]
                + item.otherCauses).joined(separator: " ").lowercased()
            return words.allSatisfy { searchable.contains($0) }
        }.sorted { left, right in
            let leftRank = popularCodes.firstIndex(of: left.code) ?? popularCodes.count
            let rightRank = popularCodes.firstIndex(of: right.code) ?? popularCodes.count
            return leftRank == rightRank ? left.code < right.code : leftRank < rightRank
        }
    }

    static let all: [DiagnosticCode] = {
        var codes: [DiagnosticCode] = [
            DiagnosticCode(
                code: "P0101", title: "Mass airflow sensor range / performance", system: .engine, urgency: .prompt,
                summary: "Airflow measured by the MAF sensor does not match what the engine computer expects. You may notice hesitation or rough idle.",
                likelyFix: "Repair intake leaks or service a contaminated MAF sensor.",
                explanation: "A split intake boot, loose clamp or dirty sensing element can distort airflow readings. The code alone does not prove the sensor has failed.",
                checks: ["Inspect the air filter, intake duct and clamps, especially between the MAF and throttle body.", "Check the sensor connector and wiring. If cleaning is permitted, use only MAF-specific cleaner and never touch the sensing element.", "Compare live airflow and fuel-trim data with vehicle specifications before replacing the sensor."],
                otherCauses: ["Unmetered air or a PCV leak", "Wiring or connector damage", "Restricted intake or exhaust", "Faulty MAF sensor"],
                drivingAdvice: "Arrange diagnosis soon. Avoid driving if the engine stalls, has severe hesitation or cannot maintain power safely."
            ),
            DiagnosticCode(
                code: "P0102", title: "Mass airflow circuit low input", system: .electrical, urgency: .prompt,
                summary: "The engine computer sees an unusually low signal from the mass airflow sensor.",
                likelyFix: "Restore the MAF sensor connection or repair its circuit.",
                explanation: "A disconnected plug or damaged supply, ground or signal wire can look like a failed sensor, especially after air-filter service.",
                checks: ["With the ignition off, check that the MAF connector is fully seated and its pins are clean.", "Inspect the harness for rubbing or damage near the air box.", "Have power, ground and signal tested against the wiring diagram before replacing the MAF."],
                otherCauses: ["Failed MAF sensor", "Restricted air intake", "Open circuit or poor ground"],
                drivingAdvice: "Do not keep driving if it stalls or responds unpredictably to the accelerator. Otherwise, arrange prompt diagnosis."
            ),
            DiagnosticCode(
                code: "P0113", title: "Intake air temperature circuit high input", system: .electrical, urgency: .soon,
                summary: "The intake-air temperature circuit reads high voltage, often reporting an implausibly cold temperature. It does not mean the intake air is too hot.",
                likelyFix: "Reconnect or repair the intake-air temperature sensor circuit.",
                explanation: "An unplugged sensor or open wire commonly produces this reading. On some vehicles the temperature sensor is part of the MAF assembly.",
                checks: ["Check for a disconnected intake sensor after recent intake or air-filter work.", "With a cold engine, compare intake-air temperature on a scan tool with ambient temperature.", "Test the sensor and harness using the vehicle's resistance and voltage specifications."],
                otherCauses: ["Failed temperature sensor", "Corroded connector", "Open ground or signal wire"],
                drivingAdvice: "Schedule an inspection. Stop safely if there is stalling or severe drivability trouble."
            ),
            DiagnosticCode(
                code: "P0128", title: "Coolant below regulating temperature", system: .engine, urgency: .soon,
                summary: "The engine takes too long to reach its expected operating temperature. Weak cabin heat or higher fuel use may accompany this code.",
                likelyFix: "Replace a thermostat confirmed to be stuck open.",
                explanation: "A thermostat that opens too early is a common cause, but low coolant or an inaccurate temperature sensor can give similar results.",
                checks: ["Only when the engine is completely cold, check the coolant level and look for leaks. Never open a hot cooling system.", "Compare cold coolant-temperature data with ambient temperature, then monitor warm-up.", "Check thermostat operation and cooling-fan behavior before replacing parts. Refill and bleed using the vehicle procedure."],
                otherCauses: ["Low coolant or trapped air", "Inaccurate coolant-temperature sensor", "Cooling fan running continuously"],
                drivingAdvice: "Arrange service soon. If the temperature rises abnormally, a coolant warning appears or steam is visible, stop safely and switch off."
            ),
            DiagnosticCode(
                code: "P0300", title: "Random / multiple-cylinder misfire", system: .engine, urgency: .prompt,
                summary: "The computer detects uneven combustion across multiple cylinders. Rough idle, shaking and loss of power are common symptoms.",
                likelyFix: "Repair the verified ignition, air-leak or fuel-delivery fault.",
                explanation: "Worn plugs and ignition problems are common repair paths, but a random misfire can affect several cylinders because of a shared air or fuel problem. There is no reliable single-part fix from this code alone.",
                checks: ["Save all codes and freeze-frame data. Check which cylinders misfire and under what conditions.", "Inspect spark-plug condition, service history, coil connections and intake hoses with the engine off and cool.", "Use fuel-trim data, fuel-pressure testing and, if needed, compression tests to separate ignition, mixture and mechanical faults."],
                otherCauses: ["Worn spark plugs or faulty coils", "Vacuum leak or low fuel pressure", "Injector faults", "Low compression or incorrect valve timing"],
                drivingAdvice: "A flashing check-engine light or strong shaking can mean catalyst-damaging misfire. Pull over safely, switch off and arrange assistance rather than continuing to drive."
            ),
            DiagnosticCode(
                code: "P0325", title: "Knock sensor 1 circuit malfunction", system: .electrical, urgency: .prompt,
                summary: "The computer detects a problem with the knock-sensor circuit for bank 1 or the single sensor.",
                likelyFix: "Repair the knock-sensor wiring or replace a sensor that fails testing.",
                explanation: "The code is a circuit fault, not proof that the engine is knocking. Wiring, connector condition and correct sensor mounting matter.",
                checks: ["Inspect accessible knock-sensor wiring and connectors for corrosion, oil or rodent damage.", "Check for vehicle-specific service bulletins and the correct diagnostic procedure.", "Have the circuit and sensor tested before removal; some sensors require substantial engine disassembly."],
                otherCauses: ["Failed knock sensor", "Incorrect sensor torque or installation", "Open or shorted wiring"],
                drivingAdvice: "Avoid heavy loads and hard acceleration until diagnosed. Stop if you hear pronounced knocking or see an oil-pressure or temperature warning."
            ),
            DiagnosticCode(
                code: "P0335", title: "Crankshaft position sensor A circuit", system: .electrical, urgency: .prompt,
                summary: "The computer is missing a valid crankshaft position signal. The engine may stall or fail to start.",
                likelyFix: "Repair the crank-sensor circuit or replace a confirmed faulty sensor.",
                explanation: "A lost crank signal can come from the sensor, its wiring or the signal wheel. Testing is needed before selecting a part.",
                checks: ["Record whether the problem occurs cold, hot or during cranking, and note related codes.", "Inspect the crank-sensor harness and connector for heat damage, corrosion or chafing.", "Have cranking RPM, sensor supply and the signal waveform checked; inspect timing or the reluctor if indicated."],
                otherCauses: ["Damaged reluctor wheel", "Poor supply voltage", "Mechanical timing fault", "Intermittent wiring fault"],
                drivingAdvice: "If the engine stalls or cuts out, do not continue driving; arrange assistance. A restart does not prove the fault is gone."
            ),
            DiagnosticCode(
                code: "P0340", title: "Camshaft position sensor A circuit", system: .electrical, urgency: .prompt,
                summary: "The computer detects a camshaft-position circuit problem on bank 1 or the single bank. Starting may take longer or the engine may stall.",
                likelyFix: "Repair the cam-sensor circuit or replace a sensor confirmed faulty.",
                explanation: "A sensor code can be caused by wiring, low voltage or mechanical timing. Do not assume the named sensor needs replacing.",
                checks: ["Check battery condition and record related crankshaft or timing codes.", "Inspect the sensor connector and harness with the engine off.", "Have sensor power, ground and waveform checked against crankshaft timing using vehicle-specific information."],
                otherCauses: ["Damaged wiring or connector", "Low cranking voltage", "Timing-chain or belt problems", "Failed camshaft sensor"],
                drivingAdvice: "Arrange prompt diagnosis. Do not drive a vehicle that stalls, runs severely rough or makes new timing-chain noises."
            ),
            DiagnosticCode(
                code: "P0401", title: "Insufficient exhaust-gas recirculation", system: .emissions, urgency: .soon,
                summary: "The expected exhaust-gas recirculation flow is too low when the EGR system is commanded on.",
                likelyFix: "Clear confirmed EGR passage restrictions or repair EGR control.",
                explanation: "Carbon-blocked passages are one common cause. Replacing the valve will not fix a blocked passage, vacuum fault or inaccurate flow sensor.",
                checks: ["Identify the vehicle's EGR design and inspect accessible hoses, wiring and connectors.", "Use an appropriate scan tool to compare commanded EGR operation with actual flow or sensor response.", "If restricted, service the valve and passages using the manufacturer's procedure; test control and feedback before replacing parts."],
                otherCauses: ["Stuck EGR valve", "Vacuum-control fault", "Faulty EGR flow or pressure sensor", "Blocked cooler or passages"],
                drivingAdvice: "Schedule service soon and avoid heavy loads if the engine pings. Stop for severe rough running or overheating."
            ),
            DiagnosticCode(
                code: "P0440", title: "Evaporative-emissions system malfunction", system: .emissions, urgency: .soon,
                summary: "The EVAP system, which contains fuel vapor, did not pass its self-test. This broad code does not identify a specific leak or part.",
                likelyFix: "Restore a leaking fuel-cap seal or repair the verified EVAP fault.",
                explanation: "The cap is a simple first check, not a guaranteed fix. Hoses, valves and canisters require testing if the cap is sound.",
                checks: ["With the engine off, inspect the fuel cap and seal if fitted; follow the owner's instructions for capless systems.", "Look for damaged vapor hoses without disturbing fuel lines.", "Have an EVAP-rated smoke test and purge/vent operation checks performed if the fault returns."],
                otherCauses: ["EVAP hose or canister leak", "Purge or vent valve fault", "Fuel-tank pressure sensor fault"],
                drivingAdvice: "If the vehicle runs normally and there is no fuel odor or leak, arrange service soon. Strong fuel odor or visible fuel calls for stopping safely, shutting off and keeping ignition sources away."
            ),
            DiagnosticCode(
                code: "P0441", title: "Incorrect evaporative purge flow", system: .emissions, urgency: .soon,
                summary: "Fuel-vapor purge flow does not match what the computer expects. Hard starting after refueling can occur with a leaking purge valve.",
                likelyFix: "Replace a purge valve only if it fails sealing or flow tests.",
                explanation: "A valve stuck open can pull vapor into the engine at the wrong time. A blockage or control fault can instead prevent flow.",
                checks: ["Note any hard starting after refueling and record related EVAP or mixture codes.", "Inspect purge hoses and the electrical connector with the engine off.", "Have the purge valve tested for sealing when closed and correct flow when commanded; check the remaining EVAP system if it passes."],
                otherCauses: ["Blocked or disconnected purge hose", "Vent-system restriction", "EVAP pressure sensor fault", "Purge-valve control circuit fault"],
                drivingAdvice: "Arrange service soon. Stop safely for strong fuel odor, visible fuel leakage or stalling. Avoid topping off the fuel tank."
            ),
            DiagnosticCode(
                code: "P0446", title: "EVAP vent control circuit malfunction", system: .emissions, urgency: .soon,
                summary: "The computer detects a fault in the evaporative-emissions vent-control circuit. The exact diagnostic criteria vary by vehicle.",
                likelyFix: "Repair the vent-valve circuit or replace a confirmed faulty valve.",
                explanation: "A damaged connector or valve coil can prevent vent control. Some vehicle procedures also check for a restricted vent path.",
                checks: ["Inspect the vent-valve connector, wiring and relevant fuse using the service information.", "Check the vent filter and hoses for dirt, damage or restriction.", "Have the circuit tested and the valve commanded with a scan tool before replacing the valve or canister."],
                otherCauses: ["Open or shorted vent-valve wiring", "Stuck vent valve", "Blocked vent filter", "Canister or hose damage"],
                drivingAdvice: "Arrange inspection soon. Stop for fuel odor or leakage. Do not force extra fuel into a tank that repeatedly shuts off the pump."
            ),
            DiagnosticCode(
                code: "P0016", title: "Crank / cam position correlation", system: .engine, urgency: .urgent,
                summary: "Crankshaft and camshaft timing do not agree on bank 1, sensor A. A mechanical timing problem is possible.",
                likelyFix: "Correct a verified timing or variable-valve-timing fault.",
                explanation: "A stretched or slipped chain, belt problem or sticking cam phaser can cause this code. Replacing position sensors without checking timing may miss a serious fault.",
                checks: ["With the engine off, check oil level and service history. Do not run an engine with an oil-pressure warning.", "Record any rattling, recent timing work and related camshaft or oil-control codes.", "Have a technician compare crank/cam signals and verify oil-control operation and mechanical timing before further driving."],
                otherCauses: ["Stretched chain or failed tensioner", "Slipped timing belt", "Cam phaser or oil-control fault", "Sensor, wiring or reluctor fault"],
                drivingAdvice: "Avoid driving until assessed, particularly with rattling, rough running or hard starting. If timing has slipped, continued running can cause major engine damage; arrange assistance."
            ),
            DiagnosticCode(
                code: "P0507", title: "Idle speed higher than expected", system: .engine, urgency: .prompt,
                summary: "The engine is idling above its commanded speed. Extra intake air or an idle-control problem may be responsible.",
                likelyFix: "Repair an intake leak or service and relearn the throttle as specified.",
                explanation: "Unmetered air, PCV faults and throttle deposits can upset idle control. Some vehicles need an idle relearn after battery or throttle work.",
                checks: ["Inspect intake, PCV and vacuum hoses for splits or disconnected fittings.", "Check for recent battery replacement, throttle cleaning or intake work and consult the required relearn procedure.", "Have intake leaks and throttle/idle-control operation tested. Do not force an electronic throttle plate open."],
                otherCauses: ["PCV valve fault", "Dirty or sticking throttle body", "Idle-air-control fault where fitted", "Missing idle relearn"],
                drivingAdvice: "An unexpectedly high idle can make the vehicle move more strongly when in gear. Do not drive if speed control is unpredictable; arrange diagnosis."
            ),
            DiagnosticCode(
                code: "P0562", title: "System voltage low", system: .electrical, urgency: .prompt,
                summary: "A control module saw supply voltage below its expected range. Weak starting, battery warnings or several unrelated codes may occur.",
                likelyFix: "Restore battery connections or repair a confirmed charging-system fault.",
                explanation: "A weak battery, corroded connection or charging fault can lower voltage. Testing the whole system avoids replacing a good alternator or battery.",
                checks: ["With the engine off, inspect battery terminals, grounds and the visible drive belt. Keep clear of belts and electric fans.", "Have the battery load-tested and charging output checked under load using vehicle-specific specifications.", "Check voltage drop across power and ground connections. Never disconnect a battery while the engine is running."],
                otherCauses: ["Weak or discharged battery", "Alternator or charging-control fault", "Loose belt", "High-resistance power or ground connection"],
                drivingAdvice: "A charging fault can lead to a stall and loss of powered assistance. If the battery warning stays on, lights dim or systems fail, pull over safely and arrange help."
            ),
            DiagnosticCode(
                code: "P0700", title: "Transmission control system fault", system: .transmission, urgency: .prompt,
                summary: "The transmission controller has requested the check-engine light. This code is a notification, not the underlying transmission diagnosis.",
                likelyFix: "Read the transmission controller's codes before choosing a repair.",
                explanation: "There is no responsible single-part recommendation for P0700. A basic code reader may not show the additional codes needed to identify the fault.",
                checks: ["Use a scan tool that can access the transmission control module, not just generic engine codes.", "Save transmission codes and freeze-frame data before clearing anything.", "Follow the specific transmission-code tests, checking for leaks and fluid level only by the vehicle's prescribed procedure."],
                otherCauses: ["Transmission sensor or solenoid fault", "Wiring or supply-voltage issue", "Hydraulic or internal mechanical problem"],
                drivingAdvice: "If shifting is harsh, gears slip, a temperature warning appears or limp mode makes driving unsafe, stop and arrange assistance. Continued driving can worsen damage."
            ),
            DiagnosticCode(
                code: "P0715", title: "Input / turbine speed sensor A circuit", system: .transmission, urgency: .prompt,
                summary: "The transmission controller is not receiving the expected input-speed signal. Shifting or limp-mode operation may be affected.",
                likelyFix: "Repair the input-speed sensor circuit or replace a tested faulty sensor.",
                explanation: "Wiring faults and connector contamination can imitate sensor failure. On some transmissions the sensor is inside a larger internal assembly.",
                checks: ["Read all transmission-specific codes and note when shifting changes.", "Inspect accessible transmission wiring and connectors for damage or fluid intrusion.", "Compare input and output speed data and test the sensor circuit using the service procedure before replacing parts."],
                otherCauses: ["Failed speed sensor", "Damaged internal harness", "Tone-wheel damage", "Transmission control fault"],
                drivingAdvice: "Avoid driving with slipping, severe shifts or unsafe limp mode. Arrange prompt transmission diagnosis."
            ),
            DiagnosticCode(
                code: "P0720", title: "Output speed sensor circuit", system: .transmission, urgency: .prompt,
                summary: "The transmission controller detects a fault in the output-speed sensor circuit. Shift timing or the speedometer may be affected.",
                likelyFix: "Repair the output-speed sensor wiring or replace a confirmed failed sensor.",
                explanation: "The output-speed reading must be checked along with wiring and the signal target. The sensor may not be externally serviceable on every vehicle.",
                checks: ["Read related transmission and vehicle-speed codes.", "Inspect accessible sensor wiring and connectors for chafing, corrosion or fluid intrusion.", "Compare scan-tool speed data and test the circuit and signal according to the vehicle's transmission procedure."],
                otherCauses: ["Failed output-speed sensor", "Open or shorted harness", "Damaged signal wheel", "Internal transmission or controller fault"],
                drivingAdvice: "Do not drive if shifting is severe, speed indication is unreliable or limp mode makes travel unsafe. Arrange prompt inspection."
            ),
            DiagnosticCode(
                code: "P0741", title: "Torque-converter clutch performance / stuck off", system: .transmission, urgency: .prompt,
                summary: "The torque-converter clutch is not locking as expected. Engine speed may stay high at cruising speed or transmission temperature may rise.",
                likelyFix: "Repair the confirmed converter-clutch hydraulic or control fault.",
                explanation: "Fluid problems, a control solenoid, valve-body wear or the converter itself can cause excess slip. The code alone cannot choose between these repairs.",
                checks: ["Check for leaks and review fluid service history. Fluid level and condition must be checked by the vehicle-specific procedure.", "Have commanded lockup, clutch slip and transmission temperature evaluated with a capable scan tool.", "Test solenoid operation and hydraulic control before approving a converter or transmission replacement."],
                otherCauses: ["Low or degraded transmission fluid", "Lockup solenoid or valve-body fault", "Worn torque-converter clutch", "Internal pressure leakage"],
                drivingAdvice: "Avoid towing, heavy loads and extended driving until diagnosed. Stop for overheating, slipping or severe shudder."
            ),
            DiagnosticCode(
                code: "P2101", title: "Throttle actuator A range / performance", system: .engine, urgency: .prompt,
                summary: "Actual electronic-throttle movement does not match the requested movement. Reduced-power mode or poor accelerator response may result.",
                likelyFix: "Repair throttle wiring or service a confirmed sticking or failed throttle body.",
                explanation: "Low voltage, connector faults and binding can all affect the electronic throttle. A throttle assembly should not be replaced without testing.",
                checks: ["Record related throttle, pedal-position and low-voltage codes before clearing.", "With the ignition off, inspect the throttle connector and intake duct. Do not force the throttle plate.", "Have commanded versus actual throttle position and circuit integrity checked, then perform any required relearn after a verified repair."],
                otherCauses: ["Throttle actuator failure", "Harness or connector fault", "Throttle deposits or binding", "Low supply voltage"],
                drivingAdvice: "If acceleration is unpredictable, the engine stalls or reduced power prevents safe travel, stop safely and arrange assistance."
            )
        ]

        codes += [leanCode("P0171", bank: 1), leanCode("P0174", bank: 2)]
        codes += [richCode("P0172", bank: 1), richCode("P0175", bank: 2)]
        codes += (1...8).map { misfireCode(cylinder: $0) }
        codes += [catalystCode("P0420", bank: 1), catalystCode("P0430", bank: 2)]
        codes += [evapLeakCode("P0442", size: "Small"), evapLeakCode("P0455", size: "Large"), evapLeakCode("P0456", size: "Very small")]
        codes += [timingCode("P0011", cam: "A", description: "intake"), timingCode("P0014", cam: "B", description: "exhaust")]
        codes += [oxygenHeaterCode("P0135", bank: 1, sensor: 1), oxygenHeaterCode("P0141", bank: 1, sensor: 2), oxygenHeaterCode("P0155", bank: 2, sensor: 1), oxygenHeaterCode("P0161", bank: 2, sensor: 2)]
        return codes.sorted { $0.code < $1.code }
    }()

    private static func leanCode(_ code: String, bank: Int) -> DiagnosticCode {
        DiagnosticCode(
            code: code, title: "System too lean · Bank \(bank)", system: .engine, urgency: .prompt,
            summary: "The computer is adding more fuel than expected to correct an air/fuel mixture with too much air or too little fuel on bank \(bank). Rough idle or hesitation may occur.",
            likelyFix: "Find and repair an intake, vacuum or PCV leak.",
            explanation: "Unmetered air is a common cause, especially when fuel trims are high at idle. Fuel delivery and airflow measurement must also be checked. Bank 1 contains cylinder 1; consult vehicle information for bank locations.",
            checks: ["Inspect intake boots, vacuum hoses and PCV plumbing for cracks, loose fittings or disconnected lines.", "Compare fuel trims at idle and at higher RPM. Have an intake smoke test performed if a leak is suspected; do not spray flammable fluids around the engine.", "If no air leak is found, test fuel pressure and MAF accuracy and check for exhaust leaks ahead of the oxygen sensor."],
            otherCauses: ["Low fuel pressure or restricted injector", "Contaminated MAF sensor", "Upstream exhaust leak", "Biased air/fuel sensor"],
            drivingAdvice: "Arrange prompt diagnosis. A flashing light, severe misfire, stalling or major power loss means stop safely and arrange assistance."
        )
    }

    private static func richCode(_ code: String, bank: Int) -> DiagnosticCode {
        DiagnosticCode(
            code: code, title: "System too rich · Bank \(bank)", system: .engine, urgency: .prompt,
            summary: "The computer is removing more fuel than expected to correct an overly rich mixture on bank \(bank). Poor fuel economy, rough running or fuel odor may occur.",
            likelyFix: "Correct verified excess fueling or an inaccurate airflow reading.",
            explanation: "A leaking injector, excess fuel pressure or incorrect sensor data can all make the mixture rich. Fuel-trim and pressure tests are needed to identify the repair.",
            checks: ["Record fuel trims, coolant-temperature readings and related sensor or misfire codes.", "Inspect the air filter and intake, and check MAF data against vehicle specifications.", "Have fuel pressure, injector leakage and purge-valve sealing checked before replacing sensors."],
            otherCauses: ["Leaking injector or excessive fuel pressure", "Incorrect MAF or temperature reading", "Purge valve stuck open", "Restricted air intake"],
            drivingAdvice: "Avoid extended driving with rough running. For flashing engine lights, strong fuel odor or visible fuel leakage, stop safely, shut off and arrange assistance."
        )
    }

    private static func misfireCode(cylinder: Int) -> DiagnosticCode {
        DiagnosticCode(
            code: "P030\(cylinder)", title: "Cylinder \(cylinder) misfire detected", system: .engine, urgency: .prompt,
            summary: "Cylinder \(cylinder) is not contributing power consistently. Shaking, rough idle and hesitation are common symptoms.",
            likelyFix: "Replace the cylinder's spark plug or ignition coil if testing confirms failure.",
            explanation: "Ignition faults are a common starting point, but the injector or compression may be responsible. Cylinder numbering varies by engine; verify the location before any work.",
            checks: ["Save all codes and freeze-frame data, and confirm the manufacturer's cylinder numbering.", "With the engine off and cool, inspect the plug, coil boot and connector for wear, oil or moisture.", "A technician can compare ignition components between cylinders where appropriate. If the misfire stays on cylinder \(cylinder), test injector operation and compression."],
            otherCauses: ["Injector or injector-wiring fault", "Localized intake leak", "Low compression or valve damage", "Oil or coolant entering the cylinder"],
            drivingAdvice: "If the check-engine light flashes or the engine shakes strongly, pull over safely, switch off and arrange assistance. Continuing can overheat the catalytic converter."
        )
    }

    private static func catalystCode(_ code: String, bank: Int) -> DiagnosticCode {
        DiagnosticCode(
            code: code, title: "Catalyst efficiency below threshold · Bank \(bank)", system: .emissions, urgency: .soon,
            summary: "The computer's catalyst monitor indicates that the catalytic converter on bank \(bank) is not cleaning exhaust as effectively as expected.",
            likelyFix: "Replace the catalytic converter only after confirming it is worn.",
            explanation: "A degraded converter is a common repair, but exhaust leaks, sensor issues and engine-running faults must be ruled out. Fix an underlying misfire or oil-burning problem first so a new converter is not damaged.",
            checks: ["Address misfire, fuel-trim and oxygen-sensor codes first. Check for excessive oil or coolant consumption.", "Inspect for exhaust leaks near the manifold, converter and sensor connections with the exhaust cool.", "Have upstream/downstream sensor data and catalyst performance checked using the vehicle procedure before approving a compliant replacement converter."],
            otherCauses: ["Exhaust leak", "Oxygen-sensor or wiring fault", "Misfire or incorrect fuel mixture", "Oil or coolant contamination"],
            drivingAdvice: "If the light is steady and the vehicle runs normally, schedule diagnosis soon. A flashing light, severe power loss or a glowing-hot exhaust means stop safely; park away from dry grass and other combustibles."
        )
    }

    private static func evapLeakCode(_ code: String, size: String) -> DiagnosticCode {
        DiagnosticCode(
            code: code, title: "\(size) evaporative-emissions leak", system: .emissions, urgency: .soon,
            summary: "The EVAP system detected a \(size.lowercased()) fuel-vapor leak\(code == "P0455" ? " or could not establish expected purge flow" : ""). This is not a measurement of a liquid fuel leak.",
            likelyFix: "Reseal a loose fuel cap or replace its damaged seal, if fitted.",
            explanation: "The cap is the easiest first check, not a confirmed diagnosis. If it seals correctly, testing is needed to locate a hose, valve, canister or filler-neck leak.",
            checks: ["With the engine off, inspect the cap seal and filler opening. Refit according to the owner's manual; use the specified procedure for capless systems.", "Inspect accessible EVAP hoses for cracks or disconnections. Do not top off the fuel tank.", "If the fault returns, have an EVAP-rated, low-pressure smoke test and purge/vent sealing tests performed. Never use flame or improvised pressure testing."],
            otherCauses: ["Cracked vapor hose or filler neck", "Purge or vent valve not sealing", "Damaged charcoal canister", "Fuel-tank seal leak"],
            drivingAdvice: "Arrange inspection if the vehicle runs normally and there is no fuel odor. Strong fuel odor or visible leakage means stop safely, shut off, keep ignition sources away and arrange assistance."
        )
    }

    private static func timingCode(_ code: String, cam: String, description: String) -> DiagnosticCode {
        DiagnosticCode(
            code: code, title: "Camshaft \(cam) timing over-advanced · Bank 1", system: .engine, urgency: .prompt,
            summary: "The bank 1 \(description) camshaft remains more advanced than commanded or does not meet timing performance expectations. Confirm camshaft naming in the vehicle's service information.",
            likelyFix: "Correct engine-oil problems or repair a tested faulty VVT oil-control valve.",
            explanation: "Variable valve timing relies on the correct oil level, viscosity and pressure. A sticking oil-control valve is another repair path; a mechanical timing fault must not be overlooked.",
            checks: ["Check oil level with the engine off and follow the owner's checking procedure. Confirm the correct oil grade and service interval.", "Inspect the oil-control valve connector and record related timing or oil-pressure codes.", "Have commanded versus actual cam timing, oil pressure and valve operation tested before replacing the solenoid or opening the timing system."],
            otherCauses: ["Low, dirty or incorrect engine oil", "Blocked oil passage or sticking VVT valve", "Failed cam phaser", "Timing-chain or tensioner wear"],
            drivingAdvice: "Arrange prompt diagnosis and avoid hard acceleration. For oil-pressure warnings, rattling, stalling or severe rough running, switch off safely and arrange assistance."
        )
    }

    private static func oxygenHeaterCode(_ code: String, bank: Int, sensor: Int) -> DiagnosticCode {
        DiagnosticCode(
            code: code, title: "Oxygen-sensor heater circuit · B\(bank) S\(sensor)", system: .emissions, urgency: .soon,
            summary: "The heater circuit for bank \(bank), sensor \(sensor) has failed its test. Sensor \(sensor) is \(sensor == 1 ? "upstream of" : "downstream of") the catalytic converter.",
            likelyFix: "Replace the oxygen sensor if its heater fails testing and the supply circuit is sound.",
            explanation: "A failed internal heater is a common repair, but a blown fuse or exhaust-damaged wiring can cause the same code. Bank 1 contains cylinder 1; verify the exact sensor location.",
            checks: ["Let the exhaust cool completely, then inspect the sensor harness for melting, rubbing or connector corrosion.", "Check heater power, control and any shared fuse using the vehicle's wiring diagram. Multiple heater codes may share a supply fault.", "Test heater resistance by the service procedure. Use the correct direct-fit sensor only after the circuit checks pass."],
            otherCauses: ["Blown heater fuse", "Heat-damaged wiring", "Connector or control-circuit fault", "Incorrect replacement sensor"],
            drivingAdvice: "If this is the only fault and the vehicle runs normally, schedule service soon. Diagnose any rough running or flashing engine light immediately."
        )
    }
}
