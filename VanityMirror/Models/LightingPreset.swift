struct LightingPreset: Identifiable, Equatable, Codable {
    let id: String
    let name: String
    let tintHex: String

    static let releaseOneCatalog: [LightingPreset] = [
        .init(id: "natural", name: "原生自然", tintHex: "#F6F8FF"),
        .init(id: "warm-apricot", name: "柔肤暖杏", tintHex: "#FFD7B8"),
        .init(id: "cool-porcelain", name: "冷瓷净白", tintHex: "#EAF4FF"),
        .init(id: "pink-mist", name: "晨雾柔粉", tintHex: "#FFDDEB"),
        .init(id: "night-bright", name: "夜镜高亮", tintHex: "#FFF4CC")
    ]
}
