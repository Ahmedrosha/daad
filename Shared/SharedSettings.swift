import Foundation

/// Every on/off option shown in the app's Settings screen and read by the keyboard.
enum DaadSetting: String, CaseIterable {
    case numberRow       // صف الأرقام
    case arabicDigits    // ١٢٣ بدل 123 في الكيبورد العربي
    case autoCapitalize  // حرف كابيتال أول الجملة
    case quickPeriod     // ضغطتين على المسافة = نقطة
    case keySound        // صوت الضغط
    case haptics         // اهتزاز الضغط
    case keyPopups       // معاينة الحرف
    case rtlMark         // علامة اتجاه مخفية أول النص العربي
    case suggestions     // شريط الاقتراحات
    case autocorrect     // التصحيح التلقائي (قديم: اتقسم على الكيبوردات التلاتة)
    case autocorrectArabic   // التصحيح التلقائي للكلمات العربي (في أي كيبورد)
    case autocorrectEnglish  // التصحيح التلقائي للكلمات الإنجليزي (في أي كيبورد)
    case glideTyping     // الكتابة بالسحب
    case blockOffensive  // منع الكلمات البذيئة من الاقتراحات
    case emojiSuggestions // اقتراح إيموجي
    case arrowRow        // صف أسهم تحريك المؤشر
    case franco          // فرانكو ← عربي
    case swipeUpSymbols  // رموز بالسحب لفوق على الحروف
    case harakatOnHold   // التشكيل بالضغط المطوّل
    case splitLandscape  // كيبورد مقسوم في الوضع العرضي
    case dualSymbols     // الرموز بالسحب لفوق في كيبورد (ع+En)
    case autoLanguage    // يختار اللغة حسب الكلمة اللي قبل المؤشر

    var defaultValue: Bool {
        switch self {
        case .rtlMark, .autocorrect, .autocorrectArabic, .autocorrectEnglish, .arrowRow: return false
        default: return true
        }
    }
}

enum DaadLanguage: String {
    case arabic = "ar"
    case english = "en"

    var toggled: DaadLanguage { self == .arabic ? .english : .arabic }
    var displayName: String { self == .arabic ? "العربية" : "English" }
}

/// The keyboards you switch between: Arabic, English, or both at once (Arabic keys, English by flicking down).
enum InputMode: String, CaseIterable {
    case arabic = "ar"
    case english = "en"
    case dual = "dual"

    /// The language the keys are laid out in.
    var language: DaadLanguage { self == .english ? .english : .arabic }

    /// Label on the language button in the bar.
    var shortLabel: String {
        switch self {
        case .arabic: return "ع"
        case .english: return "En"
        case .dual: return "ع+En"
        }
    }

    var displayName: String {
        switch self {
        case .arabic: return "العربية"
        case .english: return "English"
        case .dual: return "العربية + English"
        }
    }

    /// The next (or previous) mode among the enabled ones, in the order Arabic → English → both.
    func step(_ forward: Bool, enabled: [InputMode]) -> InputMode {
        let order = InputMode.allCases.filter { enabled.contains($0) || $0 == self }
        guard let i = order.firstIndex(of: self), order.count > 1 else { return self }
        return order[(i + (forward ? 1 : order.count - 1)) % order.count]
    }
}

/// How the two letters sit on a key of the both-languages keyboard.
enum DualLook: String, CaseIterable {
    /// Arabic big (tap), English smaller in the top-left (flick down).
    case arabicBig = "a"
    /// English big (tap), Arabic smaller in the bottom-right (flick down).
    case englishBig = "b"
    /// Same size in the corners: English top-left (tap), Arabic bottom-right (flick down).
    case corners = "c"
    /// Follows what you type: the language of the last letter before the cursor is big and typed by
    /// a tap; with no letter yet, both sit in the corners. A flick down types the other language and
    /// makes it the big one from then on.
    case automatic = "d"
    /// Used by `automatic` while typing Arabic: Arabic big at the top (tap), English smaller at the bottom.
    case arabicTop = "e"

    /// Whether a tap types the English letter.
    var tapsEnglish: Bool {
        switch self {
        case .arabicBig, .arabicTop: return false
        case .englishBig, .corners, .automatic: return true
        }
    }

    /// The look to draw, given the language of the last letter before the cursor (for `automatic`).
    func resolved(lastLetter: DaadLanguage?) -> DualLook {
        guard self == .automatic else { return self }
        switch lastLetter {
        // The language you're typing always sits on top.
        case .arabic: return .arabicTop
        case .english: return .englishBig
        case nil: return .corners
        }
    }
}

/// Buttons in the bar above the keys (besides hide and language, which stay put on the left).
enum BarItem: String, CaseIterable {
    case emoji, calculator, gif, clipboard, paste, arrows, copyAll, deleteAll, tools

    var arabicTitle: String {
        switch self {
        case .emoji: return "إيموجي"
        case .calculator: return "آلة حاسبة"
        case .gif: return "GIF"
        case .clipboard: return "الحافظة"
        case .paste: return "لصق"
        case .arrows: return "صف الأسهم"
        case .copyAll: return "نسخ الكل"
        case .deleteAll: return "مسح الكل"
        case .tools: return "كل الأدوات"
        }
    }

    var englishTitle: String {
        switch self {
        case .emoji: return "Emoji"
        case .calculator: return "Calculator"
        case .gif: return "GIF"
        case .clipboard: return "Clipboard"
        case .paste: return "Paste"
        case .arrows: return "Arrow row"
        case .copyAll: return "Copy all"
        case .deleteAll: return "Delete all"
        case .tools: return "All tools"
        }
    }

    /// SF Symbol for the button (nil: drawn specially, like GIF and the calculator).
    var symbol: String? {
        switch self {
        case .emoji: return "face.smiling"
        case .calculator, .gif: return nil
        case .clipboard: return "list.bullet.clipboard"
        case .paste: return "doc.on.clipboard"
        case .arrows: return "arrow.up.and.down.and.arrow.left.and.right"
        case .copyAll: return "doc.on.doc.fill"
        case .deleteAll: return "trash"
        case .tools: return "square.grid.2x2"
        }
    }
}

/// Settings shared between the app and the keyboard through the App Group.
final class SharedSettings {
    static let appGroupID = "group.com.daad.keyboard"
    static let store: UserDefaults? = UserDefaults(suiteName: appGroupID)
    static let shared = SharedSettings()

    private let defaults: UserDefaults

    private init() {
        defaults = SharedSettings.store ?? .standard
        var initial: [String: Any] = [:]
        for setting in DaadSetting.allCases { initial[setting.rawValue] = setting.defaultValue }
        initial[Keys.language] = DaadLanguage.arabic.rawValue
        defaults.register(defaults: initial)
        // Autocorrect used to be one switch: carry its value over to the three per-keyboard switches once.
        if !defaults.bool(forKey: "autocorrectSplit") {
            let old = defaults.bool(forKey: DaadSetting.autocorrect.rawValue)
            for s in [DaadSetting.autocorrectArabic, .autocorrectEnglish] { defaults.set(old, forKey: s.rawValue) }
            defaults.set(true, forKey: "autocorrectSplit")
        }
    }

    /// Autocorrect for a word in this language, whichever keyboard typed it (Arabic, English or both).
    func autocorrect(for language: DaadLanguage) -> Bool {
        bool(language == .arabic ? .autocorrectArabic : .autocorrectEnglish)
    }

    private enum Keys {
        static let language = "language"
        static let inputMode = "inputMode"
        static let barOrder = "barItemOrder"
        static let dualLook = "dualLook"
        static let barHidden = "barItemsHidden"
        static let enabledModes = "enabledInputModes"
        static let clearLearned = "clearLearnedRequested"
        static let shortcuts = "textShortcuts"
        static let shortcutsSeeded = "textShortcutsSeeded"
        static let pinned = "pinnedTexts"
        static let oneHanded = "oneHandedMode"
        static let letterScale = "letterFontScale"
        static let numberScale = "numberFontScale"
        static let keyHeight = "keyHeight"
        static let widthScale = "keyboardWidthScale"
        static let font = "keyFont"
        static let arabicLayout = "arabicLayout"
        static let theme = "keyboardTheme"
        static let sound = "keySoundStyle"
        static let haptic = "hapticStyle"
    }

    /// "system", "light", "dark", "ocean", "forest", "purple", "sand" or "photo".
    var keyboardTheme: String {
        get { defaults.string(forKey: Keys.theme) ?? "system" }
        set { defaults.set(newValue, forKey: Keys.theme) }
    }

    /// "classic", "tink", "tock" or "soft".
    var keySoundStyle: String {
        get { defaults.string(forKey: Keys.sound) ?? "classic" }
        set { defaults.set(newValue, forKey: Keys.sound) }
    }

    /// "light", "medium", "heavy", "soft" or "rigid".
    var hapticStyle: String {
        get { defaults.string(forKey: Keys.haptic) ?? "light" }
        set { defaults.set(newValue, forKey: Keys.haptic) }
    }

    /// Photo chosen in the app as the keyboard background (shared through the App Group).
    static var backgroundImageURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)?
            .appendingPathComponent("keyboard-background.jpg")
    }

    /// Arabic letter arrangement: "iphone" (like Apple's keyboard) or "gboard".
    var arabicLayout: String {
        get { defaults.string(forKey: Keys.arabicLayout) ?? "iphone" }
        set { defaults.set(newValue, forKey: Keys.arabicLayout) }
    }

    // MARK: Look & size

    private func double(_ key: String, _ fallback: Double) -> Double {
        defaults.object(forKey: key) == nil ? fallback : defaults.double(forKey: key)
    }

    /// Size of letters on the keys (0.7 – 1.4).
    var letterFontScale: Double {
        get { double(Keys.letterScale, 1) }
        set { defaults.set(newValue, forKey: Keys.letterScale) }
    }

    /// Size of digits on the keys (0.7 – 1.4).
    var numberFontScale: Double {
        get { double(Keys.numberScale, 1) }
        set { defaults.set(newValue, forKey: Keys.numberScale) }
    }

    /// Height of one row of keys in points (40 – 64).
    var keyHeight: Double {
        get { double(Keys.keyHeight, 52) }
        set { defaults.set(newValue, forKey: Keys.keyHeight) }
    }

    /// Width of the keyboard compared to the screen (0.7 – 1).
    var keyboardWidthScale: Double {
        get { double(Keys.widthScale, 1) }
        set { defaults.set(newValue, forKey: Keys.widthScale) }
    }

    /// Font id for key letters, see KeyFont.
    var keyFont: String {
        get { defaults.string(forKey: Keys.font) ?? "system" }
        set { defaults.set(newValue, forKey: Keys.font) }
    }

    func resetLook() {
        for k in [Keys.letterScale, Keys.numberScale, Keys.keyHeight, Keys.widthScale, Keys.font] {
            defaults.removeObject(forKey: k)
        }
    }

    /// "off", "left" or "right": the keyboard shrinks toward one side.
    var oneHandedMode: String {
        get { defaults.string(forKey: Keys.oneHanded) ?? "off" }
        set { defaults.set(newValue, forKey: Keys.oneHanded) }
    }

    static let defaultShortcuts: [String: String] = [
        "omw": "on my way",
        "brb": "be right back",
        "idk": "I don't know",
        "thx": "thanks",
        "انشا": "إن شاء الله",
        "ماشا": "ما شاء الله",
        "سلامو": "السلام عليكم ورحمة الله وبركاته",
        "جزك": "جزاك الله خيرًا",
        "حمدلله": "الحمد لله",
    ]

    /// Typed shortcut → text it becomes ("omw" → "on my way"). Seeded with examples once.
    var shortcuts: [String: String] {
        get {
            if !defaults.bool(forKey: Keys.shortcutsSeeded) {
                defaults.set(SharedSettings.defaultShortcuts, forKey: Keys.shortcuts)
                defaults.set(true, forKey: Keys.shortcutsSeeded)
            }
            return defaults.dictionary(forKey: Keys.shortcuts) as? [String: String] ?? [:]
        }
        set { defaults.set(newValue, forKey: Keys.shortcuts) }
    }

    /// Texts pinned in the clipboard; always shown at the top.
    var pinnedTexts: [String] {
        get { defaults.stringArray(forKey: Keys.pinned) ?? [] }
        set { defaults.set(newValue, forKey: Keys.pinned) }
    }

    /// The app asks the keyboard to forget learned words (the keyboard owns that data).
    func requestClearLearned() { defaults.set(true, forKey: Keys.clearLearned) }

    func consumeClearLearnedRequest() -> Bool {
        guard defaults.bool(forKey: Keys.clearLearned) else { return false }
        defaults.set(false, forKey: Keys.clearLearned)
        return true
    }

    func bool(_ setting: DaadSetting) -> Bool { defaults.bool(forKey: setting.rawValue) }

    func set(_ value: Bool, for setting: DaadSetting) { defaults.set(value, forKey: setting.rawValue) }

    var language: DaadLanguage {
        get { DaadLanguage(rawValue: defaults.string(forKey: Keys.language) ?? "") ?? .arabic }
        set { defaults.set(newValue.rawValue, forKey: Keys.language) }
    }

    var dualLook: DualLook {
        get { DualLook(rawValue: defaults.string(forKey: Keys.dualLook) ?? "") ?? .arabicBig }
        set { defaults.set(newValue.rawValue, forKey: Keys.dualLook) }
    }

    /// Every bar button in the user's order (new buttons from updates go at the end).
    var barOrder: [BarItem] {
        get {
            let saved = (defaults.stringArray(forKey: Keys.barOrder) ?? []).compactMap(BarItem.init(rawValue:))
            return saved + BarItem.allCases.filter { !saved.contains($0) }
        }
        set { defaults.set(newValue.map(\.rawValue), forKey: Keys.barOrder) }
    }

    var barHidden: Set<BarItem> {
        get { Set((defaults.stringArray(forKey: Keys.barHidden) ?? []).compactMap(BarItem.init(rawValue:))) }
        set { defaults.set(newValue.map(\.rawValue), forKey: Keys.barHidden) }
    }

    /// The bar buttons to show, left to right.
    var barItems: [BarItem] { barOrder.filter { !barHidden.contains($0) } }

    /// The keyboard last used: Arabic, English or both.
    var inputMode: InputMode {
        get { InputMode(rawValue: defaults.string(forKey: Keys.inputMode) ?? "") ?? (language == .english ? .english : .arabic) }
        set {
            defaults.set(newValue.rawValue, forKey: Keys.inputMode)
            language = newValue.language
        }
    }

    /// Keyboards included when switching (all three unless the user turned some off; never empty).
    var enabledModes: [InputMode] {
        get {
            let saved = (defaults.stringArray(forKey: Keys.enabledModes) ?? InputMode.allCases.map(\.rawValue))
                .compactMap(InputMode.init(rawValue:))
            return saved.isEmpty ? [.arabic] : InputMode.allCases.filter(saved.contains)
        }
        set { defaults.set(newValue.map(\.rawValue), forKey: Keys.enabledModes) }
    }
}

/// The keyboard's memory use, written by the keyboard (with Full Access) and shown in the app.
enum MemoryReport {
    static let nowKey = "diagMemoryNowMB"
    static let peakKey = "diagMemoryPeakMB"
    static let dateKey = "diagMemoryDate"

    /// Memory this process uses now, in MB (what iOS counts against the keyboard's limit).
    static func footprintMB() -> Double {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let kr = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        return kr == KERN_SUCCESS ? Double(info.phys_footprint) / 1_048_576 : 0
    }

    static let logKey = "diagMemoryLog"
    static let peakEventKey = "diagMemoryPeakEvent"
    static let logLimit = 100

    /// One reading: when, how much, what the keyboard was doing and how long the text in the box was.
    struct Entry {
        let date: Date
        let mb: Double
        let event: String
        let textLength: Int

        var line: String { "\(date.timeIntervalSince1970)|\(mb)|\(textLength)|\(event)" }

        init(date: Date, mb: Double, event: String, textLength: Int) {
            self.date = date; self.mb = mb; self.event = event; self.textLength = textLength
        }

        init?(line: String) {
            let parts = line.split(separator: "|", maxSplits: 3, omittingEmptySubsequences: false)
            guard parts.count == 4, let t = Double(parts[0]), let mb = Double(parts[1]), let n = Int(parts[2]) else { return nil }
            self.init(date: Date(timeIntervalSince1970: t), mb: mb, event: String(parts[3]), textLength: n)
        }
    }

    /// `merge`: the same event again within 3 seconds updates the last line ("memory warning ×12")
    /// instead of pushing the other readings out of the list.
    static func record(in defaults: UserDefaults, event: String = "", textLength: Int = 0, merge: Bool = false) {
        let now = footprintMB()
        guard now > 0 else { return }
        defaults.set(now, forKey: nowKey)
        if now > defaults.double(forKey: peakKey) {
            defaults.set(now, forKey: peakKey)
            defaults.set(Entry(date: Date(), mb: now, event: event, textLength: textLength).line, forKey: peakEventKey)
        }
        defaults.set(Date().timeIntervalSince1970, forKey: dateKey)
        var log = defaults.stringArray(forKey: logKey) ?? []
        if merge, let lastLine = log.last, let last = Entry(line: lastLine),
           Date().timeIntervalSince(last.date) < 3,
           last.event == event || last.event.hasPrefix(event + " ×") {
            let times = (last.event == event ? 1 : Int(last.event.dropFirst(event.count + 2)) ?? 1) + 1
            log[log.count - 1] = Entry(date: Date(), mb: now, event: "\(event) ×\(times)", textLength: textLength).line
            defaults.set(log, forKey: logKey)
            return
        }
        log.append(Entry(date: Date(), mb: now, event: event, textLength: textLength).line)
        if log.count > logLimit { log.removeFirst(log.count - logLimit) }
        defaults.set(log, forKey: logKey)
    }

    static func log(in defaults: UserDefaults?) -> [Entry] {
        (defaults?.stringArray(forKey: logKey) ?? []).compactMap(Entry.init(line:))
    }

    static func peakEntry(in defaults: UserDefaults?) -> Entry? {
        defaults?.string(forKey: peakEventKey).flatMap(Entry.init(line:))
    }

    static func reset(in defaults: UserDefaults?) {
        defaults?.set(0, forKey: peakKey)
        defaults?.removeObject(forKey: peakEventKey)
        defaults?.removeObject(forKey: logKey)
    }
}
