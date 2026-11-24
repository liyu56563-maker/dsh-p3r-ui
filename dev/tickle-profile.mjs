/* dev/tickle-profile.mjs — trigger a DSH profile recomposition.
 *
 * Why: HMR (dsh-hmr README) replaces a linked package's plugins only "at the
 * next profile recomposition". A tiny change to the profile's cordis.patch.yml
 * is the cheapest recomposition that touches no plugin state: the profile watch
 * fires, reconciliation re-reads dsh-p3r-ui's changed files, and the browser
 * receives the new client module over the HMR transport.
 */
import fs from 'node:fs'

const patch = 'C:\\Users\\33480\\.dsh\\profiles\\desktop\\cordis.patch.yml'
const text = fs.readFileSync(patch, 'utf8')
const stamp = new Date().toISOString().replace(/[:.]/g, '-')

/* drop the marker line from a previous run, then append a fresh one */
const body = text
  .split('\n')
  .filter((line) => !line.startsWith('# @tickle '))
  .join('\n')
  .replace(/\n+$/, '')
fs.writeFileSync(patch, body + '\n# @tickle ' + stamp + '\n')
console.log('tickled profile at', stamp)
