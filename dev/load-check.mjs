/**
 * Load-time check for lib/client.js without a browser.
 *
 * The client plugin is a plain ES module that talks to `window.__ModuleLoader__`,
 * so we can stub just enough of the DOM/React surface, run the module body, and
 * call the factory. Any load-time crash (bad template literal, missing binding,
 * etc.) shows up here in under a second — far faster than tickling the profile
 * and reloading the page.
 *
 * Usage (Electron-as-node on Windows):
 *   $env:ELECTRON_RUN_AS_NODE=1
 *   & "...\DeepSeek Harness.exe" dev\load-check.mjs
 *
 * Success prints: LOAD OK: inject,apply
 */

import fs from 'node:fs'

const source = fs.readFileSync(new URL('../lib/client.js', import.meta.url), 'utf8')
const noop = () => {}

const fakeElement = () => ({
  style: { setProperty: noop, removeProperty: noop },
  dataset: {},
  classList: { add: noop, remove: noop, toggle: noop, contains: () => false },
  appendChild: noop,
  removeChild: noop,
  remove: noop,
  setAttribute: noop,
  getAttribute: () => null,
  addEventListener: noop,
  removeEventListener: noop,
  querySelector: () => null,
  querySelectorAll: () => [],
  children: [],
  childNodes: [],
  textContent: '',
  innerText: '',
  outerHTML: '',
})

globalThis.window = {
  __ModuleLoader__: { load: (module) => { globalThis.__p3rModule = module } },
  addEventListener: noop,
  removeEventListener: noop,
  setInterval: () => 0,
  setTimeout: () => 0,
  clearInterval: noop,
  clearTimeout: noop,
  requestAnimationFrame: noop,
  matchMedia: () => ({ matches: false, addEventListener: noop }),
}

globalThis.document = {
  createElement: fakeElement,
  createElementNS: fakeElement,
  head: fakeElement(),
  body: fakeElement(),
  documentElement: fakeElement(),
  addEventListener: noop,
  removeEventListener: noop,
  querySelector: () => null,
  querySelectorAll: () => [],
  createTreeWalker: () => ({ nextNode: () => null }),
  createTextNode: () => ({}),
}

globalThis.MutationObserver = class { observe() {} disconnect() {} }
globalThis.NodeFilter = { SHOW_TEXT: 4 }
globalThis.localStorage = { getItem: () => null, setItem: noop, removeItem: noop }
globalThis.getComputedStyle = () => ({ getPropertyValue: () => '' })

const React = {
  createElement: (type, props, ...kids) => ({ type, props, kids }),
  Fragment: 'Fragment',
  useState: (value) => [typeof value === 'function' ? value() : value, noop],
  useEffect: noop,
  useMemo: (factory) => factory(),
  useCallback: (fn) => fn,
  useRef: (value) => ({ current: value }),
  memo: (component) => component,
  useSyncExternalStore: (read) => read(),
  useLayoutEffect: noop,
}

const requireStub = (id) => {
  if (id === 'react') return React
  return new Proxy({}, { get: () => () => ({}) })
}

new Function('window', 'document', 'require', 'React', source)(
  globalThis.window,
  globalThis.document,
  requireStub,
  React,
)

const mod = globalThis.__p3rModule
if (!mod || typeof mod.factory !== 'function') {
  console.error('FAIL: window.__ModuleLoader__.load was not called')
  process.exit(1)
}

const exported = mod.factory(requireStub)
console.log('LOAD OK: ' + Object.keys(exported || {}).join(','))
