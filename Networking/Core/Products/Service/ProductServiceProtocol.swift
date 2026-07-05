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
	private let baseURL: URL = URL(string: "https://api.escuelajs.co/api/v1/products")!
	
	func fetchProducts() async throws -> [Product] {
		let (data, response) = try await URLSession.shared.data(from: baseURL)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard 200...299 ~= httpResponse.statusCode else {
			throw URLError(.badServerResponse)
		}
		
		return try JSONDecoder().decode([Product].self, from: data)
	}
	
	func createProduct(_ payload: CreateProductPayload) async throws -> Product {
		var request = URLRequest(url: baseURL)
		request.httpMethod = "POST"
		
		let body = try JSONEncoder().encode(payload)
		request.httpBody = body
		request.setValue("application/json", forHTTPHeaderField: "Content-Type")
		
		/// 通用操作
		let (data, response) = try await URLSession.shared.data(for: request)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard 200...299 ~= httpResponse.statusCode else {
			let bodyString = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
			print("Create failed: \(httpResponse.statusCode) - \(bodyString)")
			throw URLError(.badServerResponse)
		}
		
		return try JSONDecoder().decode(Product.self, from: data)
	}
	
	func updateProduct(_ id: Int, with payload: UpdateProductPayload) async throws -> Product {
		let baseURL: URL = URL(string: "https://api.escuelajs.co/api/v1/products/\(id)")!
		var request = URLRequest(url: baseURL)
		request.httpMethod = "PUT"
		
		let body = try JSONEncoder().encode(payload)
		request.httpBody = body
		request.setValue("application/json", forHTTPHeaderField: "Content-Type")
		
		/// 通用操作
		let (data, response) = try await URLSession.shared.data(for: request)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard 200...299 ~= httpResponse.statusCode else {
			let bodyString = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
			print("Update failed: \(httpResponse.statusCode) - \(bodyString)")
			throw URLError(.badServerResponse)
		}
		
		return try JSONDecoder().decode(Product.self, from: data)
	}

	func deleteProduct(_ id: Int) async throws -> Bool {
		let baseURL: URL = URL(string: "https://api.escuelajs.co/api/v1/products/\(id)")!
		var request = URLRequest(url: baseURL)
		request.httpMethod = "DELETE"
		
		/// 通用操作
		let (data, response) = try await URLSession.shared.data(for: request)
		
		guard let httpResponse = response as? HTTPURLResponse else {
			throw URLError(.badServerResponse)
		}
		guard 200...299 ~= httpResponse.statusCode else {
			let bodyString = String(data: data, encoding: .utf8) ?? "<non-UTF8 body>"
			print("Update failed: \(httpResponse.statusCode) - \(bodyString)")
			throw URLError(.badServerResponse)
		}
		
		return true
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
