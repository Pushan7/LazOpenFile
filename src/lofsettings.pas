unit LofSettings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, IniFiles, LazFileUtils;

type
  TOpenFileSettings = class
  private
    FFileName: string;
  public
    Favorites: TStringList;
    Recent: TStringList;
    Groups: TStringList;
    Directories: TStringList;
    Recursive: Boolean;
    Prefix: Boolean;
    LastTab: Integer;
    LastGroup: Integer;
    WindowWidth: Integer;
    WindowHeight: Integer;
    constructor Create(const AFileName: string);
    destructor Destroy; override;
    procedure Load;
    procedure Save;
  end;

implementation

constructor TOpenFileSettings.Create(const AFileName: string);
begin
  inherited Create;
  FFileName:= AFileName;
  Favorites:= TStringList.Create;
  Favorites.CaseSensitive:= {$ifdef windows}False{$else}True{$endif};
  Recent:= TStringList.Create;
  Recent.CaseSensitive:= Favorites.CaseSensitive;
  Groups:= TStringList.Create;
  Directories:= TStringList.Create;
  Recursive:= True;
  WindowWidth:= 900;
  WindowHeight:= 600;
  Load;
end;

destructor TOpenFileSettings.Destroy;
begin
  Favorites.Free;
  Recent.Free;
  Groups.Free;
  Directories.Free;
  inherited Destroy;
end;

procedure ReadList(AIni: TCustomIniFile; const ASection: string; AList: TStrings);
var
  I: Integer;
  Count: Integer;
  Value: string;
begin
  AList.Clear;
  Count:= AIni.ReadInteger(ASection, 'Count', 0);
  if Count > 10000 then
    Count:= 10000;
  for I:= 0 to Count - 1 do
  begin
    Value:= AIni.ReadString(ASection, IntToStr(I), '');
    if Value <> '' then
      AList.Add(Value);
  end;
end;

procedure WriteList(AIni: TCustomIniFile; const ASection: string; AList: TStrings);
var
  I: Integer;
begin
  AIni.EraseSection(ASection);
  AIni.WriteInteger(ASection, 'Count', AList.Count);
  for I:= 0 to AList.Count - 1 do
    AIni.WriteString(ASection, IntToStr(I), AList[I]);
end;

procedure TOpenFileSettings.Load;
var
  Ini: TMemIniFile;
begin
  Ini:= TMemIniFile.Create(FFileName);
  try
    ReadList(Ini, 'Favorites', Favorites);
    ReadList(Ini, 'Recent', Recent);
    ReadList(Ini, 'Groups', Groups);
    ReadList(Ini, 'Directories', Directories);
    Recursive:= Ini.ReadBool('Options', 'Recursive', True);
    Prefix:= Ini.ReadBool('Options', 'Prefix', False);
    LastTab:= Ini.ReadInteger('Options', 'Tab', 0);
    LastGroup:= Ini.ReadInteger('Options', 'Group', 0);
    WindowWidth:= Ini.ReadInteger('Window', 'Width', 900);
    WindowHeight:= Ini.ReadInteger('Window', 'Height', 600);
  finally
    Ini.Free;
  end;
  if Groups.Count = 0 then
  begin
    Groups.Add('All files=*');
    Groups.Add('Pascal=*.pas;*.pp;*.p;*.inc;*.lpr;*.dpr');
    Groups.Add('Forms=*.lfm;*.dfm');
    Groups.Add('Projects and packages=*.lpi;*.lpk;*.lpr');
  end;
end;

procedure TOpenFileSettings.Save;
var
  Ini: TMemIniFile;
begin
  if not ForceDirectoriesUTF8(ExtractFileDir(FFileName)) then
    raise Exception.Create('Cannot create settings directory: ' + ExtractFileDir(FFileName));
  Ini:= TMemIniFile.Create(FFileName);
  try
    WriteList(Ini, 'Favorites', Favorites);
    WriteList(Ini, 'Recent', Recent);
    WriteList(Ini, 'Groups', Groups);
    WriteList(Ini, 'Directories', Directories);
    Ini.WriteBool('Options', 'Recursive', Recursive);
    Ini.WriteBool('Options', 'Prefix', Prefix);
    Ini.WriteInteger('Options', 'Tab', LastTab);
    Ini.WriteInteger('Options', 'Group', LastGroup);
    Ini.WriteInteger('Window', 'Width', WindowWidth);
    Ini.WriteInteger('Window', 'Height', WindowHeight);
    Ini.UpdateFile;
  finally
    Ini.Free;
  end;
end;

end.
