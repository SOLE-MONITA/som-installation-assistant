# Som installation assistant

[![Slack](https://img.shields.io/badge/slack-join-blue.svg)](https://som.com/community/join-us-on-slack/)
[![Email](https://img.shields.io/badge/email-join-blue.svg)](https://groups.google.com/forum/#!forum/som)
[![Documentation](https://img.shields.io/badge/docs-view-green.svg)](https://documentation.som.com)
[![Documentation](https://img.shields.io/badge/web-view-green.svg)](https://som.com)
[![Twitter](https://img.shields.io/twitter/follow/som?style=social)](https://twitter.com/som)
[![YouTube](https://img.shields.io/youtube/views/peTSzcAueEc?style=social)](https://www.youtube.com/watch?v=peTSzcAueEc)

## Table of Contents
- [Som installation assistant](#som-installation-assistant)
  - [Table of Contents](#table-of-contents)
  - [Overview](#overview)
  - [Tools](#tools)
  - [User Guide](#user-guide)
    - [Downloads](#downloads)
    - [Build the scripts](#build-the-scripts)
  - [Use Cases](#use-cases)
    - [Common commands](#common-commands)
  - [Options Table](#options-table)
  - [Contribute](#contribute)
  - [Development Guide](#development-guide)
  - [More Information](#more-information)
  - [Authors](#authors)

## Overview

The Som installation Assistant is a tool designed to simplify the deployment of Som. It guides users through the process of installing Som components. Key features include:

- **Guided Installation**: Step-by-step instructions for easy setup.
- **Component Selection**: Install only the Som components you need.
- **System Requirements Check**: Automatically checks if your system meets the necessary requirements.
- **Automated Configuration**: Reduces errors by automating most of the setup.
- **Multi-Platform Support**: Compatible with various Linux distributions like Ubuntu, CentOS, and Debian.

## Tools

The Som installation assistant uses the following tools to enhance security during the installation process:

- **Som password tool**: Securely generate and manage passwords. [Learn more](https://documentation.som.com/current/user-manual/user-administration/password-management.html).
- **Som cert tool**: Manage SSL/TLS certificates for secure communications. [Learn more](https://documentation.som.com/current/user-manual/som-dashboard/certificates.html).



## User Guide

### Downloads
- [Download the Som installation assistant.](https://packages.som.com/5.0/som-install.sh)
- [Download the Som password tool.](https://packages.som.com/5.0/som-passwords-tool.sh)
- [Download the Som cert tool.](https://packages.som.com/5.0/som-certs-tool.sh)

### Build the scripts
As an alternative to downloading, use the `builder.sh` script to build the Som installation assistant and tools:


1. Build the Som installation assistant - `som-install.sh`:
   ```bash
   bash builder.sh -i
   ```

2. Build the Som password tool - `som-passwords-tool.sh`:
   ```bash
   bash builder.sh -p
   ```

3. Build the Som cert tool - `som-certs-tool.sh`:
   ```bash
   bash builder.sh -c
   ```

## Use Cases

Start by downloading the [configuration file](https://packages.som.com/5.0/config.yml) and replace the node names and IP values with the corresponding ones.

> [!NOTE]
> It is not necessary to download the Som password tool and the Som cert tool to use the Som installation assistant. The Som installation assistant has embedded the previous tools.

### Common commands

1. Generate the passwords and certificates. Needs the [configuration file](https://packages.som.com/5.0/config.yml).
   ```bash
   bash som-install.sh -g
   ```
2. Install all central components on the local machine:
   ```bash
   bash som-install.sh -a
   ```

3. Uninstall all central components:
   ```bash
   bash som-install.sh -u
   ```

4. Install the Som indexer specifying the same name as specified in the configuration file:
   ```bash
   bash som-install.sh --som-indexer <NODE_NAME>
   ```

5. Initialize the Som indexer cluster:
   ```bash
   bash som-install.sh --start-cluster
   ```

6. Install the Som server specifying the same name as specified in the configuration file:
   ```bash
   bash som-install.sh --som-server <NODE_NAME>
   ```

7. Install the Som dashboard specifying the same name as specified in the configuration file:
   ```bash
   bash som-install.sh --som-dashboard <NODE_NAME>
   ```

8. Display all options and help:
   ```bash
   bash som-install.sh -h
   ```

## Options Table

All the options for the Som installation assistant are listed in the following table:
| Option | Description |
|---------------------------------------|----------------------------------------|
| `-a`, `--all-in-one`                  | Install and configure Som server, Som indexer, Som dashboard.  |
| `-c`, `--config-file <path-to-config-yml>` | Path to the configuration file used to generate `som-install-files.tar` file containing the files needed for installation. By default, the Som installation assistant will search for a file named `config.yml` in the same path as the script.  |
| `-dw`, `--download-som <deb,rpm>`   | Download all the packages necessary for offline installation. Specify the type of packages to download for offline installation (`rpm`, `deb`).  |
| `-fd`, `--force-install-dashboard`    | Force Som dashboard installation to continue even when it is not capable of connecting to the Som indexer.  |
| `-g`, `--generate-config-files`       | Generate `som-install-files.tar` file containing the files needed for installation from `config.yml`. In distributed deployments, you will need to copy this file to all hosts.  |
| `-h`, `--help`                        | Display this help and exit.  |
| `-i`, `--ignore-check`                | Ignore the check for minimum hardware requirements.  |
| `-o`, `--overwrite`                   | Overwrite previously installed components. This will erase all the existing configuration and data.  |
| `-of`, `--offline-installation`       | Perform an offline installation. This option must be used with `-a`, `-ws`, `-s`, `-wi`, or `-wd`.  |
| `-p`, `--port`                        | Specify the Som web user interface port. Default is the `443` TCP port. Recommended ports are: `8443`, `8444`, `8080`, `8888`, `9000`.  |
| `-s`, `--start-cluster`               | Initialize Som indexer cluster security settings.  |
| `-t`, `--tar <path-to-certs-tar>`     | Path to tar file containing certificate files. By default, the Som installation assistant will search for a file named `som-install-files.tar` in the same path as the script.  |
| `-u`, `--uninstall`                   | Uninstall all Som components. This will erase all the existing configuration and data.  |
| `-v`, `--verbose`                     | Show the complete installation output.  |
| `-V`, `--version`                     | Show the version of the script and Som packages.  |
| `-wd`, `--som-dashboard <dashboard-node-name>`  | Install and configure Som dashboard, used for distributed deployments.  |
| `-wi`, `--som-indexer <indexer-node-name>`      | Install and configure Som indexer, used for distributed deployments.  |
| `-ws`, `--som-server <server-node-name>`        | Install and configure Som manager and Filebeat, used for distributed deployments.  |


## Contribute

If you want to contribute to our repository, please fork our GitHub repository and submit a pull request. Alternatively, you can share ideas through [our users' mailing list](https://groups.google.com/d/forum/som).

## Development Guide

To ensure consistency in development, please follow these guidelines:

- Write functions with a single objective and limited arguments.
- Use libraries selectively (e.g., `install_functions`).
- Main functions should not depend on specific implementations.
- Use descriptive names for variables and functions.
- Use `${var}` instead of `$(var)` and `$(command)` instead of backticks.
- Always quote variables: `"${var}"`.
- Use the `common_logger` function instead of `echo`.
- Check command results with `$?` or `PIPESTATUS`.
- Use timeouts for long commands.
- Ensure all necessary resources are available both online and offline.
- Check command existence with `command -v`.
- Parametrize all package versions.
- Use `| grep -q` instead of `| grep`.
- Use standard `$((..))` instead of old `$[]`.

> [!TIP]
> *Additional check*: Run unit [tests](/tests/unit/README) before preparing a pull request.

Some useful links and acknowledgment:
- [Bash meets solid](https://codewizardly.com/bash-meets-solid/)
- [Shellcheck](https://github.com/koalaman/shellcheck#gallery-of-bad-code)

## More Information

For more detailed instructions and advanced use cases, please refer to the [Som Quickstart Guide](https://documentation.som.com/current/quickstart.html).


## Authors

Som Copyright (C) 2015-2023 Som Inc. (License GPLv2)