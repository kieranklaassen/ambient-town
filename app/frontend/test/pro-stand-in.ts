// What a browser has and jsdom lacks, for the elements of Pro UI: the least
// with which they load, are drawn and answer a hand in a component test. A
// test in Node, which has no document, gets nothing of it.
//
// Nothing here lays anything out. How an element looks and where its parts
// stand is seen in a browser alone.

if (typeof document !== 'undefined') {
  const page = window as unknown as Record<string, unknown>
  const everywhere = globalThis as unknown as Record<string, unknown>

  // The watcher of a size: it is asked for, and with nothing laid out it never tells.
  page.ResizeObserver ??= class {
    observe() {}
    unobserve() {}
    disconnect() {}
  }
  everywhere.ResizeObserver ??= page.ResizeObserver

  // A sheet made in script, which each element's looks are.
  if (!('replaceSync' in CSSStyleSheet.prototype)) {
    page.CSSStyleSheet = everywhere.CSSStyleSheet = class {
      cssRules = []
      replaceSync() {}
      insertRule() {
        return 0
      }
    }
  }
  for (const kind of [Document.prototype, ShadowRoot.prototype]) {
    if ('adoptedStyleSheets' in kind) continue
    const kept = new WeakMap<object, unknown>()
    Object.defineProperty(kind, 'adoptedStyleSheets', {
      configurable: true,
      get() {
        return kept.get(this) ?? []
      },
      set(sheets) {
        kept.set(this, sheets)
      },
    })
  }

  // What an element says of itself to a form and to a screen reader.
  const internals = (window as unknown as { ElementInternals?: { prototype: Record<string, unknown> } }).ElementInternals?.prototype
  if (internals) {
    internals.setFormValue ??= () => {}
    internals.setValidity ??= () => {}
    if (!('states' in internals)) {
      const kept = new WeakMap<object, Set<string>>()
      Object.defineProperty(internals, 'states', {
        configurable: true,
        get() {
          if (!kept.has(this)) kept.set(this, new Set())
          return kept.get(this)
        },
      })
    }
  }
}

export {}
