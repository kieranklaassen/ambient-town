import { useId, useMemo, useRef, useState } from 'react'

import type { Device, DeviceRegistry, Preset } from '@kieranklaassen/live-mix'
import { infoProps, infoText, useDevice } from '@kieranklaassen/live-mix/react'

import { keysLine } from './info-keys'
import { currentPreset } from './instrument-presets'
import { EFFECT_PRESET_NAME_MAX, effectPresetName, type MadeEffectPreset } from './made-library'
import { presetKey } from './pick-prefs'
import { ActionCell, PickerPanel } from './picker'
import {
  effectPresetNameFault,
  savedPresetNamed,
  savedPresetsOf,
  suggestedPresetName,
  useSavedEffectPresets,
} from './saved-effect-presets'
import { usePickPrefs } from './use-pick-prefs'

// The save cell among a loaded effect's tools: the knobs as they stand, kept
// under a name with the effect's own presets. It asks for the name in a small
// panel above the bar and keeps the preset on Return. Where the browser does
// not keep what was saved, the panel stays open to say so.

const PANEL = { width: 300, height: 120 } as const

/** A tray with an arrow into it: what is here is put by. */
function SaveGlyph() {
  return (
    <svg viewBox="0 0 10 10" width="10" height="10" fill="none" stroke="currentColor" aria-hidden="true">
      <path d="M5 1v5M3 4l2 2 2-2M1.5 6.5v2h7v-2" />
    </svg>
  )
}

/** A saved preset as the library's panels take one: the knobs it does not name are where the effect starts them. */
export function savedAsPreset(saved: MadeEffectPreset): Preset {
  return { name: saved.name, deviceId: saved.deviceId, deviceVersion: saved.deviceVersion, params: saved.params }
}

interface SavePresetCellProps {
  device: Device
  registry: DeviceRegistry | null
  /** The channel the effect is on, as the person knows it. */
  channelLabel: string
  testId: string
}

/** Nothing where the page keeps no saved presets (a chain drawn without it). */
export default function SavePresetCell({ device, registry, channelLabel, testId }: SavePresetCellProps) {
  const d = useDevice(device, registry ? { registry } : {})
  const saved = useSavedEffectPresets()
  const { prefs } = usePickPrefs()
  const panelId = useId()
  const anchorRef = useRef<HTMLButtonElement | null>(null)
  const fieldRef = useRef<HTMLInputElement>(null)
  const [open, setOpen] = useState(false)
  const [name, setName] = useState('')
  // The name Return just saved under, until it is known whether the browser kept the preset.
  const [justSaved, setJustSaved] = useState<string | null>(null)

  const effect = d.descriptor?.name ?? device.id
  const mine = useMemo(() => savedPresetsOf(saved.all, device.id), [saved.all, device.id])

  if (!saved.canSave) return null

  // A preset the browser kept closes the panel. One it did not keep is there for
  // this visit only: the panel stays to say so, until Return or Escape closes it.
  if (justSaved !== null && saved.kept) close()
  const unkept = justSaved !== null && !saved.kept ? justSaved : null

  const wanted = effectPresetName(name)
  const fault = effectPresetNameFault(d.descriptor, wanted)
  const replaces = fault === null ? savedPresetNamed(saved.all, device.id, wanted) : undefined

  function close() {
    setOpen(false)
    setJustSaved(null)
  }

  function toggle() {
    if (open) {
      close()
      return
    }
    // The name starts from where the knobs are: a preset of your own to keep under its name, else a free one.
    const on = currentPreset([...mine.map(savedAsPreset), ...d.presets], d.values, device.params)
    setName(suggestedPresetName(d.descriptor, mine, effect, on?.name ?? null))
    setOpen(true)
  }

  function save() {
    // The panel stayed open to say the preset is not kept: Return has only to close it.
    if (unkept !== null) {
      close()
      return
    }
    if (fault !== null) return
    // Every knob as it stands, so the preset is the same whatever the effect was on before.
    const captured = d.capturePreset(replaces?.name ?? wanted)
    saved.save({
      name: captured.name,
      deviceId: device.id,
      deviceVersion: captured.deviceVersion,
      params: captured.params,
    })
    prefs.noteRecent(presetKey(device.id, captured.name))
    // The note said already that this browser keeps nothing: there is no news to stay open for.
    if (saved.kept) setJustSaved(captured.name)
    else close()
  }

  const note =
    unkept !== null
      ? `${unkept} is saved, but this browser is not keeping what is made: it lasts until the page closes.`
      : (fault ??
        (replaces
          ? `Puts these settings in the place of your preset ${replaces.name}.`
          : `Keeps ${effect} as it is set now, with its presets: on its plate, in Add effect and in the browser's Effects.`))
  // A name that is refused and a preset that is not kept are both said aloud, in the colour of a fault.
  const alarming = unkept !== null || (fault !== null && wanted !== '')

  return (
    <>
      <button
        ref={anchorRef}
        type="button"
        className="lm-button lm-button--neutral al-save"
        aria-label={`Save ${effect} as a preset`}
        aria-haspopup="dialog"
        aria-expanded={open}
        aria-controls={open ? panelId : undefined}
        title={
          unkept !== null
            ? 'Close'
            : open
              ? 'Close without saving'
              : `Save ${effect} as it is set now, as a preset of your own`
        }
        onClick={toggle}
        data-testid={testId}
        {...infoProps(
          'Save preset',
          unkept !== null
            ? `Closes the name field. ${unkept} is saved for this visit, and nothing more is saved.`
            : open
              ? `Closes the name field and saves nothing: ${effect} stays as it is.`
              : `Keeps ${effect} as it is set now as a preset of your own: every knob where it stands, under a name you give it. It is listed with the presets ${effect} came with, on its plate, in the Add effect list and in the browser's Effects, and can be deleted there. It is kept in this browser, and a piece that uses it carries the knob values themselves, so the piece opens the same anywhere.`,
        )}
      >
        <SaveGlyph />
      </button>
      <PickerPanel
        open={open}
        anchorRef={anchorRef}
        onClose={close}
        label={`Save ${effect} as a preset`}
        id={panelId}
        width={PANEL.width}
        height={PANEL.height}
        align="end"
        searchRef={fieldRef}
        onType={(char) => {
          setName((current) => (current + char).slice(0, EFFECT_PRESET_NAME_MAX))
          setJustSaved(null)
        }}
        onMove={() => {}}
        onEnter={save}
        testId={`${testId}-panel`}
        info={infoProps(
          'Save preset',
          unkept !== null
            ? `${effect} on ${channelLabel} is saved as the preset ${unkept}, for this visit only: this browser is not keeping what is made. Return, Escape or a press outside closes this.`
            : `Names the preset ${effect} on ${channelLabel} is saved as. Return saves it, Escape or a press outside closes this and saves nothing.`,
        )}
      >
        <div className="flex h-5 shrink-0 items-stretch border-b border-al-border bg-al-sunken">
          <span className="flex w-5 shrink-0 items-center justify-center text-al-accent" aria-hidden="true">
            <SaveGlyph />
          </span>
          <input
            ref={fieldRef}
            type="text"
            value={name}
            maxLength={EFFECT_PRESET_NAME_MAX}
            onChange={(event) => {
              setName(event.target.value)
              // A name typed after a save is a name to save under again.
              setJustSaved(null)
            }}
            onFocus={(event) => event.target.select()}
            placeholder="Name of the preset"
            aria-label={`Name of the preset of ${effect}`}
            aria-invalid={fault !== null}
            aria-describedby={`${panelId}-note`}
            spellCheck={false}
            autoComplete="off"
            className="al-field al-pick__field min-w-0 flex-1 pl-0"
            data-testid={`${testId}-name`}
            {...infoProps(
              'Name',
              `The name the preset is listed under, with the presets of ${effect}. A name ${effect} has for one of its own presets is not taken: those always load what they came with. The name of a preset you saved before puts these settings in its place.`,
            )}
          />
        </div>
        <p
          id={`${panelId}-note`}
          role={alarming ? 'alert' : undefined}
          className={`min-h-0 flex-1 overflow-hidden p-1.5 text-[10px] leading-4 ${alarming ? 'text-al-danger' : 'text-al-dim'}`}
          data-testid={`${testId}-note`}
          {...infoProps(
            unkept !== null ? 'Saved, not kept' : fault !== null ? 'Not saved yet' : 'What is saved',
            unkept !== null
              ? `${unkept} is saved and listed with the presets of ${effect}, but this browser is not keeping what is made, so the preset lasts until the page is closed. Return or Escape closes this.`
              : fault !== null
                ? `Why the preset cannot be saved under this name. ${fault}`
                : `What Save does with the name in the field. ${note}${saved.kept ? '' : ' This browser is not keeping what is made, so the preset lasts until the page is closed.'}`,
          )}
        >
          {note}
          {unkept === null &&
            !saved.kept &&
            fault === null &&
            ' This browser is not keeping what is made: it lasts until the page closes.'}
        </p>
        <div className="al-pick__foot flex h-5 shrink-0 items-stretch justify-end border-t border-al-rule bg-al-panel">
          <ActionCell
            onClick={save}
            disabled={unkept === null && fault !== null}
            title={
              unkept !== null
                ? 'Close this'
                : fault !== null
                  ? fault
                  : replaces
                    ? `Put these settings in the place of ${replaces.name} and close this`
                    : `Save ${effect} as ${wanted} and close this`
            }
            testId={`${testId}-action`}
            className="max-w-full"
            info={infoProps(
              unkept !== null ? 'Close' : replaces ? 'Replace' : 'Save',
              infoText(
                unkept !== null
                  ? `Closes this. ${unkept} is saved for this visit: the browser did not keep it.`
                  : fault !== null
                    ? `Held: ${fault}`
                    : replaces
                      ? `Puts ${effect} as it is set now in the place of your preset ${replaces.name}, and closes this.`
                      : `Saves ${effect} as it is set now as the preset ${wanted}, and closes this.`,
                (unkept !== null || fault === null) && keysLine('Enter'),
              ),
            )}
          >
            {unkept !== null ? 'Close' : fault !== null ? 'Not saved' : replaces ? `Replace ${replaces.name}` : `Save ${wanted}`}
          </ActionCell>
        </div>
      </PickerPanel>
    </>
  )
}
