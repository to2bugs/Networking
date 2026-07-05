//
//  ProductFormIntent.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/5.
//

import Foundation

enum ProductFormIntent {
	case create
	case update(Product)
	
	var navigationTitle: String {
		switch self {
			case .create:
				"New Product"
			case .update(let product):
				"Edit Product"
		}
	}
	
	var submitTitle: String {
		switch self {
			case .create:
				"Create"
			case .update(let product):
				"Save"
		}
	}
}
