//
//  Request.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 5/14/26.
//

import Foundation
import NIOCore
import NIOHTTP1

/// A type for Tabby HTTP requests
public struct Request: Sendable {
    public let head: HTTPRequestHead
    public let body: ByteBuffer?
    public let pathParameters: [String: String]
    public let queryParameters: [URLQueryItem]
    
    public init(head: HTTPRequestHead, body: ByteBuffer?, pathParameters: [String : String], queryParameters: [URLQueryItem]) {
        self.head = head
        self.body = body
        self.pathParameters = pathParameters
        self.queryParameters = queryParameters
    }
    
    /// Returns the value of the http header with the provided key. Only returns the first match for given key.
    ///
    /// If you have multiple header values with the same key, directly use `.head.headers`
    public func getHeader(_ name: HTTPHeaderName) -> String? {
        return head.headers.first(name)
    }

    
    /// Returns the value of the first query parameter matching the
    public func firstQueryParameter(matching key: String) -> String? {
        return queryParameters.first { $0.name == key }?.value
    }
    
    /// Returns the values of all query parameters with a given name.
    public func allQueryParameters(matching key: String) -> [String] {
        return queryParameters.filter { $0.name == key }.compactMap(\.value)
    }
    
    /// Returns the body of the request as Data. If there is no http body, returns nil.
    /// 
    /// Does not consume the underlying ByteBuffer
    public func bodyData() -> Data? {
        guard let body else { return nil }
        
        return Data(body.readableBytesView)
    }
    
    /// Tries to return the body of the request as a String. If there is no http body, returns nil.
    ///
    /// If forced charset is provided, it will use the encoding specified.
    /// If the charset argument wasn't provided but the http request includes a charset header, it will try to use that.
    /// If all else fails, it will default to UTF-8. If there is a body but decoding fails, it will throw CharsetError.invalidCharset
    /// Does not consume the underlying ByteBuffer
    public func bodyString(charset forcedCharset: String.Encoding? = nil) throws -> String? {
        guard let body else { return nil }
    
        let charset = forcedCharset ?? (head.headers.charset ?? .utf8)
        guard let decoded = String(data: Data(body.readableBytesView), encoding: charset) else {
            throw CharsetError.invalidCharset(charset)
        }
        
        return decoded
    }
    
    /// Tries to return a decoded object of a generic type using the provided decoder. If there it no http body, returns nil. By default, it uses a JSONDecoder. You can use any decoder conforming to TopLevelDecoder.
    ///
    /// Does not consume the underlying ByteBuffer
    public func bodyDecodedObject<T: Decodable, D: TopLevelDecoder>(decoder: D = JSONDecoder()) throws -> T? where D.Input == Data {
        guard let body else { return nil }
        return try decoder.decode(T.self, from: Data(body.readableBytesView))
    }
}
    