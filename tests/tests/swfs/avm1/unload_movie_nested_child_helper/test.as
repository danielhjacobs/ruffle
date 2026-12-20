stop();

var host = this;
var parent = host.createEmptyMovieClip("parent", 1);
var child = parent.createEmptyMovieClip("child", 1);

child.helper = function() {
    return "helper result";
};
child.onUnload = function() {
    trace("nested child helper result: " + this.helper());
    trace("NESTED_CHILD_HELPER_COMPLETE");
};

parent.unloadMovie();
