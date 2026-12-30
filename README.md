# Lemon Cleaner

A lightweight fork of [Tencent Lemon Cleaner](https://github.com/Tencent/lemon-cleaner) for personal use. It keeps the cleanup and disk analysis tools, runs offline, and has no always-on menu bar icon.

Requires a Mac with Apple silicon running macOS 12 or later.

![Lemon Cleaner showing disk usage, the Scan button, and five cleanup and disk analysis tools](Resource/screenshot.png)

## Build and run

Install Xcode, then run any of these commands from the project root. The repository includes the CocoaPods dependencies. No developer certificate is required.

```sh
make run      # Build and launch the Debug app
make build    # Build the Release app in build/
make install  # Build and launch the Release app
make dmg      # Create build/Lemon-<version>.dmg
```

The version comes from the latest `v*` tag. Pushing a tag such as `v5.3.11` makes CircleCI build the dmg and publish a GitHub release.

Use `make run` for development. It skips the privileged helper and requires no admin password.

On first launch and after a rebuild, the Release app asks for an admin password to install itself in `/Applications` and register `LemonDaemon`. This helper removes files that require root privileges.

## License

LemonDaemon is licensed under [GPL v2](LICENSE_LemonCleaner_LemonDaemon.txt). [GPL v3](LICENSE.txt) applies to the rest of the project unless otherwise noted.
