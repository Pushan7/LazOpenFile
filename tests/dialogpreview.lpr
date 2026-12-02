program DialogPreview;

{$mode objfpc}{$H+}
{$ifdef windows}{$apptype GUI}{$endif}

uses
  Interfaces, Forms, SysUtils, LofDialog, LofSettings;

var
  Settings: TOpenFileSettings;
  Dialog: TOpenFileDialog;

begin
  Application.Initialize;
  Settings:= TOpenFileSettings.Create(ExpandFileName(ExtractFilePath(ParamStr(0)) + 'preview/settings.ini'));
  try
    Settings.Directories.Clear;
    Settings.Directories.Add(ExpandFileName(ExtractFilePath(ParamStr(0)) + '../src'));
    Settings.LastTab:= 1;
    Dialog:= TOpenFileDialog.Create(nil, Settings);
    try
      Dialog.ShowInTaskBar:= stAlways;
      Dialog.ShowModal;
    finally
      Dialog.Free;
    end;
  finally
    Settings.Free;
  end;
end.
