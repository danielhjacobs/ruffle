var x = _root.createEmptyMovieClip("a", 1);
x.tag = "t";
x.unloadMovie();

var n = 0;
_root.onEnterFrame = function() {
    trace(x.tag);

    if (++n == 2) {
        trace("UNLOAD_MOVIE_FRAME1_TIMING_COMPLETE");
        delete this.onEnterFrame;
    }
};

stop();
