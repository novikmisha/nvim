import { existsSync, readFileSync } from "node:fs";
import { homedir } from "node:os";
import { createInterface } from "node:readline";
import { initWasm, Resvg } from "@resvg/resvg-wasm";
import { render } from "pele";

await initWasm(readFileSync(new URL(import.meta.resolve("@resvg/resvg-wasm/index_bg.wasm"))));

// The WASM rasterizer needs font data even when the font is installed locally.
const [family, ...fonts] = [
    ["Fira Code", `${homedir()}/Library/Fonts/FiraCode-Regular.ttf`, `${homedir()}/Library/Fonts/FiraCode-Bold.ttf`],
    ["Arial", "/System/Library/Fonts/Supplemental/Arial.ttf", "/System/Library/Fonts/Supplemental/Arial Bold.ttf"],
    ["DejaVu Sans", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"],
].find(([, regular]) => existsSync(regular)) ?? [];
if (!family) throw new Error("Pele needs Fira Code, Arial or DejaVu Sans");
const font = {
    fontBuffers: fonts.filter(existsSync).map(path => readFileSync(path)),
    defaultFontFamily: family,
    defaultFontSize: 16,
};

// Fira Code uses a fixed advance of 1200 units per 1950-unit em.
const measurer = family === "Fira Code"
    ? { width: (text, size) => [...text].length * size * 1200 / 1950 }
    : undefined;

// Pele uses nested CSS variables, which resvg does not resolve.
function resolveColors(svg, theme) {
    const vars = { ...theme };
    for (const [, name, value] of svg.matchAll(/(--[\w-]+)\s*:\s*([^;"}]+)/g)) {
        vars[name] ??= value;
    }
    for (let i = 0; i < 8 && svg.includes("var("); i++) {
        svg = svg.replace(/var\((--[\w-]+)(?:,\s*([^()]+))?\)/g,
            (_, name, fallback) => vars[name] ?? fallback ?? "initial");
    }
    return svg;
}

async function draw({ source, theme, target }) {
    let raster, png;
    try {
        const { svg, width, height } = render(source, {
            fontFamily: family, fontFamilyMono: family, measurer,
            responsive: false, links: false, images: false,
        });
        const diagram = resolveColors(svg, theme);
        const background = theme["--pele-bg"];
        if (target === "browser") {
            const { preview } = await import("./browser.mjs");
            return { url: await preview(diagram, width, height, background) };
        }
        raster = new Resvg(diagram, {
            font, background,
            fitTo: { mode: "zoom", value: Math.min(2, 2400 / width, 2400 / height) },
        });
        png = raster.render();
        return {
            width: png.width,
            height: png.height,
            data: Buffer.from(png.asPng()).toString("base64"),
        };
    } catch (error) {
        return { error: error.message };
    } finally {
        png?.free();
        raster?.free();
    }
}

// Trigger lazy font parsing and WASM compilation before the first preview.
if (process.argv.includes("--warm")) await draw({ source: "flowchart LR\nA --> B", theme: {} });

// One JSON line per diagram, with no intermediate files.
for await (const line of createInterface({ input: process.stdin })) {
    const request = JSON.parse(line);
    process.stdout.write(JSON.stringify({ key: request.key, ...await draw(request) }) + "\n");
}
