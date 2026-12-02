unit LofIde;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, LazFileUtils, ProjectIntf, PackageIntf, MacroIntf,
  LazIDEIntf, Controls, LofCore;

procedure CollectProject(AFiles, ASearchRoots, ASourceRoots: TStrings);
function OpenIdeFile(const AFileName: string): Boolean;

implementation

procedure AddSearchPaths(APaths: TStrings; const AValue, ABase: string);
var
  Parts: TStringList;
  Value: string;
  I: Integer;
begin
  Value:= AValue;
  if (IDEMacros <> nil) and not IDEMacros.SubstituteMacros(Value) then
    Exit;
  Parts:= TStringList.Create;
  try
    Parts.StrictDelimiter:= True;
    Parts.Delimiter:= ';';
    Parts.DelimitedText:= Value;
    for I:= 0 to Parts.Count - 1 do
      if Trim(Parts[I]) <> '' then
        AddPath(APaths, CreateAbsolutePath(Trim(Parts[I]), ABase));
  finally
    Parts.Free;
  end;
end;

procedure AddMacroRoot(APaths: TStrings; const AMacro: string);
var
  Value: string;
begin
  Value:= AMacro;
  if (IDEMacros <> nil) and IDEMacros.SubstituteMacros(Value) and
    (Value <> '') and (Pos('$(', Value) = 0) and DirectoryExistsUTF8(Value) then
    AddPath(APaths, Value);
end;

procedure CollectProject(AFiles, ASearchRoots, ASourceRoots: TStrings);
var
  Project: TLazProject;
  Packages: TFPList;
  PackageItem: TIDEPackage;
  I: Integer;
  J: Integer;
  Base: string;
begin
  AddMacroRoot(ASourceRoots, '$(LazarusDir)/lcl');
  AddMacroRoot(ASourceRoots, '$(LazarusDir)/components');
  AddMacroRoot(ASourceRoots, '$(LazarusDir)/packager');
  AddMacroRoot(ASourceRoots, '$(LazarusDir)/ide');
  AddMacroRoot(ASourceRoots, '$(FPCSrcDir)');
  if LazarusIDE = nil then
    Exit;
  Project:= LazarusIDE.ActiveProject;
  if Project = nil then
    Exit;
  Base:= ExtractFilePath(Project.ProjectInfoFile);
  if Base = '' then
    Base:= GetCurrentDirUTF8;
  if Project.ProjectInfoFile <> '' then
    AddPath(AFiles, Project.ProjectInfoFile);
  for I:= 0 to Project.FileCount - 1 do
    if Project.Files[I].Filename <> '' then
      AddPath(AFiles, CreateAbsolutePath(Project.Files[I].Filename, Base));
  AddPath(ASearchRoots, Base);
  AddSearchPaths(ASearchRoots, Project.LazCompilerOptions.GetUnitPath(False), Base);
  AddSearchPaths(ASearchRoots, Project.LazCompilerOptions.GetIncludePath(False), Base);
  AddSearchPaths(ASearchRoots, Project.LazCompilerOptions.GetSrcPath(False), Base);
  if PackageEditingInterface = nil then
    Exit;
  Packages:= nil;
  try
    PackageEditingInterface.GetRequiredPackages(Project, Packages);
    if Packages <> nil then
      for I:= 0 to Packages.Count - 1 do
      begin
        PackageItem:= TIDEPackage(Packages[I]);
        AddPath(ASearchRoots, PackageItem.DirectoryExpanded);
        for J:= 0 to PackageItem.FileCount - 1 do
          if PackageItem.Files[J].Filename <> '' then
            AddPath(ASearchRoots, ExtractFilePath(PackageItem.Files[J].Filename));
      end;
  finally
    Packages.Free;
  end;
end;

function OpenIdeFile(const AFileName: string): Boolean;
begin
  if LazarusIDE = nil then
    Exit(False);
  Result:= LazarusIDE.DoOpenEditorFile(AFileName, -1, -1,
    [ofOnlyIfExists, ofAddToRecent]) = mrOK;
end;

end.
