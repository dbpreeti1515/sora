//
//  Item.swift
//  SoraStore
//
//  Created by Krishnkant Arjariya on 21/04/25.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
