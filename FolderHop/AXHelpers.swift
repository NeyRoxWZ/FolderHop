import ApplicationServices

/// Thin helpers over the C accessibility API.
extension AXUIElement {
    func attribute<T>(_ name: String) -> T? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(self, name as CFString, &value) == .success else { return nil }
        return value as? T
    }

    @discardableResult
    func set(_ name: String, _ value: CFTypeRef) -> Bool {
        AXUIElementSetAttributeValue(self, name as CFString, value) == .success
    }

    @discardableResult
    func perform(_ action: String) -> Bool {
        AXUIElementPerformAction(self, action as CFString) == .success
    }

    var role: String? { attribute(kAXRoleAttribute) }
    var identifier: String? { attribute(kAXIdentifierAttribute) }
    var children: [AXUIElement] { attribute(kAXChildrenAttribute) ?? [] }
    var stringValue: String? { attribute(kAXValueAttribute) }

    var frame: CGRect? {
        guard let p: AXValue = attribute(kAXPositionAttribute),
              let s: AXValue = attribute(kAXSizeAttribute) else { return nil }
        var point = CGPoint.zero
        var size = CGSize.zero
        AXValueGetValue(p, .cgPoint, &point)
        AXValueGetValue(s, .cgSize, &size)
        return CGRect(origin: point, size: size)
    }

    /// Depth-first search, bounded so a huge window cannot stall us.
    func first(maxDepth: Int, where match: (AXUIElement) -> Bool) -> AXUIElement? {
        if match(self) { return self }
        guard maxDepth > 0 else { return nil }
        for child in children {
            if let found = child.first(maxDepth: maxDepth - 1, where: match) { return found }
        }
        return nil
    }

    func all(maxDepth: Int, where match: (AXUIElement) -> Bool) -> [AXUIElement] {
        var result: [AXUIElement] = []
        if match(self) { result.append(self) }
        guard maxDepth > 0 else { return result }
        for child in children { result += child.all(maxDepth: maxDepth - 1, where: match) }
        return result
    }

    var isTextField: Bool {
        let r = role
        return r == kAXTextFieldRole || r == kAXComboBoxRole
    }
}
