//
//  NotificationModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 19/06/25.
//

import Foundation
struct NotificationResponseModel : Codable {
    let status : Bool?
    let message : String?
    let data : [NotificationModel]?

    enum CodingKeys: String, CodingKey {

        case status = "status"
        case message = "message"
        case data = "data"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        status = try values.decodeIfPresent(Bool.self, forKey: .status)
        message = try values.decodeIfPresent(String.self, forKey: .message)
        data = try values.decodeIfPresent([NotificationModel].self, forKey: .data)
    }

}


struct NotificationModel : Codable {
    let id : Int?
    let title : String?
    let message : String?
    let created_at : String?
    let image:String?
    let timeAgo:String?
    
    

    enum CodingKeys: String, CodingKey {

        case id = "id"
        case title = "title"
        case message = "message"
        case created_at = "created_at"
        case image = "image"
        case timeAgo = "timeAgo"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(Int.self, forKey: .id)
        title = try values.decodeIfPresent(String.self, forKey: .title)
        message = try values.decodeIfPresent(String.self, forKey: .message)
        created_at = try values.decodeIfPresent(String.self, forKey: .created_at)
        image = try values.decodeIfPresent(String.self, forKey: .image)
        timeAgo = try values.decodeIfPresent(String.self, forKey: .timeAgo)
    }

}
