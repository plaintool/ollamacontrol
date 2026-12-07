//-----------------------------------------------------------------------------------
//  OllamaControl © 2026 by Alexander Tverskoy
//  Licensed under the MIT License
//  You may obtain a copy of the License at https://opensource.org/licenses/MIT
//-----------------------------------------------------------------------------------

unit MainUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, Menus, ExtCtrls,
  ActnList, LCLIntf, AppDialogs, OllamaManager, OllamaUtils, CheckUpdates;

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
    procedure AAutostartExecute(Sender: TObject);
    procedure ACheckUpdatesExecute(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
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
    procedure OllamaManagerModelUpdated(Sender: TObject; const ModelName: string; UpdateResult: TOllamaModelUpdateResult);
    procedure TrayIconMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
  private
    procedure UpdateTrayHint;
    procedure ShowBalloonHint(const AMessage: string);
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
  // Restore BaseURL, timeouts and the last connection state; on first run
  // the component keeps its constructor defaults and FirstRun is set to True
  LoadOllamaSettings(Self, FirstRun);

  OllamaManager.InfoGridLineColor := TDarkUtils.ThemeColor(clLine, clLineDark);
  OllamaManager.InfoAlternateColor := TDarkUtils.ThemeColor(clLightGray, clLightGrayDark);

  AAutostartExecute(Self);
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

procedure TFormOllamaControl.FormDestroy(Sender: TObject);
begin
  SaveOllamaSettings(Self);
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

procedure TFormOllamaControl.TrayIconMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: integer);
begin
  // Single entry point for both left and right clicks on the tray icon.
  // Showing the menu manually is safe because TrayIcon.PopupMenu is nil,
  // so LCL does not pop it up on its own in addition. SetForegroundWindow
  // is the standard trick that makes the menu dismiss on an outside click.
  if Button in [mbLeft, mbRight] then
  begin
    SetForegroundWindow(Handle);
    PopupTray.PopUp;
  end;
end;

procedure TFormOllamaControl.UpdateTrayHint;
var
  I: integer;
begin
  if not OllamaManager.IsConnected then
  begin
    if OllamaManager.IsConnecting then
      TrayIcon.Hint := 'Connecting...'
    else
      TrayIcon.Hint := 'Disconnected';
    Exit;
  end;

  TrayIcon.Hint := 'Connected';

  // Append running model names
  if OllamaManager.RunningModels.Count > 0 then
  begin
    TrayIcon.Hint := TrayIcon.Hint + LineEnding + 'Running Models:';

    for I := 0 to OllamaManager.RunningModels.Count - 1 do
      TrayIcon.Hint := TrayIcon.Hint + LineEnding + OllamaManager.RunningModels[I];
  end;
end;

procedure TFormOllamaControl.ShowBalloonHint(const AMessage: string);
begin
  TrayIcon.BalloonHint := AMessage;
  TrayIcon.Hint := AMessage;
  TrayIcon.ShowBalloonHint;
end;

end.
