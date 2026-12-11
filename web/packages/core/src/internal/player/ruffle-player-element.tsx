import type {
    DataLoadOptions,
    URLLoadOptions,
} from "../../public/config/index.js";
import {
    MovieMetadata,
    PlayerElement,
    ReadyState,
} from "../../public/player/index.js";
import { InnerPlayer } from "./inner.js";
import { APIVersions } from "../../public/player/index.js";
import { PlayerV1Impl } from "./impl_v1.js";
import { FLASH_API_MEMBERS } from "../../public/player/flash.js";
import type { FlashAPI } from "../../public/player/flash.js";

/**
 * The ruffle player element that should be inserted onto the page.
 *
 * This element will represent the rendered and intractable flash movie.
 */
export class RufflePlayerElement extends HTMLElement implements PlayerElement {
    #inner: InnerPlayer;
    #legacyFSCommandHandler: ((command: string, args: string) => void) | null =
        null;

    get onFSCommand(): ((command: string, args: string) => void) | null {
        return this.#legacyFSCommandHandler;
    }

    set onFSCommand(value: ((command: string, args: string) => void) | null) {
        this.#legacyFSCommandHandler = value;
    }

    get readyState(): ReadyState {
        return this.#inner._readyState;
    }

    get metadata(): MovieMetadata | null {
        return this.#inner.metadata;
    }

    constructor() {
        super();
        this.#inner = new InnerPlayer(
            this,
            () => this.debugPlayerInfo(),
            (name) => {
                const callback = (...args: unknown[]) =>
                    this.#inner.callExternalInterface(name, args);
                const targets: HTMLElement[] = [this];

                // A legacy Flash <object> can wrap an <embed>. Ruffle replaces
                // the embed, but browsers may keep exposing the native object
                // for both document and window named access. Mirror the
                // ExternalInterface callback onto that wrapper as well.
                const objectWrapper = this.getLegacyObjectWrapper();
                if (objectWrapper) {
                    targets.push(objectWrapper);
                }

                for (const target of targets) {
                    try {
                        Object.defineProperty(target, name, {
                            value: callback,
                            configurable: true,
                        });
                    } catch (error) {
                        console.warn(
                            `Error setting ExternalInterface legacy callback for ${name}`,
                            error,
                        );
                    }
                }
            },
        );
        this.#inner.addFSCommandHandler((command, args) => {
            this.#legacyFSCommandHandler?.(command, args);
        });
    }

    ruffle<V extends keyof APIVersions = 1>(version?: V): APIVersions[V] {
        const v = version ?? 1;
        if (v === 1) {
            return new PlayerV1Impl(this.#inner) as APIVersions[V];
        }
        throw new Error(`Version ${version} not supported.`);
    }

    get loadedConfig(): URLLoadOptions | DataLoadOptions | null {
        return this.#inner.loadedConfig ?? null;
    }

    connectedCallback(): void {
        this.#inner.updateStyles();
        this.exposeFlashAPIOnObjectWrapper();
    }

    /**
     * Expose the Flash scripting API on a matching native object wrapper.
     *
     * The browser may continue returning the native object for named access
     * after Ruffle replaces its nested embed. Forwarding the complete
     * FlashAPI member list keeps that object usable as the movie element.
     */
    private exposeFlashAPIOnObjectWrapper(): void {
        const objectWrapper = this.getLegacyObjectWrapper();
        if (!objectWrapper) {
            return;
        }

        const player = this as unknown as Record<keyof FlashAPI, unknown>;
        for (const name of Object.keys(FLASH_API_MEMBERS) as Array<
            keyof FlashAPI
        >) {
            try {
                Object.defineProperty(objectWrapper, name, {
                    configurable: true,
                    get: () => {
                        const value = player[name];
                        return typeof value === "function"
                            ? value.bind(this)
                            : value;
                    },
                    set: (value: unknown) => {
                        Reflect.set(player, name, value, this);
                    },
                });
            } catch (error) {
                console.warn(
                    `Error exposing Flash API member ${String(name)} on legacy object wrapper`,
                    error,
                );
            }
        }
    }

    /**
     * Find a native object wrapper whose legacy name identifies this player.
     *
     * @returns The matching object wrapper, if any.
     */
    private getLegacyObjectWrapper(): HTMLElement | undefined {
        const name = this.getAttribute("name");
        const objectWrapper = this.parentElement?.closest("object");
        if (
            name &&
            objectWrapper &&
            (objectWrapper.id === name ||
                objectWrapper.getAttribute("name") === name)
        ) {
            return objectWrapper as HTMLElement;
        }
        return undefined;
    }

    static get observedAttributes(): string[] {
        return ["width", "height", "align"];
    }

    attributeChangedCallback(
        name: string,
        _oldValue: string | undefined,
        _newValue: string | undefined,
    ): void {
        if (RufflePlayerElement.observedAttributes.includes(name)) {
            this.#inner.updateStyles();
        }
    }

    disconnectedCallback(): void {
        this.#inner.destroy();
    }

    async reload(): Promise<void> {
        await this.#inner.reload();
    }

    async load(
        options: string | URLLoadOptions | DataLoadOptions,
        isPolyfillElement: boolean = false,
    ): Promise<void> {
        await this.#inner.load(options, isPolyfillElement);
    }

    play(): void {
        this.#inner.play();
    }

    get isPlaying(): boolean {
        return this.#inner.isPlaying;
    }

    get volume(): number {
        return this.#inner.volume;
    }

    set volume(value: number) {
        this.#inner.volume = value;
    }

    get fullscreenEnabled(): boolean {
        return this.#inner.fullscreenEnabled;
    }

    get isFullscreen(): boolean {
        return this.#inner.isFullscreen;
    }

    setFullscreen(isFull: boolean): void {
        this.#inner.setFullscreen(isFull);
    }

    enterFullscreen(): void {
        this.#inner.enterFullscreen();
    }

    exitFullscreen(): void {
        this.#inner.exitFullscreen();
    }

    async downloadSwf(): Promise<void> {
        await this.#inner.downloadSwf();
    }

    pause(): void {
        this.#inner.pause();
    }

    set traceObserver(observer: ((message: string) => void) | null) {
        this.#inner.traceObserver = observer;
    }

    protected debugPlayerInfo(): string {
        return "";
    }

    public PercentLoaded(): number {
        // [NA] This is a stub - we need to research how this is actually implemented (is it just base swf loadedBytes?)
        if (this.#inner._readyState === ReadyState.Loaded) {
            return 100;
        } else {
            return 0;
        }
    }

    get config(): URLLoadOptions | DataLoadOptions | object {
        return this.#inner.config;
    }

    set config(value: URLLoadOptions | DataLoadOptions | object) {
        this.#inner.config = value;
    }

    displayMessage(message: string): void {
        this.#inner.displayMessage(message);
    }
}

/**
 * Copies attributes and children from another element to a target element.
 * Used by the polyfill elements, RuffleObject and RuffleEmbed.
 *
 * @param element The element to copy all attributes from.
 * @param destination The element to copy all attributes to.
 */
export function copyElement(element: Element, destination: Element): void {
    if (element) {
        for (const attribute of element.attributes) {
            if (attribute.specified) {
                // Issue 468: Chrome "Click to Active Flash" box stomps on title attribute
                if (
                    attribute.name === "title" &&
                    attribute.value === "Adobe Flash Player"
                ) {
                    continue;
                }

                try {
                    destination.setAttribute(attribute.name, attribute.value);
                } catch (_err) {
                    // The embed may have invalid attributes, so handle these gracefully.
                    console.warn(
                        `Unable to set attribute ${attribute.name} on Ruffle instance`,
                    );
                }
            }
        }

        for (const node of Array.from(element.children)) {
            destination.appendChild(node);
        }
    }
}
