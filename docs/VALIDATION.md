# Validation

Environment: Windows x64, Lazarus 4.8, FPC 3.2.2.
Target installation: P:/Borland/lazarus64.
Date: 2026-11-23.

Completed:

- Design-time package compiled using the target lazbuild.exe and bundled FPC.
- 26 regression checks passed with range, overflow and assertion checks enabled.
- Filename prefix/substring matching, extension groups and UTF-8 case folding.
- Normalized path deduplication and MRU ordering/limit.
- Settings persistence, including UTF-8 favorites and recent-file order.
- Recursive/nonrecursive scanning, overlapping roots, SCM exclusions,
  cancellation before execution, UTF-8 filenames and missing roots.
- Standalone LCL dialog compiled, opened and visually inspected.
- Substring search reduced eight source files to lofscanner.pas.
- Prefix mode rejected that substring and showed zero files.
- Options opened and applied successfully, triggering a new scan.
- Adding the matching file to Favorites and switching tabs preserved the result.
- Cancel closed the standalone dialog normally.

Not yet verified:

- Installing/rebuilding the user's actual IDE with this package.
- Invoking the registered command and Shift+Alt+O in a running Lazarus IDE.
- Project/package enumeration and opening files in a running Lazarus IDE.
- Linux and macOS compilation and interaction.
- Network filesystem latency, link-cycle fixtures and large-tree performance.
- Translated UI and high-DPI layouts.

The standalone preview does not contain an IDE instance, so it checks the dialog
and custom-directory scan, not IDE project enumeration or file-opening behavior.

Manual acceptance in Lazarus:

1. Install the package and restart the IDE.
2. Open a project using at least one external package and an include directory.
3. Invoke Shift+Alt+O; check Project and Search Paths, then open a unit with Enter.
4. Verify the configured Lazarus/FPC sources appear.
5. Add a favorite and reopen the dialog; open a file through the normal IDE menu
   and verify Recent.
6. Change the shortcut through IDE key mappings.
7. Change projects and use Refresh; verify the new project replaces the old list.
8. Restart the IDE and verify saved options, favorites and recent-file order.
