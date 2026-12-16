//-----------------------------------------------------------------------------------
//  OllamaControl © 2026 by Alexander Tverskoy
//  Licensed under the MIT License
//  You may obtain a copy of the License at https://opensource.org/licenses/MIT
//-----------------------------------------------------------------------------------

unit OllamaSettings;

{$mode ObjFPC}{$H+}
{$codepage utf8}

interface

uses
  Forms,
  Classes,
  SysUtils,
  fpjson,
  jsonparser,
  OSUtils,
  Consts,
  OllamaManager,
  MainUnit;

// Saves BaseURL, ConnectionTimeout, RequestTimeout and PullTimeout of the
// OllamaManager component found on the given form to a JSON settings file.
// Returns False if the component is missing or the file cannot be written.
function SaveOllamaSettings(Form: TFormOllamaControl): boolean;

// Loads the same properties from the JSON settings file into the OllamaManager
// component of the given form. FirstRun is True when the file does not exist
// yet, in which case the component keeps its constructor defaults.
function LoadOllamaSettings(Form: TFormOllamaControl; out FirstRun: boolean): boolean;

implementation

// Returns the full path to the settings file, creating its directory if needed
function GetSettingsFileName: string;
begin
  Result := TOS.GetSettingsDirectory(APP_NAME, OLLAMA_SETTINGS_FILE, OLLAMA_SETTINGS_FILE); // Get the settings file name
end;

// Looks up the TOllamaManager component by name inside the given form
function GetManager(Form: TForm): TCustomOllamaManager;
begin
  Result := nil;
  if not Assigned(Form) then
    Exit;
  Result := Form.FindComponent(OLLAMA_COMPONENT_NAME) as TCustomOllamaManager;
end;

function SaveOllamaSettings(Form: TFormOllamaControl): boolean;
var
  Mgr: TCustomOllamaManager;
  JSONObj: TJSONObject;
  FileName: string;
  GroupsArray, FavoritesArray, ModelAliasesArray, PullsArray, PullHistoryArray, TestResultsArray: TJSONArray;
  I: integer;
begin
  Result := False;
  Mgr := GetManager(Form);
  if not Assigned(Mgr) then
    Exit;

  FileName := GetSettingsFileName;
  JSONObj := TJSONObject.Create;
  try
    JSONObj.Add('BaseURL', Mgr.BaseURL);
    JSONObj.Add('ConnectionTimeout', Mgr.ConnectionTimeout);
    JSONObj.Add('RequestTimeout', Mgr.RequestTimeout);
    JSONObj.Add('PullTimeout', Mgr.PullTimeout);
    JSONObj.Add('KeepAlive', Mgr.KeepAlive);
    JSONObj.Add('Active', Mgr.Active);
    JSONObj.Add('Autostart', Form.AAutostart.Checked);

    GroupsArray := TJSONArray.Create;
    for I := 0 to Mgr.Groups.Count - 1 do
      GroupsArray.Add(Mgr.Groups[I]);
    JSONObj.Add('Groups', GroupsArray);

    FavoritesArray := TJSONArray.Create;
    for I := 0 to Mgr.Favorites.Count - 1 do
      FavoritesArray.Add(Mgr.Favorites[I]);
    JSONObj.Add('Favorites', FavoritesArray);

    ModelAliasesArray := TJSONArray.Create;
    for I := 0 to Mgr.ModelAliases.Count - 1 do
      ModelAliasesArray.Add(Mgr.ModelAliases[I]);
    JSONObj.Add('ModelAliases', ModelAliasesArray);

    PullHistoryArray := TJSONArray.Create;
    for I := 0 to Mgr.PullHistory.Count - 1 do
      PullHistoryArray.Add(Mgr.PullHistory[I]);
    JSONObj.Add('PullHistory', PullHistoryArray);

    TestResultsArray := TJSONArray.Create;
    for I := 0 to Mgr.TestResults.Count - 1 do
      TestResultsArray.Add(Mgr.TestResults[I]);
    JSONObj.Add('TestResults', TestResultsArray);

    PullsArray := TJSONArray.Create;
    for I := 0 to Mgr.PendingPulls.Count - 1 do
      PullsArray.Add(Mgr.PendingPulls[I]);
    JSONObj.Add('PendingPulls', PullsArray);

    try
      ForceDirectories(ExtractFileDir(FileName));

      with TStringList.Create do
      try
        Text := JSONObj.FormatJSON;
        SaveToFile(FileName);
      finally
        Free;
      end;
      Result := True;
    except
      // Ignore write errors: settings are optional
      Result := False;
    end;
  finally
    JSONObj.Free;
  end;
end;

function LoadOllamaSettings(Form: TFormOllamaControl; out FirstRun: boolean): boolean;
var
  Mgr: TCustomOllamaManager;
  JSONData: TJSONData;
  JSONObj: TJSONObject;
  FileName: string;
  FileStream: TFileStream;
  FileContent: string;
  PullsList: TStringList;
  I: integer;
begin
  Result := False;
  FirstRun := False;

  Mgr := GetManager(Form);
  if not Assigned(Mgr) then
    Exit;

  try
    FileName := GetSettingsFileName;
    if not FileExists(FileName) then
    begin
      // No file: keep the constructor defaults of the component
      FirstRun := True;
      Result := True;
      Exit;
    end;

    FileContent := '';
    FileStream := TFileStream.Create(FileName, fmOpenRead);
    try
      SetLength(FileContent, FileStream.Size);
      if FileStream.Size > 0 then
        FileStream.Read(Pointer(FileContent)^, FileStream.Size);
    finally
      FileStream.Free;
    end;

    JSONData := GetJSON(FileContent);
    try
      if JSONData.JSONType <> jtObject then
        Exit;
      JSONObj := TJSONObject(JSONData);

      if JSONObj.FindPath('BaseURL') <> nil then
        Mgr.BaseURL := JSONObj.FindPath('BaseURL').AsString;

      if JSONObj.FindPath('ConnectionTimeout') <> nil then
        Mgr.ConnectionTimeout := JSONObj.FindPath('ConnectionTimeout').AsInteger;

      if JSONObj.FindPath('RequestTimeout') <> nil then
        Mgr.RequestTimeout := JSONObj.FindPath('RequestTimeout').AsInteger;

      if JSONObj.FindPath('PullTimeout') <> nil then
        Mgr.PullTimeout := JSONObj.FindPath('PullTimeout').AsInteger;

      if JSONObj.FindPath('KeepAlive') <> nil then
        Mgr.KeepAlive := JSONObj.FindPath('KeepAlive').AsInteger;

      // Active is restored last so the final state matches what the user left
      if JSONObj.FindPath('Active') <> nil then
        Mgr.Active := JSONObj.FindPath('Active').AsBoolean;

      if JSONObj.FindPath('Autostart') <> nil then
        Form.AAutostart.Checked := JSONObj.FindPath('Autostart').AsBoolean;

      if JSONObj.FindPath('Groups') is TJSONArray then
      begin
        Mgr.Groups.Clear;
        for I := 0 to TJSONArray(JSONObj.FindPath('Groups')).Count - 1 do
          Mgr.Groups.Add(TJSONArray(JSONObj.FindPath('Groups')).Strings[I]);
      end;

      if JSONObj.FindPath('Favorites') is TJSONArray then
      begin
        Mgr.Favorites.Clear;
        for I := 0 to TJSONArray(JSONObj.FindPath('Favorites')).Count - 1 do
          Mgr.Favorites.Add(TJSONArray(JSONObj.FindPath('Favorites')).Strings[I]);
      end;

      // Restore model aliases
      if JSONObj.FindPath('ModelAliases') is TJSONArray then
      begin
        Mgr.ModelAliases.Clear;
        for I := 0 to TJSONArray(JSONObj.FindPath('ModelAliases')).Count - 1 do
          Mgr.ModelAliases.Add(TJSONArray(JSONObj.FindPath('ModelAliases')).Strings[I]);
      end;

      // Restore pull history
      if JSONObj.FindPath('PullHistory') is TJSONArray then
      begin
        Mgr.PullHistory.Clear;
        for I := 0 to TJSONArray(JSONObj.FindPath('PullHistory')).Count - 1 do
          Mgr.PullHistory.Add(TJSONArray(JSONObj.FindPath('PullHistory')).Strings[I]);
      end;

      // Restore model test results
      if JSONObj.FindPath('TestResults') is TJSONArray then
      begin
        Mgr.TestResults.Clear;
        for I := 0 to TJSONArray(JSONObj.FindPath('TestResults')).Count - 1 do
          Mgr.TestResults.Add(TJSONArray(JSONObj.FindPath('TestResults')).Strings[I]);
      end;

      // Restore pending pull operations
      if JSONObj.FindPath('PendingPulls') is TJSONArray then
      begin
        PullsList := TStringList.Create;
        try
          for I := 0 to TJSONArray(JSONObj.FindPath('PendingPulls')).Count - 1 do
            PullsList.Add(TJSONArray(JSONObj.FindPath('PendingPulls')).Strings[I]);

          Mgr.PendingPulls := PullsList;
        finally
          PullsList.Free;
        end;
      end;
    finally
      JSONData.Free;
    end;

    Result := True;
  except
    // Any read or parse error leaves the component at its current values
    Result := False;
  end;
end;

end.
