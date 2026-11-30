//
//  Errors.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 6/21/26.
//

import Foundation

// TODO: Add localized descriptions to all of these and make all loggings use those, especially important for IncomingRequestError
public enum CharsetError: Error {
    /// Error used when a `String.Encoding` does not resolve to an HTTP charset
    case invalidCharset(String.Encoding)
}

public enum TriePathError: Error {
    /// Error used when the path entered is formatted incorrectly
    case invalidPath(String)
    /// Error used when the path entered contains more than just the relative URI path (e.g. domain name, scheme, fragment, etc)
    case notOnlyPath(String)
    /// Error used when the path entered cannot be found
    case pathDoesNotExist
}

// TODO: Look into using the 404 here once we find a way to customize these all elegantly

/// These are exclusively errors that are safe to respond to, i.e., after we run into these the connection will still not have been closed.
/// Any other error is already handled by SwiftNIO internally.
public enum IncomingRequestError: Error {
    case bodyTooLarge
    case missingRequestHead
    case requestTimeout
    case notFound
    case malformedRequest
    
    func correspondingHTTPResponse() -> Response {
        switch self {
        case .bodyTooLarge:
            Response(status: .payloadTooLarge)
        case .missingRequestHead:
            Response(status: .badRequest)
        case .requestTimeout:
            Response(status: .requestTimeout)
        case .notFound:
            Response(status: .notFound)
        case .malformedRequest:
            Response(status: .badRequest)
        }
    }
    
}
