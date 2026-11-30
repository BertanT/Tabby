//
//  Trie.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 5/31/26.
//

import Foundation

/// A type to represent the individual nodes of the `RouteTrie` type
final class TrieNode {
    /// The ``RequestHandler`` closure that we run when this node represents a full HTTP route
    ///
    /// This will be nil for a node which does not represent a route that will respond to an HTTP request.
    /// For example, in the trie of a server with path `/images/clarus.png`, if the server does not have a gallery page,
    /// the node for the `/images/` path will not have a handler since that path will nor respond to a request.
    var handler: RequestHandler?
    
    /// The dictionary of pre defined, exact match children for this node
    ///
    /// A node can have multiple children with exact matches like home/blog, home/about
    var exactMatchChildren: [String: TrieNode] = [:]
    
    /// The single child of this node that is a path parameter.
    ///
    /// A node can only have one url parameter match child like home/<any string here>
    var parameterMatchChild: (key: String, node: TrieNode)?
    
    /// Returns`True` if this node has no children or a handler associated with it.
    var isEmpty: Bool {
        return handler == nil && exactMatchChildren.isEmpty && parameterMatchChild == nil
    }
    
    /// Creates a new, manually deep copied node object from this one
    ///
    /// This is probably unnecessary and we could get away with making the entire data type a struct
    /// But just because it might be a little faster to only deep copy when needed
    /// and exploring around is fun, I wanted to implement it myself.
    func deepCopy() -> TrieNode {
        let new = TrieNode()
        
        // This works because Swift always deep copies value types
        new.handler = handler
        new.exactMatchChildren = exactMatchChildren.mapValues { $0.deepCopy() }
        if let parameterMatchChild {
            new.parameterMatchChild = (parameterMatchChild.key,
                                       parameterMatchChild.node.deepCopy())
        }
        
        return new
    }
}
