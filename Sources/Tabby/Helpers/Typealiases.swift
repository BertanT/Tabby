//
//  Types.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 6/3/26.
//

import Foundation

/// The handler closure for our HTTP requests
public typealias RequestHandler = @Sendable (Request) async throws -> Response

/// The closure for each of our middleware functions
public typealias Middleware = @Sendable (Request, (Request) async throws -> Response) async throws -> Response

/// Short hand for each item in the ``MiddlewareStore``
typealias MiddlewareStoreItem = (middleware: Middleware, id: UUID)

/// Short hand for a route match found after searching a ``RouteTrie`` or ``RouteStore``
typealias RouteMatch = (handler: RequestHandler, pathParameters: [String: String], queryParameters: [URLQueryItem])
