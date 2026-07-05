//
//  ProductEndpointPath.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/5.
//

import Foundation

// APIRouter
enum ProductEndpointPath {
	case list
	case byID(Int)
	
	var path: String {
		switch self {
			case .list:
				"products"
			case .byID(let id):
				"products/\(id)"
		}
	}
}
