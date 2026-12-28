// Generates icons/icon.png without any dependency: the picture is drawn as signed-distance
// shapes, supersampled for smooth edges, and written as a plain PNG (zlib + CRC32).
// Usage: node scripts/make-icon.js
const fs = require("fs");
const path = require("path");
const zlib = require("zlib");

const SIZE = 256;
const SUPERSAMPLING = 6;

// A rounded rectangle: negative inside. cx, cy = center; hw, hh = half sizes; r = corner radius.
function roundedRect(x, y, cx, cy, hw, hh, r) {
    const dx = Math.abs(x - cx) - (hw - r);
    const dy = Math.abs(y - cy) - (hh - r);
    return Math.hypot(Math.max(dx, 0), Math.max(dy, 0)) + Math.min(Math.max(dx, dy), 0) - r;
}

function hex(color) {
    return [parseInt(color.slice(1, 3), 16), parseInt(color.slice(3, 5), 16), parseInt(color.slice(5, 7), 16)];
}

const TOP = hex("#3B82C4");
const BOTTOM = hex("#1D4E89");
const GLYPH = hex("#FFFFFF");
const HALF = 112;
const RADIUS = 46;

// One sample point of the picture.
function shade(x, y) {
    if (roundedRect(x, y, SIZE / 2, SIZE / 2, HALF, HALF, RADIUS) > 0) {
        return [0, 0, 0, 0];
    }
    // The neck `:-` : two dots of the colon and the dash, vertically centered.
    const s = SIZE / 256;
    const glyph =
        roundedRect(x, y, 84 * s, 89 * s, 19 * s, 19 * s, 6 * s) <= 0 ||
        roundedRect(x, y, 84 * s, 167 * s, 19 * s, 19 * s, 6 * s) <= 0 ||
        roundedRect(x, y, 160 * s, 128 * s, 34 * s, 19 * s, 6 * s) <= 0;
    if (glyph) {
        return [GLYPH[0], GLYPH[1], GLYPH[2], 255];
    }
    const t = (y - (SIZE / 2 - HALF)) / (2 * HALF);
    return [
        Math.round(TOP[0] + (BOTTOM[0] - TOP[0]) * t),
        Math.round(TOP[1] + (BOTTOM[1] - TOP[1]) * t),
        Math.round(TOP[2] + (BOTTOM[2] - TOP[2]) * t),
        255,
    ];
}

function render() {
    const row = SIZE * 4 + 1;
    const raw = Buffer.alloc(row * SIZE);
    const n = SUPERSAMPLING * SUPERSAMPLING;
    for (let py = 0; py < SIZE; py++) {
        raw[py * row] = 0; // filter: none
        for (let px = 0; px < SIZE; px++) {
            let r = 0, g = 0, b = 0, a = 0;
            for (let sy = 0; sy < SUPERSAMPLING; sy++) {
                for (let sx = 0; sx < SUPERSAMPLING; sx++) {
                    const c = shade(px + (sx + 0.5) / SUPERSAMPLING, py + (sy + 0.5) / SUPERSAMPLING);
                    // Premultiply so that the color does not darken where the edge is partly transparent.
                    r += c[0] * c[3];
                    g += c[1] * c[3];
                    b += c[2] * c[3];
                    a += c[3];
                }
            }
            const o = py * row + 1 + px * 4;
            raw[o] = a ? Math.round(r / a) : 0;
            raw[o + 1] = a ? Math.round(g / a) : 0;
            raw[o + 2] = a ? Math.round(b / a) : 0;
            raw[o + 3] = Math.round(a / n);
        }
    }
    return raw;
}

const crcTable = (() => {
    const t = new Int32Array(256);
    for (let i = 0; i < 256; i++) {
        let c = i;
        for (let k = 0; k < 8; k++) {
            c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
        }
        t[i] = c;
    }
    return t;
})();

function crc32(buf) {
    let c = -1;
    for (const byte of buf) {
        c = crcTable[byte] ^ (c >>> 8);
    }
    return (c ^ -1) >>> 0;
}

function chunk(type, data) {
    const out = Buffer.alloc(12 + data.length);
    out.writeUInt32BE(data.length, 0);
    out.write(type, 4, "ascii");
    data.copy(out, 8);
    out.writeUInt32BE(crc32(out.subarray(4, 8 + data.length)), 8 + data.length);
    return out;
}

function png(raw) {
    const header = Buffer.alloc(13);
    header.writeUInt32BE(SIZE, 0);
    header.writeUInt32BE(SIZE, 4);
    header[8] = 8; // bit depth
    header[9] = 6; // color type: RGBA
    return Buffer.concat([
        Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
        chunk("IHDR", header),
        chunk("IDAT", zlib.deflateSync(raw, { level: 9 })),
        chunk("IEND", Buffer.alloc(0)),
    ]);
}

const out = path.join(__dirname, "..", "icons", "icon.png");
fs.mkdirSync(path.dirname(out), { recursive: true });
const file = png(render());
fs.writeFileSync(out, file);
console.log(`wrote ${out} (${file.length} bytes)`);
