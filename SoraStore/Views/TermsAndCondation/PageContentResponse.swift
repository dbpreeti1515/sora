//
//  PageContentResponse.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Foundation

struct PageContentResponse: Codable {
    let status: Bool
    let message: String?
    let data: PageContentData?
}

struct PageContentData: Codable {
    let title: String
    let content: String // This is HTML content
}
