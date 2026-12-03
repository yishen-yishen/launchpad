import AppKit
import SwiftUI
import LaunchDockCore
import Carbon

struct ShortcutRecorder: NSViewRepresentable {
    @Binding var label: String
    var service: HotKeyService
    var failure: (String) -> Void
    func makeNSView(context: Context) -> RecorderButton {
        let button = RecorderButton(title: "", target: nil, action: nil)
        button.shortcutLabel = label
        button.title = button.idleTitle
        button.recorded = { event in
            var modifiers: UInt32 = 0
            if event.modifierFlags.contains(.option) { modifiers |= UInt32(optionKey) }
            if event.modifierFlags.contains(.command) { modifiers |= UInt32(cmdKey) }
            if event.modifierFlags.contains(.control) { modifiers |= UInt32(controlKey) }
            if event.modifierFlags.contains(.shift) { modifiers |= UInt32(shiftKey) }
            guard modifiers & UInt32(optionKey | cmdKey | controlKey) != 0 else { failure("快捷键须包含 Option、Command 或 Control"); return }
            let recordedLabel = event.modifierFlags.symbols + (event.charactersIgnoringModifiers ?? "").uppercased()
            if service.configure(code: UInt32(event.keyCode), modifiers: modifiers, label: recordedLabel) == noErr {
                label = recordedLabel
            } else { failure("快捷键注册失败，已保留原配置") }
        }
        return button
    }
    func updateNSView(_ button: RecorderButton, context: Context) {
        if button.shortcutLabel != label { button.recording = false }
        button.shortcutLabel = label
        if !button.recording { button.title = button.idleTitle }
    }
}
final class RecorderButton: NSButton {
    var recorded: ((NSEvent) -> Void)?
    var recording = false
    var shortcutLabel = ""
    var idleTitle: String { shortcutLabel.isEmpty ? "快捷键：未设置（点击录制）" : "快捷键：\(shortcutLabel)（点击录制）" }
    override var acceptsFirstResponder: Bool { true }
    override func mouseDown(with event: NSEvent) { recording = true; title = "请按组合键，Esc 取消"; window?.makeFirstResponder(self) }
    override func keyDown(with event: NSEvent) {
        guard recording else { super.keyDown(with: event); return }
        recording = false
        if event.keyCode != 53 { recorded?(event) }
        title = idleTitle; window?.makeFirstResponder(nil)
    }
}
extension NSEvent.ModifierFlags {
    var symbols: String { (contains(.control) ? "⌃" : "") + (contains(.option) ? "⌥" : "") + (contains(.shift) ? "⇧" : "") + (contains(.command) ? "⌘" : "") }
}

