# OllamaControl

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Build with: Lazarus](https://img.shields.io/badge/Build_with-Lazarus-blueviolet)](https://www.lazarus-ide.org/)
[![Platform: Windows Linux](https://img.shields.io/badge/Platform-Windows_Linux-yellow)](#)
[![Latest Release](https://img.shields.io/github/v/release/plaintool/ollamacontrol?label=Release)](https://github.com/plaintool/ollamacontrol/releases/latest)

OllamaControl is a lightweight desktop application that provides system tray control over a running [Ollama](https://ollama.com) server. With a single tray icon it can start, stop, monitor and manage local and remote models, and it reports connection state, errors, model additions and removals, and operation outcomes through balloon hints. The application is built on the `OllamaManager` component of the OllamaKit package and stores the Ollama server address and timeouts in a JSON settings file.

![sample1](samples/sample1.png)

## Functionality

### Tray icon

OllamaControl runs as a single desktop application that exposes its functionality through one system tray icon. The tray icon is the main user interface: its tooltip and balloon hints display the current connection state, errors, model additions and removals, and operation outcomes. The application itself handles the tray click events and displays the related balloon hints.

Clicking the tray icon with the left or the right mouse button opens the popup menu. The menu is displayed manually through the tray icon popup menu, so the LCL does not open it on its own.

### Popup menu

The tray popup menu provides the user with direct control over the Ollama server. The menu is assembled dynamically and its content depends on the current connection state.

- **Pull model...** lets the user download a model from the Ollama library by entering its name (for example, `llama3.2`) and starting the pull. While the pull is in progress, the menu displays a disabled entry with a live progress percentage.
- **Keep Alive** opens a submenu with the options `Forever`, `1 hour`, `2 hours` and `3 hours`, which set the keep-alive period for running models.
- **Installed models** shows the models installed on the server. Through subitems the user can start or stop a model, delete it, copy its name to the clipboard, or open detailed information. If a model is currently starting, the menu shows a live loading progress and disables stop/delete.
- **Loading models** shows models that are currently being pulled, with live progress percentages.
- **Server...** opens a dialog that lets the user change the Ollama server address.
- **Connect / Disconnect** enables or disables connection attempts.

Separators are placed between the menu groups, and the visibility of each group can be configured.

### Connection states

The menu reflects the current state of the Ollama server:

- When the server is connected, the pull, keep-alive and model management entries are available.
- While an initial connection is being established, the connect entry turns into a disabled `Connecting...` label.
- When the server is unavailable and no attempt is running, the menu shows `Server unavailable (click to retry)`.

### Operation outcomes and notifications

The application notifies the user about connection state, errors, model additions and removals, and operation outcomes through balloon hints.

### Favorites

The user can mark models as favorites. Favorite models are displayed at the top of the installed models list and are prefixed with a star (`★`). Through the model context menu, the user can add a model to the favorites or remove it from them. The favorites are persisted in the JSON settings file.

![favorites](samples/favorites.png)

### Model groups

The user can organize installed models into groups. Through the model context menu, the user can move a model to a group or remove it from the current group. Models assigned to a group are shown under a group header in the model list.

![grouping](samples/grouping.png)

### Model cloning

The user can clone an installed model. The clone dialog opens with the source model parameters that the user can edit, including the new model name. The clone is created on the server under the new name with the edited parameters. A model can also be copied directly under a new name using the copy operation.

![cloning](samples/cloning.png)

### Model updates

The user can update an installed model to the latest version available on the Ollama server. The update runs in the background and the menu shows live progress with the cancel option. After the update, the manager compares the model digest before and after the operation and reports whether the model was updated or remained unchanged.

### Settings

The user-configurable behavior includes the Ollama server address, keep-alive timeout, context length, thinking mode, timeouts, automatic refresh, menu sections and model state monitoring. The Ollama server address and timeouts are persisted in a JSON settings file.

## Installation

[![latest version](https://img.shields.io/github/v/release/plaintool/ollamacontrol?color=blue&label=Latest%20release&style=for-the-badge)](https://github.com/plaintool/ollamacontrol/releases/latest)

### Windows

Several installer options are available on the releases page:

| Description | Files |
|-------------|-------|
| **User installer (MSI)** — installs the application **for the current user** | `ollamacontrol-x64.msi`<br>`ollamacontrol-x86.msi` |
| **System installer (MSI)** — installs the application **for all users on the system** | `ollamacontrol-x64-allusers.msi`<br>`ollamacontrol-x86-allusers.msi` |
| **Portable version** — saves its settings to `form_settings.json` if it is near the executable; otherwise, in the user directory | `ollamacontrol-x64-portable.zip`<br>`ollamacontrol-x86-portable.zip` |

Download the installer from the [releases page](https://github.com/plaintool/ollamacontrol/releases), run it, and follow the on-screen instructions. After installation, you can launch OllamaControl from the Start menu or from the desktop shortcut.

---

### Linux
### *Debian-like systems (Debian, Ubuntu, etc.)*

Download the appropriate `.deb` package for your system from the [releases page](https://github.com/plaintool/ollamacontrol/releases), or use `wget` directly. An example of using `wget` is provided on the release page.

If you downloaded the package manually, you can also install it via:
```bash
sudo dpkg -i /path/to/ollamacontrol.deb
```
If there are missing dependencies, fix them by running:
```bash
sudo apt-get install -f
```

### Enable System Tray on Debian (GNOME)

1. Install the AppIndicator extension:
```bash
   sudo apt update
   sudo apt install gnome-shell-extension-appindicator
```
2. Log out and log back in to restart the GNOME session.
3. Enable the extension:
```bash
   gnome-extensions enable ubuntu-appindicators@ubuntu.com
```
4. Verify that the extension is enabled:
```bash
   gnome-extensions info ubuntu-appindicators@ubuntu.com
```

The GNOME system tray is now enabled and supports AppIndicator/SNI icons.

### *RPM-based systems (Fedora, RHEL, CentOS, openSUSE, etc.)*

Download the appropriate `.rpm` package for your system, or use `wget` directly. An example of using `wget` is provided on the release page.

If you downloaded the package manually, you can also install it via:
```bash
sudo dnf install /path/to/ollamacontrol.rpm
```
If there are missing dependencies, fix them by running:
```bash
sudo dnf install -y gtk2
```

### Enable System Tray on Fedora (GNOME)

1. Install the AppIndicator extension:

   ```bash
   sudo dnf install gnome-shell-extension-appindicator
   ```

2. Log out and log back in to restart the GNOME session.
3. Enable the extension:

   ```bash
   gnome-extensions enable appindicatorsupport@rgcjonas.gmail.com
   ```

4. Verify that the extension is enabled:

   ```bash
   gnome-extensions info appindicatorsupport@rgcjonas.gmail.com
   ```

The GNOME system tray is now enabled and supports AppIndicator/SNI icons.

## Donate 💖

If you like this application, you can read how to support it [here](https://plaintool.github.io/notetask/donate.htm).

## Licensing

OllamaControl is licensed under the MIT License. See the LICENSE file for details.