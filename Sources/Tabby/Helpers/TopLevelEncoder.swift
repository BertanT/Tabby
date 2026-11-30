//
//  Untitled.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 5/14/26.
//

import Foundation

// Made a custom implementation of the same type on Combine
// (Since Combine doesn't work on Linux
// Put it here so that we can have a generic encoder type for Responses
public protocol TopLevelEncoder {
    func encode<T: Encodable>(_ value: T) throws -> Data
}

// These are the encoders provided by Apple.
extension JSONEncoder: TopLevelEncoder { }
extension PropertyListEncoder: TopLevelEncoder { }

// If you have a custom encoder with a .encode(...) method
// extend it in the same way to make it work with Tabby
