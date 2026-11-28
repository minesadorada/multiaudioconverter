unit audioconverter;
{
**
* Mainly written by Gemini LLM
* with many tweaks by minesadorada@Lazarus Forum
* FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project.
* This software uses libraries from the FFmpeg project under the LGPLv2.1
* Use in your code abiding with the ffmpeg licence conditions
* https://ffmpeg.org/legal.html
* Download source and binaries here:
* https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases
*
* Tips on how to use:
* https://ffmpeg-api.com/learn/ffmpeg/guide/syntax-and-examples
**
}
{$mode objfpc}{$H+}
interface

uses
  Classes, SysUtils, Process, Dialogs;
  // Enable dialogs if you want a ShowMessage

function AudioConvert(InFilePath, OutFilePath: string; ffmpegFilePath: string = '';
  param1: string = ''; param2: string = ''; param3: string = ''): boolean;

implementation

function GetFfmpegExecutable: string;
begin
  {$IFDEF WINDOWS}
  Result := 'ffmpeg.exe';
  {$ELSE}
  Result := 'ffmpeg';
  {$ENDIF}
end;

// Returns Tre/False
// if FFmpeg is in your PATH 3rd paramater is ''
function AudioConvert(InFilePath, OutFilePath: string; ffmpegFilePath: string = '';
  param1: string = ''; param2: string = ''; param3: string = ''): boolean;
  // InfilePath = Full path of audio file to be converted
  // OutFilePath = Full path of converted audio file (after conversion)
  // ffmpegFilePath = full path of your ffmpeg(.exe). Optional if FFmpeg is in you PATH
  // param1,param2 : Optional command options
var
  SyncProc: TProcess;
begin
  Result := False;

  // Validate input file
  if (Trim(InFilePath) = '') or (not FileExists(InFilePath)) then
    Exit;// Result:=FALSE'

  // Avoid overwriting if somehow identical
  if SameFileName(InFilePath, OutFilePath) then
    OutFilePath := IncludeTrailingPathDelimiter(ExtractFilePath(InFilePath)) +
      ChangeFileExt(ExtractFileName(InFilePath), '') + '_converted.wav';

  // Remove stale output file if one already exists
  if FileExists(OutFilePath) then
  begin
    try
      DeleteFile(OutFilePath);
    except
      Exit;// Result:=FALSE
    end;
  end;

  // User missed 3rd parameter?
  if ffmpegFilePath = '' then
    ffmpegFilePath := GetFfmpegExecutable;

  // Tests for user-supplied path to ffmpeg executable
  if not FileExists(ffmpegFilePath) then
  begin
    ShowMessageFmt('ffmpeg not found at %s. Click OK to try again.', [ffmpegFilePath]);
    ffmpegFilePath := GetFfmpegExecutable;
  end;

  // One more try, in case it is in the PATH
  if not FileExists(ffmpegFilePath) then
  begin
    ShowMessageFmt('ffmpeg still not found at %s. Quitting.', [ffmpegFilePath]);
    Exit; // Result:=FALSE
  end;

  SyncProc := TProcess.Create(nil);

  // No Yielding
  try
    SyncProc.Executable := ffmpegFilePath;
    // -y: overwrite output without prompting
    // -i: input file (handles any bitrate, CBR/VBR, mono/stereo, ID3 tags)
    // -vn: ignore any embedded album art / video streams
    // -acodec <see docs for codecs>
    SyncProc.Parameters.Add('-y');
    SyncProc.Parameters.Add('-i');
    SyncProc.Parameters.Add(InFilePath);
    SyncProc.Parameters.Add('-vn');
    // Room for more switches here
    if param1 <> '' then SyncProc.Parameters.Add(param1);
    if param2 <> '' then SyncProc.Parameters.Add(param2);
    if param3 <> '' then SyncProc.Parameters.Add(param3);
    // No need to specify the codec in V9+
    SyncProc.Parameters.Add(OutFilePath);
    // Prevent console window pop-up on Windows and wait until finished
    SyncProc.Options := [poWaitOnExit, poNoConsole];
    SyncProc.Priority := ppNormal;
    try
      // Do the Deed!
      SyncProc.Execute;
    except
      // e.g., ffmpeg not found
      if FileExists(OutFilePath) then
        DeleteFile(OutFilePath);
      Exit;
    end;
    // Final check
    if (SyncProc.ExitStatus = 0) and FileExists(OutFilePath) then
      Result := True // The WAV FilePath
    else if FileExists(OutFilePath) then // Hide mistakes..
      DeleteFile(OutFilePath);  // Result:=FALSE
  finally
    SyncProc.Free;
  end;
end;

end.
