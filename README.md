# LazOpenFile

Quick file navigation for **Lazarus 4.8**, inspired by GExperts Open File.

Windows is the primary platform. The implementation uses FPC/LCL APIs and is
intended to be portable; Linux and macOS builds and behavior are not yet verified.

## Install

1. Open lazopenfile.lpk using **Package > Open package file (.lpk)**.
2. Choose **Compile**, then **Use > Install**.
3. Allow Lazarus to rebuild and restart.
4. Use **File > Open File (LazOpenFile)...** or **Shift+Alt+O**.

Change the shortcut in **Tools > Options > Editor > Key mappings**. Look for
Open File (LazOpenFile)... in the File menu command category. The internal command
name is LazOpenFile.Open. Resolve any existing assignment of Shift+Alt+O there.

This is an IDE package; do not add it as a runtime dependency to applications.

## File sources

| Tab | Files |
| --- | --- |
| Project | Files registered in the active project, including its .lpi |
| Search Paths | Project directory; parsed unit, include and source paths; directories of files in required packages; additional directories |
| Lazarus/FPC Sources | Lazarus lcl, components, packager, ide directories and the configured FPC source directory |
| Favorites | Files explicitly added with **Add favorite** |
| Recent | Up to 200 files opened in the source editor while the package is loaded, plus files opened through this dialog |

Project search directories are scanned nonrecursively, matching compiler search
path semantics. Required packages are obtained recursively through the IDE API.
Additional directories and Lazarus/FPC source directories can be scanned
recursively. .git and .svn directories are excluded from recursive scanning.
Missing or inaccessible directories are skipped. Source trees must be installed
and configured in Lazarus for their files to appear.

Type to filter by filename, including the extension, without case sensitivity.
**Match from start** switches between prefix and substring matching.
The file group restricts extensions. Supported entries are `*.pas`, `.pas`, `pas`,
semicolon-separated lists, and `*` / `*.*` for all files.

Use Up/Down from the filter, Enter or double-click to open a file, Escape to
close, and Ctrl+Tab / Ctrl+Shift+Tab to switch tabs. Tab and Shift+Tab navigate
controls. The file opens through Lazarus, which decides whether to show an
editor, designer or project dialog.

## Options and storage

**Options...** edits file groups (Name=*.pas;*.pp, one per line) and additional
directories (one absolute path or IDE macro per line). For example:

~~~text
$(ProjPath)/shared
D:/Libraries/MyLibrary
~~~

Relative paths without an IDE macro are ignored. Group definitions and additional
directories are shared by all projects in the same Lazarus configuration.

Settings, favorites and recent files are saved in:

~~~text
<primary Lazarus config directory>/lazopenfile/settings.ini
~~~

The package remembers the window size, tab, file group and matching mode.
Changes are saved when the dialog closes and on normal IDE shutdown. Cancel
closes the file picker; it does not undo changes to favorites or options.
No files in the current project are changed by configuring the package.

## Build and verify

On Windows, from PowerShell:

~~~powershell
./build.ps1 -LazarusDir 'P:/Borland/lazarus64'
~~~

Use -Compiler <path-to-fpc.exe> if multiple compilers are installed.
Add -Preview to compile build/dialogpreview.exe, a standalone UI preview.
The preview scans this repository's src directory; opening files through
Lazarus is intentionally unavailable in that standalone application.

The script builds the package with an isolated configuration under build/pcp,
then compiles and runs the core regression checks. It does not install the
package into your IDE. Build output and test fixtures are ignored by Git.

For other systems, use the native Lazarus build tool:

~~~sh
lazbuild --lazarusdir=/path/to/lazarus lazopenfile.lpk
~~~

See [validation](docs/VALIDATION.md), [porting analysis](docs/PORTING.md) and
[translation instructions](languages/README.md).

## Scope

The first version provides the core file navigation workflow. It does not
replace Lazarus commands or provide Delphi project groups, DCU/MAP scanning,
a favorites folder tree, fuzzy matching or filesystem watching. Refresh rescans
the current IDE project and configured roots; each dialog starts a new scan.

## Acknowledgments

Many thanks to the GExperts authors and contributors for their outstanding work.
To me, the GExperts Open File expert is the best file navigation tool for Delphi.
LazOpenFile is inspired by its thoughtful design and the convenience it brings
to everyday development.

## License and origin

See [LICENSE](LICENSE) and [NOTICE](NOTICE). The GExperts license is preserved.
This project is independent of the official GExperts distribution.
