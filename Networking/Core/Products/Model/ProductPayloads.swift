//
//  ProductPayloads.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/5.
//

import Foundation

struct CreateProductPayload: Encodable {
	let title: String
	let price: Int
	let description: String
	let categoryId: Int
	let images: [String]
}

struct UpdateProductPayload: Encodable {
	let title: String
	let price: Int
}
