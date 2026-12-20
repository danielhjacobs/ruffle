stop();

var constructCalls = 0;
MovieClip.prototype.onConstruct = function() {
    constructCalls++;
    trace("onConstruct called for " + this._name);
};

trace("source exists: " + (this.source != undefined));
var duplicated = this.source.duplicateMovieClip("duplicated", 2);
trace("duplicateMovieClip returned: " + (duplicated != undefined));
trace("SWF5 onConstruct calls: " + constructCalls);

if (duplicated != undefined && constructCalls == 0) {
    trace("SWF5_ONCONSTRUCT_COMPLETE");
} else {
    trace("SWF5_ONCONSTRUCT_UNEXPECTED");
}
