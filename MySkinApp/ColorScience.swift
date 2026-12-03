//
//  ColorScience.swift
//  MyApp
//
//  Created by Cintia Raquel on 02/12/26.
//

import Foundation

struct Lab { var l, a, b: Double }
//fdafdaffa
func rgb(hex: UInt32) -> (r: Double, g: Double, b: Double) {
    (Double((hex >> 16) & 0xFF) / 255,
     Double((hex >> 8) & 0xFF) / 255,
     Double(hex & 0xFF) / 255)
}

func toLab(r: Double, g: Double, b: Double) -> Lab {
    func lin(_ c: Double) -> Double {
        c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
    }
    let R = lin(r), G = lin(g), B = lin(b)
    let x = (R * 0.4124 + G * 0.3576 + B * 0.1805) / 0.95047
    let y =  R * 0.2126 + G * 0.7152 + B * 0.0722
    let z = (R * 0.0193 + G * 0.1192 + B * 0.9505) / 1.08883
    func f(_ t: Double) -> Double {
        t > 0.008856 ? cbrt(t) : (7.787 * t + 16.0 / 116.0)
    }
    return Lab(l: 116 * f(y) - 16, a: 500 * (f(x) - f(y)), b: 200 * (f(y) - f(z)))
}

func deltaE(_ p: Lab, _ q: Lab) -> Double {
    sqrt(pow(p.l - q.l, 2) + pow(p.a - q.a, 2) + pow(p.b - q.b, 2))
}
