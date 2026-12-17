<p align="center"><img src="branding/icon-1024.png" width="128" alt="Headroom icon"></p>

<h1 align="center">Headroom</h1>
<p align="center"><b>Know which AI has room left.</b><br>
Live Claude and ChatGPT limits for every account you use, in your Mac's menu bar.<br>
<a href="https://getheadroom.run">getheadroom.run</a></p>

---

You pay for Claude and ChatGPT, maybe on more than one account. Each has a 5-hour limit and a weekly limit,
and each resets at a different time. Headroom puts all of them in one place and tells you which one to use next.

- **Every account, side by side.** Personal and work Claude accounts, ChatGPT Plus or Pro.
- **Use now.** Picks the account with the most room. When two are close, it picks the one whose week resets
  sooner, because that quota expires first.
- **Pace.** Weekly bars show where even use would put you, so you know when to slow down or spend.
- **Resets you can plan around.** Countdown and exact time for every window.
- **Alerts** at 80% and 95% used, and when a limit you'd nearly used up resets.
- **Menu bar plus a full overview window.** ⌘-Tab to it, ⌘N to add an account, ⌘R to refresh.

## Night shift (experimental)

The **Night** tab in the overview window lists the ideas you keep coming back to, found on your Mac in your
agent sessions, notes, TODO comments and issues. This is the first step toward spending the quota you'd
otherwise lose at reset: later versions will let your coding agents work through these ideas overnight.

It is powered by [sleepytoken](https://github.com/erkamyaman/sleepytoken) by Erkam Yaman (MIT),
bundled in the app as a helper and kept in `engine/sleepytoken`.

## Install

Download `Headroom.zip` from the [latest release](../../releases/latest), unzip it and move **Headroom** to Applications.
The app isn't notarized yet, so the first time, right-click it and choose **Open**.

Or from Terminal:

```bash
cd ~/Downloads && curl -fLO https://github.com/jsuch11/headroom/releases/latest/download/Headroom.zip && unzip -oq Headroom.zip && mv Headroom.app /Applications/ && open /Applications/Headroom.app
```

Requires macOS 14 or later.

## Connect accounts

- **Claude** (Pro, Max, Team): click **+**, open the sign-in page, approve, paste the code back.
  For a second account, paste the sign-in link into a private browser window.
- **ChatGPT** (Plus, Pro): sign in to the Codex CLI once with `codex login`. Headroom reads its limits from there.
  ChatGPT doesn't expose chat message caps, so Headroom shows the Codex 5-hour and weekly limits.

## Privacy

Everything stays on your Mac. Tokens live in your login Keychain, and Headroom only talks to Anthropic and OpenAI.
No analytics, no server of ours.
The Night tab reads your notes and agent sessions on your Mac; if the GitHub CLI (`gh`) is installed,
it also lists your open issues through it.

## Honest caveat

Neither Anthropic nor OpenAI offers an official API for plan limits. Headroom uses the same endpoints that
Claude Code and the Codex CLI use, which can change without notice.

## Build from source

```bash
git submodule update --init
./scripts/build-app.sh --install
```

Needs Xcode or the Command Line Tools, and [Rust](https://rustup.rs) for the night-shift engine. To ship a release, publish a release on GitHub (for example `v0.1.0`): GitHub Actions builds the app
and attaches `Headroom.zip` to it.

MIT licensed.
