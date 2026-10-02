const word = (text: string): number[] => [...text].map((letter) => letter.charCodeAt(0))
const long = (value: number): number[] => [(value >>> 24) & 0xff, (value >> 16) & 0xff, (value >> 8) & 0xff, value & 0xff]

/** The smallest AIFF worth the name: one channel, two frames of 16 bits at 44.1 kHz, 0.5 then -0.5, high byte first. */
export function tinyAiff(): ArrayBuffer {
  // The rate is an 80-bit float, as AIFF has it.
  const comm = [0, 1, ...long(2), 0, 16, 0x40, 0x0e, 0xac, 0x44, 0, 0, 0, 0, 0, 0]
  const ssnd = [...long(0), ...long(0), 0x40, 0x00, 0xc0, 0x00]
  const body = [...word('AIFF'), ...word('COMM'), ...long(comm.length), ...comm, ...word('SSND'), ...long(ssnd.length), ...ssnd]
  return new Uint8Array([...word('FORM'), ...long(body.length), ...body]).buffer
}
