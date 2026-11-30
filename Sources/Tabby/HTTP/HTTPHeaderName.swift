//
//  HTTPHeaderName.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 7/3/26.
//

// Taken from https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Headers
// with help from Claude

/// Abstraction for common HTTP header names.
/// If the one you need is not here, you can either extend this struct or use a `String` with `HTTPHeaders` subscripts.
public struct HTTPHeaderName: RawRepresentable, Sendable, Hashable, ExpressibleByStringLiteral {
    public let rawValue: String
 
    public init(rawValue: String) {
        self.rawValue = rawValue
    }
 
    public init(stringLiteral value: String) {
        self.rawValue = value
    }
 
    // MARK: - Authentication
 
    /// Contains the credentials to authenticate a user agent with a server.
    /// Request header.
    public static let authorization = HTTPHeaderName("Authorization")
 
    /// Defines the authentication method that should be used to access a resource.
    /// Response header.
    public static let wwwAuthenticate = HTTPHeaderName("WWW-Authenticate")
 
    /// Contains the credentials to authenticate a user agent with a proxy server.
    /// Request header.
    public static let proxyAuthorization = HTTPHeaderName("Proxy-Authorization")
 
    /// Defines the authentication method that should be used to access a resource behind a proxy server.
    /// Response header.
    public static let proxyAuthenticate = HTTPHeaderName("Proxy-Authenticate")
 
    // MARK: - Caching
 
    /// Directives for caching mechanisms in both requests and responses.
    public static let cacheControl = HTTPHeaderName("Cache-Control")
 
    /// Implementation-specific header for backwards compatibility with HTTP/1.0 caches.
    public static let pragma = HTTPHeaderName("Pragma")
 
    /// The time in seconds the object has been in a proxy cache.
    /// Response header.
    public static let age = HTTPHeaderName("Age")
 
    /// General warning information about possible problems.
    /// Deprecated.
    public static let warning = HTTPHeaderName("Warning")
 
    // MARK: - Conditionals
 
    /// The date/time after which the response is considered stale.
    public static let expires = HTTPHeaderName("Expires")
 
    /// The last modification date of the resource, used to compare several versions of the same resource.
    public static let lastModified = HTTPHeaderName("Last-Modified")
 
    /// A unique string identifying the version of the resource. Conditional requests using
    /// If-Match and If-None-Match use this value.
    public static let etag = HTTPHeaderName("ETag")
 
    /// Makes the request conditional, and applies the method only if the stored resource
    /// matches one of the given ETags.
    public static let ifMatch = HTTPHeaderName("If-Match")
 
    /// Makes the request conditional, and applies the method only if the stored resource
    /// doesn't match any of the given ETags.
    public static let ifNoneMatch = HTTPHeaderName("If-None-Match")
 
    /// Makes the request conditional, and expects the resource to be transmitted only if
    /// it has been modified after the given date.
    public static let ifModifiedSince = HTTPHeaderName("If-Modified-Since")
 
    /// Makes the request conditional, and expects the resource to be transmitted only if
    /// it has not been modified after the given date.
    public static let ifUnmodifiedSince = HTTPHeaderName("If-Unmodified-Since")
 
    /// Determines how to match request headers to decide whether a cached response can be used.
    public static let vary = HTTPHeaderName("Vary")
 
    // MARK: - Connection Management
 
    /// Controls whether the network connection stays open after the current transaction finishes.
    public static let connection = HTTPHeaderName("Connection")
 
    /// Controls how long a persistent connection should stay open.
    public static let keepAlive = HTTPHeaderName("Keep-Alive")
 
    // MARK: - Content Negotiation
 
    /// Informs the server about the types of data that can be sent back.
    public static let accept = HTTPHeaderName("Accept")
 
    /// Informs the server about which encoding the client is able to understand.
    public static let acceptEncoding = HTTPHeaderName("Accept-Encoding")
 
    /// Informs the server about the human language the client prefers.
    public static let acceptLanguage = HTTPHeaderName("Accept-Language")
 
    // MARK: - Content Headers
 
    /// The size of the resource, in decimal number of bytes.
    public static let contentLength = HTTPHeaderName("Content-Length")
 
    /// Indicates the media type of the resource.
    public static let contentType = HTTPHeaderName("Content-Type")
 
    /// Indicates the encoding applied to the representation.
    public static let contentEncoding = HTTPHeaderName("Content-Encoding")
 
    /// Describes the language(s) intended for the audience of the content.
    public static let contentLanguage = HTTPHeaderName("Content-Language")
 
    /// Indicates an alternate location for the returned data.
    public static let contentLocation = HTTPHeaderName("Content-Location")
 
    /// Indicates if the resource transmitted should be displayed inline or as an attachment.
    public static let contentDisposition = HTTPHeaderName("Content-Disposition")
 
    /// A digest of the stream of octets framed in a message.
    public static let contentDigest = HTTPHeaderName("Content-Digest")
 
    // MARK: - CORS
 
    /// Indicates whether the response can be shared with requesting code from the given origin.
    public static let accessControlAllowOrigin = HTTPHeaderName("Access-Control-Allow-Origin")
 
    /// Indicates which headers can be exposed as part of the response by listing their names.
    public static let accessControlExposeHeaders = HTTPHeaderName("Access-Control-Expose-Headers")
 
    /// Indicates how long the results of a preflight request can be cached.
    public static let accessControlMaxAge = HTTPHeaderName("Access-Control-Max-Age")
 
    /// Indicates whether the actual request can be made using credentials.
    public static let accessControlAllowCredentials = HTTPHeaderName("Access-Control-Allow-Credentials")
 
    /// Used in response to a preflight request to indicate which HTTP methods can be used.
    public static let accessControlAllowMethods = HTTPHeaderName("Access-Control-Allow-Methods")
 
    /// Used in response to a preflight request to indicate which HTTP headers can be used.
    public static let accessControlAllowHeaders = HTTPHeaderName("Access-Control-Allow-Headers")
 
    /// Used when issuing a preflight request to let the server know which headers will be used.
    public static let accessControlRequestHeaders = HTTPHeaderName("Access-Control-Request-Headers")
 
    /// Used when issuing a preflight request to let the server know which method will be used.
    public static let accessControlRequestMethod = HTTPHeaderName("Access-Control-Request-Method")
 
    /// Indicates where a fetch originates from.
    public static let origin = HTTPHeaderName("Origin")
 
    /// Specifies origins that are allowed to see values of attributes retrieved via features of
    /// the Resource Timing API, which would otherwise be reported as zero due to cross-origin restrictions.
    public static let timingAllowOrigin = HTTPHeaderName("Timing-Allow-Origin")
 
    // MARK: - Cookies
 
    /// Contains stored HTTP cookies previously sent by the server with Set-Cookie.
    public static let cookie = HTTPHeaderName("Cookie")
 
    /// Sends cookies from the server to the user agent.
    public static let setCookie = HTTPHeaderName("Set-Cookie")
 
    // MARK: - Downloads
 
    /// Indicates if the resource transmitted should be displayed inline or downloaded.
    /// Duplicate of contentDisposition included for discoverability.
    public static let contentTransferEncoding = HTTPHeaderName("Content-Transfer-Encoding")
 
    // MARK: - Message Body Information
 
    /// Specifies the transfer encodings the user agent is willing to accept.
    public static let te = HTTPHeaderName("TE")
 
    /// Specifies the form of encoding used to safely transfer the resource to the user.
    public static let transferEncoding = HTTPHeaderName("Transfer-Encoding")
 
    /// Allows the sender to include additional fields at the end of chunked messages.
    public static let trailer = HTTPHeaderName("Trailer")
 
    // MARK: - Redirects
 
    /// Indicates the URL to redirect a page to.
    public static let location = HTTPHeaderName("Location")
 
    /// Directs the browser to reload the page or redirect to another.
    public static let refresh = HTTPHeaderName("Refresh")
 
    // MARK: - Request Context
 
    /// Contains an Internet email address for a human user who controls the requesting user agent.
    public static let from = HTTPHeaderName("From")
 
    /// Specifies the domain name of the server and optionally the TCP port number.
    public static let host = HTTPHeaderName("Host")
 
    /// The address of the previous web page from which a link to the currently requested page was followed.
    public static let referer = HTTPHeaderName("Referer")
 
    /// Governs which referrer information should be included with requests.
    public static let referrerPolicy = HTTPHeaderName("Referrer-Policy")
 
    /// Contains a characteristic string that allows network protocol peers to identify the
    /// application type, operating system, software vendor, or software version.
    public static let userAgent = HTTPHeaderName("User-Agent")
 
    // MARK: - Response Context
 
    /// Lists the set of HTTP request methods supported by a resource.
    public static let allow = HTTPHeaderName("Allow")
 
    /// Contains information about the software used by the origin server to handle the request.
    /// Should be suppressed in production for security reasons.
    public static let server = HTTPHeaderName("Server")
 
    // MARK: - Range Requests
 
    /// Indicates if the server supports range requests, and if so in which unit the range can be expressed.
    public static let acceptRanges = HTTPHeaderName("Accept-Ranges")
 
    /// Indicates the part of a document that the server should return.
    public static let range = HTTPHeaderName("Range")
 
    /// Creates a conditional range request that is only fulfilled if the given etag or date
    /// matches the remote resource. Used to prevent downloading two ranges from incompatible versions.
    public static let ifRange = HTTPHeaderName("If-Range")
 
    /// Indicates where in a full body message a partial message belongs.
    public static let contentRange = HTTPHeaderName("Content-Range")
 
    // MARK: - Security
 
    /// Allows a server to declare an embedder policy for a given document.
    public static let crossOriginEmbedderPolicy = HTTPHeaderName("Cross-Origin-Embedder-Policy")
 
    /// Prevents other domains from opening/controlling a window.
    public static let crossOriginOpenerPolicy = HTTPHeaderName("Cross-Origin-Opener-Policy")
 
    /// Prevents other domains from reading the response of the resources to which this header is applied.
    public static let crossOriginResourcePolicy = HTTPHeaderName("Cross-Origin-Resource-Policy")
 
    /// Controls resources the user agent is allowed to load for a given page.
    public static let contentSecurityPolicy = HTTPHeaderName("Content-Security-Policy")
 
    /// Allows web developers to experiment with policies by monitoring their effects.
    public static let contentSecurityPolicyReportOnly = HTTPHeaderName("Content-Security-Policy-Report-Only")
 
    /// Provides a mechanism to allow and deny the use of browser features in a website's own frame,
    /// and in iframes that it embeds.
    public static let permissionsPolicy = HTTPHeaderName("Permissions-Policy")
 
    /// Force communication using HTTPS instead of HTTP.
    public static let strictTransportSecurity = HTTPHeaderName("Strict-Transport-Security")
 
    /// Sends a signal to the server expressing the client's preference for an encrypted and
    /// authenticated response, and that it can successfully handle the upgrade-insecure-requests directive.
    public static let upgradeInsecureRequests = HTTPHeaderName("Upgrade-Insecure-Requests")
 
    /// Prevents the browser from MIME-sniffing a response away from the declared content type.
    public static let xContentTypeOptions = HTTPHeaderName("X-Content-Type-Options")
 
    /// Indicates whether a browser should be allowed to render a page in a frame, iframe, embed or object.
    /// Superseded by the frame-ancestors CSP directive.
    public static let xFrameOptions = HTTPHeaderName("X-Frame-Options")
 
    /// May be set by hosting environments or other frameworks and contains information about them
    /// while not providing any usefulness to the application or its visitors.
    /// Should be suppressed in production for security reasons.
    public static let xPoweredBy = HTTPHeaderName("X-Powered-By")
 
    /// Enables cross-site scripting filtering. Now deprecated in favor of CSP.
    /// Deprecated.
    public static let xXSSProtection = HTTPHeaderName("X-XSS-Protection")
 
    // MARK: - Server-Sent Events
 
    /// Used to specify a server endpoint for the browser to send warning and error reports to.
    public static let reportTo = HTTPHeaderName("Report-To")
 
    // MARK: - Transfer Coding
 
    /// Specifies the form of encoding used to safely transfer the payload body to the user.
    /// Duplicate of transferEncoding included for discoverability.
    public static let contentCoding = HTTPHeaderName("Content-Coding")
 
    // MARK: - WebSockets
 
    /// Upgrades an existing protocol to a different protocol.
    public static let upgrade = HTTPHeaderName("Upgrade")
 
    // MARK: - Other
 
    /// Indicates expectations that need to be fulfilled by the server to properly handle the request.
    public static let expect = HTTPHeaderName("Expect")
 
    /// Uniquely identifies the request so that the server can ignore duplicate requests.
    public static let idempotencyKey = HTTPHeaderName("Idempotency-Key")
 
    /// Used to identify the originating IP address of a client connecting through an HTTP proxy
    /// or load balancer.
    public static let xForwardedFor = HTTPHeaderName("X-Forwarded-For")
 
    /// Identifies the original host requested by the client in the Host HTTP request header.
    public static let xForwardedHost = HTTPHeaderName("X-Forwarded-Host")
 
    /// Identifies the protocol that a client used to connect to the proxy or load balancer.
    public static let xForwardedProto = HTTPHeaderName("X-Forwarded-Proto")
 
    /// Added by proxies, both forward and reverse proxies, and can appear in request and response headers.
    public static let via = HTTPHeaderName("Via")
 
    /// Controls DNS prefetching.
    public static let xDNSPrefetchControl = HTTPHeaderName("X-DNS-Prefetch-Control")
 
    /// Used to indicate how a web page is to be indexed within public search engine results.
    public static let xRobotsTag = HTTPHeaderName("X-Robots-Tag")
 
    /// Specifies the patch document formats accepted by the server.
    public static let acceptPatch = HTTPHeaderName("Accept-Patch")
 
    /// Used to inform the server about the context in which the request was initiated.
    public static let secFetchSite = HTTPHeaderName("Sec-Fetch-Site")
 
    /// Indicates the request's destination to the server.
    public static let secFetchDest = HTTPHeaderName("Sec-Fetch-Dest")
 
    /// Indicates the request initiator's mode to the server.
    public static let secFetchMode = HTTPHeaderName("Sec-Fetch-Mode")
 
    /// Indicates whether a navigation request was triggered by user activation.
    public static let secFetchUser = HTTPHeaderName("Sec-Fetch-User")
 
    /// Identifies the device's form factors to the web server.
    public static let secCHUA = HTTPHeaderName("Sec-CH-UA")
 
    /// Provides the user agent's branding and significant version information.
    public static let secCHUAMobile = HTTPHeaderName("Sec-CH-UA-Mobile")
 
    /// Indicates the underlying operating system/platform that the user agent is running on.
    public static let secCHUAPlatform = HTTPHeaderName("Sec-CH-UA-Platform")
 
    /// Clears browsing data (cookies, storage, cache) associated with the requesting website.
    public static let clearSiteData = HTTPHeaderName("Clear-Site-Data")
 
    /// Indicates the relationship between a request initiator's origin and its target's origin.
    public static let sourceMap = HTTPHeaderName("SourceMap")
 
    /// Links generated code to a source map, enabling the browser to reconstruct
    /// the original source and present it in the debugger.
    public static let xSourceMap = HTTPHeaderName("X-SourceMap")
}
