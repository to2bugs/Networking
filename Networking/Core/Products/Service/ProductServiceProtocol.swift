//
//  ProductServiceProtocol.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/5.
//

import Foundation

protocol ProductServiceProtocol {
	func fetchProducts() async throws -> [Product]
	func createProduct(_ payload: CreateProductPayload) async throws -> Product
	func updateProduct(_ id: Int, with payload: UpdateProductPayload) async throws -> Product
	func deleteProduct(_ id: Int) async throws -> Bool
}

struct ProductService: ProductServiceProtocol {
	private let baseURL: URL = URL(string: "https://api.escuelajs.co/api/v1")!
	private let apiClient: APIClient
	
	init() {
		self.apiClient = APIClient(baseURL: baseURL)
	}
	
	func fetchProducts() async throws -> [Product] {
		let apiRequest = APIRequest<[Product]>(
			method: .get,
			path: .products(.list),
			headers: [:]
		)
		
		return try await apiClient.execute(apiRequest)
	}
	
	func createProduct(_ payload: CreateProductPayload) async throws -> Product {
		let apiRequest = try APIRequest<Product>(
			method: .post,
			path: .products(.list),
			headers: [:],
			body: payload
		)
		
		return try await apiClient.execute(apiRequest)
	}
	
	func updateProduct(_ id: Int, with payload: UpdateProductPayload) async throws -> Product {
		let apiRequest = try APIRequest<Product>(
			method: .put,
			path: .products(.byID(id)),
			headers: [:],
			body: payload
		)
		
		return try await apiClient.execute(apiRequest)
	}

	func deleteProduct(_ id: Int) async throws -> Bool {
		let apiRequest = APIRequest<Bool>(
			method: .delete,
			path: .products(.byID(id)),
			headers: [:]
		)
		
		return try await apiClient.execute(apiRequest)
	}
	
	
}

struct MockProductService: ProductServiceProtocol {
	func fetchProducts() async throws -> [Product] {
		return Product.mockProducts
	}
	
	func createProduct(_ payload: CreateProductPayload) async throws -> Product {
		return Product
			.mockProducts[Int.random(in: 0..<Product.mockProducts.count)]
	}
	
	func updateProduct(_ id: Int, with payload: UpdateProductPayload) async throws -> Product {
		return Product
			.mockProducts[Int.random(in: 0..<Product.mockProducts.count)]
	}

	func deleteProduct(_ id: Int) async throws -> Bool {
		return Bool.random()
	}
}
