//
//  ProductsViewModel.swift
//  AdvancedNetworkingTutorial
//
//  Created by Stephan Dowless on 3/9/26.
//  加载状态、空状态、错误状态

import Foundation

@Observable
final class ProductsViewModel {
	var products: [Product] = []
	
	private let service: ProductServiceProtocol
	
	init(service: ProductServiceProtocol)  {
		self.service = service
	}
    
    func loadProducts() async {
		do {
			self.products = try await service.fetchProducts()
		} catch {
			print("DEBUG: Failed to fetch products with error: \(error)")
		}
    }
	
	func createProduct(_ payload: CreateProductPayload) async {
		do {
			let newProduct = try await service.createProduct(payload)
			print("New Product: \(newProduct)")
			///
			products.insert(newProduct, at: 0) // 手动的添加到self.products
		} catch {
			print("DEBUG: Failed to create product with error: \(error)")
		}
	}
	
	func updateProduct(_ id: Int, with payload: UpdateProductPayload) async {
		guard let index = products.firstIndex(where: { $0.id == id }) else {
			return
		}
		do {
			let updatedProduct = try await service.updateProduct(
				id,
				with: payload
			)
			print("Updated Product: \(updatedProduct)")
			///
			products[index] = updatedProduct
		} catch {
			print("DEBUG: Failed to update product with error: \(error)")
		}
	}
	
	func deleteProduct(_ id: Int) async {
		guard let index = products.firstIndex(where: { $0.id == id }) else { return }
		
		do {
			let result = try await service.deleteProduct(id)
			print("Delete Product with ID = \(id)")
			products.remove(at: index)
		} catch {
			print("DEBUG: Failed to delete product with error: \(error)")
		}
	}
}
