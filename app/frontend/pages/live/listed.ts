/** Names as a sentence lists them: "Rain", "Rain and Wind", "Rain, Wind and Bells". */
export function listed(names: readonly string[]): string {
  if (names.length <= 1) return names[0] ?? ''
  return `${names.slice(0, -1).join(', ')} and ${names[names.length - 1]}`
}
