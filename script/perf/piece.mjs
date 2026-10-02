// The piece every run plays, so that two runs can be compared: eight factory
// sounds in four strokes each, spread over the field's depth; a string
// instrument through three effects, played by the chord loop; two sounds with
// an effect of their own; EQ and compressor on five strips; the Tape vibe.
// Change it and the figures of earlier runs no longer compare.
export const PIECE = {
  sounds: [0, 2, 5, 8, 12, 16, 21, 27],
  strokesPerSound: 4,
  instrument: 'string-machine',
  instrumentEffects: ['chorus', 'tape-echo', 'shimmer'],
  soundEffects: ['spring-reverb', 'grain-delay'],
  stripTools: 3,
  vibe: { id: 'tape', amount: 0.7 },
}

/** Builds the piece and starts it. Answers with the sounds it painted. */
export async function playPiece(call, piece = PIECE) {
  const listed = (await call('list_sounds', {})).sounds
  const sounds = piece.sounds.map((index) => listed[index % listed.length])
  await call('set_instrument', { deviceId: piece.instrument })
  for (const deviceId of piece.instrumentEffects) await call('add_effect', { channel: 'instrument', deviceId })
  const strokes = []
  sounds.forEach((sound, index) => {
    for (let k = 0; k < piece.strokesPerSound; k += 1) {
      strokes.push({ soundId: sound.soundId, startSec: (index * 3 + k * 8) % 32, durationSec: 7, row: (index * 3 + k) % 21, rows: 2 })
    }
  })
  await call('add_strokes', { strokes })
  for (const [index, deviceId] of piece.soundEffects.entries()) {
    await call('add_effect', { channel: 'sound', soundId: sounds[index].soundId, deviceId })
  }
  await call('set_strip_tools', { channel: 'instrument', eq: true, comp: true })
  for (const sound of sounds.slice(0, piece.stripTools)) {
    await call('set_strip_tools', { channel: 'sound', soundId: sound.soundId, eq: true, comp: true })
  }
  await call('set_strip_tools', { channel: 'master', eq: true, comp: true, limit: true })
  await call('set_vibe', piece.vibe)
  await call('set_chords', { playing: true })
  await call('set_transport', { state: 'playing', from: 'start' })
  return sounds
}

/** Stops the piece: the page at rest with everything still loaded. */
export async function restPiece(call) {
  await call('set_chords', { playing: false })
  await call('set_transport', { state: 'stopped' })
}
