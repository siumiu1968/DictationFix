import AppKit

let chinese = Locale.preferredLanguages.first.map { $0.hasPrefix("zh") || $0.hasPrefix("yue") } ?? false
func tr(_ zh: String, _ en: String) -> String { chinese ? zh : en }

struct Service {
    let name: String
    let owner: String
    let signal: String
    let onDemand: Bool

    var arguments: [String] { ["-u", owner, "-x", name] }
    var command: String {
        // A missing process (exit 1) is OK. Verify the actual PID transition afterwards.
        "/usr/bin/pkill -\(signal) -u \(owner) -x \(name) || [ $? -eq 1 ] || exit 2"
    }
}

let services = [
    Service(name: "historicalaudiod", owner: "root", signal: "KILL", onDemand: true),
    Service(name: "coreaudiod", owner: "_coreaudiod", signal: "TERM", onDemand: false),
    Service(name: "corespeechd_system", owner: "_corespeechd", signal: "TERM", onDemand: false)
]

typealias Snapshot = [String: Set<Int32>]

func snapshot() throws -> Snapshot {
    var state = Snapshot()
    for service in services {
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep")
        proc.arguments = service.arguments
        let pipe = Pipe()
        proc.standardOutput = pipe
        try proc.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        proc.waitUntilExit()
        guard proc.terminationReason == .exit, [0, 1].contains(proc.terminationStatus)
        else { throw RepairError.query }
        state[service.name] = Set(String(decoding: data, as: UTF8.self)
            .split(separator: "\n").compactMap { Int32($0) })
    }
    return state
}

enum RepairError: Error { case query, authorization, cancelled }

func outstanding(_ before: Snapshot, _ after: Snapshot) -> [String] {
    services.compactMap { service in
        let old = before[service.name] ?? []
        let now = after[service.name] ?? []
        if !old.isDisjoint(with: now) || (!service.onDemand && now.isEmpty) { return service.name }
        return nil
    }
}

func makeScript() -> NSAppleScript? {
    // No file paths, command-line arguments or text from the user enter the privileged script.
    let command = services.map(\.command).joined(separator: "\n")
    let prompt = tr("重新啟動聽寫及音訊服務。通話、錄音和播放會短暫中斷。",
                    "Restart Dictation and audio services. Calls, recording and playback will pause briefly.")
    return NSAppleScript(source: "do shell script \"\(command)\" with prompt \"\(prompt)\" with administrator privileges")
}

func authorizeAndRestart() throws {
    guard let script = makeScript() else { throw RepairError.authorization }
    var error: NSDictionary?
    script.executeAndReturnError(&error)
    if let error {
        if error[NSAppleScript.errorNumber] as? Int == -128 { throw RepairError.cancelled }
        throw RepairError.authorization
    }
}

func repair() throws -> [String] {
    let before = try snapshot()
    // Avoid interrupting audio if the main service cannot be identified on this OS.
    guard before["coreaudiod"]?.isEmpty == false else { throw RepairError.query }
    try authorizeAndRestart()
    var pending = [String]()
    for _ in 0..<20 {
        Thread.sleep(forTimeInterval: 0.4)
        pending = outstanding(before, try snapshot())
        if pending.isEmpty { break }
    }
    return pending
}

func show(_ title: String, _ detail: String, warning: Bool = false) {
    let alert = NSAlert()
    alert.alertStyle = warning ? .warning : .informational
    alert.messageText = title
    alert.informativeText = detail
    alert.addButton(withTitle: tr("好", "OK"))
    NSApp.activate(ignoringOtherApps: true)
    alert.runModal()
}

#if TEST
try runChecks()
#else
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
app.activate(ignoringOtherApps: true)
do {
    let pending = try repair()
    if pending.isEmpty {
        show(tr("聽寫服務已重啟", "Dictation services restarted"),
             tr("請在文字欄按聽寫鍵，試講一句。", "Press the Dictation key in a text field and try a sentence."))
    } else {
        show(tr("未能確認重啟", "Restart not confirmed"), pending.joined(separator: ", ") + "\n" +
             tr("請稍後再試。", "Try again shortly."), warning: true)
    }
} catch RepairError.cancelled {
    // Cancelling the system prompt should close the app quietly.
} catch RepairError.query {
    show(tr("無法確認音訊服務狀態", "Couldn’t check audio services"),
         tr("請檢查系統的聲音輸入設定。", "Check the sound input settings on your Mac."), warning: true)
} catch {
    show(tr("未能完成重啟", "Couldn’t complete the restart"),
         tr("請確認你有管理員權限，再試一次。", "Check that you have administrator access and try again."), warning: true)
}
#endif
