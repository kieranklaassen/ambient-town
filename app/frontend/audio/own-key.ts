/**
 * True when `name` is a key the record has itself. `name in record` and
 * `record[name]` also answer for what every object has (`constructor`,
 * `toString`, `__proto__`), which a name that comes from outside can be.
 */
export function ownKey(record: object, name: string): boolean {
  return Object.prototype.hasOwnProperty.call(record, name)
}

/**
 * True when `name` is one every object answers to (`constructor`, `toString`,
 * `__proto__`): kept as a key, it would be read back from a record that was
 * never given it.
 */
export function inheritedKey(name: string): boolean {
  return name in Object.prototype
}
