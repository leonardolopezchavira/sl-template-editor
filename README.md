# SL Template Editor

SL Template Editor is a macOS application. It edits the templates of the **Novation ReMOTE SL and ZeRO SL (MkI)** MIDI controllers.

Novation made the original *ReMOTE ZeRO SL Editor* in 2006. That application is a 32-bit Carbon application. It does not operate on macOS 10.15 or later. SL Template Editor operates on Apple Silicon and Intel Mac computers.

With SL Template Editor, you can:

- Receive templates from the keyboard.
- Change the templates.
- Send the templates back to the keyboard through USB or MIDI.

You can send one template or a full bank of 40 templates.

We found the template format from the code of the original editor. We compared the result with hundreds of real templates, byte for byte. Refer to [`Docs/FORMAT.md`](Docs/FORMAT.md).

## Install the application

You must have macOS 13 or later.

1. Go to the [Releases](https://github.com/leonardolopezchavira/sl-template-editor/releases) page.
2. Download the file `SL-Template-Editor-<version>.dmg` from the latest release.
3. Open the `.dmg` file.
4. Drag **SL Template Editor** to the **Applications** folder.
5. Eject the disk image.

The `.dmg` file also contains the `Templates` folder. Copy this folder to your computer if you want to use the templates.

### Open the application for the first time

The application has an ad-hoc signature. Apple did not notarize it. Thus, macOS stops the application the first time that you open it.

To open the application:

1. Open **SL Template Editor** from the **Applications** folder.
2. When macOS shows a message, click **Done** or **Cancel**.
3. Open **System Settings** > **Privacy & Security**.
4. Find the message about SL Template Editor, then click **Open Anyway**.
5. Enter your password, then click **Open**.

You do this procedure one time only.

If you use Terminal, you can do this procedure with one command:

```sh
xattr -dr com.apple.quarantine "/Applications/SL Template Editor.app"
```

## Build the application from the source code

You must have macOS 13 or later and Xcode. The Xcode Command Line Tools are also sufficient.

1. Clone the repository:

   ```sh
   git clone https://github.com/leonardolopezchavira/sl-template-editor.git
   ```

2. Go to the repository folder:

   ```sh
   cd sl-template-editor
   ```

3. Run the build script:

   ```sh
   ./build.sh
   ```

The script does these steps:

1. It runs the tests.
2. It builds a release binary.
3. It draws the application icon.
4. It makes **SL Template Editor.app** in the parent folder of `sl-template-editor`.

The script signs the application on your computer only. Thus, macOS can ask you to confirm the first time that you open it.

You can change the output of `build.sh` with these environment variables:

| Variable | Default value | Function |
|---|---|---|
| `OUT_DIR` | `..` | The folder for the `.app` bundle. |
| `VERSION` | `1.0` | The version that the application shows. |
| `BUILD_NUMBER` | `1` | The build number of the application. |
| `UNIVERSAL` | `0` | Set to `1` to build one binary for Apple Silicon and Intel. |
| `SKIP_TESTS` | `0` | Set to `1` to build without the tests. |

For development, use `swift run`. You can also open `Package.swift` in Xcode.

### Automatic builds on GitHub

GitHub Actions builds the application with the workflow `.github/workflows/release.yml`.

- Each push to `main` builds a disk image. The disk image is attached to the workflow run as an artifact.
- Each tag that starts with `v` (for example, `v1.0.0`) builds a disk image and publishes a GitHub release with it.
- **Run workflow** on the **Actions** tab, with a release tag, builds a disk image and publishes a GitHub release with it.

To make a new release from the GitHub website:

1. Make sure that all changes are on `main`.
2. Open the **Actions** tab of the repository.
3. Click the **Build and release** workflow.
4. Click **Run workflow**.
5. Type the release tag (for example, `v1.1.0`). The tag must start with `v`.
6. Click the green **Run workflow** button.

To make a new release from Terminal:

1. Make sure that all changes are on `main`.
2. Make a tag for the version:

   ```sh
   git tag v1.1.0
   ```

3. Push the tag to GitHub:

   ```sh
   git push origin v1.1.0
   ```

GitHub then builds the disk image and publishes the release.

## Use the application

### Receive a template from the keyboard

1. On the keyboard, push **Global**.
2. Go up the pages to **Template xx**.
3. Push the button below **Template xx**.

The template shows in the list at its slot number.

### Open a file

SL Template Editor opens these files:

- `.syx` files with one template.
- `.syx` files with a bank of templates.
- Hexadecimal `.txt` dumps.
- The `FactorySettings.blk` file of the original editor.

You can also drag files onto the window.

The application puts single templates into the list in sequence (slot 1, slot 2, slot 3, and so on). To open a file into a specified slot, right-click an empty slot.

### Edit a template

1. Click a control on the surface.
2. Change the fields in the inspector.

The inspector shows the fields for the type of the control. These fields are:

- CC, NRPN, RPN, note, drum note, MMC and SysEx. For SysEx, `DV` is the position of the value.
- Range and display format.
- Button type and step size.
- Pot strategy.
- Channel and port routing.

Open **Template settings** to change the name, the manufacturer and the four keyboard zones.

### Send one template to the keyboard

1. Make sure that **Memory Protect** on the keyboard is off.
2. Click **Send This Template** (⌘U).
3. Make sure that the keyboard shows "Template Dump Received".
4. Push **Write** on the keyboard.

The keyboard keeps the template in temporary memory until you push **Write**. **Write** puts the template into permanent memory.

### Send all templates to the keyboard

Click **Send All**. The keyboard puts each template in the list into its slot. This operation is the same as a bank dump.

### Save templates

- To save the current template as a `.syx` file, push ⌘S.
- To save all templates in the list as a bank, push ⇧⌘S.

## Contents of the repository

| Path | Contents |
|---|---|
| `Sources/SLTemplateKit` | The template codec. The codec edits the raw SysEx message of 4112 bytes. It does not change bytes that it does not know. |
| `Sources/SLTemplateEditor` | The SwiftUI application and the CoreMIDI transfer code. |
| `Tests` | The codec tests. The round-trip tests use the Novation factory templates if these files are near the package. If the files are not there, the tests do not run. We do not supply these files. |
| `Docs/FORMAT.md` | The template format, with a confidence level for each field. |
| `Tools/make_icon.swift` | The script that draws the application icon. `build.sh` runs this script. |
| `Tools/slcodec.py` | The Python reference codec. We used it to find the template format. |
| `Templates/` | Templates that are ready to use, with setup instructions. There are templates for Korg wavestate native, the M-VAVE FM-1 emulator, ASM Hydrasynth (NRPN and CC), Arturia Analog Lab and Arturia MiniFreak. There is also a general MIDI CC Learn template. |
| `Patches/fm1-live-midi-panel.patch` | A patch for the desktop application of [fm1-emu](https://github.com/joakimeriksson/fm1-emu). The patch lets MIDI control the panel of the FM-1. The FM-1 template needs this patch. |
| `.github/workflows/release.yml` | The GitHub Actions workflow that builds the disk image and publishes releases. |

## Limits

- The application shows some global settings, but you cannot edit them. These settings are keyboard octave, velocity, aftertouch and drum-pad options. The application keeps their values.
- The application does not have OS update, VST plug-in import or Automap functions. These functions used Novation software that is no longer available.

## Documentation standard

The documentation of this project uses ASD-STE100 Simplified Technical English.

## Licence

GNU General Public License v3.0. Refer to [`LICENSE`](LICENSE).

This project is not related to Novation or Focusrite. Novation and Focusrite do not approve it. ReMOTE SL and ZeRO SL are trademarks of their owners. This project does not contain Novation software, factory templates or documentation.
