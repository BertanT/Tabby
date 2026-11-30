// The Swift Programming Language
// https://docs.swift.org/swift-book

import NIOCore
import NIOPosix
@_exported import NIOHTTP1
import Foundation

// 🐈 Why did I name this very simple web server Tabby?

// It is because the night I started coding this, I saw a tabby cat on my way back home
// from the school library in Hoboken. I tried petting it, but I just ended up chasing it
// for two blocks until it disappeared into someone's porch.

// The reason why I wanted to build this in the first place was for my HTTP cat distribution
// system at http://here.cat (and others!), where you simply get a random ASCII Art cat
// as a response. Well, most of the time.

// Looks like the real-life cat distribution system executives were already fond of my idea!
// So I dedicate this tiny server to that tiny friend of mine, despite not having spent too much time together.

/// A simple HTTP 1.0 server, powered by the cat distribution system.
public struct Tabby: Sendable {
    private typealias InboundType = HTTPServerRequestPart
    private typealias OutboundType = HTTPServerResponsePart
    private let logger: TabbyLogger
    private let routes = RouteStore()
    private var middleware = MiddlewareStore()
    private let notFoundResponse: Response
    
    /// Create a new server instance with optional customizations.
    /// - Parameters:
    ///   - enableLogging: Allow server debug outputs to be printed into standard out. `true` by default.
    ///   - loggerOptions: Customizes logging depth and style. By default, allows all options except emoji use. See ``TabbyLoggerOptions`` implementation for details.
    ///   - notFoundResponse: The 404 HTTP response that will be returned when a request to a nonexistent path is made. Defaults to Tabby's builtin plaintext response.
    ///
    /// You can call this even after you start serving, and new middleware will be registered correctly without data races.
    public init (enableLogging: Bool = true,
                 loggerOptions: TabbyLoggerOptions = TabbyLoggerOptions(rawValue: 0b11011),
                 notFoundResponse: Response = .tabbyDefaultNotFoundResponse) {
        self.logger = TabbyLogger(enabled: enableLogging, options: loggerOptions)
        self.notFoundResponse = notFoundResponse
        logger.greet()
    }
    
    /// Adds a new closure to the middleware chain, applying to all requests.
    public func addMiddleware(_ middleware: @escaping Middleware) {
        self.middleware.append(middleware)
    }
    
    /// Registers a new HTTP route to the server.
    /// - Parameters:
    ///   - method: The HTTP method of the route you would like to add to the server.
    ///   - path: The URI path of the route you want to add, relative to the site root  (e.g. /images/clarus.png).
    ///   - handler: The handler closure that you want this path to execute and and HTTP response.
    ///
    /// - Throws: ``TriePathError`` if `path` is not formatted correctly (e.g. you did not provide a relative path).
    ///
    /// You can call this even after you start serving, and new paths will be registered correctly without data races.
    public func addRoute(method: HTTPMethod, path: String, handler: @escaping RequestHandler) throws {
        do {
            try routes.insert(method: method, path: path, handler: handler)
            logger.log("Registered endpoint \(path) with method \(method.rawValue)", color: .green)
        } catch TriePathError.notOnlyPath {
            logger.log("Warning: The endpoint \(path) contains other URL components than the path. " +
                       "Tabby registered it ignoring anything other than the path, but please consider correcting your code.",
                       color: .red)
        } catch {
            throw error
        }
    }
    
    
    /// Starts the server and begins listening. Path and middleware registration can be done even after you start serving!
    /// - Parameters:
    ///   - host: The  host IP or name that the server should listen on.
    ///   - port: The port number that the server should listen on.
    ///   - backlog:The maximum number of connections the OS will put in a queue before dropping. 256 by default. Note that we do support concurrent requests out of the box and this is mostly unrelated to that!
    ///   - maxMessagesPerRead: The number of OS `read()` calls child channels can do per event loop tick. Defaults to 1.
    ///   - maxBodySizeKB: The maximum size allowed for the HTTP body field in kilobytes. 1024 kB (1 MB). Important for security!
    ///   - requestTimeout: How long to wait for an incoming HTTP request to finish. This is mostly to prevent things like Slow Loris and does NOT limit how long we will take to respond. 30s by default.
    ///   - allowRemoteHalfClosure: Allows keeping the connection open even if the client closes their write side on TCP. Defaults to `true`.
    ///   - reuseAddressImmediately: Allow host and port reuse without having to wait for the OS delay after the server has been stopped. Defaults to `true`.
    public func serve(host: String = "127.0.0.1", port: Int = 8080,
                      backlog: Int32 = 256, maxMessagesPerRead: UInt = 1,
                      maxBodySizeKB: Int = 1024, requestTimeout: TimeAmount = .seconds(30),
                      allowRemoteHalfClosure: Bool = true,
                      reuseAddressImmediately: Bool = true) async throws {
        
        do {
            try await privateServe(host: host, port: port,
                                   backlog: backlog, maxMessagesPerRead: maxMessagesPerRead,
                                   maxBodySizeKB: maxBodySizeKB, requestTimeout: requestTimeout,
                                   allowRemoteHalfClosure: allowRemoteHalfClosure,
                                   reuseAddressImmediately: reuseAddressImmediately)
        } catch let error as IOError where error.errnoCode == EADDRINUSE {
            logger.log("The port you have requested (\(port) seems to already be in use! " +
                       "Please pick another one and try again.", color: .red)
            throw error
        }
    }
    
    /// Please use the ``serve(host:port:backlog:maxMessagesPerRead:allowRemoteHalfClosure:reuseAddressImmediately:)`` function instead.
    private func privateServe(host: String, port: Int,
                              backlog: Int32, maxMessagesPerRead: UInt,
                              maxBodySizeKB: Int, requestTimeout: TimeAmount,
                              allowRemoteHalfClosure: Bool,
                              reuseAddressImmediately: Bool) async throws {
        let reuseAddressOptions = ChannelOptions.socket(
            SocketOptionLevel(SOL_SOCKET), SO_REUSEADDR
        )
        
        
        let server = try await ServerBootstrap(group: NIOSingletons.posixEventLoopGroup)
        // The maximum number of connections the OS will put in a queue before dropping
            .serverChannelOption(ChannelOptions.backlog, value: backlog)
        
        // Allow addr/port reuse for server
            .serverChannelOption(reuseAddressOptions, value: reuseAddressImmediately ? 1 : 0)
        
        // Child should not buffer TCP packets when using HTTPS and process immediately.
        // Disable Nagle's Algorithm.
            .childChannelOption(
                ChannelOptions.socket(IPPROTO_TCP, TCP_NODELAY),
                value: 1
            )
        
        // Let the OS call read() on the child channel only once per event loop tick
        // This lets this channel to yield back to the others in the event loop.
            .childChannelOption(ChannelOptions.maxMessagesPerRead, value: maxMessagesPerRead)
        
        // Allow keeping the connection open if the client closes their write side on TCP.
            .childChannelOption(ChannelOptions.allowRemoteHalfClosure, value: allowRemoteHalfClosure)
        
        // Allow addr/port reuse for child channel
            .childChannelOption(reuseAddressOptions, value: reuseAddressImmediately ? 1 : 0)
        
        // Finally, bind the server and start listening!
        // The channel here is the child channel referenced above
            .bind(host: host, port: port) { channel in
                // Cool magic to wrap NIO for structured concurrency!
                // Return a future here to make legacy NIO code happy, and inside the future
                // closure use the async wrapper that NIO conveniently provides provides
                channel.eventLoop.makeCompletedFuture {
                    // Add middleware that parses raw ByteBuffer into HTTP
                    try channel.pipeline.syncOperations.configureHTTPServerPipeline(withErrorHandling: true)
                    
                    // Any handlers that interface with raw data goes here.
                    // This library will only have basic "middleware" support after HTTP is parsed.
                    let channelConfig = NIOAsyncChannel.Configuration(inboundType: InboundType.self,
                                                                      outboundType: OutboundType.self)
                    
                    return try NIOAsyncChannel(wrappingChannelSynchronously:channel,
                                               configuration: channelConfig)
                }
            }
        
        // Task group manages the lifecycle of the server running
        try await withThrowingDiscardingTaskGroup { group in
            try await server.executeThenClose { clients in
                logger.log("Server Listening on " +
                           (server.channel.localAddress?.description ?? "can't get local address :("), color: .green)
                
                // This receives a sequence of incoming clients and handles them one by one.
                for try await client in clients {
                    group.addTask {
                        // Silencing the errors here because a failed client throwing
                        // an unhandled error in this type of task group would make the entire
                        // server close on the first error.
                        do {
                            try await handleClient(client, maxBodySizeKB: maxBodySizeKB, requestTimeout: requestTimeout)
                        } catch {
                            logger.log("Error while handling a client: " + error.localizedDescription, color: .red)
                        }
                    }
                }
            }
        }
    }
    
    /// Internal function that executes the given middleware chain and handler for a given request. You most likely should not be calling this function yourself.
    private static func runMiddlewareAndHandler(request: Request, middlewareArray: [Middleware],
                                                handler: RequestHandler) async throws -> Response {
        if middlewareArray.isEmpty {
            return try await handler(request)
        }
        
        var remainingMiddlewareArray = middlewareArray
        let current = remainingMiddlewareArray.removeFirst()
        
        return try await current(request) { request in
            try await runMiddlewareAndHandler(request: request, middlewareArray: remainingMiddlewareArray,
                                              handler: handler)
        }
    }
    
    
    /// Internal function that tries to read and parse an HTTP request from an inbound channel and returns the HTTP head an body as a tuple.
    private func readRequest(from inbound: NIOAsyncChannelInboundStream<Tabby.InboundType>, maxBodySizeKB: Int) async throws -> (HTTPRequestHead, ByteBuffer?) {
        // This is in bytes...
        let maxBodySize = maxBodySizeKB * 1024
        
        var requestHead: HTTPRequestHead? = nil
        var requestBody: ByteBuffer? = nil
        var requestBodySize = 0 // Keep track of the size in bytes
        
        // TODO: Look into keep-alive
        for try await httpPart in inbound {
            switch httpPart {
            case .head(let head):
                logger.log("Received new request with head:\n" + head.description, color: .cyan)
                // New request, make sure the request body is reset to be safe
                requestHead = head
                requestBody = nil
            case .body(let bodyChunk):
                // We should check the size manually since we use a raw byte buffer.
                // TODO: I should probably look into using this a an AsyncSequence of ByteBuffer to handle large uploads
                guard requestBodySize <= maxBodySize else {
                    throw IncomingRequestError.bodyTooLarge
                }
                
                // In case the body arrives in chunks...
                if requestBody == nil {
                    // Assign the first chunk's buffer directly ad the requestBody buffer
                    requestBody = bodyChunk
                    requestBodySize = bodyChunk.readableBytes
                } else {
                    // Append to it if we already had a body buffer
                    requestBody!.writeImmutableBuffer(bodyChunk)
                    requestBodySize += bodyChunk.readableBytes
                }
            case .end:
                // Make sure we actually do have a requestHead
                // if not, complain to the client and close connection
                guard let requestHead else {
                    throw IncomingRequestError.missingRequestHead
                }
                
                return (requestHead, requestBody)
            }
        }
        throw CancellationError()
    }
    
    // Internal function that writes a Tabby http response to an outbound channel.
    private func writeResponse(to outbound: NIOAsyncChannelOutboundWriter<Tabby.OutboundType>, response: Response) async throws {
        // Now, write the higher level tabbyResponse back to outbound, and close the connection
        try await outbound.write(.head(response.head))
        // Only write a response body if the user included one
        if let responseBody = response.body {
            try await outbound.write(.body(.byteBuffer(responseBody)))
        }
        // Finally, write the end of the response. State will be reset with defer after this.
        try await outbound.write(.end(nil))
    }
    
    /// Internal function that handles an incoming SwiftNIO client by processing their request. You most likely should not be calling this function yourself.
    private func handleClient(_ client: NIOAsyncChannel<InboundType, OutboundType>, maxBodySizeKB: Int, requestTimeout: TimeAmount) async throws {
        // Just write back whatever the server sends for each message a client sends
        // Then close the server
        try await client.executeThenClose { inbound, outbound in
            do {
                // Read incoming HTTP request with a timeout using a race in a task group
                let (requestHead, requestBody) = try await withThrowingTaskGroup(of: (HTTPRequestHead, ByteBuffer?).self) { group in
                    group.addTask {
                        try await Task.sleep(nanoseconds: UInt64(requestTimeout.nanoseconds))
                        throw IncomingRequestError.requestTimeout
                    }
                    
                    group.addTask {
                        return try await readRequest(from: inbound, maxBodySizeKB: maxBodySizeKB)
                    }
                    
                    let (requestHead, requestBody) = try await group.next()!
                    group.cancelAll()
                    return (requestHead, requestBody)
                }
                
                // Make sure this request corresponds to a well defined endpoint
                // If no endpoint matches to the request, just 404 not found
                guard let routeMatch = routes.search(method: requestHead.method, uri: requestHead.uri) else {
                    throw IncomingRequestError.notFound
                }
                
                // This is the higher level tabby request object we pass to the user
                // Body can be nil, and that's ok!
                let tabbyRequest = Request(head: requestHead,
                                           body: requestBody,
                                           pathParameters: routeMatch.pathParameters,
                                           queryParameters: routeMatch.queryParameters)
                
                // Pass the higher level request to the user's handler,
                // and get a higher level response back
                let computedResponse = try await Tabby.runMiddlewareAndHandler(request: tabbyRequest, middlewareArray: middleware.arraySnapshot(),
                                                                               handler: routeMatch.handler)
                try await writeResponse(to: outbound, response: computedResponse)
                
            } catch let error as IncomingRequestError {
                // Any HTTP parsing error that would prevent us from responding will already be handled internally by NIO's HTTP pipeline handler
                // If we are here there is probably something wrong with just the body.
                
                // TODO: Make error customization more elegant and get rid of this if...
                if error == .notFound {
                    try await writeResponse(to: outbound, response: notFoundResponse)
                } else {
                    try await writeResponse(to: outbound, response: error.correspondingHTTPResponse())
                }
                throw error
            } catch {
                // We don't respond here bc there is no guarantee that the connection is still open.
                throw error
            }
        }
    }
}
