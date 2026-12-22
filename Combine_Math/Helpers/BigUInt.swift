//
//  BigUInt.swift
//  TestTask
//
//  Created by Илья on 22.12.2026.
//

import Foundation

// Stores an unsigned integer of arbitrary practical size using decimal digits.
struct BigUInt {
    private var digits: [UInt8]

    init(_ value: UInt64) {
        digits = String(value).reversed().compactMap {
            $0.wholeNumberValue.map(UInt8.init)
        }
    }

    // Multiplies the number by a small integer.
    mutating func multiply(by multiplier: UInt64) {
        guard multiplier != 0 else {
            digits = [0]
            return
        }

        var carry: UInt64 = 0

        for index in digits.indices {
            let product = UInt64(digits[index]) * multiplier + carry

            digits[index] = UInt8(product % 10)
            carry = product / 10
        }

        while carry > 0 {
            digits.append(UInt8(carry % 10))
            carry /= 10
        }
    }

    // Divides the number by an integer.
    // The remainder is discarded because Catalan's recurrence is exact.
    mutating func divide(by divisor: UInt64) {
        guard divisor > 0 else { return }

        var remainder: UInt64 = 0

        for index in digits.indices.reversed() {
            let current = remainder * 10 + UInt64(digits[index])

            digits[index] = UInt8(current / divisor)
            remainder = current % divisor
        }

        // Removes leading zeros while keeping at least one digit.
        while digits.count > 1 && digits.last == 0 {
            digits.removeLast()
        }
    }

    var description: String {
        digits.reversed().map(String.init).joined()
    }
}
