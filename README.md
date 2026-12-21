# AccessKit Player Package for BrightSign

Library for synchronizing BrightSign to a web server with [AccessKit](accesskit.media)

## Features

- Realtime BrightSign control, including transport controls, volume controls, and window controls
- Automatic BrightSign registration
- Synchronize BrightSigns for multi-channel video displays
- Synchronize accompanying captions and audio to mobile devices with BrightSigns

## Audio outputs

To play the same stereo audio through the 3.5 mm analog jack and HDMI, put an
`audio.json` file alongside `autorun.brs` on the player and restart it.

```json
{
  "mode": "pcm",
  "output": ["analog", "hdmi"]
}
```

For a single output, use a connector name such as `"output": "hdmi"`.
Omit `audio.json` to use the player's default routing. Use `"mode": "compressed"`
for bitstream passthrough to compatible digital outputs, such as HDMI or S/PDIF.

## Releasing

Update the version in `ak.version.json` so the package versions of players can be tracked.

Creating and pushing a tag will automatically build a new release:

```sh
git tag -a vX.Y.Z -m "<descriptive message>"
git push origin <branch> --tags
```

Commits to master will also be built and update the tagged release `latest`.

If file should be excluded from the release, add them to the `exclusions` step of the `release.yml` GitHub Workflows Action.

Additionally, there is a file called `ak.features.json` which should be updated with any features from the official [AccessKit build](https://github.com/access-kit/access-kit) which the BrightSign release can make use of.

## Connecting via SSH

`ssh brightsign@ip`

or 

`ssh -oHostKeyAlgorithms=+ssh-rsa brightsign@ip`

## Local player regression tests

On macOS or Linux using Node 20, run from the repository root:

    npm ci --prefix tests --ignore-scripts
    npm test --prefix tests

The lockfile pins brs 0.45.0. The default test parses syncPlayer.brs and
runs its command, conversion, poll and routing routines. To check a single
change against a separate source file, use for example:

    npm test --prefix tests -- commands /path/to/syncPlayer.brs

The other profiles are poll (also runs commands), routing and parse.
Individual profiles only cover the selected routines. Run the default test
before packaging an integrated build.

The host lacks some device APIs. Tests use Split for Tokenize, a for-each
loop for dictionary enumeration, in-memory writes and mocks for networking,
video and audio connectors. No player connection is made. Confirm boot,
reboot persistence, playback, timing and physical outputs on a spare unit.
