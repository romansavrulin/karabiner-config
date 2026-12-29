#!/usr/bin/env swift
import Foundation

// Keep the shortcut IDs and modifiers in sync with the Mission Control rule.
let domain = "com.apple.symbolichotkeys" as CFString
let key = "AppleSymbolicHotKeys" as CFString
let activate = URL(fileURLWithPath: "/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings")
let backup = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("Library/Application Support/karabiner-config/mission-control.plist")
// Shortcut ID, Shift variant ID, virtual key code (Up, Down, Left, Right).
let arrows = [("32", "34", 126), ("33", "35", 125), ("79", "80", 123), ("81", "82", 124)]
typealias Settings = [String: Any]

func shortcuts(_ extra: Int) -> Settings {
    var result = Settings()
    for (id, shiftID, code) in arrows {
        for shifted in [false, true] {
            let flags = 0x40000 | extra | (shifted ? 0x20000 : 0)
            result[shifted ? shiftID : id] = ["enabled": true, "value": [
                "type": "standard", "parameters": [65535, code, flags]
            ] as Settings] as Settings
        }
    }
    return result
}

let standard = shortcuts(0)
let target = shortcuts(0x180000) // Option + Command
func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

func read() -> Settings {
    guard let raw = CFPreferencesCopyAppValue(key, domain) else { return [:] }
    guard let settings = raw as? Settings else { fail("Unexpected shortcut format") }
    return settings
}

func equal(_ a: Settings, _ b: Settings) -> Bool {
    (a as NSDictionary).isEqual(b)
}

func write(_ settings: Settings) -> Bool {
    CFPreferencesSetAppValue(key, settings as CFDictionary, domain)
    return CFPreferencesAppSynchronize(domain) && equal(read(), settings)
}

func refresh() -> Bool {
    let task = Process()
    task.executableURL = activate
    task.arguments = ["-u"]
    do { try task.run() } catch { return false }
    task.waitUntilExit()
    return task.terminationStatus == 0
}

let args = Array(CommandLine.arguments.dropFirst())
let original = read()
let current = original.filter { target[$0.key] != nil }
let custom = current.keys.filter { id in
    let item = current[id] as? NSDictionary
    return item?.isEqual(standard[id]) != true && item?.isEqual(target[id]) != true
}
let ready = equal(current, target)
print(ready ? "Mission Control shortcuts are configured." : "Mission Control shortcuts differ from the profile.")
if !custom.isEmpty { print("Custom or disabled shortcut IDs:", custom.sorted()) }
if args == ["check"] { exit(ready ? 0 : 1) }

let restoring = args == ["restore"]
guard restoring || args == ["apply"] || args == ["apply", "--force"] else {
    fail("Usage: swift scripts/mission-control.swift check | apply [--force] | restore")
}
guard getuid() != 0 else { fail("Run as the logged-in user without sudo.") }
guard FileManager.default.isExecutableFile(atPath: activate.path) else {
    fail("activateSettings is unavailable. No settings changed.")
}
var next = original.filter { target[$0.key] == nil }
if restoring {
    guard let saved = NSDictionary(contentsOf: backup) as? Settings,
          saved.keys.allSatisfy({ target[$0] != nil }) else { fail("No valid backup at \(backup.path)") }
    if equal(current, saved) { print("Already restored."); exit(0) }
    guard ready else { fail("Mission Control changed since setup. Review \(backup.path) before restoring.") }
    next.merge(saved) { _, value in value }
} else {
    if ready { exit(0) }
    guard custom.isEmpty || args.contains("--force") else {
        fail("Review custom shortcuts. Use apply --force to replace them.")
    }
    try FileManager.default.createDirectory(at: backup.deletingLastPathComponent(), withIntermediateDirectories: true)
    let data = try PropertyListSerialization.data(fromPropertyList: current, format: .xml, options: 0)
    try data.write(to: backup, options: .atomic)
    print("Saved previous shortcuts to", backup.path)
    next.merge(target) { _, value in value }
}
guard equal(read(), original) else { fail("Settings changed during setup. Retry.") }
guard write(next), refresh(), equal(read(), next) else {
    let rolledBack = write(original) && refresh()
    fail(rolledBack ? "Update failed. Original settings restored." : "Update failed. Check \(backup.path)")
}
print(restoring ? "Previous shortcuts restored." : "Applied all eight shortcuts.")
