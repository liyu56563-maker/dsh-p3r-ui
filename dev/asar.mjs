/* dev/asar.mjs — minimal read-only ASAR reader for poking at the DSH app bundle.
 *
 *   node dev/asar.mjs list   [filter]           # paths + sizes
 *   node dev/asar.mjs grep   "text"             # search text in .js/.css/.json
 *   node dev/asar.mjs cat    <path> [bytes]     # dump a file (head)
 */
import fs from 'node:fs'

/* running under Electron's node (ELECTRON_RUN_AS_NODE): its fs hooks would
   reinterpret "*.asar" as an archive-internal path, so turn that off */
process.noAsar = true

const ASAR = 'C:\\Users\\33480\\AppData\\Local\\Programs\\DeepSeek Harness\\resources\\app.asar'
const fd = fs.openSync(ASAR, 'r')

function readAt(offset, length) {
  const buf = Buffer.alloc(length)
  fs.readSync(fd, buf, 0, length, offset)
  return buf
}

/* header: 8-byte pickle size prefix, then a pickle whose payload is the JSON */
const sizeBuf = readAt(0, 8)
const headerSize = sizeBuf.readUInt32LE(4)
const headerBuf = readAt(8, headerSize)
const text = headerBuf.toString('utf8')
const start = text.indexOf('{')
/* the pickle payload is [uint32 len][utf8 json]; find balanced end */
let depth = 0
let end = -1
let inStr = false
let esc = false
for (let i = start; i < text.length; i += 1) {
  const c = text[i]
  if (inStr) {
    if (esc) esc = false
    else if (c === '\\') esc = true
    else if (c === '"') inStr = false
    continue
  }
  if (c === '"') inStr = true
  else if (c === '{') depth += 1
  else if (c === '}') {
    depth -= 1
    if (depth === 0) {
      end = i + 1
      break
    }
  }
}
const header = JSON.parse(text.slice(start, end))
const baseOffset = 8 + headerSize

const files = []
;(function walk(node, prefix) {
  for (const [name, value] of Object.entries(node.files || {})) {
    const path = prefix ? prefix + '/' + name : name
    if (value.files) walk(value, path)
    else if (value.size !== undefined) {
      files.push({ path, offset: Number(value.offset), size: value.size })
    }
  }
})(header, '')

function readFile(entry) {
  return readAt(baseOffset + entry.offset, entry.size)
}

const mode = process.argv[2] || 'list'
if (mode === 'list') {
  const filter = process.argv[3]
  for (const f of files) {
    if (filter && !f.path.includes(filter)) continue
    console.log(String(f.size).padStart(10), f.path)
  }
} else if (mode === 'grep') {
  const needle = process.argv[3]
  const exts = ['.js', '.css', '.json', '.html']
  let hits = 0
  for (const f of files) {
    if (!exts.some((e) => f.path.endsWith(e))) continue
    if (f.size > 12 * 1024 * 1024) continue
    let body
    try {
      body = readFile(f).toString('utf8')
    } catch {
      continue
    }
    let at = body.indexOf(needle)
    if (at < 0) continue
    hits += 1
    while (at >= 0 && hits < 400) {
      const ctx = body.slice(Math.max(0, at - 160), at + 200).replace(/\s+/g, ' ')
      console.log(`\n### ${f.path} @${at} (${f.size} bytes)\n${ctx}`)
      at = body.indexOf(needle, at + needle.length)
    }
  }
  if (!hits) console.log('no hits')
} else if (mode === 'dump') {
  /* dump <pathInAsar> <outFile> */
  const entry = files.find((f) => f.path === process.argv[3])
  if (!entry) throw new Error('not found: ' + process.argv[3])
  fs.writeFileSync(process.argv[4], readFile(entry))
  console.log('wrote', process.argv[4], entry.size, 'bytes')
} else if (mode === 'cat') {
  const entry = files.find((f) => f.path === process.argv[3])
  if (!entry) throw new Error('not found: ' + process.argv[3])
  const n = Number(process.argv[4] || 4000)
  process.stdout.write(readFile(entry).subarray(0, n).toString('utf8'))
}
