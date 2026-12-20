# Blazium Engine Twitch API Module Tests

<p align="center"><img src=".github/readme/card.png" width="100%" alt="Twitch API module tests for Blazium Engine"></p>

**Twitch API:** Twitch's Helix API for channels, chat, clips, channel points, bits and moderation.

Main classes: `TwitchAPI`, `TwitchChatRequests`, `TwitchClipsRequests`.

## Watch it run

<a href="https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-twitchapi-walkthrough.mp4"><img src=".github/readme/results.png" width="100%" alt="The Twitch API tests running on Blazium 0.9.83"></a>

Recorded on 2026-12-19 with the released Blazium 0.9.83 editor for Windows (Godot 4.8 line): **6 tests, 1 checks, none failing.** [Watch the walkthrough](https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-twitchapi-walkthrough.mp4) (27 s). It shows the test files, the code of one test and the real run, with nothing typed by hand.

Run the same tests yourself from this folder. The [Blazium CLI](https://blazium.app/download/cli) downloads the exact editor version and gives you its path, so you test on the same build as the recording:

```bash
blazium-cli install 0.9.83
"$(blazium-cli editors path 0.9.83)" --headless --path . -s run_tests.gd
```

In PowerShell:

```powershell
blazium-cli install 0.9.83
& (blazium-cli editors path 0.9.83) --headless --path . -s run_tests.gd
```

To try another build, install it by version number (`blazium-cli install <version>`) and pass that number to `editors path`. `blazium-cli editors` lists what you have installed.

Read more: [Twitch API on the Blazium blog](https://blazium.app/news/twitchapi-module).

This repository contains Autowork tests that comprehensively validate the
functionality of the integrated C++ Twitch API implementation within
the [Blazium Engine](https://github.com/blazium-games/blazium).

## Running the Tests

To execute the tests in a headless environment, use the following command
structure against your local Blazium Editor executable:

```bash
blazium --headless --path . -s run_tests.gd
```
