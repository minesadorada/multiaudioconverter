program multiaudioconverter;
{
**
* Mainly written by Gemini LLM
* with tweaks by minesadorada@Lazarus Forum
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

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  {$IFDEF HASAMIGA}
  athreads,
  {$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms,Classes,SysUtils,
  LCLType,umainform, audioconverter, ureadmeform, FileUtil,
  LazFileUtils,
  // Dialogs,
  lResources;


{$R *.res}
// Unpack language files from executable before creating forms
const
  C_i8nDIR = 'locale';

  C_MULTIAUDIOCONVERTEREN = 'MULTIAUDIOCONVERTEREN';
  C_MULTIAUDIOCONVERTERENFILE = 'multiaudioconverter.en.mo';

  C_MULTIAUDIOCONVERTERES = 'MULTIAUDIOCONVERTERES';
  C_MULTIAUDIOCONVERTERESFILE = 'multiaudioconverter.es.mo';

  C_MULTIAUDIOCONVERTERDE = 'MULTIAUDIOCONVERTERDE';
  C_MULTIAUDIOCONVERTERDEFILE = 'multiaudioconverter.de.mo';

  var fProgramDirectory,fi8nDirectory:string;


  function ResourceExists(aValue: string): boolean;
  begin
    Result := False;
    if (FindResource(HInstance, PChar(aValue), RT_RCDATA) > 0) then Result := True;
  end;

  function ResToFile(aResName, aFilePath: string;Overwrite:Boolean=FALSE): boolean;
    // Extracts the embedded file RESNAME from the compiled executable and then
    // copies it to aFilePath (NewPath/NewFilename)

    // Returns TRUE only on success
  var
    S: TResourceStream;
    F: TFileStream;
  begin
    Result := False; // Assume failure

    // Quick check (But not if Overwrite-True)
    if (FileExistsUTF8(aFilePath)) AND (Overwrite=FALSE) then
      // No need to go further
    begin
      Result := True;
      Exit;
    end;

    // create a resource stream which points to our resource
    S := TResourceStream.Create(HInstance, aResName, RT_RCDATA);

    // Handle case when stream is empty...
    if (S = nil) or (S.Size = 0) then
    begin
      // Not loading Dialogs for one message!
      // ShowMessageFmt('Cannot load resource named %s', [aResName]);
      Exit; // Returns FALSE
    end;

    try
      // create a file in the app locale directory
      F := TFileStream.Create(aFilePath, fmCreate);
      try
        F.CopyFrom(S, S.Size); // copy data from the resource stream to file stream
        Result := True;
      finally
        F.Free; // destroy the file stream
      end;
    finally
      S.Free; // destroy the resource stream
    end;
  end;

procedure UnpackLanguages;
  var
    bOverWrite:Boolean;
    begin

    // Force overwrite of <deployedDir>/locale files from /resources
    bOverWrite:=FALSE;
    {$IFDEF DEBUGMODE}
      bOverWrite:=TRUE;
    {$ENDIF}
    // Create i8n folder
    fProgramDirectory := AppendPathDelim(ProgramDirectory);
    fi8nDirectory := fProgramDirectory + C_i8nDIR;
    if not DirectoryExistsUTF8(fi8nDirectory) then
      ForceDirectoriesUTF8(fi8nDirectory);
    fi8nDirectory := AppendPathDelim(fi8nDirectory);


    // en MULTIAUDIOCONVERTERUK,multiaudioconverter.en.mo
    If (FileExistsUTF8(fi8nDirectory + C_MULTIAUDIOCONVERTERENFILE) = FALSE) then
      If ResourceExists(C_MULTIAUDIOCONVERTEREN) then ResToFile(C_MULTIAUDIOCONVERTEREN,
      fi8nDirectory + C_MULTIAUDIOCONVERTERENFILE,bOverWrite);

    // es MULTIAUDIOCONVERTERES,multiaudioconverter.es.mo
    If (FileExistsUTF8(fi8nDirectory + C_MULTIAUDIOCONVERTERESFILE) = FALSE) then
      If ResourceExists(C_MULTIAUDIOCONVERTERES) then ResToFile(C_MULTIAUDIOCONVERTERES,
      fi8nDirectory + C_MULTIAUDIOCONVERTERESFILE,bOverWrite);

    // de MULTIAUDIOCONVERTERDE,multiaudioconverter.de.mo
    If (FileExistsUTF8(fi8nDirectory + C_MULTIAUDIOCONVERTERDEFILE) = FALSE) then
      If ResourceExists(C_MULTIAUDIOCONVERTERDE) then ResToFile(C_MULTIAUDIOCONVERTERDE,
      fi8nDirectory + C_MULTIAUDIOCONVERTERDEFILE);
  end;

begin
  RequireDerivedFormResource:=True;
  application.title:='Multi Audio Converter';
  application.scaled:=true;
  {$PUSH}{$WARN 5044 OFF}
  Application.MainFormOnTaskbar:=True;
  {$POP}
  UnPackLanguages;
  Application.Initialize;
  Application.CreateForm(Tmainform, mainform);
  Application.CreateForm(TReadMeform, readmeform);
  Application.Run;
end.

