# What `plugins` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Plug-ins (desktop app)

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| See the plug-in host, the plug-ins it found, the files that failed and the plug-ins a scan left out | get_plugins | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Scan for plug-ins, or scan again from nothing | scan_plugins | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Try a plug-in again that could not be loaded or was left out | scan_plugins | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Stop a plug-in scan that is running | stop_plugin_scan | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Set the buffer plug-ins run at | set_plugin_buffer | part | Each link uses at least 512 frames and at least one output buffer. The Mix row and playback through the engine are pending. |
| Use a plug-in as the instrument or as an effect | set_instrument, add_effect, list_devices | part | The catalog and helpers follow the piece. Library and Panels own choosing and inserting devices. The engine does not yet use the live or offline links. |
| Open and close a plug-in's own window | open_device_window | part | The tool opens and closes an instance by device or channel. The strip's Edit button belongs to Panels. |

In a scratch Mac app with the save destination fixed and the desk asking for a bounce and a render, the maintainer opened AUReverb2 and Dexed through the agent. Both states from the pinned host survived a save byte for byte. With a helper stopped by SIGSTOP, Save returned in 2.05 seconds and `get_state` answered meanwhile. After SIGKILL the app and the other helper stayed up, and a bounce refused by name. These checks did not exercise sound through `Engine.plug` or the mixer's offline links.
