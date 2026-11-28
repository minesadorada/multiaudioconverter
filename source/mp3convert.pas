unit mp3convert;
{
**
* Mainly written by Gemini LLM
* with tweaks by minesadorada@Lazarus Forum
* Use freely in your code
* https://ffmpeg-api.com/learn/ffmpeg/guide/syntax-and-examples
**
}

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process,Dialogs;

function Mp3ToWav(InMp3FilePath:String;InffmpegPath: String = ''): String;

implementation

function GetFfmpegExecutable: String;
begin
  {$IFDEF WINDOWS}
  Result := 'ffmpeg.exe';
  {$ELSE}
  Result := 'ffmpeg';
  {$ENDIF}
end;

function Mp3ToWav(InMp3FilePath:String;InffmpegPath: String = ''): String;
var
  OutWavFilePath: String;
  Proc: TProcess;
begin
  Result := 'error';

  // Validate input file
  if (Trim(InMp3FilePath) = '') or (not FileExists(InMp3FilePath)) then
    Exit;// Result:='error'

  if not SameText(ExtractFileExt(InMp3FilePath), '.mp3') then
    Exit;// Result:='error'

  // Build output path: same directory and base name with .wav extension
  OutWavFilePath := ChangeFileExt(InMp3FilePath, '.wav');

  // Avoid overwriting if somehow identical
  if SameFileName(InMp3FilePath, OutWavFilePath) then
    OutWavFilePath := IncludeTrailingPathDelimiter(ExtractFilePath(InMp3FilePath)) +
                      ChangeFileExt(ExtractFileName(InMp3FilePath), '') + '_converted.wav';

  // Remove stale output file if one already exists
  if FileExists(OutWavFilePath) then
  begin
    try
      DeleteFile(OutWavFilePath);
    except
      Exit;// Result:='error'
    end;
  end;

  // User missed 2nd parameter
  If InffmpegPath='' then
     InffmpegPath:=GetFfmpegExecutable;

  // Tests for user-supplied path to ffmpeg executable
  If NOT FileExists(InffmpegPath) then
  begin
    ShowMessageFmt('ffmpeg not found at %s. Click OK to try again.',[InffmpegPath]);
    InffmpegPath:=GetFfmpegExecutable;
  end;

  // One more try, in case it is in the PATH
  If NOT FileExists(InffmpegPath) then
  begin
    ShowMessageFmt('ffmpeg still not found at %s. Quitting.',[InffmpegPath]);
    Exit; // Result:='error'
  end;

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := InffmpegPath;

    // -y: overwrite output without prompting
    // -i: input MP3 file (handles any bitrate, CBR/VBR, mono/stereo, ID3 tags)
    // -vn: ignore any embedded album art / video streams
    // -acodec pcm_s16le: standard uncompressed 16-bit little-endian PCM WAV
    Proc.Parameters.Add('-y');
    Proc.Parameters.Add('-i');
    Proc.Parameters.Add(InMp3FilePath);
    Proc.Parameters.Add('-vn');
    //Proc.Parameters.Add('-acodec');
    //Proc.Parameters.Add('pcm_s16le');
    Proc.Parameters.Add(OutWavFilePath);

    // Prevent console window pop-up on Windows and wait until finished
    Proc.Options := [poWaitOnExit, poNoConsole];

    try
      Proc.Execute;
    except
      // e.g., ffmpeg not found in PATH
      if FileExists(OutWavFilePath) then
        DeleteFile(OutWavFilePath);
      Exit;
    end;

    if (Proc.ExitStatus = 0) and FileExists(OutWavFilePath) then
      Result := OutWavFilePath // The WAV FilePath
    else if FileExists(OutWavFilePath) then
      DeleteFile(OutWavFilePath);  // Result:='error'
  finally
    Proc.Free;
  end;
end;

end.
