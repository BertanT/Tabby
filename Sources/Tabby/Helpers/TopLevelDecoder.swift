//
//  TopLevelDecoder.swift
//  Tabby
//
//  Created by M. Bertan Tarakçıoğlu on 5/14/26.
//

import Foundation

// Same story with TopLevelEncoder...
public protocol TopLevelDecoder {
    associatedtype Input
    func decode<T: Decodable>(_ type: T.Type, from: Input) throws -> T
}

extension JSONDecoder: TopLevelDecoder { }
extension PropertyListDecoder: TopLevelDecoder { }
