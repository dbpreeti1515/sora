

import Foundation
struct MyOrderResponseModel : Codable {
	let status : Bool?
	let message : String?
	let data : [MyOrderModel]?
    

	enum CodingKeys: String, CodingKey {

		case status = "status"
		case message = "message"
		case data = "data"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		status = try values.decodeIfPresent(Bool.self, forKey: .status)
		message = try values.decodeIfPresent(String.self, forKey: .message)
		data = try values.decodeIfPresent([MyOrderModel].self, forKey: .data)
	}

}

struct MyOrderModel : Codable {
    let orderNumber : String?
    let items : Int?
    let amount : String?
    let status : String?
    let images : String?
    let background_image : String?
    let orderId :Int?

    enum CodingKeys: String, CodingKey {

        case orderNumber = "orderNumber"
        case items = "items"
        case amount = "amount"
        case status = "status"
        case images = "images"
        case background_image = "background_image"
        case orderId = "orderId"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        orderNumber = try values.decodeIfPresent(String.self, forKey: .orderNumber)
        items = try values.decodeIfPresent(Int.self, forKey: .items)
        amount = try values.decodeIfPresent(String.self, forKey: .amount)
        status = try values.decodeIfPresent(String.self, forKey: .status)
        images = try values.decodeIfPresent(String.self, forKey: .images)
        background_image = try values.decodeIfPresent(String.self, forKey: .background_image)
        orderId = try values.decodeIfPresent(Int.self, forKey: .orderId)
    }

}

