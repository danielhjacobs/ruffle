stop();

var host = this._parent;
host.unloadConstructCalls = 0;

MovieClip.prototype.onConstruct = function() {
    host.unloadConstructCalls = host.unloadConstructCalls + 1;
    trace("onConstruct called for " + this._name);
};

this.customValue = "before unload";
host.missingUnloadSequenceStarted = true;

// Make all three calls from the loaded clip itself, in one frame.
this.unloadMovie();
this.loadMovie("missing-review-test.swf");
this.unloadMovie();
