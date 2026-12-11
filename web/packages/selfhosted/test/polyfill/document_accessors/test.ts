import { injectRuffleAndWait, openTest, playAndMonitor } from "../../utils.js";
import { expect } from "chai";

describe("Document accessor", () => {
    it("loads the test", async () => {
        await openTest(browser, `polyfill/document_accessors`);
    });

    it("Accesses the right content with ruffle", async () => {
        async function setNameAttr(selector: string, value: string) {
            const el = await $(selector);
            await browser.execute(
                (element, val) => {
                    element.setAttribute("name", val);
                },
                el,
                value,
            );
        }

        async function setName(selector: string, value: string) {
            const el = await $(selector);
            await browser.execute(
                (element, val) => {
                    (element as HTMLEmbedElement | HTMLObjectElement).name =
                        val;
                },
                el,
                value,
            );
        }

        async function removeEl(selector: string) {
            const el = await $(selector);
            await browser.execute((element) => {
                element.remove();
            }, el);
        }

        async function getAccessorInfo(name: string) {
            return await browser.execute((name) => {
                const value = (
                    document as unknown as Record<
                        string,
                        HTMLElement | HTMLCollectionOf<HTMLElement>
                    >
                )[name];
                const result = {
                    embeds: 0,
                    objects: 0,
                    length: 0,
                    type: "",
                    isHtmlCollection: false,
                    indexedIds: [] as string[],
                };

                if (!value) {
                    return result;
                }

                if (value instanceof HTMLCollection) {
                    result.isHtmlCollection = true;
                    result.indexedIds = [
                        value[0]?.id ?? "",
                        value[1]?.id ?? "",
                    ];
                }

                if (value instanceof HTMLElement) {
                    result.length = 1;
                    result.type = value.nodeName;
                    if (value.nodeName === "EMBED") {
                        result.embeds = 1;
                    }
                    if (value.nodeName === "OBJECT") {
                        result.objects = 1;
                    }
                    return result;
                }

                if ("length" in value) {
                    result.type = "HTMLCollectionLike";
                    result.length = value.length;
                    for (let i = 0; i < value.length; i++) {
                        const node = value.item(i);
                        if (node?.nodeName === "EMBED") {
                            result.embeds++;
                        }
                        if (node?.nodeName === "OBJECT") {
                            result.objects++;
                        }
                    }
                }

                return result;
            }, name);
        }

        await injectRuffleAndWait(browser);
        await playAndMonitor(
            browser,
            await browser
                .$("#test-container")
                .$("ruffle-embed#emb1")
                .getElement(),
        );
        await playAndMonitor(
            browser,
            await browser
                .$("#test-container")
                .$("ruffle-embed#emb2")
                .getElement(),
        );
        await playAndMonitor(
            browser,
            await browser
                .$("#test-container")
                .$("ruffle-embed#emb3")
                .getElement(),
        );
        await playAndMonitor(
            browser,
            await browser
                .$("#test-container")
                .$("ruffle-object#obj1")
                .getElement(),
        );

        //
        // Before changes
        //
        const fl = await getAccessorInfo("fl");
        expect(fl.type).to.equal("HTMLCollectionLike");
        expect(fl.length).to.equal(4);
        expect(fl.embeds).to.equal(3);
        expect(fl.objects).to.equal(1);
        expect(fl.isHtmlCollection).to.equal(true);
        expect(fl.indexedIds).to.deep.equal(["emb1", "emb2"]);

        //
        // Change emb1.name = "test"
        //
        await setName("#emb1", "test");
        const test1 = await getAccessorInfo("test");
        const fl1 = await getAccessorInfo("fl");

        expect(test1.type).to.equal("EMBED");
        expect(test1.length).to.equal(1);
        expect(test1.embeds).to.equal(1);
        expect(test1.objects).to.equal(0);

        expect(fl1.type).to.equal("HTMLCollectionLike");
        expect(fl1.length).to.equal(3);
        expect(fl1.embeds).to.equal(2);
        expect(fl1.objects).to.equal(1);

        //
        // Change emb2.setAttribute("name", "test")
        //
        await setNameAttr("#emb2", "test");
        const test2 = await getAccessorInfo("test");
        const fl2 = await getAccessorInfo("fl");

        expect(test2.type).to.equal("HTMLCollectionLike");
        expect(test2.length).to.equal(2);
        expect(test2.embeds).to.equal(2);
        expect(test2.objects).to.equal(0);
        expect(test2.isHtmlCollection).to.equal(true);
        expect(test2.indexedIds).to.deep.equal(["emb1", "emb2"]);

        expect(fl2.type).to.equal("HTMLCollectionLike");
        expect(fl2.length).to.equal(2);
        expect(fl2.embeds).to.equal(1);
        expect(fl2.objects).to.equal(1);

        //
        // Move emb2 back to name="fl"
        //
        await setName("#emb2", "fl");
        const test3 = await getAccessorInfo("test");
        const fl3 = await getAccessorInfo("fl");

        expect(test3.type).to.equal("EMBED");
        expect(test3.length).to.equal(1);
        expect(test3.embeds).to.equal(1);
        expect(test3.objects).to.equal(0);

        expect(fl3.type).to.equal("HTMLCollectionLike");
        expect(fl3.length).to.equal(3);
        expect(fl3.embeds).to.equal(2);
        expect(fl3.objects).to.equal(1);

        //
        // Remove emb1
        //
        await removeEl("#emb1");
        const test4 = await getAccessorInfo("test");
        const fl4 = await getAccessorInfo("fl");

        expect(test4.type).to.equal("");
        expect(test4.length).to.equal(0);
        expect(fl4.type).to.equal("HTMLCollectionLike");
        expect(fl4.length).to.equal(3);
        expect(fl4.embeds).to.equal(2);
        expect(fl4.objects).to.equal(1);
    });

    it("Forwards Flash API and callbacks to object wrapper", async () => {
        await openTest(browser, "polyfill/document_accessors");
        await injectRuffleAndWait(browser);

        const player = await browser.$("#cove-embed").getElement();
        await playAndMonitor(browser, player, [
            "ExternalInterface.available: true",
        ]);

        const result = await browser.execute(() => {
            type LegacyObject = HTMLObjectElement & {
                returnAValue: (value: number) => number;
                PercentLoaded: () => number;
            };
            type RuffleEmbed = HTMLElement & {
                PercentLoaded: () => number;
            };

            const wrapper = document.querySelector(
                "#cove",
            ) as LegacyObject | null;
            const documentNamed = (
                document as unknown as Record<string, unknown>
            )["cove"];
            const windowNamed = (
                window as unknown as Record<string, unknown>
            )["cove"];
            const player = document.querySelector(
                "#cove-embed",
            ) as RuffleEmbed | null;

            if (
                !wrapper ||
                !player ||
                typeof wrapper.returnAValue !== "function" ||
                typeof wrapper.PercentLoaded !== "function"
            ) {
                return {
                    documentNamedIsWrapper: documentNamed === wrapper,
                    windowNamedIsWrapper: windowNamed === wrapper,
                    hasCallback: false,
                    callbackResult: null,
                    wrapperPercentLoaded: null,
                    playerPercentLoaded: null,
                };
            }

            return {
                documentNamedIsWrapper: documentNamed === wrapper,
                windowNamedIsWrapper: windowNamed === wrapper,
                hasCallback: true,
                callbackResult: wrapper.returnAValue(123.4),
                wrapperPercentLoaded: wrapper.PercentLoaded(),
                playerPercentLoaded: player.PercentLoaded(),
            };
        });

        expect(result.documentNamedIsWrapper).to.equal(true);
        expect(result.windowNamedIsWrapper).to.equal(true);
        expect(result.hasCallback).to.equal(true);
        expect(result.callbackResult).to.equal(123.4);
        expect(result.wrapperPercentLoaded).to.equal(
            result.playerPercentLoaded,
        );
    });

    it("Keeps named access live across lifecycle and native-property edge cases", async () => {
        await openTest(browser, "polyfill/document_accessors");
        await injectRuffleAndWait(browser);

        const results = await browser.execute(async () => {
            const namedDocument = document as unknown as Record<
                string,
                unknown
            >;
            const container = document.querySelector(
                "#test-container",
            ) as HTMLElement;
            const first = document.querySelector("#emb1") as HTMLElement;
            const second = document.querySelector("#emb2") as HTMLElement;

            const collection = namedDocument[
                "fl"
            ] as HTMLCollectionOf<HTMLElement>;
            const orderBefore = [collection[0]?.id, collection[1]?.id];
            container.insertBefore(second, first);
            const orderAfterMove = [collection[0]?.id, collection[1]?.id];
            container.insertBefore(first, second);
            const namedItemById = collection.namedItem("obj1")?.id;

            const nativeEmbed = document.createElement("embed");
            nativeEmbed.setAttribute("name", "fl");
            container.appendChild(nativeEmbed);
            const mixedCollection = collection;
            const mixedLength = mixedCollection.length;
            const includesNativeElement =
                Array.from(mixedCollection).includes(nativeEmbed);
            nativeEmbed.remove();

            const object = namedDocument["obj1"];
            const objectIdInitiallyRegistered =
                object === document.querySelector("#obj1");

            const pending = document.createElement(
                "ruffle-embed",
            ) as HTMLElement & {
                load: (
                    options: unknown,
                    isPolyfillElement?: boolean,
                ) => Promise<void>;
            };
            let finishLoad: (() => void) | undefined;
            pending.load = () =>
                new Promise<void>((resolve) => {
                    finishLoad = resolve;
                });
            pending.setAttribute("name", "pendingDocumentAccessor");
            pending.setAttribute("src", "/test_assets/example.swf");
            container.appendChild(pending);
            const registeredBeforeLoadCompletes =
                namedDocument["pendingDocumentAccessor"] === pending;
            pending.remove();
            const removedBeforeLoadCompletes =
                namedDocument["pendingDocumentAccessor"] === undefined;
            finishLoad?.();
            await Promise.resolve();
            await Promise.resolve();
            const notReRegisteredAfterLoad =
                namedDocument["pendingDocumentAccessor"] === undefined;

            const objectWithoutName = document.createElement(
                "ruffle-object",
            ) as HTMLElement;
            objectWithoutName.id = "objectIdOnly";
            container.appendChild(objectWithoutName);
            const objectIdRegistered =
                namedDocument["objectIdOnly"] === objectWithoutName;
            objectWithoutName.id = "objectIdChanged";
            const objectIdUpdated =
                namedDocument["objectIdOnly"] === undefined &&
                namedDocument["objectIdChanged"] === objectWithoutName;
            objectWithoutName.remove();

            const namelessAfterRemoval = document.createElement(
                "ruffle-embed",
            ) as HTMLElement;
            namelessAfterRemoval.setAttribute("name", "removedNameAttribute");
            container.appendChild(namelessAfterRemoval);
            const nameWasRegistered =
                namedDocument["removedNameAttribute"] === namelessAfterRemoval;
            namelessAfterRemoval.removeAttribute("name");
            const nameAttributeStayedRemoved =
                !namelessAfterRemoval.hasAttribute("name");
            const accessorWasRemoved =
                namedDocument["removedNameAttribute"] === undefined;
            namelessAfterRemoval.remove();

            const originalCreateElement = document.createElement;
            const createElementCollision = document.createElement(
                "ruffle-embed",
            ) as HTMLElement;
            createElementCollision.setAttribute("name", "createElement");
            container.appendChild(createElementCollision);
            const nativeMethodWasShadowed =
                namedDocument["createElement"] === createElementCollision;
            createElementCollision.remove();
            const nativeMethodWasRestored =
                document.createElement === originalCreateElement;

            const userDefinedName = "ruffleUserDefinedDocumentProperty";
            namedDocument[userDefinedName] = "page value";
            const userDefinedCollision = originalCreateElement.call(
                document,
                "ruffle-embed",
            ) as HTMLElement;
            userDefinedCollision.setAttribute("name", userDefinedName);
            container.appendChild(userDefinedCollision);
            const userPropertyWasPreserved =
                namedDocument[userDefinedName] === "page value";
            userDefinedCollision.remove();
            const userPropertySurvivedRemoval =
                namedDocument[userDefinedName] === "page value";
            Reflect.deleteProperty(document, userDefinedName);

            return {
                orderBefore,
                orderAfterMove,
                namedItemById,
                mixedLength,
                includesNativeElement,
                objectIdInitiallyRegistered,
                registeredBeforeLoadCompletes,
                removedBeforeLoadCompletes,
                notReRegisteredAfterLoad,
                objectIdRegistered,
                objectIdUpdated,
                nameWasRegistered,
                nameAttributeStayedRemoved,
                accessorWasRemoved,
                nativeMethodWasShadowed,
                nativeMethodWasRestored,
                userPropertyWasPreserved,
                userPropertySurvivedRemoval,
            };
        });

        expect(results.orderBefore).to.deep.equal(["emb1", "emb2"]);
        expect(results.orderAfterMove).to.deep.equal(["emb2", "emb1"]);
        expect(results.namedItemById).to.equal("obj1");
        expect(results.mixedLength).to.equal(5);
        expect(results.includesNativeElement).to.equal(true);
        expect(results.objectIdInitiallyRegistered).to.equal(true);
        expect(results.registeredBeforeLoadCompletes).to.equal(true);
        expect(results.removedBeforeLoadCompletes).to.equal(true);
        expect(results.notReRegisteredAfterLoad).to.equal(true);
        expect(results.objectIdRegistered).to.equal(true);
        expect(results.objectIdUpdated).to.equal(true);
        expect(results.nameWasRegistered).to.equal(true);
        expect(results.nameAttributeStayedRemoved).to.equal(true);
        expect(results.accessorWasRemoved).to.equal(true);
        expect(results.nativeMethodWasShadowed).to.equal(true);
        expect(results.nativeMethodWasRestored).to.equal(true);
        expect(results.userPropertyWasPreserved).to.equal(true);
        expect(results.userPropertySurvivedRemoval).to.equal(true);
    });
});
