import { readFileSync, writeFileSync, renameSync } from 'node:fs';
import { render } from 'pele';
import { Resvg } from '@resvg/resvg-js';

try {
    const [output, themeJson, width = '1600'] = process.argv.slice(2);
    const theme = JSON.parse(themeJson);
    const { svg } = render(readFileSync(0, 'utf8'), {
        responsive: false,
        fontFamily: 'Arial',
    });
    // SVG rasterizers do not consistently support CSS custom properties.
    const variables = { ...theme };
    for (const [, name, value] of svg.matchAll(/(--[\w-]+)\s*:\s*([^;"}]+)/g)) {
        variables[name] ??= value;
    }
    let resolved = svg;
    for (let pass = 0; pass < 10 && resolved.includes('var('); pass++) {
        resolved = resolved.replace(/var\((--[\w-]+)(?:,\s*([^()]+))?\)/g,
            (_, name, fallback) => variables[name] ?? fallback ?? 'initial');
    }
    const png = new Resvg(resolved, {
        fitTo: { mode: 'width', value: Number(width) },
        background: theme['--pele-bg'],
        font: { loadSystemFonts: true, defaultFontFamily: 'Arial' },
    }).render().asPng();
    writeFileSync(`${output}.tmp`, png);
    renameSync(`${output}.tmp`, output);
} catch (error) {
    console.error(error.message);
    process.exitCode = 1;
}
