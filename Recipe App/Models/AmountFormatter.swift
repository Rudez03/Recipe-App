//
//  AmountFormatter.swift
//  Recipe App
//
//  Created by Chacho on 11/19/26.
//

import Foundation


struct AmountFormatter {
    
    static func format(original: String, scaled: Double) -> String {
        if original.contains(".") {
            return formatDecimal(scaled)
        } else {
            if let whole = Int(exactly: scaled) {
                return String(whole)
            } else {
                let wholePart = scaled.rounded(.towardZero)
                let fractionPart = scaled - wholePart
                let denominators = [2, 3, 4, 8]
                
                for denominator in denominators {
                    let numerator = fractionPart * Double(denominator)
                    let roundedNumerator = numerator.rounded()
                    let difference = abs(numerator - roundedNumerator)
                    if difference < 0.00000001 {
                        if let fraction = Int(exactly: roundedNumerator) {
                            if fraction > 0 && fraction < denominator {
                                if wholePart == 0 {
                                    return "\(fraction)/\(denominator)"
                                } else {
                                    return"\(Int(wholePart)) \(fraction)/\(denominator)"
                                }
                            }
                          
                        }
                    }
                }
				
                return formatDecimal(scaled)
            }
        }
    }
    
    
// Decimal formatter
	private static func formatDecimal(_ value: Double) -> String {
		if value > 0 && value <= 0.0005 {
			return String(value)
		}

		return value.formatted(.number.precision(.fractionLength(0...3)))
	}
    
    
    
    
}
