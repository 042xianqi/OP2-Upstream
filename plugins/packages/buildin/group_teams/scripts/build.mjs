import { build } from "esbuild";
import { mkdir, readFile, readdir, writeFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";
import path from "node:path";
import { zipSync } from "fflate";

const root = fileURLToPath(new URL("../", import.meta.url));

/** Enumerates package sources so installed plugins stay readable and editable. */
async function sources(directory) {
  const files = [];
  for (const entry of await readdir(path.join(root, directory), { withFileTypes: true })) {
    const name = `${directory}/${entry.name}`;
    if (entry.isDirectory()) files.push(...await sources(name));
    else if (entry.isFile()) files.push(name);
    else throw new Error(`Unsupported package entry: ${name}`);
  }
  return files.sort();
}

/**
 * Bundles one entry file into a single CommonJS module.
 *
 * Compose screens must stay outside the main bundle: the host only accepts a
 * registered `screen` that resolves to a function exported by a module it can
 * load, and a screen inlined into `dist/main.js` is a local closure the host
 * rejects with "requires an exported ToolPkg function reference".
 */
async function bundleEntry(entryPath, externals) {
  const result = await build({
    absWorkingDir: root,
    entryPoints: [path.join(root, entryPath)],
    bundle: true,
    external: externals,
    format: "cjs",
    platform: "neutral",
    target: "es2020",
    write: false,
    charset: "utf8",
    legalComments: "none",
  });
  if (result.outputFiles.length !== 1) throw new Error(`Expected exactly one bundle for ${entryPath}`);
  return result.outputFiles[0].contents;
}

/** Bundles the provider entry; the engine owns async continuation compilation. */
export async function bundleMain() {
  return bundleEntry("src/main.ts", ["./ui/*.ui.js"]);
}

/** Bundles the Compose screens as separate loadable modules. */
export async function bundleScreens() {
  const bundles = {};
  for (const entry of ["ui/home.ui"]) {
    bundles[`dist/${entry}.js`] = await bundleEntry(`src/${entry}.ts`, []);
  }
  return bundles;
}

/** Compiles the tree logic for Node tests without pulling in the plugin host. */
export async function bundleTestTarget() {
  const result = await build({
    absWorkingDir: root,
    entryPoints: [path.join(root, "src/tree.ts")],
    bundle: true,
    format: "esm",
    platform: "neutral",
    target: "es2020",
    outfile: path.join(root, ".test-dist/tree.js"),
    write: false,
    charset: "utf8",
  });
  if (result.outputFiles.length !== 1) throw new Error("The tree module must produce one test bundle");
  return result.outputFiles[0].contents;
}

/** Packages the exact current sources plus the executable bundles. */
export async function buildPackage() {
  const main = await bundleMain();
  const screens = await bundleScreens();
  const files = {};
  for (const name of ["manifest.json", "package.json", "tsconfig.json",
    ...await sources("src"), ...await sources("scripts"), ...await sources("resources")]) {
    files[name] = new Uint8Array(await readFile(path.join(root, name)));
  }
  files["dist/main.js"] = new Uint8Array(main);
  await mkdir(path.join(root, "dist"), { recursive: true });
  await writeFile(path.join(root, "dist/main.js"), main);
  // Screens are shipped as their own modules so the host can import the exported
  // handler; inlining them into main.js makes registration fail at parse time.
  for (const [name, bytes] of Object.entries(screens)) {
    files[name] = new Uint8Array(bytes);
    await mkdir(path.dirname(path.join(root, name)), { recursive: true });
    await writeFile(path.join(root, name), bytes);
  }
  // A plugin with no static resources must not declare any, so the manifest is the
  // single source of truth for what the archive contains.
  const manifest = JSON.parse(new TextDecoder().decode(files["manifest.json"]));
  for (const resource of manifest.resources ?? []) {
    if (!(files[resource.path] instanceof Uint8Array)) {
      throw new Error("Declared resource is missing from package: " + resource.path);
    }
  }
  const archive = zipSync(files, { mtime: new Date(1980, 0, 1) });
  await writeFile(path.join(root, "dist/group_teams.toolpkg"), archive);
  console.log("PACKED: group_teams.toolpkg " + Object.keys(files).length + " files");
  return files;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) await buildPackage();
