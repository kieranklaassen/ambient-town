import { HOW } from './copy'
import { Icon } from './icons'
import { waveform } from './loop'

/**
 * How it works, drawn: four small scenes, one for each step. Like the loop at the head of
 * the page they are markup and a few animations, so they are in the first paint and take
 * the colours of whichever theme the page is in.
 */
export function How() {
  return (
    <section className="how" id="how">
      <h2 className="label">{HOW.title}</h2>
      <ol>
        {HOW.steps.map((step, at) => (
          <li key={step.name} className={`brush-${at + 1}`}>
            <div className="scene" aria-hidden="true">
              {SCENES[at]}
            </div>
            <p className="how-no">
              <Icon name={step.icon} size={22} />
              <span>{String(at + 1).padStart(2, '0')}</span>
            </p>
            <h3>{step.name}</h3>
            <p>{step.text}</p>
          </li>
        ))}
      </ol>
    </section>
  )
}

function Stroke({ brush, left, width, top, height, seed, grow = false }: { brush: number; left: number; width: number; top: number; height: number; seed: number; grow?: boolean }) {
  return (
    <div className={`stroke brush-${brush}${grow ? ' scene-grow' : ''}`} style={{ left: `${left}%`, width: `${width}%`, top: `${top}%`, height: `${height}%` }}>
      <svg viewBox="0 0 100 100" preserveAspectRatio="none">
        <path d={waveform(seed, 0.12)} />
      </svg>
    </div>
  )
}

const LISTED = ['Low drone', 'Warm pad', 'Rain on the window', 'Far bell', 'Felt piano']

const SCENES = [
  // Pick a sound: the list, with one row in the brush.
  <div className="scene-list" key="pick">
    {LISTED.map((name, at) => (
      <span key={name} className={at === 1 ? 'on' : undefined}>
        <i />
        {name}
      </span>
    ))}
  </div>,
  // Paint it: a stroke growing under the brush.
  <div className="scene-field" key="paint">
    <Stroke brush={6} left={6} width={40} top={62} height={20} seed={67} />
    <Stroke brush={2} left={18} width={64} top={22} height={26} seed={23} grow />
  </div>,
  // It comes round: a playhead over what was painted.
  <div className="scene-field" key="round">
    <Stroke brush={2} left={8} width={46} top={12} height={20} seed={23} />
    <Stroke brush={3} left={40} width={52} top={40} height={18} seed={37} />
    <Stroke brush={1} left={0} width={92} top={68} height={22} seed={67} />
    <div className="loop-head scene-head" />
  </div>,
  // Shape it: plates, each with a knob that turns and a display.
  <div className="scene-plates" key="shape">
    {[4, 5, 2].map((brush, at) => (
      <span key={brush} className={`brush-${brush}`}>
        <svg viewBox="0 0 40 16" preserveAspectRatio="none">
          <path d={['M0 14C10 14 12 3 20 3S30 10 40 10', 'M0 3L8 3L8 7L16 7L16 10L24 10L24 12L40 12', 'M0 8Q5 0 10 8T20 8T30 8T40 8'][at]} />
        </svg>
        <i />
        <i />
      </span>
    ))}
  </div>,
]
