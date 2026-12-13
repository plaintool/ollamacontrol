//-----------------------------------------------------------------------------------
//  OllamaControl © 2026 by Alexander Tverskoy
//  Licensed under the MIT License
//  You may obtain a copy of the License at https://opensource.org/licenses/MIT
//-----------------------------------------------------------------------------------

program OllamaControl;

{$mode objfpc}{$H+}
{$codepage utf8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  {$IFDEF HASAMIGA}
  athreads,
  {$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms,
  openssl,
  opensslsockets,
  MainUnit
  {$IFDEF WINDOWS}
  ,
  uDarkStyle,
  uWin32WidgetSetDark
  {$ENDIF}
  ;

  {$R *.res}

begin
  {$IFDEF DEBUG}
  GlobalSkipIfNoLeaks := True;
  {$ENDIF}

  InitSSLInterface;
  {$IFDEF WINDOWS}
  ApplyDarkStyle;
  {$ENDIF}

  RequireDerivedFormResource := True;
  Application.Scaled := True;
  {$PUSH}
  {$WARN 5044 OFF}
  Application.ShowMainForm := False;
  {$POP}
  Application.Initialize;
  Application.CreateForm(TFormOllamaControl, FormOllamaControl);
  Application.Run;
end.
