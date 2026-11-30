//
//  MiddlewareStore.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 7/5/26.
//

import Atomics
import Foundation
import NIOHTTP1

/// Sendable wrapper type that stores an array of `(Middleware , UUID)` tuples.
///
/// Supports concurrent read/write operations through a custom Read-Copy-Update (RCU) implementation based on
/// Swift Atomics.
final class MiddlewareStore: @unchecked Sendable {
    /// A read only reference type representing the current state of our store at a given point in time for Swift Atomics,
    /// required for RCU.
    private final class MiddlewareBox: AtomicReference {
        /// The main ``MiddlewareStoreItem`` array keeping the underlying data of our store at a given state.
        let storeArray: [MiddlewareStoreItem]
        
        /// A simplified version of ``MiddlewareStore/storeArray`` that omits  IDs for convenience.
        let middlewareArray: [Middleware]
        
        init(_ storeArray: [MiddlewareStoreItem] = []) {
            self.storeArray = storeArray
            self.middlewareArray = storeArray.map(\.middleware)
        }
    }
    
    /// The managed atomic wrapping the middleware box, should not be exposed publicly!!!
    private let current = ManagedAtomic(MiddlewareBox())
    
    /// A snapshot array of all registered middleware.
    func arraySnapshot() -> [Middleware] {
        return current.load(ordering: .acquiring).middlewareArray
    }
    
    
    /// Appends a new middleware function into the store.
    ///
    /// - Parameters:
    ///   - middleware: The new middleware function to register into the store.
    /// - Returns: The `UUID` for the newly registered middleware function. Useful to keep for dynamic deletion later.
    @discardableResult
    func append(_ middleware: @escaping Middleware) -> UUID {
        let newMiddlewareID = UUID()
        safeMutator { newMiddlewareArray in
            newMiddlewareArray.append((middleware, newMiddlewareID))
        }
        return newMiddlewareID
    }
    
    /// Deletes a middleware function from the store.
    ///
    /// - Parameters:
    ///   - id: The `UUID` of the middleware you want to delete, obtained during the call of `append`.
    func delete(withID id: UUID) {
        safeMutator { newMiddlewareArray in
            newMiddlewareArray.removeAll { $0.id == id }
        }
    }
    
    /// A generalized method that allows copy on write modifications to be safely made to the store.
    ///
    /// See the implementations of ``MiddlewareStore/append(_:)`` and ``MiddlewareStore/delete(withID:)``
    ///
    /// - Parameters:
    ///   - action: This closure is where you do your modifications to the data within the read, copy, update operations.
    ///   It gives you access to the new, copied array of `(Middleware, UUID)` tuples, and you do any modifications
    ///   to it before it gets updated.
    private func safeMutator(action: (inout [MiddlewareStoreItem]) -> Void) {
        for _ in 0...1000 {
            let oldPointer = current.load(ordering: .acquiring)
            
            
            var newMiddleware = oldPointer.storeArray

            action(&newMiddleware)
            let newPointer = MiddlewareBox(newMiddleware)
            
            let (success, _) = current.compareExchange(
                expected: oldPointer,
                desired: newPointer,
                ordering: .acquiringAndReleasing
            )
            
            if success { return }
        }
        // If we are here, something must be very wrong.
        fatalError("[Tabby] An unexpected error happened while mutating the Middleware array :( " +
                   "This is most likely a bug with Tabby at MiddlewareStore.safeMutator(...) " +
                   "Please consider reporting it by creating an issue.")
    }
}
