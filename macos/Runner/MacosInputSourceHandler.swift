import Carbon
import FlutterMacOS

/// 听写输入框聚焦时切到德语键盘布局（支持 ä/ö/ü/ß），失焦后恢复原来的输入法。
final class MacosInputSourceHandler: NSObject {
  private let channel: FlutterMethodChannel

  /// 切换前的输入法；nil 表示当前没有由本类发起的切换。
  private var previousSource: TISInputSource?
  /// 本类切换到的键盘布局标识，用于判断用户之后是否自行切换过。
  private var activatedSourceID: String?

  init(binaryMessenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(
      name: "top.echo-loop/input_source",
      binaryMessenger: binaryMessenger
    )
    super.init()
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "activateGerman":
        result(self?.activateGerman() ?? false)
      case "restore":
        result(self?.restore() ?? false)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  /// 返回是否发生切换；当前已是德语键盘布局时不切换。
  private func activateGerman() -> Bool {
    guard
      let current = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue(),
      let german = Self.germanKeyboardInputSource(),
      let germanID = Self.identifier(of: german),
      Self.identifier(of: current) != germanID,
      TISSelectInputSource(german) == noErr
    else {
      return false
    }
    previousSource = current
    activatedSourceID = germanID
    return true
  }

  private func restore() -> Bool {
    guard let previous = previousSource else { return false }
    let expectedID = activatedSourceID
    previousSource = nil
    activatedSourceID = nil
    guard
      let current = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue(),
      Self.identifier(of: current) == expectedID
    else {
      return false
    }
    return TISSelectInputSource(previous) == noErr
  }

  /// 找到系统已启用的德语键盘布局：优先标准 German，其次 SwissGerman / Austrian
  /// 等带 de / de-CH / de-AT 语言标记的键盘。
  private static func germanKeyboardInputSource() -> TISInputSource? {
    guard
      let rawList = TISCreateInputSourceList(nil, false)?.takeRetainedValue(),
      let sources = rawList as? [TISInputSource]
    else {
      return nil
    }
    var fallback: TISInputSource?
    for source in sources {
      guard
        isKeyboardLayout(source),
        isEnabled(source),
        hasGermanLanguage(source)
      else {
        continue
      }
      let identifier = identifier(of: source) ?? ""
      if identifier == "com.apple.keylayout.German" ||
        identifier.contains("German") ||
        identifier.contains("SwissGerman") ||
        identifier.contains("Austrian")
      {
        return source
      }
      if fallback == nil {
        fallback = source
      }
    }
    return fallback
  }

  private static func isKeyboardLayout(_ source: TISInputSource) -> Bool {
    guard let pointer = TISGetInputSourceProperty(
      source,
      kTISPropertyInputSourceCategory
    ) else {
      return false
    }
    let category = Unmanaged<CFString>.fromOpaque(pointer).takeUnretainedValue()
    return CFEqual(category, kTISCategoryKeyboardInputSource)
  }

  private static func isEnabled(_ source: TISInputSource) -> Bool {
    guard let pointer = TISGetInputSourceProperty(
      source,
      kTISPropertyInputSourceIsEnabled
    ) else {
      return false
    }
    let value = Unmanaged<CFBoolean>.fromOpaque(pointer).takeUnretainedValue()
    return CFBooleanGetValue(value)
  }

  private static func hasGermanLanguage(_ source: TISInputSource) -> Bool {
    guard let pointer = TISGetInputSourceProperty(
      source,
      kTISPropertyInputSourceLanguages
    ) else {
      return false
    }
    let array = Unmanaged<CFArray>.fromOpaque(pointer).takeUnretainedValue() as NSArray
    let languages = array.compactMap { $0 as? String }
    return languages.contains { language in
      language == "de" || language.hasPrefix("de-") || language.hasPrefix("de_")
    }
  }

  private static func identifier(of source: TISInputSource) -> String? {
    guard let pointer = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else {
      return nil
    }
    return Unmanaged<CFString>.fromOpaque(pointer).takeUnretainedValue() as String
  }
}
