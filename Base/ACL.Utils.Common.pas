////////////////////////////////////////////////////////////////////////////////
//
//  Project:   Artem's Components Library aka ACL
//             v7.0
//
//  Purpose:   General Utilities and Types
//
//  Author:    Artem Izmaylov
//             © 2006-2026
//             www.aimp.ru
//
//  FPC:       OK
//
unit ACL.Utils.Common;

{$I ACL.Config.inc}
{$WARN SYMBOL_PLATFORM OFF}

interface

uses
{$IFDEF FPC}
  InterfaceBase,
  LCLIntf,
  LCLType,
  Process,
{$ENDIF}
{$IFDEF LCLGtk3}
  LazGLib2,
{$ENDIF}
{$IFDEF MSWINDOWS}
  Winapi.PsAPI,
  Winapi.Windows,
{$ELSEIF DEFINED(LINUX)}
  dl,
  BaseUnix,
  Unix,
{$ENDIF}
  // System
  {System.}Classes,
  {System.}Math,
  {System.}SysUtils,
  {System.}Types,
  {System.}TypInfo,
  System.AnsiStrings,
  System.UITypes;

const
  SIZE_ONE_KILOBYTE = 1024;
  SIZE_ONE_MEGABYTE = SIZE_ONE_KILOBYTE * SIZE_ONE_KILOBYTE;
  SIZE_ONE_GIGABYTE = SIZE_ONE_KILOBYTE * SIZE_ONE_MEGABYTE;

  InvalidPoint: TPoint = (X: -1; Y: -1);
  InvalidSize: TSize = (cx: -1; cy: -1);
  InvalidRect: TRect = (Left: -1; Top: -1; Right: -1; Bottom: -1);
  NullPoint: TPoint = (X: 0; Y: 0);
  NullRect: TRect = (Left: 0; Top: 0; Right: 0; Bottom: 0);
  NullSize: TSize = (cx: 0; cy: 0);
  Signs: array[Boolean] of Integer = (-1, 1);

  MaxWord = High(Word);

{$IFDEF MSWINDOWS}
  E_ABORT = Winapi.Windows.E_ABORT;
  E_ACCESSDENIED = Winapi.Windows.E_ACCESSDENIED;
  E_FAIL = Winapi.Windows.E_FAIL;
  E_HANDLE = Winapi.Windows.E_HANDLE;
  E_NOTIMPL = Winapi.Windows.E_NOTIMPL;
  E_OUTOFMEMORY = Winapi.Windows.E_OUTOFMEMORY;
  E_INVALIDARG = Winapi.Windows.E_INVALIDARG;
  E_PENDING = Winapi.Windows.E_PENDING;
  E_POINTER = Winapi.Windows.E_POINTER;

  SEM_FAILCRITICALERRORS = Winapi.Windows.SEM_FAILCRITICALERRORS;

  ERROR_ALREADY_EXISTS    = Winapi.Windows.ERROR_ALREADY_EXISTS;
  ERROR_HANDLE_DISK_FULL  = Winapi.Windows.ERROR_HANDLE_DISK_FULL;
  ERROR_PATH_NOT_FOUND    = Winapi.Windows.ERROR_PATH_NOT_FOUND;
  ERROR_SHARING_VIOLATION = Winapi.Windows.ERROR_SHARING_VIOLATION;
  ERROR_WRITE_FAULT       = Winapi.Windows.ERROR_WRITE_FAULT;
{$ELSE}
  E_ABORT = HRESULT($80004004);
  E_ACCESSDENIED = HRESULT($80070005);
  E_FAIL = HRESULT($80004005);
  E_OUTOFMEMORY = HRESULT($8007000E);
  E_HANDLE = HRESULT($80070006);
  E_NOTIMPL = HRESULT($80004001);
  E_INVALIDARG = HRESULT($80070057);
  E_PENDING = HRESULT($8000000A);
  E_POINTER = HRESULT($80004003);

  SEM_FAILCRITICALERRORS = 0; // just a stub

  ERROR_ALREADY_EXISTS    = 183;
  ERROR_HANDLE_DISK_FULL  = 39;
  ERROR_PATH_NOT_FOUND    = 3;
  ERROR_SHARING_VIOLATION = 32;
  ERROR_WRITE_FAULT       = 29;
{$ENDIF}

{$IFDEF FPC}
type
  TProc = reference to procedure;
  TProc<T> = reference to procedure (Arg1: T);
  TProc<T1,T2> = reference to procedure (Arg1: T1; Arg2: T2);
  TProc<T1,T2,T3> = reference to procedure (Arg1: T1; Arg2: T2; Arg3: T3);
  TProc<T1,T2,T3,T4> = reference to procedure (Arg1: T1; Arg2: T2; Arg3: T3; Arg4: T4);

  TFunc<TResult> = reference to function: TResult;
  TFunc<T,TResult> = reference to function (Arg1: T): TResult;
  TFunc<T1,T2,TResult> = reference to function (Arg1: T1; Arg2: T2): TResult;
  TFunc<T1,T2,T3,TResult> = reference to function (Arg1: T1; Arg2: T2; Arg3: T3): TResult;
  TFunc<T1,T2,T3,T4,TResult> = reference to function (Arg1: T1; Arg2: T2; Arg3: T3; Arg4: T4): TResult;

  TPredicate<T> = reference to function (Arg1: T): Boolean;
{$ENDIF}

type
  TConsumerC<T> = reference to procedure (const Arg: T);
  TConsumerC<T1, T2> = reference to procedure (const Arg1: T1; const Arg2: T2);
  TPredicateC<T> = reference to function (const Arg: T): Boolean;
  TObjHashCode = {$IFDEF FPC}PtrInt{$ELSE}Integer{$ENDIF};

{$SCOPEDENUMS ON}
  TACLBoolean = (Default, False, True);
{$SCOPEDENUMS OFF}

  TObjHandle = type NativeUInt;
  PObjHandle = ^TObjHandle;
  TWndHandle = HWND; // to avoid direct references to Winapi

{$IFNDEF DELPHI120}
  PInterface = ^IInterface;
{$ENDIF}

const
  acDefault = TACLBoolean.Default;
  acFalse = TACLBoolean.False;
  acTrue = TACLBoolean.True;

type

  { IObject }

  IObject = interface
  ['{4944656C-7068-6954-6167-4F626A656374}']
    function GetObject: TObject;
  end;

  TACLStringEnumMethod = procedure (const S: string) of object;
  TACLStringEnumProc = reference to procedure (const S: string);

  TACLBooleanHelper = record helper for TACLBoolean
  public
    function ActualValue(ADefault: Boolean): Boolean;
    class function From(AValue: Boolean): TACLBoolean; static;
  end;

  { TACLProcess }

  TExecuteOption = (eoWaitForTerminate, eoShowGUI, eoAbortIfHangs);
  TExecuteOptions = set of TExecuteOption;

  TACLProcess = class
  strict private
  {$IF DEFINED(LINUX) AND NOT DEFINED(LCLGtk3)}
    class procedure ChildSignalHandler(signal: longint;
      info: psiginfo; context: psigcontext); cdecl; static;
  {$ENDIF}
  public
    class constructor Create;
    class function Execute(const ACmdLine: string; ALog: TACLStringEnumMethod;
      AOptions: TExecuteOptions = [eoShowGUI]): LongBool; overload;
    class function Execute(const ACmdLine: string;
      AOptions: TExecuteOptions = [eoShowGUI]; AOutputData: TStream = nil;
      AErrorData: TStream = nil; AExitCode: PCardinal = nil): LongBool; overload;
    class function ExecuteToString(const ACmdLine: string): string;
  {$IFDEF MSWINDOWS}
    class function IsArm64: LongBool; overload;
    class function IsWow64: LongBool; overload;
    class function IsWow64(AProcess: THandle): LongBool; overload;
    class function IsWow64Window(AWindow: TWndHandle): LongBool;
    class function Wow64SetFileSystemRedirection(AValue: Boolean): LongBool;
  {$ENDIF}
  end;

  { TACLEnumHelper }

  TACLEnumHelper = class
  public
    class function GetValue<T>(const Value: T): Integer; static;
    class function SetValue<T>(const Value: Integer): T; static;
  end;

  { Safe }

  Safe = class
  public
    class function AreEquals(AObj1, AObj2: TObject): Boolean;
    class function Cast(AObject: TObject; AClass: TClass; out AValue): Boolean; inline;
    class function CastOrNil<T: class>(AObject: TObject): T; inline;
    class procedure Call(AMethod: TThreadMethod);
    class procedure FreeObject({$IFDEF FPC}constref{$ELSE}const [ref]{$ENDIF} AObject: TObject);
    class procedure Release(AIntf: PInterface);
    class procedure WeakRelease(AIntf: PInterface);
    class function ToString(AObject: TObject{nullable}): string; reintroduce;
  end;

const
{$IF DEFINED(MSWINDOWS)}
  ExeExt = '.exe';
  LibExt = '.dll';
{$ELSEIF DEFINED(LINUX)}
  ExeExt = '';
  LibExt = '.so';
{$ENDIF}

var
  InvariantFormatSettings: TFormatSettings;

// HMODULE
procedure acFreeLibrary(var ALibHandle: HMODULE);
function acGetProcAddress(ALibHandle: HMODULE; AProcName: PChar): Pointer; overload;
function acGetProcAddress(ALibHandle: HMODULE; AProcName: PChar; var AResult: Boolean): Pointer; overload;
function acLoadLibrary(const AFileName: string; AErrorText: PString = nil): HMODULE;
{$IFDEF LINUX}
function acFindLibrary(const AFileName: string): string;
{$ENDIF}
{$IFDEF MSWINDOWS}
function acModuleFileName(AModule: HMODULE): string; inline;
{$ENDIF}
function acModuleHandle(const AFileName: string): HMODULE;

// Window Handles
function acFindWindow(const AClassName: string): TWndHandle;
function acIsOurWindow(AWnd: TWndHandle): Boolean;
function acGetClassName(AWnd: TWndHandle): string;
function acGetWindowRect(AWnd: TWndHandle): TRect;
{$IFDEF MSWINDOWS}
function acGetProcessFileName(AWnd: TWndHandle; out AFileName: string): Boolean;
{$ENDIF}

// System
procedure MinimizeMemoryUsage;
procedure ZeroMemory(Data: Pointer; Size: Integer);

// Interfaces
procedure acGetInterface(const Instance: IInterface; const IID: TGUID; out Intf); overload;
procedure acGetInterface(const Instance: TObject; const IID: TGUID; out Intf); overload;
function acGetInterfaceEx(const Instance: IInterface; const IID: TGUID; out Intf): HRESULT; overload;
function acGetInterfaceEx(const Instance: TObject; const IID: TGUID; out Intf): HRESULT; overload;

function acBoolToHRESULT(AValue: Boolean): HRESULT; inline;
function acGenerateGUID: string;
function acLastSystemErrorMessage: string;
function acLastSystemErrorHRESULT: HRESULT;
function acSystemErrorMessage(ACode: Integer): string;
function acObjectUID(AObject: TObject): string;
function acSetThreadErrorMode(Mode: DWORD): DWORD; // MSWINDOWS only!
procedure FreeMemAndNil(var P);
function IfThen(AValue: Boolean; ATrue, AFalse: TACLBoolean): TACLBoolean; overload;

// Version
function acOSCheckVersion(AMajor, AMinor: Integer; ABuild: Integer = -1): Boolean;
function acOSGetDescription: string;
function acOSGuiMode: string;
function IsWine: Boolean;

// HRESULT
function Failed(Status: HRESULT) : BOOL;
function Succeeded(Status: HRESULT): BOOL;

{$IFNDEF MSWINDOWS}
function IsBadReadPtr(Ptr: Pointer; Size: Integer): Boolean; deprecated 'not implemented';
function IsBadWritePtr(Ptr: Pointer; Size: Integer): Boolean; deprecated 'not implemented';
{$ENDIF}
implementation

// FPC:
//   Do not specify uses here
//   It may lead to 20231102 internal error because of generics

{$IFDEF MSWINDOWS}
type
  TGetThreadErrorMode = function: DWORD; stdcall;
  TSetThreadErrorMode = function (NewMode: DWORD; out OldMode: DWORD): LongBool; stdcall;
  TWineGetVersion = function: PAnsiChar; stdcall;

var
  FGetThreadErrorMode: TGetThreadErrorMode = nil;
  FSetThreadErrorMode: TSetThreadErrorMode = nil;
  FWineGetBuildId: TWineGetVersion = nil;
  FWineGetVersion: TWineGetVersion = nil;
{$ENDIF}

var
  fOSDescription: string = '';

function acOSCheckVersion(AMajor, AMinor: Integer; ABuild: Integer = -1): Boolean;
begin
  Result :=
    (TOSVersion.Major > AMajor) or
    (TOSVersion.Major = AMajor) and (TOSVersion.Minor > AMinor) or
    (TOSVersion.Major = AMajor) and (TOSVersion.Minor = AMinor) and
      ((ABuild < 0{dont care}) or (TOSVersion.Build >= ABuild));
end;

function acOSGetDescription: string;
var
  LBuilder: TStringBuilder;
{$IF DEFINED(LINUX) AND NOT DEFINED(LCLGtk3)}
  LData: TStrings;
  LDescription: string;
  LRelease: string;
  I: Integer;
{$ENDIF}
begin
  if fOSDescription = '' then
  begin
    LBuilder := TStringBuilder.Create;
    try
      LBuilder.Append(TOSVersion.Name);
    {$IFDEF MSWINDOWS}
      if TACLProcess.IsArm64 then
        LBuilder.Append(' on Arm ');
    {$ENDIF}
      LBuilder.Append(' / ');

    {$IFDEF LCLGtk3}
      LBuilder.Append(Trim(g_get_os_info('PRETTY_NAME')));
    {$ELSEIF DEFINED(LINUX)}
      LData := TStringList.Create;
      try
        LData.NameValueSeparator := ':';
        // Fetch the data
        if ExeSearch('lsb_release') <> '' then
          LData.Text := TACLProcess.ExecuteToString('lsb_release -a')
        else
          LData.Text := TACLProcess.ExecuteToString('hostnamectl');
        for I := 0 to LData.Count - 1 do
          LData.Strings[I] := Trim(LData.Strings[I]);

        // Description
        LDescription := Trim(LData.Values['Description']);
        if LDescription = '' then
          LDescription := Trim(LData.Values['Operating System']); // hostnamectl

        LBuilder.Append(LDescription);

        // Release
        LRelease := Trim(LData.Values['Release']);
        if (LRelease <> '') and not LDescription.Contains(LRelease) then
          LBuilder.Append(' ').Append(LRelease);
      finally
        LData.Free;
      end;
    {$ENDIF}

    {$IFDEF MSWINDOWS}
      LBuilder.Append(TOSVersion.Major);
      LBuilder.Append('.');
      LBuilder.Append(TOSVersion.Minor);
      LBuilder.Append('.');
      LBuilder.Append(TOSVersion.Build);
      if Assigned(FWineGetVersion) and Assigned(FWineGetBuildId) then
      begin
        LBuilder.Append(' / Wine: ');
        LBuilder.Append(string(FWineGetVersion));
        LBuilder.AppendFormat(' (%s)', [FWineGetBuildId]);
      end;
    {$ENDIF}

      fOSDescription := LBuilder.ToString;
    finally
      LBuilder.Free;
    end;
  end;
  Result := fOSDescription;
end;

function acOSGuiMode: string;
begin
  Result :=
  {$IF DEFINED(LINUX)}
    UpperCase(GetEnvironmentVariable('XDG_CURRENT_DESKTOP')) + ' on ' +
    UpperCase(GetEnvironmentVariable('XDG_SESSION_TYPE'))
  {$ELSE}''{$ENDIF};
end;

function IsWine: Boolean;
begin
{$IFDEF MSWINDOWS}
  Result := Assigned(FWineGetVersion);
{$ELSE}
  Result := False;
{$ENDIF}
end;

function acSetThreadErrorMode(Mode: DWORD): DWORD;
begin
{$IFDEF MSWINDOWS}
  if Assigned(FSetThreadErrorMode) then
  begin
    if not FSetThreadErrorMode(Mode, Result) then
      Result := FGetThreadErrorMode;
  end
  else
    Result := SetErrorMode(Mode);
{$ELSE}
  Result := 0;
{$ENDIF}
end;

{$IFNDEF MSWINDOWS}
function IsBadReadPtr(Ptr: Pointer; Size: Integer): Boolean;
begin
  Result := False; // stub for compilation
end;

function IsBadWritePtr(Ptr: Pointer; Size: Integer): Boolean;
begin
  Result := False; // stub for compilation
end;
{$ENDIF}

//==============================================================================
// HRESULT
//==============================================================================

function Failed(Status: HRESULT) : BOOL;
begin
  Result := Status and HRESULT($80000000) <> 0;
end;

function Succeeded(Status: HRESULT) : BOOL;
begin
  Result := Status and HRESULT($80000000) = 0;
end;

//==============================================================================
// HMODULE
//==============================================================================

{$IFDEF LINUX}
function FindBinPath(const AFileName: string): string;
const
  KnownPaths: array[0..5] of string = (
    '/usr/local/sbin/',
    '/usr/local/bin/',
    '/usr/sbin/',
    '/usr/bin/',
    '/sbin/',
    '/bin/'
  );
var
  I: integer;
begin
  for I := Low(KnownPaths) to High(KnownPaths) do
  begin
    Result := KnownPaths[I] + AFileName;
    if FileExists(Result) then Exit;
  end;
  Result := AFilename;
end;

function ResolveLibraryPath(ALibraryName: string): string;
const
  CachedPaths: string = '';
const
  Arrow = ') => ';
  OpenBracket = ' (';
var
  LCandidate: string;
  LCandidateFlags: string;
  LCandidateVersion: string;
  LLibName: string;
  LLibList: TStrings;
  LLibVersion: Integer;
  LPosArrow: Integer;
  LPosDot: Integer;
  LPosOpenBracket: Integer;
  LTemp: string;
begin
  if CachedPaths = '' then
    CachedPaths := TACLProcess.ExecuteToString(FindBinPath('ldconfig') + ' -p');

  if TryStrToInt(Copy(ExtractFileExt(ALibraryName), 2), LLibVersion) then
    LLibName := ChangeFileExt(ALibraryName, '')
  else
  begin
    LLibName := ALibraryName;
    LLibVersion := 0;
  end;

  LLibList := TStringList.Create;
  try
    LLibList.Text := CachedPaths;
    for LTemp in LLibList do
    begin
      LPosArrow := Pos(Arrow, LTemp);
      LPosOpenBracket := Pos(OpenBracket, LTemp);
      if (LPosOpenBracket > 0) and (LPosArrow > 0) then
      begin
        LCandidate := LTemp.TrimLeft;
        if LCandidate.StartsWith(LLibName + '.') then
        begin
          LCandidateVersion := Copy(LCandidate, Length(LLibName) + 2, LPosOpenBracket - Length(LLibName) - 3);
          LPosDot := Pos('.', LCandidateVersion);
          if LPosDot > 0 then
            LCandidateVersion := Copy(LCandidateVersion, LPosDot - 1);
          if StrToIntDef(LCandidateVersion, -1) >= LLibVersion then
          begin
            Inc(LPosOpenBracket, Length(OpenBracket));
            LCandidateFlags := Copy(LTemp, LPosOpenBracket, LPosArrow - LPosOpenBracket);
            if LCandidateFlags.Contains('x86-64') = {$IFDEF CPUX64}True{$ELSE}False{$ENDIF} then
              Exit(Copy(LTemp, LPosArrow + Length(Arrow)));
          end;
        end;
      end;
    end;
  finally
    LLibList.Free;
  end;
  Result := '';
end;

function acFindLibrary(const AFileName: string): string;
begin
  if CharInSet(AFileName[1], ['.', '/']) then
    Result := AFileName // relative (./lib.so) or absolute (/lib64/lib.so)
  else
  begin
    Result := IncludeTrailingPathDelimiter(GetCurrentDir) + AFileName;
    if (Result = '') or not FileExists(Result) then
      Result := ExtractFilePath(ParamStr(0)) + AFileName;
    if (Result = '') or not FileExists(Result) then
      Result := ResolveLibraryPath(AFileName);
  {$IFDEF CPUX64}
    if (Result = '') or not FileExists(Result) then
      Result := '/usr/lib64/' + AFileName;
    if (Result = '') or not FileExists(Result) then
      Result := '/usr/lib/x86_64-linux-gnu/' + AFileName;
  {$ENDIF}
    if (Result = '') or not FileExists(Result) then
      Result := '';
  end;
end;
{$ENDIF}

function acLoadLibrary(const AFileName: string; AErrorText: PString = nil): HMODULE;
{$IFDEF MSWINDOWS}
const
  PlatformSuffix = {$IFDEF CPUX64}'Win64'{$ELSE}'Win32'{$ENDIF};
var
  LErrorMode: Cardinal;
  LPrevCurrentDir: string;
begin
  LErrorMode := acSetThreadErrorMode(SEM_FAILCRITICALERRORS);
  try
    LPrevCurrentDir := GetCurrentDir;
    try
      SetCurrentDir(ExtractFilePath(AFileName));
      Result := LoadLibrary(PChar(AFileName));
      if AErrorText <> nil then
      begin
        if Result > HINSTANCE_ERROR then
          AErrorText^ := ''
        else
          AErrorText^ := acLastSystemErrorMessage
            .Replace('Win32', PlatformSuffix)
            .Replace('%1', ExtractFileName(AFileName));
      end;
    finally
      SetCurrentDir(LPrevCurrentDir);
    end;
  finally
    acSetThreadErrorMode(LErrorMode);
  end;
{$ELSE}
var
  LActualLibPath: string;
  LErrorText: string;
begin
  LActualLibPath := acFindLibrary(AFileName);
  if LActualLibPath <> '' then
  begin
    Result := LoadLibrary(LActualLibPath);
    if Result = 0 then
      LErrorText := 'WARNING: Library "' + AFileName + '" failed to load ' + dlerror()
    else
      LErrorText := '';
  end
  else
  begin
    LErrorText := 'WARNING: Library "' + AFileName + '" was not found';
    Result := 0;
  end;
  if Result = 0 then
    WriteLn(LErrorText);
  if AErrorText <> nil then
    AErrorText^ := LErrorText;
{$ENDIF}
end;

procedure acFreeLibrary(var ALibHandle: HMODULE);
begin
  if ALibHandle <> 0 then
  try
    FreeLibrary(ALibHandle);
  finally
    ALibHandle := 0;
  end;
end;

function acGetProcAddress(ALibHandle: HMODULE; AProcName: PChar): Pointer; overload;
begin
  Result := GetProcAddress(ALibHandle, AProcName);
end;

function acGetProcAddress(ALibHandle: HMODULE; AProcName: PChar; var AResult: Boolean): Pointer;
begin
  Result := GetProcAddress(ALibHandle, AProcName);
  AResult := AResult and (Result <> nil);
end;

function acModuleHandle(const AFileName: string): HMODULE;
begin
{$IF DEFINED(MSWINDOWS)}
  Result := GetModuleHandle(PChar(AFileName));
{$ELSEIF DEFINED(LINUX)}
  Result := HMODULE(dlopen(PChar(AFileName), RTLD_LAZY or RTLD_NOLOAD));
{$ELSE}
  {$MESSAGE FATAL 'Not Implemented'}
{$ENDIF}
end;

{$IFDEF MSWINDOWS}
function acModuleFileName(AModule: HMODULE): string;
begin
  Result := GetModuleName(AModule);
end;
{$ENDIF}

// ---------------------------------------------------------------------------------------------------------------------
// Internal Tools
// ---------------------------------------------------------------------------------------------------------------------

procedure FreeMemAndNil(var P);
var
  LRef: Pointer absolute P;
  LPtr: Pointer;
begin
  LPtr := LRef;
  LRef := nil;
  if LPtr <> nil then
    FreeMem(LPtr);
end;

function IfThen(AValue: Boolean; ATrue, AFalse: TACLBoolean): TACLBoolean;
begin
  if AValue then
    Result := ATrue
  else
    Result := AFalse;
end;

procedure acGetInterface(const Instance: IInterface; const IID: TGUID; out Intf);
begin
  if not Supports(Instance, IID, Intf) then
    Pointer(Intf) := nil;
end;

procedure acGetInterface(const Instance: TObject; const IID: TGUID; out Intf);
begin
  if not Supports(Instance, IID, Intf) then
    Pointer(Intf) := nil;
end;

function acGetInterfaceEx(const Instance: IInterface; const IID: TGUID; out Intf): HRESULT;
begin
  if Instance <> nil then
    Result := Instance.QueryInterface(IID, Intf)
  else
    Result := E_NOINTERFACE;
end;

function acGetInterfaceEx(const Instance: TObject; const IID: TGUID; out Intf): HRESULT;
begin
  if Instance = nil then
    Result := E_HANDLE
  else
    if Supports(Instance, IID, Intf) then
      Result := S_OK
    else
      Result := E_NOINTERFACE;
end;

function acBoolToHRESULT(AValue: Boolean): HRESULT;
begin
  if AValue then
    Result := S_OK
  else
    Result := E_FAIL;
end;

function acGenerateGUID: string;
var
  G: TGUID;
begin
  CreateGUID(G);
  Result := GUIDToString(G);
end;

function acIsOK(Status: HRESULT): Boolean;
begin
  Result := Status and HRESULT($80000000) = 0;
end;

function acLastSystemErrorMessage: string;
begin
  Result := SysErrorMessage({$IFDEF FPC}GetLastOSError{$ELSE}GetLastError{$ENDIF});
end;

function acLastSystemErrorHRESULT: HRESULT;
begin
{$IFDEF MSWINDOWS}
  if GetLastError <> ERROR_SUCCESS then
    Result := HResultFromWin32(GetLastError)
  else
{$ENDIF}
    Result := E_FAIL;
end;

function acSystemErrorMessage(ACode: Integer): string;
begin
{$IFNDEF MSWINDOWS}
  case ACode of
    ERROR_ALREADY_EXISTS:
      Exit('File with that name is already exists');
    ERROR_SHARING_VIOLATION:
      Exit('The process cannot access the file because it is being used by another process');
    ERROR_PATH_NOT_FOUND:
      Exit('The system cannot find the path specified');
    ERROR_HANDLE_DISK_FULL:
      Exit('The disk is full');
    ERROR_WRITE_FAULT:
      Exit('The system cannot write to the specified device');
  end;
{$ENDIF}
  Result := SysErrorMessage(ACode);
end;

function acObjectUID(AObject: TObject): string;
begin
  Result := IntToHex(NativeUInt(AObject), SizeOf(Pointer) * 2);
end;

//==============================================================================
// System
//==============================================================================

procedure MinimizeMemoryUsage;
begin
{$IFDEF MSWINDOWS}
  SetProcessWorkingSetSize(GetCurrentProcess, NativeUInt(-1), NativeUInt(-1));
{$ENDIF}
end;

procedure ZeroMemory(Data: Pointer; Size: Integer);
begin
  FillChar(Data^, Size, 0);
end;

//==============================================================================
// Window Handle
//==============================================================================

function acGetClassName(AWnd: TWndHandle): string;
{$IFDEF MSWINDOWS}
var
  ABuf: array[0..64] of Char;
begin
  ZeroMemory(@ABuf[0], SizeOf(ABuf));
  GetClassName(AWnd, @ABuf[0], Length(ABuf));
  Result := ABuf;
{$ELSE}
begin
  Result := '';
{$ENDIF}
end;

function acFindWindow(const AClassName: string): TWndHandle;
begin
{$IFDEF MSWINDOWS}
  Result := FindWindow(PChar(AClassName), nil);
{$ELSE}
  Result := 0;
{$ENDIF}
end;

function acGetWindowRect(AWnd: TWndHandle): TRect;
begin
  if GetWindowRect(AWnd, Result{%H-}) = {$IFDEF FPC}0{$ELSE}False{$ENDIF} then
    Result := NullRect;
end;

function acIsOurWindow(AWnd: TWndHandle): Boolean;
{$IFDEF MSWINDOWS}
var
  LProcessID: Cardinal;
{$ENDIF}
begin
{$IFDEF MSWINDOWS}
  Result := (AWnd <> 0) and
    (GetWindowThreadProcessId(AWnd, LProcessID) > 0) and
    (LProcessID = GetCurrentProcessId);
{$ELSE}
  Result := IsWindow(AWnd); // WidgetSet will check the window in internal list
{$ENDIF}
end;

{$IFDEF MSWINDOWS}
function acGetProcessFileName(AWnd: TWndHandle; out AFileName: string): Boolean;
var
  LProcess: THandle;
  LProcessID: Cardinal;
begin
  Result := False;
  if (AWnd <> 0) and (GetWindowThreadProcessId(AWnd, LProcessID) > 0) then
  begin
    LProcess := OpenProcess(PROCESS_QUERY_INFORMATION or PROCESS_VM_READ, True, LProcessID);
    if LProcess <> 0 then
    try
      SetLength(AFileName, MAX_PATH);
      SetLength(AFileName, GetModuleFileNameEx(LProcess, 0, PChar(AFileName), Length(AFileName)));
      Result := True;
    finally
      CloseHandle(LProcess);
    end;
  end;
end;
{$ENDIF}

{ TACLBooleanHelper }

function TACLBooleanHelper.ActualValue(ADefault: Boolean): Boolean;
begin
  if Self = TACLBoolean.Default then
    Result := ADefault
  else
    Result := Self = TACLBoolean.True;
end;

class function TACLBooleanHelper.From(AValue: Boolean): TACLBoolean;
begin
  if AValue then
    Result := TACLBoolean.True
  else
    Result := TACLBoolean.False;
end;

{$REGION ' TLiveLogStream '}
type
  TLiveLogStream = class(TStream)
  strict private
    FBuffer: TStringBuilder;
    FLog: TACLStringEnumMethod;
    procedure Flush;
  public
    constructor Create(ALog: TACLStringEnumMethod);
    destructor Destroy; override;
    class function Obtain(ALog: TACLStringEnumMethod): TLiveLogStream;
    function Write(const Buffer; Count: Longint): Longint; override;
  end;

{ TLiveLogStream }

class function TLiveLogStream.Obtain(ALog: TACLStringEnumMethod): TLiveLogStream;
begin
  if Assigned(ALog) then
    Exit(TLiveLogStream.Create(ALog));
  Result := nil;
end;

constructor TLiveLogStream.Create(ALog: TACLStringEnumMethod);
begin
  FLog := ALog;
  FBuffer := TStringBuilder.Create;
  FBuffer.Capacity := 256;
end;

destructor TLiveLogStream.Destroy;
begin
  Flush;
  FreeAndNil(FBuffer);
  inherited;
end;

procedure TLiveLogStream.Flush;
begin
  if FBuffer.Length > 0 then
  begin
    FLog(FBuffer.ToString);
    FBuffer.Length := 0;
  end;
end;

function TLiveLogStream.Write(const Buffer; Count: Longint): Longint;
var
  LBytes: PByte;
begin
  Result := Count;
  LBytes := @Buffer;
  while Count > 0 do
  begin
    case LBytes^ of
      13, 10:
        Flush;
    else
      FBuffer.Append(AnsiChar(LBytes^));
    end;
    Inc(LBytes);
    Dec(Count);
  end;
end;
{$ENDREGION}

{ TACLProcess }

class constructor TACLProcess.Create;
{$IF DEFINED(LINUX) AND NOT DEFINED(LCLGtk3)}
var
  LChildSignal: SigActionRec;
begin
  // If parent process don't react on SIGCHLD signals and (or) don't call
  // wait function then zombee process's quantity will multiply until the
  // parent process's termination.
  LChildSignal := Default(SigActionRec);
  LChildSignal.sa_handler := ChildSignalHandler;
  FPSigAction(SIGCHLD, @LChildSignal, nil);
{$ELSE}
begin
{$ENDIF}
end;

class function TACLProcess.Execute(const ACmdLine: string;
  AOptions: TExecuteOptions = [eoShowGUI]; AOutputData: TStream = nil;
  AErrorData: TStream = nil; AExitCode: PCardinal = nil): LongBool;
{$IFDEF MSWINDOWS}

  function CreateProcess(var PI: TProcessInformation; var SI: TStartupInfo): LongBool;
  var
    ATempCmdLine: WideString; // must be WideString!
  begin
    ATempCmdLine := ACmdLine;
    Result := CreateProcessW(nil, PWideChar(ATempCmdLine), nil, nil, True, 0, nil, nil, SI, PI);
    Result := Result and (WaitForInputIdle(PI.hProcess, 5000) <> WAIT_TIMEOUT); // Function returns WAIT_FAILED for console app
  end;

  procedure ReadData(AInputStream: THandleStream; AOutputStream: TStream);
  var
    AAvailable: Cardinal;
    ATempData: array of Byte;
  begin
    if (AInputStream <> nil) and (AOutputStream <> nil) then
    repeat
      AAvailable := 0;
      if PeekNamedPipe(AInputStream.Handle, nil, 0, nil, @AAvailable, nil) and (AAvailable > 0) then
      begin
	      if AAvailable > Cardinal(Length(ATempData)) then
          SetLength(ATempData, AAvailable);
        AInputStream.ReadBuffer(ATempData[0], AAvailable);
        AOutputStream.WriteBuffer(ATempData[0], AAvailable);
      end;
    until AAvailable = 0;
  end;

var
  AProcessInformation: TProcessInformation;
  ASecurityAttrs: TSecurityAttributes;
  AStartupInfo: TStartupInfo;
  AStdErrorRead, AStdErrorWrite: THandle;
  AStdErrorStream: THandleStream;
  AStdOutputRead, AStdOutputWrite: THandle;
  AStdOutputStream: THandleStream;
begin
  AStdErrorRead := 0;
  AStdErrorWrite := 0;
  AStdOutputRead := 0;
  AStdOutputWrite := 0;
  Result := False;

  ZeroMemory(@AStartupInfo, SizeOf(AStartupInfo));
  ZeroMemory(@AProcessInformation, SizeOf(AProcessInformation));
  AStartupInfo.cb := SizeOf(TStartupInfo);
  AStartupInfo.dwFlags := STARTF_USESHOWWINDOW;
  AStartupInfo.wShowWindow := IfThen(eoShowGUI in AOptions, SW_SHOW, SW_HIDE);

  if (eoWaitForTerminate in AOptions) and ((AOutputData <> nil) or (AErrorData <> nil)) then
  begin
    ZeroMemory(@ASecurityAttrs, SizeOf(ASecurityAttrs));
    ASecurityAttrs.nLength := SizeOf(SECURITY_ATTRIBUTES);
    ASecurityAttrs.bInheritHandle := True;
    if not CreatePipe(AStdOutputRead, AStdOutputWrite, @ASecurityAttrs, 0) then Exit;
    if not CreatePipe(AStdErrorRead, AStdErrorWrite, @ASecurityAttrs, 0) then Exit;

    AStartupInfo.dwFlags := AStartupInfo.dwFlags or STARTF_USESTDHANDLES;
    AStartupInfo.hStdOutput := AStdOutputWrite;
    AStartupInfo.hStdError := AStdErrorWrite;
  end;

  // Warning! The Unicode version of this function, CreateProcessW, can modify the
  // contents of this string. Therefore, this parameter cannot be a pointer to
  // read-only memory (such as a const variable or a literal string). If this
  // parameter is a constant string, the function may cause an access violation.
  Result := CreateProcess(AProcessInformation, AStartupInfo);
  if Result then
  begin
    if eoWaitForTerminate in AOptions then
    try
      if (AOutputData <> nil) or (AErrorData <> nil) then
      begin
        AStdErrorStream := THandleStream.Create(AStdErrorRead);
        AStdOutputStream := THandleStream.Create(AStdOutputRead);
        try
          repeat
            ReadData(AStdErrorStream, AErrorData);
            ReadData(AStdOutputStream, AOutputData);
          until WaitForSingleObject(AProcessInformation.hProcess, 10) = WAIT_OBJECT_0;
          ReadData(AStdErrorStream, AErrorData);
          ReadData(AStdOutputStream, AOutputData);
        finally
          AStdOutputStream.Free;
          AStdErrorStream.Free;
        end;
      end
      else
        WaitForSingleObject(AProcessInformation.hProcess, INFINITE);

      if AExitCode <> nil then
        GetExitCodeProcess(AProcessInformation.hProcess, AExitCode^);
    finally
      CloseHandle(AProcessInformation.hThread);
      CloseHandle(AProcessInformation.hProcess);
    end;
  end;

  CloseHandle(AStdOutputRead);
  CloseHandle(AStdOutputWrite);
  CloseHandle(AStdErrorRead);
  CloseHandle(AStdErrorWrite);
end;
{$ELSE}
const
  HangTimeout = 5000;
var
  I: Integer;
  LError: string;
  LErrorCapacity: Integer;
  LErrorLength: Integer;
  LOutput: string;
  LOutputCapacity: Integer;
  LOutputLength: Integer;
  LPrevLength: Int64;
  LProcess: TProcess;
  LTimestamp: Int64;
begin
  LProcess := DefaultTProcess.Create(nil);
  try
    LProcess.{%H-}CommandLine{%H-}:= ACmdLine;
    if eoShowGUI in AOptions then
      LProcess.ShowWindow := swoShow
    else
      LProcess.ShowWindow := swoHide;

    for I := 1 to GetEnvironmentVariableCount - 1 do
      LProcess.Environment.Add(GetEnvironmentString(I));

    if eoWaitForTerminate in AOptions then
    begin
      LOutput := '';
      LOutputLength := 0;
      LOutputCapacity := 0;
      LError := '';
      LErrorCapacity := 0;
      LErrorLength := 0;
      LPrevLength := 0;
      try
        LTimestamp := GetTickCount64;
        LProcess.Options := [poUsePipes];
        LProcess.Execute;
        while LProcess.Running do
        begin
          // Only call ReadFromStream if Data from corresponding stream
          // is already available, otherwise, on  linux, the read call
          // is blocking, and thus it is not possible to be sure to handle
          // big data amounts bboth on output and stderr pipes. PM.
          LProcess.ReadInputStream(LProcess.Output, LOutputLength, LOutputCapacity, LOutput, 1);
          // The check for assigned(P.stderr) is mainly here so that
          // if we use poStderrToOutput in p.Options, we do not access invalid memory.
          if LProcess.StdErr <> nil then
            LProcess.ReadInputStream(LProcess.StdErr, LErrorLength, LErrorCapacity, LError, 1);
          // Hangs up detection
          if LPrevLength = LOutputLength + LErrorLength then
          begin
            if (eoAbortIfHangs in AOptions) and (GetTickCount64 - LTimestamp > HangTimeout) then
            begin
              Writeln('WARNING: "', ACmdLine, '" is running for too long! Abort!');
              Abort;
            end;
          end
          else
          begin
            LPrevLength := LOutputLength + LErrorLength;
            LTimestamp := GetTickCount64;
          end
        end;
        // Get left output after end of execution
        LProcess.ReadInputStream(LProcess.Output, LOutputLength, LOutputCapacity, LOutput, MAXBYTE);
        if LProcess.StdErr <> nil then
          LProcess.ReadInputStream(LProcess.StdErr, LErrorLength, LErrorCapacity, LError, MAXBYTE);
        // Trim the buffers
        SetLength(LError, LErrorLength);
        SetLength(LOutput, LOutputLength);
        Result := True;
      except
        on E: Exception do
        begin
          LError := E.Message;
          Result := False;
        end;
      end;
      if AExitCode <> nil then
        AExitCode^ := LProcess.ExitCode;
      if AErrorData <> nil then
        AErrorData.Write(PChar(LError)^, LErrorLength);
      if AOutputData <> nil then
        AOutputData.Write(PChar(LOutput)^, LOutputLength);
    end
    else
    begin
      LProcess.InheritHandles := False;
      LProcess.Options := [poDetached, poNewProcessGroup];
      LProcess.Execute;
      Result := True;
    end;
  finally
    LProcess.Free;
  end;
end;
{$ENDIF}

class function TACLProcess.Execute(const ACmdLine: string;
  ALog: TACLStringEnumMethod; AOptions: TExecuteOptions = [eoShowGUI]): LongBool;
var
  LErrorData: TStream;
  LExitCode: Cardinal;
  LOutputData: TStream;
begin
  LExitCode := 0;
  LErrorData := TLiveLogStream.Obtain(ALog);
  LOutputData := TLiveLogStream.Obtain(ALog);
  try
    if Assigned(ALog) then
      ALog('Executing: ' + ACmdLine);
    if Execute(ACmdLine, AOptions, LOutputData, LErrorData, @LExitCode) then
      Result := LExitCode = 0
    else
    begin
      if Assigned(ALog) then
        ALog(acLastSystemErrorMessage);
      Result := False;
    end;
  finally
    LOutputData.Free;
    LErrorData.Free;
  end;
end;

class function TACLProcess.ExecuteToString(const ACmdLine: string): string;
var
  LData: TStringStream;
  LPos: Integer;
begin
  LData := TStringStream.Create;
  try
    Execute(ACmdLine, [eoWaitForTerminate, eoAbortIfHangs], LData);
    Result := LData.DataString;
    // Trim trailing linebreaks
    LPos := Length(Result);
    while (LPos > 0) and CharInSet(Result[LPos], [#13, #10]) do
      Dec(LPos);
    SetLength(Result, LPos);
  finally
    LData.Free;
  end;
end;

{$IF DEFINED(LINUX) AND NOT DEFINED(LCLGtk3)}
class procedure TACLProcess.ChildSignalHandler(
  signal: longint; info: psiginfo; context: psigcontext); cdecl;
var
  LStat: LongInt;
begin
  LStat := 0;
  // When child process was ended it's bacame a zombee and system sending the
  // SIGCHLD signal to the parent process. Parent process have will call wait
  // (fpwait in freepascal) function when it accept the SIGCHLD signal.
  //
  // If parent process call wait function system send to parent process exit
  // code of the child process and erase it's record and free it's pid.
  //
  // If parent process don't react on SIGCHLD signals and (or) don't call
  // wait function then zombee process's quantity will multiply until the
  // parent process's termination.
  FpWait(LStat);
end;
{$ENDIF}

{$IFDEF MSWINDOWS}
class function TACLProcess.IsArm64: LongBool;
{$IF DEFINED(CPUARM)}
begin
  Result := True
{$ELSEIF NOT DEFINED(CPUX64)}
begin
  Result := False;
{$ELSE}
const
  IMAGE_FILE_MACHINE_ARM64 = $AA64;  { ARM64 Little-Endian }
type
  TIsWow64Process2 = function (Process: THandle; out ProcessMachine, NativeMachine: Word): LongBool; stdcall;
var
  LLibHandle: HMODULE;
  LMachine1: Word;
  LMachine2: Word;
  LWow64Proc: TIsWow64Process2;
begin
  Result := False;
  LLibHandle := GetModuleHandle(kernel32);
  LWow64Proc := TIsWow64Process2(GetProcAddress(LLibHandle, 'IsWow64Process2'));
  if Assigned(LWow64Proc) and LWow64Proc(GetCurrentProcess, LMachine1, LMachine2) then
    Result := LMachine2 = IMAGE_FILE_MACHINE_ARM64;
{$ENDIF}
end;

class function TACLProcess.IsWow64: LongBool;
begin
{$IFDEF CPUX64}
  Result := False;
{$ELSE}
  Result := IsWow64(GetCurrentProcess);
{$ENDIF}
end;

class function TACLProcess.IsWow64(AProcess: THandle): LongBool;
type
  TIsWow64ProcessProc = function (hProcess: THandle; out AValue: LongBool): LongBool; stdcall;
var
  LLibHandle: HMODULE;
  LWow64Proc: TIsWow64ProcessProc;
begin
  LLibHandle := GetModuleHandle(kernel32);
  LWow64Proc := TIsWow64ProcessProc(GetProcAddress(LLibHandle, 'IsWow64Process'));
  if not (Assigned(LWow64Proc) and LWow64Proc(AProcess, Result)) then
    Result := False;
end;

class function TACLProcess.IsWow64Window(AWindow: TWndHandle): LongBool;
var
  LProcessID: Cardinal;
  LProcessHandle: THandle;
begin
  Result := False;
  if GetWindowThreadProcessId(AWindow, LProcessID) <> 0 then
  begin
    LProcessHandle := OpenProcess(PROCESS_QUERY_INFORMATION, True, LProcessID);
    if LProcessHandle <> 0 then
    try
      Result := IsWow64(LProcessHandle);
    finally
      CloseHandle(LProcessHandle);
    end;
  end;
end;

class function TACLProcess.Wow64SetFileSystemRedirection(AValue: Boolean): LongBool;
type
  TWow64SetProc = function (AValue: LongBool): LongBool; stdcall;
var
  LLibHandle: HMODULE;
  LWow64Proc: TWow64SetProc;
begin
  LLibHandle := GetModuleHandle(kernel32);
  LWow64Proc := TWow64SetProc(GetProcAddress(LLibHandle, 'Wow64EnableWow64FsRedirection'));
  Result := Assigned(LWow64Proc) and LWow64Proc(AValue);
end;
{$ENDIF}

{ TACLEnumHelper }

class function TACLEnumHelper.GetValue<T>(const Value: T): Integer;
var
  ATypeInfo: PTypeInfo;
begin
  ATypeInfo := TypeInfo(T);
  if ATypeInfo^.Kind = tkEnumeration then
    case GetTypeData(ATypeInfo).OrdType of
      otUByte, otSByte:
        Exit(PByte(@Value)^);
      otUWord, otSWord:
        Exit(PWord(@Value)^);
      otULong, otSLong:
        Exit(PInteger(@Value)^);
    else;
    end;
  raise EInvalidArgument.Create('Unexpected ordinal type');
end;

class function TACLEnumHelper.SetValue<T>(const Value: Integer): T;
var
  ATypeData: PTypeData;
  ATypeInfo: PTypeInfo;
  AValue: Integer;
begin
  ATypeInfo := TypeInfo(T);
  if ATypeInfo^.Kind <> tkEnumeration then
    raise EInvalidArgument.Create('Unexpected type');

  ATypeData := GetTypeData(ATypeInfo);
  AValue := EnsureRange(Value, ATypeData.MinValue, ATypeData.MaxValue);
  case ATypeData.OrdType of
    otUByte, otSByte:
      PByte(@Result)^ := AValue;
    otUWord, otSWord:
      PWord(@Result)^ := AValue;
    otULong, otSLong:
      PInteger(@Result)^ := AValue;
  else
    raise EInvalidArgument.Create('Unexpected ordinal type');
  end;
end;

{ Safe }

class function Safe.AreEquals(AObj1, AObj2: TObject): Boolean;
begin
  try
    Result := (AObj1 = AObj2) or (AObj1 <> nil) and AObj1.Equals(AObj2);
  except
    Result := False;
  end;
end;

class procedure Safe.Call(AMethod: TThreadMethod);
begin
  if Assigned(AMethod) then
  try
    AMethod();
  except
    // do nothing
  end;
end;

class function Safe.Cast(AObject: TObject; AClass: TClass; out AValue): Boolean;
begin
  Result := (AObject <> nil) and AObject.InheritsFrom(AClass);
  if Result then
    TObject(AValue) := AObject
  else
    TObject(AValue) := nil;
end;

class function Safe.CastOrNil<T>(AObject: TObject): T;
begin
  if (AObject <> nil) and AObject.InheritsFrom(GetTypeData(TypeInfo(T)).ClassType) then
    Result := T(AObject)
  else
    Result := nil;
end;

class procedure Safe.FreeObject;
var
  LTemp: TObject;
begin
  try
    LTemp := AObject;
    PPointer(@AObject)^ := nil;
    LTemp.Free;
  except
    // do nothing
  end;
end;

class procedure Safe.Release(AIntf: PInterface);
begin
  try
    AIntf^ := nil;
  except
    Pointer(AIntf^) := nil;
  end;
end;

class function Safe.ToString(AObject: TObject): string;
begin
  if AObject <> nil then
    Result := AObject.ToString
  else
    Result := '';
end;

class procedure Safe.WeakRelease(AIntf: PInterface);
begin
  Pointer(AIntf^) := nil;
end;

initialization
{$IFDEF MSWINDOWS}
  var ALibHandle := GetModuleHandle('ntdll.dll');
  FWineGetBuildId := GetProcAddress(ALibHandle, 'wine_get_build_id');
  FWineGetVersion := GetProcAddress(ALibHandle, 'wine_get_version');

  ALibHandle := GetModuleHandle(kernel32);
  FGetThreadErrorMode := GetProcAddress(ALibHandle, 'GetThreadErrorMode');
  FSetThreadErrorMode := GetProcAddress(ALibHandle, 'SetThreadErrorMode');
{$ENDIF}
  InvariantFormatSettings := TFormatSettings.Invariant;
end.
