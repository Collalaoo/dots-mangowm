import qs.services

ConfigSelectionArray {
    id: root

    required property string optionKey
    property var fallback: ""

    currentValue: MangoOptions.get(root.optionKey, root.fallback)
    onSelected: newValue => MangoOptions.apply(root.optionKey, newValue)
}
