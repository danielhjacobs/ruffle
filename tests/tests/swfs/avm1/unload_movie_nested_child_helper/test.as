stop();

var host = this;
var parentClip = host.createEmptyMovieClip("parent", 1);

parentClip.helper = function() {
    return "parent helper result";
};

var child = parentClip.createEmptyMovieClip("child", 1);
child.onUnload = function() {
    var result = this._parent.helper();
    trace("nested child parent helper result: " + result);
    if (result == "parent helper result") {
        trace("NESTED_CHILD_HELPER_COMPLETE");
    } else {
        trace("NESTED_CHILD_HELPER_UNEXPECTED");
    }
};

parentClip.unloadMovie();
