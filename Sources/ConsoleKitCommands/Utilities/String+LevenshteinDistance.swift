import Cardinal

extension String {
    func levenshteinDistance(to target: String) -> Int {
        Int(clamping: distance(levenshtein: target))
    }
}
