unit LofOptions;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, Dialogs, LofSettings, LofStrings;

function EditOptions(ASettings: TOpenFileSettings): Boolean;

implementation

function EditOptions(ASettings: TOpenFileSettings): Boolean;
var
  Dialog: TForm;
  Groups: TMemo;
  Directories: TMemo;
  Recursive: TCheckBox;
  LabelControl: TLabel;
  Button: TButton;
  Names: TStringList;
  I: Integer;
  Valid: Boolean;
begin
  Result:= False;
  Dialog:= TForm.CreateNew(nil);
  try
    Dialog.Caption:= SSettingsTitle;
    Dialog.Position:= poScreenCenter;
    Dialog.SetBounds(0, 0, 680, 510);
    Dialog.Constraints.MinWidth:= 500;
    Dialog.Constraints.MinHeight:= 450;
    LabelControl:= TLabel.Create(Dialog);
    LabelControl.Parent:= Dialog;
    LabelControl.Caption:= SGroups;
    LabelControl.SetBounds(12, 12, 650, 24);
    Groups:= TMemo.Create(Dialog);
    Groups.Parent:= Dialog;
    Groups.SetBounds(12, 38, 650, 150);
    Groups.Anchors:= [akLeft, akTop, akRight];
    Groups.ScrollBars:= ssAutoBoth;
    Groups.Lines.Assign(ASettings.Groups);
    LabelControl:= TLabel.Create(Dialog);
    LabelControl.Parent:= Dialog;
    LabelControl.Caption:= SDirectories;
    LabelControl.SetBounds(12, 204, 650, 24);
    Directories:= TMemo.Create(Dialog);
    Directories.Parent:= Dialog;
    Directories.SetBounds(12, 230, 650, 170);
    Directories.Anchors:= [akLeft, akTop, akRight, akBottom];
    Directories.ScrollBars:= ssAutoBoth;
    Directories.Lines.Assign(ASettings.Directories);
    Recursive:= TCheckBox.Create(Dialog);
    Recursive.Parent:= Dialog;
    Recursive.Caption:= SRecursive;
    Recursive.SetBounds(12, 410, 650, 26);
    Recursive.Anchors:= [akLeft, akRight, akBottom];
    Recursive.Checked:= ASettings.Recursive;
    Button:= TButton.Create(Dialog);
    Button.Parent:= Dialog;
    Button.Caption:= SSave;
    Button.SetBounds(440, 456, 105, 32);
    Button.Anchors:= [akRight, akBottom];
    Button.Default:= True;
    Button.ModalResult:= mrOK;
    Button:= TButton.Create(Dialog);
    Button.Parent:= Dialog;
    Button.Caption:= SCancel;
    Button.SetBounds(557, 456, 105, 32);
    Button.Anchors:= [akRight, akBottom];
    Button.Cancel:= True;
    Button.ModalResult:= mrCancel;
    while Dialog.ShowModal = mrOK do
    begin
      Names:= TStringList.Create;
      try
        Names.CaseSensitive:= False;
        Valid:= Groups.Lines.Count > 0;
        for I:= 0 to Groups.Lines.Count - 1 do
        begin
          if (Trim(Groups.Lines.Names[I]) = '') or (Trim(Groups.Lines.ValueFromIndex[I]) = '') or
            (Names.IndexOf(Trim(Groups.Lines.Names[I])) >= 0) then
            Valid:= False;
          Names.Add(Trim(Groups.Lines.Names[I]));
        end;
      finally
        Names.Free;
      end;
      if not Valid then
      begin
        MessageDlg(SInvalidGroups, mtError, [mbOK], 0);
        Continue;
      end;
      ASettings.Groups.Assign(Groups.Lines);
      ASettings.Directories.Assign(Directories.Lines);
      ASettings.Recursive:= Recursive.Checked;
      Result:= True;
      Break;
    end;
  finally
    Dialog.Free;
  end;
end;

end.
