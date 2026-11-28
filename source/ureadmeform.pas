unit ureadmeform;
{ Displays a README text resource if present

Language-aware
==============
V2026.11.27
Example Code:
SetDefaultLang('es');
ReadmeForm.SetReadMeResName('README_ES');
ReadmeForm.AssignReadmeText;

  Copyright (C)2026 minesadorada @ Lazarus Forum
  100% Human Code.  No A.I.
}

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, ExtCtrls, Buttons,
  // Needed for resource management
  LResources, LCLType, StdCtrls;

type

  { TReadmeForm }

  TReadmeForm = class(TForm)
    cmd_Close: TBitBtn;
    memo_readme: TMemo;
    procedure FormCreate(Sender: TObject);
  private
    sREADMEResName: string;
  public
    // Reads into a Resource Stream and then assigns to a string
    function AssignReadmeText: boolean;

    // Calling form should use this to enable/disable a ReadMe button
    // If readmeform.ResourceExists('README',RT_RCDADA) then ReadmeButton.Visible=TRUE
    function ResourceExists(aValue: string; aResourceType: pchar): boolean;
    // By default, OnCreate uses 'README', but you can use this
    // to change it to 'README_ES' for instance
    procedure SetReadMeResName(aValue: string);
    function MakeHTMLHelpFileFromReadMe(resName: string): boolean;

  end;

const
  C_HELPDIR = 'help';
  C_HELPSTART = '<!DOCTYPE html>' + LineEnding + '<html lang="en">' +
    '<head>' + LineEnding +
    '<meta name="viewport" content="width=device-width,initial-scale=1">' +
    LineEnding + '<meta charset="utf-8"> ' + LineEnding +
    '<meta name="generator" content="CoffeeCup HTML Editor (www.coffeecup.com)">' +
    LineEnding + '<meta name="dcterms.created" content="Fri, 27 Nov 2026 10:36:11 GMT"> '
    + LineEnding + '<meta name="description" content="">' + LineEnding +
    '<meta name="keywords" content="">' + LineEnding + '  <title>HELP</title>' +
    LineEnding + '<!--[if IE]> ' + LineEnding +
    '<script src="http://html5shim.googlecode.com/svn/trunk/html5.js"></script> ' +
    LineEnding + '<![endif]-->' + LineEnding + '</head>' + LineEnding + '<body>';
  C_HELPEND = '</body></html>';



var
  ReadmeForm: TReadmeForm;

implementation

uses LazFileUtils, FileUtil, StrUtils;
  {$R *.lfm}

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

{ TReadmeForm }

function TReadmeForm.MakeHTMLHelpFileFromReadMe(resName: string): boolean;
// Constructs an html help file from a README.TXT
var
  iCount: integer;
  HTMLFile,AppDir, HelpDir, CurrLine: string;
  HTMLStringList: TStrings;
  bScreenShot: boolean;
begin
  Result := False; // Assume Failure
  if memo_readme.Lines.Count = 0 then Exit;
  if not ResourceExists(resName, RT_RCDATA) then Exit;
  AppDir := AppendPathDelim(ProgramDirectory);

  if not DirectoryExists(AppDir + C_HELPDIR) then
    ForceDirectory(AppDir + C_HELPDIR);
  HelpDir := AppendPathDelim(AppDir + C_HELPDIR);
  // Is screenshot.png in the Project Directory and added as a resource?
  bScreenShot := False; // Assume failure
  if not FileExists(HelpDir + 'screenshot.png') then
  begin
    if ResourceExists('SCREENSHOT', RT_RCDATA) then
      if ResToFile('SCREENSHOT', HelpDir + 'screenshot.png', True) then
        bScreenShot := True;
  end
  else
    bScreenShot := True;;

  HTMLStringList := TStringList.Create;
  try
    HTMLFile := HelpDir + 'index.html';
    // <head> stuff
    HTMLStringList.Add(C_HELPSTART);

    // Optional
    if bScreenShot then
    begin
      CurrLine :=
        '<img src="screenshot.png" width="348" height="552" alt="ScreenShot" title="Application Screenshot" align="top" />';
      HTMLStringList.Add(CurrLine);
      CurrLine := '<hr />';
      HTMLStringList.Add(CurrLine);
    end;

    // Replace tokens ***=h1 **=h2 *..*=h3, *=h5 :=br ;=Comment
    for iCount := 1 to memo_readme.Lines.Count do
    begin
      CurrLine := memo_readme.Lines[iCount - 1];
      if CurrLine.StartsWith(';') then continue;

      if (CurrLine.StartsWith('*** ') AND CurrLine.EndsWith(' ***')) then
      // Heading 1
      begin
        CurrLine := AnsiReplaceText(CurrLine, '*** ', '<h1>');
        CurrLine := AnsiReplaceText(CurrLine, ' ***', '</h1>');
        HTMLStringList.Add(CurrLine);
        Continue;
      end;

      if (CurrLine.StartsWith('** ') AND CurrLine.EndsWith(' **')) then
      // Heading 2
      begin
        CurrLine := AnsiReplaceText(CurrLine, ' **', '</h2>');
        CurrLine := AnsiReplaceText(CurrLine, '** ', '<h2>');
        HTMLStringList.Add(CurrLine);
        Continue;
      end;

      if (CurrLine.StartsWith('* ') AND CurrLine.EndsWith(' *')) then
      // Heading 3
      Begin
         CurrLine := AnsiReplaceText(CurrLine, '* ', '<h3>');
         CurrLine := AnsiReplaceText(CurrLine, ' *', '</h3>');
         HTMLStringList.Add(CurrLine);
         Continue;
      End;

      if CurrLine.StartsWith('* ') then
      // Heading 5
      Begin
        CurrLine := AnsiReplaceText(CurrLine, '* ', '<h4> - ');
        CurrLine := CurrLine + '</h4>';
        HTMLStringList.Add(CurrLine);
        Continue
      End;

      if CurrLine.StartsWith(':') then
        CurrLine := AnsiReplaceText(CurrLine, ':', '<br/>');

      // Add (possibly altered) line
      HTMLStringList.Add(CurrLine);
    end;

    HTMLStringList.Add(C_HELPEND);
    HTMLStringList.SaveToFile(HTMLFile);
    // Success!
    Result := True;
  finally
    FreeAndNil(HTMLStringList);
  end;
end;

function TReadmeForm.ResourceExists(aValue: string; aResourceType: pchar): boolean;
begin
  Result := False;
  if (FindResource(HInstance, PChar(aValue), aResourceType) > 0) then Result := True;
end;

procedure TReadmeForm.SetReadMeResName(aValue: string);
begin
  // Project Options Resources
  // README_ES, README_UK etc
  sREADMEResName := aValue;
end;

function TReadmeForm.AssignReadmeText: boolean;
var
  resStream: TResourceStream;
  sz: string;
begin
  try
    resStream := nil;
    Result := False;
    try
      resStream := TResourceStream.Create(HINSTANCE, sREADMEResName, RT_RCDATA);
      // Handle case when stream is empty...
      if (resStream = nil) or (resStream.Size = 0) then
      begin
        ShowMessageFmt('Cannot load resource named %s', [sREADMEResName]);
        Exit;
      end;
      SetString(sz, pansichar(resStream.Memory), resStream.Size);
      memo_readme.Text := sz;
    except
      On E: EresNotFound do ShowMessageFmt(
          'Please add your readme.txt as a Resource named %s', [sREADMEResName]);
    end;
  finally
    FreeAndNil(resStream);
  end;
  // Make the appropriate help html file in /help
  Result := MakeHTMLHelpFileFromReadMe(sREADMEResName);
  sz:= AnsiReplaceText(sz, ':','');
  // sz:= AnsiReplaceText(sz, ' *','');
  memo_readme.Text := sz;
end;

procedure TReadmeForm.FormCreate(Sender: TObject);
begin
  // No need to do this more than once
  sREADMEResName := 'README';
  if memo_readme.Text = '' then
    AssignReadmeText;
end;

end.
