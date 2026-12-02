unit LofScanner;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, LazFileUtils, LofCore;

type
  { The UI polls Finished. The worker never calls or queues UI callbacks. }
  TFileScanner = class(TThread)
  private
    FRoots: TStringList;
    FVisited: TStringList;
    FRecursive: Boolean;
    FFiles: TStringList;
    FErrorText: string;
    procedure ScanDirectory(const ADirectory: string);
  protected
    procedure Execute; override;
  public
    constructor Create(ARoots: TStrings; ARecursive: Boolean);
    destructor Destroy; override;
    property Files: TStringList read FFiles;
    property ErrorText: string read FErrorText;
  end;

implementation

constructor TFileScanner.Create(ARoots: TStrings; ARecursive: Boolean);
begin
  inherited Create(True);
  FreeOnTerminate:= False;
  FRoots:= TStringList.Create;
  FRoots.Assign(ARoots);
  FVisited:= NewPathList;
  FFiles:= NewPathList;
  FRecursive:= ARecursive;
end;

destructor TFileScanner.Destroy;
begin
  Terminate;
  WaitFor;
  FRoots.Free;
  FVisited.Free;
  FFiles.Free;
  inherited Destroy;
end;

procedure TFileScanner.ScanDirectory(const ADirectory: string);
var
  Canonical: string;
  Directory: string;
  Path: string;
  Search: TSearchRec;
begin
  if Terminated then
    Exit;
  Canonical:= ExcludeTrailingPathDelimiter(ExpandFileNameUTF8(TryReadAllLinks(ADirectory)));
  if FVisited.IndexOf(Canonical) >= 0 then
    Exit;
  FVisited.Add(Canonical);
  Directory:= IncludeTrailingPathDelimiter(ADirectory);
  if FindFirstUTF8(Directory + '*', faAnyFile, Search) <> 0 then
    Exit;
  try
    repeat
      if Terminated then
        Exit;
      if (Search.Name = '.') or (Search.Name = '..') then
        Continue;
      Path:= Directory + Search.Name;
      if (Search.Attr and faDirectory) <> 0 then
      begin
        if FRecursive and (Search.Name <> '.git') and (Search.Name <> '.svn') then
          ScanDirectory(Path);
      end
      else
        AddPath(FFiles, Path);
    until FindNextUTF8(Search) <> 0;
  finally
    FindCloseUTF8(Search);
  end;
end;

procedure TFileScanner.Execute;
var
  I: Integer;
begin
  try
    for I:= 0 to FRoots.Count - 1 do
    begin
      if Terminated then
        Exit;
      ScanDirectory(FRoots[I]);
    end;
  except
    on E: Exception do
      FErrorText:= E.Message;
  end;
end;

end.
