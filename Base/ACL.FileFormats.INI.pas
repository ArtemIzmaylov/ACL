////////////////////////////////////////////////////////////////////////////////
//
//  Project:   Artem's Components Library aka ACL
//             v7.0
//
//  Purpose:   Fast-way cross platform INI-file implementation
//
//  Author:    Artem Izmaylov
//             © 2006-2026
//             www.aimp.ru
//
//  FPC:       OK
//
unit ACL.FileFormats.INI;

{$I ACL.Config.inc}
{$POINTERMATH ON}

interface

uses
{$IFDEF MSWINDOWS}
  {Winapi.}Windows,
{$ELSE}
  LCLIntf,
  LCLType,
{$ENDIF}
  // Vcl
{$IFNDEF ACL_BASE_NOVCL}
  {Vcl.}Graphics,
{$ENDIF}
  // System
  {System.}Classes,
  {System.}Generics.Collections,
  {System.}SysUtils,
  {System.}Types,
  {System.}TypInfo,
  // ACL
  ACL.Classes,
  ACL.Classes.Collections,
  ACL.Classes.StringList,
  ACL.Hashes,
  ACL.Parsers,
  ACL.Utils.Common,
  ACL.Utils.FileSystem,
  ACL.Utils.Stream,
  ACL.Utils.Strings;

type

  { TACLIniFileEntry }

  PACLIniFileEntry = ^TACLIniFileEntry;
  TACLIniFileEntry = packed record
    Key: string;
    KeyHash: Integer;
    Value: string;
  end;
  TACLIniFileEntries = array of TACLIniFileEntry;

  { TACLIniFileSection }

  TACLIniFileSection = class
  strict private
    FCount: Integer;
    FLockCount: Integer;
    FName: string;

    function GetKey(Index: Integer): string;
    function GetText: string;
    function GetValueFromIndex(Index: Integer): string;
    function GetValueFromName(const Name: string): string;
    procedure SetText(const AText: string);
    procedure SetValueFromIndex(Index: Integer; const AValue: string);
  private
    FNameHash: Integer;
    procedure SetName(const AValue: string);
  protected
    FEntries: TACLIniFileEntries;
    FOnChange: TNotifyEvent;

    procedure Changed;
    function FindValue(const AKey: string; out AEntry: PACLIniFileEntry;
      AKeyHash: Integer = 0; AEntryIndex: PInteger = nil): Boolean;
  public
    procedure AddPair(const AKey, AValue: string; AKeyHash: Integer = 0);
    procedure Assign(ASource: TACLIniFileSection); overload;
    procedure Assign(ASource: TACLStringList); overload;
    procedure AssignTo(ATarget: TACLStringList);
    procedure BeginUpdate;
    procedure EndUpdate;
    procedure EnsureCapacity(ACount: Integer);
    // Deleting
    procedure Clear;
    function Delete(const AIndex: Integer): Boolean; overload;
    function Delete(const AKey: string): Boolean; overload;
    // Reading
    function Exists(const AKey: string): Boolean;
    function ReadBool(const AKey: string; ADefault: Boolean = False): Boolean;
    function ReadEnum<T>(const AKey: string; const ADefault: T): T;
    function ReadFloat(const AKey: string; const ADefault: Double = 0): Double;
    function ReadInt32(const AKey: string; ADefault: Integer = 0): Integer; virtual;
    function ReadInt64(const AKey: string; const ADefault: Int64 = 0): Int64;
    function ReadObject(const AKey: string; ALoadProc: TACLStreamProc): Boolean; overload;
    function ReadObject(const AKey: string; ALoadProc: TACLStreamMethod): Boolean; overload;
    function ReadRect(const AKey: string): TRect; overload;
    function ReadRect(const AKey: string; const ADefault: TRect): TRect; overload;
    function ReadSize(const AKey: string): TSize;
    function ReadStream(const AKey: string): TMemoryStream{nullable};
    function ReadString(const AKey: string; const ADefault: string = ''): string;
    function ReadStringEx(const AKey: string; out AValue: string): Boolean; virtual;
  {$IFNDEF ACL_BASE_NOVCL}
    function ReadColor(const AKey: string; ADefault: TColor = clDefault): TColor;
    function ReadFont(const AKey: string; AFont: TFont): Boolean;
  {$ENDIF}
    // Writing
    procedure Merge(const ASource: string; AOverwriteExisting: Boolean = True); overload;
    procedure Merge(const ASource: TACLIniFileSection; AOverwriteExisting: Boolean = True); overload;
    procedure Merge(const ASource: TACLStringList; AOverwriteExisting: Boolean = True); overload;
    procedure WriteBool(const AKey: string; const AValue: Boolean); overload;
    procedure WriteBool(const AKey: string; const AValue, ADefaultValue: Boolean); overload;
    procedure WriteEnum<T>(const AKey: string; const AValue: T); overload;
    procedure WriteEnum<T>(const AKey: string; const AValue, ADefaultValue: T); overload;
    procedure WriteFloat(const AKey: string; const AValue: Double);
    procedure WriteInt64(const AKey: string; const AValue: Int64); overload;
    procedure WriteInt64(const AKey: string; const AValue, ADefaultValue: Int64); overload;
    procedure WriteInt32(const AKey: string; const AValue: Integer); overload;
    procedure WriteInt32(const AKey: string; const AValue, ADefaultValue: Integer); overload;
    procedure WriteObject(const AKey: string; ASaveProc: TACLStreamMethod); overload;
    procedure WriteObject(const AKey: string; ASaveProc: TACLStreamProc); overload;
    procedure WriteRect(const AKey: string; const AValue: TRect);
    procedure WriteSize(const AKey: string; const AValue: TSize);
    procedure WriteStream(const AKey: string; AStream: TStream{nullable});
    procedure WriteString(const AKey, AValue: string); overload; virtual;
    procedure WriteString(const AKey, AValue, ADefaultValue: string); overload;
  {$IFNDEF ACL_BASE_NOVCL}
    procedure WriteColor(const AKey: string; AColor: TColor);
    procedure WriteFont(const AKey: string; AFont: TFont);
  {$ENDIF}
    // Properties
    property Count: Integer read FCount;
    property Keys[Index: Integer]: string read GetKey; default;
    property Name: string read FName;
    property Text: string read GetText write SetText;
    property ValueFromIndex[Index: Integer]: string read GetValueFromIndex write SetValueFromIndex;
    property Values[const Name: string]: string read GetValueFromName write WriteString;
  end;

  { TACLIniFile }

  TACLIniFile = class(TACLUnknownObject)
  strict private
    FAutoSave: Boolean;
    FChangeLockCount: Integer;
    FEncoding: TEncoding;
    FFileName: string;
    FPrevSection: TACLIniFileSection;

    FOnChanged: TNotifyEvent;

    function GetName(AIndex: Integer): string;
    function GetSectionCount: Integer;
    function GetSectionObj(Index: Integer): TACLIniFileSection;
    procedure SectionChangeHandler(Sender: TObject);
    procedure SetFileName(const AValue: string);
  protected
    FModified: Boolean;
    FSections: TACLObjectListOf<TACLIniFileSection>;

    procedure Changed; virtual;
  public
    class function DecodeStream(const S: string): TMemoryStream{nullable};
    class function EncodeStream(const S: TStream{nullable}): string;
  public
    constructor Create; overload;
    constructor Create(const AFileName: string; AutoSave: Boolean = True); overload; virtual;
    destructor Destroy; override;
    procedure AfterConstruction; override;
    procedure Assign(AIniFile: TACLIniFile);
    procedure Merge(const AFileName: string; AOverwriteExisting: Boolean = True); overload;
    procedure Merge(const AIniFile: TACLIniFile; AOverwriteExisting: Boolean = True); overload;
    function Equals(Obj: TObject): Boolean; override;

    procedure BeginUpdate;
    procedure EndUpdate;

    // Checking for Exists
    function ExistsKey(const ASection, AKey: string): Boolean; virtual;
    function ExistsSection(const ASection: string): Boolean; virtual;
    function IsEmpty: Boolean; virtual;

    // Sections
    procedure CopySection(const ATargetName, ASourceName: string); overload;
    procedure CopySection(const ATargetName: string; ASource: TACLIniFile; const ASourceName: string); overload;
    function GetSection(const AName: string; ACanCreate: Boolean = False): TACLIniFileSection;

    // Reading
    function ReadBool(const ASection, AKey: string; ADefault: Boolean = False): Boolean;
    function ReadEnum<T>(const ASection, AKey: string; const ADefault: T): T;
    function ReadFloat(const ASection, AKey: string; const ADefault: Double = 0): Double;
    function ReadInteger(const ASection, AKey: string; ADefault: Integer = 0): Integer; virtual;
    function ReadInt64(const ASection, AKey: string; const ADefault: Int64 = 0): Int64;
    function ReadObject(const ASection, AKey: string; ALoadProc: TACLStreamProc): Boolean; overload;
    function ReadObject(const ASection, AKey: string; ALoadProc: TACLStreamMethod): Boolean; overload;
    function ReadRect(const ASection, AKey: string): TRect; overload;
    function ReadRect(const ASection, AKey: string; const ADefault: TRect): TRect; overload;
    function ReadSize(const ASection, AKey: string): TSize;
    function ReadStream(const ASection, AKey: string): TMemoryStream;{nullable}
    function ReadString(const ASection, AKey: string; const ADefault: string = ''): string;
    function ReadStringEx(const ASection, AKey: string; out AValue: string): Boolean; virtual;
    function ReadStrings(const ASection: string; AStrings: TACLStringList): Integer; overload;
    function ReadStrings(const ASection: string; AStrings: TStrings): Integer; overload;
  {$IFNDEF ACL_BASE_NOVCL}
    function ReadColor(const ASection, AKey: string; ADefault: TColor = clDefault): TColor;
    function ReadFont(const ASection, AKey: string; AFont: TFont): Boolean;
  {$ENDIF}
    procedure ReadKeys(const ASection: string; AKeys: TACLStringList); overload;
    procedure ReadKeys(const ASection: string; AProc: TACLStringEnumProc); overload;

    // Writing
    procedure WriteBool(const ASection, AKey: string; AValue, ADefaultValue: Boolean); overload;
    procedure WriteBool(const ASection, AKey: string; AValue: Boolean); overload;
    procedure WriteEnum<T>(const ASection, AKey: string; const AValue: T); overload;
    procedure WriteEnum<T>(const ASection, AKey: string; const AValue, ADefaultValue: T); overload;
    procedure WriteFloat(const ASection, AKey: string; const AValue: Double);
    procedure WriteInt64(const ASection, AKey: string; const AValue, ADefaultValue: Int64); overload;
    procedure WriteInt64(const ASection, AKey: string; const AValue: Int64); overload;
    procedure WriteInteger(const ASection, AKey: string; AValue, ADefaultValue: Integer); overload;
    procedure WriteInteger(const ASection, AKey: string; AValue: Integer); overload;
    procedure WriteObject(const ASection, AKey: string; ASaveProc: TACLStreamProc); overload;
    procedure WriteObject(const ASection, AKey: string; ASaveProc: TACLStreamMethod); overload;
    procedure WriteRect(const ASection, AKey: string; const AValue: TRect);
    procedure WriteSize(const ASection, AKey: string; const AValue: TSize);
    procedure WriteStream(const ASection, AKey: string; AStream: TStream);
    procedure WriteString(const ASection, AKey, AValue, ADefaultValue: string); overload;
    procedure WriteString(const ASection, AKey, AValue: string); overload; virtual;
    procedure WriteStrings(const ASection: string; AStrings: TACLStringList); overload;
    procedure WriteStrings(const ASection: string; AStrings: TStrings); overload;
  {$IFNDEF ACL_BASE_NOVCL}
    procedure WriteColor(const ASection, AKey: string; AColor: TColor);
    procedure WriteFont(const ASection, AKey: string; AFont: TFont);
  {$ENDIF}

    // Delete
    procedure Clear;
    function DeleteKey(const ASection, AKey: string): Boolean;
    function DeleteSection(const AName: string): Boolean;

    // Rename
    procedure RenameKey(const ASection, AKeyName, ANewKeyName: string); overload;
    procedure RenameKey(const ASection, AKeyName, ANewSection, ANewKeyName: string); overload;
    procedure RenameSection(const ASection, ANewName: string);

    // Load/Save
    procedure LoadFromFile(const AFileName: string); virtual;
    procedure LoadFromResource(Inst: HModule; const AName: string; AType: PChar);
    procedure LoadFromStream(AStream: TStream); virtual;
    procedure LoadFromString(const AString: string); overload;
    procedure LoadFromString(const AString: PChar; ACount: Integer); overload; virtual;
    function SaveToFile(const AFileName: string; AEncoding: TEncoding = nil): Boolean;
    procedure SaveToStream(AStream: TStream); overload;
    procedure SaveToStream(AStream: TStream; AEncoding: TEncoding); overload; virtual;
    function UpdateFile: Boolean; virtual;

    //# Properties
    property AutoSave: Boolean read FAutoSave write FAutoSave;
    property Encoding: TEncoding read FEncoding write FEncoding;
    property FileName: string read FFileName write SetFileName;
    property Modified: Boolean read FModified write FModified;
    //# Sections
    property SectionCount: Integer read GetSectionCount;
    property SectionObjs[Index: Integer]: TACLIniFileSection read GetSectionObj;
    property Sections[Index: Integer]: string read GetName;
    //# Events
    property OnChanged: TNotifyEvent read FOnChanged write FOnChanged;
  end;

  { TACLSyncSafeIniFile }

  TACLSyncSafeIniFile = class(TACLIniFile)
  strict private
    function GetBackupFileName: string;
  public
    procedure AfterConstruction; override;
    function UpdateFile: Boolean; override;
  end;

implementation

uses
  Math;

{ TACLIniFileSection }

procedure TACLIniFileSection.AddPair(const AKey, AValue: string; AKeyHash: Integer);
begin
  if FCount + 1 >= Length(FEntries) then
    EnsureCapacity(16);
  FEntries[FCount].Key := AKey;
  FEntries[FCount].KeyHash := AKeyHash;
  FEntries[FCount].Value := AValue;
  Inc(FCount);
  if FLockCount = 0 then Changed;
end;

procedure TACLIniFileSection.Assign(ASource: TACLIniFileSection);
var
  I: Integer;
begin
  if ASource = Self then Exit;
  BeginUpdate;
  try
    Clear;
    if ASource <> nil then
    begin
      EnsureCapacity(ASource.Count);
      for I := 0 to ASource.Count - 1 do
      begin
        with ASource.FEntries[I] do
          AddPair(Key, Value, KeyHash);
      end;
    end;
  finally
    EndUpdate;
  end;
end;

procedure TACLIniFileSection.Assign(ASource: TACLStringList);
var
  I: Integer;
begin
  BeginUpdate;
  try
    Clear;
    if ASource <> nil then
    begin
      for I := 0 to ASource.Count - 1 do
        AddPair(ASource.Names[I], ASource.ValueFromIndex[I]);
    end;
  finally
    EndUpdate;
  end;
end;

procedure TACLIniFileSection.AssignTo(ATarget: TACLStringList);
var
  I: Integer;
  LItem: PACLIniFileEntry;
begin
  ATarget.Clear;
  ATarget.Capacity := Count;
  for I := 0 to Count - 1 do
  begin
    LItem := @FEntries[I];
    if LItem.Key <> '' then
      ATarget.AddPair(LItem.Key, LItem.Value)
    else
      ATarget.Add(LItem.Value);
  end;
end;

procedure TACLIniFileSection.BeginUpdate;
begin
  Inc(FLockCount);
end;

procedure TACLIniFileSection.EndUpdate;
begin
  Dec(FLockCount);
  if FLockCount = 0 then Changed;
end;

procedure TACLIniFileSection.EnsureCapacity(ACount: Integer);
begin
  if FCount + ACount >= Length(FEntries) then
    SetLength(FEntries, FCount + ACount);
end;

function TACLIniFileSection.Exists(const AKey: string): Boolean;
var
  LEntry: PACLIniFileEntry;
begin
  Result := FindValue(AKey, LEntry);
end;

function TACLIniFileSection.Delete(const AKey: string): Boolean;
var
  LEntry: PACLIniFileEntry;
  LEntryIndex: Integer;
begin
  Result := FindValue(AKey, LEntry, 0, @LEntryIndex);
  if Result then
    Delete(LEntryIndex);
end;

procedure TACLIniFileSection.Changed;
begin
  if FLockCount = 0 then
    CallNotifyEvent(Self, FOnChange);
end;

procedure TACLIniFileSection.Clear;
begin
  FCount := 0;
end;

function TACLIniFileSection.Delete(const AIndex: Integer): Boolean;
var
  I: Integer;
begin
  if AIndex < 0 then
    Exit(False);
  if AIndex >= Count then
    Exit(False);
  for I := AIndex to FCount - 2 do
    FEntries[I] := FEntries[I + 1];
  FEntries[FCount] := Default(TACLIniFileEntry);
  Dec(FCount);
  Result := True;
end;

function TACLIniFileSection.FindValue(
  const AKey: string; out AEntry: PACLIniFileEntry;
  AKeyHash: Integer = 0; AEntryIndex: PInteger = nil): Boolean;
var
  I: Integer;
  LEntry: PACLIniFileEntry;
begin
  if Count = 0 then
    Exit(False);
  if AKeyHash = 0 then
    AKeyHash := ElfHash(AKey);
  for I := 0 to Count - 1 do
  begin
    LEntry := @FEntries[I];
    if LEntry^.KeyHash = 0 then
      LEntry^.KeyHash := ElfHash(LEntry^.Key);
    if (LEntry^.KeyHash = AKeyHash) and acCompareTokens(AKey, LEntry^.Key) then
    begin
      AEntry := LEntry;
      if AEntryIndex <> nil then
        AEntryIndex^ := I;
      Exit(True);
    end;
  end;
  Result := False;
end;

function TACLIniFileSection.ReadBool(const AKey: string; ADefault: Boolean): Boolean;
var
  LEntry: PACLIniFileEntry;
begin
  if FindValue(AKey, LEntry) then
    Result := StrToIntDef(LEntry^.Value, Ord(ADefault)) <> 0
  else
    Result := ADefault;
end;

function TACLIniFileSection.ReadEnum<T>(const AKey: string; const ADefault: T): T;
var
  LEntry: PACLIniFileEntry;
  LValue: Integer;
begin
  if FindValue(AKey, LEntry) and TryStrToInt(LEntry^.Value, LValue) then
    Result := TACLEnumHelper.SetValue<T>(LValue)
  else
    Result := ADefault;
end;

function TACLIniFileSection.ReadFloat(const AKey: string; const ADefault: Double): Double;
var
  AData: string;
  AValue: Extended;
begin
  try
    AData := ReadString(AKey);
    if not TextToFloat({$IFDEF FPC}PChar{$ENDIF}(AData), AValue, InvariantFormatSettings) then
    begin
      if not TextToFloat({$IFDEF FPC}PChar{$ENDIF}(AData), AValue) then // Backward compatibility
        AValue := ADefault;
    end;
    Result := AValue;
  except
    Result := ADefault;
  end;
end;

function TACLIniFileSection.ReadInt32(const AKey: string; ADefault: Integer): Integer;
var
  LEntry: PACLIniFileEntry;
begin
  if FindValue(AKey, LEntry) then
    Result := StrToIntDef(LEntry^.Value, ADefault)
  else
    Result := ADefault;
end;

function TACLIniFileSection.ReadInt64(const AKey: string; const ADefault: Int64): Int64;
var
  LEntry: PACLIniFileEntry;
begin
  if FindValue(AKey, LEntry) then
    Result := StrToInt64Def(LEntry^.Value, ADefault)
  else
    Result := ADefault;
end;

function TACLIniFileSection.ReadObject(const AKey: string; ALoadProc: TACLStreamProc): Boolean;
var
  LStream: TStream;
begin
  Result := False;
  try
    LStream := ReadStream(AKey);
    if LStream <> nil then
    try
      if LStream.Size > 0 then
      begin
        ALoadProc(LStream);
        Result := True;
      end;
    finally
      LStream.Free;
    end;
  except
    // do nothing
  end;
end;

function TACLIniFileSection.ReadObject(const AKey: string; ALoadProc: TACLStreamMethod): Boolean;
begin
  Result := ReadObject(AKey, procedure (AStream: TStream) begin ALoadProc(AStream); end);
end;

function TACLIniFileSection.ReadRect(const AKey: string): TRect;
begin
  Result := ReadRect(AKey, NullRect);
end;

function TACLIniFileSection.ReadRect(const AKey: string; const ADefault: TRect): TRect;
var
  LEntry: PACLIniFileEntry;
begin
  if FindValue(AKey, LEntry) then
    Result := acStringToRect(LEntry^.Value)
  else
    Result := ADefault;
end;

function TACLIniFileSection.ReadSize(const AKey: string): TSize;
begin
  Result := acStringToSize(ReadString(AKey));
end;

function TACLIniFileSection.ReadStream(const AKey: string): TMemoryStream;
var
  LEntry: PACLIniFileEntry;
begin
  if FindValue(AKey, LEntry) then
    Result := TACLIniFile.DecodeStream(LEntry^.Value)
  else
    Result := nil;
end;

function TACLIniFileSection.ReadString(const AKey, ADefault: string): string;
var
  LEntry: PACLIniFileEntry;
begin
  if FindValue(AKey, LEntry) then
    Result := LEntry.Value
  else
    Result := ADefault;
end;

function TACLIniFileSection.ReadStringEx(const AKey: string; out AValue: string): Boolean;
var
  LEntry: PACLIniFileEntry;
begin
  Result := FindValue(AKey, LEntry);
  if Result then
    AValue := LEntry.Value
end;

procedure TACLIniFileSection.WriteBool(const AKey: string; const AValue: Boolean);
begin
  WriteInt32(AKey, Ord(AValue));
end;

procedure TACLIniFileSection.WriteBool(const AKey: string; const AValue, ADefaultValue: Boolean);
begin
  if AValue <> ADefaultValue then
    WriteBool(AKey, AValue)
  else
    Delete(AKey);
end;

procedure TACLIniFileSection.WriteEnum<T>(const AKey: string; const AValue: T);
begin
  WriteInt32(AKey, TACLEnumHelper.GetValue<T>(AValue));
end;

procedure TACLIniFileSection.WriteEnum<T>(const AKey: string; const AValue, ADefaultValue: T);
var
  LValue1: Integer;
  LValue2: Integer;
begin
  LValue1 := TACLEnumHelper.GetValue<T>(AValue);
  LValue2 := TACLEnumHelper.GetValue<T>(ADefaultValue);
  if LValue1 <> LValue2 then
    WriteInt32(AKey, LValue1)
  else
    Delete(AKey);
end;

procedure TACLIniFileSection.WriteFloat(const AKey: string; const AValue: Double);
begin
  WriteString(AKey, FloatToStr(AValue, InvariantFormatSettings));
end;

procedure TACLIniFileSection.WriteInt32(const AKey: string; const AValue: Integer);
begin
  WriteString(AKey, IntToStr(AValue));
end;

procedure TACLIniFileSection.WriteInt32(const AKey: string; const AValue, ADefaultValue: Integer);
begin
  if AValue <> ADefaultValue then
    WriteInt32(AKey, AValue)
  else
    Delete(AKey);
end;

procedure TACLIniFileSection.WriteInt64(const AKey: string; const AValue, ADefaultValue: Int64);
begin
  if AValue <> ADefaultValue then
    WriteInt64(AKey, AValue)
  else
    Delete(AKey);
end;

procedure TACLIniFileSection.WriteObject(const AKey: string; ASaveProc: TACLStreamProc);
var
  LStream: TMemoryStream;
begin
  LStream := TMemoryStream.Create;
  try
    ASaveProc(LStream);
    WriteStream(AKey, LStream);
  finally
    LStream.Free;
  end;
end;

procedure TACLIniFileSection.WriteObject(const AKey: string; ASaveProc: TACLStreamMethod);
begin
  WriteObject(AKey, procedure (S: TStream) begin ASaveProc(S); end);
end;

procedure TACLIniFileSection.WriteInt64(const AKey: string; const AValue: Int64);
begin
  WriteString(AKey, IntToStr(AValue));
end;

procedure TACLIniFileSection.WriteRect(const AKey: string; const AValue: TRect);
begin
  WriteString(AKey, acRectToString(AValue));
end;

procedure TACLIniFileSection.WriteSize(const AKey: string; const AValue: TSize);
begin
  WriteString(AKey, acSizeToString(AValue));
end;

procedure TACLIniFileSection.WriteStream(const AKey: string; AStream: TStream);
begin
  WriteString(AKey, TACLIniFile.EncodeStream(AStream), '');
end;

procedure TACLIniFileSection.WriteString(const AKey, AValue, ADefaultValue: string);
begin
  if AValue <> ADefaultValue then
    WriteString(AKey, AValue)
  else
    Delete(AKey);
end;

procedure TACLIniFileSection.WriteString(const AKey, AValue: string);
var
  LEntry: PACLIniFileEntry;
  LKeyHash: Integer;
begin
  LKeyHash := ElfHash(AKey);
  if FindValue(AKey, LEntry, LKeyHash) then
  begin
    LEntry^.Value := AValue;
    Changed;
  end
  else
    AddPair(AKey, AValue, LKeyHash);
end;

{$IFNDEF ACL_BASE_NOVCL}
function TACLIniFileSection.ReadColor(const AKey: string; ADefault: TColor): TColor;
var
  A: array[0..2] of Integer;
begin
  case acSplitStringAsIntegerArray(ReadString(AKey), ',', @A[0], Length(A)) of
    0: Result := ADefault;
    1: Result := {%H-}A[0];
    else
      Result := RGB(A[0], A[1], A[2]);
  end;
end;

function TACLIniFileSection.ReadFont(const AKey: string; AFont: TFont): Boolean;
var
  AFontStr: string;
begin
  Result := ReadStringEx(AKey, AFontStr);
  if Result then
    acStringToFont(AFontStr, AFont);
end;

procedure TACLIniFileSection.WriteColor(const AKey: string; AColor: TColor);
begin
  AColor := ColorToRGB(AColor);
  WriteString(AKey, IntToStr(GetRValue(AColor)) + ',' + IntToStr(GetGValue(AColor)) + ',' + IntToStr(GetBValue(AColor)));
end;

procedure TACLIniFileSection.WriteFont(const AKey: string; AFont: TFont);
begin
  WriteString(AKey, acFontToString(AFont));
end;
{$ENDIF}

function TACLIniFileSection.GetKey(Index: Integer): string;
begin
  Result := FEntries[Index].Key;
end;

function TACLIniFileSection.GetText: string;
var
  LList: TACLStringList;
begin
  if Count = 0 then
    Exit('');

  LList := TACLStringList.Create;
  try
    AssignTo(LList);
    Result := LList.Text;
  finally
    LList.Free;
  end;
end;

function TACLIniFileSection.GetValueFromIndex(Index: Integer): string;
begin
  if InRange(Index, 0, Count - 1) then
    Result := FEntries[Index].Value
  else
    Result := '';
end;

function TACLIniFileSection.GetValueFromName(const Name: string): string;
var
  LEntry: PACLIniFileEntry;
begin
  if FindValue(Name, LEntry) then
    Result := LEntry.Value
  else
    Result := '';
end;

procedure TACLIniFileSection.Merge(const ASource: string; AOverwriteExisting: Boolean);
var
  LList: TACLStringList;
begin
  LList := TACLStringList.Create(ASource, True);
  try
    Merge(LList, AOverwriteExisting);
  finally
    LList.Free
  end;
end;

procedure TACLIniFileSection.Merge(const ASource: TACLIniFileSection; AOverwriteExisting: Boolean);
var
  I: Integer;
  LSource: PACLIniFileEntry;
  LTarget: PACLIniFileEntry;
begin
  if Count = 0 then
  begin
    Assign(ASource);
    Exit;
  end;

  for I := 0 to ASource.Count - 1 do
  begin
    LSource := @ASource.FEntries[I];
    if FindValue(LSource^.Key, LTarget, LSource^.KeyHash) then
    begin
      if AOverwriteExisting then
        LTarget^.Value := LSource^.Value;
    end
    else
      AddPair(LSource^.Key, LSource^.Value, LSource^.KeyHash);
  end;
end;

procedure TACLIniFileSection.Merge(const ASource: TACLStringList; AOverwriteExisting: Boolean);
var
  I: Integer;
  LName: string;
begin
  for I := 0 to ASource.Count - 1 do
  begin
    LName := ASource.Names[I];
    if AOverwriteExisting or not Exists(LName) then
      Values[LName] := ASource.ValueFromIndex[I]
  end;
end;

procedure TACLIniFileSection.SetName(const AValue: string);
begin
  if AValue <> Name then
  begin
    FName := AValue;
    FNameHash := 0;
    Changed;
  end;
end;

procedure TACLIniFileSection.SetText(const AText: string);
var
  LList: TACLStringList;
begin
  LList := TACLStringList.Create(AText, True);
  try
    Assign(LList);
  finally
    LList.Free;
  end;
end;

procedure TACLIniFileSection.SetValueFromIndex(Index: Integer; const AValue: string);
begin
  if InRange(Index, 0, Count - 1) then
    FEntries[Index].Value := AValue;
end;

{ TACLIniFile }

constructor TACLIniFile.Create;
begin
  Create('', False);
end;

constructor TACLIniFile.Create(const AFileName: string; AutoSave: Boolean = True);
begin
  inherited Create;
  FAutoSave := AutoSave;
  FFileName := AFileName;
  FEncoding := TEncoding.Unicode;
  FSections := TACLObjectListOf<TACLIniFileSection>.Create;
end;

destructor TACLIniFile.Destroy;
begin
  if AutoSave then
    UpdateFile;
  FreeAndNil(FSections);
  inherited Destroy;
end;

procedure TACLIniFile.AfterConstruction;
begin
  inherited;
  if FFileName <> '' then
    LoadFromFile(FFileName);
end;

procedure TACLIniFile.Assign(AIniFile: TACLIniFile);
var
  M: TMemoryStream;
begin
  Clear;
  if AIniFile <> nil then
  begin
    M := TMemoryStream.Create;
    try
      AIniFile.SaveToStream(M);
      M.Position := 0;
      LoadFromStream(M);
    finally
      M.Free;
    end;
  end;
end;

class function TACLIniFile.DecodeStream(const S: string): TMemoryStream;
begin
  if S = '' then
    Exit(nil);
  if S[1] = '!' then
    Result := TACLMimecode.Decode(PChar(S) + 1, Length(S) - 1)
  else
    Result := TACLHexcode.Decode(S); // backward compatibility
end;

class function TACLIniFile.EncodeStream(const S: TStream): string;
begin
  if (S <> nil) and (S.Size > 0) then
    Result := TACLMimecode.Encode(S, '!')
  else
    Result := '';
end;

procedure TACLIniFile.Merge(const AFileName: string; AOverwriteExisting: Boolean);
var
  LSource: TACLIniFile;
begin
  LSource := TACLIniFile.Create(AFileName, False);
  try
    Merge(LSource, AOverwriteExisting);
  finally
    LSource.Free;
  end;
end;

procedure TACLIniFile.Merge(const AIniFile: TACLIniFile; AOverwriteExisting: Boolean = True);
var
  I: Integer;
  LSource: TACLIniFileSection;
  LTarget: TACLIniFileSection;
begin
  BeginUpdate;
  try
    for I := 0 to AIniFile.SectionCount - 1 do
    begin
      LSource := AIniFile.SectionObjs[I];
      LTarget := GetSection(LSource.Name, True);
      LTarget.Merge(LSource, AOverwriteExisting);
    end;
    Changed;
  finally
    EndUpdate;
  end;
end;

function TACLIniFile.Equals(Obj: TObject): Boolean;
var
  M1, M2: TMemoryStream;
begin
  Result := False;
  if Obj is TACLIniFile then
  begin
    M1 := TMemoryStream.Create;
    M2 := TMemoryStream.Create;
    try
      SaveToStream(M1);
      TACLIniFile(Obj).SaveToStream(M2);
      Result := (M1.Size = M2.Size) and CompareMem(M1.Memory, M2.Memory, M1.Size);
    finally
      M1.Free;
      M2.Free;
    end;
  end;
end;

procedure TACLIniFile.BeginUpdate;
begin
  Inc(FChangeLockCount);
end;

procedure TACLIniFile.EndUpdate;
begin
  Dec(FChangeLockCount);
  if FChangeLockCount = 0 then
    Changed;
end;

function TACLIniFile.ExistsKey(const ASection, AKey: string): Boolean;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  Result := (LSection <> nil) and LSection.Exists(AKey);
end;

function TACLIniFile.ExistsSection(const ASection: string): Boolean;
begin
  Result := GetSection(ASection) <> nil;
end;

function TACLIniFile.IsEmpty: Boolean;
begin
  Result := SectionCount = 0;
end;

function TACLIniFile.ReadBool(const ASection, AKey: string; ADefault: Boolean = False): Boolean;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  if LSection <> nil then
    Result := LSection.ReadBool(AKey, ADefault)
  else
    Result := ADefault;
end;

function TACLIniFile.ReadEnum<T>(const ASection, AKey: string; const ADefault: T): T;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  if LSection <> nil then
    Result := LSection.ReadEnum<T>(AKey, ADefault)
  else
    Result := ADefault;
end;

function TACLIniFile.ReadFloat(const ASection, AKey: string; const ADefault: Double = 0): Double;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  if LSection <> nil then
    Result := LSection.ReadFloat(AKey, ADefault)
  else
    Result := ADefault;
end;

function TACLIniFile.ReadInteger(const ASection, AKey: string; ADefault: Integer = 0): Integer;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  if LSection <> nil then
    Result := LSection.ReadInt32(AKey, ADefault)
  else
    Result := ADefault;
end;

function TACLIniFile.ReadInt64(const ASection, AKey: string; const ADefault: Int64 = 0): Int64;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  if LSection <> nil then
    Result := LSection.ReadInt64(AKey, ADefault)
  else
    Result := ADefault;
end;

function TACLIniFile.ReadRect(const ASection, AKey: string): TRect;
begin
  Result := ReadRect(ASection, AKey, NullRect);
end;

function TACLIniFile.ReadRect(const ASection, AKey: string; const ADefault: TRect): TRect;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  if LSection <> nil then
    Result := LSection.ReadRect(AKey, ADefault)
  else
    Result := ADefault;
end;

function TACLIniFile.ReadSize(const ASection, AKey: string): TSize;
begin
  Result := acStringToSize(ReadString(ASection, AKey));
end;

function TACLIniFile.ReadStream(const ASection, AKey: string): TMemoryStream;{nullable}
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  if LSection <> nil then
    Result := LSection.ReadStream(AKey)
  else
    Result := nil;
end;

function TACLIniFile.ReadString(const ASection, AKey: string; const ADefault: string = ''): string;
begin
  if not ReadStringEx(ASection, AKey, Result) then
    Result := ADefault;
end;

function TACLIniFile.ReadStringEx(const ASection, AKey: string; out AValue: string): Boolean;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  Result := (LSection <> nil) and LSection.ReadStringEx(AKey, AValue);
end;

function TACLIniFile.ReadStrings(const ASection: string; AStrings: TACLStringList): Integer;
var
  I: Integer;
  LCount: Integer;
  LSection: TACLIniFileSection;
begin
  AStrings.Clear;
  LSection := GetSection(ASection);
  if LSection <> nil then
  begin
    LCount := LSection.ReadInt32('Count', -1);
    if LCount > -1 then
    begin
      AStrings.Capacity := LCount;
      for I := 1 to LCount do
        AStrings.Add(LSection.Values['i' + IntToStr(I)]);
    end
    else
      LSection.AssignTo(AStrings); // backward compatibility
  end;
  Result := AStrings.Count;
end;

function TACLIniFile.ReadStrings(const ASection: string; AStrings: TStrings): Integer;
var
  LStrings: TACLStringList;
begin
  LStrings := TACLStringList.Create;
  try
    Result := ReadStrings(ASection, LStrings);
    AStrings.Assign(LStrings);
  finally
    LStrings.Free;
  end;
end;

{$IFNDEF ACL_BASE_NOVCL}
function TACLIniFile.ReadColor(const ASection, AKey: string; ADefault: TColor = clDefault): TColor;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  if LSection <> nil then
    Result := LSection.ReadColor(AKey, ADefault)
  else
    Result := ADefault;
end;

function TACLIniFile.ReadFont(const ASection, AKey: string; AFont: TFont): Boolean;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  Result := (LSection <> nil) and LSection.ReadFont(AKey, AFont);
end;
{$ENDIF}

procedure TACLIniFile.ReadKeys(const ASection: string; AKeys: TACLStringList);
var
  AList: TACLIniFileSection;
  AName: string;
  I: Integer;
begin
  AList := GetSection(ASection);
  if AList <> nil then
  begin
    AKeys.EnsureCapacity(AList.Count);
    for I := 0 to AList.Count - 1 do
    begin
      AName := AList.Keys[I];
      if AName <> '' then
        AKeys.Add(AName);
    end;
  end;
end;

procedure TACLIniFile.ReadKeys(const ASection: string; AProc: TACLStringEnumProc);
var
  AList: TACLIniFileSection;
  AName: string;
  I: Integer;
begin
  AList := GetSection(ASection);
  if AList <> nil then
    for I := 0 to AList.Count - 1 do
    begin
      AName := AList.Keys[I];
      if AName <> '' then
        AProc(AName);
    end;
end;

function TACLIniFile.ReadObject(const ASection, AKey: string; ALoadProc: TACLStreamProc): Boolean;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  Result := (LSection <> nil) and LSection.ReadObject(AKey, ALoadProc);
end;

function TACLIniFile.ReadObject(const ASection, AKey: string; ALoadProc: TACLStreamMethod): Boolean;
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  Result := (LSection <> nil) and LSection.ReadObject(AKey, ALoadProc);
end;

procedure TACLIniFile.WriteBool(const ASection, AKey: string; AValue: Boolean);
begin
  WriteInteger(ASection, AKey, Ord(AValue));
end;

procedure TACLIniFile.WriteEnum<T>(const ASection, AKey: string; const AValue: T);
begin
  GetSection(ASection, True).WriteEnum<T>(AKey, AValue);
end;

procedure TACLIniFile.WriteEnum<T>(const ASection, AKey: string; const AValue, ADefaultValue: T);
var
  LValue1: Integer;
  LValue2: Integer;
begin
  LValue1 := TACLEnumHelper.GetValue<T>(AValue);
  LValue2 := TACLEnumHelper.GetValue<T>(ADefaultValue);
  if LValue1 <> LValue2 then
    WriteInteger(ASection, AKey, LValue1)
  else
    DeleteKey(ASection, AKey);
end;

procedure TACLIniFile.WriteBool(const ASection, AKey: string; AValue, ADefaultValue: Boolean);
begin
  WriteInteger(ASection, AKey, Ord(AValue), Ord(ADefaultValue));
end;

procedure TACLIniFile.WriteFloat(const ASection, AKey: string; const AValue: Double);
begin
  WriteString(ASection, AKey, FloatToStr(AValue, InvariantFormatSettings));
end;

procedure TACLIniFile.WriteInteger(const ASection, AKey: string; AValue: Integer);
begin
  WriteString(ASection, AKey, IntToStr(AValue));
end;

procedure TACLIniFile.WriteInteger(const ASection, AKey: string; AValue, ADefaultValue: Integer);
begin
  if AValue <> ADefaultValue then
    WriteInteger(ASection, AKey, AValue)
  else
    DeleteKey(ASection, AKey);
end;

procedure TACLIniFile.WriteInt64(const ASection, AKey: string; const AValue: Int64);
begin
  WriteString(ASection, AKey, IntToStr(AValue));
end;

procedure TACLIniFile.WriteInt64(const ASection, AKey: string; const AValue, ADefaultValue: Int64);
begin
  if AValue <> ADefaultValue then
    WriteInt64(ASection, AKey, AValue)
  else
    DeleteKey(ASection, AKey);
end;

procedure TACLIniFile.WriteObject(const ASection, AKey: string; ASaveProc: TACLStreamProc);
var
  LStream: TMemoryStream;
begin
  LStream := TMemoryStream.Create;
  try
    ASaveProc(LStream);
    WriteString(ASection, AKey, EncodeStream(LStream), '');
  finally
    LStream.Free;
  end;
end;

procedure TACLIniFile.WriteObject(const ASection, AKey: string; ASaveProc: TACLStreamMethod);
begin
  WriteObject(ASection, AKey, procedure (S: TStream) begin ASaveProc(S); end);
end;

procedure TACLIniFile.WriteRect(const ASection, AKey: string; const AValue: TRect);
begin
  WriteString(ASection, AKey, acRectToString(AValue));
end;

procedure TACLIniFile.WriteSize(const ASection, AKey: string; const AValue: TSize);
begin
  WriteString(ASection, AKey, acSizeToString(AValue));
end;

procedure TACLIniFile.WriteStream(const ASection, AKey: string; AStream: TStream);
begin
  BeginUpdate;
  try
    GetSection(ASection, True).WriteStream(AKey, AStream);
  finally
    EndUpdate;
  end;
end;

procedure TACLIniFile.WriteString(const ASection, AKey, AValue: string);
begin
  BeginUpdate;
  try
    GetSection(ASection, True).WriteString(AKey, AValue);
  finally
    EndUpdate;
  end;
end;

procedure TACLIniFile.WriteStrings(const ASection: string; AStrings: TACLStringList);
var
  LSection: TACLIniFileSection;
  I: Integer;
begin
  BeginUpdate;
  try
    LSection := GetSection(ASection, True);
    LSection.Clear;
    LSection.EnsureCapacity(AStrings.Count + 1);
    LSection.WriteInt32('Count', AStrings.Count);
    for I := 0 to AStrings.Count - 1 do
      LSection.WriteString('i' + IntToStr(I + 1), AStrings[I]);
  finally
    EndUpdate;
  end;
end;

procedure TACLIniFile.WriteStrings(const ASection: string; AStrings: TStrings);
var
  LSection: TACLIniFileSection;
  I: Integer;
begin
  BeginUpdate;
  try
    LSection := GetSection(ASection, True);
    LSection.Clear;
    LSection.EnsureCapacity(AStrings.Count + 1);
    LSection.WriteInt32('Count', AStrings.Count);
    for I := 0 to AStrings.Count - 1 do
      LSection.WriteString('i' + IntToStr(I + 1), AStrings[I]);
  finally
    EndUpdate;
  end;
end;

procedure TACLIniFile.WriteString(const ASection, AKey, AValue, ADefaultValue: string);
begin
  if AValue <> ADefaultValue then
    WriteString(ASection, AKey, AValue)
  else
    DeleteKey(ASection, AKey);
end;

{$IFNDEF ACL_BASE_NOVCL}
procedure TACLIniFile.WriteColor(const ASection, AKey: string; AColor: TColor);
begin
  GetSection(ASection, True).WriteColor(AKey, AColor);
end;

procedure TACLIniFile.WriteFont(const ASection, AKey: string; AFont: TFont);
begin
  GetSection(ASection, True).WriteFont(AKey, AFont);
end;
{$ENDIF}

procedure TACLIniFile.Clear;
begin
  BeginUpdate;
  try
    FPrevSection := nil;
    FSections.Clear;
    Changed;
  finally
    EndUpdate;
  end;
end;

procedure TACLIniFile.CopySection(const ATargetName, ASourceName: string);
begin
  CopySection(ATargetName, Self, ASourceName);
end;

procedure TACLIniFile.CopySection(const ATargetName: string;
  ASource: TACLIniFile; const ASourceName: string);
begin
  GetSection(ATargetName, True).Assign(ASource.GetSection(ASourceName));
end;

function TACLIniFile.DeleteKey(const ASection, AKey: string): Boolean;
var
  AList: TACLIniFileSection;
begin
  AList := GetSection(ASection);
  Result := (AList <> nil) and AList.Delete(AKey);
end;

function TACLIniFile.DeleteSection(const AName: string): Boolean;
var
  ASection: TACLIniFileSection;
begin
  ASection := GetSection(AName);
  Result := ASection <> nil;
  if Result then
  begin
    if ASection = FPrevSection then
      FPrevSection := nil;
    FSections.Remove(ASection);
    Changed;
  end;
end;

procedure TACLIniFile.RenameKey(const ASection, AKeyName, ANewKeyName: string);
begin
  RenameKey(ASection, AKeyName, ASection, ANewKeyName);
end;

procedure TACLIniFile.RenameKey(const ASection, AKeyName, ANewSection, ANewKeyName: string);
var
  LEntry: PACLIniFileEntry;
  LEntryIndex: Integer;
  LSection: TACLIniFileSection;
  LValue: string;
begin
  LSection := GetSection(ASection);
  if (LSection <> nil) and LSection.FindValue(AKeyName, LEntry, 0, @LEntryIndex) then
  begin
    LValue := LEntry^.Value;
    LSection.Delete(LEntryIndex);
    WriteString(ANewSection, ANewKeyName, LValue);
  end;
end;

procedure TACLIniFile.RenameSection(const ASection, ANewName: string);
var
  LSection: TACLIniFileSection;
begin
  LSection := GetSection(ASection);
  if LSection <> nil then
  begin
    if GetSection(ANewName) <> nil then
      raise EInvalidOperation.CreateFmt('Failed to rename "%s", the "%s" section is already exists', [ASection, ANewName]);
    LSection.SetName(ANewName);
  end;
end;

procedure TACLIniFile.LoadFromFile(const AFileName: string);
var
  LStream: TStream;
begin
  BeginUpdate;
  try
    Clear;
    if TACLBufferedFileStream.TryCreate(AFileName, fmOpenReadOnly, LStream) then
    try
      LoadFromStream(LStream);
    finally
      LStream.Free;
    end;
  finally
    EndUpdate;
    FModified := False;
  end;
end;

procedure TACLIniFile.LoadFromResource(Inst: HModule; const AName: string; AType: PChar);
var
  AResStream: TStream;
begin
  AResStream := TResourceStream.Create(Inst, AName, AType);
  try
    LoadFromStream(AResStream);
  finally
    AResStream.Free;
  end;
end;

procedure TACLIniFile.LoadFromStream(AStream: TStream);
begin
  LoadFromString(acLoadString(AStream, nil, FEncoding));
end;

procedure TACLIniFile.LoadFromString(const AString: string);
begin
  LoadFromString(PChar(AString), Length(AString));
end;

function TACLIniFile.SaveToFile(const AFileName: string; AEncoding: TEncoding = nil): Boolean;
var
  LStream: TStream;
begin
  acFileSetAttr(AFileName, 0);
  Result := TACLBufferedFileStream.TryCreate(AFileName, fmCreateShared, LStream);
  if Result then
  try
    SaveToStream(LStream, AEncoding);
  finally
    LStream.Free;
  end;
end;

procedure TACLIniFile.SaveToStream(AStream: TStream);
begin
  SaveToStream(AStream, TEncoding.Unicode);
end;

procedure TACLIniFile.SaveToStream(AStream: TStream; AEncoding: TEncoding);
var
  I, J: Integer;
  LKey: string;
  LSection: TACLIniFileSection;
  LValue: string;
begin
  if AEncoding = TEncoding.Unicode then
    AEncoding := nil; // TACLStreamHelper will operate in more optimal way

  AStream.WriteBOM(AEncoding);
  for I := 0 to FSections.Count - 1 do
  begin
    LSection := FSections.List[I];
    if LSection.Count = 0 then
      Continue;
    // We cannot use that because of SectionData[''] allow us to set raw data
    // LSection.SortLogical;
    AStream.WriteString('[', AEncoding);
    AStream.WriteString(LSection.Name, AEncoding);
    AStream.WriteString(']', AEncoding);
    AStream.WriteString(acCRLF, AEncoding);
    for J := 0 to LSection.Count - 1 do
    begin
      LKey := LSection.FEntries[J].Key;
      LValue := LSection.FEntries[J].Value;
      if LKey = '' then // raw data
        AStream.WriteString(LValue, AEncoding)
      else
      begin
        AStream.WriteString(LKey, AEncoding);
        AStream.WriteString('=', AEncoding);
        AStream.WriteString(LValue, AEncoding);
      end;
      AStream.WriteString(acCRLF, AEncoding);
    end;
    AStream.WriteString(acCRLF, AEncoding);
  end;
end;

function TACLIniFile.UpdateFile: Boolean;
begin
  Result := FFileName <> '';
  if Result and Modified then
  begin
    Result := SaveToFile(FFileName, Encoding);
    if Result then
      FModified := False;
  end;
end;

function TACLIniFile.GetSection(const AName: string; ACanCreate: Boolean): TACLIniFileSection;
var
  I: Integer;
  LNameHash: Integer;
  LSection: TACLIniFileSection;
begin
  Result := nil;
  LNameHash := 0;
  if FSections.Count > 0 then
  begin
    if (FPrevSection <> nil) and acCompareTokens(FPrevSection.Name, AName) then
      Exit(FPrevSection);

    LNameHash := ElfHash(AName);
    for I := 0 to FSections.Count - 1 do
    begin
      LSection := FSections.List[I];
      if LSection.FNameHash = 0 then
        LSection.FNameHash := ElfHash(LSection.Name);
      if (LSection.FNameHash = LNameHash) and acCompareTokens(LSection.Name, AName) then
      begin
        FPrevSection := LSection;
        Exit(FPrevSection);
      end;
    end;
  end;

  if (Result = nil) and ACanCreate then
  begin
    Result := TACLIniFileSection.Create;
    Result.SetName(AName);
    Result.FNameHash := LNameHash;
    Result.FOnChange := SectionChangeHandler;
    FSections.Add(Result);
  end;
end;

procedure TACLIniFile.Changed;
begin
  FModified := True;
  if FChangeLockCount = 0 then
    CallNotifyEvent(Self, OnChanged);
end;

procedure TACLIniFile.LoadFromString(const AString: PChar; ACount: Integer);

  procedure ParseLine(S, F: PChar; var ASection: TACLIniFileSection);
  var
    K: PChar;
  begin
    if S = F then
      Exit;
    if S^ = '[' then
      ASection := GetSection(acMakeString(S + 1, F - 1), True)
    else
      if ASection <> nil then
      begin
        K := acStrScan(S, acStringLength(S, F), '=');
        if K = nil then // raw data
          ASection.AddPair('', acMakeString(S, F))
        else
          ASection.AddPair(acMakeString(S, K), acMakeString(K + 1, F));
      end;
  end;

var
  LSection: TACLIniFileSection;
  S, P, F: PChar;
begin
  BeginUpdate;
  try
    Clear;
    P := AString;
    S := P;
    F := S + ACount;
    LSection := nil;
    while P < F do
    begin
      if (P^ <> #10) and (P^ <> #13){$IFDEF UNICODE}and (Ord(P^) <> Ord(acLineSeparator)){$ENDIF} then
        Inc(P)
      else
      begin
        ParseLine(S, P, LSection);
      {$IFDEF UNICODE}
        if Ord(P^) = Ord(acLineSeparator) then Inc(P);
      {$ENDIF}
        if Ord(P^) = Ord(#13) then Inc(P);
        if Ord(P^) = Ord(#10) then Inc(P);
        S := P;
      end;
    end;
    ParseLine(S, P, LSection);
  finally
    EndUpdate;
  end;
end;

function TACLIniFile.GetSectionCount: Integer;
begin
  Result := FSections.Count;
end;

function TACLIniFile.GetName(AIndex: Integer): string;
begin
  Result := SectionObjs[AIndex].Name;
end;

function TACLIniFile.GetSectionObj(Index: Integer): TACLIniFileSection;
begin
  Result := FSections.Items[Index];
end;

procedure TACLIniFile.SectionChangeHandler(Sender: TObject);
begin
  Changed;
end;

procedure TACLIniFile.SetFileName(const AValue: string);
begin
  if not acSameText(AValue, FileName) then
  begin
    FFileName := AValue;
    Changed;
  end;
end;

{ TACLSyncSafeIniFile }

procedure TACLSyncSafeIniFile.AfterConstruction;
begin
  try
    inherited;
  except
    Clear;
  end;
  if (SectionCount = 0) and acFileExists(GetBackupFileName) then
    LoadFromFile(GetBackupFileName);
end;

function TACLSyncSafeIniFile.UpdateFile: Boolean;
var
  LTempFileName: string;
begin
  Result := True;
  if Modified then
  begin
    LTempFileName := FileName + '.new';
    Result := SaveToFile(LTempFileName, Encoding) and
      acReplaceFile(LTempFileName, FileName, GetBackupFileName);
    if Result then
      FModified := False;
  end
end;

function TACLSyncSafeIniFile.GetBackupFileName: string;
begin
  Result := FileName + '.bak';
end;

end.
