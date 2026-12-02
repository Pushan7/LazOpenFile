unit LofCore;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, LazFileUtils, LazUTF8;

type
  TFileSource = (fsProject, fsSearchPaths, fsSources, fsFavorites, fsRecent);
  TFileLists = array[TFileSource] of TStringList;

function NewPathList: TStringList;
procedure AddPath(AList: TStrings; const APath: string);
function MatchesFile(const AFileName, AQuery, AMasks: string; APrefix: Boolean): Boolean;
procedure TouchRecent(AList: TStrings; const AFileName: string; AMaximum: Integer);

implementation

function NewPathList: TStringList;
begin
  Result:= TStringList.Create;
  Result.CaseSensitive:= {$ifdef windows}False{$else}True{$endif};
  Result.Sorted:= True;
  Result.Duplicates:= dupIgnore;
end;

procedure AddPath(AList: TStrings; const APath: string);
var
  Path: string;
begin
  if Trim(APath) = '' then
    Exit;
  Path:= ExpandFileNameUTF8(APath);
  if AList.IndexOf(Path) < 0 then
    AList.Add(Path);
end;

function MatchesFile(const AFileName, AQuery, AMasks: string; APrefix: Boolean): Boolean;
var
  Name: string;
  Query: string;
  Extension: string;
  Masks: TStringList;
  Mask: string;
  I: Integer;
  Accepted: Boolean;
begin
  Name:= UTF8LowerCase(ExtractFileName(AFileName));
  Query:= UTF8LowerCase(Trim(AQuery));
  if APrefix then
    Result:= Copy(Name, 1, Length(Query)) = Query
  else
    Result:= (Query = '') or (Pos(Query, Name) > 0);
  if not Result then
    Exit;
  Extension:= UTF8LowerCase(ExtractFileExt(Name));
  Masks:= TStringList.Create;
  try
    Masks.StrictDelimiter:= True;
    Masks.Delimiter:= ';';
    Masks.DelimitedText:= UTF8LowerCase(AMasks);
    Accepted:= Masks.Count = 0;
    for I:= 0 to Masks.Count - 1 do
    begin
      Mask:= Trim(Masks[I]);
      if (Mask = '*') or (Mask = '*.*') then
        Accepted:= True
      else
      begin
        if Copy(Mask, 1, 1) = '*' then
          Delete(Mask, 1, 1);
        if (Mask <> '') and (Mask[1] <> '.') then
          Mask:= '.' + Mask;
        if (Mask <> '') and (Mask = Extension) then
          Accepted:= True;
      end;
    end;
    Result:= Accepted;
  finally
    Masks.Free;
  end;
end;

procedure TouchRecent(AList: TStrings; const AFileName: string; AMaximum: Integer);
var
  Index: Integer;
begin
  if (AFileName = '') or (AMaximum <= 0) then
    Exit;
  Index:= AList.IndexOf(AFileName);
  if Index >= 0 then
    AList.Delete(Index);
  AList.Insert(0, AFileName);
  while AList.Count > AMaximum do
    AList.Delete(AList.Count - 1);
end;

end.
