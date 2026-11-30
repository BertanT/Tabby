//
//  Trie.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 5/31/26.
//

import Foundation
import NIOHTTP1
import NIOConcurrencyHelpers

/// DO NOT USE THIS TYPE DIRECTLY! Refer to ``RouteStore`` conforming to `Sendable`
/// to avoid risking data races.
final class RouteTrie {
    private var methodRoots: [HTTPMethod: TrieNode] = [:]
    
    private func getOrMakeRoot(for method: HTTPMethod) -> TrieNode {
        // If there is already a root, return that
        if let node = methodRoots[method] {
            return node
        }
        // If there is no root, make a new root node
        let root = TrieNode()
        methodRoots[method] = root
        return root
    }
    
    /// DO NOT USE THIS TYPE DIRECTLY! Refer to ``RouteStore`` conforming to `Sendable`
    /// You should never need to have a deep copy of ``RouteStore``
    func deepCopy() -> RouteTrie {
        let new = RouteTrie()
        new.methodRoots = methodRoots.mapValues { $0.deepCopy() }
        return new
    }
    
    /// DO NOT USE THIS TYPE DIRECTLY! Refer to `RouteStore` conforming to `Sendable`
    /// to avoid risking data races.
    func unsafeSearch(method: HTTPMethod, uri: String) -> RouteMatch? {
        // Make sure we have a tree to search for a given method
        guard let root = methodRoots[method] else {
            return nil
        }
        
        // Make sure we are able to parse valid components from the URI
        guard let components = URLComponents(string: uri) else {
            return nil
        }
        
        var current = root
        var pathParameters: [String: String] = [:]
        
        for segment in components.normalizedPathSegments() {
            // First, try for an exact path match,
            // then, look if there is a parameter path match
            if let childNode = current.exactMatchChildren[segment] {
                current = childNode
            } else if let (key, childNode) = current.parameterMatchChild {
                // Don't forget to assign the parameter's value!
                pathParameters[key] = segment
                current = childNode
            } else {
                // If we are here, the segment tried to access a nonexistent node
                // Terminate early and return nil
                return nil
            }
        }
        
        // If we are here, we are out of segments and they led to an existing node
        // But we do not know if the node we are on is a valid endpoint.
        // All valid endpoints must have a handler defined, so make sure it has one.
        
        // We could have blog/photography/amsterdam defines, but not blog/photography
        // blog/photography would resolve just fine until here, and that is why we need this check.
        guard let handler = current.handler else {
            return nil
        }
        
        return (handler, pathParameters, components.queryItems ?? [])
    }
    
    /// DO NOT USE THIS TYPE DIRECTLY! Refer to `RouteStore` conforming to `Sendable`
    /// to avoid risking data races.
    func unsafeInsert(method: HTTPMethod, path: String, handler: @escaping RequestHandler) throws {
        guard let components = URLComponents(string: path) else {
            throw TriePathError.invalidPath(path)
        }
        guard components.onlyHasPath() else {
            throw TriePathError.notOnlyPath(path)
        }
        
        var current = getOrMakeRoot(for: method)
        
        for segment in components.normalizedPathSegments() {
            if segment.hasPrefix(":") {
                // This segment is a parameter!

                // Get rid of the colon
                let key = String(segment.dropFirst())
                
                // If there is an existing child node, set that to current and move on
                // If not, create a new parameter child with the user-provided key
                // Each node can only have one child like this! But that child can of course have its own children.
                if let child = current.parameterMatchChild {
                    current = child.node
                } else {
                    let newNode = TrieNode()
                    current.parameterMatchChild = (key: key, node: newNode)
                    current = newNode
                }
            } else {
                // This segment is an exact path!
                
                // Like before...
                // If there is an existing child node, set that to current and move on
                // If not, create a new child with the exact match segment name
                if let child = current.exactMatchChildren[segment] {
                    current = child
                } else {
                    let newNode = TrieNode()
                    current.exactMatchChildren[segment] = newNode
                    current = newNode
                }
            }
        }
        
        // At this point, we should currently be at the node that we wanted to insert.
        // Finish off by setting its handler :)
        current.handler = handler
    }
    
    /// DO NOT USE THIS TYPE DIRECTLY! Refer to `RouteStore` conforming to `Sendable`
    /// to avoid risking data races.
    private func recursiveDeleteHelper(from node: TrieNode, segments: ArraySlice<String>) throws -> Bool {
        // Recursively deletes an already segmented path from given root node by making it's handler
        // `nil` and getting rid of any node that are no longer needed.
        //
        // A node that has no children or handler, denoted by `TrieNode.isEmpty`,
        // and this is what decides in the recursive chain whether a parent should delete its child.
        
        // If there are no more segments, this must be the node we were asked to delete
        guard let currentSegment = segments.first else {
            node.handler = nil
            return node.isEmpty
        }
        
        if currentSegment.hasPrefix(":") {
            // This segment is a parameter
            // This will fail if the path we were asked to delete does not exist.
            // We should throw here to explicitly let the users of the API know that their call is not doing anything.
            guard let (_, childNode) = node.parameterMatchChild else {
                throw TriePathError.pathDoesNotExist
            }
            // If the child node is not longer needed, running this function recursively on the child node will return
            // true. Since we processed the first segment just now, we drop it!
            let shouldDeleteChild = try recursiveDeleteHelper(from: childNode, segments: segments.dropFirst())
            if shouldDeleteChild {
                node.parameterMatchChild = nil
            }
        } else {
            // This segment is an exact path
            // Same logic as above, but for the exact match child
            guard let childNode = node.exactMatchChildren[currentSegment] else {
                throw TriePathError.pathDoesNotExist
            }
            let shouldDeleteChild = try recursiveDeleteHelper(from: childNode, segments: segments.dropFirst())
            if shouldDeleteChild {
                node.exactMatchChildren.removeValue(forKey: currentSegment)
            }
        }
        
        return node.isEmpty
    }
    
    /// DO NOT USE THIS TYPE DIRECTLY! Refer to `RouteStore` conforming to `Sendable`
    /// to avoid risking data races.
    func unsafeDelete(method: HTTPMethod, path: String) throws {
        guard let root = methodRoots[method] else {
            throw TriePathError.pathDoesNotExist
        }
        guard let components = URLComponents(string: path) else {
            throw TriePathError.invalidPath(path)
        }
        guard components.onlyHasPath() else {
            throw TriePathError.notOnlyPath(path)
        }
        
        // If the top call of the recursive helper returns true, this means
        // that our root node for the given method is also empty and not needed!
        if try recursiveDeleteHelper(from: root, segments: components.normalizedPathSegments()[...]) {
            methodRoots.removeValue(forKey: method)
        }
    }
}
