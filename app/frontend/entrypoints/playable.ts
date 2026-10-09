// What plays a playable piece on its page of the public place (pages/public-pieces/stage.tsx):
// the set player's own way from a piece's file to sound (player/stage.ts), as a script of its
// own. The page asks for it by its address only once a visitor is on a playable piece's page,
// so the list, an audio piece's page and the process that renders them on the server carry
// none of the engine.
export { beginStage, openStage } from '../player/stage'
