//
//  Extensions.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 6/21/26.
//

import NIOHTTP1
import Foundation

// We need this for non apple platforms
#if canImport(FoundationNetworking)
import CoreFoundation.CFString
#endif

// MARK: Foundation Strings

// Writing this extension because String/NSString to CFString casting only works on Apple Platforms
extension String {
    var cfString: CFString {
        let charArray = Array(self.utf16)
        return CFStringCreateWithCharacters(nil, charArray, self.utf16.count)
    }
}


// TODO: This still fails on non apple platforms. I should probably copy the open source implementation of ianaName from swift-foundation
extension String.Encoding {
    /// Resolves an encoding from an IANA charset code.
    init?(ianaCharset: String) {
        let nssEncoding = CFStringConvertEncodingToNSStringEncoding(
            CFStringConvertIANACharSetNameToEncoding(ianaCharset.cfString)
        )
        
        if nssEncoding != kCFStringEncodingInvalidId {
            self.init(rawValue: nssEncoding)
        } else {
            return nil
        }
    }
    
    /// The IANA charset code for this encoding
    var ianaCharset: String? {
        let cfEncoding = CFStringConvertNSStringEncodingToEncoding(self.rawValue)
        guard cfEncoding != kCFStringEncodingInvalidId,
              let cfCharsetName = CFStringConvertEncodingToIANACharSetName(cfEncoding) else {
            return nil
        }
        return cfCharsetName as String
    }
}

extension String {
    /// Add ANSI color styling to this string
    func withANSIColor(_ color: ANSIColor, bold: Bool = false) -> String {
        "\u{001B}[\(NSNumber(value: bold));\(color.rawValue)m\(self)\u{001B}[0;0m"
    }
    
    /// Add ANSI bold styling to this string
    func withANSIBold() -> String {
        "\u{1B}[1m\(self)\u{1B}[0m"
    }
}


// MARK: Foundations URLs

extension URLComponents {
    // Separate a URL's path into segments with path normalizations
    func normalizedPathSegments() -> [String] {
        // Since NIO always returns a path staring with / on requests,
        // we can safely rely on URLComponents.
        // This does take care of percent decoding too.
        let rawSegments = self.path
            .trimmingCharacters(in: .illegalCharacters)
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .split(separator: "/", omittingEmptySubsequences: true)
            .map(String.init)
        
        var result = [String]()
        
        for segment in rawSegments {
            if segment == "." {
                continue
            } else if segment == ".." && result.count > 0 {
                result.removeLast()
            } else {
                result.append(segment)
            }
        }
        
        return result
    }
    
    /// Returns true if the URL only contains the path component.
    func onlyHasPath() -> Bool {
        if fragment == nil, host == nil, port == nil,
           query == nil, scheme == nil, user == nil {
            return true
        }
        return false
    }
}


// MARK: Foundation HTTP Types

extension HTTPResponseStatus {
    /// Whether this HTTP response warrants a redirect, for any reason
    var isRedirect: Bool {
        switch self {
        case .seeOther, .temporaryRedirect, .permanentRedirect, .movedPermanently, .found:
            return true
        default:
            return false
        }
    }
}

extension HTTPMethod: @retroactive Hashable { }

extension HTTPHeaders {
    // Polymorphic variants of the existing subscript accessors and
    // methods that take in HTTPHeaderName in place of Strings
    
    /// Retrieve all of the values for a give header field name from the block.
    ///
    /// This method uses case-insensitive comparisons for the header field name. It
    /// does not return a maximally-decomposed list of the header fields, but instead
    /// returns them in their original representation: that means that a comma-separated
    /// header field list may contain more than one entry, some of which contain commas
    /// and some do not. If you want a representation of the header fields suitable for
    /// performing computation on, consider `subscript(canonicalForm:)`.
    ///
    /// - Parameter name: The header field name whose values are to be retrieved.
    /// - Returns: A list of the values for that header field name.
    public subscript(name: HTTPHeaderName) -> [String] {
        self[name.rawValue]
    }
    
    /// Retrieves the header values for the given header field in "canonical form": that is,
    /// splitting them on commas as extensively as possible such that multiple values received on the
    /// one line are returned as separate entries. Also respects the fact that Set-Cookie should not
    /// be split in this way.
    ///
    /// - Parameter name: The header field name whose values are to be retrieved.
    /// - Returns: A list of the values for that header field name.
    public subscript(canonicalForm name: HTTPHeaderName) -> [Substring] {
        self[canonicalForm: name.rawValue]
    }
    
    /// Checks if a header is present
    ///
    /// - Parameters:
    ///   - name: The name of the header
    /// - Returns: `true` if a header with the name (and value) exists, `false` otherwise.
    public func contains(_ name: HTTPHeaderName) -> Bool {
        return self.contains(name: name.rawValue)
    }
    
    public func first(_ name: HTTPHeaderName) -> String? {
        return self.first(name: name.rawValue)
    }
    
    public mutating func add(_ name: HTTPHeaderName, value: String) {
        self.add(name: name.rawValue, value: value)
    }
    
    public mutating func replaceOrAdd(_ name: HTTPHeaderName, value: String) {
        self.replaceOrAdd(name: name.rawValue, value: value)
    }
    
    public mutating func remove(_ name: HTTPHeaderName) {
        self.remove(name: name.rawValue)
    }
}


// MARK: HTTP Header Convenience Setters

// Note to future me: think twice before adding new stuff here, Tabby is not a header parsing library...
extension HTTPHeaders {
    /// Sets the content-type header, replacing any existing value.
    /// If a charset argument is provided and the given `String.Encoding` value has an IANA charset equivalent,
    /// it is added to the header.
    public mutating func setContentType(_ contentType: String, charset: String.Encoding? = nil) {
        var contentTypeHeader = contentType
        
        if let charset {
            if let ianaCharset = charset.ianaCharset {
                contentTypeHeader += "; charset=\(ianaCharset)"
            }
        }
        
        self.replaceOrAdd(.contentType, value: contentTypeHeader)
    }
    
    /// The content type header as`HTTPContentType`, if set.
    public var contentType: String? {
        // Note: the subscript and first methods on self perform case insensitive search!
        guard var contentTypeString = self.first(.contentType) else {
            return nil
        }
        
        // Ignore anything after the semicolon
        if let semicolonRange = contentTypeString.range(of: ";") {
            contentTypeString = String(contentTypeString[..<semicolonRange.lowerBound])
        }
        // Clean up whitespaces
        contentTypeString = contentTypeString.trimmingCharacters(in: .whitespaces)
        
        return contentTypeString
    }
    
    /// The charset value in the content-type header as `String.Encoding`, if set.
    public var charset: String.Encoding? {
        guard let contentTypeHeader = self.first(.contentType) else {
            return nil
        }
        
        guard let charsetRange = contentTypeHeader.range(of: "charset=", options: .caseInsensitive) else {
            return nil
        }
        
        var charsetString = String(contentTypeHeader[charsetRange.upperBound...])
        
        if let semicolonRange = charsetString.range(of: ";") {
            charsetString = String(charsetString[..<semicolonRange.lowerBound])
        }
        
        charsetString = charsetString.trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: "\"'")))
        
        return String.Encoding(ianaCharset: charsetString)
    }
    
    /// Sets the location header, replacing any existing value.
    /// Used when a request should be redirected to another location.
    public mutating func setLocationRedirect(url: URL) {
        self.replaceOrAdd(.location, value: url.absoluteString)
    }
    
    /// Sets all security headers to their most restrictive values as suggested by OWASP recommendations. Look at its implementation to learn more about each option.
    // Taken from https://cheatsheetseries.owasp.org/cheatsheets/HTTP_Headers_Cheat_Sheet.html
    // with help from Claude
    public mutating func setStrictSecurityHeaders(setCSP: Bool = true, setCORS: Bool = true,
                                                  twoYearHSTS: Bool = true, noSniff: Bool = true,
                                                  denyFraming: Bool = true, noReferrer: Bool = true,
                                                  denyBrowserFeatures: Bool = true, noCache: Bool = true,
                                                  clearClientSideData: Bool = true) {
        // Deny every fetch directive
        if setCSP {
            replaceOrAdd(.contentSecurityPolicy,
                         value:
                         "default-src 'none'; script-src 'none'; " +
                         "script-src-elem 'none'; script-src-attr 'none'; " +
                         "style-src 'none'; style-src-elem 'none'; " +
                         "style-src-attr 'none'; img-src 'none'; " +
                         "font-src 'none'; connect-src 'none'; " +
                         "media-src 'none'; object-src 'none'; " +
                         "frame-src 'none'; worker-src 'none'; " +
                         "manifest-src 'none'; frame-ancestors 'none'; " +
                         "base-uri 'none'; form-action 'none'; " +
                         "upgrade-insecure-requests")
        }
        
        // Cross-origin stuff
        if setCORS {
            replaceOrAdd(.crossOriginEmbedderPolicy,
                         value: "require-corp")
            replaceOrAdd(.crossOriginOpenerPolicy,
                         value: "same-origin")
            replaceOrAdd(.crossOriginResourcePolicy,
                         value: "same-origin")
        }
        
        // 2 years HSTS without preload
        if twoYearHSTS {
            replaceOrAdd(.strictTransportSecurity,
                         value: "max-age=63072000; includeSubDomains")
        }
        
        // Prevent MIME sniffing
        if noSniff {
            replaceOrAdd(.xContentTypeOptions,
                         value: "nosniff")
        }
        
        // Prevent framing
        if denyFraming {
            replaceOrAdd(.xFrameOptions,
                         value: "deny")
        }
        
        // Send no referrer information under any circumstances
        if noReferrer {
            replaceOrAdd(.referrerPolicy,
                         value: "no-referrer")
        }
        
        // Disable every standardized browser feature explicitly
        if denyBrowserFeatures {
            replaceOrAdd(.permissionsPolicy,
                         value:
                         "accelerometer=(), ambient-light-sensor=(), autoplay=(), " +
                         "battery=(), camera=(), display-capture=(), " +
                         "document-domain=(), encrypted-media=(), fullscreen=(), " +
                         "gamepad=(), geolocation=(), gyroscope=(), " +
                         "hid=(), identity-credentials-get=(), idle-detection=(), " +
                         "local-fonts=(), magnetometer=(), microphone=(), " +
                         "midi=(), otp-credentials=(), payment=(), " +
                         "picture-in-picture=(), publickey-credentials-create=(), " +
                         "publickey-credentials-get=(), screen-wake-lock=(), " +
                         "serial=(), speaker-selection=(), storage-access=(), " +
                         "usb=(), web-share=(), window-management=(), " +
                         "xr-spatial-tracking=()"
            )
        }
        
        // No caching of sensitive responses
        if noCache {
            replaceOrAdd(.cacheControl,
                         value: "no-store, no-cache, must-revalidate, max-age=0, private")
        }
        
        // Clear all client side data
        if clearClientSideData {
            replaceOrAdd(.clearSiteData,
                         value: "\"cache\", \"cookies\", \"storage\"")
        }
    }
}
