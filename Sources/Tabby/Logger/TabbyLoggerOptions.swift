//
//  TabbyLoggerOptions.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 6/21/26.
//

/// Console logging customizations for Tabby
///
/// Defined as  an `OptionSet`  with a backing 5 bit binary
///
/// You will probably want to use it like this:
/// ```swift
/// let options: TabbyLoggerOptions = [.colorTitles, allowEmoji, allowGreeting]
/// ```
///
/// Or init with raw value by doing a bitwise and operation on the options you want. The following is identical
/// to the line above:
/// ```swift
/// let options = TabbyLoggerOptions(rawValue: 0b10101)
/// ```
public struct TabbyLoggerOptions: OptionSet, Sendable {
    public var rawValue: Int
    
    public init(rawValue: Int) {
        self.rawValue = rawValue
    }
    
    /// 00001
    public static let colorTitles        = TabbyLoggerOptions(rawValue: 1 << 0)
    
    /// 00010
    public static let boldTitles         = TabbyLoggerOptions(rawValue: 1 << 1)
    
    /// 00100
    public static let allowEmoji         = TabbyLoggerOptions(rawValue: 1 << 2)
    
    /// 01000
    public static let allowExtraNewlines = TabbyLoggerOptions(rawValue: 1 << 3)
    
    /// 10000
    public static let allowGreeting      = TabbyLoggerOptions(rawValue: 1 << 4)
}
