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

1. It has a templating language (jinja) that can source data from yaml files directly in scripts.
1. There is an initialization hook that enables variables that are available to the whole ecosystem to be set based on OS and machine detection logic.
1. The templating language can source partial files that are potentially only applicable per-machine or per-os-version.
1. The configuration files that are tracked in revision control are stored in a directory private to chezmoi, and thus are not cluttered with runtime
   files that must be `.gitignored`.
1. The tool is idempotent upon the run scripts that dthe user creates to initiate the installation. i.e. A given script is only re-run if it changes
   OR if a file that the script explicitly declares that it cares about changes.

The downside is that management of the configuration file lifecycle now needs to be "gatekept" through the `chezmoi` tool. But since it has useful
features -- akin to basic git commands -- such as checking status, diffing, and merging; it is quite easy and beneficial to use.

sh -c "$(curl -fsLS https://get.chezmoi.io)"
