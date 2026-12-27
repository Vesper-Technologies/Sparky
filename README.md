<p align="center">
  <img src="assets/sparky-hero.png" alt="Sparky" width="100%">
</p>

# Sparky

Sparky is a local-first AI companion with a Discord body and a terminal body. It runs
entirely on your own Windows machine using a GGUF model downloaded from Hugging Face on
first launch, [Unsloth](https://unsloth.ai/), and llama.cpp's `llama-server` backend.
There is no cloud dependency, no account, and no web chat server.

The default model is **LFM3-Omni-2B-BF16**, which supports text, images, audio, and short
video through its `mmproj` files. Sparky adds personality, memory, attachments, web search,
reminders, maths, and text-to-speech around it.

## About this project

Sparky is a personal passion project, not a commercial product. It was created with
substantial AI assistance, including AI-generated code and documentation. It is shared
as-is for fun and experimentation, so expect rough edges, bugs, and the occasional
unfinished idea. No warranty, no support contract, and no claims of production readiness.

## Features

- **Local inference** through Unsloth and `llama-server` (llama.cpp). The model is
  downloaded into `model/` on first launch and then runs entirely on your machine.
- **Discord or terminal** bodies. No browser chat server is included.
- **Personality** defined in [`persona.txt`](persona.txt): curious, chill, a bit nerdy,
  with short lowercase replies and gentle bad puns.
- **Senses:** text and documents (`.txt`, `.md`, `.csv`, `.json`, `.docx`, PDFs), images,
  audio clips, short videos, and public URLs pasted into chat.
- **Memory:** per-person conversations, rolling summaries, cross-chat recall when someone
  starts a new thread, and a personality-filtered memory system that only keeps notes
  Sparky judges useful.
- **Moods:** small temporary AI moods (curious, amused, concerned, quiet, content, chill)
  colour replies without claiming human feelings.
- **Smarter replies:** live Discord message streaming, long-reply splitting, vibe matching,
  exact maths correction, and source links on search answers.
- **Reminders:** natural phrases such as `remind me in 20 minutes to check the oven`.
- **Web search:** DuckDuckGo lookup when asked, with sources. Search only; no code or
  system access is exposed to Discord users.
- **Voice:** opt-in text-to-speech via Windows SAPI. Replies can be sent as WAV attachments.
- **Owner controls:** pause/resume, manual speech, private-thread vs channel reply mode,
  and a one-channel speech lock.
- **Safety defaults:** local model tools disabled, public-URL-only fetching, attachment size
  caps, per-user cooldowns, and owner-only administrative commands.

## Requirements

| Requirement | Notes |
| --- | --- |
| Windows 10/11 | TTS uses Windows `System.Speech`; the rest is Python-based. |
| Python 3.10+ | Tested on Python 3.15; the launcher tries winget if Python is missing. |
| [Unsloth](https://unsloth.ai/) CLI | Provides the `llama-server` / llama.cpp runtime. Auto-installed on Windows if missing. |
| GGUF model + `mmproj` | Downloaded automatically from Hugging Face into `model/` on first launch (~4.4 GB). |
| Discord bot token | Only needed for the Discord body. |
| PowerShell + `System.Speech` | Optional; required only for spoken replies. |
| ffmpeg + ffprobe | Optional; improves short-video understanding. Auto-installed with winget when missing. |
| Network access | For web search, dependency installs and the first-launch model download. |

Python packages are listed in [`requirements.txt`](requirements.txt):

- `discord.py`
- `openai`
- `pypdf` (PDF reading; optional)

The [`start_sparky.bat`](start_sparky.bat) launcher does the setup before Python starts,
with a step progress bar. It checks the Python version, Python packages, the
Unsloth/llama.cpp runtime, the model and `mmproj` files, PowerShell and ffmpeg. Missing
Python packages are installed with `pip`; Unsloth is installed or repaired with its
official Windows installer if missing or broken; ffmpeg is installed with winget if
missing; and the model is downloaded from Hugging Face if absent. Results are recorded in
`settings.json` under `dependencies`. Running `python sparky.py` directly afterwards is fine.

## Quick start

1. Put Sparky's folder somewhere permanent. The first launch downloads the model and
   `mmproj` files into `model/` (~4.4 GB).
2. Let the launcher install Unsloth automatically if it is missing. If that fails,
   install it in PowerShell:
   ```powershell
   irm https://unsloth.ai/install.ps1 | iex
   ```
   Open a new terminal afterwards.
3. Start Sparky by double-clicking [`start_sparky.bat`](start_sparky.bat). The launcher
   installs/checks dependencies with a progress bar, then runs `sparky.py`.
4. Choose **Discord bot** or **Terminal chat**.
5. On the first Discord run, paste the bot token when prompted, then enter your Discord
   user ID (recommended) or username for owner commands. Both are saved to `settings.json`;
   the token can also come from the `DISCORD_TOKEN` environment variable.

### Model files

Sparky downloads its default model from
[`LiquidAI/LFM3-Omni-2B-GGUF`](https://huggingface.co/LiquidAI/LFM3-Omni-2B-GGUF) on first
launch and searches its own folder recursively for `.gguf` files after that. `mmproj` files
are companion files and are skipped when selecting the main model. Downloads support
resume: a cut-off transfer leaves a `.part` file that continues next launch.

Advanced overrides:

```powershell
$env:SPARKY_MODEL_REPO = "LiquidAI/LFM3-Omni-2B-GGUF"
$env:SPARKY_MODEL_FILE = "LFM3-Omni-2B-BF16.gguf"
$env:SPARKY_MMPROJ_FILE = "mmproj-LFM3-Omni-2B-F16.gguf"
```

Expected default files:

```text
model/
├── LFM3-Omni-2B-BF16.gguf
└── mmproj-LFM3-Omni-2B-F16.gguf
```

If you use a different quant, Sparky downloads the matching `mmproj` automatically.

## Discord setup

1. Create an application at the [Discord Developer Portal](https://discord.com/developers/applications).
2. Add a bot, copy its token, and enable **Message Content Intent**.
3. Invite it with the `bot` scope and permissions to:
   - View Channels
   - Send Messages
   - Read Message History
   - Create Private Threads
   - Send Messages in Threads
   - Attach Files
4. The first Discord launch asks for the owner account. Enter your Discord user ID
   (recommended) or username; you can also edit the **Owner** settings manually:
   - `OWNER_ID` in `sparky.py`, and/or
   - `owner_id` or `owner_username` in `settings.json`.

The bot creates a private thread per person by default. Use `!threads off` if you would
rather it reply directly in the channel, or `!channel <channel_id>` to make it speak only
in one channel.

## Commands

| Command | Who | What it does |
| --- | --- | --- |
| `!pause` | Owner | Stops Sparky replying until resumed. |
| `!resume` | Owner | Resumes normal replies. |
| `!say <text>` | Owner | Generates and sends a spoken WAV immediately. |
| `!threads` | Owner | Toggles private-thread mode. |
| `!threads on` | Owner | Creates a private thread for each chat. |
| `!threads off` | Owner | Replies directly in the channel. |
| `!channel <channel_id>` | Owner | Only speaks in that channel; running the same command again or `!channel` clears the lock. |
| `!channel` | Owner | Removes the channel lock and speaks in all channels again. |
| `!voice on` / `!voice off` | Anyone | Enables or disables spoken WAV attachments on replies. |
| `!help` | Anyone | Shows the command list. |

You can also talk normally. Sparky handles these without commands:

- `remind me in 20 minutes to check the oven`
- `search the web for the latest Mars news` or `look up ...`
- `what is 17 * 24?`
- Pasting a public URL for Sparky to read
- Attaching documents, images, audio, or short videos
- In terminal chat, pasting a file path to send it

## Configuration

### `settings.json`

Created automatically. Do not commit this file to a public repository.

| Key | Meaning |
| --- | --- |
| `discord_token` | Bot token, saved after Discord accepts it. |
| `owner_id` | Discord user ID allowed to use owner commands. |
| `owner_username` | Fallback owner username or display name if no `owner_id` is set. |
| `paused` | `true` while Sparky is paused. |
| `voice_enabled` | `true` when spoken replies are enabled. |
| `thread_mode` | `"channel"` means reply in the channel instead of a thread. |
| `allowed_channels` | Optional list of channel IDs where Sparky is allowed to speak. |
| `cooldown_seconds` | Per-user reply cooldown; default `0.8`. |
| `dependencies` | Last launcher check: Python version, package/runtime statuses, model state, timestamp. |

### `persona.txt`

Sparky's personality and voice. Edit it directly; changes apply to new replies without
restarting.

### `memory.json`

Local conversation memory and summaries. It can contain personal chat content; keep it out
of version control and back it up only if you are comfortable storing that data.

## Project layout

```text
sparky/
├── sparky.py                  # Main bot, terminal app and Brain
├── persona.txt               # Sparky's personality
├── requirements.txt          # Python dependencies
├── start_sparky.bat          # Windows one-click launcher
├── uninstall.bat             # Removes Sparky files after confirmation
├── assets/sparky-hero.png    # README hero image
├── settings.json             # Local secrets and settings (do not commit)
├── memory.json               # Local conversation memory (do not commit)
├── reminders.json            # Pending reminders, created on first use
└── model/
    └── *.gguf                # Downloaded on first launch; cached locally
```

## How it works

1. `start_sparky.bat` checks dependencies and downloads the GGUF model into `model/` if missing.
2. It starts `unsloth run`, which launches the llama.cpp `llama-server` runtime.
3. The Discord client or terminal passes messages to `Brain.reply`.
4. `Brain` builds a system prompt from `persona.txt`, surroundings, memory, search results,
   fetched pages, and media, then calls the local OpenAI-compatible endpoint.
5. Replies stream back to Discord, are split at 2,000 characters when needed, and can be
   spoken through Windows SAPI.

The local model endpoint is not exposed as a public web service; the browser chat server
from earlier versions has been removed.

## Limitations

- The default 2B model is small; it can still be wrong or repetitive.
- The first launch downloads about 4.4 GB and can take a while; model loading is also slower
  on CPU.
- Vision and audio need the matching `mmproj` files. Video also needs a working
  `ffmpeg`/`ffprobe` installation for `llama-server`; otherwise it falls back to a note.
- TTS is Windows-only and uses the default `System.Speech` voice.
- Web search uses DuckDuckGo's public HTML page and may break if its markup changes.
- Reminders are Discord-only; terminal chat can chat about them but cannot deliver them.
- This is text-to-speech, not a true Discord voice-channel conversation system.
- Sparky cannot run commands, read arbitrary local files, or use model tools; Discord users
  get chat, search, attachments and reminders only.

## Security

See [`SECURITY.md`](SECURITY.md) for the security model and reporting instructions. In
short: keep `settings.json` and `memory.json` private, use a non-admin account, and only run
model files and dependencies you trust.

## Uninstall

Run [`uninstall.bat`](uninstall.bat). It asks whether to remove everything (including
settings, memory and reminders) or keep your personal data, then requires you to type
`UNINSTALL` to confirm. Both modes remove the downloaded model, Sparky's Python packages
and the Unsloth install; Python itself and ffmpeg are left installed.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `No GGUF model found` | Delete any incomplete `.part` files, check your connection, and let the first-launch download finish. |
| Model download is slow or stops | It resumes automatically next launch; make sure there is enough disk space. |
| `The 'unsloth' command was not found` | Let the automatic installer finish, or install Unsloth manually and open a new terminal. |
| Unsloth errors like `No module named 'unsloth_cli'` | Run `start_sparky.bat`; it detects the broken install, repairs Unsloth, then restart Sparky. |
| Package install fails | Run `python -m pip install -r requirements.txt` manually. |
| `No module named 'openai.resources.chat'` | Run `start_sparky.bat`; it force-reinstalls broken packages, then restart Sparky. |
| Discord rejects the token | Reset the token in the Developer Portal and run again. |
| Images/audio aren't understood | Check the `mmproj` file is present and the model supports it. |
| Voice unavailable | Confirm Windows PowerShell and `System.Speech` are available. |
| Bot doesn't answer in a channel | Mention it, DM it, use its private thread, check `!threads` mode, or check whether `!channel` locked it elsewhere. |

## License

No license file is included. Add one before distributing or accepting contributions.
