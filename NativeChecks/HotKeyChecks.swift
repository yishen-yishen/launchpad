import AppKit
import Carbon

@main struct HotKeyChecks {
    struct Failure: Error { let message: String }
    @MainActor static func require(_ value: @autoclosure () -> Bool, _ message: String) throws {
        if !value() { throw Failure(message: message) }
    }
    @MainActor static func main() {
        do { try run(); print("PASS: no default registration, explicit recording, duplicate registration, conflict preservation, saved restore, clear releases hotkey, restart stays disabled, orphan/invalid preference cleanup"); exit(0) }
        catch { print("FAIL: \(error)"); exit(1) }
    }
    @MainActor static func run() throws {
        _ = NSApplication.shared
        let suite="LaunchDock.hotkey-check.\(UUID())"
        let defaults=UserDefaults(suiteName:suite)!
        let service=HotKeyService(), blocker=HotKeyService(), restarted=HotKeyService(), probe=HotKeyService()
        defer { service.stop();blocker.stop();restarted.stop();probe.stop();defaults.removePersistentDomain(forName:suite) }
        let mask=UInt32(cmdKey | controlKey | optionKey | shiftKey)
        let code=UInt32(kVK_F20), conflicting=UInt32(kVK_F19)
        try require(service.restore(defaults:defaults)==noErr && !service.isRegistered,"Fresh install registered a default shortcut")
        try require(defaults.object(forKey:"hotkeyCode")==nil,"Default shortcut was persisted")
        let button=RecorderButton(title:"",target:nil,action:nil)
        try require(button.idleTitle.contains("未设置"),"Unset recorder does not show disabled state")
        var captured=0;button.recorded={_ in captured += 1}
        button.recording=true
        let escape=NSEvent.keyEvent(with:.keyDown,location:.zero,modifierFlags:[],timestamp:0,windowNumber:0,context:nil,characters:"\u{1b}",charactersIgnoringModifiers:"\u{1b}",isARepeat:false,keyCode:53)!
        button.keyDown(with:escape)
        try require(!button.recording && captured==0 && button.title.contains("未设置"),"Esc did not cancel recording")
        try require(service.configure(code:code,modifiers:mask,label:"Test F20",defaults:defaults)==noErr && service.isRegistered,"Explicit shortcut failed to register")
        try require(service.configure(code:code,modifiers:mask,label:"Test F20",defaults:defaults)==noErr,"Recording the same shortcut failed")
        try require(blocker.register(code:conflicting,modifiers:mask)==noErr,"Could not reserve conflict fixture")
        try require(service.configure(code:conflicting,modifiers:mask,label:"Conflicting",defaults:defaults) != noErr,"Conflicting key unexpectedly registered")
        try require(service.isRegistered && defaults.integer(forKey:"hotkeyCode")==Int(code) && defaults.string(forKey:"hotkeyLabel")=="Test F20","Failed registration discarded the old configuration")
        blocker.stop();service.stop()
        try require(restarted.restore(defaults:defaults)==noErr && restarted.isRegistered,"Saved explicit shortcut was not restored")
        restarted.clear(defaults:defaults)
        try require(!restarted.isRegistered,"Clear left the shortcut registered")
        for key in ["hotkeyCode","hotkeyModifiers","hotkeyLabel"] {try require(defaults.object(forKey:key)==nil,"Clear left saved preference \(key)")}
        try require(probe.register(code:code,modifiers:mask)==noErr,"Cleared global combination was not released")
        probe.stop()
        try require(restarted.restore(defaults:defaults)==noErr && !restarted.isRegistered,"Restart re-enabled a removed shortcut")
        defaults.set("⌥Space",forKey:"hotkeyLabel")
        try require(restarted.restore(defaults:defaults)==noErr && !restarted.isRegistered && defaults.object(forKey:"hotkeyLabel")==nil,"Orphan legacy label activated default shortcut")
        defaults.set(-1,forKey:"hotkeyCode");defaults.set(-1,forKey:"hotkeyModifiers");defaults.set("Invalid",forKey:"hotkeyLabel")
        try require(restarted.restore(defaults:defaults)==noErr && !restarted.isRegistered,"Invalid preferences should not register or trap")
    }
}
