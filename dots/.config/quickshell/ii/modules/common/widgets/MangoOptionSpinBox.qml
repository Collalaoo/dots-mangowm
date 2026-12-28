import qs.services

ConfigSpinBox {
    id: root

    required property string optionKey
    property real factor: 1
    property real fallback: 0

    value: Math.round(Number(MangoOptions.get(root.optionKey, root.fallback)) * root.factor)
    onValueModified: {
        const next = root.value / root.factor
        if (Math.abs(next - Number(MangoOptions.get(root.optionKey, root.fallback))) < 1e-6) return
        MangoOptions.apply(root.optionKey, next)
    }
}
