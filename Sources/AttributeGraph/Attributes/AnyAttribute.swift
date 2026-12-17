
package struct AnyAttribute<Value>: Attribute {
  package let id: AttributeID

  package init(_ attribute: some Attribute<Value>) {
    id = attribute.id
  }
}
