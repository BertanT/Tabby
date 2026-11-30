//
//  TabbyLogger.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 6/21/26.
//

/// In house CLI logging system for Tabby. Kept pretty simple.
final class TabbyLogger: Sendable {
    /// When this is false, all logging actions are silenced.
    private let enabled: Bool
    
    /// Preferences to determine logging level. Look at the implementation of ``TabbyLoggerOptions`` for details.
    private let options: TabbyLoggerOptions
    
    
    /// Cute little cat
    let asciiCat =
    """
    
      /\\_/\\
    =( ºwº )=
      )   (  //
     (__ __)//\n
    """

    /// Create a new logger instance
    /// - Parameters:
    ///   - enabled: When this is false, all logging actions are silenced.
    ///   - options: Preferences to determine logging level. Look at the implementation of ``TabbyLoggerOptions`` for details.
    init(enabled: Bool, options: TabbyLoggerOptions) {
        self.enabled = enabled
        self.options = options
    }
    
    /// Prints the Tabby server welcome message if `options` allow it
    func greet() {
        guard options.contains(.allowGreeting), enabled else { return }
        
        var styledCat = asciiCat
        if options.contains(.boldTitles) {
            styledCat = styledCat.withANSIBold()
        }
        if options.contains(.colorTitles) {
            styledCat = styledCat.withANSIColor(.yellow)
        }
        
        print(styledCat)
        log("Hello from Tabby! Made with love by Bertan.", color: .magenta)
    }
    
    /// Prints out an arbitrary log message if allowed, formatted according to `options`
    func log(_ message: String, extraNewline: Bool = true, color: ANSIColor) {
        guard enabled else { return }
        
        let emoji = options.contains(.allowEmoji) ? "🐈 " : ""
        
        var title = "[\(emoji)Tabby]"
        if options.contains(.boldTitles) {
            title = title.withANSIBold()
        }
        if options.contains(.colorTitles) {
            title = title.withANSIColor(color)
        }
        
        var terminator = "\n"
        if options.contains(.allowExtraNewlines), extraNewline {
            terminator += "\n"
        }
        
        print(title, message, terminator: terminator)
    }
}
