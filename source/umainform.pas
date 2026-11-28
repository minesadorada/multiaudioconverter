unit umainform;
{
**
* Author: minesadorada@Lazarus Forum
* Purpose: Uses FFmpeg to convert audio files simply thanks to the magic of FFmpeg
*
* FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project.
* This software uses libraries from the FFmpeg project under the LGPLv2.1
* Use in your code abiding with the ffmpeg licence conditions
* https://ffmpeg.org/legal.html
* Download source and binaries here:
* https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases
*
* Tips on how to use FFmpeg:
* https://ffmpeg-api.com/learn/ffmpeg/guide/syntax-and-examples
**
}

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Buttons,
  audioconverter, lclintf, ExtCtrls, Menus, ComCtrls, FileUtil, LazFileUtils,
  Types,{Process,asyncprocess,}LCLVersion, LCLType,
  zipper, LCLTranslator {,LazHelpHTML};

type
  TAudioType = (atany, atmp3, atwav, atflac, atogg, atoga, atogv,
    ataif, ataiff, atm4a, atmp4);

  { Tmainform }
  Tmainform = class(TForm)
    cmd_CloseApp: TBitBtn;
    cmd_Help: TBitBtn;
    cmd_ConvertFLAC: TButton;
    cmd_ConvertOGA: TButton;
    cmd_ConvertOGV: TButton;
    cmd_ConvertAIF: TButton;
    cmd_ConvertMP4: TButton;
    cmd_ConvertOGG: TButton;
    cmd_ConvertAIFF: TButton;
    cmd_ConvertM4A: TButton;
    cmd_OpenFolder: TButton;
    cmd_ConvertMP3: TButton;
    cmd_OpenAIFF: TButton;
    cmd_OpenM4A: TButton;
    cmd_OpenMixed: TButton;
    cmd_OpenOGA: TButton;
    cmd_OpenOGV: TButton;
    cmd_OpenAIF: TButton;
    cmd_OpenMP4: TButton;
    cmd_OpenWAV: TButton;
    cmd_OpenMP3: TButton;
    cmd_OpenFLAC: TButton;
    cmd_OpenOGG: TButton;
    cmd_playOutPut: TButton;
    cmd_ConvertWAV: TButton;
    cmd_playInput: TButton;
    dlg: TOpenDialog;
    img_Icon: TImage;
    lbl_ProgressPercent: TLabel;
    lbl_Infile: TLabel;
    lbl_Outfile: TLabel;
    MainMenu1: TMainMenu;
    mnu_Help: TMenuItem;
    mnuLang_German: TMenuItem;
    mnuLang_Spanish: TMenuItem;
    mnuLang_English: TMenuItem;
    mnuLang: TMenuItem;
    mnuHelp_Licence: TMenuItem;
    mnuHelp_ReadMe: TMenuItem;
    mnuHelp_sep: TMenuItem;
    mnuHelp_About: TMenuItem;
    mnuHelp: TMenuItem;
    mnuFile_Exit: TMenuItem;
    mnuFile_FFmpegDownload: TMenuItem;
    mnuFileSep: TMenuItem;
    mnuFile: TMenuItem;
    Panel1: TPanel;
    progbar: TProgressBar;
    sb: TStatusBar;
    tmr_Progress: TTimer;
    procedure CloseForm(Sender: TObject);
    procedure cmd_ConvertAIFClick(Sender: TObject);
    procedure cmd_ConvertFLACClick(Sender: TObject);
    procedure cmd_ConvertMP3Click(Sender: TObject);
    procedure cmd_ConvertAIFFClick(Sender: TObject);
    procedure cmd_ConvertM4AClick(Sender: TObject);
    procedure cmd_ConvertMP4Click(Sender: TObject);
    procedure cmd_ConvertOGAClick(Sender: TObject);
    procedure cmd_ConvertOGGClick(Sender: TObject);
    procedure cmd_ConvertOGVClick(Sender: TObject);
    procedure cmd_HelpClick(Sender: TObject);
    procedure cmd_OpenAIFClick(Sender: TObject);
    procedure cmd_OpenAIFFClick(Sender: TObject);
    procedure cmd_OpenFLACClick(Sender: TObject);
    procedure cmd_OpenFolderClick(Sender: TObject);
    procedure cmd_OpenMixedClick(Sender: TObject);
    procedure cmd_OpenMP4Click(Sender: TObject);
    procedure cmd_OpenOGVClick(Sender: TObject);
    procedure cmd_OpenM4AClick(Sender: TObject);
    procedure cmd_OpenMP3Click(Sender: TObject);
    procedure cmd_ConvertWAVClick(Sender: TObject);
    procedure cmd_OpenOGAClick(Sender: TObject);
    procedure cmd_OpenOGGClick(Sender: TObject);
    procedure cmd_OpenWAVClick(Sender: TObject);
    procedure cmd_playInputClick(Sender: TObject);
    procedure cmd_playOutPutClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormDropFiles(Sender: TObject; const FileNames: array of string);
    procedure FormShow(Sender: TObject);
    procedure HintToStatusBar(Sender: TObject);
    procedure mnuFile_FFmpegDownloadClick(Sender: TObject);
    procedure mnuHelp_AboutClick(Sender: TObject);
    procedure mnuHelp_LicenceClick(Sender: TObject);
    procedure mnuHelp_ReadMeClick(Sender: TObject);
    procedure mnuLang_EnglishClick(Sender: TObject);
    procedure mnuLang_GermanClick(Sender: TObject);
    procedure mnuLang_SpanishClick(Sender: TObject);
    procedure RestoreStatusBar(Sender: TObject);
    procedure tmr_ProgressStartTimer(Sender: TObject);
    procedure tmr_ProgressTimer(Sender: TObject);
  private
    sInFile, sOutFile: string;
    sInDir, sOutDir: string;
    AppDir, HelpDir: string;
    sFFmpegPath, sffPlayPath: string;
    AudioFileList: TStringList;
    iProgress: integer;
    { DEPRECATED
    HelpViewer:tHTMLBrowserHelpViewer;
    HelpDatabase:tHTMLHelpDatabase;
    }
    //fAudioType: TAudioType;
    function UnzipFFmpeg: boolean;
    procedure MakeAbout;
    { DEPRECATED
    procedure SetUpHelp;
    }
    procedure EnableConvertAudioButtons;
    procedure OpenAudioFile(Atype: TAudioType);
    function ConvertAudioFileTo(AType: TAudioType): boolean;
    function AllowedAudioExtension(AtestFile: string): boolean;
  public
    { DEPRECATED
    procedure CheckRunning;
    }
  end;

const
  C_INFILESDIR = 'InFiles';
  C_OUTFILESDIR = 'OutFiles';
  C_LGPLDIR = 'lgpl';
  C_i8nDIR = 'locale';
  C_HELPDIR = 'help';
  C_VERSION = '2026.11.25.6';
  // Add more formats here
  C_ALLOWEDAUDIOEXT: array of string = ('.wav', '.mp3', '.flac', '.ogg',
    '.aiff', '.m4a', '.oga', '.ogv', '.aif', '.mp4');

resourcestring
  C_APPNAME = 'Multi Audio Converter';
  rsMakeAbout1 = ' by minesadorada V';
  rsMakeAbout2 = 'Compiled using FreePascal V';
  rsMakeAbout3 = ' Lazarus V';
  rsMakeAbout4 = ' Edition)';
  rsMakeAbout5 =
    'FFmpeg is a trademark of Fabrice Bellard, originator of the FFmpeg project.';
  rsMakeAbout6 = 'This software uses libraries from the FFmpeg project under the LGPLv2.1';
  rsMakeAbout7 = 'Use in your code abiding with the ffmpeg licence conditions';
  rsMakeAbout8 = 'Download source and binaries here:';
  rsMakeAbout9 = 'About ';
  rsOpenAudio1 = 'Audio file|';
  rsOpenAudio2 = 'Mp3 files|*.mp3';
  rsOpenAudio3 = 'Wav files|*.wav';
  rsOpenAudio4 = 'FLAC files|*.flac';
  rsOpenAudio5 = 'OGG files|*.ogg';
  rsOpenAudio6 = 'AIFF files|*.aiff';
  rsOpenAudio7 = 'M4A files|*.m4a';
  rsOpenAudio8 = 'OGA files|*.oga';
  rsOpenAudio9 = 'OGV files|*.ogv';
  rsOpenAudio10 = 'AIF files|*.aif';
  rsOpenAudio11 = 'MP4 files|*.mp4';
  rsOpenAudio12 = 'No files were recognised as a valid audio file.';
  rsOpenAudio13 = '%d file can be converted.';
  rsOpenAudio14 = '%d files can be converted.';
  rsConvertAudioFileTo1 = 'Converting ';
  rsConvertAudioFileToa1 = ' files';
  rsConvertAudioFileTo2 = 'No file converted yet';
  rsConvertAudioFileTo3 = 'The following file(s) were not converted';
  rsConvertAudioFileTo4 = 'Same formats: (';
  rsConvertAudioFileTo5 = ' and ';
  rsConvertAudioFileTo6 = 'Working..';
  rsConvertAudioFileTo7 = 'Converting ';
  rsConvertAudioFileTo8 = ' to ';
  rsConvertAudioFileTo9 = 'Convert to (';
  rsConvertAudioFileTo10 = 'Unable to convert ';
  rsConvertAudioFileTo11 = 'No file opened yet';
  rsConvertAudioFileTo12 = 'Ready to Play ';
  rsConvertAudioFileTo13 = ') files.';
  rsConvertAudioFileTo14 = ' Last: ';
  rsConvertAudioFileTo17 = ' files converted. Ready to Play ';
  rsConvertAudioFileTo18 = 'If you are ripping mp3 audio from an mp4 movie,';
  rsConvertAudioFileTo19 = 'it may take a minute or two, and meanwhile';
  rsConvertAudioFileTo20 = ' - the app will appear unresponsive.';
  rsConvertAudioFileTo21 = 'You may need to be patient!';
  rsConvertAudioFileTo22 = 'Continue with this conversion?';
  rscmd_playInputClick1 = 'Sorry. Cannot play ';
  rscmd_playInputClick2 = ' has been deleted';
  rscmd_playInputClick3 = 'Play ';
  rscmd_playOutPutClick1 = 'Sorry. Cannot play ';
  rscmd_playOutPutClick2 = 'Playing ';
  rscmd_playOutPutClick3 = 'Unable to play ';
  rscmd_playOutPutClick4 = ' has been deleted?';
  rscmd_playOutPutClick5 = 'Missing ';
  rsUnzipFFmpeg1 = 'Could not locate';
  rsUnzipFFmpeg2 = 'Sorry.  Could not unzip %s';
  rsmnuHelp_LicenceClick1 = 'Cannot load resource named %s';
  rsFormCreate1 = 'Welcome to ';
  rsFormCreate2 = 'Don''t worry - Not An Error!';
  rsFormCreate3 = 'Cannot find';
  rsFormCreate4 = 'Possible Solution';
  rsFormCreate5 = 'Click "';
  rsFormCreate6 = '" on the File menu to download latest version';
  rsFormCreate7 = '(only download LGPL versions) Then put ';
  rsFormCreate8 = ' in the /lgpl folder';
  rsFormCreate9 = 'Or.. would you like me to unzip a bundled copy (V9) for you?';
  rsFormCreate10 = 'Unpacking bundled ';
  rsFormCreate11 = 'Click OK and wait.. (it may take a short while)';
  rsFormCreate12 = 'Unpacking ';
  rsFormCreate13 = 'OK. All Done - I unzipped my copy of ';
  rsFormCreate14 = ' V9 for you';
  rsFormCreate15 = '(You won''t have to do this again)';
  rsFormDropFiles1 = 'No file was recognised as a valid audio file.';
  rsFormDropFiles2 = '%d files can be converted.';
  rsRestoreStatusBar1 = 'Welcome to ';



var
  mainform: Tmainform;

implementation

{$R *.lfm}

uses ureadmeform;


{******************************************************************************}

function ResToFile(aResName, aFilePath: string; Overwrite: boolean = False): boolean;
  // Extracts the embedded file RESNAME from the compiled executable and then
  // copies it to aFilePath (NewPath/NewFilename)

  // Returns TRUE only on success
var
  S: TResourceStream;
  F: TFileStream;
begin
  Result := False; // Assume failure

  // Quick check (But not if Overwrite-True)
  if (FileExistsUTF8(aFilePath)) and (Overwrite = False) then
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

{******************************************************************************}

{ Tmainform }


{ DEPRECATED
procedure Tmainform.CheckRunning;
begin
  Inc(iProgress, 1);
  if iProgress > 100 then iProgress := 0;
  progbar.position := iProgress;
  Application.Processmessages;
end;
}
procedure Tmainform.MakeAbout;
// Constructs an About form in code.  No lfm needed.
var
  ParentFrm: TForm;
  CloseBtn: TBitBtn;
  pnl: TPanel;
  img_AboutIcon: TImage;
  s: string;
begin
  ParentFrm := TForm.CreateNew(nil);
  CloseBtn := TBitBtn.Create(ParentFrm);
  pnl := TPanel.Create(ParentFrm);
  img_AboutIcon := TImage.Create(ParentFrm);
  s := Application.Title + rsMakeAbout1 + C_VERSION + LineEnding;
  s += rsMakeAbout2 + {$I %FPCVERSION%} + rsMakeAbout3 + lcl_version + LineEnding;
  s += '(' + {$I %FPCTARGETOS%} + rsMakeAbout4 + LineEnding + LineEnding;
  s += rsMakeAbout5 + LineEnding;
  s += rsMakeAbout6 + LineEnding;
  s += rsMakeAbout7 + LineEnding;
  s += 'https://ffmpeg.org/legal.html' + LineEnding;
  s += rsMakeAbout8 + LineEnding;
  s += 'https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases';

  try
    // Main Form
    with ParentFrm do
    begin
      FormStyle := fsStayOnTop;
      Position := poScreenCenter;
      BorderStyle := bsToolWindow;
      Caption := rsMakeAbout9 + Application.Title;
      Width := 500;
      Height := 300;

      // BitBtn 'Close'
      with CloseBtn do
      begin
        kind := bkClose;
        Top := ParentFrm.Height - Height - 10;
        Left := ParentFrm.Width div 2 - Width div 2;
        Parent := ParentFrm;
      end;

      // Panel to hold text
      with pnl do
      begin
        BevelOuter := bvRaised;
        BevelInner := bvLowered;
        BevelWidth := 2;
        Font.Style := [fsBold];
        WordWrap := True;
        Caption := s;
        Top := 0;
        Height := ParentFrm.Height - CloseBtn.Height - 20;
        align := alTop;
        Parent := ParentFrm;
      end;

      // Icon
      with img_AboutIcon do
      begin
        Width := 48;
        Height := 48;
        Top := 10;
        Left := ParentFrm.Width - 58;
        Picture.Assign(Application.Icon);
        Picture.Icon.Current :=
          Picture.Icon.GetBestIndexForSize(Size(Width, Height));
        Parent := pnl;
      end;

      // All prepared.  Show the About Form
      ShowModal;
    end;
  finally;
    // All controls are children of Parentfrm
    FreeAndNil(ParentFrm);
  end;

end;

{******************************************************************************}

procedure Tmainform.EnableConvertAudioButtons;
begin
  cmd_ConvertMP3.Enabled := True;
  cmd_ConvertWAV.Enabled := True;
  cmd_ConvertFLAC.Enabled := True;
  cmd_ConvertOGG.Enabled := True;
  cmd_ConvertAIFF.Enabled := True;
  cmd_ConvertM4A.Enabled := True;
  cmd_ConvertOGA.Enabled := True;
  cmd_ConvertOGV.Enabled := True;
  cmd_ConvertAIF.Enabled := True;
  cmd_ConvertMP4.Enabled := True;
  cmd_playInput.Enabled := True;
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenOGGClick(Sender: TObject);
begin
  OpenAudioFile(atogg);
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenWAVClick(Sender: TObject);
begin
  OpenAudioFile(atwav);
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenMP3Click(Sender: TObject);
begin
  OpenAudioFile(atmp3);
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenFLACClick(Sender: TObject);
begin
  OpenAudioFile(atflac);
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenM4AClick(Sender: TObject);
begin
  OpenAudioFile(atm4a);
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenAIFFClick(Sender: TObject);
begin
  OpenAudioFile(ataiff);
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenMP4Click(Sender: TObject);
begin
  OpenAudioFile(atmp4);
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenOGVClick(Sender: TObject);
begin
  OpenAudioFile(atogv);
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenOGAClick(Sender: TObject);
begin
  OpenAudioFile(atoga);
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenAIFClick(Sender: TObject);
begin
  OpenAudioFile(ataif);
end;

procedure Tmainform.cmd_OpenMixedClick(Sender: TObject);
begin
  OpenAudioFile(atany);
end;

{******************************************************************************}

procedure Tmainform.OpenAudioFile(Atype: TAudioType);
var
  iCount, iFilesCount, iConvertableCount: integer;
  sFilePath, sAnyAudio: string;
  bFoundAllowedFile: boolean;
begin
  dlg.InitialDir := sInDir;
  dlg.Options := [ofAllowMultiSelect, ofFileMustExist, ofDontAddToRecent];
  case AType of
    atany:
    begin
      // for atany (add more formats in CONST section
      sAnyAudio := '*' + C_ALLOWEDAUDIOEXT[LOW(C_ALLOWEDAUDIOEXT)];
      for iCount := LOW(C_ALLOWEDAUDIOEXT) + 1 to HIGH(C_ALLOWEDAUDIOEXT) do
        sAnyAudio += ';*' + C_ALLOWEDAUDIOEXT[iCount];
      dlg.Filter := rsOpenAudio1 + sAnyAudio;
    end;
    atmp3: dlg.Filter := rsOpenAudio2;
    atwav: dlg.Filter := rsOpenAudio3;
    atflac: dlg.Filter := rsOpenAudio4;
    atogg: dlg.Filter := rsOpenAudio5;
    ataiff: dlg.Filter := rsOpenAudio6;
    atm4a: dlg.Filter := rsOpenAudio7;
    atoga: dlg.Filter := rsOpenAudio8;
    atogv: dlg.Filter := rsOpenAudio9;
    ataif: dlg.Filter := rsOpenAudio10;
    atmp4: dlg.Filter := rsOpenAudio11;
  end;
  iConvertableCount := 0;
  if dlg.Execute then
  begin
    // sInFile := dlg.Filename;
    AudioFileList.Clear;
    iConvertableCount := 0;
    bFoundAllowedFile := False;
    if dlg.Files.Count > 0 then
    begin
      for iFilesCount := 1 to dlg.Files.Count do
      begin
        sFilePath := dlg.Files[iFilesCount - 1];
        bFoundAllowedFile := AllowedAudioExtension(sFilePath);
        if bFoundAllowedFile then
        begin
          // Only add a file with an allowed extension
          AudioFileList.Add(sFilePath);
          Inc(iConvertableCount);
        end;
      end;
      lbl_Infile.Caption := ExtractFileName(sInFile);
      // EnableConvertAudioButtons;
    end;
  end;


  if AudioFileList.Count > 0 then
  begin
    // We have at least 1 audio file
    sInFile := AudioFileList[0];
    lbl_Infile.Caption := ExtractFileName(sInFile);
    EnableConvertAudioButtons;
  end;

  // No extension recognised in any files
  if (iConvertableCount = 0) then
    ShowMessage(rsOpenAudio12)
  else // Inform user of how many files can be converted
  if (iConvertableCount = 1) then
    ShowMessageFmt(rsOpenAudio13, [iConvertableCount])
  else
    ShowMessageFmt(rsOpenAudio14, [iConvertableCount]);
end;

{******************************************************************************}

procedure Tmainform.cmd_OpenFolderClick(Sender: TObject);
var
  OutFileDir: string;
begin
  {$IFDEF WINDOWS}
  OutFileDir := ProgramDirectory + C_OUTFILESDIR + PathDelim;
  {$ELSE}
  OutFileDir := ProgramDirectory + C_OUTFILESDIR;
  {$ENDIF}
  {$IF Declared(lcl_major) and (lcl_major > 4)}
  SelectInFolder(OutFileDir);
  {$ENDIF}
end;


{******************************************************************************}

function Tmainform.ConvertAudioFileTo(AType: TAudioType): boolean;
  // TAudioType:=(atany,atmp3,atwav,atflac,atogg....);
  // Uses: sInFile, sOutFile,sInDir, sOutDir: string;
var
  s, sMsg, sError, sOutFileName, sATExt: string;
  iCount, iConvertedCount: integer;
  bStepping: boolean;
begin
  Result := False; // assume Failure;
  cmd_playOutPut.Enabled := False;
  cmd_OpenFolder.Enabled := False;
  sATExt := '';
  case AType of
    atmp3: sATExt := 'mp3';
    atwav: sATExt := 'wav';
    atflac: sATExt := 'flac';
    atogg: sATExt := 'ogg';
    ataiff: sATExt := 'aiff';
    atm4a: sATExt := 'm4a';
    atoga: sATExt := 'oga';
    atogv: sATExt := 'ogv';
    ataif: sATExt := 'aif';
    atmp4: sATExt := 'mp4';
  end;
  sb.SimpleText := rsConvertAudioFileTo1 + AudioFileList.Count.ToString +
    rsConvertAudioFileToa1;
  sOutFileName := rsConvertAudioFileTo2;

  sError := rsConvertAudioFileTo3 + LineEnding;
  sMsg := '';
  iConvertedCount := 0;
  bStepping := False;
  if (AudioFileList.Count = 1) then
    tmr_Progress.Enabled := True
  else
  begin
    progbar.Step := (100 div AudioFileList.Count);
    bStepping := True;
  end;

  lbl_ProgressPercent.Caption:=Format('%2d',[progbar.Position]) + '%';;
  lbl_ProgressPercent.Visible:=True;
  if bStepping then progbar.StepIt;
  Screen.Cursor := crHourGlass;
  try
    // MultipleFiles?
    for iCount := 1 to AudioFileList.Count do
    begin
      sInFile := AudioFileList[iCount - 1];
      // Same folder as Infile
      sOutFile := ChangeFileExt(sInFile, '.' + sATExt);
      sOutFileName := ExtractFilename(sOutFile);
      // Duplicate Check
      if (UpperCase(sInFile) = UpperCase(sOutFile)) then
      begin
        sMsg += rsConvertAudioFileTo4 + iCount.ToString + ') ' +
          ExtractFileName(sInFile) + rsConvertAudioFileTo5 + sOutFileName +
          LineEnding + LineEnding;
        continue;
      end;


      sOutFile := sOutDir + sOutFileName;
      // Debugging: ShowMessageFmt('Infile=%s%sOutFile=%s',[sInFile,LineEnding,sOutFile]);

      // Are we ripping an MP4 film to mp3 audio?
      if FilenameExtIs(sInFile, '.mp4', False) and (AType = atmp3) then
      begin
        tmr_Progress.Enabled := False;
        // Long confirmation message..
        if MessageDlg(Application.Title, rsConvertAudioFileTo18 + LineEnding
        + rsConvertAudioFileTo19 + LineEnding + rsConvertAudioFileTo20 + LineEnding
        + rsConvertAudioFileTo21  + LineEnding + rsConvertAudioFileTo22,
        mtConfirmation,[mbYes,mbNo],0,mbYes) = mrNo then Continue;
      end;

      case AType of
        atmp3: cmd_ConvertMP3.Caption := rsConvertAudioFileTo6;
        atwav: cmd_ConvertWAV.Caption := rsConvertAudioFileTo6;
        atflac: cmd_ConvertFLAC.Caption := rsConvertAudioFileTo6;
        atogg: cmd_ConvertOGG.Caption := rsConvertAudioFileTo6;
        ataiff: cmd_ConvertAIFF.Caption := rsConvertAudioFileTo6;
        atm4a: cmd_ConvertM4A.Caption := rsConvertAudioFileTo6;
        atoga: cmd_ConvertOGA.Caption := rsConvertAudioFileTo6;
        atogv: cmd_ConvertOGV.Caption := rsConvertAudioFileTo6;
        ataif: cmd_ConvertAIF.Caption := rsConvertAudioFileTo6;
        atmp4: cmd_ConvertMP4.Caption := rsConvertAudioFileTo6;
      end;

      sb.SimpleText := rsConvertAudioFileTo7 + ExtractFileName(sInfile) +
        rsConvertAudioFileTo8 + ExtractFileName(sOutFile + '...');
      Application.ProcessMessages;

      // ffmpeg -i input.mp4 -vn -c:a libmp3lame -q:a 2 output.mp3
      //ffmpeg -i input.mp4 -vn -c:a libmp3lame -b:a 192k output.mp3
      // Do it!
      Result := audioconvert(sInFile, sOutFile, sFFmpegPath);

      // Show progress Never reaches 100
      lbl_ProgressPercent.Caption:=Format('%2d',[progbar.Position]) + '%';;
      if bStepping then progbar.StepIt;
      Application.ProcessMessages;


      case AType of
        atmp3: cmd_ConvertMP3.Caption := rsConvertAudioFileTo9 + Uppercase(sATExt) + ')';
        atwav: cmd_ConvertWAV.Caption := rsConvertAudioFileTo9 + Uppercase(sATExt) + ')';
        atflac: cmd_ConvertFLAC.Caption := rsConvertAudioFileTo9 + Uppercase(sATExt) + ')';
        atogg: cmd_ConvertOGG.Caption := rsConvertAudioFileTo9 + Uppercase(sATExt) + ')';
        ataiff: cmd_ConvertAIFF.Caption := rsConvertAudioFileTo9 + Uppercase(sATExt) + ')';
        atm4a: cmd_ConvertM4A.Caption := rsConvertAudioFileTo9 + Uppercase(sATExt) + ')';
        atoga: cmd_ConvertOGA.Caption := rsConvertAudioFileTo9 + Uppercase(sATExt) + ')';
        atogv: cmd_ConvertOGV.Caption := rsConvertAudioFileTo9 + Uppercase(sATExt) + ')';
        ataif: cmd_ConvertAIF.Caption := rsConvertAudioFileTo9 + Uppercase(sATExt) + ')';
        atmp4: cmd_ConvertMP4.Caption := rsConvertAudioFileTo9 + Uppercase(sATExt) + ')';
      end;

      Application.ProcessMessages;

      // Bail out here to next file
      if Result = False then
      begin
        sMsg += rsConvertAudioFileTo10 + ExtractFilename(sInfile) + LineEnding;
        Continue;
      end;

      Inc(iConvertedCount);
    {
    DEPRECATED
    sOutFileName := ExtractFilename(sOutFile);
    sOutATFile := sOutDir + sOutFileName;
    // Copy TO OutFiles folder and delete sOutFile.atExt from App Folder
    if CopyFile(sOutFile, sOutATFile) then
      if FileExists(sOutATFile) then
      begin
        DeleteFile(sOutFile);
        sOutFile := sOutATFile;
        lbl_Outfile.Caption := sOutFileName;
        sb.SimpleText := 'Ready to Play ' + sOutFileName;
        cmd_playOutPut.Enabled := True;
        cmd_OpenFolder.Enabled := True;
      end
      else
        cmd_playOutPut.Enabled := False;
}
    end; // of for multiple files loop
  finally
    Screen.Cursor := crDefault;
    tmr_Progress.Enabled := False;
    lbl_ProgressPercent.Visible:=False;
    progbar.position := 0;
  end;
  // Any duplicate file(s)?
  if sMsg.Length > 0 then ShowMessage(sError + sMsg);
  s := rsConvertAudioFileTo11;

  if iConvertedCount = 0 then Exit; // Bail

  sOutFileName := ExtractFilename(sOutFile);
  if iConvertedCount = 1 then
    // Only One File
  begin
    s := ExtractFileName(AudioFileList[AudioFileList.Count - 1]);
    lbl_Infile.Caption := s;
    lbl_Outfile.Caption := sOutFileName;
    sb.SimpleText := rsConvertAudioFileTo12 + sOutFileName;
  end;
  if iConvertedCount > 1 then
    // Multiple Files
  begin
    s := '(' + AudioFileList.Count.ToString + rsConvertAudioFileTo13 +
      rsConvertAudioFileTo14 + ExtractFileName(AudioFileList[AudioFileList.Count - 1]);
    lbl_Infile.Caption := s;
    s := '(' + AudioFileList.Count.ToString + rsConvertAudioFileTo13 +
      rsConvertAudioFileTo14 + sOutFileName;
    lbl_Outfile.Caption := s;
    sb.SimpleText := iConvertedCount.ToString + rsConvertAudioFileTo17 +
      sOutFileName;
    ShowMessage(sb.SimpleText);
  end;
  if (iConvertedCount > 0) then
  begin
    cmd_playOutPut.Enabled := True;
    cmd_OpenFolder.Enabled := True;
  end;
end;

{******************************************************************************}

procedure Tmainform.cmd_ConvertMP3Click(Sender: TObject);
begin
  ConvertAudioFileTo(atmp3);
end;

{******************************************************************************}

procedure Tmainform.cmd_ConvertAIFFClick(Sender: TObject);
begin
  ConvertAudioFileTo(ataiff);
end;

{******************************************************************************}

procedure Tmainform.cmd_ConvertM4AClick(Sender: TObject);
begin
  ConvertAudioFileTo(atm4a);
end;

{******************************************************************************}

procedure Tmainform.cmd_ConvertMP4Click(Sender: TObject);
begin
  ConvertAudioFileTo(atmp4);
end;

{******************************************************************************}

procedure Tmainform.cmd_ConvertOGAClick(Sender: TObject);
begin
  ConvertAudioFileTo(atoga);
end;

{******************************************************************************}

procedure Tmainform.cmd_ConvertOGGClick(Sender: TObject);
begin
  ConvertAudioFileTo(atogg);
end;

{******************************************************************************}

procedure Tmainform.cmd_ConvertOGVClick(Sender: TObject);
begin
  ConvertAudioFileTo(atogv);
end;


{******************************************************************************}

procedure Tmainform.cmd_ConvertAIFClick(Sender: TObject);
begin
  ConvertAudioFileTo(ataif);
end;

{******************************************************************************}

procedure Tmainform.cmd_ConvertFLACClick(Sender: TObject);
begin
  ConvertAudioFileTo(atflac);
end;

{******************************************************************************}

procedure Tmainform.cmd_ConvertWAVClick(Sender: TObject);
begin
  ConvertAudioFileTo(atwav);
end;

{******************************************************************************}

procedure Tmainform.cmd_playInputClick(Sender: TObject);
begin
  // Use OS default player
  if ExtractFileExt(sInFile) = '.oga' then
  begin
    ShowMessage(rscmd_playInputClick1 + ExtractFileName(sInFile));
    Exit;
  end;
  if FileExists(sInFile) then OpenDocument(sInFile)
  else
    ShowMessage(ExtractFileName(sInFile) + rscmd_playInputClick2);
  sb.SimpleText := rscmd_playInputClick3 + ExtractFileName(sInFile);

end;

{******************************************************************************}

procedure Tmainform.cmd_playOutPutClick(Sender: TObject);
{
Var
  //Proc:TASyncProcess;
  Proc:TProcess;
}
begin
  {$IFDEF WINDOWS}
  sffPlayPath:=ProgramDirectory + PathDelim + C_LGPLDIR + PathDelim + 'ffplay.exe';
  {$ELSE}
  sffPlayPath := ProgramDirectory + C_LGPLDIR + PathDelim + 'ffplay';
  {$ENDIF}
  {  CANNOT GET ENBEDDED PLAYER ffPLAY TO WORK!

  //Proc:=TASyncProcess.Create(Nil);
  Proc:=TProcess.Create(Nil);
  TRY
    Proc.Executable := sffPlayPath;
    Proc.Parameters.Add('-i');
    Proc.Parameters.Add(sOutFile);
    Proc.Parameters.Add('-autoexit');
    Proc.Parameters.Add('-vn');
    Proc.Parameters.Add('-sn');
    Proc.Parameters.Add('-nodisp');
    Proc.Options := [poNoConsole,poPassInput];
    //ShowMessage(Proc.CommandLine);
    TRY
     Proc.Execute;
    Except
      On E:Exception do
       ShowMessageFmt('Unble to play %s. Reason: %s',[sOutFile,E.Message]);
    end;
  finally
    FreeAndNil(Proc);
  end;
  }

  // Use OS default player
  if ExtractFileExt(sOutFile) = '.oga' then
  begin
    ShowMessage(rscmd_playOutPutClick1 + ExtractFileName(sOutFile));
    Exit;
  end;

  if FileExists(sOutFile) then
  begin
    if OpenDocument(sOutFile) then
      sb.SimpleText := rscmd_playOutPutClick2 + ExtractFileName(sOutFile)
    else
      sb.SimpleText := rscmd_playOutPutClick3 + ExtractFileName(sOutFile);
  end
  else
  begin
    ShowMessage(ExtractFileName(sOutFile) + rscmd_playOutPutClick4);
    sb.SimpleText := rscmd_playOutPutClick5 + ExtractFileName(sOutFile);
  end;

end;

{******************************************************************************}

function Tmainform.UnzipFFmpeg: boolean;
var
  unzip: TUnZipper;
  sUnZipFileName: string;
begin
  AppDir := ProgramDirectory;
  Result := False;
  unzip := TUnZipper.Create;
  {$IFDEF WINDOWS}
     sUnZipFileName:=AppDir + 'win_lgplffmpeg.zip';
  {$ELSE}
  sUnZipFileName := AppDir + 'linux_lgplffmpeg.zip';
  {$ENDIF}
  try
    try
      if FileExists(sUnZipFileName) then
      begin
        unzip.UnZip(sUnZipFileName);
        Result := True;
      end
      else
        ShowMessage(rsUnzipFFmpeg1 + LineEnding + sUnZipFileName);
    except
      On E: Exception do
        ShowMessageFmt(rsUnzipFFmpeg2, [sUnZipFileName]);
    end;
  finally
    FreeAndNil(unzip);
  end;
end;


procedure Tmainform.mnuHelp_LicenceClick(Sender: TObject);
var
  resStream: TResourceStream;
begin
  if FileExists('ACLICENCE.TXT') then
  begin
    OpenDocument('ACLICENCE.TXT');
    Exit;
  end;

  // First Time Run
  try
    resStream := TResourceStream.Create(HINSTANCE, 'LICENCE', RT_RCDATA);
    // Handle case when stream is empty...
    if (resStream = nil) or (resStream.Size = 0) then
    begin
      ShowMessageFmt(rsmnuHelp_LicenceClick1, ['README']);
      Exit;
    end;
    resStream.SaveToFile('ACLICENCE.TXT');
    if FileExists('ACLICENCE.TXT') then
      OpenDocument('ACLICENCE.TXT');
  finally
    FreeAndNil(resStream);
  end;
end;

{******************************************************************************}

{ DEPRECATED
procedure Tmainform.SetUpHelp;
Var
   Browser,params:String;
begin
  HelpDatabase := tHTMLHelpDatabase.Create(self);
  HelpDatabase.KeywordPrefix := 'html/';
  HelpDatabase.BaseURL:='file://help/';
  HelpDatabase.AutoRegister:=TRUE;

  HelpViewer := tHTMLBrowserHelpViewer.CREATE(self);
  HelpViewer.BrowserParams := '%s';
  HelpViewer.FindDefaultBrowser(Browser,params);
  HelpViewer.BrowserPath:=Browser;
  HelpViewer.AutoRegister:=TRUE;
  mainform.helpfile:=ProgramDirectory + '/help/index.html';
end;
}

{******************************************************************************}

procedure Tmainform.cmd_HelpClick(Sender: TObject);
// Help files are unpacked from resources
// Change by editing files in ProjectDir/help
begin
  OpenURL(AppDir + 'help/index.html');
end;

{******************************************************************************}

procedure Tmainform.FormCreate(Sender: TObject);
var
  FFmpegName: string;
begin
  // Set up Visuals
  Icon := Application.Icon;
  Caption := Application.Title;
  // Icon
  img_icon.Left := Width - 58;
  img_icon.Picture.Assign(Application.Icon);
  img_icon.Picture.Icon.Current :=
    img_icon.Picture.Icon.GetBestIndexForSize(Size(img_icon.Width, img_icon.Height));

  { DEPRECATED
  SetUpHelp;
  }


  // Set up directories
  {$IFDEF WINDOWS}
  AppDir := ProgramDirectory + PathDelim;
  {$ELSE}
  AppDir := ProgramDirectory;
  {$ENDIF}
  if not DirectoryExists(AppDir + C_LGPLDIR) then
    ForceDirectory(AppDir + C_LGPLDIR);
  if not DirectoryExists(AppDir + C_INFILESDIR) then
    ForceDirectory(AppDir + C_INFILESDIR);
  if not DirectoryExists(AppDir + C_OUTFILESDIR) then
    ForceDirectory(AppDir + C_OUTFILESDIR);
  if not DirectoryExists(AppDir + C_HELPDIR) then
    ForceDirectory(AppDir + C_HELPDIR);
  HelpDir := AppendPathDelim(AppDir + C_HELPDIR);

  // Set form vars
  sInDir := AppendPathDelim(AppDir + C_INFILESDIR);
  sOutDir := AppendPathDelim(AppDir + C_OUTFILESDIR);
  iProgress := 0;

  { Already done in .lpr
  if not DirectoryExists(AppDir + C_i8nDIR) then
    ForceDirectory(AppDir + C_i8nDIR);
  }
  // Get the correct FFmpeg executable
  {$IFDEF WINDOWS}
     FFmpegName:='ffmpeg.exe';
  {$ELSE}
  FFmpegName := 'ffmpeg';
  {$ENDIF}
  sFFmpegPath := AppendPathDelim(AppDir + C_LGPLDIR) + FFmpegName;

  sb.SimpleText := rsFormCreate1 + Application.Title;

  // Menu items that access resources
  if readmeform.ResourceExists('README', RT_RCDATA) then
    mnuHelp_ReadMe.Enabled := True;
  if readmeform.ResourceExists('LICENCE', RT_RCDATA) then
    mnuHelp_Licence.Enabled := True;


  // MultipleFiles
  AudioFileList := TStringList.Create;

  // Only works in Laz 5 and above
  {$IF Declared(lcl_major) and (lcl_major > 4)}
  cmd_OpenFolder.Visible := True;
  {$ENDIF}

  // Normal run - finish here
  if not FileExists(sFFmpegPath) then
    // First Time Run or user deleted FFmpeg
  begin
    MessageDlg(rsFormCreate2, rsFormCreate3 + LineEnding + AppDir +
      C_LGPLDIR + PathDelim + FFmpegName,
      mtWarning, [mbOK], 0);
    MessageDlg(rsFormCreate4, rsFormCreate5 + mnuFile_FFmpegDownload.Caption +
      rsFormCreate6 + LineEnding + rsFormCreate7 + FFmpegName +
      rsFormCreate8, mtInformation, [mbOK], 0);
    // Offer to use Zipfiles of FFmpeg V9
    if MessageDlg(Application.Title, rsFormCreate9, mtConfirmation,
      [mbYes, mbNo], 0) = mrYes then
    begin
      MessageDlg(rsFormCreate10 + FFmpegName,
        rsFormCreate11, mtInformation, [mbOK], 0);
      sb.SimpleText := rsFormCreate12 + FFmpegName + '....';
      Screen.Cursor := crHourGlass;
      Application.ProcessMessages;
      if UnzipFFmpeg then ShowMessage(rsFormCreate13 + FFmpegName +
          rsFormCreate14 + lineEnding + rsFormCreate15);
      sb.SimpleText := rsFormCreate1 + Application.Title;
      Screen.Cursor := crDefault;
      Application.ProcessMessages;
    end;
  end;
end;

procedure Tmainform.FormDestroy(Sender: TObject);
begin
  FreeAndNil(AudioFileList);
end;

{******************************************************************************}

procedure Tmainform.CloseForm(Sender: TObject);
begin
  Close;
end;

{******************************************************************************}

function Tmainform.AllowedAudioExtension(AtestFile: string): boolean;
var
  iAllowedCount: integer;
begin
  Result := False;
  for iAllowedCount := LOW(C_ALLOWEDAUDIOEXT) to HIGH(C_ALLOWEDAUDIOEXT) do
  begin
    // FOR EACH  C_ALLOWEDAUDIOEXT[iCount]
    // Dropped file should be an allowed audio file
    if (CompareFileExt(AtestFile, C_ALLOWEDAUDIOEXT[iAllowedCount], False) = 0) then
    begin
      Result := True;
      exit;
    end;
  end;
end;

{******************************************************************************}

procedure Tmainform.FormDropFiles(Sender: TObject; const FileNames: array of string);
// You can drop a mixture of File types
var
  iFileNamesCount: integer;
  bFoundAllowedFile: boolean;
  iConvertableCount: integer;
  // Add more extensions here if you code them
begin
  if High(FileNames) = -1 then Exit;

  AudioFileList.Clear;
  // Add more MultipleFiles?
  iConvertableCount := 0;
  bFoundAllowedFile := False;
  // Iterate through the Dropped Files list (may be 0 or 1)
  for iFileNamesCount := LOW(FileNames) to HIGH(FileNames) do
  begin
    // FOR EACH FileNames[iFileNamesCount]
    bFoundAllowedFile := AllowedAudioExtension(FileNames[iFileNamesCount]);
    if bFoundAllowedFile then
    begin
      // Only add a file with an allowed extension
      AudioFileList.Add(FileNames[iFileNamesCount]);
      Inc(iConvertableCount);
    end;
  end; // Of for FileNames Loop

  if AudioFileList.Count > 0 then
  begin
    // We have at least 1 audio file
    sInFile := AudioFileList[0];
    lbl_Infile.Caption := ExtractFileName(sInFile);
    EnableConvertAudioButtons;
  end;

  // No extension recognised in any files
  if (iConvertableCount = 0) then
    ShowMessage(rsFormDropFiles1)
  else
    ShowMessageFmt(rsFormDropFiles2, [iConvertableCount]);
end;

procedure Tmainform.FormShow(Sender: TObject);
begin
  // Unpack help (cmd_Help initially invisible)
  if FileExists(HelpDir + 'index.html') then
  begin
    cmd_Help.Visible := True;
    mnu_Help.Visible := True;
  end
  else
  begin
    // First time run
    if readmeform.ResourceExists('README', RT_RCDATA) then
    begin
      readmeform.SetReadMeResName('README');
      if readmeform.AssignReadmeText then
      begin
        cmd_Help.Visible := True;
        mnu_Help.Visible := True;
      end;
    end;
  end;

  if ParamCount > 0 then
  begin
    if ParamStr(1) = '--lang=en' then
    begin
      SetDefaultLang('en');
      ReadmeForm.SetReadMeResName('README_EN');
      ReadmeForm.AssignReadmeText;
      mnuLang_English.Enabled := True;
      mnuLang_Spanish.Enabled := False;
      mnuLang_German.Enabled := False;
    end;
    if ParamStr(1) = '--lang=es' then
    begin
      SetDefaultLang('es');
      ReadmeForm.SetReadMeResName('README_ES');
      ReadmeForm.AssignReadmeText;
      mnuLang_English.Enabled := False;
      mnuLang_Spanish.Enabled := True;
      mnuLang_German.Enabled := False;
    end;
    if ParamStr(1) = '--lang=de' then
    begin
      SetDefaultLang('de');
      ReadmeForm.SetReadMeResName('README_DE');
      ReadmeForm.AssignReadmeText;
      mnuLang_English.Enabled := False;
      mnuLang_Spanish.Enabled := False;
      mnuLang_German.Enabled := True;
    end;
  end;
  mainform.refresh;
  Application.ProcessMessages;

end;

{******************************************************************************}

procedure Tmainform.RestoreStatusBar(Sender: TObject);
begin
  sb.SimpleText := rsRestoreStatusBar1 + Application.Title;
end;

{******************************************************************************}

procedure Tmainform.tmr_ProgressStartTimer(Sender: TObject);
begin
  iProgress := 0;
  progbar.position := 0;
end;

{******************************************************************************}

procedure Tmainform.tmr_ProgressTimer(Sender: TObject);
begin
  Inc(iProgress, 10);
  if iProgress > 100 then iProgress := 0;
  progbar.position := iProgress;
  Application.ProcessMessages;
end;

{******************************************************************************}

procedure Tmainform.HintToStatusBar(Sender: TObject);
begin
  if Sender is TControl then sb.SimpleText := Tcontrol(Sender).Hint;
end;

{******************************************************************************}

procedure Tmainform.mnuFile_FFmpegDownloadClick(Sender: TObject);
begin
  OpenURL('https://github.com/FFmpeg-Builds/FFmpeg-Builds/releases');
end;

{******************************************************************************}

procedure Tmainform.mnuHelp_AboutClick(Sender: TObject);
begin
  MakeAbout; // Construct About Window and show it.
end;

{******************************************************************************}

procedure Tmainform.mnuHelp_ReadMeClick(Sender: TObject);
begin
  ReadMeForm.ShowModal;
end;

{******************************************************************************}

procedure Tmainform.mnuLang_EnglishClick(Sender: TObject);
begin
  SetDefaultLang('en');
  ReadmeForm.SetReadMeResName('README_EN');
  ReadmeForm.AssignReadmeText;
  {$IFDEF WINDOWS}
      GetLocaleFormatSettings($809, DefaultFormatSettings);
  {$ENDIF}
  mnuLang_German.Enabled := False;
  mnuLang_Spanish.Enabled := False;
  Application.ProcessMessages;
  mainform.refresh;
end;

{******************************************************************************}

procedure Tmainform.mnuLang_GermanClick(Sender: TObject);
begin
  SetDefaultLang('de');
  ReadmeForm.SetReadMeResName('README_DE');
  ReadmeForm.AssignReadmeText;
  {$IFDEF WINDOWS}
    GetLocaleFormatSettings(1034, DefaultFormatSettings);
  {$ENDIF}
  mnuLang_Spanish.Enabled := False;
  mnuLang_English.Enabled := False;
  Application.ProcessMessages;
  mainform.refresh;
end;

{******************************************************************************}

procedure Tmainform.mnuLang_SpanishClick(Sender: TObject);
begin
  SetDefaultLang('es');
  ReadmeForm.SetReadMeResName('README_ES');
  ReadmeForm.AssignReadmeText;
  {$IFDEF WINDOWS}
    GetLocaleFormatSettings(1034, DefaultFormatSettings);
  {$ENDIF}
  mnuLang_German.Enabled := False;
  mnuLang_English.Enabled := False;
  Application.ProcessMessages;
  mainform.refresh;
end;

{******************************************************************************}

initialization
  begin
    SetDefaultLang('', '', '', True);
  end;

  {****************************** ENDOFFILE *************************************}

end.
