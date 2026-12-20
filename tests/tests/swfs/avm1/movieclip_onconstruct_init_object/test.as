stop();

MovieClip.prototype.onConstruct = function() {
    trace("onConstruct " + this._name + " before init value=" + this.initValue);
    this.initValue = "construct default";
};

var attached = attachMovie("testSymbol", "attached", 1, {initValue: "attach init"});
trace("attachMovie final value: " + attached.initValue);

var duplicated = attached.duplicateMovieClip(
    "duplicated",
    2,
    {initValue: "duplicate init"}
);
trace("duplicateMovieClip final value: " + duplicated.initValue);
trace("INIT_OBJECT_ORDER_COMPLETE");
