program TestCore;

{$mode objfpc}{$H+}
{$codepage utf8}

uses
  {$ifdef unix}cthreads,{$endif}
  Classes, SysUtils, LazFileUtils, LofCore, LofScanner, LofSettings;

const
  UnicodeUnit: UTF8String = 'Модуль';
  UnicodeQuery: UTF8String = 'мод';

var
  Checks: Integer;
  DataDir: string;

procedure Check(ACondition: Boolean; const AMessage: string);
begin
  Inc(Checks);
  if not ACondition then
    raise Exception.Create('FAILED: ' + AMessage);
end;

procedure MakeFile(const AFileName: string);
var
  Stream: TFileStream;
begin
  Stream:= TFileStream.Create(AFileName, fmCreate);
  Stream.Free;
end;

procedure TestFilters;
begin
  Check(MatchesFile('/src/MyUnit.PAS', '', '*', False), 'empty filter');
  Check(MatchesFile('/src/MyUnit.PAS', 'unit', '*.pas;*.pp', False), 'substring and extension');
  Check(not MatchesFile('/src/MyUnit.PAS', 'unit', '*', True), 'prefix rejects substring');
  Check(MatchesFile('/src/MyUnit.PAS', 'MY', '*.pas', True), 'case-insensitive prefix');
  Check(not MatchesFile('/src/MyUnit.PAS', 'src', '*', False), 'filter only filename');
  Check(not MatchesFile('/src/MyUnit.PAS', '', '*.lfm', False), 'extension rejection');
  Check(MatchesFile('/src/MyUnit.PAS', 'myunit.pas', '.pas', True), 'full filename');
  Check(MatchesFile('/src/README', 'read', '*.*', True), 'extensionless file');
  Check(MatchesFile('/src/a.pp', '', 'pas; pp', False), 'bare extensions');
  Check(MatchesFile('/src/' + UnicodeUnit + '.pas', UnicodeQuery, '*', True), 'UTF-8 case folding');
end;

procedure TestLists;
var
  Paths: TStringList;
  Recent: TStringList;
begin
  Paths:= NewPathList;
  Recent:= TStringList.Create;
  try
    AddPath(Paths, DataDir + '/a.pas');
    AddPath(Paths, DataDir + '/./a.pas');
    Check(Paths.Count = 1, 'normalized duplicates');
    AddPath(Paths, '');
    Check(Paths.Count = 1, 'empty path ignored');
    TouchRecent(Recent, 'a', 2);
    TouchRecent(Recent, 'b', 2);
    TouchRecent(Recent, 'a', 2);
    Check((Recent.Count = 2) and (Recent[0] = 'a'), 'MRU reorder');
    TouchRecent(Recent, 'c', 2);
    Check((Recent.Count = 2) and (Recent[1] = 'a'), 'MRU limit');
  finally
    Paths.Free;
    Recent.Free;
  end;
end;

procedure TestSettings;
var
  Settings: TOpenFileSettings;
  FileName: string;
begin
  FileName:= DataDir + '/settings.ini';
  Settings:= TOpenFileSettings.Create(FileName);
  try
    Check(Settings.Groups.Count > 0, 'default groups');
    Settings.Favorites.Clear;
    Settings.Favorites.Add(DataDir + '/' + UnicodeUnit + '.pas');
    Settings.Recent.Clear;
    Settings.Recent.Add('first.pas');
    Settings.Recent.Add('second.pp');
    Settings.Directories.Clear;
    Settings.Directories.Add(DataDir);
    Settings.Prefix:= True;
    Settings.Recursive:= False;
    Settings.LastTab:= 4;
    Settings.Save;
  finally
    Settings.Free;
  end;
  Settings:= TOpenFileSettings.Create(FileName);
  try
    Check(Settings.Favorites[0] = DataDir + '/' + UnicodeUnit + '.pas', 'UTF-8 favorite round trip');
    Check((Settings.Recent.Count = 2) and (Settings.Recent[0] = 'first.pas'), 'MRU order round trip');
    Check(Settings.Directories[0] = DataDir, 'directories round trip');
    Check(Settings.Prefix and not Settings.Recursive and (Settings.LastTab = 4), 'options round trip');
  finally
    Settings.Free;
  end;
end;

procedure TestScan;
var
  Roots: TStringList;
  Scanner: TFileScanner;
begin
  ForceDirectoriesUTF8(DataDir + '/scan/sub');
  ForceDirectoriesUTF8(DataDir + '/scan/.git');
  MakeFile(DataDir + '/scan/a.pas');
  MakeFile(DataDir + '/scan/' + UnicodeUnit + '.pp');
  MakeFile(DataDir + '/scan/sub/b.inc');
  MakeFile(DataDir + '/scan/.git/hidden.pas');
  Roots:= TStringList.Create;
  try
    Roots.Add(DataDir + '/scan');
    Roots.Add(DataDir + '/scan');
    Scanner:= TFileScanner.Create(Roots, False);
    try
      Scanner.Start;
      Scanner.WaitFor;
      Check(Scanner.ErrorText = '', 'nonrecursive scan error');
      Check(Scanner.Files.Count = 2, 'nonrecursive and duplicate roots');
    finally
      Scanner.Free;
    end;
    Roots.Add(DataDir + '/scan/sub');
    Scanner:= TFileScanner.Create(Roots, True);
    try
      Scanner.Start;
      Scanner.WaitFor;
      Check(Scanner.ErrorText = '', 'recursive scan error');
      Check(Scanner.Files.Count = 3, 'recursive overlap and SCM exclusion');
      Check(Scanner.Files.IndexOf(ExpandFileNameUTF8(DataDir + '/scan/' + UnicodeUnit + '.pp')) >= 0, 'UTF-8 filename');
    finally
      Scanner.Free;
    end;
    Scanner:= TFileScanner.Create(Roots, True);
    try
      Scanner.Terminate;
      Scanner.Start;
      Scanner.WaitFor;
      Check(Scanner.Files.Count = 0, 'cancellation before scan');
    finally
      Scanner.Free;
    end;
    Roots.Clear;
    Roots.Add(DataDir + '/does-not-exist');
    Scanner:= TFileScanner.Create(Roots, True);
    try
      Scanner.Start;
      Scanner.WaitFor;
      Check(Scanner.Files.Count = 0, 'missing directory');
    finally
      Scanner.Free;
    end;
  finally
    Roots.Free;
  end;
end;

begin
  try
    if ParamCount <> 1 then
      raise Exception.Create('Usage: testcore <scratch-directory>');
    DataDir:= ExpandFileNameUTF8(ParamStr(1));
    ForceDirectoriesUTF8(DataDir);
    TestFilters;
    TestLists;
    TestSettings;
    TestScan;
    WriteLn('PASS: ', Checks, ' checks');
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.Message);
      Halt(1);
    end;
  end;
end.
