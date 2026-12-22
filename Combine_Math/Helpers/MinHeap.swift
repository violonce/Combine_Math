//
//  MinHeap.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import Foundation

struct QueueNode {
    let cityIndex: Int
    let cost: Int
}

import Foundation

// Maintains a binary min-heap ordered by path cost.
struct MinHeap {
    private var elements: [QueueNode] = []

    // Adds a new candidate and restores the heap property.
    mutating func insert(_ node: QueueNode) {
        elements.append(node)
        siftUp(from: elements.count - 1)
    }

    // Removes the candidate with the lowest path cost.
    mutating func removeMinimum() -> QueueNode? {
        guard !elements.isEmpty else {
            return nil
        }

        if elements.count == 1 {
            return elements.removeLast()
        }

        let minimum = elements[0]
        elements[0] = elements.removeLast()

        siftDown(from: 0)

        return minimum
    }

    // Moves an element up while it is smaller than its parent.
    private mutating func siftUp(from index: Int) {
        var child = index

        while child > 0 {
            let parent = (child - 1) / 2

            guard elements[child].cost < elements[parent].cost else {
                break
            }

            elements.swapAt(child, parent)
            child = parent
        }
    }

    // Moves an element down until the smallest child is no longer smaller.
    private mutating func siftDown(from index: Int) {
        var parent = index

        while true {
            let left = parent * 2 + 1
            let right = parent * 2 + 2
            var smallest = parent

            if left < elements.count,
               elements[left].cost < elements[smallest].cost {
                smallest = left
            }

            if right < elements.count,
               elements[right].cost < elements[smallest].cost {
                smallest = right
            }

            guard smallest != parent else {
                break
            }

            elements.swapAt(parent, smallest)
            parent = smallest
        }
    }
}
