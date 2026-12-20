stop();

var listener = createEmptyMovieClip("listener", 1);
listener.onMouseDown = function() {
    trace("old listener handler");
};
Mouse.addListener(listener);

listener.unloadMovie();
listener.onMouseDown = function() {
    trace("new listener handler");
};

Mouse.broadcastMessage("onMouseDown");
trace("LISTENER_REPLACEMENT_COMPLETE");
