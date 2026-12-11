var attributeToStringCalls = 0;

function makeThrowingAttribute(errorMessage) {
    var value = new Object();

    value.toString = function() {
        attributeToStringCalls++;
        throw errorMessage;
    };

    return value;
}

// These attributes have their own throwing toString functions. They are
// fallback probes: after the first error, Flash must not invoke these methods.
var firstXml = new XML("<first/>");
var firstAttributes = firstXml.firstChild.attributes;
var firstAttribute = makeThrowingAttribute(
    "First XML attribute conversion error"
);
var secondAttribute = makeThrowingAttribute(
    "Second XML attribute conversion error"
);

firstAttributes["a"] = firstAttribute;
firstAttributes["b"] = secondAttribute;

var secondXml = new XML("<second/>");
var secondAttributes = secondXml.firstChild.attributes;
var thirdAttribute = makeThrowingAttribute(
    "Second XML document attribute conversion error"
);

secondAttributes["c"] = thirdAttribute;

// Control case: this object has no own toString function.
var plainXml = new XML("<plain/>");
plainXml.firstChild.attributes["ordinary"] = new Object();

// LocalConnection serializes send arguments last-to-first. This is therefore
// processed before the values array and establishes the deferred error.
var triggerXml = new XML("<trigger/>");
var triggerAttributes = triggerXml.firstChild.attributes;
var triggerAttribute = makeThrowingAttribute(
    "Trigger XML attribute conversion error"
);

triggerAttributes["d"] = triggerAttribute;

trace("Attribute objects retained: " +
    (firstAttributes["a"] === firstAttribute &&
     firstAttributes["b"] === secondAttribute &&
     secondAttributes["c"] === thirdAttribute &&
     triggerAttributes["d"] === triggerAttribute));

var values = new Array();
values[0] = firstXml;
values[1] = secondXml;
values[2] = plainXml;

var receiver = new LocalConnection();
receiver.onReceive = function(receivedValues, receivedTriggerXml) {
    trace("--- Receiver callback after send error ---");
    trace("Argument type: " + typeof receivedValues);
    trace("Is Array: " + (receivedValues instanceof Array));

    if (receivedValues instanceof Array) {
        trace("Length: " + receivedValues.length);
        trace("First XML: " + receivedValues[0]);
        trace("Second XML: " + receivedValues[1]);
        trace("Third XML: " + receivedValues[2]);
    }

    trace("Trigger XML: " + receivedTriggerXml);
};

receiver.connect("xml_stringification_error");

var sender = new LocalConnection();

trace("--- Send LocalConnection ---");

try {
    sender.send(
        "xml_stringification_error",
        "onReceive",
        values,
        triggerXml
    );
    trace("Send returned normally");
} catch (e) {
    trace("Send threw: " + e);
}

trace("Attribute toString calls: " + attributeToStringCalls);
