/* dev/seagen.mjs — regenerate the sea tile exactly as client.js builds it and
 * write both the raw SVG and the CSS data URI, so it can be eyeballed/verified
 * without a browser.
 */
import fs from 'node:fs'

const waveX = (width, step, fn) => {
  const points = []
  for (let x = 0; x < width; x += step) points.push([x, Math.round(fn(x / width) * 100) / 100])
  points.push([width, Math.round(fn(1) * 100) / 100])
  return points
}
const pathFrom = (width, height, step, fn) =>
  'M' +
  waveX(width, step, fn)
    .map(([x, y]) => x + ',' + y)
    .join('L') +
  `L${width},${height}L0,${height}Z`
const ribbonFrom = (width, step, top, bottom) =>
  'M' +
  waveX(width, step, top)
    .map(([x, y]) => x + ',' + y)
    .join('L') +
  'L' +
  waveX(width, step, bottom)
    .reverse()
    .map(([x, y]) => x + ',' + y)
    .join('L') +
  'Z'

const SEA_W = 900
const SEA_H = 190
const seaEdge = (t) => 58 + 26 * Math.sin(t * Math.PI * 2) + 11 * Math.sin(t * Math.PI * 4 + 1.05) + 5 * Math.sin(t * Math.PI * 6 + 2.1)
const crestTop = (t) => 50 + 18 * Math.sin(t * Math.PI * 2 - 0.62) + 8 * Math.sin(t * Math.PI * 4 + 0.4)
const crestBottom = (t) => crestTop(t) + 2.8 + 1.6 * Math.sin(t * Math.PI * 8 + 1.2)

const svg = [
  `<svg xmlns="http://www.w3.org/2000/svg" width="${SEA_W}" height="${SEA_H}" viewBox="0 0 ${SEA_W} ${SEA_H}" preserveAspectRatio="none">`,
  '<defs><linearGradient id="sea" x1="0" y1="0" x2="0" y2="1">',
  '<stop offset="0" stop-color="#66b8e6"/>',
  '<stop offset=".18" stop-color="#4b9ed0"/>',
  '<stop offset=".56" stop-color="#3c7fd0"/>',
  '<stop offset=".82" stop-color="#2f6bd2"/>',
  '<stop offset="1" stop-color="#2a55d5"/>',
  '</linearGradient></defs>',
  `<path d="${pathFrom(SEA_W, SEA_H, 6, seaEdge)}" fill="url(#sea)"/>`,
  `<path d="${ribbonFrom(SEA_W, 6, crestTop, crestBottom)}" fill="#c8f2ff" opacity=".55"/>`,
  `<path d="${ribbonFrom(SEA_W, 6, (t) => crestTop(t) + 26, (t) => crestTop(t) + 27.6)}" fill="#d8f6ff" opacity=".22"/>`,
  `<path d="${ribbonFrom(SEA_W, 6, (t) => crestTop(t) + 58, (t) => crestTop(t) + 59.4)}" fill="#d8f6ff" opacity=".14"/>`,
  '</svg>',
].join('')

fs.writeFileSync('dev/sea.svg', svg)
const uri = `url("data:image/svg+xml,${encodeURIComponent(svg)}")`
fs.writeFileSync('dev/sea.uri.txt', uri)
console.log('svg bytes', svg.length, '| uri bytes', uri.length)
console.log('head:', uri.slice(0, 120))
