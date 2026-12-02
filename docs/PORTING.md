# Porting analysis

## Reference

The source used for analysis is the sibling GExperts SVN checkout. The Open File
unit reports working-copy revision 6158. Checkout was still running during the
initial analysis; the referenced Open File modules and license were available.
No conclusion about the completeness of the rest of the checkout is required.

The main form in GX_OpenFile.pas combines Delphi ToolsAPI integration, file
collection, filtering and UI. GX_OpenFileConfig.pas stores groups of extensions,
custom paths, recent files and command overrides through GExperts configuration.
GX_OpenFileList.pas supplies project lists. GX_GenericUtils.pas provides the
threaded directory scanner. Favorites, shared images, base forms, registry
configuration, drag/drop and MAP readers are further GExperts dependencies.

## Mapping

| GExperts behavior/dependency | LazOpenFile implementation |
| --- | --- |
| Delphi ToolsAPI project enumeration | ProjectIntf, LazarusIDE.ActiveProject |
| Effective Delphi library path | Parsed Lazarus unit/include/source paths and required package file directories |
| VCL/RTL source lists | Configured Lazarus and FPC source trees through IDE macros |
| TFileFindThread | Independent TFileScanner, cancellation and immutable finished results |
| Windows messages and 250 ms filtering blocks | LCL timer, 12 ms filtering slices, virtual list view |
| Application.ProcessMessages during filtering | Timer-driven work without nested message processing |
| GExperts registry configuration | Separate INI file in the active IDE config directory |
| GExperts favorites frame/store | Flat persistent favorites |
| Delphi file-open notifier | Source editor creation notification and successful dialog opens |
| Delphi action overrides | Separate registered IDE command and menu entry |
| Shared forms/images/dzlib helpers | Standard LCL controls with no external package dependency |

## Structure

- lofcore: filename/extension matching, normalized path lists and MRU ordering.
- lofscanner: cancellable background directory enumeration.
- lofsettings: per-IDE persistent settings and default groups.
- lofide: IDE project/package/macros adapter and file opening.
- lofdialog: keyboard navigation, virtual list and background search lifecycle.
- lofoptions: editing and validating group definitions and custom roots.
- lofstrings: UI resource strings.
- lofregister: IDE command, shortcut, menu and recent-file notifications.

Only the UI thread reads IDE objects. It copies paths into each scanner before
starting the worker. Workers never access forms, invoke modal dialogs or queue
UI callbacks. A timer consumes results only after thread completion. A refresh
cancels unfinished workers and discards their results before starting replacements.
The two Search Paths scanners retain separate snapshots, then merge their results.
Changing filters restarts the current filtering slice, so old matches are discarded.

Shutdown terminates and joins workers before freeing data. Cancellation is checked
between filesystem operations; an operating-system call against an unavailable
network location can delay shutdown until that call returns.

## Platform decisions

The package uses UTF-8 Lazarus filesystem helpers. Exact paths are deduplicated
with Windows-insensitive or Unix-sensitive comparison. Name filtering is
case-insensitive on every platform. Directory links are followed and resolved for
the visited-directory set to avoid cycles. NTFS junctions are ordinary project
directories and are not altered by the package.

Linux/macOS support remains provisional until native builds and interactive tests
are performed. In particular, macOS filesystem case behavior and desktop shortcut
assignments need native verification.

## Intentional first-version limits

Custom directories apply to all groups, rather than having a separate list for
each group. Favorites are a flat list. Project groups, Delphi DCU/MAP extraction,
drag/drop and replacing built-in IDE commands are outside this version's scope.
There is no on-disk index or live filesystem watcher. These can be added without
changing the IDE adapter contract.
