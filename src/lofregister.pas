unit LofRegister;

{$mode objfpc}{$H+}

interface

procedure Register;

implementation

uses
  Classes, SysUtils, Forms, Dialogs, LCLType, LazFileUtils, Translations,
  IDECommands, MenuIntf, LazIDEIntf, SrcEditorIntf,
  LofCore, LofSettings, LofDialog, LofStrings;

type
  TOpenFileController = class
  private
    FSettings: TOpenFileSettings;
    FShowing: Boolean;
    procedure EditorOpened(ASender: TObject);
    procedure Execute(ASender: TObject);
    procedure SaveSettings;
  public
    constructor Create;
    destructor Destroy; override;
  end;

var
  Controller: TOpenFileController;

constructor TOpenFileController.Create;
var
  Path: string;
  Language: TLanguageID;
begin
  inherited Create;
  Path:= IncludeTrailingPathDelimiter(LazarusIDE.GetPrimaryConfigPath) + 'lazopenfile';
  Language:= GetLanguageID;
  { Optional user translations follow the system locale. }
  TranslateUnitResourceStrings('LofStrings',
    Path + DirectorySeparator + 'languages' + DirectorySeparator + 'lofstrings.%s.po',
    Language.LanguageID, Language.LanguageCode);
  FSettings:= TOpenFileSettings.Create(Path + DirectorySeparator + 'settings.ini');
  if SourceEditorManagerIntf <> nil then
    SourceEditorManagerIntf.RegisterChangeEvent(semEditorCreate, @EditorOpened);
end;

destructor TOpenFileController.Destroy;
begin
  if SourceEditorManagerIntf <> nil then
    SourceEditorManagerIntf.UnRegisterChangeEvent(semEditorCreate, @EditorOpened);
  SaveSettings;
  FSettings.Free;
  inherited Destroy;
end;

procedure TOpenFileController.SaveSettings;
begin
  if FSettings = nil then
    Exit;
  try
    FSettings.Save;
  except
    on E: Exception do
      MessageDlg(Format(SSaveError, [E.Message]), mtError, [mbOK], 0);
  end;
end;

procedure TOpenFileController.EditorOpened(ASender: TObject);
var
  Path: string;
begin
  if not (ASender is TSourceEditorInterface) then
    Exit;
  Path:= TSourceEditorInterface(ASender).FileName;
  if FilenameIsAbsolute(Path) and FileExistsUTF8(Path) then
    TouchRecent(FSettings.Recent, Path, 200);
end;

procedure TOpenFileController.Execute(ASender: TObject);
var
  Dialog: TOpenFileDialog;
begin
  if FShowing then
    Exit;
  FShowing:= True;
  try
    Dialog:= TOpenFileDialog.Create(nil, FSettings);
    try
      Dialog.ShowModal;
    finally
      Dialog.Free;
    end;
    SaveSettings;
  finally
    FShowing:= False;
  end;
end;

procedure Register;
var
  Command: TIDECommand;
  Category: TIDECommandCategory;
begin
  Controller:= TOpenFileController.Create;
  Category:= IDECommandList.FindCategoryByName('FileMenu');
  Command:= RegisterIDECommand(Category, 'LazOpenFile.Open', SCommand,
    VK_O, [ssShift, ssAlt], @Controller.Execute);
  RegisterIDEMenuCommand(itmFileOpenSave, 'LazOpenFileOpen', SCommand, nil, nil, Command);
end;

finalization
  Controller.Free;

end.
