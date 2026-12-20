stop();

this.customValue = "before unload";
this._parent.missingUnloadSequenceStarted = true;

// Make all three calls from the loaded clip itself, in one frame.
this.unloadMovie();
this.loadMovie("missing-review-test.swf");
this.unloadMovie();
