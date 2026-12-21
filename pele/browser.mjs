import { randomUUID } from "node:crypto";
import { once } from "node:events";
import { createServer } from "node:http";

export async function preview(svg, width, height, background) {
    // Keep diagram markup isolated from the page's scripts.
    const html = `<!doctype html><meta charset="utf-8"><title>Mermaid · Pele</title>
<style>
body { margin:0; background:${background}; color:#ebdbb2; font:14px system-ui }
header { display:flex; align-items:center; gap:9px; padding:0 16px; height:50px; background:#1d2021 }
b { margin-right:auto }
button { font:inherit; color:inherit; background:#3c3836; border:0; border-radius:6px; padding:6px 13px; cursor:pointer }
button:hover { background:#665c54 }
main { height:calc(100vh - 50px); overflow:auto; cursor:grab }
main:active { cursor:grabbing }
img { display:block; margin:auto; user-select:none }
</style>
<header><b>Mermaid · Pele</b>Drag to pan
    <button onclick="zoom(scale / 1.25)">−</button><button onclick="zoom(1)">100%</button>
    <button onclick="zoom(scale * 1.25)">+</button><button onclick="zoom(fit())">Fit</button>
</header>
<main><img draggable="false" width="${width}" src="data:image/svg+xml;base64,${Buffer.from(svg).toString("base64")}"></main>
<script>
const view = document.querySelector("main"), image = document.querySelector("img");
const fit = () => Math.min(1, view.clientWidth / ${width}, view.clientHeight / ${height});
let scale = 1;
function zoom(next) {
    const x = view.clientWidth / 2, y = view.clientHeight / 2;
    const ratio = Math.min(6, Math.max(fit(), next)) / scale;
    const left = (view.scrollLeft + Math.min(x, image.width / 2)) * ratio - x;
    const top = (view.scrollTop + Math.min(y, image.height / 2)) * ratio - y;
    scale *= ratio;
    image.width = Math.floor(${width} * scale);
    view.scrollTo(left, top);
}
view.onpointerdown = e => view.setPointerCapture(e.pointerId);
view.onpointermove = e => {
    if (view.hasPointerCapture(e.pointerId)) view.scrollBy(-e.movementX, -e.movementY);
};
view.scrollLeft = (view.scrollWidth - view.clientWidth) / 2;
</script>`;

    const path = "/" + randomUUID();
    const server = createServer((req, res) => {
        if (req.method !== "GET" || req.url !== path) return res.writeHead(404).end();
        res.writeHead(200, { "Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-store" });
        res.end(html);
        server.close();
    });
    await once(server.listen(0, "127.0.0.1"), "listening");
    const timeout = setTimeout(() => server.close(), 30000).unref();
    server.on("close", () => clearTimeout(timeout));
    return "http://127.0.0.1:" + server.address().port + path;
}
