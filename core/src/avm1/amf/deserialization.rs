//! Shared AMF0 value deserialization.

use std::collections::{HashMap, HashSet};

use super::amf0_array_length;
use crate::avm1::globals::date::DeferredDateConstruction;
use crate::avm1::globals::date::from_amf0_with_native_constructor as date_from_amf0_with_native_constructor;
use crate::avm1::globals::date::from_deferred_amf0 as deferred_date_from_amf0;
use crate::avm1::globals::xml::from_amf0 as xml_from_amf0;
use crate::avm1::object::parse_canonical_array_index;
use crate::avm1::{Activation, ArrayBuilder, Attribute, Object, Value};
use crate::string::{AvmString, from_utf8};
use flash_lso::types::{Element, Reference, Value as AmfValue};

pub(super) const MAX_AMF0_REFERENCES: usize = u16::MAX as usize + 1;

/// Tracks AMF0 referenceable values in wire order.
#[derive(Default)]
pub(crate) struct Amf0ReferenceCache<'gc> {
    pub(super) values: Vec<Value<'gc>>,
    date_times: Vec<Option<f64>>,
    wire_reference_index: usize,
    xml_reference_indices: HashSet<u16>,
    referenced_xml_object_properties: HashSet<u16>,
    xml_reference_arguments: HashMap<u16, HashSet<usize>>,
    current_argument_index: usize,
    top_level_xml_values: HashMap<u16, Value<'gc>>,
}

impl<'gc> Amf0ReferenceCache<'gc> {
    pub(crate) fn insert(&mut self, value: Value<'gc>) {
        self.advance_wire_reference_index();

        // AMF0 reference indices are unsigned 16-bit integers.
        if self.values.len() < MAX_AMF0_REFERENCES {
            self.values.push(value);
            self.date_times.push(None);
        }
    }

    /// Register a Date with its timestamp so LocalConnection can instantiate
    /// a distinct Date object when a later property references this slot.
    fn insert_date(&mut self, value: Value<'gc>, time: f64) {
        self.advance_wire_reference_index();

        if self.values.len() < MAX_AMF0_REFERENCES {
            self.values.push(value);
            self.date_times.push(Some(time));
        }
    }

    fn get(&self, reference: Reference) -> Option<Value<'gc>> {
        self.values.get(usize::from(reference.index())).copied()
    }

    fn date_time(&self, reference: Reference) -> Option<f64> {
        self.date_times
            .get(usize::from(reference.index()))
            .copied()
            .flatten()
    }

    /// Find XML slots referenced from object properties in another argument.
    /// Those references resolve to a plain object; XML values themselves remain XML.
    pub(crate) fn set_local_connection_references(&mut self, values: &[AmfValue]) {
        let mut next_index = 0;
        let mut xml_values = Vec::new();
        let mut references = Vec::new();

        for (argument_index, value) in values.iter().enumerate().rev() {
            collect_local_connection_references(
                value,
                argument_index,
                DeserializationLocation::TopLevel,
                &mut next_index,
                &mut xml_values,
                &mut references,
            );
        }

        self.xml_reference_indices.clear();
        self.referenced_xml_object_properties.clear();
        self.xml_reference_arguments.clear();
        self.top_level_xml_values.clear();

        for (xml_index, xml_argument, xml_location) in xml_values {
            self.xml_reference_indices.insert(xml_index);

            let referring_arguments: HashSet<usize> = references
                .iter()
                .filter_map(|(reference_index, reference_argument)| {
                    (*reference_index == xml_index && *reference_argument != xml_argument)
                        .then_some(*reference_argument)
                })
                .collect();

            if matches!(xml_location, DeserializationLocation::ObjectProperty)
                && !referring_arguments.is_empty()
            {
                self.referenced_xml_object_properties.insert(xml_index);
                self.xml_reference_arguments
                    .insert(xml_index, referring_arguments);
            }
        }
    }

    pub(crate) fn set_current_argument_index(&mut self, index: usize) {
        self.current_argument_index = index;
    }

    fn is_xml_placeholder_reference(&self, reference: Reference) -> bool {
        self.xml_reference_arguments
            .get(&reference.index())
            .is_some_and(|arguments| arguments.contains(&self.current_argument_index))
    }

    fn next_xml_slot_is_referenced_from_object_property(&self) -> bool {
        u16::try_from(self.wire_reference_index)
            .is_ok_and(|index| self.referenced_xml_object_properties.contains(&index))
    }

    fn is_xml_reference(&self, reference: Reference) -> bool {
        self.xml_reference_indices.contains(&reference.index())
    }

    /// Remember a top-level XML value separately so repeated top-level
    /// arguments preserve identity without putting XML in the normal cache.
    fn remember_top_level_xml(&mut self, value: Value<'gc>) {
        if let Ok(index) = u16::try_from(self.wire_reference_index) {
            self.top_level_xml_values.insert(index, value);
        }
    }

    fn top_level_xml_value(&self, reference: Reference) -> Option<Value<'gc>> {
        self.top_level_xml_values.get(&reference.index()).copied()
    }

    fn advance_wire_reference_index(&mut self) {
        self.wire_reference_index = self.wire_reference_index.saturating_add(1);
    }
}

fn register_amf0_referenceable_value(next_index: &mut usize) -> usize {
    let index = *next_index;
    *next_index = (*next_index).saturating_add(1);
    index
}

/// Scan the AMF0 tree in writer order so LocalConnection can identify XML
/// reference slots before decoding arguments in reverse order.
fn collect_local_connection_references(
    value: &AmfValue,
    argument_index: usize,
    location: DeserializationLocation,
    next_index: &mut usize,
    xml_values: &mut Vec<(u16, usize, DeserializationLocation)>,
    references: &mut Vec<(u16, usize)>,
) {
    match value {
        AmfValue::ECMAArray { data, .. } => {
            register_amf0_referenceable_value(next_index);

            if matches!(location, DeserializationLocation::TopLevel) {
                for value in &data.dense {
                    collect_local_connection_references(
                        value,
                        argument_index,
                        DeserializationLocation::ObjectProperty,
                        next_index,
                        xml_values,
                        references,
                    );
                }
            }

            for entry in &data.elements {
                collect_local_connection_references(
                    entry.value(),
                    argument_index,
                    DeserializationLocation::ArrayElement,
                    next_index,
                    xml_values,
                    references,
                );
            }
        }
        AmfValue::StrictArray { values, .. } => {
            register_amf0_referenceable_value(next_index);

            for value in values {
                collect_local_connection_references(
                    value,
                    argument_index,
                    DeserializationLocation::ArrayElement,
                    next_index,
                    xml_values,
                    references,
                );
            }
        }
        AmfValue::Object { data, .. } => {
            register_amf0_referenceable_value(next_index);

            for entry in &data.elements {
                collect_local_connection_references(
                    entry.value(),
                    argument_index,
                    DeserializationLocation::ObjectProperty,
                    next_index,
                    xml_values,
                    references,
                );
            }
        }
        AmfValue::Date { .. } => {
            register_amf0_referenceable_value(next_index);
        }
        AmfValue::XML { .. } => {
            let index = register_amf0_referenceable_value(next_index);

            if let Ok(index) = u16::try_from(index) {
                xml_values.push((index, argument_index, location));
            }
        }
        AmfValue::Reference(reference) => {
            references.push((reference.index(), argument_index));
        }
        _ => {}
    }
}

/// Selects the Flash-specific behavior used when deserializing an AMF0 value.
#[derive(Clone, Copy)]
pub(crate) enum DeserializationContext {
    /// NetConnection remoting: XML values participate in the reference table.
    NetConnection,
    /// LocalConnection: Date references create distinct instances. XML values
    /// are returned as XML, while their reference slots follow Flash's special
    /// top-level and nested-property behavior.
    LocalConnection,
    /// SharedObject LSO: XML values do not participate in the reference table.
    SharedObject,
}

/// Position of a value within the current AMF0 argument.
#[derive(Clone, Copy)]
pub(super) enum DeserializationLocation {
    /// The value is the root AMF0 argument.
    TopLevel,
    /// The value is an element of an AMF0 array.
    ArrayElement,
    /// The value is a named AMF0 object or ECMA-array property.
    ObjectProperty,
}

/// Deserialize an AMF0 value using the transport's reference-table semantics.
pub(crate) fn deserialize_value<'gc>(
    activation: &mut Activation<'_, 'gc>,
    val: &AmfValue,
    reference_cache: &mut Amf0ReferenceCache<'gc>,
    deserialization_context: DeserializationContext,
    deferred_dates: &mut Vec<DeferredDateConstruction<'gc>>,
    date_constructor: Option<Object<'gc>>,
) -> Value<'gc> {
    deserialize_value_inner(
        activation,
        val,
        reference_cache,
        deserialization_context,
        deferred_dates,
        date_constructor,
        DeserializationLocation::TopLevel,
    )
}

pub(super) fn deserialize_value_inner<'gc>(
    activation: &mut Activation<'_, 'gc>,
    val: &AmfValue,
    reference_cache: &mut Amf0ReferenceCache<'gc>,
    deserialization_context: DeserializationContext,
    deferred_dates: &mut Vec<DeferredDateConstruction<'gc>>,
    date_constructor: Option<Object<'gc>>,
    location: DeserializationLocation,
) -> Value<'gc> {
    match val {
        AmfValue::Null => Value::Null,
        AmfValue::Undefined => Value::Undefined,
        AmfValue::Number(f) => (*f).into(),
        AmfValue::String(s) => Value::String(AvmString::new_utf8(activation.gc(), s)),
        AmfValue::Bool(b) => (*b).into(),
        AmfValue::ECMAArray { data, .. } => {
            let obj = ArrayBuilder::empty_with_len(activation, amf0_array_length(data.length));

            // Register before decoding children so shared and self-references work.
            reference_cache.insert(obj.into());

            let entries = data.elements.iter().map(Amf0ArrayEntry::Property);
            deserialize_array_entries(activation, obj, entries, |activation, value| {
                deserialize_value_inner(
                    activation,
                    value,
                    reference_cache,
                    deserialization_context,
                    deferred_dates,
                    date_constructor,
                    DeserializationLocation::ArrayElement,
                )
            })
        }
        AmfValue::StrictArray { values, .. } => {
            let obj = ArrayBuilder::empty_with_len(activation, amf0_array_length(values.len()));

            // Register before decoding children so shared and self-references work.
            reference_cache.insert(obj.into());

            let entries = values
                .iter()
                .enumerate()
                .map(|(index, value)| Amf0ArrayEntry::Dense { index, value });
            deserialize_array_entries(activation, obj, entries, |activation, value| {
                deserialize_value_inner(
                    activation,
                    value,
                    reference_cache,
                    deserialization_context,
                    deferred_dates,
                    date_constructor,
                    DeserializationLocation::ArrayElement,
                )
            })
        }
        AmfValue::Object { data, .. } => {
            let obj = Object::new(
                &activation.context.strings,
                Some(activation.prototypes().object),
            );

            let value: Value<'gc> = obj.into();

            // Register before decoding children so typed-object references work.
            reference_cache.insert(value);

            deserialize_object_entries(
                activation,
                obj,
                data.elements.iter(),
                |activation, value| {
                    deserialize_value_inner(
                        activation,
                        value,
                        reference_cache,
                        deserialization_context,
                        deferred_dates,
                        date_constructor,
                        DeserializationLocation::ObjectProperty,
                    )
                },
            )
        }
        AmfValue::Date { data, .. } => {
            let value = match deserialization_context {
                DeserializationContext::LocalConnection | DeserializationContext::NetConnection => {
                    deferred_date_from_amf0(activation, data.time, deferred_dates)
                }
                DeserializationContext::SharedObject => {
                    date_from_amf0_with_native_constructor(activation, date_constructor, data.time)
                }
            };

            reference_cache.insert_date(value, data.time);
            value
        }
        AmfValue::XML { value: content, .. } => {
            // Flash creates a native XML document using the current XML prototype,
            // without invoking the script-visible XML constructor.
            let value = xml_from_amf0(activation, content);

            match deserialization_context {
                DeserializationContext::NetConnection => reference_cache.insert(value),
                DeserializationContext::LocalConnection => {
                    if matches!(location, DeserializationLocation::TopLevel) {
                        reference_cache.remember_top_level_xml(value);
                    }

                    // The XML object itself is not cached. Reserve its slot with
                    // undefined or a placeholder for cross-argument object-property
                    // references; array references to XML still resolve undefined.
                    let cached_value =
                        if reference_cache.next_xml_slot_is_referenced_from_object_property() {
                            Object::new(
                                &activation.context.strings,
                                Some(activation.prototypes().object),
                            )
                            .into()
                        } else {
                            Value::Undefined
                        };
                    reference_cache.insert(cached_value);
                }
                DeserializationContext::SharedObject => {}
            }
            value
        }
        AmfValue::Reference(reference) => {
            if matches!(
                deserialization_context,
                DeserializationContext::LocalConnection
            ) {
                // Flash creates a distinct Date instance for each reference.
                if let Some(time) = reference_cache.date_time(*reference) {
                    return deferred_date_from_amf0(activation, time, deferred_dates);
                }

                if reference_cache.is_xml_reference(*reference) {
                    // Array references to XML always resolve to undefined.
                    if matches!(location, DeserializationLocation::ArrayElement) {
                        return Value::Undefined;
                    }

                    // A nested XML object's cross-argument references resolve to
                    // its placeholder, but sibling references in the source argument
                    // still resolve to undefined.
                    if reference_cache.is_xml_placeholder_reference(*reference) {
                        return reference_cache.get(*reference).unwrap_or(Value::Undefined);
                    }

                    // Repeated top-level XML arguments preserve their XML identity.
                    if matches!(location, DeserializationLocation::TopLevel)
                        && let Some(value) = reference_cache.top_level_xml_value(*reference)
                    {
                        return value;
                    }

                    return Value::Undefined;
                }
            }

            // Invalid references in malformed files resolve to undefined.
            reference_cache.get(*reference).unwrap_or(Value::Undefined)
        }
        _ => Value::Undefined,
    }
}

/// One entry in an AMF0 array, in wire order.
pub(super) enum Amf0ArrayEntry<'a> {
    Dense { index: usize, value: &'a AmfValue },
    Property(&'a Element),
}

/// Where a decoded AMF0 array entry should be stored.
enum Amf0ArrayProperty<'a> {
    Index(i32),
    Named(&'a Element),
}

/// Populate an AVM1 array using the supplied AMF0 value decoder.
pub(super) fn deserialize_array_entries<'gc, 'a>(
    activation: &mut Activation<'_, 'gc>,
    obj: Object<'gc>,
    entries: impl Iterator<Item = Amf0ArrayEntry<'a>>,
    mut deserialize_value: impl FnMut(&mut Activation<'_, 'gc>, &AmfValue) -> Value<'gc>,
) -> Value<'gc> {
    let root: Value<'gc> = obj.into();

    for entry in entries {
        let (value, property) = match entry {
            Amf0ArrayEntry::Dense { index, value } => {
                (value, Amf0ArrayProperty::Index(index as i32))
            }
            Amf0ArrayEntry::Property(entry) => {
                let property = match parse_canonical_array_index(from_utf8(entry.name()).as_ref()) {
                    Some(index) => Amf0ArrayProperty::Index(index),
                    None => Amf0ArrayProperty::Named(entry),
                };
                (entry.value(), property)
            }
        };

        let child = deserialize_value(activation, value);

        // Every supplied entry is explicit, even when its value is undefined.
        // Missing ECMA-array entries are not present in the iterator and remain holes.
        match property {
            Amf0ArrayProperty::Index(index) => {
                obj.set_element(activation, index, child)
                    .expect("Failed to set an AMF0 array element");
            }
            Amf0ArrayProperty::Named(entry) => {
                obj.define_value(
                    activation.gc(),
                    AvmString::new_utf8(activation.gc(), &entry.name),
                    child,
                    Attribute::empty(),
                );
            }
        }
    }

    root
}

/// Populate an AVM1 object using the supplied AMF0 value decoder.
pub(super) fn deserialize_object_entries<'gc, 'a>(
    activation: &mut Activation<'_, 'gc>,
    obj: Object<'gc>,
    entries: impl Iterator<Item = &'a Element>,
    mut deserialize_value: impl FnMut(&mut Activation<'_, 'gc>, &AmfValue) -> Value<'gc>,
) -> Value<'gc> {
    let root: Value<'gc> = obj.into();

    for entry in entries {
        let child = deserialize_value(activation, entry.value());
        let name = AvmString::new_utf8(activation.gc(), &entry.name);
        obj.define_value(activation.gc(), name, child, Attribute::empty());
    }

    root
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::avm1::error::Error;
    use crate::avm1::test_utils::with_avm;

    #[test]
    fn reference_cache_stops_at_the_amf0_reference_limit() {
        with_avm(8, |_activation, _this| -> Result<(), Error> {
            let mut reference_cache = Amf0ReferenceCache::default();

            // AMF0 references use a 16-bit index, so indices 0 through 65535
            // are the complete set of representable references.
            for _ in 0..=u16::MAX {
                reference_cache.insert(Value::Undefined);
            }
            assert_eq!(reference_cache.values.len(), MAX_AMF0_REFERENCES);

            // Additional objects cannot be addressed by an AMF0 reference.
            reference_cache.insert(Value::Null);
            assert_eq!(reference_cache.values.len(), MAX_AMF0_REFERENCES);

            Ok(())
        });
    }
}
