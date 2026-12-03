import AttributeGraph

public struct ViewOutputs {
  let preferenceValues: AnyAttribute<PreferenceValues>
  let layoutProxies: AnyAttribute<[LayoutProxy]>
  let displayList: AnyAttribute<DisplayList>

  init(
    preferenceValues: some Attribute<PreferenceValues>,
    layoutProxies: some Attribute<[LayoutProxy]>,
    displayList: some Attribute<DisplayList>
  ) {
    self.preferenceValues = AnyAttribute(preferenceValues)
    self.layoutProxies = AnyAttribute(layoutProxies)
    self.displayList = AnyAttribute(displayList)
  }
}
