import { leaveMenuPartsOpen } from '@/pages/live/context-menu'

/** Leaves the parts of a stroke's menu as a person does who has opened each of them once. */
export const openEveryStrokeMenuPart = () => leaveMenuPartsOpen(['chords', 'way', 'randomize', 'passes'])
