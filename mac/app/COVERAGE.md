# What `app` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Have this browser keep the session | save_now | yes | The Mac keeps a private recovery copy without a save target. |
| Start a new session: clear the field, the instrument and the effects | new_session | yes |  |
| Save the session to a file on disk, and as another file | save_session_file | yes |  |
| Open a session from a file | open_session_file | yes | The picker and recent files work. |
| Read which sounds of the opened session are silent here, and why | get_state, open_session, open_session_file | part | get_state includes the station's silentSounds and hints for missing devices. The open replies have not been checked for a full list. |
| See how much of the processor the audio engine takes, whether the output dropped out, and how much memory the app holds | get_performance | part | CPU info and get_performance show render load and resident memory. On macOS the tool reported 689.6 MiB against 689.594 MiB from ps. Dropouts, peak load, per-device measurements and helper memory are unavailable. |
| Find where the Mac app is downloaded | get_state | no |  |
| See which version of the app this is, and whether there is a newer one | get_state, set_app_update | no |  |
| Check for a newer version of the app now: look for an update | set_app_update | no |  |
| Have the app look for updates by itself, or only when asked | set_app_update | no |  |
| Be told that there is a newer version of the app, and go to its rows | get_state, set_app_update | no |  |
| Update the app: get the newer version from the page it is downloaded from | set_app_update | no |  |
| Restart to update: quit the app, put the downloaded version in and start it again | set_app_update | no |  |
| See what this Mac allows the app: the microphone and Full Disk Access | get_state, ask_app_permission | no |  |
| Have the Mac ask for the microphone again, or open System Settings where the microphone is allowed | ask_app_permission | no |  |
| Allow the app Full Disk Access, for a folder the Mac does not let the app read: open System Settings there | ask_app_permission | no |  |
| Reopen the app, so that what was allowed in System Settings is the app's: quit it and start it again | ask_app_permission | no |  |
