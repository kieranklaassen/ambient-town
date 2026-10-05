import { useForm, usePage } from '@inertiajs/react'
import { type FormEvent, useEffect, useId, useState } from 'react'

import {
  EARLY,
  FIGURES,
  HERO,
  IDEA,
  INVITE,
  MARKS,
  MARK_ORDER,
  NEXT,
  SECTIONS,
  SMALL_PRINT,
  THEMES,
  type Feature,
  type Mark,
  type NameList,
  type Scheme,
  type Section,
} from './copy'
import { Loop } from './loop'
import { FIELD, PICTURES, type Picture } from './pictures'

/** Where the early access code is given. It is another page with its own entry, so a plain link. */
const CODE_PATH = '/early-access/new'
/** Where a person with an account signs in. It asks for no code. */
const SIGN_IN_PATH = '/session/new'
const INVITES_PATH = '/invites'

interface WelcomeProps {
  /** This browser has already been let in: the door is offered open, not a place to give a code. */
  inside: boolean
}

/**
 * The landing page: what the instrument is, every part of it, and where to ask to be let in.
 * It is rendered on the server (ssr/ssr.tsx) and taken over in the browser (entrypoints/
 * welcome.tsx), and it works before that script arrives: the form posts as a plain form.
 */
export default function Welcome({ inside }: WelcomeProps) {
  const [scheme, setScheme] = useState<Scheme>('graphite')

  // The theme is the document's, as it is in the instrument, so the ground behind the page
  // changes with it. The server sends graphite.
  useEffect(() => {
    document.documentElement.dataset.lmTheme = scheme
  }, [scheme])

  return (
    <>
      <Bar inside={inside} />
      <main>
        <div className="wrap">
          <section className="hero">
            <div>
              <p className="label eyebrow">{HERO.eyebrow}</p>
              <h1>{HERO.title}</h1>
              <p className="lead">{HERO.lead}</p>
              <InviteForm inside={inside} />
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

          <figure>
            <div className="shot">
              <Shot picture={FIELD[scheme]} eager />
            </div>
            <div className="shot-foot">
              <figcaption>The instrument, with a piece on the field and the mixer under it. It comes in nine themes.</figcaption>
              <ThemePicker scheme={scheme} onPick={setScheme} />
            </div>
          </figure>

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

          {SECTIONS.map((section, at) => (
            <Part key={section.id} section={section} number={at + 1} />
          ))}

          <section className="early" id="early">
            <div className="early-say">
              <h2>{EARLY.title}</h2>
              {EARLY.paragraphs.map((paragraph) => (
                <p key={paragraph}>{paragraph}</p>
              ))}
            </div>
            <div className="early-marks">
              <h3 className="label">The marks</h3>
              <dl>
                {MARK_ORDER.map((mark) => (
                  <div key={mark}>
                    <dt>
                      <span className={`mark mark-${mark}`}>{MARKS[mark].label}</span>
                    </dt>
                    <dd>{MARKS[mark].means}</dd>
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
            <h2>{INVITE.button}.</h2>
            <InviteForm inside={inside} />
          </section>
        </div>
      </main>
      <footer className="wrap">
        <div className="foot">
          <p>{SMALL_PRINT}</p>
          <p>
            <a href={inside ? '/' : CODE_PATH}>{inside ? INVITE.open : 'Enter your code'}</a>
          </p>
        </div>
      </footer>
    </>
  )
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
        <a className="cell cell-small" href={inside ? '/' : CODE_PATH}>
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
function InviteForm({ inside }: { inside: boolean }) {
  const page = usePage()
  const field = useId()
  const form = useForm({ email_address: '' })
  const thanks = page.flash?.notice
  const wrong = [page.props.errors?.email_address ?? []].flat().join(' ')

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
            {INVITE.code} <a href={CODE_PATH}>{INVITE.enter}</a>. {INVITE.account} <a href={SIGN_IN_PATH}>{INVITE.signIn}</a>.
          </>
        )}
      </p>
    </div>
  )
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

function Shot({ picture, eager = false }: { picture: Picture; eager?: boolean }) {
  return (
    <img
      src={picture.src}
      srcSet={picture.srcSet}
      sizes={picture.sizes}
      width={picture.width}
      height={picture.height}
      alt={picture.alt}
      loading={eager ? 'eager' : 'lazy'}
      decoding="async"
      fetchPriority={eager ? 'high' : undefined}
    />
  )
}

/** A picture of a strip of the app, far wider than tall: on a narrow screen it keeps its height and is pushed sideways. */
function isStrip(picture: Picture): boolean {
  return picture.width > picture.height * 2.4
}

function Part({ section, number }: { section: Section; number: number }) {
  // Each part takes one of the six brush colours, as each sound on the field does.
  const brush = ((number - 1) % 6) + 1
  const phones = section.pictures?.every((picture) => PICTURES[picture.name].height > PICTURES[picture.name].width)

  return (
    <section className={`part brush-${brush}`} id={section.id}>
      <header className="part-head">
        <p className="no">{String(number).padStart(2, '0')}</p>
        <h2>{section.title}</h2>
        <p>{section.lead}</p>
      </header>
      <div className="part-body">
        {section.pictures && (
          <div className={phones ? 'shots shots-phone' : 'shots'}>
            {section.pictures.map(({ name, caption }) => (
              <figure key={name}>
                <div className={isStrip(PICTURES[name]) ? 'shot shot-strip' : 'shot'}>
                  <Shot picture={PICTURES[name]} />
                </div>
                <figcaption>{caption}</figcaption>
              </figure>
            ))}
          </div>
        )}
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
      </div>
    </section>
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
  return (
    <a className={`mark mark-${mark}`} href="#early" title={MARKS[mark].means}>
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
