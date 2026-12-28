# mksls

[![Build status](https://img.shields.io/github/actions/workflow/status/yanns1/mksls/build_and_test.yml?style=flat-square)](https://github.com/yanns1/mksls/actions/workflows/build_and_test.yml?query=branch%3Amain)
[![Crates.io version](https://img.shields.io/crates/v/mksls?style=flat-square&color=orange)](https://crates.io/crates/mksls)
[![Crates.io downloads](https://img.shields.io/crates/d/mksls?style=flat-square)](https://crates.io/crates/mksls)
[![docs.rs docs](https://img.shields.io/badge/docs-latest-blue?style=flat-square)](https://docs.rs/mksls)
[![License](https://img.shields.io/badge/license-GPL%203.0-blue?style=flat-square)](https://github.com/yanns1/mksls/blob/main/LICENSE)

**mksls** is a command-line utility that creates symbolic links based on
specifications stored in user-defined files (see [Use case](#use-case)).

It supports Unix-like operating systems, such as Linux and macOS, but not Windows.

## Contents

- [Use case](#use-case)
- [Installation](#installation)
- [Usage](#usage)
- [TODO](#todo)

## Use case

I originally created this program to manage my dotfiles.

I keep all the configuration files I want to version-control in a dedicated
directory (in my case, `~/.dotfiles`). This allows me to organize them however
I like, without having to initialize Git repositories in multiple locations or
track a large directory such as `~/.config`, with most of its contents excluded
through `.gitignore`.

The downside is that my configuration files are no longer located where the
corresponding applications expect them to be. That's where symbolic links come
in.

I could create all the symlinks manually, but automating the process has at
least two advantages:

1. **Everything is version-controlled.** You can keep track of where your
   symlinks should be created, so setting up your configuration on another
   machine doesn't require going through the documentation of every application
   you use.
1. **Missing or overwritten symlinks are easy to restore.** A symlink you
   created months ago might accidentally get deleted or overwritten. You may
   only notice when an application stops behaving as expected, and figuring out
   why can be frustrating. Is the symlink still there? Rather than looking up the
   expected configuration file location in the application's documentation and
   checking whether the symlink is still in place, simply run `mksls`. It will
   ensure that the symlink is created, whether it was already there, had been
   deleted, or had been overwritten.

You might wonder:

> Why install yet another program for such a simple task when a little scripting would do the job?

That's a fair point! In fact, my initial inspiration for my current dotfiles
setup was [this article](https://shaky.sh/simple-dotfiles/) by Andrew Burgess.
It includes a [Bash script](https://github.com/andrew8088/dotfiles/blob/main/install/bootstrap.sh)
that does almost everything mksls does, and even a little more.
So, if you'd rather not install another program and prefer a script you can
easily understand and adapt to your needs, go for it!

## Installation

### Download a prebuilt executable

**Prerequisites:** None.

Download the executable for your platform from the
[GitHub Releases page](https://github.com/yanns1/mksls/releases).

### Install from crates.io

**Prerequisites:** Rust and Cargo must be installed.

Run the following command in your terminal:

```bash
cargo install mksls
```

### Build from source

**Prerequisites:** Git, Rust and Cargo

Clone this repository, then run `./install.sh` from its root directory (you may
need to make the script executable first).

The script builds the project using Cargo and copies the resulting executable
at `~/.local/bin/mksls`.

## Usage

The complete documentation is available through `mksls --help`[^1].

```text
Make symlinks specified in files.

This program makes the symlinks specified in files within DIR having the base
FILENAME. A given file contains zero or more symlink specifications, where a
symlink specification is a line with the following format:
    <TARGET_PATH> <SYMLINK_PATH>
Notice the space in between.

There can be multiple spaces, but there needs to be at least one. If a path
contains a space, wrap it in double quotes. For example, if <TARGET_PATH>
contains a space, write this instead:
     "<TARGET_PATH>" <SYMLINK_PATH>
If you have a double quote in one of the paths... Change it!

By default, the program is interactive. If no file is found where a given
symlink is about to be made, the symlink will be made. However, if a file is
found, you will be asked to choose between:
    [s]kip : Don't create the symlink and move on to the next one.
    [S]kip all : [s]kip for the current symlink and all further symlink conflicting with an existing file.
    [b]ackup : Move the existing file in BACKUP_DIR, then make the current symlink.
    [B]ackup all : [b]ackup for the current symlink and all further symlink conflicting with an existing file.
    [o]verwrite : Overwrite the existing file with the symlink (beware data loss!)
    [O]verwrite all : [o]verwrite for the current symlink and all further symlink conflicting with an existing file.
However it can be made uninteractive by using one (and only one) of these options:
    --always-skip (equivalent to always selecting 's')
    --always-backup (equivalent to always selecting 'b')
There is no --always-overwrite for you to not regret it.

For each processed symlink specification, a line with the following format is printed:
    (<action>) <link> -> <target>
where <action> encodes what has been done for that symlink:
    . : Already existed, so has been skipped.
    d : Done. The symlink was successfully created.
    s : There was a conflict between the link and an existing file, and choose to [s]kip.
    b : There was a conflict between the link and an existing file, and choose to [b]ackup.
    o : There was a conflict between the link and an existing file, and choose to [o]verwrite.
(<link> and <target> are respectively the link and target of the symlink specification)

Usage: mksls [OPTIONS] <DIR>

Arguments:
  <DIR>
          The directory in which to scan for files specifying symlinks.

Options:
  -f, --filename <FILENAME>
          The base (name + extension) of the file(s) specifying symlinks to make.

          By default, the name is "sls".
          If one is specified in the config file, it will be used instead.

  -b, --backup-dir <BACKUP_DIR>
          The backup directory in which to store the backed up files during execution.

          By default, it is set to:
              (Linux) $XDG_CONFIG_HOME/mksls/backups/ or .config/mksls/backups/ if $XDG_CONFIG_HOME is not set
              (Mac) $HOME/Library/Application Support/mksls/backups/

      --always-skip
          Always skip the symlinks conflicting with an existing file.

          This makes the program uninteractive.
          Of course, it can't be combined with --always-backup.

      --always-backup
          Always backup the conflicting file before replacing it by the symlink.

          This makes the program uninteractive.
          Of course, it can't be combined with --always-skip.

  -h, --help
          Print help (see a summary with '-h')

  -V, --version
          Print version

Configuration file:
You can provide other default values for the options:
    --filename
    --backup-dir
    --always-skip
    --always-backup
in a TOML configuration file located at:
    (Linux) $XDG_CONFIG_HOME/<project_path> or .config/<project_path> if $XDG_CONFIG_HOME is not set
    (Mac) $HOME/Library/Application Support/<project_path>
where <project_path> is 'mksls/mksls.toml'.

Note:
    - If you didn't write a config file yourself, one with the default values will automatically be written.
    - Paths in the config file should be absolute.
```

[^1]: The full help output is quite detailed. Once you're familiar with the program, you'll probably prefer the shorter summary provided by `mksls -h`.
