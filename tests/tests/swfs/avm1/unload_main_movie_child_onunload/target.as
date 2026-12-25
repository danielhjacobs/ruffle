stop();

this.onUnload = function() {
    trace("TARGET_ROOT_ONUNLOAD");
};

var child = createEmptyMovieClip("child", 1);
child.onUnload = function() {
    trace("TARGET_CHILD_ONUNLOAD");
};

this.ready = true;
trace("TARGET_READY");
