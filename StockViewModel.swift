import Foundation

class StockViewModel: ObservableObject {
    @Published var indices: [StockIndex] = []
    
    private let apiKey = "YOUR_API_KEY" // Replace with your Alpha Vantage API key
    private let baseURL = "https://www.alphavantage.co/query"
    
    func fetchData() {
        let symbols = ["SPY", "DIA", "QQQ"] // S&P 500, Dow Jones, NASDAQ ETFs
        let names = ["S&P 500", "Dow Jones", "NASDAQ"]
        
        indices = [] // Clear previous
        
        for (index, symbol) in symbols.enumerated() {
            fetchIndex(symbol: symbol, name: names[index])
        }
    }
    
    private func fetchIndex(symbol: String, name: String) {
        let urlString = "\(baseURL)?function=GLOBAL_QUOTE&symbol=\(symbol)&apikey=\(apiKey)"
        guard let url = URL(string: urlString) else { return }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let data = data {
                do {
                    let response = try JSONDecoder().decode(APIResponse.self, from: data)
                    if let quote = response.globalQuote {
                        let value = Double(quote.price) ?? 0
                        let change = Double(quote.changePercent.dropLast()) ?? 0 // Remove %
                        let index = StockIndex(name: name, symbol: symbol, value: value, change: change)
                        DispatchQueue.main.async {
                            self.indices.append(index)
                        }
                    }
                } catch {
                    print("Error decoding: \(error)")
                    // Fallback to mock
                    self.addMockData()
                }
            } else {
                // No data, use mock
                self.addMockData()
            }
        }.resume()
    }
    
    private func addMockData() {
        DispatchQueue.main.async {
            self.indices = [
                StockIndex(name: "S&P 500", symbol: "SPY", value: 4000.0, change: 1.5),
                StockIndex(name: "Dow Jones", symbol: "DIA", value: 33000.0, change: -0.5),
                StockIndex(name: "NASDAQ", symbol: "QQQ", value: 13000.0, change: 2.0)
            ]
        }
    }
}

struct APIResponse: Codable {
    let globalQuote: GlobalQuote?
    
    enum CodingKeys: String, CodingKey {
        case globalQuote = "Global Quote"
    }
}

struct GlobalQuote: Codable {
    let symbol: String
    let price: String
    let changePercent: String
    
    enum CodingKeys: String, CodingKey {
        case symbol = "01. symbol"
        case price = "05. price"
        case changePercent = "10. change percent"
    }
}