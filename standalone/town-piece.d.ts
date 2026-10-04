// The demo's piece, in base64, as vite.standalone.config.ts hands it to the demo's script.
declare module 'virtual:town-piece' {
  const base64: string
  export default base64
}
