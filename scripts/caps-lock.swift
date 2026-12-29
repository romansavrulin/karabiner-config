import IOKit.hidsystem
import Darwin

// Change the Mac's lock state directly, without posting a Caps Lock keystroke.
func check(_ result: kern_return_t) {
    if result != KERN_SUCCESS {
        fputs("Caps Lock IOKit error: \(result)\n", stderr)
        exit(1)
    }
}

func run() {
    let service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOHIDSystem"))
    guard service != 0 else { exit(1) }
    defer { IOObjectRelease(service) }
    var connection: io_connect_t = 0
    check(IOServiceOpen(service, mach_task_self_, UInt32(kIOHIDParamConnectType), &connection))
    defer { IOServiceClose(connection) }
    let selector = Int32(kIOHIDCapsLockState)
    var active = false
    check(IOHIDGetModifierLockState(connection, selector, &active))
    switch Array(CommandLine.arguments.dropFirst()) {
    case ["status"]: print(active ? "on" : "off")
    case ["toggle"]: check(IOHIDSetModifierLockState(connection, selector, !active))
    default: exit(2)
    }
}

run()
