# Chezmoi Dotfile (user configuration) manager

There are myriad approaches for dotfile management that have emerged over the years/decades.

They achieve various objectives at different degrees of capability. Without summarizing the entire historical landscape, my personal requirements
are:
1. Customize application configuration in a standard way (duh)
2. Version control these customizations so that they may be reapplied to new systems and can iterated over time. This requirement, while common, introduces a whole host of issues and related requirements:
    1. Do not clutter top-level home directory with a .git repo.
    1. Related to the above, minimize (ideally eliminate) the need to `.gitignore` swaths of files and directories that necessarily change and do not
       need to be revision controlled.
    1. Install the customizations in a repeatable way.

Since 2014, this guy (Spencer B) relied on a GNU-stow based workflow popularized by Brandon Invergo in ~2013 in tandem with a series of hand-crafted
install shell scripts.

The install scripts present the following problems:
1. They are an amalgamation of dependency installation, GNU stow invocation, and other ad-hoc configuration tweaks.
1. The code is entirely imperative without any clean separation of data from logic from configuration (such as current OS or machine).
1. Attempts to break the files up by function (install, applications, configuration) is half-baked since there are no clean delineations.
1. The idempotency logic either relies on the underlying tool (e.g. apt) or is completely custom.
1. Subtle differences among OS versions are hand-maintained by extracting the incompatible snippet and bifurcating it for the different version
   or machine.

## Chezmoi

The chezmoi utility neatly solves most every situation above.

1. It has a templating language (Go `text/template`) that can source data from yaml files directly in scripts.
1. There is an initialization hook that enables variables that are available to the whole ecosystem to be set based on OS and machine detection logic.
1. The templating language can source partial files that are potentially only applicable per-machine or per-os-version.
1. The configuration files that are tracked in revision control are stored in a directory private to chezmoi, and thus are not cluttered with runtime
   files that must be `.gitignored`.
1. The tool is idempotent upon the run scripts that the user creates to initiate the installation. i.e. A given script is only re-run if it changes
   OR if a file that the script explicitly declares that it cares about changes.

The downside is that management of the configuration file lifecycle now needs to be "gatekept" through the `chezmoi` tool. But since it has useful
features -- akin to basic git commands -- such as checking status, diffing, and merging; it is quite easy and beneficial to use.

## Bootstrapping a new machine

```sh
sh -c "$(curl -fsLS https://get.chezmoi.io)"
chezmoi init --apply git@github.com:scrolld-scharle/dotfiles.git
```

`init` prompts for an email address, which becomes `~/.config/git/config`'s `user.email` and, with the domain stripped, its `user.name`. Files are deployed in
chezmoi's `symlink` mode, so `~/.bashrc` and friends are links back into the source directory and can be edited in place.

## Supported platforms

macOS and Ubuntu (22.04 and 24.04). Everything OS-specific branches on the `os`, `os_distro`, and `distro_ver` variables computed in
`.chezmoi.yaml.tmpl`.

Package installation is data-driven. macOS reads `.chezmoidata/brew_macos.yaml` and pipes it through `brew bundle`; Ubuntu reads
`.chezmoidata/debs_ubuntu_common.yaml` plus the per-version `debs_ubuntu_<ver>.yaml` and installs with `nala`. Adding a package means editing yaml,
not a script. Supporting a new Ubuntu means adding one more data file.

## Layout

| Path | Contents |
| --- | --- |
| `.chezmoiscripts/` | Thin per-OS wrappers. Each one is a template guard that `include`s a real script from `install/`. |
| `install/` | The actual install/configure scripts. `.chezmoiignore`d so they are never deployed as dotfiles, only inlined by the wrappers. |
| `.chezmoidata/` | Package lists (brew formulae/casks, debs by Ubuntu version). |
| `.chezmoiexternal.toml` | Artifacts fetched from upstream: Chrome managed policies, and on Linux gdb-dashboard, the JetBrainsMono Nerd Font, and starship. |
| `vendor-externals.sh` | Builds an offline bundle of those externals (see below). `.chezmoiignore`d; its `vendor/` output and archive are git-ignored. |
| `etc/` | Files copied into `/etc` by the install scripts, not deployed to `$HOME`. |
| `test/` | The Tart VM harness. Also `.chezmoiignore`d. |

The wrapper/`install` split exists so the scripts stay executable and lintable on their own, while chezmoi still sees a single template whose hash
governs when it re-runs. Editing a script under `install/` -- even a comment -- changes that hash and requeues the script.

## Offline externals

`.chezmoiexternal.toml` pulls files from the internet at apply time. For offline installation, they can be vendored.

`vendor-externals.sh` downloads the offline-capable externals for every supported platform into `vendor/{linux,macos}/` and packs them into
`vendor.tar.gz`.

```sh
./vendor-externals.sh                      # both platforms
./vendor-externals.sh --no-macos           # narrow the set (also --no-linux)
./vendor-externals.sh --dry-run            # print the plan, fetch nothing
```

Ship the archive to the target, extract it into the chezmoi source directory, and the `file://` fallbacks resolve. The fetched `vendor/` tree and the
archive are git-ignored and `.chezmoiignore`d, so only the script itself is tracked.

## Testing changes

`test/dotloop` runs the bootstrap end-to-end in disposable [Tart](https://tart.run) VMs on Apple Silicon, for both macOS and Ubuntu guests. Build a
stopped golden checkpoint once per target, then clone throwaway trials off it in seconds:

```sh
test/dotloop provision-golden macos        # once per target, or after a base-image bump
test/dotloop trial macos                   # clone, boot, stream this repo in, chezmoi init --apply
test/dotloop apply trial-macos             # fast inner loop: re-sync and re-apply, no re-clone
test/dotloop clean                         # delete all trial VMs
```

`test/dotloop help` lists the remaining commands (`exec`, `shell`, `ip`, `list`, `stop`, `rm`) and the supported targets. Pass `--graphics` to
`trial` to open the VM display and watch UI changes land live.
