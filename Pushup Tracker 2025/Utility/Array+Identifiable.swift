//
//  Array+Identifiable.swift
//  Pushup Tracker 2025
//
//  Created by Stephen Liddle on 9/3/25.
//

import Foundation

extension Array where Element: Identifiable {
    mutating func update(_ element: Element) {
        if let index = firstIndex(where: { $0.id == element.id }) {
            self[index] = element
        }
    }
}
