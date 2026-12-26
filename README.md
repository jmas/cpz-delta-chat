# cpz-delta-chat

A Delta Chat client for the **M5Stack CardputerZero**, written in Rust on
**Gh0st SDK v1** and built on the
[Delta Chat core](https://github.com/deltachat/deltachat-core-rust) through
its JSON-RPC server.

Create a chatmail address or sign in with an existing IMAP/SMTP mailbox, join
chats by QR invite, send text and files, edit your profile, switch or add
accounts, and pick color emoji from a grid. Chats show contact and group
pictures from the Delta Chat core, with colored letter tiles when a chat has
no picture. `i` in a chat opens its profile with a large avatar and details. On Gh0st OS it keeps checking for
new messages in the background and posts notifications with a home-screen
unread count. The UI is a normal SDK app: the OS bars, the keys, the menu
on `8` and Help on `Fn+H`. Messages are end-to-end encrypted between Delta
Chat users.

This is an unofficial Delta Chat client.

![the chat list](store/chats.png)
![a chat](store/chat.png)
![the profile](store/profile.png)
![the emoji picker](store/emoji.png)

## How it works

`cpz-delta-chat` is an SDK page. Delta Chat's own core runs beside it as
`deltachat-rpc-server`, a child process that speaks JSON Lines. The app joins
the core's stdout and stdin to the SDK's one poll loop with `cx.watch`, holds
the core's event long-poll, and reaps the child with `cx.adopt`. The app keeps
no threads and no idle timers.

The helper is the static arm64 release of `deltachat-rpc-server` v2.73.0,
pinned by SHA-256 in `scripts/fetch-deltachat-server.sh`. The package installs
both binaries in `/usr/share/APPLaunch/bin/`.

Account data, keys, mail credentials and attachments stay in the app's own
folder under `~/.local/share/gh0st-cpz-delta-chat`. A cache under
`~/.cache/gh0st-cpz-delta-chat` holds opened copies, saved sent attachments
and the local record of outgoing files that the core left waiting after a
partial relay delivery.

## Using it

| Where | Key | Does |
|---|---|---|
| Chats | `Enter` | Open the selected chat |
| Chats | `5`, `n` | New chat: an email address or an invite link |
| Chats | `6`, `g` | New group |
| Chats | `7`, `m` | Mark all chats read |
| Chats | `r` | Reload chats |
| Chats | `i` | Show your invite QR code |
| Invite | `C` (Shift+C) | Copy your invite link to the shared clipboard |
| Chats | `a` | Accounts: switch, add or sign out |
| Chats | `p` | Edit your profile: name and photo |
| Chats | `u` | Toggle autostart at boot and after install |
| Chat | `e` | Pick a color emoji from the grid |
| Chat | `R` (Shift+R) | React to the last message from another user; pick the same emoji again to remove it |
| Chat | `C` (Shift+C) | Pick a message and copy its text to the shared clipboard |
| Emoji | `s` | Search emoji by name; Esc clears |
| Emoji | `s` | Search emoji by name; Esc clears |
| Composing | `Ctrl+E` | Pick a color emoji at the caret |
| Chats | `8` then Account | Show the address and connection state |
| Chat | `Enter` | Write a message |
| Chat | `5`, `w` | Write a message |
| Chat | `7` (single) or `6` (group), `t` | Send a file |
| Chat | `i` | Open the chat profile: larger avatar, address, status and freshness |
| Chat | `o` | Open the chat's Files list |
| Groups | `a` | Add a member by email |
| Files | `Enter` | Open the selected file |
| Files | `s` | Save the selected file |
| Files | `d` | Delete the selected file, after holding 7 |
| Any chat | `Esc` | Back to the chat list |

See the Debian package's installed docs and the `Help` screen for the complete
list. Outgoing bubbles show `sending…`, `sent`, `read` or `not sent`; Files
lists every attachment with its state. Emoji reactions from contacts appear as
chips under the message, with counts and a tint for your own reactions. Press
`R` (Shift+R) to react to the last message from another user with an emoji
from the grid; choosing your current reaction again removes it. `C` (Shift+C)
lists the chat's messages, newest selected; the arrows choose one and Enter
copies its text to the shared clipboard and shows `Message copied`. On the
invite screen, `C` (Shift+C) copies the invite link and shows `Invite link copied`.

## Build

Rust 1.98 or newer, as SDK v1 asks:

```sh
rustup target add aarch64-unknown-linux-musl
cargo build --release --target aarch64-unknown-linux-musl
```

`.cargo/config.toml` links the static musl binary with `rust-lld`, tuned for
the Cortex-A53 without `aes`/`sha2` (the CM0's A53 lacks them).

Fetch the pinned Delta Chat core helper and pack the `.deb` (needs `dpkg-deb`;
on macOS `brew install dpkg`):

```sh
./scripts/fetch-deltachat-server.sh
./build-deb.sh
sudo apt install ./cpz-delta-chat_0.1.0_arm64.deb
```

The package installs the app, `deltachat-rpc-server`, the desktop entry, the
icon, and the Gh0st SDK, Delta Chat core and app licences. The only declared
permission is `network`.

### SDK dependency

The app depends on SDK v1 from `https://github.com/jmas/CardPuterZeroOS`,
branch `cpz-delta-chat-sdk`, which adds the color emoji pack fallback and
rounded tile focus on top of `therezor/CardPuterZeroOS` `sdk-v1`. The
standalone repo keeps its own `Cargo.lock` pinned to the SDK commit it was
built and tested with.

## Builds and releases

`.github/workflows/ci.yml` runs on every push to `main`, every pull request
and on demand. It formats, lints, tests, builds the static arm64 binaries,
packages the `.deb` and uploads it as the `cpz-delta-chat-arm64-deb` artifact.

`.github/workflows/release.yml` runs on a `v*` tag or by manual dispatch. It
checks the version in `Cargo.toml`, `DEBIAN/control` and `app-builder.json`,
runs the tests, builds and packages the `.deb`, writes `SHA256SUMS` and
creates the GitHub Release with both assets.

Cut a release from clean `main` with:

```sh
python3 scripts/release.py 0.1.1 --push
```

A `-suffix` tag such as `v0.1.0-dev.1` is a prerelease.

## Publishing to the store

The store submission uses `app-builder.json` and the `.deb` from the release
workflow. From the repo with the release workflow's `cpz-delta-chat_*_arm64.deb`
downloaded:

```sh
czdev publish --deb cpz-delta-chat_0.1.0_arm64.deb
```

The first release of a new app is reviewed manually: post a short video of
the app launching, operating and exiting on a real CardputerZero in the
submission PR comments.

## Licences

The app is MIT. The Gh0st SDK fonts, icons and code are covered by
`gh0st-app-NOTICES.txt`; the Delta Chat core binary is MPL-2.0, see
`deltachat-core-LICENSE.txt`; Twemoji pictures are CC-BY 4.0, see
`assets/emoji/Twemoji-LICENSE-GRAPHICS.txt`; Noto Emoji is OFL, see
`assets/fonts/NotoEmoji-OFL.txt`. All install in
`/usr/share/doc/cpz-delta-chat/`.
