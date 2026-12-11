/**
 * These are properties and methods that Flash added to its `<embed>/<object>` tags.
 * These don't seem to be documented in full anywhere, and Ruffle adds them as we encounter some.
 * You are discouraged from using these, and they exist only to support legacy websites from decades ago.
 *
 * Extra methods or properties may appear at any time, due to `ExternalInterface.addCallback()`.
 * It may even overwrite existing methods or properties.
 */
export interface FlashAPI {
    /**
     * Returns the movies loaded process, in a percent from 0 to 100.
     * Ruffle may just return 0 or 100.
     *
     * @returns a value from 0 to 100, inclusive.
     */
    PercentLoaded(): number;
}

/**
 * Runtime list of the members exposed by the Flash scripting API.
 *
 * Keep this in sync with {@link FlashAPI}. The `satisfies` check below
 * makes adding a member to the interface require adding it to this list,
 * allowing wrappers for native Flash elements to forward the whole API.
 */
export const FLASH_API_MEMBERS = {
    PercentLoaded: true,
} satisfies Record<keyof FlashAPI, true>;
