//
//  ProductsViewModel.swift
//  AdvancedNetworkingTutorial
//
//  Created by Stephan Dowless on 3/9/26.
//  加载状态、空状态、错误状态

import Foundation

@Observable
final class ProductsViewModel: @MainActor ListMutating {
	var loadingState: LoadingState<[Product]> = .idle
	var mutationState: MutationState = .idle
	
	private let service: ProductServiceProtocol
	
	init(service: ProductServiceProtocol)  {
		self.service = service
	}
     
    func loadProducts() async {
		loadingState = .loading
		do {
			let products = try await service.fetchProducts()
			loadingState = products.isEmpty ? .empty : .loaded(products)
		} catch {
			print("DEBUG: Failed to fetch products with error: \(error)")
			loadingState = .error(error.localizedDescription)
		}
    }
	
	func createProduct(_ payload: CreateProductPayload) async {
		mutationState = .inProgress(.create)
		do {
			let newProduct = try await service.createProduct(payload)
			print("New Product: \(newProduct)")
			///
			insertOrStartItem(with: newProduct)
			mutationState = .succeeded(.create)
		} catch {
			// print("DEBUG: Failed to create product with error: \(error)")
			mutationState = .failed(.create, error.localizedDescription)
		}
	}
	
	func updateProduct(_ id: Int, with payload: UpdateProductPayload) async {
		mutationState = .inProgress(.update)
		do {
			let updatedProduct = try await service.updateProduct(
				id,
				with: payload
			)
			print("Updated Product: \(updatedProduct)")
			///
			replaceItemIfLoaded(with: updatedProduct)
			mutationState = .succeeded(.update)
		} catch {
			// print("DEBUG: Failed to update product with error: \(error)")
			mutationState = .failed(.update, error.localizedDescription)
		}
	}
	
	func deleteProduct(_ id: Int) async {
		mutationState = .inProgress(.delete)
		do {
			let _ = try await service.deleteProduct(id)
			print("Delete Product with ID = \(id)")
			deleteItemIfLoaded(id: id)
			mutationState = .succeeded(.delete)
		} catch {
			// print("DEBUG: Failed to delete product with error: \(error)")
			mutationState = .failed(.delete, error.localizedDescription)
		}
	}
	
	///  辅助函数
	
	func resetMutationState() {
		mutationState = .idle
	}
	
//	private func insertOrStartProduct(with product: Product) {
//		switch loadingState {
//			case .loaded(var products):
//				products.insert(product, at: 0)
//				loadingState = .loaded(products)
//			default:
//				loadingState = .loaded([product]) //其他态，比如错误态，就生成一个product在页面显示
//		}
//	}
//	
//	private func replaceProductIfLoaded(with product: Product) {
//		guard case .loaded(var products) = loadingState else {
//			return
//		}
//		guard let index = products.firstIndex(where: { $0.id == product.id }) else {
//			return
//		}
//		
//		products[index] = product
//		loadingState = .loaded(products)
//	}
//	
//	private func deleteProductIfLoaded(id: Int) {
//		guard case .loaded(var products) = loadingState else {
//			return
//		}
//		guard let index = products.firstIndex(where: { $0.id == id }) else {
//			return
//		}
//		products.remove(at: index)
//		loadingState = .loaded(products)
//	}
}
