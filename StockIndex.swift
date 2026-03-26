import Foundation

struct StockIndex: Identifiable, Codable {
    let id = UUID()
    let name: String
    let symbol: String
    let value: Double
    let change: Double
}