stop();

var a = this.createEmptyMovieClip("a", 1);
a.mark = "A";
a.onUnload = function() {
    trace("onUnload " + this.mark);
};

a.unloadMovie();
a._name = "z";

var c = this.createEmptyMovieClip("a", 2);
c.mark = "C";
c.onUnload = function() {
    trace("onUnload " + this.mark);
};

var frames = 0;
this.onEnterFrame = function() {
    frames++;

    if (frames == 4) {
        trace("UNLOAD_MOVIE_RENAME_TARGET_PATH_COMPLETE");
        delete this.onEnterFrame;
    }
};
