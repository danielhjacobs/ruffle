stop();

_level0.unloadConstructCalls = 0;

MovieClip.prototype.onConstruct = function() {
    trace("onConstruct called for " + this._name);
    _level0.unloadConstructCalls = _level0.unloadConstructCalls + 1;
};

this.customValue = "before unload";
_level0.missingUnloadSequenceStarted = true;

// Make all three calls from the loaded clip itself, in one frame.
this.unloadMovie();
this.loadMovie("missing-review-test.swf");
this.unloadMovie();
