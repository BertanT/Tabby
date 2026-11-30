//
//  RouteStore.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 6/6/26.
//
import Atomics
import NIOHTTP1

/// Sendable wrapper type that stores a ``RouteTrie``.
///
/// Supports concurrent read/write operations through a custom Read-Copy-Update (RCU) implementation based on
/// Swift Atomics.
final class RouteStore: @unchecked Sendable {
    /// A read only reference type representing the current state of our store at a given point in time for Swift Atomics,
    /// required for RCU.
    private final class TrieBox: AtomicReference {
        /// The underlying ``RouteTrie`` that stores our routes!
        let trie: RouteTrie
        
        
        init(_ trie: RouteTrie = RouteTrie()) {
            self.trie = trie
        }
    }
    
    /// The managed atomic wrapping ``RouteStore/TrieBox``, should not be exposed publicly!!!
    private let current = ManagedAtomic(TrieBox())
    
    /// Traverses the trie to find an HTTP route matching the given parameters.
    ///
    /// - Parameters:
    ///   - method: The HTTP method of the route you are looking for.
    ///   - uri:    The URI path of the route you are looking for, relative to the site root  (e.g. /images/clarus.png).
    /// - Returns:  A ``RouteMatch`` type including the handler method, path parameters, and query parameters;
    ///             or nil if not found.
    func search(method: HTTPMethod, uri: String) -> RouteMatch? {
        return current
            .load(ordering: .acquiring)
            .trie.unsafeSearch(method: method, uri: uri)
    }
    
    /// Creates and adds a new HTTP route to the store.
    ///
    /// - Parameters:
    ///   - method:  The HTTP method of the route you would like to add.
    ///   - path:    The URI path of the route you want to add to the store, relative to the site root  (e.g. /images/clarus.png).
    ///   - handler: The handler closure that you want this path to execute and and HTTP response.
    /// - Throws: ``PathError`` if `path` is not formatted correctly.
    func insert(method: HTTPMethod, path: String, handler: @escaping RequestHandler) throws {
        try safeMutator { newTrie in
            try newTrie.unsafeInsert(method: method, path: path, handler: handler)
        }
    }
    
    /// Deletes an HTTP route from the store.
    ///
    ///  - Parameters:
    ///     - method: The `HTTPMethod` of the route you would like to delete.
    ///     - path:   The URI path of the route you want to delete from the store, relative to the site root  (e.g. /images/clarus.png).
    ///  - Throws: ``PathError`` if `path` does not exist or is not formatted correctly.
    func delete(method: HTTPMethod, path: String) throws {
        try safeMutator { newTrie in
            try newTrie.unsafeDelete(method: method, path: path)
        }
    }
    
    /// A generalized method that allows copy on write modifications to be safely made to the store.
    ///
    /// See the implementations of ``RouteStore/append(_:)`` and ``RouteStore/delete(withID:)``
    ///
    /// - Parameters:
    ///   - action: This closure is where you do your modifications to the data within the read, copy, update.
    ///             operations, It gives you access to the new, copied `RouteTrie`, and you do any modifications
    ///             to it before it gets updated.
    private func safeMutator(action: (RouteTrie) throws -> Void) throws {
        for _ in 0...1000 {
            let oldPointer = current.load(ordering: .acquiring)
            let newTrie = oldPointer.trie.deepCopy()

            try action(newTrie)
            let newPointer = TrieBox(newTrie)
            
            let (success, _) = current.compareExchange(
                expected: oldPointer,
                desired: newPointer,
                ordering: .acquiringAndReleasing
            )
            
            if success { return }
        }
        // If we are here, something must be very wrong.
        fatalError("[Tabby] An unexpected error happened while mutating RouteTrie :( " +
                   "This is most likely a bug with Tabby at RouteStore.safeMutator(...) " +
                   "Please consider reporting it by creating an issue.")
    }
}
