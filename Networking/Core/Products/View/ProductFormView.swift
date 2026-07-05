//
//  ProductFormView.swift
//  Networking
//
//  Created by to2bage zero on 2026/7/5.
//

import SwiftUI

struct ProductFormView: View {
	@Environment(\.dismiss) private var dismiss
	@Environment(ProductsViewModel.self) private var viewModel
	// create or update
	let intent: ProductFormIntent
	
	@State private var title = ""
	@State private var price = ""
	@State private var productDescription = ""
	@State private var categoryId = "1"
	@State private var imageURL = "https://picsum.photos/200/200"
	
	@State private var isSubmitting = false // 是不是正处于提交数据的状态
	@State private var validationMessage: String? // 错误校验信息
	@State private var hasPopulatedFromIntent = false
	
    var body: some View {
		NavigationStack {
			Form {
				Section("Basics") {
					TextField("Title", text: $title)
					TextField("Price", text: $price)
						.keyboardType(.numberPad)
					TextField(
						"Description",
						text: $productDescription,
						axis: .vertical
					)
					.lineLimit(3...6)
				}
				
				Section("Metadata") {
					TextField("CategoryID", text: $categoryId)
						.keyboardType(.numberPad)
					TextField("ImageURL", text: $imageURL)
						.keyboardType(.URL)
						.textInputAutocapitalization(.never)
						.autocorrectionDisabled()
				}
				
				if let validationMessage {
					Section {
						Text(validationMessage)
							.font(.footnote)
							.foregroundStyle(.red)
					}
				}
			}
			.interactiveDismissDisabled(isSubmitting)
			.onAppear {
				populateFormIfNeeded()
			}
			.navigationTitle(intent.navigationTitle)
			.navigationBarTitleDisplayMode(.inline)
			.toolbar {
				ToolbarItem(placement: .topBarLeading) {
					Button("Cancel") {
						dismiss()
					}
					.disabled(isSubmitting)
				}
				ToolbarItem(placement: .topBarTrailing) {
					Button {
						Task {
							await submit()
						}
					} label: {
						HStack(spacing: 0) {
							Text(intent.submitTitle)
						}
					}
					.disabled(isSubmitting)
				}
			}
		}
    }
	
	private func submit() async {
		validationMessage = nil
		
		guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
			validationMessage = "Title is required"
			return
		}
		guard let parsedPrice = Int(price), parsedPrice > 0 else {
			validationMessage = "Enter a valid price"
			return
		}
		guard let parsedCategoryId = Int(categoryId), parsedCategoryId > 0 else {
			validationMessage = "Enter a valid category ID"
			return
		}
		guard !productDescription
			.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
			validationMessage = "Desciption is required"
			return
		}
		guard !imageURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
			validationMessage = "imageURL is required"
			return
		}
		
		isSubmitting = true
		defer {
			isSubmitting = false
		}
		
		switch intent {
			case .create:
				// CREATE
				print("CREATE PRODUCT")
				let payload = CreateProductPayload(
					title: title,
					price: parsedPrice,
					description: productDescription,
					categoryId: parsedCategoryId,
					images: [imageURL]
				)
				await viewModel.createProduct(payload)
			case .update(let product):
				// UPDATE
				print("UPDATE PRODUCT \(product.id)")
				let payload = UpdateProductPayload(
					title: title,
					price: parsedPrice
				)
				await viewModel.updateProduct(product.id, with: payload)
		}
		dismiss()
	}
	
	// 如果intent是UPDATE，进行相应的赋值操作，即进行Form表格的填充操作
	private func populateFormIfNeeded() {
		guard !hasPopulatedFromIntent else { return }
		hasPopulatedFromIntent = true
		
		guard case .update(let product) = intent else {
			return
		}

		self.title = product.title
		self.price = String(product.price)
		self.productDescription = product.description
		self.categoryId = String(product.category?.id ?? 1)
		self.imageURL = product.images.first ?? "https://placehold.co/600x400"
	}
}

#Preview {
	ProductFormView(intent: .create)
		.environment(ProductsViewModel(service: MockProductService()))
}
