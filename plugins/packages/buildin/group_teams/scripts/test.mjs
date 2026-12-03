import { mkdir, writeFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import path from "node:path";
import { bundleTestTarget } from "./build.mjs";

const root = fileURLToPath(new URL("../", import.meta.url));
// Compile the tree module to a real ESM file first: the tests must exercise the
// current TypeScript, not a stale copy, and they must not need a TS loader.
const output = await bundleTestTarget();
await mkdir(path.join(root, ".test-dist"), { recursive: true });
await writeFile(path.join(root, ".test-dist/tree.js"), output);
console.log("COMPILED: .test-dist/tree.js " + output.length + " bytes");