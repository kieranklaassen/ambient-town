# What `plugins` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Plug-ins (desktop app)

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| See the plug-in host, the plug-ins it found, the files that failed and the plug-ins a scan left out | get_plugins | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Scan for plug-ins, or scan again from nothing | scan_plugins | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Try a plug-in again that could not be loaded or was left out | scan_plugins | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Stop a plug-in scan that is running | stop_plugin_scan | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Set the buffer plug-ins run at | set_plugin_buffer | part | Each link uses at least 512 frames and at least one output buffer. The Mix row is pending. |
| Use a plug-in as the instrument or as an effect | set_instrument, add_effect, list_devices | part | Pieces play and export hosted devices. Library still needs to list and select native instruments, and Panels needs to insert effects. |
| Open and close a plug-in's own window | open_device_window | part | The tool opens and closes an instance by device or channel. The strip's Edit button belongs to Panels. |

## What has been checked on a Mac satellite

The app found 40 Apple Audio Units and Dexed 1.1.1. In one piece, a computer key played Dexed while a recorded take ran through AUReverb2. Both shared output buffers carried sound. The agent opened and closed both editors and rendered a two-second preview. Killing the effect left the take playing dry. Killing the instrument silenced its meter while the transport continued. The app named the stopped plug-in and refused to render without it.

In a scratch build with fixed file destinations, the five-second WAV differed with and without AUReverb2. Both states from the pinned host survived a save byte for byte. Dragging Dry/Wet Mix from 25% to 74.7% marked the piece unsaved and reopening the saved piece restored 74.7%. With Dexed suspended, Save returned in 2.05 seconds and `get_state` answered meanwhile. A missing Dexed kept its identifier and saved state.
