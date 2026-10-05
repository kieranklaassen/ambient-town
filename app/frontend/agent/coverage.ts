// The parity matrix: everything a person can do in the app, where they do it,
// and the tool that lets an agent do the same. A row an agent cannot do says
// why. `coverage.test.ts` holds this to the tools: a tool no row names, or a
// row naming a tool that is gone, fails the build, and so does a matrix in
// docs/agent-native.md that no longer matches. Adding a control to the app
// means adding its row here, and the tool with it. The rows are also how an
// agent finds a tool it was not handed: `find_tools` searches them, so a row
// says what the person does in the words the person would use.
//
// Nothing is imported here: the tools read this file, not the other way round.

import type { AgentTool, ToolArea } from './tool'

export interface CoverageRow {
  /** What the person does, in the app's words. */
  action: string
  /** Where in the app they do it. */
  where: string
  /** The tools that do it for an agent; empty when only the person can. */
  tools: readonly string[]
  /** Why only the person can do it, or what to know about how the agent does. */
  note?: string
}

export interface CoverageGroup {
  title: string
  rows: readonly CoverageRow[]
}

/** Only the person can do this; `why` says what stands in the way. */
function person(action: string, where: string, why: string, tools: readonly string[] = []): CoverageRow {
  return { action, where, tools, note: why }
}

export const COVERAGE: readonly CoverageGroup[] = [
  {
    title: 'Session and layout',
    rows: [
      { action: 'See the whole session', where: 'The page', tools: ['get_state', 'get_guide'] },
      { action: 'Have audio running; try again when it failed to start', where: 'Starts with the page; header, Retry', tools: ['start_audio'] },
      person('Click or press a key once so the browser lets sound through', 'Anywhere on the page', 'A browser keeps a page silent until a person has used it. The engine is built and every tool works meanwhile; get_state and start_audio say when sound is held.'),
      { action: 'Change the colour scheme', where: 'Settings menu', tools: ['set_theme'] },
      { action: 'Switch the browser between samples, presets and chains, and between its tabs', where: 'Browser tabs', tools: ['set_layout'] },
      { action: 'Turn Preview on and off: whether a click on a browser row also plays it', where: 'Browser, Preview cell beside the search', tools: ['set_layout'], note: 'What a row sounds like is the agent\'s through audition_sound and audition_patch either way.' },
      { action: 'Resize the browser, the bottom bar and the docked agent pane', where: 'Pane dividers', tools: ['set_layout'] },
      { action: 'Switch the bottom bar between the chain and the mix', where: 'Bottom bar: Chain at the foot of a strip, Mix at the head of a chain', tools: ['set_layout'], note: 'With stripView.' },
      { action: 'Jump to the mixer along the bottom, and put it away again', where: 'M, or Mod+Alt+M; status bar, Mix; Find. In focus mode the mixer comes up under the field, and M, Esc or its fold cell puts it away', tools: ['set_layout'], note: 'With mixer. Shown, the bar opens on the mix. Put away, the bar is as it was before: on its chain, on the perform deck or folded; a mixer that was there all along is folded away. Focus mode is left as it was.' },
      { action: 'Dock the agent at the right of the field, or float it as a window', where: 'Agent pane, Float and Dock', tools: ['set_layout'], note: 'Where the floating window sits is the person\'s to drag.' },
      { action: 'Show and hide the info view: the box in the bottom left corner that says what the control under the pointer does', where: 'Status bar, Info; ? key; the box\'s own close cell', tools: ['set_layout', 'find_tools'], note: 'What a control does is the agent\'s through find_tools, which finds the tool for a thing by the words for it and says what it takes, and through get_guide.' },
      { action: 'Show the browser and put it away; on a narrow screen it is a drawer over the field', where: 'Top bar, Browser; Mod+Alt+B', tools: ['set_layout'] },
      { action: 'Fold the bottom bar down to one row, and open it again', where: 'Bottom bar, the fold cell of its first row; Mod+Alt+L; its divider dragged to the foot', tools: ['set_layout'] },
      { action: 'Draw the whole page larger on a touch screen, for a finger', where: 'Settings menu, Size (on a touch screen)', tools: ['set_layout'] },
      { action: 'Go full screen, and back to the window', where: 'Shift+F; F with the computer keyboard off; Find', tools: ['set_layout'], note: 'With fullScreen. A browser gives the whole screen only on a press of the person\'s own: where it refuses, the answer says so and the person presses Shift+F.' },
      { action: 'Enter focus mode, the field alone with a hand of five sounds under it, and leave it', where: 'Shift+F twice; the Focus cell in the status bar (the tool row on a small screen); Find; in focus mode, Leave or Esc. A phone and an iPad start in it', tools: ['set_layout'], note: 'With focus. The panes come back as they were.' },
      { action: 'Find anything the app can do by its name, and do it or read where it is done', where: 'Mod+K; status bar, Find', tools: ['find_tools'], note: 'find_tools is the agent\'s way to the same list: it searches these rows by the words for a thing and answers with the tool that does it.' },
      { action: 'Say in words what no command of Find does and have the agent do it, without its window opening', where: 'Find (Mod+K): type what you want. With anything typed there is a row Ask the agent, first and lit when no command has that name and last when one has: Enter on it, or Mod+Enter from any row. The status bar says the step the agent is on, with Stop, and then what it did, with Undo (among the top bar\'s notes on a small screen and in focus mode); Stop the agent is in Find too', tools: ['find_tools', 'undo'], note: 'An agent is the one asked: find_tools finds the tool for the words and use_tool runs it, and undo takes its steps back. The line in the status bar is the person\'s view, and a press on it opens the agent pane. Needs the agent\'s model, so in the static build, signed out or without a key the row says why it cannot be asked.' },
      { action: 'Open the keyboard-shortcut sheet', where: 'Mod+/ key; Settings menu', tools: ['set_layout'], note: 'The keys are Ableton Live\'s where Live has one for what the app does (docs/shortcuts.md). Every shortcut is one of the tools in this table.' },
      { action: 'Have this browser keep the session', where: 'By itself, a moment after every change', tools: ['save_now'] },
      { action: 'Start a new session: clear the field, the instrument and the effects', where: 'Header, File, New session (the New cell with an account), which asks first; Mod+N in the desktop app', tools: ['new_session'], note: 'Cannot be undone; the agent is told to ask first. Works signed out and in the static build.' },
      { action: 'Draw another start for the piece (its reverb, key and seed), or go back to a plain one', where: 'The empty field, Another and Plain under its first line', tools: ['set_start'], note: 'A new session is drawn one by itself. One undo step. The agent can also name the space and its size, and read what the piece started on.' },
      { action: 'Save the session to the account under a name, rename it, or save a copy', where: 'Header, Save, and the session\'s name beside it; Mod+S; in the desktop app, File, Save to account', tools: ['save_session'], note: 'Signed in: the Rails app, or the desktop app once it has signed in to its server.' },
      { action: 'See the sessions saved to the account and open one', where: 'Header, Open; Mod+O; in the desktop app, File, Open from account', tools: ['list_saved_sessions', 'open_session'], note: 'Opening replaces what is on the field; the agent is told to ask first when there are unsaved changes. Signed in.' },
      { action: 'Delete a saved session', where: 'Header, Open, × on a row, which asks first', tools: ['delete_saved_session'], note: 'Cannot be undone; the agent is told to ask first.' },
      { action: 'Save the session to a file on disk, and as another file', where: 'Header, File, Save and Save As (a row of the Save panel with an account), and the session\'s name beside it; Mod+S and Mod+Shift+S; the File menu in the desktop app', tools: ['save_session_file'], note: 'The person picks the place in the system\'s dialog; the agent cannot. In the desktop app the session stays on its file; in a browser the file is a copy to keep.' },
      { action: 'Open a session from a file', where: 'Header, File, Open and the recent files under it (a row of the Open panel with an account); Mod+O; the File menu and its Open Recent in the desktop app', tools: ['open_session_file'], note: 'Opening replaces what is on the field; the agent is told to ask first when there are unsaved changes. The agent can name only a file saved or opened there before.' },
      { action: 'Read which sounds of the opened session are silent here, and why', where: 'The panel that opens under File when the session does (under Open with an account); Why, beside the few words of it in the top bar', tools: ['get_state', 'open_session', 'open_session_file'], note: 'session.silentSounds in get_state has every one with its reason in one line, and either open answers with the same as note.' },
      { action: 'Keep a session that is on a file in the account too, so one press saves both', where: 'Desktop app: File, Save to account; Save from then on', tools: ['save_session_file'], note: 'save_session_file with account. When the account cannot be reached the file is still written, and the account is given the save at the next chance.' },
      { action: 'See whether the account has a newer save of the session than the one here, from another machine or a browser', where: 'By itself when the app starts, at sign-in and when its window comes forward; File, In your account', tools: ['sync_session'], note: 'At the start a newer save is opened by itself when nothing here would be lost; otherwise it is asked about.' },
      { action: 'Choose between the session here and a newer save of it in the account', where: 'The panel under File (under Save in the Rails app): Open it, Keep mine', tools: ['settle_newer_save'], note: 'One of the two is lost either way; the agent is told to ask first.' },
      { action: 'See the stations: every open copy of the app signed in to the account, and which of them is the main station', where: 'Top bar, the station cell and its list', tools: ['get_stations'], note: 'Needs an account and the person signed in.' },
      { action: 'See which station this one is, whether it is in control mode, and where what is done on it is heard', where: 'Top bar, the station cell; on a remote, the mark in the corner of the field', tools: ['get_state', 'get_stations'], note: 'get_state has it under station, with a hint for the situation the station is in.' },
      { action: 'Answer the offer a station gets when another one already plays: Control mode, or Play here', where: 'Top bar, the note that asks when this station opens beside a main station', tools: ['set_station'], note: 'The answer is the person\'s: the agent gives it once they have said which.' },
      { action: 'Enter control mode: make this station a silent remote of the main station', where: 'Top bar, the station cell, Control mode; Find', tools: ['set_station'], note: 'With mode "control". This station\'s own piece is put aside. Refused in a sentence when no other station plays; on a main station that has remotes the agent is told to ask first.' },
      { action: 'Leave control mode and play here again, on this station\'s own piece', where: 'Top bar, the station cell, Play here; Find', tools: ['set_station'], note: 'With mode "alone". The piece comes back as it was put aside.' },
      { action: 'Read on a remote what is done on the main station, what is done here, and what is switched off until Play here', where: 'A station in control mode: the panes and cells that are switched off, and the line each says when pressed', tools: ['get_state'], note: 'On a remote every tool is sent to the main station, run on this station against the piece it follows, or refused in a sentence that names the main station. A hint of get_state says so, and its sound, transport, history and unsaved changes are the main station\'s.' },
      { action: 'See how much of the processor the audio engine takes, whether the output dropped out, and how much memory the app holds', where: 'Top bar, the CPU cell at its right end (the CPU and RAM cell in the menu on a small screen); a click opens the detail', tools: ['get_performance'], note: 'The tool returns everything the panel shows. A figure the page cannot measure is null in both, with the reason.' },
      { action: 'Find where the Mac app is downloaded', where: 'Settings menu, Get the Mac app (in a browser, where the site has one to download)', tools: ['get_state'], note: 'get_state gives the address under desktopApp when the site has an app to download. The agent tells the person where it is; downloading and installing are the person\'s.' },
      { action: 'Let an agent outside the app in over the local bridge, or shut it out; copy the line that connects Claude Code or Codex', where: 'Settings menu, Outside agent', tools: ['set_outside_agent'], note: 'The desktop app runs the bridge; in a browser the person starts it with npm run bridge. The agent reads the lines in the tool\'s answer where the person copies them.' },
      { action: 'Have the desktop app look on this computer for the API key its agent window runs on, or stop it looking; have it look again; see where the key came from', where: 'Settings menu, Agent key (desktop app)', tools: ['set_agent_key'], note: 'The answer says where the key was found and how it ends, never the key. A Claude Code login is passed over: it is for Claude Code only.' },
      { action: 'Pick the model the desktop app\'s agent window and Make ask', where: 'Settings menu, Agent key, Model (desktop app)', tools: ['set_agent_model'], note: 'The next message goes to the model picked; the choice is kept on the computer, beside the key.' },
      { action: 'See whose API key the agent on the site asks its model with: your account\'s own or the server\'s', where: 'Settings menu, Agent key (the site, signed in); the agent window, where neither has one', tools: ['set_agent_key'], note: 'The answer says under account whose key it is and how the account\'s own ends, never the key. In the desktop app, signed in, it says whether the account keeps one.' },
      person('Give your account an API key of your own for the agent on the site, or the desktop app one from the clipboard; send the app\'s key to your account; have either forget its key', 'Settings menu, Agent key: the field and Keep, Forget key (the site, signed in); Use key on clipboard, Send key to account, Forget given key, Forget account’s key (desktop app); the agent window, where the site has no key', 'A key is a credential, the person\'s to give and to take away, as a login is. No tool is handed a key or reads one. The site keeps the account\'s key encrypted and never sends it back.'),
      person('Sign in and out', 'Header, Sign in (and under Open, Save and Upload while signed out); Settings menu, Sign out; in the desktop app, File, Sign in and Sign out', 'Signing in is the person proving who they are.'),
      person('Open and close the agent pane and the settings menu, bring the piece\'s settings up in the row over the field, and on a small screen open the top bar\'s menu', 'Header, Agent; status bar, Settings; Mod+, opens the settings; the row over the field, Piece; top bar, Menu', 'They are the person\'s view; nothing in them is out of the agent\'s reach.'),
    ],
  },
  {
    title: 'Transport and history',
    rows: [
      { action: 'Play, pause, stop', where: 'Header transport; Space, Shift+Space; in focus mode, Play on the bar under the field', tools: ['set_transport'], note: 'Play starts inside whatever stroke the playhead is in. Space plays from where the playhead was last put, and Stop returns to it.' },
      { action: 'Put the playhead somewhere, and it stays there', where: 'Timeline ruler; the open field with the select tool; Home; left and right arrows with no stroke selected', tools: ['seek'] },
      { action: 'Push and pull the tape: play a little faster or slower, by hand', where: 'Header transport: hold Play and drag right or left', tools: ['set_tape_speed'], note: 'A hand lets go and the tape comes back up to speed; the agent holds a speed until it sets 1 again. Not while a take is recorded.' },
      { action: 'Have the timeline follow the playhead, or stay put', where: 'The row over the field, Follow at its end; Mod+Shift+F', tools: ['set_timeline_view'], note: 'Scrolling by hand or editing while it plays makes following wait until the next play.' },
      { action: 'Zoom the timeline in and out, and scroll along it', where: 'The row over the field, zoom at its end; + and -; W for the whole loop; Mod+wheel; wheel or trackpad; on a touch screen two fingers on the field, pinched or moved together, and one finger dragged across the open field', tools: ['set_timeline_view'], note: 'The agent sets the zoom. It does not scroll: with follow on, seek brings a place into view.' },
      { action: 'Loop on or off', where: 'Header transport; Mod+L', tools: ['set_loop'], note: 'Saved with the piece, and an undo step.' },
      { action: 'Make the piece longer or shorter', where: 'The end of the brace along the top of the ruler, dragged; the row over the field, Piece, Length, typed in seconds', tools: ['set_length'], note: 'The page reads the length in seconds and the tool sets it in whole bars, which is what the piece keeps. A shorter piece loses what starts past its new end, and a stroke that runs over it is cut there: one undo step. The loop, the ruler and exports run to the new end.' },
      { action: 'Duplicate the loop: the piece twice as long, with every stroke painted again in its second half', where: 'The row over the field, Piece, ×2; Mod+D with no stroke selected; Mod+Shift+D', tools: ['set_length'], note: 'duplicate: true. Markers stay where they are.' },
      { action: 'Choose how long before the piece comes round to the same place: every pass, a time, or never', where: 'The row over the field, Piece, Realign', tools: ['set_realign'], note: 'Each sound then loops at a length of its own, picked from that one choice. get_state lists the lengths, where each lane is, and when they next all meet, as the bar\'s "meets in" does.' },
      { action: 'Set a marker where the playhead is, or anywhere on the timeline', where: 'Timeline, the Set cell at the left of the marker lane; Shift+M; a double click in the lane', tools: ['set_marker'], note: 'Markers are saved with the piece and are an undo step. They are counted from the left: marker 3 is the third from the start.' },
      { action: 'Send the playhead to a marker, to the next one or the one before; play from a marker', where: 'A click on a marker; the two cells beside the transport, or , and .; a double click plays from it; a key or pad mapped to it', tools: ['go_to_marker'] },
      { action: 'Move, name and remove a marker', where: 'Marker lane: drag it (Alt lets go of the snap), or left and right arrows with it selected; Mod+R names it; Delete removes it, and so does the Set cell (Del) with the playhead on it', tools: ['set_marker', 'remove_marker'] },
      { action: 'See which pass of the loop is playing; go on or back a pass, or to the first', where: 'Header transport, the pass count with − and +; a click on the count', tools: ['set_pass'], note: 'Passes are counted from Stop: a pause, a click on the timeline and the loop switch stay in the pass. With the seed, the pass fixes everything left to chance.' },
      { action: 'Set the piece\'s seed, or have another picked', where: 'The row over the field, Piece, Seed and Reseed', tools: ['set_seed'], note: 'One seed always plays the same passes, live and exported; another is another take of the same piece. Saved with the piece, and an undo step.' },
      { action: 'Set the tempo', where: 'Find (Mod+K), typed as "tempo 96"; or ask the agent. The Link cell in the top bar says what the tempo is', tools: ['set_tempo'], note: 'The tempo has no control on the page. The piece keeps its bars at any tempo. Strokes keep their bar and beat and play at their own speed; it is saved with the arrangement and is not an undo step.' },
      { action: 'Keep in time with Ableton Live and other Link apps: join and leave the session', where: 'Header transport, Link (the desktop app)', tools: ['set_link'], note: 'Ableton Link runs in the desktop app\'s plug-in host. A browser tab cannot reach the network Link uses: the cell is there and says so, and the tool reports "absent".' },
      { action: 'Share play and stop with Link peers', where: 'Settings menu, Link (the desktop app)', tools: ['set_link'] },
      { action: 'Send the master to Link peers as audio', where: 'Settings menu, Link (the desktop app)', tools: ['set_link'], note: 'Link Audio: the master is a channel named "Main" that Live can monitor or record.' },
      { action: 'Undo and redo', where: 'Status bar (the top bar on a small screen); Mod+Z, Mod+Shift+Z or Ctrl+Y; held, the keys step on; in focus mode, the bar under the field; on a touch screen two fingers tapped together on the field undo and three redo', tools: ['undo', 'redo'], note: 'One history, shared with the person: strokes, the piece, markers, every mixer strip, the master reverb, the instrument and every channel\'s effects. Not on it: the tempo, the scale lock, latch and computer-keys switches, mappings, the view. In a text field the keys are the field\'s own.' },
      { action: 'Take back a step the agent took', where: 'Agent pane, Undo on a step', tools: ['undo'], note: 'The same history: a step goes with every change made after it, so it is undo as many times as that.' },
    ],
  },
  {
    title: 'Sounds',
    rows: [
      { action: 'Browse factory, made, library and local sounds, with kind, tempo and length', where: 'Browser, Samples', tools: ['list_sounds', 'get_sound'], note: 'A file that was tried and could not be read is marked unreadable on its row; both tools give the reason under unreadable.' },
      { action: 'Narrow the factory sounds to one pack, to the factory bank or to every pack, and read what a pack is', where: 'Browser, Samples, Factory: the Pack bar under the search', tools: ['list_packs', 'list_sounds'], note: 'Which pack the bar is on is the person\'s view, kept in the browser. The agent reads the packs with list_packs and one pack\'s sounds with list_sounds and pack. The packs\' sounds are fetched after the page is up; any tool call waits for them. One is rendered the first time it is played or painted with, as audition_sound, set_brush and add_strokes do, and kept.' },
      { action: 'Search the samples, and narrow them to one kind', where: 'Browser, Samples: search field (Mod+F, Escape clears); kind cells under it', tools: ['list_sounds'], note: 'The agent searches with query, source and kind. What the field holds and which kind cell is lit are the person\'s view.' },
      { action: 'Show only the samples in the piece, the ones picked lately, or the starred', where: 'Browser, Samples: chips under the search (In this piece, All, Recent, Starred)', tools: ['list_sounds', 'get_picks'], note: 'Which chip is lit is the person\'s view. list_sounds gives each sound\'s strokes, so the ones in the piece are those with any.' },
      { action: 'Star a sample, and take the star off', where: 'Sample row, the star at its end', tools: ['set_starred'], note: 'The key is sample:<id>, or sample:local:<file name> for a local file.' },
      { action: 'Walk the list with the keys: the row above or below becomes the brush, Space plays or stops it', where: 'Browser, Samples, with the list focused: Up, Down, Space', tools: ['set_brush', 'audition_sound', 'stop_audition'], note: 'The keys are the person\'s way through the list; the agent names the sound it means.' },
      { action: 'Play and stop a sound', where: 'Sample row, its play cell (a click on the row with Preview on)', tools: ['audition_sound', 'stop_audition'], note: 'The agent cannot hear; get_sound with analyze measures instead.' },
      { action: 'Upload a sound to the library', where: 'Browser, Library, Upload', tools: ['save_sound_to_library'], note: 'The agent uploads any sound already in the app. Choosing a file from disk is the person\'s: the browser shows its file picker only to them. Rails app only.' },
      { action: 'Delete a library sound', where: 'Library row, ×', tools: ['delete_library_sound'], note: 'Cannot be undone; the agent is told to ask first.' },
      person('Open a folder or files from disk', 'Browser, Local, Open folder', 'The browser shows its file picker only to a person.'),
      { action: 'Close the local folder', where: 'Browser, Local, Clear', tools: ['clear_local_sounds'] },
    ],
  },
  {
    title: 'Making sounds, presets and chains',
    rows: [
      { action: 'Ask in words for a new sample, a new instrument preset or a new effect preset', where: 'Browser: the row New sound at the head of Samples, Made, New preset at the head of the list in Presets and New chain in Chains, under the search. Write what it should be, press Make or Enter; Stop halts it', tools: ['create_sound', 'save_preset', 'save_chain', 'measure_patch'], note: 'Each list makes what it lists. The row hands the words to the agent with a brief for that kind, and says what was made. An agent from outside is the one asked, so it calls the same tools itself. Needs the agent\'s model, so not in the static build.' },
      { action: 'Make a sound from instruments, notes and effects, or from another sound', where: 'Agent window; Browser, Samples, Made: New sound (shows in that list)', tools: ['create_sound', 'list_devices', 'get_device'], note: 'New with the agent: there is no form for this by hand yet.' },
      { action: 'Change a made sound', where: 'Agent window', tools: ['update_sound'], note: 'A generated sound changed this way is a sound made by hand from then on: it stops following the key.' },
      { action: 'Generate a new sound in the key of the piece: a drone, a pad, a texture, a hit or a phrase, on any chord of the key or one chosen', where: 'Browser, Samples, Factory and Made: the row of kinds under the tabs, with the chord beside “New in”', tools: ['generate_sound'], note: 'A click draws a new seed. The agent can name the seed: the same seed, kind and chord in the same key is the same sound.' },
      { action: 'Put another generated sound in the place of one', where: 'Made row of a generated sound, ↻', tools: ['generate_sound'], note: 'With soundId: the same kind on the same chord from another seed. The strokes painted with the old one play the new.' },
      { action: 'Delete a made sound', where: 'Made row, ×', tools: ['delete_sound'] },
      { action: 'Browse presets and chains', where: 'Browser, Presets and Chains', tools: ['list_patches', 'get_patch'], note: 'A long list draws 150 rows at a time, and more as its end is scrolled to or pressed. The agent reads on with limit and offset.' },
      { action: 'Narrow the presets to one pack, to the factory presets or to every pack, and read what a pack is', where: 'Browser, Presets: the Pack bar under the search', tools: ['list_packs', 'list_patches'], note: 'Which pack the bar is on is the person\'s view, kept in the browser. The agent reads the packs with list_packs and one pack\'s presets with list_patches and pack. The packs\' presets are fetched after the page is up; any tool call waits for them, as the bar\'s "fetch them again" does after a failed fetch.' },
      { action: 'Search the presets and the chains, and narrow them to one kind', where: 'Browser, Presets and Chains: search field (Mod+F, Escape clears); kind cells under it', tools: ['list_patches'], note: 'The agent searches with query, type and category. What the field holds and which kind cell is lit are the person\'s view.' },
      { action: 'Show the sounds of the loaded instrument, put the chains that suit a channel first, or show the ones loaded lately or starred', where: 'Browser, Presets and Chains: chips under the search', tools: ['list_patches', 'get_state', 'get_picks'], note: 'Which chip is lit is the person\'s view. get_state names the instrument on Keys; the groups that lead for a channel are CHAIN_GROUPS_FOR.' },
      { action: 'Star a preset or a chain, and take the star off', where: 'Preset or chain row, the star at its end', tools: ['set_starred'], note: 'Keys are sound:<id> and chain:<id>.' },
      { action: 'Walk the list with the keys: pick the row above or below, play or stop it, load it', where: 'Browser, Presets and Chains, with the list focused: Up, Down, Space, Return', tools: ['audition_patch', 'stop_audition', 'load_preset', 'load_chain'], note: 'The keys are the person\'s way through the list; the agent names the preset or chain it means.' },
      { action: 'Hear a preset or chain before loading it', where: 'Preset or chain row, its play cell (a click on the row with Preview on); the footer, Audition', tools: ['audition_patch', 'stop_audition', 'measure_patch'], note: 'The agent cannot hear; measure_patch reads level, attack, ring, brightness and width instead, of one in the lists or of one not saved yet.' },
      { action: 'Load a preset onto the instrument', where: 'Presets footer, Load onto Keys, for the picked row; or a double-click on a row', tools: ['load_preset'] },
      { action: 'Load a chain onto a channel', where: 'Chains footer, Load onto the channel lit in Onto, for the picked row; or a double-click on a row', tools: ['load_chain'] },
      { action: 'Save an instrument preset or an effect chain', where: 'Agent window; Browser, Presets: New preset, and Chains: New chain (shows under Made, right below the row)', tools: ['save_preset', 'save_chain'], note: 'Described outright, or captured from a channel as the person has set it. A save comes back measured, with where it is outside what the factory patches keep to; one nothing comes out of is refused.' },
      { action: 'Delete a made preset or chain', where: 'Made row, ×', tools: ['delete_patch'] },
    ],
  },
  {
    title: 'Painting',
    rows: [
      { action: 'Read the field, and where each row sits in its depth', where: 'Timeline; depth ruler', tools: ['list_strokes'] },
      { action: 'Pick the tool: select, paint, erase, automate, sketch', where: 'Paint toolbar; 1 2 3 4 5; B paint, A automate; with the pencil on, a finger holding a tool cell lends the pen that tool until it lifts; in focus mode, the bar under the field (all but automate)', tools: ['set_paint_tool'] },
      { action: 'Have a pen paint whatever tool is picked while a finger selects, or have both use the tool', where: 'Paint toolbar, Pencil: shown once a pen has touched the screen', tools: ['set_paint_tool'], note: 'With pencil. The pen and the hand are the person\'s own; the agent paints with add_strokes, whatever the switch says.' },
      { action: 'Pick the brush and its size', where: 'Sample row; mixer strip name; toolbar size', tools: ['set_brush'] },
      { action: 'Set how often a new stroke plays another chord', where: 'Toolbar, beside the brush size: Vary, Chords', tools: ['set_brush', 'add_strokes', 'list_strokes'], note: 'vary.chords, whole per cent in steps of 5, kept in the browser and not in the piece. A stroke of a factory sound takes a variant when it is laid and keeps it: add_strokes and list_strokes name it by its seed and its per cent in each kind, and say what it plays (chordSteps is steps along the scale from the sound\'s own chord). Sounds made in the app, files and takes play as they are.' },
      { action: 'Set how far a new stroke\'s pace varies', where: 'Toolbar, beside the brush size: Vary, Speed', tools: ['set_brush', 'add_strokes', 'list_strokes'], note: 'vary.speed. A phrase that ends is played faster or slower, one that comes round at double or half time; the stroke stays as long. A held chord has no speed to vary.' },
      { action: 'Set how much a new stroke\'s pattern changes', where: 'Toolbar, beside the brush size: Vary, Pattern', tools: ['set_brush', 'add_strokes', 'list_strokes'], note: 'vary.pattern. Rests spread evenly through a phrase, neighbouring notes changing places, a chord without one of its upper notes.' },
      { action: 'Set how far a new stroke\'s touch varies', where: 'Toolbar, beside the brush size: Vary, Touch', tools: ['set_brush', 'add_strokes', 'list_strokes'], note: 'vary.touch. Each note a little harder or softer, early or late, a few cents off; a held chord taken up at another moment. With all four kinds at 0 every stroke is its sound as listed.' },
      { action: 'Paint a stroke; drop a sound on the field', where: 'Timeline drag, with a mouse, a finger or a pen; drag from browser', tools: ['add_strokes'] },
      { action: 'Lay a sound as one stroke across the whole piece', where: 'Browser, Samples, with the list focused: Return on the picked row', tools: ['add_strokes'], note: 'startSec 0 and durationSec the loop\'s length (loopLengthSec in get_state), no row: it takes the first free one, as Return does. A sound shorter than the piece repeats inside the stroke. With no rows free the whole way Return lays nothing; add_strokes without a row puts the stroke in the top rows, on what is there, so look at list_strokes first.' },
      { action: 'Select a stroke', where: 'Timeline click', tools: ['select_stroke'] },
      { action: 'Move, resize, repeat, trim a stroke; on or off the grid', where: 'Stroke body and edges; Cmd+drag on a Mac and Alt+drag elsewhere let go of the snap; left and right arrows', tools: ['update_strokes'], note: 'Up and down is also nearer and further away: the row sets a stroke\'s place in the depth.' },
      { action: 'Set how much a stroke\'s height on the field changes its sound', where: 'The row over the field, Piece, Depth', tools: ['set_depth'] },
      { action: 'Pick the vibe of the piece and how much of it there is', where: 'The row over the field, Piece, Vibe', tools: ['set_vibe'], note: 'get_state reports the vibe.' },
      { action: 'Set how fast strokes left alone sink through the room and fade', where: 'The row over the field, Piece, Age', tools: ['set_age'], note: 'Ageing happens as the loop plays, for a person and an agent alike; list_strokes says how many passes each stroke has left.' },
      { action: 'Fade in and out; crossfade two strokes of a sound', where: 'Stroke top corners; toolbar Fade in and Fade out', tools: ['update_strokes'], note: 'A crossfade is what overlapping strokes of one sound on shared rows do.' },
      { action: 'Set a stroke\'s own level', where: 'Grip on the stroke\'s line; toolbar Level', tools: ['update_strokes'], note: 'A sound\'s level for all of its strokes is its mixer strip.' },
      { action: 'Mute, reverse', where: 'Toolbar; 0, R', tools: ['update_strokes'] },
      { action: 'Leave a stroke to chance: it sounds on some passes of the loop and sits the others out', where: 'Toolbar, Sounds', tools: ['update_strokes', 'add_strokes'], note: 'Which passes is drawn from the seed. A stroke sitting the pass out is drawn faint; list_strokes says the same in soundsThisPass, and which of the first passes it sounds on.' },
      { action: 'Draw, move and clear level automation', where: 'Automate tool; with a stroke picked, Clear auto in the row over the field; a pen draws it as it paints, by how hard it presses', tools: ['update_strokes', 'add_strokes'] },
      { action: 'Duplicate', where: 'Toolbar; Mod+D', tools: ['duplicate_strokes'] },
      { action: 'Drag a copy of a stroke somewhere else, and leave the stroke where it is', where: 'A stroke dragged with the select tool and Option held on a Mac, Ctrl elsewhere', tools: ['duplicate_strokes'], note: 'With shiftSec and shiftRows: how far along the loop and how many rows away the copy lands.' },
      { action: 'Cut, copy and paste a stroke', where: 'Mod+X, Mod+C and Mod+V with a stroke selected; it is pasted at the playhead, on the rows it came from', tools: ['duplicate_strokes', 'remove_strokes'], note: 'The agent has no clipboard and needs none: duplicate_strokes with shiftSec puts a copy where it is wanted, and remove_strokes takes the original off for a cut.' },
      { action: 'Delete', where: 'Toolbar; Delete', tools: ['remove_strokes'] },
      { action: 'Erase part of a stroke', where: 'Erase tool; a pen scratched back and forth over the paint; the eraser end of a pen that has one', tools: ['erase_span'] },
      { action: 'Clear the field', where: 'Settings menu, Clear', tools: ['clear_strokes'] },
      { action: 'Suggest strokes without painting them', where: 'An agent\'s proposal (shows on the field as ghost strokes)', tools: ['propose_strokes'], note: 'New with the agent: a ghost does not sound, is not saved and is no undo step until it is kept.' },
      { action: 'See what is proposed, who proposed it and why', where: 'Ghost strokes on the field; the row over the field, the count; status bar, the hint line', tools: ['list_proposals'], note: 'With waitSec the agent waits for the person\'s answer, and reads which were kept and which dropped.' },
      { action: 'Hear a proposed stroke\'s sound', where: 'Click a ghost with the select tool', tools: ['audition_sound'], note: 'The agent cannot hear; get_sound with analyze measures instead.' },
      { action: 'Keep a proposed stroke, or all of them', where: 'Paint over the ghost, or drag the brush across several; paint toolbar, Keep all', tools: ['resolve_proposals'], note: 'The answer is the person\'s: the agent keeps only on their word.' },
      { action: 'Drop a proposed stroke, or all of them', where: 'Erase the ghost; paint toolbar, Drop all', tools: ['resolve_proposals'] },
      { action: 'Sketch a sound that does not exist yet: draw where it should be and how loud along the way', where: 'Sketch tool (5), a drag on the field from the sound\'s start to its end, up for loud and down for soft; with Paint, or with Select on the open field, Cmd+drag on a Mac and Ctrl+drag elsewhere; a click sketches a short one', tools: ['sketch_sound'], note: 'A sketch does not sound, is not saved and is no undo step until a sound fills it. The agent gives the line as level points.' },
      { action: 'See the sketches on the field: what was drawn, what was said of each and how far its sound is', where: 'Dashed boxes on the field, each with its question under it', tools: ['list_sketches'] },
      { action: 'Say what a sketch should sound like and have that sound made and put there', where: 'The sketch\'s question: write a few words, press Make or Enter; Stop halts it', tools: ['fill_sketch', 'create_sound', 'generate_sound'], note: 'The question hands the words to the agent with a brief for the sketch; the agent makes the sound and fills the sketch, which is then a stroke with the drawn line as its level: one undo step. An agent from outside is the one asked, so it calls the same tools itself. Without the agent\'s model (the static build, no key, signed out) the words pick a generated sound instead.' },
      { action: 'Let a sketch go', where: 'The sketch\'s question, its close cell; Esc in the question', tools: ['drop_sketches'] },
      { action: 'See the hand: the five sounds focus mode draws with, one of each kind', where: 'Focus mode, the bar under the field', tools: ['get_hand'], note: 'The hand is the person\'s own, like the brush: kept in the browser, not in the piece.' },
      { action: 'Pick a sound of the hand as the brush, or Any, which takes each in turn', where: 'Focus mode, a slot of the hand; Any', tools: ['set_hand'], note: 'With pick. A press on a slot also plays it: audition_sound plays a sound for the person, since an agent cannot hear.' },
      { action: 'Skip the sound Any has come to', where: 'Focus mode, Any pressed again', tools: ['set_hand'], note: 'With skip.' },
      { action: 'Hold a sound of the hand, so Deal leaves it where it is', where: 'Focus mode, the cell beside a slot; a finger or a pen held on the slot; Alt+click or the other button', tools: ['set_hand'], note: 'With slot and held.' },
      { action: 'Deal the hand: five other sounds at random, one of each kind', where: 'Focus mode, Deal; Find', tools: ['deal_hand'] },
      { action: 'Scatter the hand onto the field, and throw it again another way', where: 'Focus mode, Scatter; Find', tools: ['scatter_hand'], note: 'One undo step. again takes the last throw back first, as Scatter pressed twice does.' },
      { action: 'Make a new sound in the place of the one in hand', where: 'Focus mode, New; Find', tools: ['generate_sound', 'set_hand'], note: 'generate_sound with the kind of the slot, then set_hand with that slot and the new soundId.' },
      { action: 'Drag a sound of the hand onto the field', where: 'Focus mode, a slot dragged with a finger, a pen or the mouse', tools: ['get_hand', 'add_strokes'], note: 'add_strokes with the soundId get_hand names.' },
      { action: 'Leave a sketch without words in focus mode, so the hand fills it', where: 'Focus mode, a sketch\'s question, Hand', tools: ['get_hand', 'fill_sketch'], note: 'The shape names a kind and the hand\'s sound of that kind fills the sketch: fill_sketch with that soundId. A sketch given words is made as anywhere, and in focus mode its new sound then takes the slot of its kind.' },
    ],
  },
  {
    title: 'Mixing',
    rows: [
      { action: 'Read the mixer and the output meter', where: 'Bottom bar, Mix; header meter', tools: ['get_mix'] },
      { action: 'Level, pan, mute and solo a sound', where: 'Mixer strip; F1 to F8 mute the first eight strips; S solos the selected sound', tools: ['set_sound_mix'] },
      { action: 'Mute and solo the keys and the mic', where: 'Mixer strip; the F key of the strip\'s place', tools: ['set_channel_mix'], note: 'Saved with the piece, and an undo step each.' },
      { action: 'Take solo off every strip', where: 'Bottom bar, Mix, Clear', tools: ['set_sound_mix', 'set_channel_mix'] },
      { action: 'Switch a strip\'s ambient EQ and compressor, and the master\'s limiter, on and off', where: 'Mixer strip, EQ, Comp and Limit', tools: ['set_strip_tools'], note: 'Each is an effect in the channel\'s chain once added: update_effect turns its knobs, and get_mix says how many dB it is taking off. The master\'s limiter is there and on in every piece from the start, last in its chain; add_effect and load_chain put what they add in front of it.' },
      { action: 'Master gain; reverb mix, decay, damping, predelay', where: 'Chain, Master; Master strip of the mix', tools: ['set_control'], note: 'Saved with the piece; a turn of a fader or a knob is one undo step.' },
      { action: 'Synth, clips and input level and pan', where: 'Keys and Mic strips of the mix; MIDI-mapped controls', tools: ['set_control'], note: 'Saved with the piece; a turn is one undo step.' },
    ],
  },
  {
    title: 'Instrument and effects',
    rows: [
      { action: 'Switch the device strip between channels', where: 'Device strip tabs; the effects row of a mixer strip', tools: ['show_channel'] },
      { action: 'Open the effects of the sound a stroke or a sample plays', where: 'Double-click a stroke on the field with the select or the paint tool, a sample row of the browser, or the name of a mixer strip', tools: ['show_channel'], note: 'With channel "sound" and the soundId. It also opens the bottom bar when it is folded.' },
      { action: 'Read a channel\'s instrument and effects', where: 'Device strip', tools: ['get_channel'] },
      { action: 'Choose the instrument', where: 'Instrument block, its name; an instrument row of the picker', tools: ['set_instrument'] },
      { action: 'Pick one of the instrument\'s own presets; step to the next one and the one before', where: 'Instrument block, the preset\'s name and ‹ ›; a preset row of the picker', tools: ['set_instrument_params'], note: 'The agent names the preset; get_device lists them in the order the cells step through.' },
      { action: 'Load another instrument on one of its presets in one go', where: 'Instrument picker, a preset row under In other instruments', tools: ['set_instrument', 'set_instrument_params'], note: 'One edit for the person: the instrument starts on the preset. Two calls for the agent: the instrument, then the preset.' },
      { action: 'Hear an instrument\'s preset before loading it', where: 'Instrument picker, a preset row\'s play cell', tools: ['audition_instrument_preset', 'stop_audition'], note: 'The agent cannot hear; get_device says what a preset sets.' },
      { action: 'Turn the instrument\'s knobs', where: 'Instrument panel', tools: ['set_instrument_params'] },
      { action: 'Add an effect to the instrument, a sound, the input or the master, as it starts or on one of its presets', where: 'Add effect cell at the end of a chain; a row of its picker, return or a double-click; a preset name pressed beside the list', tools: ['add_effect'], note: 'add_effect takes the preset by name.' },
      { action: 'Open a picker, search it and narrow it with its chips', where: 'Add effect cell; Instrument block', tools: ['list_devices', 'get_device', 'get_channel'], note: 'A picker is the person\'s view. The agent searches with query and category, reads a device\'s controls and presets with get_device, and what is already in the piece with get_channel.' },
      { action: 'Star an effect, an instrument or a preset; see what is starred and what was picked lately', where: 'Pickers, the star of a row; Starred and Recent chips', tools: ['set_starred', 'get_picks'], note: 'Stars and recent picks are the person\'s own, kept in the browser, not in the arrangement.' },
      { action: 'Turn an effect\'s knobs, bypass it', where: 'Effect panel', tools: ['update_effect'] },
      { action: 'Drag a point on an effect\'s display: an EQ band, a filter\'s cutoff, a compressor\'s threshold', where: 'Effect panel, the display on the plate; the wheel over a band sets its width, a double click puts the point back', tools: ['update_effect'], note: 'A point sets the same parameters as the knobs, and one drag is one undo step. The agent sets them by name. What the display draws while the sound plays is for the eye; of that the agent has, from get_mix, how many dB a strip\'s EQ, compressor or limiter is taking off.' },
      { action: 'Pick one of an effect\'s own presets; step to the next one and the one before', where: 'Effect panel, the preset\'s name and ‹ ›; a row of the list the name opens', tools: ['update_effect'], note: 'The agent names the preset; get_device lists them in the order the cells step through.' },
      { action: 'Hear an effect\'s preset before loading it or adding the effect', where: 'An effect\'s preset list, a row\'s play cell; Add effect picker, the play cell beside Presets', tools: ['audition_effect_preset', 'stop_audition'], note: 'The agent cannot hear; get_device says what a preset sets.' },
      { action: 'Reorder effects', where: 'Effect panel ◂ ▸; drag its title bar. The bar follows the effect that moved', tools: ['move_effect'] },
      { action: 'Remove an effect', where: 'Effect panel ×', tools: ['remove_effect'] },
      { action: 'Browse every effect with its own presets, and add one to a channel', where: 'Browser, Effects: effects under their kind, the cell in front of a name opens its presets; Return, a double-click or Add at the foot adds the picked row to the channel lit in Onto, and the bottom bar scrolls to the effect that joined its chain', tools: ['list_devices', 'get_device', 'add_effect', 'set_layout'], note: 'list_devices lists the effects and get_device an effect\'s presets; add_effect takes the preset by name. set_layout with browserMode "effects" shows the list.' },
      { action: 'Drag an effect into a chain, between two of its effects', where: 'Browser, Effects: drag a row onto the chain in the bottom bar; a line marks the gap, and the Add effect cell takes it at the end. Held at the bar\'s left or right edge, the drag scrolls a chain wider than the bar. With the bar folded or on the Mix, the chain comes up as the drag starts', tools: ['add_effect'], note: 'add_effect takes index, the place in the chain.' },
      { action: 'Save an effect as it is set as a preset of your own', where: 'The save cell among an effect\'s tools (an arrow into a tray); a name in the field it opens, then return or Save', tools: ['save_effect_preset'], note: 'Every knob where it stands, kept in this browser under the name. A name the effect has for one of its own presets is refused; the name of one saved before replaces it.' },
      { action: 'Load a preset you saved: on an effect that is loaded, as a new effect, or in a swap', where: 'Effect panel, the preset list under Yours and ‹ ›; Add effect picker, the dashed preset names; Browser, Effects, the rows marked yours', tools: ['get_device', 'update_effect', 'add_effect', 'replace_effect', 'audition_effect_preset'], note: 'get_device lists them as savedPresets. The tools take the name as preset and write its knob values, so the piece never names it.' },
      { action: 'Delete a preset you saved', where: 'The cross on its row in an effect\'s preset list, and on its row in the browser\'s Effects; on a touch screen pressed twice', tools: ['delete_effect_preset'], note: 'Gone for good: undo does not bring it back. An effect that is on it stays as it is set.' },
      { action: 'Swap an effect for another, in its place in the chain', where: 'The swap cell among an effect\'s tools (two arrows), or Q with the pointer on the effect (with the bar folded or on the Mix, Q brings the chain up first); then a row of the list it opens, return or a double-click', tools: ['replace_effect'], note: 'The new effect starts as it comes, or on one of its presets. One undo brings the old one back as it was; Escape leaves it.' },
    ],
  },
  {
    title: 'Plug-ins (desktop app)',
    rows: [
      { action: 'See the plug-in host, the plug-ins it found, the files that failed and the plug-ins a scan left out', where: 'Device strip, Plug-ins', tools: ['get_plugins'] },
      { action: 'Scan for plug-ins, or scan again from nothing', where: 'Plug-ins, Scan and Rescan all', tools: ['scan_plugins'] },
      { action: 'Try a plug-in again that could not be loaded or was left out', where: 'Plug-ins, Try again on its row', tools: ['scan_plugins'] },
      { action: 'Stop a plug-in scan that is running', where: 'Plug-ins, Stop while a scan runs', tools: ['stop_plugin_scan'] },
      { action: 'Set the buffer plug-ins run at', where: 'Plug-ins, Buffer', tools: ['set_plugin_buffer'] },
      { action: 'Use a plug-in as the instrument or as an effect', where: 'Instrument picker; Add effect picker, under Plug-ins', tools: ['set_instrument', 'add_effect', 'list_devices'], note: 'A plug-in is a device like the app\'s own once the host has found it.' },
      { action: 'Open and close a plug-in\'s own window', where: 'Device panel, Edit', tools: ['open_device_window'], note: 'The window is the plug-in maker\'s and only the person can see into it; the agent turns the same parameters with update_effect and set_instrument_params.' },
    ],
  },
  {
    title: 'Playing',
    rows: [
      { action: 'Play notes', where: 'On-screen keys; computer keys', tools: ['note_on', 'note_off', 'play_notes'], note: 'The agent names MIDI notes outright, so the keyboard\'s octave shift (Z, X) has no use for it.' },
      { action: 'Latch; scale lock, key and scale', where: 'Keyboard bar', tools: ['set_play_tools'] },
      { action: 'Set the key of the piece', where: 'Header, Key; the same two fields in the Play block of the bottom bar', tools: ['set_play_tools'], note: 'With root and scale. The chords and the scale lock are in it; generated sounds are made again in it and the factory sounds are rendered and named there, a moment after the change. Uploads and recorded takes stay as they are. An undo step.' },
      { action: 'Turn the computer keyboard on and off: its letters play notes, or are shortcuts', where: 'Top bar, the keyboard cell left of Key (in the menu on a small screen); N', tools: ['set_play_tools'], note: 'As in Ableton Live, where the key is M: M is the mixer here. The agent\'s notes are MIDI numbers and play either way.' },
      { action: 'Read the chord loop and what each place could take', where: 'Chords panel grid', tools: ['get_chords'] },
      { action: 'Start and stop the chords; feel, rhythm, length, octave; colour on one chord or all', where: 'Chords panel', tools: ['set_chords'] },
      { action: 'Swap one chord for another of the key; step it round the ring', where: 'Chords grid; [ and ]; Shift+1 to Shift+7', tools: ['swap_chord'], note: 'A click on a chord\'s name chooses where the keys land; the agent names the place outright.' },
      { action: 'Hold the loop on one chord; let the chords drift', where: 'Chords panel, Hold and Drift', tools: ['set_chords'], note: 'The drift is drawn from the seed and the round, so it is the same every time; Drift is saved with the chords and an undo step.' },
      { action: 'Roll four new chords, or another for one place', where: 'Chords panel, New four and New chord', tools: ['generate_chords'] },
    ],
  },
  {
    title: 'Performing',
    rows: [
      { action: 'Show the perform deck in the bottom bar, and go back to the mix', where: 'Status bar, Perform; Shift+P; Find; Mix at the start of the deck\'s head', tools: ['set_layout'], note: 'With stripView "perform", which also opens a folded bar; "mix" goes back. What is being performed goes on as it is while the deck is put away.' },
      { action: 'In focus mode, swap the hand for the perform bar, and back', where: 'Focus mode, Draw and Perform on the top edge of the bar under the field; Shift+P', tools: ['set_layout'], note: 'With focusBar. The perform bar has the scenes, the hand\'s five sounds as cues, the dials and Reset; each is the tool of its row here.' },
      { action: 'See the scenes, the sounds that are in, the dials, the cues and where the performance stands', where: 'The perform deck: the live set the piece is performed with, and the line in its head', tools: ['get_perform'], note: 'A performance rides on top of the piece and is never written to it. get_state says in a line whether the piece is being performed.' },
      { action: 'Go to a scene on the next line, and call off one that waits', where: 'Perform deck, a scene\'s pad; the scenes of focus mode\'s perform bar; a key or a pad mapped to its place', tools: ['go_to_scene'], note: 'A piece that stands still starts playing. now goes at once; cancel calls off the scene that waits, as a second press does. No undo step.' },
      { action: 'Bring a sound in, or take a sound out, without touching its fader', where: 'Perform deck, Sounds in, a sound\'s cell; in focus mode with the perform bar, a press on a stroke of the sound on the field', tools: ['set_sound_in'], note: 'All of the sound\'s strokes go with it, and the keys are a sound too. level puts it somewhere between. The mix stays as composed and it is no undo step.' },
      { action: 'Turn Energy, Space and Tone', where: 'Perform deck, Dials: the three knobs, and the pad that moves Energy and Tone under one finger; the sliders of focus mode\'s perform bar; a controller\'s knob mapped to a dial', tools: ['set_dial'], note: 'A dial goes from 0 to 100. rest puts it back, as a double click does. The pad is two dials: two calls.' },
      { action: 'Play a cue on the next beat', where: 'Perform deck, Cues, a cue\'s pad; a key or a pad mapped to its place', tools: ['play_cue'], note: 'It needs the sound to be on. The agent cannot hear it; the person does.' },
      { action: 'Play a sound of the hand once, as a cue, while performing in focus mode', where: 'Focus mode\'s perform bar, the five sounds of the hand', tools: ['play_cue', 'get_hand'], note: 'play_cue with the soundId get_hand names: any listed sound plays once on the next beat, and nothing is laid on the field.' },
      { action: 'Make the sample in hand a cue; take a cue away', where: 'Perform deck, Cues, the + pad; with Edit on, the × beside a cue', tools: ['add_cue', 'remove_cue'], note: 'The agent names the sound outright and needs no brush. One undo step each.' },
      { action: 'Keep what is sounding as a scene', where: 'Perform deck, Capture, or the + pad at the end of the scenes; the + of focus mode\'s perform bar', tools: ['capture_scene'], note: 'Set the sounds and the dials first, then capture. The agent can name the scene in the same call. One undo step.' },
      { action: 'Change a scene: its name, its morph, which sounds it brings in, the dials it sets and what follows it; update it from now, duplicate it, move it', where: 'Perform deck, Edit, then the blocks beside the scenes; where the bar is too narrow for all of them, the arrows at the ends of the row, or a swipe, bring the rest on', tools: ['edit_scene'], note: 'Edit is the person\'s way to a scene; the agent names the scene outright and needs no screen, so it has no tool for the arrows. One undo step per call.' },
      { action: 'Delete a scene', where: 'Perform deck, Edit, Delete', tools: ['remove_scene'], note: 'One undo step brings it back.' },
      { action: 'Set what a move waits for, how long a scene takes to come in, and whether the set plays itself by its follow rules', where: 'The perform deck\'s head: Go on, Morph over, Follow rules', tools: ['set_perform_options'], note: 'Saved with the piece, and one undo step. The agent can also set what a cue waits for (cuesOn), which the deck shows beside Cues.' },
      { action: 'Give the piece back as it was composed', where: 'Perform deck, Reset; Reset on focus mode\'s perform bar; a key or a pad mapped to it', tools: ['reset_performance'], note: 'Every sound as the mix has it, the dials at rest, no scene in play. The scenes and cues stay.' },
      { action: 'Give a key or a pad to a scene, a cue or Reset, and a controller\'s knob to a dial', where: 'Key Map or MIDI Map mode, then the pad or the knob on the perform deck', tools: ['map_control', 'get_map', 'unmap_control'], note: 'A scene and a cue are mapped by their place in the row (action:perform.scene.2, action:perform.cue.1), Reset as action:perform.reset, a dial as macro:perform.energy, macro:perform.space or macro:perform.tone. They work whatever the bottom bar shows, and the agent maps them without the deck showing.' },
    ],
  },
  {
    title: 'Input, MIDI and export',
    rows: [
      { action: 'Turn the live input on and off', where: 'Device strip, Input', tools: ['set_live_input', 'get_live_input'], note: 'The first time, the browser asks the person for the microphone.' },
      { action: 'Monitor, level and pan of the input', where: 'Device strip, Input', tools: ['set_control'], note: 'Saved with the piece, as the input\'s effects are, and undone with the rest.' },
      { action: 'Measure round-trip latency', where: 'Device strip, Input, Measure', tools: ['measure_latency'] },
      { action: 'Pick the input device and its channels: stereo, mono, or one input alone', where: 'Device strip, Input; the device also in the Settings menu, Audio', tools: ['set_input_source', 'get_live_input'], note: 'Device names show once the person has allowed the microphone.' },
      { action: 'Take another program\'s audio in as the live input: a channel it sends over Ableton Link', where: 'Top bar, the note that says a channel is on Link, Use as input; Device strip, Input, the device list; Settings menu, Audio, In (the desktop app, with Link on)', tools: ['get_live_input', 'set_input_source', 'set_live_input', 'get_state'], note: 'A Link Audio channel is an input device like any other, under an id that is the same from session to session. The note\'s press is set_input_source and then set_live_input; get_live_input marks the channels it is up for (announced), and get_state names them (appearedOnLink). No microphone is asked for; a channel that is not in the session is waited for. Its takes are placed by the beat Link carries, so measure_latency does not apply. Needs a plug-in host that can receive (npm run desktop:host).' },
      { action: 'Pick the output device the sound goes to', where: 'Settings menu, Audio, Out', tools: ['set_audio_output', 'get_audio_output'], note: 'Where the browser can choose an output (Chrome and the desktop app). Device names show once the person has allowed the microphone, which Show device names asks for. Kept in the browser, not in the piece.' },
      { action: 'Pick the buffer the output device is asked for, from the smallest to 2048 frames', where: 'Settings menu, Audio, Buf', tools: ['set_audio_output', 'get_audio_output'], note: 'A buffer is fixed when audio starts. A person\'s click starts the app again at once; the agent\'s choice waits for the next start (Start again, in the same rows), since starting again would end its conversation.' },
      { action: 'Record takes with or without the input\'s effects; let earlier layers fade each pass', where: 'Device strip, Input, Rec and Layers', tools: ['set_input_source'] },
      { action: 'Record the live input onto the field, in time with the loop; on and off while the loop plays', where: 'Header transport, record; F9', tools: ['set_recording'], note: 'The agent starts and stops it; what is recorded is what the person plays. Neither press stops the loop, and a move of the playhead does not end the recording.' },
      { action: 'Read why Record did not start, and go to the Input tab from there', where: 'The note under the record button, after a press with no input to record from', tools: ['set_recording', 'get_live_input', 'show_channel'], note: 'set_recording fails with the same words: what Record needs, what the browser said of the microphone, and what to do about it.' },
      { action: 'Keep everything that was just played as strokes, with nothing armed', where: 'Header transport, Keep; Mod+Shift+C or `; the middle or left pedal', tools: ['keep_played'], note: 'The buffer hears the agent\'s own notes too, so play_notes then keep_played puts them on the field as audio.' },
      { action: 'See what is being played on the field, notes and sound, and press a section to keep it', where: 'Paint field: the dashed ghost of each section; its corner, or anywhere on it with the select tool', tools: ['set_keep_source', 'keep_played'], note: 'set_keep_source without arguments lists the sections drawn; keep_played with at keeps the one at that time.' },
      { action: 'Keep what was just played into the live input, with nothing recording', where: 'Header transport, Keep (set to Played or Input); the dashed ghost of a section on the field', tools: ['keep_played', 'set_keep_source'], note: 'Held beside the keys while the input is on: sections where there was sound above the input\'s own hiss, each a take ("Input 4"). keep_played with at and from "input" keeps one.' },
      { action: 'Choose what Keep listens to: everything played, the keys, the input, all strokes, or the mix', where: 'Header transport, beside Keep', tools: ['set_keep_source'] },
      { action: 'Browse the takes and paint with one', where: 'Browser, Samples, Takes', tools: ['list_sounds', 'set_brush', 'set_layout'], note: 'A take is a sound like any other: add_strokes, set_sound_mix and add_effect work on it.' },
      { action: 'Save a take as a WAV file', where: 'Takes row, ↓', tools: ['save_take'], note: 'The file lands in the person\'s downloads.' },
      { action: 'Delete a take', where: 'Takes row, ×', tools: ['delete_take'], note: 'Cannot be undone; the agent is told to ask first.' },
      person('Connect MIDI keyboards, choose which is listened to, and hold notes with the sustain pedal', 'Device strip, MIDI', 'The browser asks the person for MIDI access, and the keyboard and its pedal are in their hands. The agent plays with note_on and play_notes and holds with the latch (set_play_tools).'),
      { action: 'Turn Key Map or MIDI Map mode on and off, and pick a control in it', where: 'Top bar, Key and MIDI at its right end (in the menu on a small screen); Mod+Shift+K and Mod+M; Esc leaves. In a mode, a click on a boxed control or on a row of the list picks it', tools: ['set_map_mode'], note: 'As in Ableton Live. Shift and a click works a control as usual while a mode is on.' },
      { action: 'Give a button, a marker, or a mixer or device knob a key of the computer keyboard or a controller; take it off; clear all', where: 'In a map mode: pick the control, then press the key or move the controller. Delete, the × on a row and Clear all remove; "1–9 to markers" gives the digits to markers 1 to 9', tools: ['get_map', 'map_control', 'unmap_control'], note: 'The agent maps outright and needs no mode; only the person can move their own controller for a learn. A button is pressed only while it is on the page; markers and the mixer\'s and devices\' controls work from anywhere. A mapped key is no longer a shortcut or a note.' },
      { action: 'Map a controller to one of the workstation\'s fixed controls by name: learn, unmap, clear all', where: 'MIDI Map mode, as any other control', tools: ['get_midi_map', 'map_midi_control', 'unmap_midi_control'], note: 'The reverb, master, keys, clips and input controls, named by id. The agent can also bind a message outright, without learn.' },
      { action: 'Connect and disconnect an Ableton Push 2 or 3, and its screen', where: 'Chain, Keys, Push', tools: ['set_push', 'get_push'], note: 'The first time, the browser asks the person for MIDI, and for the screen they click Connect screen: a browser shows its USB chooser only on a click.' },
      { action: 'Set what the Push pads and display are: notes, chords, the paint field or the performance; the page; the layout, the octave, accent, the beat light; how bright its lights are', where: 'Push block, Pads; the buttons on the Push, and its Setup page', tools: ['set_push'], note: 'pads: "field" shows the piece on the 64 pads, and "perform" its scenes, sounds and cues. The pages are device, mix, stroke, chords, scale, perform, piece, browse, setup, sets and export.' },
      { action: 'Perform the piece from the Push: scenes and cues on the pads and the buttons beside them, the dials and the sounds on the encoders and the touch strip', where: 'The Push, Session pressed twice; Push block, Pads, Perform', tools: ['set_push', 'go_to_scene', 'set_sound_in', 'set_dial', 'play_cue', 'capture_scene', 'edit_scene', 'remove_scene', 'add_cue', 'remove_cue', 'set_perform_options', 'reset_performance'], note: 'set_push with pads and page "perform" lays it out on the device, which is in the person\'s hands. Every press and turn there is one of the performing tools: a pad is set_sound_in at its scene\'s level, Shift and a pad edit_scene, a scene button go_to_scene.' },
      { action: 'See what the Push display shows, and what each of its buttons does right now', where: 'Push block; the Push itself; Learn on the Push for its Help', tools: ['get_push'], note: 'Every button of the device has a job, read back with whether it is lit. Pads, buttons and encoders on the Push do what the tools in this table do, through the same functions (painting, selecting and editing strokes, markers, tempo and length, the browser, Keep, save, export); the device is in the person\'s hands.' },
      { action: 'Export the piece to a file, of one pass of the loop or many', where: 'Header, Export; Mod+Shift+R opens the panel, and again exports', tools: ['export_audio'], note: 'The files land in the person\'s downloads. Many passes are rendered from the piece\'s first, with chance and drift as the seed has them.' },
      { action: 'Choose what an export writes: a WAV, an MP3 or both', where: 'Export panel, Format', tools: ['export_audio'], note: 'The choice is the export\'s own argument; it stays set in the panel.' },
      { action: 'Choose an export\'s shape: a one shot with its tail, a loop that ends on the loop\'s edge, or a fade-out that plays on past the last pass and fades to silence', where: 'Export panel, Shape', tools: ['export_audio'] },
      { action: 'Set how many seconds an export\'s fade-out takes', where: 'Export panel, Fade, with Fade out chosen', tools: ['export_audio'], note: 'fadeSec. The fade starts where the last pass ends, so the file is its passes and the fade long.' },
      { action: 'Choose how an export comes in: as the piece is, the whole of it on one slow fade, or layer by layer', where: 'Export panel, Fade in', tools: ['export_audio'], note: 'fadeIn: off, whole or layers. By layer the back of the field comes in first, then the front, then the middle. A loop has no fade in.' },
      { action: 'Set how many seconds an export takes to come in', where: 'Export panel, Fade in, with Whole piece or By layer chosen', tools: ['export_audio'], note: 'fadeInSec. Never longer than the passes; it adds nothing to the file\'s length.' },
      { action: 'Set how many passes an export holds', where: 'Export panel, Length', tools: ['export_audio'] },
      { action: 'See how far an export is, and how loud the file came out', where: 'Export cell and panel', tools: ['get_state', 'export_audio'], note: 'get_state says whether one is rendering and what the last one measured; the tool returns when the files are written.' },
      person('Play an exported file back, or save it again', 'Export panel, a file\'s Play and Save', 'Listening is the person\'s, and a second download is theirs to ask for. An agent exports again.'),
      { action: 'See the SoundCloud account that is connected, the cover and the text made from the piece, and where its upload is, with the links to the profile and the track', where: 'Status bar, Upload (in the top bar\'s menu on a small screen), which opens the panel; the note in the top bar while an upload runs; in the panel, the account\'s name and the link to the track', tools: ['get_soundcloud'], note: 'The tool returns what the panel shows, both links included. The cover is its variation number: no picture is in a tool\'s answer. Opening the panel is the person\'s view.' },
      person('Connect a SoundCloud account, connect it again when SoundCloud no longer takes the sign-in, and disconnect it', 'Upload panel, Connect, Connect again and Disconnect', 'Connecting is the person approving the app on SoundCloud\'s own page, and the account is theirs to let go of. get_soundcloud says which account is connected, and with waitSec waits for the person to connect one.'),
      { action: 'Write the title, the description and the tags that go up with the track', where: 'Upload panel, Title, Description and Tags', tools: ['set_soundcloud'], note: 'They start as text written from the piece. A field that was set stops following the piece, for a person and an agent alike.' },
      { action: 'Have the model draft the title, the description and the tags', where: 'Upload panel, Draft', tools: ['set_soundcloud'], note: 'With draft. Rails app, signed in, with a model key on the server; otherwise the tool says why and the text stays.' },
      { action: 'Copy the title, the description and the tags as plain text', where: 'Upload panel, Copy', tools: ['get_soundcloud'], note: 'The agent reads the text in the tool\'s answer where the person copies it.' },
      { action: 'Draw another cover from the same piece', where: 'Upload panel, Another', tools: ['set_soundcloud'], note: 'Another steps to the next one. The agent names the variation, so it can also go back to one.' },
      { action: 'Save the cover as a JPEG file', where: 'Upload panel, Download cover', tools: ['set_soundcloud'], note: 'With saveCover. The file lands in the person\'s downloads.' },
      { action: 'Choose who can hear the track: private or public', where: 'Upload panel, Private and Public', tools: ['set_soundcloud'], note: 'The agent can set either for the person. The panel goes back to private after each upload.' },
      { action: 'Pick an exported file to go up as it is, or go back to a new render', where: 'Export panel, a file\'s Upload; Upload panel, Render', tools: ['set_soundcloud'], note: 'With file: wav or mp3 is that file of the last export, and render lets the pick go. A pick is for one upload.' },
      { action: 'Upload the piece to SoundCloud as a private track, with its cover and text', where: 'Upload panel, Upload', tools: ['upload_to_soundcloud'], note: 'What goes up is the picked file, or a render made as the export panel is set. Rails app, signed in, with a SoundCloud account connected.' },
      person('Upload the piece to SoundCloud for anyone to hear', 'Upload panel, Upload publicly while Public is chosen', 'A public track cannot be made private again from here, so publishing is the person\'s own press. The agent\'s upload is always private: upload_to_soundcloud refuses while the panel is set to Public.'),
      { action: 'Send a file that clips to SoundCloud as it is', where: 'Upload panel, Upload anyway', tools: ['upload_to_soundcloud'], note: 'With allowClipping, after a call that stopped on the clip: the same file goes up, without rendering again.' },
      { action: 'Send a failed or cut-off upload again, from the file the server kept', where: 'Upload panel, Send again', tools: ['upload_to_soundcloud'], note: 'With retry, and never by itself. After a cut-off the track may already be on SoundCloud: the tool sends nothing more until the person has looked there, and is then told so with notOnSoundcloud.' },
    ],
  },
]

// The matrix as a document ---------------------------------------------------------

function cell(text: string): string {
  return text.replace(/\|/g, '\\|')
}

/** The matrix as markdown tables, one per part of the app. */
export function coverageMarkdown(): string {
  const groups = COVERAGE.map((group) => {
    const rows = group.rows.map((row) => {
      const tools = row.tools.length > 0 ? row.tools.map((tool) => `\`${tool}\``).join(', ') : 'Person only'
      return `| ${cell(row.action)} | ${cell(row.where)} | ${tools} | ${cell(row.note ?? '')} |`
    })
    return `### ${group.title}\n\n| What a person can do | Where | Agent tool | Note |\n| --- | --- | --- | --- |\n${rows.join('\n')}`
  })
  return groups.join('\n\n')
}

/** Every tool with what it does, by area: the reference half of the document. */
export function toolsMarkdown(
  tools: readonly AgentTool[],
  areas: readonly { id: ToolArea; label: string }[],
): string {
  return areas.map(({ id, label }) => {
    const rows = tools.filter((tool) => tool.area === id).map((tool) => {
      const marks = [
        tool.readOnly ? 'reads only' : '',
        tool.needsAudio ? 'needs audio' : '',
        tool.consequential ? 'cannot be undone' : '',
      ].filter(Boolean)
      return `| \`${tool.name}\` | ${cell(tool.title)} | ${marks.join(', ')} |`
    })
    return `### ${label}\n\n| Tool | What it does | |\n| --- | --- | --- |\n${rows.join('\n')}`
  }).join('\n\n')
}

export function coverageCounts(): { actions: number; byAgent: number; personOnly: number } {
  const rows = COVERAGE.flatMap((group) => group.rows)
  const byAgent = rows.filter((row) => row.tools.length > 0).length
  return { actions: rows.length, byAgent, personOnly: rows.length - byAgent }
}
