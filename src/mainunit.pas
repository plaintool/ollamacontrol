//-----------------------------------------------------------------------------------
//  OllamaControl © 2026 by Alexander Tverskoy
//  Licensed under the MIT License
//  You may obtain a copy of the License at https://opensource.org/licenses/MIT
//-----------------------------------------------------------------------------------

unit MainUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes,
  SysUtils,
  Forms,
  Controls,
  Graphics,
  Dialogs,
  Menus,
  ExtCtrls,
  {$IFDEF UNIX}
  Process,
  {$ENDIF}
  ActnList,
  LCLIntf,
  AppDialogs,
  OllamaManager,
  OllamaUtils,
  CheckUpdates;

type

  { TFormOllamaControl }

  TFormOllamaControl = class(TForm)
    AAbout: TAction;
    ACheckUpdates: TAction;
    AAutostart: TAction;
    ADonate: TAction;
    AExit: TAction;
    ActionList: TActionList;
    AppDialogs: TAppDialogs;
    ApplicationProperties: TApplicationProperties;
    MenuExit: TMenuItem;
    MenuItem1: TMenuItem;
    MenuItem2: TMenuItem;
    MenuItem3: TMenuItem;
    MenuItem4: TMenuItem;
    MenuItem5: TMenuItem;
    OllamaManager: TOllamaManager;
    PopupTray: TPopupMenu;
    Separator1: TMenuItem;
    TrayIcon: TTrayIcon;
    procedure ApplicationPropertiesQueryEndSession(var Cancel: boolean);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure AAutostartExecute(Sender: TObject);
    procedure ACheckUpdatesExecute(Sender: TObject);
    procedure AAboutExecute(Sender: TObject);
    procedure ADonateExecute(Sender: TObject);
    procedure AExitExecute(Sender: TObject);
    procedure OllamaManagerConnected(Sender: TObject);
    procedure OllamaManagerConnecting(Sender: TObject);
    procedure OllamaManagerDisconnected(Sender: TObject);
    procedure OllamaManagerError(Sender: TObject; Kind: TOllamaErrorKind; const ModelName: string; const ErrorMsg: string);
    procedure OllamaManagerModelsRefreshed(Sender: TObject; const OldModels, NewModels: TStringList);
    procedure OllamaManagerModelStart(Sender: TObject; const ModelName: string; External: boolean; Success: boolean;
      const ErrorMsg: string);
    procedure OllamaManagerModelStop(Sender: TObject; const ModelName: string; External: boolean;
      Success: boolean; const ErrorMsg: string);
    procedure OllamaManagerModelTesting(Sender: TObject; const ModelName: string);
    procedure OllamaManagerModelUpdated(Sender: TObject; const ModelName: string; UpdateResult: TOllamaModelUpdateResult);
    procedure OllamaManagerSettingsChanged(Sender: TObject);
    procedure TrayIconMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
    procedure TrayIconMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
  private
    FLoadingSettings: boolean;
    procedure UpdateTrayHint;
    procedure ShowBalloonHint(const AMessage: string);
    function IsGNOMEOverviewActive: boolean;
  public
  end;

var
  FormOllamaControl: TFormOllamaControl;

implementation

uses
  Consts, OllamaSettings, OSUtils, DarkUtils, ColorHelper;

  {$R *.lfm}

  { TFormOllamaControl }

procedure TFormOllamaControl.FormCreate(Sender: TObject);
var
  FirstRun: boolean;
begin
  try
    // Prevent saving partially restored settings
    FLoadingSettings := True;
    try
      // Restore BaseURL, timeouts and the last connection state; on first run
      // the component keeps its constructor defaults and FirstRun is set to True
      LoadOllamaSettings(Self, FirstRun);
    finally
      FLoadingSettings := False;
    end;

    OllamaManager.InfoGridLineColor := TDarkUtils.ThemeColor(clLine, clLineDark);
    OllamaManager.InfoAlternateColor := TDarkUtils.ThemeColor(clLightGray, clLightGrayDark);

    AAutostartExecute(Self);
  finally
    // Show tray icon after all components have been initialized.
    TrayIcon.Visible := True;
  end;
end;

procedure TFormOllamaControl.ApplicationPropertiesQueryEndSession(var Cancel: boolean);
begin
  SaveOllamaSettings(Self);
end;

procedure TFormOllamaControl.FormDestroy(Sender: TObject);
begin
  SaveOllamaSettings(Self);
end;

procedure TFormOllamaControl.ACheckUpdatesExecute(Sender: TObject);
var
  LatestVersion: string;
begin
  CheckGithubLatestVersion(LatestVersion, REPO, APP_NAME);
end;

procedure TFormOllamaControl.AAutostartExecute(Sender: TObject);
begin
  // Normalize install path
  TOS.RegAutoStart(AAutostart.Checked, 'OllamaControl', '');
end;

procedure TFormOllamaControl.ADonateExecute(Sender: TObject);
begin
  AppDialogs.ShowDonate;
end;

procedure TFormOllamaControl.AAboutExecute(Sender: TObject);
begin
  AppDialogs.ShowAbout;
end;

procedure TFormOllamaControl.AExitExecute(Sender: TObject);
begin
  Application.Terminate;
end;

procedure TFormOllamaControl.OllamaManagerConnected(Sender: TObject);
begin
  UpdateTrayHint;
end;

procedure TFormOllamaControl.OllamaManagerConnecting(Sender: TObject);
begin
  UpdateTrayHint;
end;

procedure TFormOllamaControl.OllamaManagerDisconnected(Sender: TObject);
begin
  UpdateTrayHint;
end;

procedure TFormOllamaControl.OllamaManagerError(Sender: TObject; Kind: TOllamaErrorKind; const ModelName: string; const ErrorMsg: string);
begin
  case Kind of
    oekConnection:
      ShowBalloonHint('Ollama: connection failed - ' + ErrorMsg);
    oekNotFound:
      ShowBalloonHint('Model not found: ' + ModelName);
    else
      ShowBalloonHint(ErrorMsg);
  end;
end;

procedure TFormOllamaControl.OllamaManagerModelsRefreshed(Sender: TObject; const OldModels, NewModels: TStringList);
var
  I: integer;
  ModelName: string;
begin
  // Report added models
  for I := 0 to NewModels.Count - 1 do
  begin
    ModelName := NewModels[I];
    if OldModels.IndexOf(ModelName) < 0 then
      ShowBalloonHint('Model added: ' + ModelName);
  end;

  // Report removed models
  for I := 0 to OldModels.Count - 1 do
  begin
    ModelName := OldModels[I];
    if NewModels.IndexOf(ModelName) < 0 then
      ShowBalloonHint('Model removed: ' + ModelName);
  end;
end;

procedure TFormOllamaControl.OllamaManagerModelStart(Sender: TObject; const ModelName: string; External: boolean;
  Success: boolean; const ErrorMsg: string);
begin
  if Success then
    ShowBalloonHint('Model started: ' + ModelName);
end;

procedure TFormOllamaControl.OllamaManagerModelStop(Sender: TObject; const ModelName: string; External: boolean;
  Success: boolean; const ErrorMsg: string);
begin
  if Success then
    ShowBalloonHint('Model stopped: ' + ModelName);
end;

procedure TFormOllamaControl.OllamaManagerModelTesting(Sender: TObject; const ModelName: string);
begin
  ShowBalloonHint('Testing model: ' + ModelName);
end;

procedure TFormOllamaControl.OllamaManagerModelUpdated(Sender: TObject; const ModelName: string; UpdateResult: TOllamaModelUpdateResult);
begin
  case UpdateResult of
    murUpdated:
      ShowBalloonHint(Format(rsModelUpdated, [ModelName]));
    murUnchanged:
      ShowBalloonHint(Format(rsModelUpdateUnchanged, [ModelName]));
    murUnknown:
      ShowBalloonHint(Format(rsModelUpdateUnknown, [ModelName]));
  end;
end;

procedure TFormOllamaControl.OllamaManagerSettingsChanged(Sender: TObject);
begin
  if FLoadingSettings then
    Exit;

  SaveOllamaSettings(Self);
end;

procedure TFormOllamaControl.TrayIconMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
begin
  if IsGNOMEOverviewActive then
    TrayIcon.PopUpMenu := nil
  else
    TrayIcon.PopUpMenu := PopupTray;
end;

procedure TFormOllamaControl.TrayIconMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
begin
  // Open the menu manually only on left click.
  if Button = mbLeft then
  begin
    {$IFDEF WINDOWS}
    SetForegroundWindow(Handle);
    {$ENDIF}
    if Assigned(TrayIcon.PopUpMenu) then
      TrayIcon.PopUpMenu.PopUp;
  end;
end;

procedure TFormOllamaControl.UpdateTrayHint;
var
  I: integer;
  HintText: string;
begin
  if not Assigned(TrayIcon) then
    Exit;

  if not OllamaManager.IsConnected then
  begin
    if OllamaManager.IsConnecting then
      HintText := 'Connecting...'
    else
      HintText := 'Disconnected';
  end
  else
  begin
    HintText := 'Connected';

    // Append running model names
    if OllamaManager.RunningModels.Count > 0 then
    begin
      HintText := HintText + LineEnding + 'Running Models:';

      for I := 0 to OllamaManager.RunningModels.Count - 1 do
        HintText := HintText + LineEnding + OllamaManager.RunningModels[I];
    end;
  end;

  TrayIcon.Hint := HintText;
end;

procedure TFormOllamaControl.ShowBalloonHint(const AMessage: string);
begin
  TrayIcon.BalloonHint := AMessage;
  TrayIcon.Hint := AMessage;
  TrayIcon.ShowBalloonHint;
end;

function TFormOllamaControl.IsGNOMEOverviewActive: boolean;
  {$IFDEF UNIX}
var
  Process: TProcess;
  OutputList: TStringList;
  OutputText: string;
  {$ENDIF}
begin
  Result := False; // Default: assume overview is not active

  {$IFDEF UNIX}
  Process := TProcess.Create(nil);
  OutputList := TStringList.Create;
  try
    // Build the dbus-send command to query the OverviewActive property
    // from the GNOME Shell D-Bus interface.
    Process.Executable := 'dbus-send';
    Process.Parameters.Add('--print-reply=literal'); // Simplify output
    Process.Parameters.Add('--session');
    Process.Parameters.Add('--dest=org.gnome.Shell');
    Process.Parameters.Add('--type=method_call');
    Process.Parameters.Add('/org/gnome/Shell');
    Process.Parameters.Add('org.freedesktop.DBus.Properties.Get');
    Process.Parameters.Add('string:org.gnome.Shell');
    Process.Parameters.Add('string:OverviewActive');

    Process.Options := [poUsePipes, poWaitOnExit, poNoConsole];
    Process.Execute;

    // Read the command output
    OutputList.LoadFromStream(Process.Output);
    OutputText := Trim(OutputList.Text);

    // If the output contains the word "true", the overview is active.
    // Example output: "variant       boolean true" or "variant       boolean false"
    Result := Pos('true', LowerCase(OutputText)) > 0;
  finally
    OutputList.Free;
    Process.Free;
  end;
  {$ENDIF}
end;

end.
