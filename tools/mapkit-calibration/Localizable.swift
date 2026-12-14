import Foundation

private let calibrationStrings: Bundle = {
    let bundled = Bundle.main.url(forResource: "CamapKit_CamapMapKitCalibration", withExtension: "bundle")
        .flatMap(Bundle.init(url:))
    let resources = bundled ?? Bundle.module
    let language = Bundle.preferredLocalizations(from: resources.localizations, forPreferences: Locale.preferredLanguages).first
    if let language,
       let localization = resources.url(forResource: language, withExtension: "lproj"),
       let localizedBundle = Bundle(url: localization) {
        return localizedBundle
    }
    return resources
}()

func calibrationText(_ source: String) -> String {
    calibrationStrings.localizedString(forKey: source, value: source, table: nil)
}

func calibrationMessage(_ source: String, _ arguments: String...) -> String {
    let template = calibrationText(source)
    var result = ""
    var remaining = template[...]
    while let opening = remaining.firstIndex(of: "{"),
          let closing = remaining[opening...].firstIndex(of: "}") {
        result += remaining[..<opening]
        let index = Int(remaining[remaining.index(after: opening)..<closing])
        if let index, arguments.indices.contains(index - 1) {
            result += arguments[index - 1]
        } else {
            result += remaining[opening...closing]
        }
        remaining = remaining[remaining.index(after: closing)...]
    }
    return result + remaining
}
