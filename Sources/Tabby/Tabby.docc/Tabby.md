# ``Tabby``
<!--
@Metadata {
    @PageImage(purpose: icon, source: "TabbyLogo@0.2x", alt: "A cartoon drawing of a tabby cat sitting in a cardboard box as the framework logo")
    @PageColor(purple)
}-->

![A cartoon drawing of a tabby cat sitting in a cardboard box as the framework logo](Sources/Tabby/Tabby.docc/Resources/TabbyLogo@0.2x.png)

Tabby is a minimal, fully concurrent HTTP 1.1 server based on SwiftNIO.

- Easy to use design inspired by Hummingbird and ExpressJS
- **Live route registration and deletion without server restart with copy on write**
- Middleware support
- Built around structured concurrency
- Friendly abstractions and initializers of requests/responses that carry plaintext, HTML, JSON (and other codeables)
- Enum based access to common HTTP headers and a convenient security header setup function
- Cute 404 response
- macOS and full Linux Support
- Detailed DocC documentation and a quick start guide included in the box!

> [!WARNING]
> Please do keep in mind that I consider this an "alpha" version as I still have breaking API changes and improvements 
> underway. They will be mostly be to make adding headers to responses easier. Linux will also be fully supported in the
> upcoming release, since there are only tiny changes needed to get 
> it working! Until then, I hope you enjoy what I have built so far, and please wish me luck with my finals! Feel free
> to reach out to me with any questions you may have

## Hello!

It's so nice to see that you are interested in using the same HTTP server that powers the Cat Distribution System. Join
us as we walk you through the fundamentals.

You don't need any sort of advanced experience to use this framework, but understanding concurrency is important for this
guide and building robust web apps going forward. If you need a refresher, please feel free to check out
[this section of the *The Swift Programming Language*](https://docs.swift.org/latest/documentation/the-swift-programming-language/concurrency). 
It is a great read! [Paul Hudson's *Hacking With Swift*](https://www.hackingwithswift.com) also has great tutorials if
you ever feel stuck!

## Get Set Up
We will use Tabby in an executable swift package. You should be able to use Tabby with other types of swift packages or
even apps. Apple platforms other than macOS will probably have sandboxing caveats. Windows is currently not supported
as SwiftNIO does not run on it yet.

In a terminal create a new CLI app, then launch Xcode (or the IDE of your choice) within your project directory.

```bash
mkdir TabbyHello
cd TabbyHello
swift package init --type executable
open Package.swift
```

Now, open the `Package.swift` file and add Tabby as a dependency for your executable target. We also need to specify
the lowest deployment target since Tabby requires at least macOS 14.

> Note: This line will not affect Linux compatibility and your Linux version should not matter in most cases, but you
> still need to add it. Just make sure have the latest version of Swift available!

Your code should look like this.

```swift
let package = Package(
    name: "TabbyHello",
    // Add lowest deployment target
    platforms: [
        .macOS(.v14)
    ],
    // Specify the dependencies argument and add the Tabby package in it
    dependencies: [
        .package(url: "https://github.com/bertant/tabby.git", from: "1.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "TabbyHello",
            // Add the dependencies argument to your target and add the Framework
            // from the package to our target
            dependencies: [
                .product(name: "Tabby", package: "Tabby")
            ],
            swiftSettings: [
                .enableUpcomingFeature("ApproachableConcurrency"),
            ],
        ),
    ]
)
```

Finally, open the `TabbyHello.swift` file under the `Tabby/Sources/` directory, and `import Tabby` at the top of the
file. Build the project to ensure everything is in order before we move on.

## Creating Your First Web Service
We will continue our work on `TabbyHello.swift`. First, we need an `async` function to run our server.
By marking `main()` as `async throws`, Swift will handle the concurrency context for us and any unhandled errors just
get printed to our terminal as the app gets terminated. In a production app you will definitely want to handle these
properly.

```swift
import Tabby

@main
struct TabbyHello {
    static func main() async throws { // This line!
        print("Hello, world!")
    }
}

```

Now, replace the `main()` function body with the following example of a minimal server.

```swift
static func main() async throws {
    let app = Tabby()
    
    try app.addRoute(method: .GET, path: "/") { request in // We don't use it here, you should normally ignore with _
        // Default response code is 200 OK with empty user headers
        return Response(plainText: "meow")
    }
    
    try await app.serve()
}
```

Go ahead and build the project. While the process is running, send a request to your server using `curl` in a new terminal -
you will get a plaintext reply! You may also navigate to <http://localhost:8080> in your browser.

```bash
cookie@MacBook-Neo ~> curl localhost:8080
meow⏎
```

In the code above, we start by initializing an instance of Tabby. There are additional initializer arguments to customize
console logging but we stick to the defaults here. See ``Tabby/init(enableLogging:loggerOptions:notFoundResponse:)``
if you are curious about the details.

Then, we add our first route to our app using the ``Tabby/addRoute(method:path:handler:)`` method. In the arguments we
specify the HTTP method and the path relative to the root of our site. The path string should not include any other URL 
component other than an optional path parameter. Tabby automatically handles URL encoding for special characters in the
string you pass in and also does path normalization for all incoming requests.

> Note: Tabby currently does not support wildcard or regex path matching. You can utilize path parameters or add custom
> logic in your middleware as a workaround.

The ``Tabby/Request`` and ``Tabby/Response`` types are Tabby's custom abstractions which are at a higher level than
`SwiftNIO`. They provide a simple way to extract data about what a client asks for and makes it easy to build what you
want to send back to them.

The last argument is a closure that must return a ``Tabby/Response``, which we will send back to our client. This is an
asynchronous closure for any concurrent compute you may want to do and it conveniently gives you access to the incoming
``Tabby/Request``. Precisely, the closure is a `typealias` defined as follows:

```swift
/// The handler closure for our HTTP requests
public typealias RequestHandler = @Sendable (Request) async throws -> Response
```

Inside the closure, we create a plaintext response that just sends the word "meow" to clients using the 
``Tabby/Response/init(plainText:charset:status:userHeaders:)`` method. There are many more convenience initializers
tailored for different types of responses.

Tabby sends error responses that are not specific to your application including *404 Not Found* and *400 Bad Request*
automatically without additional setup. Advanced users can customize these error responses too.

## The Request Type
As mentioned before, the request will be given to you in handler closures so you can use its head and body data in
building a response. For anything we don't cover here, please do check out the documentation page for ``Tabby/Request``
for a full breakdown of properties and methods.      

### Extracting Headers
Tabby provides an easy way to access most frequently used HTTP headers using dot notation with the 
``Tabby/HTTPHeaderName`` type. Don't worry - you can always pass in a regular old string for any custom headers.
Likewise, you get the same dot notation for status codes through the ``HTTPResponseStatus`` type, courtesy of SwiftNIO.

> Tip: You can initialize instances of ``HTTPResponseStatus`` type using a numeric status code, and also get the status code
> of an instance using the ``HTTPResponseStatus/code`` method.

Below, we have an endpoint that reads authorization header to validate a token and sends a reply accordingly.

```swift
try app.addRoute(method: .GET, path: "/") { request in
    // We can read the header with the custom HTTPHeaderName type!
    if request.getHeader(.authorization) == "Bearer Catnip123*" {
        return Response(plainText: "Welcome to the treat vault!")
    } else {
        // We override the status code with the appropriate one with the NIO HTTPStatusCode type
        return Response(plainText: "Wrong password", status: .unauthorized)
    }
}
```

> Warning: Do not ever use an authentication scheme like this one in production. It is highly insecure and is included
> for illustrative purposes only.

We can add a header to `curl` using the `-H` argument and test the code like this:

```bash
cookie@MacBook-Neo ~> curl -H "Authorization: Bearer Catnip123*" localhost:8080
Welcome to the treat vault!⏎
```

### Query and Path Parameters
Whenever a request includes query parameters followed by a question mark in the URL, Tabby extracts them
automatically.

Imagine your app had  a `Cat` data type and a singleton actor to keep a concurrency safe list of your cats.
Having an actor here makes sure that there will not be data races between different concurrent tasks trying
to read or modify our list by automatically serializing access. Check out the concurrency chapter I linked
at the start of this tutorial to learn more!

```swift
import Foundation

struct Cat: Sendable, Codable {
    enum Color: String, Codable {
        case orange, tuxedo, calico
    }
    
    let color: Color
    let name: String
    let favoriteToy: String
}

actor Inventory {
    private(set) var cats = [
        Cat(color: .orange, name: "Pumpkin", favoriteToy: "Mr Truffles' toy mouse"),
        Cat(color: .orange, name: "Lemon", favoriteToy: "laptop charger"),
        Cat(color: .orange, name: "Woodstock", favoriteToy: "snoopy plush"),
        
        Cat(color: .tuxedo, name: "Mr Truffles", favoriteToy: "mouse"),
        Cat(color: .tuxedo, name: "Cocoa", favoriteToy: "laser pointer"),
        
        Cat(color: .calico, name: "Cookie", favoriteToy: "kitchen timer"),
        Cat(color: .calico, name: "Jelly", favoriteToy: "ball of yarn"),
    ]
    
    static let shared = Inventory()
    
    private init() { }
    
    /// Filters all cats by colors and returns the results in an array.
    func getCatsWithColor(_ color: Cat.Color) -> [Cat] {
        return self.cats.filter { $0.color == color }
    }
    
    /// Returns the cat with the specified name from the inventory.
    /// Name matches ignore case!
    func getCatWithName(_ name: String) -> Cat? {
        return self.cats.first(where: { $0.name.lowercased() == name.lowercased() } )
    }
}
```

Now, consider a *cats page* that uses an optional query parameter to filter them by color on responses.

```swift
try app.addRoute(method: .GET, path: "/cats") { request in
    guard let colorName = request.firstQueryParameter(matching: "color"),
            let color = Cat.Color(rawValue: colorName) else {
        // Send back all cats if the user did not query at all.
        return try Response(asJSON: await Inventory.shared.cats)
    }
    
    return try Response(asJSON: await Inventory.shared.getCatsWithColor(color))
}

```

Each query parameter is of the Foundation data type: `URLQueryItem`. We take advantage of the
``Tabby/Request/firstQueryParameter(matching:)`` method to get the value of the *first* query parameter matching the
name we provided. We then use the color string we get to filter out the right cats.

In the rare cases where you may have multiple query parameters with the same name, you should refer to the
``Tabby/Request/allQueryParameters(matching:)`` method.

Since the `Cat` data type is `Codable`, we chose to send our response as JSON instead of plaintext! You just give Tabby
an instance of an `Encodable` data type with ``Tabby/Response/init(asJSON:status:userHeaders:)``, and it takes care of
the rest!

In your terminal, you can now ask for calico cats like so. We use the `jq` utility to make the JSON output pretty.

```json
cookie@MacBook-Neo ~> curl -s localhost:8080/cats?color=calico | jq
[
    {
    "color": "calico",
    "name": "Cookie",
    "favoriteToy": "Kitchen timer"
    },
    {
    "color": "calico",
    "name": "Jelly",
    "favoriteToy": "Ball of yarn"
    }
]
```

---

Path parameters make it easy to add multiple dynamically defined paths to your app at once by turning the last path
component into a variable. This is incredibly common in cases where a website tree is determined by a saved list of
values that get updated frequently. Examples include user profile pages and articles on a blog post.

Speaking of profile pages, let's create some for our cats using path parameters.

```swift
try app.addRoute(method: .GET, path: "/cats/:name") { request in
    // We access path parameters from a dictionary
    let name = request.pathParameters["name"] ?? ""
    
    // If we can't get a match return a cute 404 response
    guard let catMatch = await Inventory.shared.getCatWithName(name) else {
        return Response(plainText: "We don't know who \(name) is!", status: .notFound)
    }
    
    return Response(plainText: "Hi! I am the \(catMatch.color) cat \(catMatch.name). " +
                               "My favorite toy is \(catMatch.favoriteToy).")
}
```

Much like other web frameworks, we can add a leading `:` character to any of the path components. The name that follows
will then become the dictionary key we will use on ``Tabby/Request/pathParameters`` dictionary to read the literal 
string the client wrote in its place. In our case, this is the name of a cat!

As with any regular dictionary, the value we get from ``Tabby/Request/pathParameters`` is an optional. A common
misconception you may have is that you will just get `nil` for the parameter when the user makes a request to
just `/cats/`. One such request will simply result in the Tabby default 404 response - not the custom one we set up
here. This is because a `/cats/` route without path parameters does not exist at all in our application! Tabby will
only match this route handler when there is a path parameter following `/cats/`

The existence of a path parameter in the dictionary is completely dependent on what route you register and no request
can influence it. The dictionary values are optional simply because Swift has no way to know whether the name you wrote
for the parameter during path registration will match what key you write during lookup. And yes, you can add as many
path parameters to a route ass you want!

Enough talk though, let's test this out!

```bash
cookie@MacBook-Neo ~> curl localhost:8080/cats/mr%20truffles
Hi! I am the tuxedo cat Mr Truffles. My favorite toy is mouse.⏎
```

> Tip: URL encoding/decoding is done for you automatically everywhere. So in Tabby, you should never write
> `%20` in place of a space - nor do manual encoding of any other special character.

### Accessing Body Data
The body data of a request is simply a byte buffer and you can use it however you want! For most use cases though, 
Tabby has convenience methods to extract the body as a `Data` object, a `String`, or any custom `Decodable` data type
you want through the use of a decoder. The latter makes it really easy to parse JSON input, and we go over an example
of that below using ``Request/bodyDecodedObject(decoder:)``. For the other two, check out ``Request/bodyData()``
and ``Request/bodyString(charset:)``.

Let's build an endpoint to add new cats to our inventory! We begin with an extension to our `actor` to modify the array.

```swift
extension Inventory {
    /// Adds a new cat to the inventory or overwrites one if the name of the input cat matches an existing one
    /// Name matches ignore case!
    func addCat(newCat: Cat) {
        if let existingIndex = self.cats.firstIndex(where: { $0.name.lowercased() == newCat.name.lowercased() } ) {
            self.cats[existingIndex] = newCat
        } else {
            self.cats.append(newCat)
        }
    }
}
```

If there is a case insensitive cat name match in our inventory, this will update an existing entry. Otherwise, it will
add a new one. We follow with a simple endpoint to accompany it:

```swift
try app.addRoute(method: .POST, path: "/cats") { request in
    // Uses JSONDecoder as the default decoder and infers the cat type via a generic
    guard let newCat: Cat = try? request.bodyDecodedObject() else {
        return Response(plainText: "This does not seem like a valid cat :(", status:.badRequest)
    }
        
    await Inventory.shared.addCat(newCat)
    return Response(plainText: "Successfully updated cats!")
}
```

It is this easy to decode a JSON object into your custom type! The ``Request/bodyDecodedObject(decoder:)`` function
uses generics to infer the data type we want to decode into using the type annotation we provide (`:Cat`). The guard
makes sure that decoding does not throw an error or generate a `nil` result, then updates the inventory. Moreover, you
aren't limited to just JSON! You can pass in any decoder you wish into this function.

It should all sound pretty familiar if you have worked with JSON parsing in Swift before.
No worries if not! As per, usual Hacking With Swift has 
[a great article about it](https://www.hackingwithswift.com/read/7/3/parsing-json-using-the-codable-protocol).

Let's test it! In a festive fashion, Lemon's new favorite toy has become the Christmas tree at the Office. We can copy
one of the JSON outputs from the previous examples, modify the relevant field, and send the following POST request using
curl to update our records.

```bash
cookie@MacBook-Neo ~> curl -X POST --json '{"color": "orange","name": "Lemon","favoriteToy": "Christmas Tree"}'\
                      localhost:8080/cats/
Successfully updated cats!⏎
```

Check out Lemon's updated profile page now!

```bash
cookie@MacBook-Neo ~> curl localhost:8080/cats/lemon
Hi! I am the orange cat Lemon.My favorite toy is Christmas Tree.⏎
```

## Building Responses
Throughout this guide, we went over the most significant ways to create responses using all of the convenience
initializers that the ``Response`` type offers. Click on the link for a full list of them in the developer
documentation!

Much like a request, a response contains an HTTP head and optional body data. When you want to add body data, said 
initializers let you easily use a `ByteBuffer`, `Data`, plaintext `String`, HTML `String`, or a custom encodable type
(with `JSONEncoder` or other encoders).

The HTTP head includes the status code, headers, and other lower level metadata. As we saw in the previous section,
Tabby lets you set the status code descriptively using dot notation. When you don't set one explicitly, we default to
200 OK. We also set the `charset` and `content-type` headers for you where applicable.

As a quick example, let's upgrade our cat profiles from before to HTML instead of plaintext.

```swift
try app.addRoute(method: .GET, path: "/cats/:name") { request in
    // We access path parameters from a dictionary
    let name = request.pathParameters["name"] ?? ""
    
    // If we can't get a match return a cute 404 response
    guard let catMatch = await Inventory.shared.getCatWithName(name) else {
        let notFoundHTML =
        """
        <h1>Kitty Not Found</h1>
        Unfortunately, we don't know who <em>\(name)</em> is!
        """
        
        return Response(html: notFoundHTML, status: .notFound)
    }
    
    let html =
    """
    <h1>\(catMatch.name.capitalized)</h1>
    <b>Color:</b> \(catMatch.color.rawValue.capitalized)
    <br>
    <b>Bio:</b> Hello! My favorite toy is \(catMatch.favoriteToy)
    """
    
    return Response(html: html)
}

```

Navigate to this page in your browser this time, and you will see that we are rendering proper HTML now!

> Tip: If you are using HTML heavily in your server, you may want to check out projects like
> [John Sundell's Plot](https://github.com/JohnSundell/Plot) package which let you build web pages in a declarative
> fashion similar to how you build views with SwiftUI.

Lastly, let's talk about headers on responses.

---

#### More to come here as I push through my finals :) 

---

## Middleware

## Async Path and Middleware Registration

## A Quick Note About Security
All data you receive with a request is tainted input and could be malicious with an intent to exploit your application.
While Tabby does try to establish a secure server for you, it is just the messenger.  What you end up doing with the
data you receive from a random stranger becomes your own responsibility. 

In a production app, you should always
sanitize the input you receive via requests appropriate to its intended use case. For example, if you had a static file
server and did not validate the path being requested, you could accidentally end up giving the entire internet access
to your personal files! 

All of the examples given here are simplified to make the content more digestible and many of them, especially the
token validation one below, do not reflect security best practices. So, please do your own research about designing
secure web applications before you release anything into the wild!

### Thank You
The very cute hand drawn logo for Tabby, if I say so myself,
was designed by [Anday Gün Derya](https://www.linkedin.com/in/anday-gün-derya-35062a2b2/).
Many thanks to her for all the emotional support and encouragement as well!

These blog posts were so helpful in helping me learn all about SwiftNIO.
I don't think I would have been able to learn all of this stuff so easily without them,
and I highly suggest checking them out if you are at all curious about how I built Tabby.
* <https://swiftonserver.com/using-swiftnio-fundamentals/>
* <https://swiftonserver.com/using-swiftnio-channels/>
* <https://swiftonserver.com/building-swiftnio-clients/>
* <https://www.alwaysrightinstitute.com/microexpress/>
* <https://www.alwaysrightinstitute.com/microexpress-nio/>
* <https://www.alwaysrightinstitute.com/microexpress-nio-templates/>
* <https://www.alwaysrightinstitute.com/microexpress-nio2/>
* <https://www.alwaysrightinstitute.com/network-framework/>

###### Copyright (C) 2026 Mehmet Bertan Tarakcioglu
