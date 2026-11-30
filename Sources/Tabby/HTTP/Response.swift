//
//  Response.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 5/14/26.
//

import Foundation
import NIOCore
import NIOHTTP1

/// A type for Tabby HTTP responses
public struct Response: Sendable {
    public var head: HTTPResponseHead
    public var body: ByteBuffer?
    
    /// Make a custom HTTP response using SwiftNIO Types
    public init(head: HTTPResponseHead, body: ByteBuffer? = nil) {
        self.head = head
        self.body = body
    }
    
    /// Make a response with a given ByteBuffer as the body and a default status code of 200 OK
    public init(byteBuffer body: ByteBuffer?,
         status: HTTPResponseStatus = .ok,
         userHeaders: HTTPHeaders = [:]) {
        
        var head = HTTPResponseHead(version: .http1_1, status: status)
        head.headers.add(contentsOf: userHeaders)
        self.head = head
        self.body = body
    }
    
    /// Make a response with a given data object as the body and a default status code of 200 OK
    public init(bodyData: Data?,
                status: HTTPResponseStatus = .ok,
                userHeaders: HTTPHeaders = [:]) {
        
        var head = HTTPResponseHead(version: .http1_1, status: status)
        head.headers.add(contentsOf: userHeaders)
        
        var body: ByteBuffer? = nil
        if let bodyData {
            body = ByteBufferAllocator().buffer(bytes: bodyData)
        }
        
        self.init(head: head, body: body)
    }

    /// Make a response with no body data
    public init(status: HTTPResponseStatus = .ok,
                userHeaders: HTTPHeaders = [:]) {
        var head = HTTPResponseHead(version: .http1_1, status: status)
        head.headers.add(contentsOf: userHeaders)
        self.init(head: head, body: nil)
    }
    
    /// Make a response that redirects the client to another page.
    ///
    /// Has a default response code of 301.
    /// If the custom status code doesn't indicate a redirect, it gets overwritten by 301.
    public init(redirectTo url: URL,
                userHeaders: HTTPHeaders = [:],
                redirectStatusCode: HTTPResponseStatus = .movedPermanently) {
        var headers = userHeaders
        headers.setLocationRedirect(url: url)
        
        var status = redirectStatusCode
        if !status.isRedirect {
            // TODO: I should probably log a warning here
            status = .movedPermanently
        }
        
        self.init(status: status, userHeaders: headers)
    }
    
    /// Make a response with plain text content type and a default status code of 200 OK
    public init(plainText: String?,
                charset: String.Encoding = .utf8,
                status: HTTPResponseStatus = .ok,
                userHeaders: HTTPHeaders = [:]) {
        var headers = userHeaders
        headers.setContentType("text/plain", charset: charset)
        
        self.init(bodyData: plainText?.data(using: charset),
                  status: status,
                  userHeaders: headers)
    }
    
    /// Make a response with HTML content type and a default status code of 200 OK
    public init(html: String?,
                status: HTTPResponseStatus = .ok,
                userHeaders: HTTPHeaders = [:]) {
        var headers = userHeaders
        headers.setContentType("text/html", charset: .utf8)
        
        self.init(bodyData: html?.data(using: .utf8),
                  status: status,
                  userHeaders: headers)
    }
    
    /// Make a response with an encoded object as the body and a default status code of 200 OK
    ///
    /// You can use any encoder conforming to TopLevelEncoder
    public init<T: Encodable>(encoding object: T,
                       encoder: TopLevelEncoder,
                       status: HTTPResponseStatus = .ok,
                       userHeaders: HTTPHeaders = [:]) throws {

        self.init(bodyData: try encoder.encode(object),
                  status: status,
                  userHeaders: userHeaders)
    }
    
    /// Make a response with an object encoded using `JSONEncoder` as the body and a default status code of 200 OK.
    public init<T: Encodable>(asJSON object: T,
                              status: HTTPResponseStatus = .ok,
                              userHeaders: HTTPHeaders = [:]) throws {
        
        var headers = userHeaders
        headers.setContentType("application/json", charset: .utf8)
        
        self.init(bodyData: try JSONEncoder().encode(object),
                  status: status,
                  userHeaders: headers)
    }
    
    // TODO: Maybe add an HTML variant?
    /// The default 404 not found response from tabby, in plain text MIME type.
    public static let tabbyDefaultNotFoundResponse = Response(plainText: "404: We can't find what you are looking for. Maybe you are looking for a cat? 🐈", status: .notFound)
    
    consuming func header(
            _ name: String,
            _ value: String,
            replacingExisting: Bool = true
        ) -> Response {
            var copy = self // Moves ownership; does NOT increment refcount
            if replacingExisting {
                copy.head.headers.replaceOrAdd(name: name, value: value)
            } else {
                copy.head.headers.add(name: name, value: value)
            }
            return copy
        }
}
