unit LofStrings;

{$mode objfpc}{$H+}

interface

resourcestring
  STitle = 'LazOpenFile';
  SCommand = 'Open File (LazOpenFile)...';
  SProject = 'Project';
  SSearchPaths = 'Search Paths';
  SSources = 'Lazarus/FPC Sources';
  SFavorites = 'Favorites';
  SRecent = 'Recent';
  SFilter = 'Filter:';
  SPrefix = 'Match from start';
  SFileName = 'File name';
  SDirectory = 'Directory';
  SOpen = 'Open';
  SCancel = 'Cancel';
  SOptions = 'Options...';
  SRefresh = 'Refresh';
  SAddFavorite = 'Add favorite';
  SRemoveFavorite = 'Remove favorite';
  SClearRecent = 'Clear recent';
  SScanning = 'Scanning...';
  SCount = '%d files';
  SScanError = 'Search error: %s';
  SSettingsTitle = 'LazOpenFile Options';
  SGroups = 'File groups (one Name=*.pas;*.pp entry per line):';
  SDirectories = 'Additional search directories (one absolute path or IDE macro per line):';
  SRecursive = 'Search additional directories recursively';
  SSave = 'Save';
  SInvalidGroups = 'Enter at least one group. Each line must contain a unique name and extensions: Name=*.pas;*.pp';
  SSaveError = 'Could not save LazOpenFile settings: %s';

implementation

end.
