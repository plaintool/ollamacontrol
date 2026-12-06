unit Consts;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils;

const
  REPO = 'plaintool/ollamacontrol';
  APP_NAME = 'OllamaControl';

  OLLAMA_SETTINGS_FILE = 'ollama_settings.json';
  OLLAMA_COMPONENT_NAME = 'OllamaManager';

resourcestring
  rsModelUpdated = 'Model "%s" has been updated';
  rsModelUpdateUnchanged = 'Model "%s" is already up to date';
  rsModelUpdateUnknown = 'Model "%s" update completed, but changes could not be verified';

implementation

end.
