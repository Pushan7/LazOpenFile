unit LofDialog;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, ComCtrls, ExtCtrls, Dialogs,
  LCLType, Graphics, LazFileUtils, LofCore, LofScanner, LofSettings, LofStrings,
  LofIde, LofOptions, MacroIntf;

type
  TOpenFileDialog = class(TForm)
  private
    FSettings: TOpenFileSettings;
    FFiles: TFileLists;
    FSearchRoots: TStringList;
    FCustomRoots: TStringList;
    FSourceRoots: TStringList;
    FScanners: array[0..2] of TFileScanner;
    FRestart: array[0..2] of Boolean;
    FProcessed: array[0..2] of Boolean;
    FSearchFiles: array[0..1] of TStringList;
    FMatches: TStringList;
    FFilterIndex: Integer;
    FFiltering: Boolean;
    FQuery: string;
    FMasks: string;
    FFilterPrefix: Boolean;
    FFilter: TEdit;
    FGroups: TComboBox;
    FPrefix: TCheckBox;
    FTabs: TTabControl;
    FList: TListView;
    FStatus: TLabel;
    FTimer: TTimer;
    procedure Tick(ASender: TObject);
    procedure FilterChanged(ASender: TObject);
    procedure TabChanged(ASender: TObject);
    procedure ListData(ASender: TObject; AItem: TListItem);
    procedure OpenSelected(ASender: TObject);
    procedure AddFavorite(ASender: TObject);
    procedure RemoveFavorite(ASender: TObject);
    procedure ClearRecent(ASender: TObject);
    procedure OptionsClick(ASender: TObject);
    procedure RefreshClick(ASender: TObject);
    procedure FormKey(ASender: TObject; var AKey: Word; AShift: TShiftState);
    procedure LoadGroups;
    procedure RefreshSources;
    function CurrentSource: TFileSource;
    function SelectedPath: string;
    procedure StartScanner(AIndex: Integer);
    procedure RequestScan(AIndex: Integer);
    procedure UpdateStatus;
  public
    constructor Create(AOwner: TComponent; ASettings: TOpenFileSettings); reintroduce;
    destructor Destroy; override;
  end;

implementation

constructor TOpenFileDialog.Create(AOwner: TComponent; ASettings: TOpenFileSettings);
var
  Source: TFileSource;
  TopPanel: TPanel;
  BottomPanel: TPanel;
  Toolbar: TPanel;
  StatusPanel: TPanel;
  Button: TButton;
  I: Integer;
  Captions: array[0..5] of string;
  Handlers: array[0..5] of TNotifyEvent;
begin
  inherited CreateNew(AOwner);
  FSettings:= ASettings;
  for Source:= Low(TFileSource) to High(TFileSource) do
    FFiles[Source]:= NewPathList;
  FFiles[fsRecent].Sorted:= False;
  FSearchRoots:= NewPathList;
  FCustomRoots:= NewPathList;
  FSourceRoots:= NewPathList;
  FMatches:= TStringList.Create;
  for I:= 0 to 1 do
    FSearchFiles[I]:= NewPathList;
  Caption:= STitle;
  Position:= poScreenCenter;
  Width:= ASettings.WindowWidth;
  Height:= ASettings.WindowHeight;
  Constraints.MinWidth:= 820;
  Constraints.MinHeight:= 400;
  KeyPreview:= True;
  OnKeyDown:= @FormKey;
  TopPanel:= TPanel.Create(Self);
  TopPanel.Parent:= Self;
  TopPanel.Align:= alTop;
  TopPanel.Height:= 52;
  TopPanel.BevelOuter:= bvNone;
  FFilter:= TEdit.Create(Self);
  FFilter.Parent:= TopPanel;
  FFilter.SetBounds(12, 13, 340, 28);
  FFilter.TextHint:= SFilter;
  FFilter.OnChange:= @FilterChanged;
  FGroups:= TComboBox.Create(Self);
  FGroups.Parent:= TopPanel;
  FGroups.Style:= csDropDownList;
  FGroups.SetBounds(364, 13, 220, 28);
  FGroups.OnChange:= @FilterChanged;
  FPrefix:= TCheckBox.Create(Self);
  FPrefix.Parent:= TopPanel;
  FPrefix.Caption:= SPrefix;
  FPrefix.SetBounds(596, 13, 170, 28);
  FPrefix.Checked:= ASettings.Prefix;
  FPrefix.OnChange:= @FilterChanged;
  FTabs:= TTabControl.Create(Self);
  FTabs.Parent:= Self;
  FTabs.Align:= alClient;
  FTabs.Tabs.Add(SProject);
  FTabs.Tabs.Add(SSearchPaths);
  FTabs.Tabs.Add(SSources);
  FTabs.Tabs.Add(SFavorites);
  FTabs.Tabs.Add(SRecent);
  FTabs.TabIndex:= 0;
  FTabs.OnChange:= @TabChanged;
  FList:= TListView.Create(Self);
  FList.Parent:= FTabs;
  FList.Align:= alClient;
  FList.ViewStyle:= vsReport;
  FList.ReadOnly:= True;
  FList.RowSelect:= True;
  FList.HideSelection:= False;
  FList.OwnerData:= True;
  FList.OnData:= @ListData;
  FList.OnDblClick:= @OpenSelected;
  with FList.Columns.Add do
  begin
    Caption:= SFileName;
    Width:= 240;
  end;
  with FList.Columns.Add do
  begin
    Caption:= SDirectory;
    Width:= 570;
  end;
  BottomPanel:= TPanel.Create(Self);
  BottomPanel.Parent:= Self;
  BottomPanel.Align:= alBottom;
  BottomPanel.Height:= 92;
  BottomPanel.BevelOuter:= bvNone;
  Toolbar:= TPanel.Create(Self);
  Toolbar.Parent:= BottomPanel;
  Toolbar.Align:= alTop;
  Toolbar.Height:= 38;
  Toolbar.BevelOuter:= bvNone;
  Captions[0]:= SRefresh;
  Captions[1]:= SOptions;
  Captions[2]:= SAddFavorite;
  Captions[3]:= SRemoveFavorite;
  Captions[4]:= SClearRecent;
  Captions[5]:= SOpen;
  Handlers[0]:= @RefreshClick;
  Handlers[1]:= @OptionsClick;
  Handlers[2]:= @AddFavorite;
  Handlers[3]:= @RemoveFavorite;
  Handlers[4]:= @ClearRecent;
  Handlers[5]:= @OpenSelected;
  for I:= 0 to 5 do
  begin
    Button:= TButton.Create(Self);
    Button.Parent:= Toolbar;
    Button.SetBounds(8 + I * 121, 4, 116, 30);
    Button.Caption:= Captions[I];
    Button.OnClick:= Handlers[I];
  end;
  StatusPanel:= TPanel.Create(Self);
  StatusPanel.Parent:= BottomPanel;
  StatusPanel.Align:= alClient;
  StatusPanel.BorderSpacing.Around:= 8;
  StatusPanel.BevelOuter:= bvNone;
  Button:= TButton.Create(Self);
  Button.Parent:= StatusPanel;
  Button.Align:= alRight;
  Button.Width:= 110;

  Button.Caption:= SCancel;
  Button.ModalResult:= mrCancel;
  Button.Cancel:= True;
  FStatus:= TLabel.Create(Self);
  FStatus.Parent:= StatusPanel;
  FStatus.Align:= alClient;
  FStatus.Layout:= tlCenter;
  FStatus.AutoSize:= False;

  FTimer:= TTimer.Create(Self);
  FTimer.Interval:= 30;
  FTimer.OnTimer:= @Tick;
  LoadGroups;
  RefreshSources;
  if (ASettings.LastTab >= 0) and (ASettings.LastTab < FTabs.Tabs.Count) then
    FTabs.TabIndex:= ASettings.LastTab;
  FilterChanged(nil);
  ActiveControl:= FFilter;
end;

destructor TOpenFileDialog.Destroy;
var
  I: Integer;
  Source: TFileSource;
begin
  if FTimer <> nil then
    FTimer.Enabled:= False;
  for I:= 0 to 2 do
    if FScanners[I] <> nil then
      FScanners[I].Terminate;
  for I:= 0 to 2 do
    FreeAndNil(FScanners[I]);
  if (FSettings <> nil) and (FTabs <> nil) and (FGroups <> nil) and (FPrefix <> nil) then
  begin
    FSettings.LastTab:= FTabs.TabIndex;
    FSettings.LastGroup:= FGroups.ItemIndex;
    FSettings.Prefix:= FPrefix.Checked;
    FSettings.WindowWidth:= Width;
    FSettings.WindowHeight:= Height;
  end;
  if FList <> nil then
    FList.OnData:= nil;
  if FTabs <> nil then
    FTabs.OnChange:= nil;
  if FFilter <> nil then
    FFilter.OnChange:= nil;
  if FGroups <> nil then
    FGroups.OnChange:= nil;
  if FPrefix <> nil then
    FPrefix.OnChange:= nil;
  for Source:= Low(TFileSource) to High(TFileSource) do
    FFiles[Source].Free;
  FSearchRoots.Free;
  FCustomRoots.Free;
  FSourceRoots.Free;
  FMatches.Free;
  for I:= 0 to 1 do
    FSearchFiles[I].Free;
  inherited Destroy;
end;

function TOpenFileDialog.CurrentSource: TFileSource;
begin
  Result:= TFileSource(FTabs.TabIndex);
end;

procedure TOpenFileDialog.LoadGroups;
var
  I: Integer;
begin
  FGroups.Items.Clear;
  for I:= 0 to FSettings.Groups.Count - 1 do
    FGroups.Items.Add(FSettings.Groups.Names[I]);
  if (FSettings.LastGroup >= 0) and (FSettings.LastGroup < FGroups.Items.Count) then
    FGroups.ItemIndex:= FSettings.LastGroup
  else
    FGroups.ItemIndex:= 0;
end;

procedure TOpenFileDialog.RefreshSources;
var
  I: Integer;
  Path: string;
begin
  FFiles[fsProject].Clear;
  FSearchRoots.Clear;
  FSourceRoots.Clear;
  FCustomRoots.Clear;
  CollectProject(FFiles[fsProject], FSearchRoots, FSourceRoots);
  for I:= 0 to FSettings.Directories.Count - 1 do
  begin
    Path:= Trim(FSettings.Directories[I]);
    if (Path <> '') and ((IDEMacros = nil) or IDEMacros.SubstituteMacros(Path)) and
      FilenameIsAbsolute(Path) then
      AddPath(FCustomRoots, Path);
  end;
  for I:= 0 to 2 do
    RequestScan(I);
end;

procedure TOpenFileDialog.StartScanner(AIndex: Integer);
begin
  FRestart[AIndex]:= False;
  FProcessed[AIndex]:= False;
  case AIndex of
    0: FScanners[AIndex]:= TFileScanner.Create(FSearchRoots, False);
    1: FScanners[AIndex]:= TFileScanner.Create(FCustomRoots, FSettings.Recursive);
    2: FScanners[AIndex]:= TFileScanner.Create(FSourceRoots, True);
  end;
  FScanners[AIndex].Start;
end;

procedure TOpenFileDialog.RequestScan(AIndex: Integer);
begin
  if (FScanners[AIndex] <> nil) and FProcessed[AIndex] then
    FreeAndNil(FScanners[AIndex]);
  if FScanners[AIndex] = nil then
    StartScanner(AIndex)
  else
  begin
    FRestart[AIndex]:= True;
    FScanners[AIndex].Terminate;
  end;
end;

procedure TOpenFileDialog.FilterChanged(ASender: TObject);
begin
  if FList = nil then
    Exit;
  FFiltering:= True;
  FFilterIndex:= 0;
  FList.Items.Count:= 0;
  FMatches.Clear;
  FQuery:= FFilter.Text;
  FFilterPrefix:= FPrefix.Checked;
  FMasks:= '*';
  if FGroups.ItemIndex >= 0 then
    FMasks:= FSettings.Groups.ValueFromIndex[FGroups.ItemIndex];
  FFiles[fsFavorites].Assign(FSettings.Favorites);
  FFiles[fsRecent].Assign(FSettings.Recent);
  UpdateStatus;
end;

procedure TOpenFileDialog.TabChanged(ASender: TObject);
begin
  FilterChanged(nil);
end;

procedure TOpenFileDialog.UpdateStatus;
var
  I: Integer;
begin
  FStatus.Caption:= Format(SCount, [FMatches.Count]);
  for I:= 0 to 2 do
    if (FScanners[I] <> nil) and not FProcessed[I] then
    begin
      FStatus.Caption:= FStatus.Caption + ' — ' + SScanning;
      Break;
    end;
end;

procedure TOpenFileDialog.Tick(ASender: TObject);
var
  I: Integer;
  Started: QWord;
  Files: TStringList;
  SnapshotChanged: Boolean;
begin
  SnapshotChanged:= False;
  for I:= 0 to 2 do
    if (FScanners[I] <> nil) and not FProcessed[I] and FScanners[I].Finished then
    begin
      if not FRestart[I] then
      begin
        FProcessed[I]:= True;
        if I = 2 then
        begin
          FFiles[fsSources].Assign(FScanners[I].Files);
          SnapshotChanged:= SnapshotChanged or (CurrentSource = fsSources);
        end
        else
        begin
          FSearchFiles[I].Assign(FScanners[I].Files);
          FFiles[fsSearchPaths].Clear;
          FFiles[fsSearchPaths].AddStrings(FSearchFiles[0]);
          FFiles[fsSearchPaths].AddStrings(FSearchFiles[1]);
          SnapshotChanged:= SnapshotChanged or (CurrentSource = fsSearchPaths);
        end;
        if FScanners[I].ErrorText <> '' then
        begin
          FStatus.Hint:= Format(SScanError, [FScanners[I].ErrorText]);
          FStatus.ShowHint:= True;
        end;
      end
      else
      begin
        FreeAndNil(FScanners[I]);
        StartScanner(I);
      end;
    end;
  if SnapshotChanged then
    FilterChanged(nil);
  if FFiltering then
  begin
    Files:= FFiles[CurrentSource];
    Started:= GetTickCount64;
    while FFilterIndex < Files.Count do
    begin
      if MatchesFile(Files[FFilterIndex], FQuery, FMasks, FFilterPrefix) then
        FMatches.Add(Files[FFilterIndex]);
      Inc(FFilterIndex);
      if GetTickCount64 - Started >= 12 then
        Break;
    end;
    FFiltering:= FFilterIndex < Files.Count;
    FList.Items.Count:= FMatches.Count;
    if not FFiltering and (FList.Items.Count > 0) and (FList.Selected = nil) then
      FList.ItemIndex:= 0;
  end;
  UpdateStatus;
end;
procedure TOpenFileDialog.ListData(ASender: TObject; AItem: TListItem);
var
  Path: string;
begin
  if AItem.Index >= FMatches.Count then
    Exit;
  Path:= FMatches[AItem.Index];
  AItem.Caption:= ExtractFileName(Path);
  AItem.SubItems.Add(ExtractFileDir(Path));
end;

function TOpenFileDialog.SelectedPath: string;
begin
  Result:= '';
  if (FList.ItemIndex >= 0) and (FList.ItemIndex < FMatches.Count) then
    Result:= FMatches[FList.ItemIndex];
end;

procedure TOpenFileDialog.OpenSelected(ASender: TObject);
var
  Path: string;
begin
  Path:= SelectedPath;
  if (Path <> '') and OpenIdeFile(Path) then
  begin
    TouchRecent(FSettings.Recent, Path, 200);
    ModalResult:= mrOK;
  end;
end;

procedure TOpenFileDialog.AddFavorite(ASender: TObject);
var
  Path: string;
begin
  Path:= SelectedPath;
  if (Path <> '') and (FSettings.Favorites.IndexOf(Path) < 0) then
    FSettings.Favorites.Add(Path);
  if CurrentSource = fsFavorites then
    FilterChanged(nil);
end;

procedure TOpenFileDialog.RemoveFavorite(ASender: TObject);
var
  Index: Integer;
begin
  Index:= FSettings.Favorites.IndexOf(SelectedPath);
  if Index >= 0 then
    FSettings.Favorites.Delete(Index);
  if CurrentSource = fsFavorites then
    FilterChanged(nil);
end;

procedure TOpenFileDialog.ClearRecent(ASender: TObject);
begin
  FSettings.Recent.Clear;
  if CurrentSource = fsRecent then
    FilterChanged(nil);
end;

procedure TOpenFileDialog.OptionsClick(ASender: TObject);
begin
  if EditOptions(FSettings) then
  begin
    LoadGroups;
    RefreshSources;
    FilterChanged(nil);
  end;
end;

procedure TOpenFileDialog.RefreshClick(ASender: TObject);
begin
  RefreshSources;
  FilterChanged(nil);
end;

procedure TOpenFileDialog.FormKey(ASender: TObject; var AKey: Word; AShift: TShiftState);
var
  Index: Integer;
begin
  if (AKey = VK_RETURN) and (AShift = []) and
    ((ActiveControl = FFilter) or (ActiveControl = FList)) then
  begin
    OpenSelected(nil);
    AKey:= 0;
  end
  else if (ActiveControl = FFilter) and (AKey in [VK_UP, VK_DOWN]) and (AShift = []) then
  begin
    Index:= FList.ItemIndex;
    if AKey = VK_DOWN then
      Inc(Index)
    else
      Dec(Index);
    if (Index >= 0) and (Index < FList.Items.Count) then
    begin
      FList.ItemIndex:= Index;
      FList.Items[Index].MakeVisible(False);
    end;
    AKey:= 0;
  end
  else if (AKey = VK_TAB) and (ssCtrl in AShift) then
  begin
    Index:= FTabs.TabIndex + 1;
    if ssShift in AShift then
      Index:= FTabs.TabIndex + FTabs.Tabs.Count - 1;
    FTabs.TabIndex:= Index mod FTabs.Tabs.Count;
    FilterChanged(nil);
    AKey:= 0;
  end;
end;

end.
