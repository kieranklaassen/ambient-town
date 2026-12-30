# What `plugins` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Plug-ins (desktop app)

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| See the plug-in host, the plug-ins it found, the files that failed and the plug-ins a scan left out | get_plugins | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Scan for plug-ins, or scan again from nothing | scan_plugins | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Try a plug-in again that could not be loaded or was left out | scan_plugins | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Stop a plug-in scan that is running | stop_plugin_scan | part | Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Set the buffer plug-ins run at | set_plugin_buffer | part | The choice is kept, and no plug-in in a piece uses it yet. 256 becomes 512, the least the helper can answer in. Nothing in the window opens the sheet yet: that is the Plug-ins row of the Mix, in `panels`. |
| Use a plug-in as the instrument or as an effect | set_instrument, add_effect, list_devices | no | The helper plays both kinds, and no piece reaches it yet. |
| Open and close a plug-in's own window | open_device_window | no | The helper opens and closes it, and no piece reaches it yet. |
