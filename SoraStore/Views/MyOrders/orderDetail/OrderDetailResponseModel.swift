//
//  OrderDetailResponseModel.swift
//  SoraStore
//
//  Created by Developer Bazaar Technologies on 20/06/25.
//

import Foundation
struct OrderDetailResponseModel : Codable {
    let status : Bool?
    let message : String?
    let data : MyOrderDataModel?

    enum CodingKeys: String, CodingKey {

        case status = "status"
        case message = "message"
        case data = "data"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        status = try values.decodeIfPresent(Bool.self, forKey: .status)
        message = try values.decodeIfPresent(String.self, forKey: .message)
        data = try values.decodeIfPresent(MyOrderDataModel.self, forKey: .data)
    }

}

struct MyOrderDataModel : Codable {
    let orderDetails : OrderDetailsModel?
    let items : [ProductModel]?
    let contactDetails : ContactDetailsModel?

    enum CodingKeys: String, CodingKey {

        case orderDetails = "orderDetails"
        case items = "items"
        case contactDetails = "contactDetails"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        orderDetails = try values.decodeIfPresent(OrderDetailsModel.self, forKey: .orderDetails)
        items = try values.decodeIfPresent([ProductModel].self, forKey: .items)
        contactDetails = try values.decodeIfPresent(ContactDetailsModel.self, forKey: .contactDetails)
    }

}

struct ContactDetailsModel : Codable {
    let name : String?
    let phone_number : String?
    let country_code : String?
    let email : String?
    let addressDetails : String?

    enum CodingKeys: String, CodingKey {

        case name = "name"
        case phone_number = "phone_number"
        case country_code = "country_code"
        case email = "email"
        case addressDetails = "addressDetails"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        name = try values.decodeIfPresent(String.self, forKey: .name)
        phone_number = try values.decodeIfPresent(String.self, forKey: .phone_number)
        country_code = try values.decodeIfPresent(String.self, forKey: .country_code)
        email = try values.decodeIfPresent(String.self, forKey: .email)
        addressDetails = try values.decodeIfPresent(String.self, forKey: .addressDetails)
    }

}


//struct ItemsModel : Codable {
//    let productId : Int?
//    let name : String?
//    let images : String?
//    let background_image : String?
//    let price : String?
//    let discounted_price : String?
//    let discount_percentage : String?
//    let quantity : Int?
//
//    enum CodingKeys: String, CodingKey {
//
//        case productId = "productId"
//        case name = "name"
//        case images = "images"
//        case background_image = "background_image"
//        case price = "price"
//        case discounted_price = "discounted_price"
//        case discount_percentage = "discount_percentage"
//        case quantity = "quantity"
//    }
//
//    init(from decoder: Decoder) throws {
//        let values = try decoder.container(keyedBy: CodingKeys.self)
//        productId = try values.decodeIfPresent(Int.self, forKey: .productId)
//        name = try values.decodeIfPresent(String.self, forKey: .name)
//        images = try values.decodeIfPresent(String.self, forKey: .images)
//        background_image = try values.decodeIfPresent(String.self, forKey: .background_image)
//        price = try values.decodeIfPresent(String.self, forKey: .price)
//        discounted_price = try values.decodeIfPresent(String.self, forKey: .discounted_price)
//        discount_percentage = try values.decodeIfPresent(String.self, forKey: .discount_percentage)
//        quantity = try values.decodeIfPresent(Int.self, forKey: .quantity)
//    }
//}


struct OrderDetailsModel : Codable {
    let order_status : String?
    let order_id : String?
    let purchase_date : String?
    let total_amount : String?

    enum CodingKeys: String, CodingKey {

        case order_status = "order_status"
        case order_id = "order_id"
        case purchase_date = "purchase_date"
        case total_amount = "total_amount"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        order_status = try values.decodeIfPresent(String.self, forKey: .order_status)
        order_id = try values.decodeIfPresent(String.self, forKey: .order_id)
        purchase_date = try values.decodeIfPresent(String.self, forKey: .purchase_date)
        total_amount = try values.decodeIfPresent(String.self, forKey: .total_amount)
    }

}
