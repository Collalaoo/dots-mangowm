import qs.services

ConfigSwitch {
    id: root

    required property string optionKey
    property bool fallback: false

    checked: Boolean(MangoOptions.get(root.optionKey, root.fallback))
    onCheckedChanged: {
        if (checked === Boolean(MangoOptions.get(root.optionKey, root.fallback))) return
        MangoOptions.apply(root.optionKey, checked)
    }
}
