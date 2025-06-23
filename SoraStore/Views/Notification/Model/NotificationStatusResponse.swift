//
//  NotificationStatusResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Foundation

struct NotificationStatusResponse: Codable {
    let status: Bool
    let message: String?
    let data: NotificationStatusData?
}

struct NotificationStatusData: Codable {
    let notificationStatus: Bool
}
