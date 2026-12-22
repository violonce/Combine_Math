//
//  City.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import Foundation

// Represents a city and its directly connected destinations.
struct City: Identifiable, Hashable {
    var id: String { name }

    let name: String
    let connections: [Connection]
}
