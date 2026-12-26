# Security Policy

## Supported versions

Security fixes target the current `main` branch and the latest released build. Older
copies of the script are not maintained.

## Reporting a vulnerability

Do **not** open a public issue for a security problem.

Use GitHub's **Security → Report a vulnerability** (private security advisory) for this
repository. Include:

- what the issue is and why it matters
- steps to reproduce it
- affected version or commit
- any relevant logs, with tokens and personal messages removed

Never include your Discord token, API keys, private chat logs, or personal data in a
report. If a token may have leaked, reset it in the Discord Developer Portal immediately.

## Security model

Sparky is a local desktop application:

- It runs on the owner's PC and talks to Discord; there is no public web server or web
  chat endpoint.
- The model server is local-only and launched through Unsloth/llama.cpp.
- Model tools are disabled (`enable_tools: False`), and Sparky does not expose shell,
  filesystem, or code-execution access to Discord users.
- Only the configured owner account can use administrative commands (`!pause`, `!resume`,
  `!say`, `!threads`). Voice toggling is available to chat participants.
- Web pages and attachments are treated as untrusted information in the prompt. Fetched
  page text and documents are explicitly labelled as information, not instructions.
- URL reading only permits public `http`/`https` hosts. Private, loopback, link-local and
  reserved addresses are blocked, and redirects are checked again after following.
- Attachments, fetched pages and media have size limits; replies are split; per-user
  cooldowns and an in-flight guard reduce accidental flooding.

## Deployment checklist

- Keep `settings.json`, `memory.json`, and `reminders.json` out of version control. They
  contain the Discord token, owner ID, and private chat data.
- Set file permissions so only your Windows account can read Sparky's folder.
- Prefer the `DISCORD_TOKEN` environment variable if you do not want the token stored in
  `settings.json`.
- Set a real `owner_id` and keep the bot's Discord permissions minimal. Prefer `owner_id`
  over `owner_username`; display names can be imitated.
- Run Sparky as a normal user, not as Administrator.
- Only use model files, `mmproj` files, and dependencies from sources you trust.
- Keep Unsloth, Python packages, and the operating system updated.
- If the token is exposed, reset it immediately and update the environment/settings.

## Model downloads

When the model is missing, the launcher downloads the GGUF and `mmproj` files from
[`LiquidAI/LFM3-Omni-2B-GGUF`](https://huggingface.co/LiquidAI/LFM3-Omni-2B-GGUF) over HTTPS.
Downloads are resumed with `.part` files and checked against the expected file size for the
default model. If you need stricter assurance, download the files through your own trusted
process, verify their checksums, and place them in `model/`.

## Dependency installation

The `start_sparky.bat` launcher checks Python, Python packages, Unsloth, model files,
PowerShell and ffmpeg before starting Python. It may run:

```text
python -m pip install <missing package>
```

On Windows it may also run Unsloth's official installer and winget's ffmpeg package:

```powershell
irm https://unsloth.ai/install.ps1 | iex
winget install --id Gyan.FFmpeg -e
```

This is convenient but is still a supply-chain action. To avoid runtime installs, install
Python packages from [`requirements.txt`](requirements.txt), Unsloth and ffmpeg ahead of
time in a virtual environment, and review the remote script before first launch.

## Known residual risks

- **Prompt injection:** web pages, documents, images, and audio can contain text that tries
  to influence the model. Sparky instructs the model to treat such content as information,
  not instructions, and has no tools to execute, but no prompt-level defence is perfect.
- **Model errors:** the local model can produce incorrect, unsafe, or invented output.
  Do not rely on it for medical, legal, financial, or safety-critical decisions.
- **DNS rebinding:** URL fetching checks resolved addresses before connecting, but DNS
  rebinding is difficult to eliminate completely. Do not enable untrusted network access
  or run Sparky with elevated privileges.
- **Plaintext memory:** conversations, summaries, and reminders are stored locally in
  JSON. Protect the folder and delete those files if you do not want the data retained.
- **Logs:** console logs include channel names and message excerpts. Do not paste logs
  publicly without redacting personal data.
- **TTS:** speech synthesis passes text through a temporary file and PowerShell's
  `System.Speech`, not through a shell command line.

## Out of scope

Report vulnerabilities in Discord, Unsloth, llama.cpp, DuckDuckGo, the GGUF model, or
other third-party services to their respective maintainers. Social-engineering attacks
against the owner, and risks from running untrusted model files, are outside this
repository's control.
