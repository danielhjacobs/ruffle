package {
    import flash.display.Loader;
    import flash.display.MovieClip;
    import flash.events.Event;
    import flash.events.IOErrorEvent;
    import flash.net.URLRequest;

    public class Test extends MovieClip {
        private var loader:Loader;
        private var frames:int = 0;

        public function Test() {
            trace("AVM1 Loader root unload test started");

            loader = new Loader();
            loader.contentLoaderInfo.addEventListener(Event.INIT, onInit);
            loader.contentLoaderInfo.addEventListener(Event.COMPLETE, onComplete);
            loader.contentLoaderInfo.addEventListener(Event.UNLOAD, onUnload);
            loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR, onError);
            addChild(loader);
            loader.load(new URLRequest("child.swf"));

            addEventListener(Event.ENTER_FRAME, onEnterFrame);
        }

        private function onInit(event:Event):void {
            trace("LoaderInfo INIT");
        }

        private function onComplete(event:Event):void {
            trace("LoaderInfo COMPLETE");
        }

        private function onUnload(event:Event):void {
            trace("LoaderInfo UNLOAD");
        }

        private function onError(event:IOErrorEvent):void {
            trace("LoaderInfo IO_ERROR: " + event.text);
        }

        private function onEnterFrame(event:Event):void {
            frames++;
            if (frames == 30) {
                trace("loader child count at end: " + loader.numChildren);
                trace("loader content available: " + (loader.content != null));
                trace("AVM2_LOADER_AVM1_SELF_UNLOAD_COMPLETE");
                removeEventListener(Event.ENTER_FRAME, onEnterFrame);
            }
        }
    }
}
