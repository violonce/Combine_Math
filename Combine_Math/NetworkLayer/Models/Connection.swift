//
//  Connection.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import Foundation

// Represents a direct connection between two cities.
// Stores the destination and transportation cost.
struct Connection: Identifiable, Hashable {
    let id = UUID()
    let destination: String
    let cost: Int
}
