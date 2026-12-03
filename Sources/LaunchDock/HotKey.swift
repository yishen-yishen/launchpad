import Carbon
import AppKit
@MainActor final class HotKeyService {
    private var reference: EventHotKeyRef?
    private var handler: EventHandlerRef?
    private var registeredCode: UInt32?
    private var registeredModifiers: UInt32?
    var isRegistered: Bool { reference != nil }
    var action: (() -> Void)?
    func restore(defaults: UserDefaults = .standard) -> OSStatus {
        guard let code = defaults.object(forKey: "hotkeyCode") as? Int, (0...127).contains(code),
              let modifiers = defaults.object(forKey: "hotkeyModifiers") as? Int, let mask = UInt32(exactly: modifiers),
              mask & UInt32(optionKey | cmdKey | controlKey) != 0,
              let label = defaults.string(forKey: "hotkeyLabel"), !label.isEmpty else {
            clear(defaults: defaults)
            return noErr
        }
        return register(code: UInt32(code), modifiers: mask)
    }
    func configure(code: UInt32, modifiers: UInt32, label: String, defaults: UserDefaults = .standard) -> OSStatus {
        guard code <= 127, modifiers & UInt32(optionKey | cmdKey | controlKey) != 0, !label.isEmpty else { return OSStatus(paramErr) }
        let result = register(code: code, modifiers: modifiers)
        guard result == noErr else { return result }
        defaults.set(Int(code), forKey: "hotkeyCode")
        defaults.set(Int(modifiers), forKey: "hotkeyModifiers")
        defaults.set(label, forKey: "hotkeyLabel")
        return noErr
    }
    func clear(defaults: UserDefaults = .standard) {
        stop()
        for key in ["hotkeyCode", "hotkeyModifiers", "hotkeyLabel"] { defaults.removeObject(forKey: key) }
    }
    func register(code: UInt32, modifiers: UInt32) -> OSStatus {
        if isRegistered, registeredCode == code, registeredModifiers == modifiers { return noErr }
        var newRef: EventHotKeyRef?
        let result = RegisterEventHotKey(code, modifiers, EventHotKeyID(signature: 0x4c444f43, id: 1), GetApplicationEventTarget(), 0, &newRef)
        guard result == noErr else { return result }
        if handler == nil {
            var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
            let installed = InstallEventHandler(GetApplicationEventTarget(), { _, _, data in
                guard let data else { return OSStatus(eventNotHandledErr) }
                MainActor.assumeIsolated { Unmanaged<HotKeyService>.fromOpaque(data).takeUnretainedValue().action?() }; return noErr
            }, 1, &type, Unmanaged.passUnretained(self).toOpaque(), &handler)
            guard installed == noErr else { if let newRef { UnregisterEventHotKey(newRef) }; return installed }
        }
        if let reference { UnregisterEventHotKey(reference) }; reference = newRef
        registeredCode = code; registeredModifiers = modifiers
        return noErr
    }
    func stop() {
        if let reference { UnregisterEventHotKey(reference) }; if let handler { RemoveEventHandler(handler) }
        reference = nil; handler = nil; registeredCode = nil; registeredModifiers = nil
    }
}
