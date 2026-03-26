import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = StockViewModel()
    
    var body: some View {
        NavigationView {
            List(viewModel.indices) { index in
                VStack(alignment: .leading) {
                    Text(index.name)
                        .font(.headline)
                    Text("Value: \(index.value, specifier: "%.2f")")
                    Text("Change: \(index.change, specifier: "%.2f")%")
                        .foregroundColor(index.change >= 0 ? .green : .red)
                }
                .padding()
            }
            .navigationTitle("Stock Indices")
            .onAppear {
                viewModel.fetchData()
            }
        }
    }
}