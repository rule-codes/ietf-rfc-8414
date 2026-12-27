extension Swift.Span {
    @_lifetime(copy self)
    func part(_ start: Int, _ end: Int) -> Self {
        let head = extracting(first: max(end, 0))
        return head.extracting(droppingFirst: max(start, 0))
    }
}
