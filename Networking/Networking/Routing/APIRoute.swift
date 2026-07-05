//
//  APIRoute.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/5.
//

import Foundation

enum APIRoute {
	case products(ProductEndpointPath)
	
	var path: String {
		switch self {
			case .products(let productEndpointPath):
				productEndpointPath.path
		}
	}
}
