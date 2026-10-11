import { useForm, usePage } from '@inertiajs/react'
import { type FormEvent, type ReactNode, type RefObject, createContext, useContext, useEffect, useId, useRef, useState } from 'react'

import { DOOR, doorSaid } from '@/lib/every-door'
import { PLACE } from '@/lib/place'

import {
  EARLY,
  FIGURES,
  HERO,
  IDEA,
  INVITE,
  MAKER,
  MARKS,
  MARKS_IN_USE,
  NEXT,
  SECTIONS,
  SMALL_PRINT,
  THEMES,
  WITH_DOOR,
  type Feature,
  type Highlight,
  type Mark,
  type NameList,
  type Scheme,
  type Section,
} from './copy'
import { Hear } from './hear'
import { How } from './how'
import { Icon } from './icons'
import { Loop } from './loop'
import { WIDE, picture, type Picture } from './pictures'
import { Player } from './player'
import { Town } from './town'

/** Where the early access code is sent, and where on this page it is given. */
const CODE_PATH = '/early-access'
const CODE_HERE = '#code'
/** Said with a code or an address given here, so what the server says of it comes back here and not to the page that asks for a code alone. */
const FROM = 'welcome'
/** Where a person with an account signs in. It asks for no code. */
const SIGN_IN_PATH = '/session/new'
const INVITES_PATH = '/invites'
/** The Every door's place at the head of the page: a sentence from the server leads back to it (EveryDoor::PLACE). */
const DOOR_PLACE = 'door'

/** Whether the Every door is on, for the parts of the page that say something else when it is. */
const Door = createContext(false)

/**
 * Whether one of the forms that let a browser in is on its way to the server, and how a form
 * says that it is. A second form sent meanwhile makes the browser drop the first one's
 * answer, while the server still acts on it: an address would get its Every account and the
 * visitor no way in. So the button of each waits on all of them.
 */
const Sending = createContext<[boolean, (sending: boolean) => void]>([false, () => {}])

function useSending() {
  const [sending, setSending] = useContext(Sending)
  return { sending, whileSent: { onStart: () => setSending(true), onFinish: () => setSending(false) } }
}

interface WelcomeProps {
  /** This browser has already been let in: the door is offered open, not a place to give a code. */
  inside: boolean
  /**
   * The Every door is on (Every.door? on the server): a stranger comes in with an email
   * address or with an Every account, where the page otherwise takes addresses for invites.
   */
  door?: boolean
  /** The piece on the field of the first picture, drawn by the server for this visit: any whole number. */
  piece?: number
}

/**
 * The landing page: what the instrument is, a piece of it to hear, every part of it in a few
 * lines with the rest folded under them, and where to ask to be let in, or to come in
 * where the Every door is on.
 * It is rendered on the server (ssr/ssr.tsx) and taken over in the browser (entrypoints/
 * welcome.tsx), and it works before that script arrives: the forms post as plain forms.
 */
export default function Welcome(props: WelcomeProps) {
  const sending = useState(false)

  return (
    <Sending.Provider value={sending}>
      <Page {...props} />
    </Sending.Provider>
  )
}

function Page({ inside, door = false, piece = 0 }: WelcomeProps) {
  const [scheme, setScheme] = useState<Scheme>('graphite')
  // With the door on nobody plays by invitation, so the paragraphs that say so give way.
  const early = [...EARLY.paragraphs, ...(door ? WITH_DOOR.early : EARLY.byInvite)]

  // The theme is the document's, as it is in the instrument, so the ground behind the page
  // changes with it. The server sends graphite.
  useEffect(() => {
    document.documentElement.dataset.lmTheme = scheme
  }, [scheme])

  return (
    <Door.Provider value={door}>
      <Bar inside={inside} />
      <main>
        <div className="wrap">
          <section className="hero">
            <div>
              <p className="label eyebrow">{HERO.eyebrow}</p>
              <h1>{HERO.title}</h1>
              <p className="said">
                <q>{HERO.said}</q>
                <span className="by">
                  {MAKER.name}, {MAKER.roles} <Every />
                </span>
              </p>
              <p className="lead">{HERO.lead}</p>
              {door ? (
                <DoorForm inside={inside} place={DOOR_PLACE}>
                  <CodeForm />
                </DoorForm>
              ) : (
                <InviteForm inside={inside}>{!inside && <CodeForm />}</InviteForm>
              )}
            </div>
            <div>
              <Loop />
              <ul className="legend">
                {HERO.legend.map((line) => (
                  <li key={line}>{line}</li>
                ))}
              </ul>
            </div>
          </section>

          <Player first={piece} scheme={scheme}>
            <ThemePicker scheme={scheme} onPick={setScheme} />
          </Player>

          <dl className="figures">
            {FIGURES.map(({ figure, of }) => (
              <div key={of}>
                <dt>{of}</dt>
                <dd>{figure}</dd>
              </div>
            ))}
          </dl>

          <section className="idea">
            <h2 className="label">{IDEA.title}</h2>
            <div>
              {IDEA.paragraphs.map((paragraph) => (
                <p key={paragraph}>{paragraph}</p>
              ))}
            </div>
          </section>

          <How />

          {SECTIONS.map((section, at) => (
            <Part key={section.id} section={section} number={at + 1} scheme={scheme} />
          ))}

          <section className="early" id="early">
            <div className="early-say">
              <h2>{EARLY.title}</h2>
              {early.map((paragraph) => (
                <p key={paragraph}>{paragraph}</p>
              ))}
            </div>
            <div className="early-marks">
              <h3 className="label">The marks</h3>
              <dl>
                {MARKS_IN_USE.map((mark) => (
                  <div key={mark}>
                    <dt>
                      <span className={`mark mark-${mark}`}>{MARKS[mark].label}</span>
                    </dt>
                    <dd>{meaning(mark, door)}</dd>
                  </div>
                ))}
              </dl>
            </div>
            <div className="early-next">
              <h3 className="label">{NEXT.title}</h3>
              <ul>
                {NEXT.items.map((item) => (
                  <li key={item}>{item}</li>
                ))}
              </ul>
            </div>
          </section>

          <section className="ask">
            <h2>{door ? WITH_DOOR.closing : `${INVITE.button}.`}</h2>
            {door ? <DoorForm inside={inside} /> : <InviteForm inside={inside} />}
          </section>
        </div>
      </main>
      <footer className="wrap">
        <div className="foot">
          <p className="made">
            {MAKER.foot} {MAKER.name}, {MAKER.roles} <Every />
          </p>
          <p>
            <a href={inside ? '/' : CODE_HERE}>{inside ? INVITE.open : 'Enter your code'}</a>
          </p>
          <p className="small-print">{SMALL_PRINT}</p>
        </div>
      </footer>
    </Door.Provider>
  )
}

/** What a mark means. With the Every door on, "an account" is said to be the site's own. */
function meaning(mark: Mark, door: boolean): string {
  return door && mark === 'account' ? WITH_DOOR.accountMark : MARKS[mark].means
}

function Bar({ inside }: { inside: boolean }) {
  return (
    <header className="bar">
      <div className="wrap bar-in">
        <a className="name" href="#top" aria-label="Ambient Town, to the top of the page">
          {/* The app's own mark: a lower-case a whose bowl is a loop and whose stem is the playhead. */}
          <svg viewBox="0 0 24 24" width="20" height="20" aria-hidden="true">
            <circle cx="10.5" cy="12" r="6.5" fill="none" stroke="currentColor" strokeWidth="2.2" />
            <rect x="17" y="4.5" width="2.2" height="15" fill="var(--lm-accent)" />
          </svg>
          Ambient Town
        </a>
        <nav aria-label="On this page">
          {SECTIONS.map((section) => (
            <a key={section.id} href={`#${section.id}`}>
              {section.nav}
            </a>
          ))}
        </nav>
        {/* The public place for published pieces. A plain link: its pages have an entry of their own. */}
        <a className="cell cell-small" href={PLACE.path}>
          {PLACE.label}
        </a>
        <a className="cell cell-small" href={inside ? '/' : CODE_HERE}>
          {inside ? INVITE.open : 'Enter code'}
        </a>
      </div>
    </header>
  )
}

/**
 * Where an address is left for an invite. With the page's script it is sent without leaving
 * the page; without it the same form posts and the server sends the page back. Either way
 * what the server says, thanks or what was wrong, comes back on the page itself.
 */
function InviteForm({ inside, children }: { inside: boolean; children?: ReactNode }) {
  const page = usePage()
  const field = useId()
  const input = useRef<HTMLInputElement>(null)
  const form = useForm({ email_address: '' })
  const thanks = page.flash?.notice
  const wrong = [page.props.errors?.email_address ?? []].flat().join(' ')

  useTypedBefore(input, (typed) => form.setData('email_address', typed))

  function submit(event: FormEvent) {
    event.preventDefault()
    form.post(INVITES_PATH, { preserveScroll: true, onSuccess: () => form.reset() })
  }

  return (
    <div className="invite">
      {thanks ? (
        <p className="invite-said" role="status">
          {thanks}
        </p>
      ) : (
        <form method="post" action={INVITES_PATH} onSubmit={submit}>
          <label className="unseen" htmlFor={field}>
            {INVITE.label}
          </label>
          <div className="invite-row">
            <input
              ref={input}
              id={field}
              type="email"
              name="email_address"
              required
              maxLength={254}
              autoComplete="email"
              placeholder={INVITE.placeholder}
              value={form.data.email_address}
              onChange={(event) => form.setData('email_address', event.target.value)}
              aria-invalid={wrong ? true : undefined}
              aria-describedby={wrong ? `${field}-wrong` : undefined}
            />
            <button className="cell cell-on" type="submit" disabled={form.processing}>
              {form.processing ? INVITE.sending : INVITE.button}
            </button>
          </div>
          {wrong && (
            <p className="invite-wrong" id={`${field}-wrong`} role="alert">
              {wrong}
            </p>
          )}
        </form>
      )}
      <p className="invite-note">
        {INVITE.note}{' '}
        {inside ? (
          <a href="/">{INVITE.open}</a>
        ) : (
          <>
            {!children && (
              <>
                {INVITE.code} <a href={CODE_HERE}>{INVITE.enter}</a>.{' '}
              </>
            )}
            {INVITE.account} <a href={SIGN_IN_PATH}>{INVITE.signIn}</a>.
          </>
        )}
      </p>
      {children}
    </div>
  )
}

/**
 * The Every door, where the server says it is on: it stands where the invite form stands.
 * An address typed here gets a free Every account and the browser is let in, which the
 * note says before the press. It is sent as the invite form's is, with the page's script or
 * without. Someone with an Every account presses the button under it instead: that is a
 * plain form in either case, since the press leads to Every and back. What the server says
 * comes back on the page: by the field under `email_address`, by the button under `every`.
 * The place at the head of the page has a name, so a full page load leads back to it, and
 * holds the code's field. One already let in is shown the open door and no form.
 */
function DoorForm({ inside, place, children }: { inside: boolean; place?: string; children?: ReactNode }) {
  const page = usePage()
  const field = useId()
  const input = useRef<HTMLInputElement>(null)
  const form = useForm({ email_address: '', from: FROM })
  const { sending, whileSent } = useSending()
  const { wrong, refused } = doorSaid(page.props.errors)

  useTypedBefore(input, (typed) => form.setData('email_address', typed))

  function submit(event: FormEvent) {
    event.preventDefault()
    form.post(DOOR.arrivalsPath, { preserveScroll: true, ...whileSent })
  }

  if (inside) {
    return (
      <div className="invite" id={place}>
        <a className="cell cell-on" href="/">
          {INVITE.open}
        </a>
      </div>
    )
  }

  return (
    <div className="invite" id={place}>
      <form method="post" action={DOOR.arrivalsPath} onSubmit={submit}>
        <input type="hidden" name="from" value={FROM} />
        <label className="unseen" htmlFor={field}>
          {DOOR.label}
        </label>
        <div className="invite-row">
          <input
            ref={input}
            id={field}
            type="email"
            name="email_address"
            required
            maxLength={254}
            autoComplete="email"
            placeholder={DOOR.placeholder}
            value={form.data.email_address}
            onChange={(event) => form.setData('email_address', event.target.value)}
            aria-invalid={wrong ? true : undefined}
            // The note is read out with the field, so what the press does is heard before it.
            aria-describedby={wrong ? `${field}-note ${field}-wrong` : `${field}-note`}
          />
          <button className="cell cell-on" type="submit" disabled={sending}>
            {form.processing ? DOOR.sending : DOOR.button}
          </button>
        </div>
        {wrong && (
          <p className="invite-wrong" id={`${field}-wrong`} role="alert">
            {wrong}
          </p>
        )}
      </form>
      <p className="invite-note">
        <span id={`${field}-note`}>{DOOR.note}</span> {DOOR.read}{' '}
        <a href={DOOR.terms.href} target="_blank" rel="noopener">
          {DOOR.terms.label}
        </a>{' '}
        {DOOR.and}{' '}
        <a href={DOOR.privacy.href} target="_blank" rel="noopener">
          {DOOR.privacy.label}
        </a>
        .
      </p>
      <form className="door-member" method="post" action={DOOR.signInPath}>
        <input type="hidden" name="from" value={FROM} />
        <span>{DOOR.member}</span>
        <button className="cell" type="submit" disabled={sending}>
          {DOOR.signIn}
        </button>
        {refused && (
          <p className="invite-wrong" role="alert">
            {refused}
          </p>
        )}
      </form>
      {children}
      <p className="invite-note">
        {!children && (
          <>
            {INVITE.code} <a href={CODE_HERE}>{INVITE.enter}</a>.{' '}
          </>
        )}
        {DOOR.account} <a href={SIGN_IN_PATH}>{INVITE.signIn}</a>.
      </p>
    </div>
  )
}

/**
 * Where a code is given by someone who has one: it opens the instrument. It is sent as the
 * address above it is, with the page's script or without, and a code that is wrong comes
 * back to this field with what the server said.
 */
function CodeForm() {
  const page = usePage()
  const field = useId()
  const input = useRef<HTMLInputElement>(null)
  const form = useForm({ password: '', from: FROM })
  const { sending, whileSent } = useSending()
  const wrong = [page.props.errors?.password ?? []].flat().join(' ')

  useTypedBefore(input, (typed) => form.setData('password', typed))

  function submit(event: FormEvent) {
    event.preventDefault()
    form.post(CODE_PATH, { preserveScroll: true, ...whileSent })
  }

  return (
    <form className="code" id="code" method="post" action={CODE_PATH} onSubmit={submit}>
      <input type="hidden" name="from" value={FROM} />
      <div className="code-row">
        <label htmlFor={field}>{INVITE.code}</label>
        <input
          ref={input}
          id={field}
          type="password"
          name="password"
          required
          autoComplete="off"
          placeholder={INVITE.codePlaceholder}
          value={form.data.password}
          onChange={(event) => form.setData('password', event.target.value)}
          aria-invalid={wrong ? true : undefined}
          aria-describedby={wrong ? `${field}-wrong` : undefined}
        />
        <button className="cell" type="submit" disabled={sending}>
          {INVITE.open}
        </button>
      </div>
      {wrong && (
        <p className="invite-wrong" id={`${field}-wrong`} role="alert">
          {wrong}
        </p>
      )}
    </form>
  )
}

/**
 * A form is in the page as the server sent it, so its field can be typed into, or filled by
 * the browser, before the script takes the page over. What was typed is in the field and
 * not in the form's data: left there, the next drawing empties the field and nothing is
 * sent. So it is taken up once, as the script arrives.
 */
function useTypedBefore(input: RefObject<HTMLInputElement | null>, take: (typed: string) => void) {
  useEffect(() => {
    const typed = input.current?.value
    if (typed) take(typed)
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])
}

function ThemePicker({ scheme, onPick }: { scheme: Scheme; onPick: (scheme: Scheme) => void }) {
  return (
    <div className="themes" role="group" aria-label="Theme">
      {THEMES.map((theme) => (
        <button key={theme.scheme} type="button" aria-pressed={theme.scheme === scheme} onClick={() => onPick(theme.scheme)}>
          {/* The swatch is in its own theme, so it shows that theme's ground and accent. */}
          <i data-lm-theme={theme.scheme} />
          {theme.label}
        </button>
      ))}
    </div>
  )
}

/** Where Kieran works, linked: the one name on the page that is set as a name. */
function Every() {
  return (
    <a className="every" href={MAKER.link} target="_blank" rel="noopener">
      {MAKER.company}
    </a>
  )
}

function Shot({ picture }: { picture: Picture }) {
  return (
    <img
      src={picture.src}
      srcSet={picture.srcSet}
      sizes={picture.sizes}
      width={picture.width}
      height={picture.height}
      alt={picture.alt}
      loading="lazy"
      decoding="async"
    />
  )
}

/** A picture of a strip of the app, far wider than tall: on a narrow screen it keeps its height and is pushed sideways. */
function isStrip(picture: Picture): boolean {
  return picture.width > picture.height * 2.4
}

function Part({ section, number, scheme }: { section: Section; number: number; scheme: Scheme }) {
  // Each part takes one of the six brush colours, as each sound on the field does.
  const brush = ((number - 1) % 6) + 1
  const shown = (section.pictures ?? []).map(({ name, caption }) => ({ name, caption, picture: picture(name, scheme) }))
  const across = shown.filter(({ name }) => WIDE.includes(name))
  const beside = shown.filter(({ name }) => !WIDE.includes(name))
  const phones = beside.length > 0 && beside.every((shot) => shot.picture.height > shot.picture.width)
  const features = section.groups.reduce((sum, group) => sum + group.features.length, 0)

  return (
    <section className={`part brush-${brush}`} id={section.id}>
      {across.length > 0 && (
        <div className="part-across">
          {across.map((shot) => (
            <figure key={shot.name}>
              <div className="shot">
                <Shot picture={shot.picture} />
              </div>
              <figcaption>{shot.caption}</figcaption>
            </figure>
          ))}
        </div>
      )}
      <header className="part-head">
        <p className="no">{String(number).padStart(2, '0')}</p>
        <h2>{section.title}</h2>
        <p>{section.lead}</p>
      </header>
      <div className="part-body">
        {beside.length > 0 && (
          <div className={phones ? 'shots shots-phone' : 'shots'}>
            {beside.map((shot) => (
              <figure key={shot.name}>
                <div className={isStrip(shot.picture) ? 'shot shot-strip' : 'shot'}>
                  <Shot picture={shot.picture} />
                </div>
                <figcaption>{shot.caption}</figcaption>
              </figure>
            ))}
          </div>
        )}
        {section.id === 'gear' ? <Patch highlights={section.highlights} /> : <Tiles highlights={section.highlights} />}
        {section.id === 'effects' && <Hear />}
        {section.id === 'perform' && <Town />}
        <details className="all">
          <summary>
            <span>Everything in {section.nav}, in detail</span>
            <span className="all-count">{features}</span>
          </summary>
          {section.groups.map((group) => (
            <div className="group" key={group.title}>
              <h3 className="label">{group.title}</h3>
              <dl className="features">
                {group.features.map((feature) => (
                  <FeatureRow key={feature.name} feature={feature} />
                ))}
              </dl>
            </div>
          ))}
          {section.lists && (
            <div className="lists">
              {section.lists.map((list) => (
                <Names key={list.title} list={list} />
              ))}
            </div>
          )}
        </details>
      </div>
    </section>
  )
}

/** One of a part's few things said first: an icon, a name and a line. */
function Tile({ highlight }: { highlight: Highlight }) {
  const waits = highlight.marks?.some((mark) => mark === 'soon' || mark === 'next')
  return (
    <li className={waits ? 'tile tile-waits' : 'tile'}>
      <Icon name={highlight.icon} />
      <h3>
        {highlight.name}
        {highlight.marks?.map((mark) => (
          <MarkTag key={mark} mark={mark} />
        ))}
      </h3>
      <p>{highlight.text}</p>
    </li>
  )
}

function Tiles({ highlights }: { highlights: Highlight[] }) {
  return (
    <ul className={highlights.length % 3 === 0 ? 'tiles' : 'tiles tiles-pairs'}>
      {highlights.map((highlight) => (
        <Tile key={highlight.name} highlight={highlight} />
      ))}
    </ul>
  )
}

/**
 * The gear, drawn as it is plugged in: the instrument in the middle and a line from it to
 * each thing that connects, half on either side. A thing not on the site yet has a dashed line.
 */
function Patch({ highlights }: { highlights: Highlight[] }) {
  const half = Math.ceil(highlights.length / 2)
  return (
    <div className="patch">
      <ul className="tiles patch-side patch-left">
        {highlights.slice(0, half).map((highlight) => (
          <Tile key={highlight.name} highlight={highlight} />
        ))}
      </ul>
      <div className="patch-station" aria-hidden="true">
        <i className="brush-2" />
        <i className="brush-3" />
        <i className="brush-1" />
        <svg viewBox="0 0 24 24" width="40" height="40">
          <circle cx="10.5" cy="12" r="6.5" fill="none" stroke="currentColor" strokeWidth="2.2" />
          <rect x="17" y="4.5" width="2.2" height="15" fill="var(--lm-accent)" />
        </svg>
        <b>Ambient Town</b>
      </div>
      <ul className="tiles patch-side patch-right">
        {highlights.slice(half).map((highlight) => (
          <Tile key={highlight.name} highlight={highlight} />
        ))}
      </ul>
    </div>
  )
}

function FeatureRow({ feature }: { feature: Feature }) {
  return (
    <div className="feature">
      <dt>
        {feature.name}
        {feature.marks?.map((mark) => (
          <MarkTag key={mark} mark={mark} />
        ))}
        {feature.keys && <kbd>{feature.keys}</kbd>}
      </dt>
      <dd>{feature.text}</dd>
    </div>
  )
}

function MarkTag({ mark }: { mark: Mark }) {
  const door = useContext(Door)
  return (
    <a className={`mark mark-${mark}`} href="#early" title={meaning(mark, door)}>
      {MARKS[mark].label}
    </a>
  )
}

function Names({ list }: { list: NameList }) {
  return (
    <div className="names">
      <h3 className="label">{list.title}</h3>
      <ul>
        {list.names.map((name) => (
          <li key={name}>{name}</li>
        ))}
      </ul>
    </div>
  )
}
