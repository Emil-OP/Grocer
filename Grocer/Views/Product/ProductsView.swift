//
//  ListView.swift
//  Grocer
//
//  Created by Emil on 6/17/26.
//

import SwiftUI

struct ProductsView: View {

    @Environment(ProductRepository.self) private var productRepo
    @State private var searchString: String = ""
    @State private var selectedItem: Product?
    @State private var isSearchActive = true
    
    var filteredProducts: [Product] {
        if searchString.isEmpty {
            return productRepo.sortedProducts
        }
        if searchString == productRepo.lastSearchTerm && !productRepo.searchResults.isEmpty {
            return productRepo.searchResults
        }
        return productRepo.sortedProducts.filter {
            $0.productName.lowercased().contains(searchString.lowercased())
        }
    }
    var body: some View {
        NavigationStack {

            List(filteredProducts) { product in
                ProductListItem(product: product)
                    .onAppear {
                        if product.id == filteredProducts.last?.id {
                            Task {
                                if searchString.isEmpty {
                                    await productRepo.loadNextProductPage()
                                } else if searchString == productRepo.lastSearchTerm{
                                    await productRepo.searchForProduct(productName: searchString)
                                }
                            }
                        }
                    }
                    .onTapGesture {
                        selectedItem = product
                    }
            }
            .scrollIndicators(.hidden)
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .listRowSpacing(-23)
            .searchable(text: $searchString)
            .task(id: searchString) {
                guard !searchString.isEmpty else { return }
                try? await Task.sleep(for: .milliseconds(300))
                while productRepo.isLoading && !Task.isCancelled {
                    try? await Task.sleep(for: .milliseconds(50))
                }
                guard !Task.isCancelled else { return }
                await productRepo.searchForProduct(productName: searchString)
            }
            .task {
                if filteredProducts.isEmpty {
                    await productRepo.loadNextProductPage()
                }
            }
            .sheet(item: $selectedItem) { item in
                ProductView(product: item)
            }
        }
    }
}


struct ProductListItem: View {

    let product: Product

    var body: some View {
        HStack(spacing: 10) {
            rowLogo(for: product.supermarketName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 40)
                .cornerRadius(10)

            VStack(alignment: .leading) {
                Text(product.productName)
                    .lineLimit(1)
                    .padding(.leading, 0)
                Text(
                    "\(product.measurement.roundedString()) \(product.measurementDescription)"
                )
                .font(.caption)
                .foregroundStyle(.gray.opacity(0.8))
            }

            Spacer()
            Text("DOP")
                .font(.subheadline)
                .foregroundStyle(.gray.opacity(0.8))
            Text(
                "\(product.price.roundedString())"
            )
            .fontWeight(.bold)
        }
        .padding(10)
        .glassEffect(
            .regular.interactive(),
            in: RoundedRectangle(cornerRadius: 20)
        )
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }
}

#Preview {
    NavigationStack {
        ProductsView()
    }
    .environment(ProductRepository(productService: ProductService(apiClient: APIClient(baseURL: .apiBaseURL, tokenProvider: AuthManager()))))
}
