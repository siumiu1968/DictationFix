import AppKit
func runChecks() throws {
    let old: Snapshot = ["historicalaudiod": [1], "coreaudiod": [2], "corespeechd_system": [3]]
    let new: Snapshot = ["historicalaudiod": [4], "coreaudiod": [5], "corespeechd_system": [6]]
    precondition(outstanding(old, new).isEmpty)
    precondition(outstanding(old, old).count == 3)
    precondition(outstanding(old, [:]) == ["coreaudiod", "corespeechd_system"])
    precondition(outstanding(old, ["coreaudiod": [5], "corespeechd_system": [6]]).isEmpty)
    precondition(outstanding(old, ["historicalaudiod": [1], "coreaudiod": [5], "corespeechd_system": [6]]) == ["historicalaudiod"])
    var error: NSDictionary?
    precondition(makeScript()?.compileAndReturnError(&error) == true)
    let live = try snapshot()
    precondition(live["coreaudiod"]?.isEmpty == false)
    print("PID checks, AppleScript compilation and live read-only lookup passed.")
    for service in services { print(service.name, live[service.name]?.count ?? 0) }
}
