/**
 * True when `name` is a key the record has itself. `name in record` and
 * `record[name]` also answer for what every object has (`constructor`,
 * `toString`, `__proto__`), which a name that comes from outside can be.
 */
export function ownKey(record: object, name: string): boolean {
  return Object.prototype.hasOwnProperty.call(record, name)
}
