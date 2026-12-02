////////////////////////////////////////////////////////////////////////////////
//
//  Project:   Artem's Components Library aka ACL
//             v7.0
//
//  Purpose:   String Utilities
//
//  Author:    Artem Izmaylov
//             © 2006-2026
//             www.aimp.ru
//
//  FPC:       OK
//
unit ACL.Utils.Strings;

{$I ACL.Config.inc}
{$POINTERMATH ON}

interface

uses
{$IFDEF MSWINDOWS}
  Winapi.Windows,
{$ELSE}
  LazUtf8,
{$ENDIF}
  // VCL
{$IFNDEF ACL_BASE_NOVCL}
  {Vcl.}Graphics,
{$ENDIF}
  // System
  {System.}Character,
  {System.}Classes,
  {System.}Generics.Collections,
  {System.}Math,
  {System.}StrUtils,
  {System.}SysUtils,
  {System.}Types,
  System.UITypes,
  // ACL
  ACL.Threading,
  ACL.Utils.Common;

const
  acCRLF = #13#10;
  acEmptyStr = '';
  acEmptyStrA = AnsiString('');
  acEmptyStrU = UnicodeString('');
  acLineBreakMacro = '\n';
  acLineSeparator  = {$IFDEF UNICODE}#$2028{$ELSE}#$E2#$80#$A8{$ENDIF};
  acZeroWidthSpace = {$IFDEF UNICODE}#$200B{$ELSE}#$E2#$80#$8B{$ENDIF};

  acHighSurrogateShift = 10;
  acMaxHighSurrogate = $DBFF;
  acMaxLowSurrogate  = $DFFF;
  acMinHighSurrogate = $D800;
  acMinLowSurrogate  = $DC00;
  acUCS4Base         = $10000;

  CP_UTF16LE = 1200; // aka Unicode
  CP_UTF16BE = 1201; // aka Unicode-BigEndian

type
  TAnsiStringDynArray = array of AnsiString;
  TAnsiSplitStringCallback = reference to procedure (ACursorStart, ACursorNext: PAnsiChar);
  TWideSplitStringCallback = reference to procedure (ACursorStart, ACursorNext: PWideChar);
  TSplitStringOption = (ssoTrim, ssoNonEmpty);
  TSplitStringOptions = set of TSplitStringOption;

  { TACLTimeFormat }

  TACLFormatTimePart = (ftpMilliSeconds, ftpSeconds, ftpMinutes, ftpHours, ftpDays);
  TACLFormatTimeParts = set of TACLFormatTimePart;

  TACLTimeFormat = class
  public const
    BracketsIn  = ['(', '['];
    BracketsOut = [')', ']'];
  public
    class function Build(ATimeInSeconds: Single): string; overload;
    class function Build(ATimeInSeconds: Single; AParts: TACLFormatTimeParts;
      ASuppressZeroValues: Boolean): string; overload;
    class function Build(ATimeInSeconds: Single; AParts: TACLFormatTimeParts;
      const APartDelimiter: string = ':'; ASuppressZeroValues: Boolean = False): string; overload;

    // Parts;Delimiter;Flags
    // Parts: can be (D)ay, (H)our, (M)inute, (S)econd, (Z)millisecond
    // Delimiter: default is ":"
    // Flags: can be: "Z" - suppress (Z)eros
    //
    // Example: HMS;:;Z ->  1:05:30
    // Example: HMS;:   -> 01:05:30
    // Example: MS;:    ->    65:30
    class function Build(ATimeInSeconds: Single; const AFormatString: string): string; overload;

    class function BuildMS(ATimeInMilliSeconds: Int64;
      AParts: TACLFormatTimeParts = [ftpSeconds..ftpHours];
      ASuppressZeroValues: Boolean = True): string; inline;

    // Supports:
    // h:mm:ss
    // h:mm:ss.msec
    // m:ss
    // m:ss.msec
    class function Parse(const S: string;
      out ATimeInSeconds: Single): Boolean; overload; inline;
    class function Parse(var Scan: PChar; ScanEnd: PChar;
      out ATimeInSeconds: Single): Boolean; overload;
  end;

  { TACLSearchString }

  TACLSearchString = class
  strict private const
    JoinCharsToRemove = '-.'#39;
  strict private
    FLock: TACLCriticalSection;
    FEmpty: Boolean;
    FIgnoreCase: Boolean;
    FIgnoreDiacritic: Boolean;
    FIgnoreJoinChars: Boolean;
    FMask: TStringDynArray;
    FMaskResult: array of Boolean;
    FSeparator: Char;
    FValue: string;

    function GetValueIsNumeric: Boolean;
    function PrepareString(const AValue: string): string;
    procedure SetValue(AValue: string);
  public
    constructor Create; overload;
    constructor Create(const AMask: string; AIgnoreCase: Boolean = True); overload;
    destructor Destroy; override;
    function Compare(const S: string): Boolean;

    procedure BeginComparing;
    procedure AddToCompare(S: string);
    function EndComparing: Boolean;

    property Empty: Boolean read FEmpty;
    property IgnoreCase: Boolean read FIgnoreCase write FIgnoreCase;
    property IgnoreDiacritic: Boolean read FIgnoreDiacritic write FIgnoreDiacritic;
    property IgnoreJoinChars: Boolean read FIgnoreJoinChars write FIgnoreJoinChars;
    property Separator: Char read FSeparator write FSeparator;
    property Value: string read FValue write SetValue;
    property ValueIsNumeric: Boolean read GetValueIsNumeric;
  end;

  { TACLLCSCalculator }

  // https://en.wikipedia.org/wiki/Longest_common_subsequence_problem
  TACLLCSCalculator = class
  public const
    DefaultEqualsNearbyChars = 2;
  public type
    TDiffState = (tsEquals, tsInserted, tsDeleted);
    TDiffCompareProc = reference to function (ASourceIndex, ATargetIndex: Integer): Boolean;
    TDiffResultProc = reference to procedure (AIndex: Integer; AState: TDiffState);
    TStringDiff = TPair<Char, TDiffState>;
  public
    // Compliance
    class function Compliance(const ASource, ATarget: string): Single; overload;
    class function Compliance(const ASource, ATarget: TStrings): Single; overload;
    // Difference
    class function Difference(const ASource, ATarget: string): TList<TStringDiff>; overload;
    class procedure Difference(const ASourceLength, ATargetLength: Integer;
      const ACompareProc: TDiffCompareProc; const AResultProc: TDiffResultProc;
      const AEqualsNearbyTokens: Integer = 1); overload;
  end;

  { TACLStringBuilder }

  TACLStringBuilder = class
  strict private const
    CacheSize = 4;
    DefaultCapacity = $10;
    HugeCapacityThreshold = 1048576;
  strict private
    class var Cache: array[0..Pred(CacheSize)] of TACLStringBuilder;
  strict private
    FCapacity: Integer;
    FData: TArray<Char>;
    FDataLength: Integer;

    procedure GrowCapacity(ACountNeeded: Integer);
    procedure SetCapacity(AValue: Integer);
    procedure SetDataLength(AValue: Integer);
  public
    constructor Create(ACapacity: Integer = DefaultCapacity);
  {$REGION ' Pool '}
    class destructor Finalize;
    class function Get(ACapacity: Integer = DefaultCapacity): TACLStringBuilder;
    procedure Release; // Push the builder back to pool
  {$ENDREGION}

    function Append(const AValue: Boolean): TACLStringBuilder; overload; inline;
    function Append(const AValue: Byte): TACLStringBuilder; overload; inline;
    function Append(const AValue: Cardinal): TACLStringBuilder; overload; inline;
    function Append(const AValue: Currency): TACLStringBuilder; overload; inline;
    function Append(const AValue: Double): TACLStringBuilder; overload; inline;
    function Append(const AValue: Int64): TACLStringBuilder; overload; inline;
    function Append(const AValue: Integer): TACLStringBuilder; overload; inline;
    function Append(const AValue: PChar; ALength: Integer): TACLStringBuilder; overload;
    function Append(const AValue: Shortint): TACLStringBuilder; overload; inline;
    function Append(const AValue: Single): TACLStringBuilder; overload; inline;
    function Append(const AValue: Smallint): TACLStringBuilder; overload; inline;
    function Append(const AValue: TArray<AnsiChar>; AStartIndex, ACount: Integer): TACLStringBuilder; overload; inline;
    function Append(const AValue: TArray<WideChar>; AStartIndex, ACount: Integer): TACLStringBuilder; overload; inline;
    function Append(const AValue: TObject): TACLStringBuilder; overload; inline;
    function Append(const AValue: UInt64): TACLStringBuilder; overload; inline;
    function Append(const AValue: string): TACLStringBuilder; overload; inline;
    function Append(const AValue: string; AStartIndex: Integer; ACount: Integer = -1): TACLStringBuilder; overload;
    function Append(const AValue: AnsiChar): TACLStringBuilder; overload; inline;
    function Append(const AValue: WideChar): TACLStringBuilder; overload; inline;
    function Append(const AValue: Word): TACLStringBuilder; overload; inline;
    function AppendFormat(const AFormat: string; const AArgs: array of const): TACLStringBuilder; overload;
    function AppendLine(const AValue: string): TACLStringBuilder; overload; inline;
    function AppendLine: TACLStringBuilder; overload; inline;
    function Insert(AIndex: Integer; const AValue: string): TACLStringBuilder;
    function ToString(AStartIndex, ACount: Integer): string; reintroduce; overload;
    function ToString: string; overload; override;
    function ToTrimmedString: string;

    property Capacity: Integer read FCapacity write SetCapacity;
    property Chars: TArray<Char> read FData; // ReadOnly !!!
    property Length: Integer read FDataLength write SetDataLength;
  end;

  { TACLAppVersion }

  TACLAppVersion = record
  public const
    DateTimeNow = -1;
  public
    BuildDate: TDateTime;
    BuildNumber: Integer;
    BuildSuffix: string;
    MajorVersion: Word;
    MinorVersion1: Byte;
    MinorVersion2: Byte;

    class function Create(AVersion: Integer; ABuildNumber: Integer = 0;
      const ABuildSuffix: string = ''; ABuildDate: TDateTime = 0): TACLAppVersion; static;
    class function FormatBuildDate(const ADate: TDateTime): string; static;
    function ID: Integer;
    function ToDisplayString: string;
    function ToScriptString: string;
    function ToString: string;
  end;

  { TACLBinToTextEncoding }

  TACLBinToTextEncodingClass = class of TACLBinToTextEncoding;
  TACLBinToTextEncoding = class abstract
  public type
  {$REGION ' Encoder '}
    TEncoder = class
    protected
      FOutput: TBytes;
      FOutputUsage: Integer;
      function Finalize: Boolean; virtual;
    public
      constructor Create(ACapacity: Integer);
      procedure EnsureCapacity(ACount: Integer); inline;
      function Put(ABytes: PByte; ACount: Integer): TEncoder; virtual; abstract;
      function SetPreamble(const ABytes: TBytes): TEncoder;
      // Encoder will be automatically freed on call toString!
      function ToAnsiString: AnsiString;
      function ToString: string; override;
    end;
  {$ENDREGION}
  public
    // Decoding
    class function Decode(const ACode: AnsiString): TBytesStream; overload; inline;
    class function Decode(const ACode: UnicodeString): TBytesStream; overload; inline;
    class function Decode(ACode: PChar; ACount: Integer): TBytesStream; overload; virtual; abstract;
    class function DecodeString(const ACode: string): string;
    // Encoding
    class function Encode(ABytes: PByte; ACount: Integer): string; overload;
    class function Encode(ACapacity: NativeUInt = 0): TEncoder; overload; virtual; abstract;
    class function Encode(AStream: TStream; const APreamble: string = ''): string; overload;
    class function EncodeString(const AValue: AnsiString): string; overload; inline;
    class function EncodeString(const AValue: UnicodeString): string; overload; inline;
  end;

  { TACLHexcode }

  TACLHexcode = class(TACLBinToTextEncoding)
  public type
    TEncoder = TACLBinToTextEncoding.TEncoder;
  strict private
  {$REGION ' Internal Types '}
    const Map: array[0..15] of Char = (
      '0', '1', '2', '3', '4', '5', '6', '7', '8', '9',
      'a', 'b', 'c', 'd', 'e', 'f'
    );
    class var FByteToHexMap: array[Byte] of string;
    type
      TEncoderImpl = class(TEncoder)
      public
        function Put(ABytes: PByte; ACount: Integer): TEncoder; override;
      end;
  {$ENDREGION}
  public
    class constructor Create;

    class function Decode(const AChar1, AChar2: Char): Byte; overload;
    class function Decode(const AChar1, AChar2: Char; out AValue: Byte): Boolean; overload; inline;
    class function Decode(const AChar1: Char; out AValue: Byte): Boolean; overload; inline;
    class function Decode(ACode: PChar; ACount: Integer): TBytesStream; overload; override;

    class function Encode(AByte: Byte): string; overload; static; inline;
    class function Encode(ACapacity: NativeUInt = 0): TEncoder; overload; override;
    class function Encode(AChar: AnsiChar): string; overload; static; inline;
    class function Encode(AChar: WideChar): string; overload; static; inline;
    class function Encode(AChar: WideChar; ABuffer: PWideChar): PWideChar; overload; static;
  end;

  { TACLMimecode }

  TACLMimecode = class(TACLBinToTextEncoding)
  public type
    TEncoder = TACLBinToTextEncoding.TEncoder;
  strict private type
  {$REGION ' Internal Types '}
    TEncoderImpl = class(TEncoder)
    strict private
      Buffer: array[0..2] of Byte;
      BufferUsage: Integer;
    protected
      function Finalize: Boolean; override;
    public
      function Put(ABytes: PByte; ACount: Integer): TEncoder; override;
    end;
  {$ENDREGION}
  strict private const
  {$REGION ' Internal Constants '}
    PadByte = #$3D;
    DecodeTable: array[Byte] of Byte =
    (
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 062, 255, 255, 255, 063,
      052, 053, 054, 055, 056, 057, 058, 059, 060, 061, 255, 255, 255, 000, 255, 255,
      255, 000, 001, 002, 003, 004, 005, 006, 007, 008, 009, 010, 011, 012, 013, 014,
      015, 016, 017, 018, 019, 020, 021, 022, 023, 024, 025, 255, 255, 255, 255, 255,
      255, 026, 027, 028, 029, 030, 031, 032, 033, 034, 035, 036, 037, 038, 039, 040,
      041, 042, 043, 044, 045, 046, 047, 048, 049, 050, 051, 255, 255, 255, 255, 255,
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255,
      255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255, 255
    );
    EncodeTable: array[0..63] of Byte =
    (
      065, 066, 067, 068, 069, 070, 071, 072, 073, 074, 075, 076, 077, 078, 079, 080,
      081, 082, 083, 084, 085, 086, 087, 088, 089, 090, 097, 098, 099, 100, 101, 102,
      103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118,
      119, 120, 121, 122, 048, 049, 050, 051, 052, 053, 054, 055, 056, 057, 043, 047
    );
  {$ENDREGION}
  public
    class function Decode(ACode: PChar; ACount: Integer): TBytesStream; overload; override;
    class function Encode(ACapacity: NativeUInt = 0): TEncoder; overload; override;
  end;

  { TACLPunycode }

  TACLPunycodeStatus = (apcOK, apcErrorBadInput, apcErrorInsufficientBuffer, apcErrorOverflow);

  TACLPunycode = class
  strict private const
    PUNY_BASE = 36;
    PUNY_DAMP = 700;
    PUNY_DELIMITER = $2D;
    PUNY_INITIAL_BIAS = 72;
    PUNY_INITIAL_N = $80;
    PUNY_SKEW = 38;
    PUNY_TMAX = 26;
    PUNY_TMIN = 1;
  private
    class function AdaptBias(ADelta, ANumPoints: Cardinal; AIsFirstTime: Boolean): Cardinal; inline;
    class function DecodeDigit(ACodePoint: Cardinal): Cardinal; inline;
    class function EncodeDigit(ADigit: Cardinal): Byte; inline;
  public
    class function Decode(const S: AnsiString): UnicodeString; overload;
    class function Decode(Input: PByte; InputLength: Cardinal;
      var OutputLength: Cardinal; Output: PWordArray = nil): TACLPunycodeStatus; overload;
    class function DecodeDomain(const S: AnsiString): UnicodeString; overload;

    class function Encode(const S: UnicodeString): AnsiString; overload;
    class function Encode(const S: UnicodeString; out A: AnsiString): Boolean; overload;
    class function Encode(Input: PWordArray; InputLength: Cardinal;
      var OutputLength: Cardinal; Output: PByte = nil): TACLPunycodeStatus; overload;
    class function EncodeDomain(const S: UnicodeString): AnsiString; overload;
  end;

  { TACLTranslit }

  TACLTranslit = class
  strict private const
    ColChar = 33;
    RArrayL = UnicodeString('абвгдеёжзийклмнопрстуфхцчшщьыъэюя');
    Translit: array[1..ColChar] of UnicodeString = (
      'a', 'b', 'v', 'g', 'd', 'e', 'yo', 'zh', 'z', 'i', 'i''', 'k', 'l', 'm',
      'n', 'o', 'p', 'r', 's', 't', 'u', 'f', 'h', 'ts', 'ch', 'sh', 'sch', #39,
      'y', #39, 'e', 'yu', 'ya'
    );
  public
  {$IFNDEF UNICODE}
    class function Decode(const S: string): string; overload;
    class function Encode(const S: string): string; overload;
  {$ENDIF}
    class function Decode(const S: UnicodeString): UnicodeString; overload;
    class function Encode(const S: UnicodeString): UnicodeString; overload;
  end;

  { TACLEncodings }

  TACLEncodings = class
  public type
    TCallback = reference to procedure (CodePage: Integer; Name: string);
  strict private
    class var FCodePages: TObject;
    class var FMap: TObject;
    class var FMapLock: TACLCriticalSection;
  {$IFDEF MSWINDOWS}
    class function CodePageEnumProc(lpCodePageString: PWideChar): Cardinal; stdcall; static;
  {$ENDIF}
  public
    class constructor Create;
    class destructor Destroy;
    class procedure EnumAnsiCodePages(const AProc: TCallback);
    // Encodings
    class function ASCII: TEncoding; // aka win-1250
    class function Get(const CodePage: Integer): TEncoding; overload;
    class function Get(const Name: string): TEncoding; overload;
    // Default app encoding (controlled via DefaultCodePage variable)
    class function Default: TEncoding;
    // System-default encoding, or ASCII if system encoding is multi-byte
    class function SingleByteDefault: TEncoding;
    // System-default encoding. May be a multi-byte.
    class function SystemDefault: TEncoding;
  end;

  TACLFontData = array[0..3] of string;

  {$SCOPEDENUMS ON}
  TACLTestCaseResult = (Neutral, Lower, Upper, Mixed, FirstUpper);
  {$SCOPEDENUMS OFF}

var
  DefaultCodePage: Cardinal = CP_ACP;

  acLangSizeSuffixB: string = 'B';
  acLangSizeSuffixKB: string = 'KB';
  acLangSizeSuffixMB: string = 'MB';
  acLangSizeSuffixGB: string = 'GB';

// Helpers
function StrToIntDef(const S: AnsiString; ADefault: Integer): Integer; overload;

// Allocation and TextConversion
function acAllocStr(const S: string): PChar; overload;
function acAllocStr(const S: string; out ALength: Integer): PChar; overload;
function acMakeString(const P: PAnsiChar; L: Integer): AnsiString; overload; inline;
function acMakeString(const P: PWideChar; L: Integer): UnicodeString; overload; inline;
function acMakeString(const AScanStart, AScanNext: PAnsiChar): AnsiString; overload;
function acMakeString(const AScanStart, AScanNext: PWideChar): UnicodeString; overload;
function acStringLength(const AScanStart, AScanNext: PAnsiChar): Integer; overload; inline;
function acStringLength(const AScanStart, AScanNext: PWideChar): Integer; overload; inline;
function acStringIsRealUnicode(const S: string): Boolean;

function acStringFromAnsiString(const S: AnsiString; CodePage: Integer = -1): string; inline;
// Converts string (Unicode in Delphi or UTF8 in Lazarus) to AnsiString according
// to specified codepage, if codepage is not specified the DefaultCodePage will be used.
function acStringToAnsiString(const S: string; CodePage: Integer = -1): AnsiString; inline;

// Special conversion functions between Delphi and FreePascal
// Delphi: maps to acUStringFromAnsiString with CP_ACP
// FPC: returns S as it is
function acString(const S: AnsiString): string; overload; inline;
// Delphi: returns S as it is
// FPC: asumes that string is UTF8-encoded
function acString(const S: UnicodeString): string; overload; inline;
function acUString(const S: string): UnicodeString; inline;
// Delphi: maps to acStringToAnsiString with CP_ACP
// FPC: return S as it is
function acAString(const S: string): AnsiString;

function acUStringFromBytes(const Bytes: PByte; Count: Integer): UnicodeString; overload;
function acUStringFromBytes(const Bytes: TBytes): UnicodeString; overload;
function acUStringFromAnsiString(const S: AnsiChar): WideChar; overload;
function acUStringFromAnsiString(const S: AnsiString): UnicodeString; overload;
function acUStringFromAnsiString(const S: AnsiString; CodePage: Integer): UnicodeString; overload;
function acUStringFromAnsiString(const S: PAnsiChar; Length, CodePage: Integer): UnicodeString; overload;
function acUStringToAnsiString(const S: UnicodeString; CodePage: Integer = -1): AnsiString; overload;
function acUStringToBytes(W: PWideChar; ACount: Integer): RawByteString;

// UTF8
// Unlike built-in to RTL and Windows OS versions of UTF8 Decoder
// The acDecodeUtf8 returns an empty string if UTF8 sequence is malformed
function acDecodeUtf8(const Source: AnsiString): UnicodeString;
function acEncodeUtf8(const Source: UnicodeString): AnsiString;
function acUnicodeToUtf8(Dest: PAnsiChar; MaxDestChars: Integer; Source: PWideChar; SourceLen: Integer): Integer; inline;
function acUtf8CharLength(Source: PAnsiChar): Integer; // Assume that Source is valid utf 8 sequence
function acUtf8IsWellformed(Source: PAnsiChar; SourceBytes: Integer): Boolean;
function acUtf8ToUnicode(Dest: PWideChar; MaxDestChars: Integer; Source: PAnsiChar; SourceBytes: Integer): Integer;
// Delphi: just maps to acDecodeUtf8 / acEncodeUtf8
// FPC: returns string as it is (we asume that AnsiString is already utf8-encoded);
function acStringFromUtf8(const S: AnsiString): string;
function acStringToUtf8(const S: string): AnsiString;

// Characters
function acCharCopy(const S: string; AIndex, ACount: Integer): string;
function acCharCount(const S, ACharacters: string): Integer; overload;
function acCharCount(const S: string): Integer; overload;
function acCharCount(P: PChar; ALength: Integer; const ACharacters: string): Integer; overload;
function acCharLength(const P: PChar): Integer; overload;
function acCharLength(const S: string; Index: Integer): Integer; overload;
function acCharPrevLength(const S: string; Index: Integer): Integer;
function acCharUCS4(const S: string; AIndex: Integer): UCS4Char; overload;
function acCharUCS4(const AHighSurrogate, ALowSurrogate: WideChar): UCS4Char; overload;
function acCharUCS4FromString(Source: PChar; SourceLen: Integer;
  out CharLen: Integer{>=1}): UCS4Char{0 on error};
function acCharUCS4FromUtf8(Source: PAnsiChar; SourceLen: Integer;
  out CharLen: Integer{>=1}): UCS4Char{0 on error};

// Search
function acContains(const AChar: AnsiChar; const AString: AnsiString): Boolean; inline; overload;
function acContains(const AChar: WideChar; const AString: UnicodeString): Boolean; inline; overload;
function acContains(const ASubStr, AString: string; AIgnoreCase: Boolean = False): Boolean; inline; overload;
function acContains(const AStr: string; const AList: TStringDynArray; AIgnoreCase: Boolean = False): Boolean; overload;
function acFindStringInMemoryA(const S: AnsiString;
  AMem: PByte; AMemSize, AMemOffset: Integer; out AOffset: Integer): Boolean;
function acFindStringInMemoryW(const S: UnicodeString;
  AMem: PByte; AMemSize, AMemOffset: Integer; out AOffset: Integer): Boolean;
function acPos(const ACharToSearch: AnsiChar; const AString: AnsiString): Integer; overload;
function acPos(const ACharToSearch: WideChar; const AString: UnicodeString): Integer; overload;
function acPos(const ASubStr, AString: string;
  AIgnoreCase: Boolean = False; AOffset: Integer = 1): Integer; overload; inline;
function acPos(const ASubStr, AString: string;
  AIgnoreCase, AWholeWords: Boolean; AOffset: Integer = 1): Integer; overload;

// Join
function acJoinStrings(const AValues: array of string; const ADelimiter: string): string;

// Split
function acSplitString(AScan: PAnsiChar; AScanCount: Integer;
  const ADelimiters: AnsiString; ACallback: TAnsiSplitStringCallback;
  const AOptions: TSplitStringOptions = []): Integer; overload;
function acSplitString(AScan: PWideChar; AScanCount: Integer;
  const ADelimiters: UnicodeString; ACallback: TWideSplitStringCallback;
  const AOptions: TSplitStringOptions = []): Integer; overload;
function acSplitString(const S: AnsiString;
  const ADelimiters: AnsiString; ACallback: TAnsiSplitStringCallback;
  const AOptions: TSplitStringOptions = []): Integer; overload;
function acSplitString(const S: UnicodeString;
  const ADelimiters: UnicodeString; ACallback: TWideSplitStringCallback;
  const AOptions: TSplitStringOptions = []): Integer; overload;
function acSplitString(const S, ADelimiters: string;
  out AParts: TStringDynArray; const AOptions: TSplitStringOptions = []): Integer; overload;
function acSplitStringAsIntegerArray(const S: string;
  ADelimiter: Char; AArray: PInteger; AArrayLength: Integer): Integer;

// Case
function acAllWordsWithCaptialLetter(const S: string; IgnoreSourceCase: Boolean = False): string;
function acFirstWordWithCaptialLetter(const S: string): string;
function acLowerCase(const S: AnsiChar): AnsiChar; overload; inline;
function acLowerCase(const S: string): string; overload; inline;
function acLowerCase(const S: WideChar): WideChar; overload; inline;
function acTestCase(const S: string): TACLTestCaseResult;
function acUpperCase(const S: AnsiChar): AnsiChar; overload; inline;
function acUpperCase(const S: string): string; overload; inline;
function acUpperCase(const S: WideChar): WideChar; overload; inline;

// Comparing
function acBeginsWith(const S, ATestPrefix: string; AIgnoreCase: Boolean = True): Boolean;
function acEndsWith(const S, ATestSuffix: string; AIgnoreCase: Boolean = True): Boolean;
function acCompareStringByMask(const AMask, AStr: string): Boolean;
function acCompareStrings(const S1, S2: string; AIgnoreCase: Boolean = True): Integer; overload;
function acCompareStrings(P1, P2: PChar; L1, L2: Integer; AIgnoreCase: Boolean = True): Integer; overload;
function acLogicalCompare(const S1, S2: string; AIgnoreCase: Boolean = True): Integer; overload;
function acLogicalCompare(P1, P2: PChar; P1Len, P2Len: Integer; AIgnoreCase: Boolean = True): Integer; overload;
function acSameText(const S1, S2: string): Boolean;

// Encoding
function acDetectEncoding(ABuffer: PByte; ABufferSize: Integer;
  ADefaultEncoding: TEncoding = nil): TEncoding; overload; deprecated;
function acDetectEncoding(ABuffer: TBytes;
  out AEncoding: TEncoding; ADefaultEncoding: TEncoding = nil): Integer; overload;
function acDetectEncoding(AStream: TStream;
  ADefaultEncoding: TEncoding = nil): TEncoding; overload;
function acIsNativeStringEncoding(AEncoding: TEncoding): Boolean;

// Load/Save String
function acLoadString(AStream: TStream;
  ADefaultEncoding: TEncoding; out AEncoding: TEncoding): string; overload;
function acLoadString(AStream: TStream;
  AEncoding: TEncoding = nil): string; overload;
function acLoadString(const AFileName: string;
  AEncoding: TEncoding = nil): string; overload;
procedure acSaveString(const AStream: TStream; const AString: UnicodeString;
  AEncoding: TEncoding = nil; AWriteBOM: Boolean = True); overload;
procedure acSaveString(const AFileName: string; const AString: UnicodeString;
  AEncoding: TEncoding = nil; AWriteBOM: Boolean = True); overload;
{$IF DEFINED(FPC) AND NOT DEFINED(UNICODE)}
procedure acSaveString(const AStream: TStream; const AString: string;
  AEncoding: TEncoding = nil; AWriteBOM: Boolean = True); overload;
procedure acSaveString(const AFileName: string; const AString: string;
  AEncoding: TEncoding = nil; AWriteBOM: Boolean = True); overload;
{$IFEND}

// Replacing
function acRemoveChar(const S: string; ACharToRemove: Char): string;
function acRemoveDiacritic(const S: string): string;
function acRemoveSurrogates(const S: UnicodeString; AReplaceBy: WideChar = #0): UnicodeString;
function acReplaceChar(const S: string; ACharToReplace, AReplaceBy: Char): string;
function acReplaceChars(const S, ACharsToReplace: string; AReplaceBy: Char = '_'): string;
function acStringReplace(const S, OldPattern, NewPattern: string;
  AIgnoreCase: Boolean = False; AWholeWords: Boolean = False): string;

// Integer <-> PChar (supports for the FullWidth Numbers too)
function acIsDigit(AChar: Char): Boolean; inline;
function acPCharToIntDef(AChars: PChar; ACount: Integer; ADefaultValue: Int64 = 0): Int64; inline;
function acTryPCharToInt(AChars: PChar; ACount: Integer; out AValue: Int64): Boolean;

// Linebreaks
function acDecodeLineBreaks(const S: string): string;
function acEncodeLineBreaks(const S: string): string;
function acRemoveLineBreaks(const S: string): string;
function acReplaceLineBreaks(const S, ReplaceBy: string): string;

// Conversion
function acFontStyleDecode(const Style: TFontStyles): Byte;
function acFontStyleEncode(Style: Integer): TFontStyles;
{$IFNDEF ACL_BASE_NOVCL}
function acFontToString(AFont: TFont): string; overload;
function acFontToString(const AName: string; AColor: TColor;
  AHeight: Integer; AStyle: TFontStyles): string; overload;
procedure acStringToFont(const S: string; const Font: TFont);
{$ENDIF}
procedure acStringToFontData(const S: string; out AFontData: TACLFontData);
function acPointToString(const P: TPoint): string;
function acRectToString(const R: TRect): string;
function acSizeToString(const S: TSize): string;
function acStringToPoint(const S: string): TPoint;
function acStringToRect(const S: string): TRect;
function acStringToSize(const S: string): TSize;

// Formatting
function acFormatFloat(const AFormat: string;
  const AValue: Double): string; overload;
function acFormatFloat(const AFormat: string;
  const AValue: Double; AShowPlusSign: Boolean): string; overload;
function acFormatSize(const AValue: Int64; AAllowGigaBytes: Boolean = True): string;
function acFormatTrackNo(ATrack: Integer): string;

// Utils
function IfThenW(ACondition: Boolean; const ATrue: string; const AFalse: string = ''): string; overload; inline;
function IfThenW(const A, B: AnsiString): AnsiString; overload; inline;
function IfThenW(const A, B: UnicodeString): UnicodeString; overload; inline;
function acDupeString(const AText: string; ACount: Integer): string;
function acTrim(const S: string): string;
procedure acStrLCopy(ADest: PAnsiChar; const ASource: AnsiString; AMax: Integer); overload;
procedure acStrLCopy(ADest: PWideChar; const ASource: UnicodeString; AMax: Integer); overload;
function acStrLen(S: PAnsiChar; AMaxScanCount: Integer): Integer; overload; inline;
function acStrLen(S: PWideChar; AMaxScanCount: Integer): Integer; overload; inline;
function acStrScan(Str: PAnsiChar; ACount: Integer; C: AnsiChar): PAnsiChar; overload; inline;
function acStrScan(Str: PAnsiChar; C: AnsiChar): PAnsiChar; overload; inline;
function acStrScan(Str: PWideChar; ACount: Integer; C: WideChar): PWideChar; overload; inline;
function acStrScan(Str: PWideChar; C: WideChar): PWideChar; overload; inline;

// UrlEncoding
function acURLDecode(const S: string): string;
function acURLEncode(const S: string): string;
function acURLEscape(const S: string): string;
implementation

uses
{$IFDEF UNICODE}
  System.AnsiStrings,
{$ENDIF}
  {System.}RTLConsts,
  // ACL
  ACL.Classes.Collections,
  ACL.Classes.StringList,
  ACL.FastCode,
  ACL.Parsers,
  ACL.Utils.FileSystem,
  ACL.Utils.Stream;

const
  MaxPreambleLength = 3;

// -----------------------------------------------------------------------------
// Helpers
// -----------------------------------------------------------------------------

function StrToIntDef(const S: AnsiString; ADefault: Integer): Integer;
begin
  Result := {System.}SysUtils.StrToIntDef(string(S), ADefault);
end;

// -----------------------------------------------------------------------------
// Conversion
// -----------------------------------------------------------------------------

function acStringToPoint(const S: string): TPoint;
begin
  Result := NullPoint;
  acSplitStringAsIntegerArray(S, ',', @Result.X, 2);
end;

function acStringToSize(const S: string): TSize;
begin
  Result := NullSize;
  acSplitStringAsIntegerArray(S, ',', @Result.cx, 2);
end;

function acStringToRect(const S: string): TRect;
begin
  Result := NullRect;
  acSplitStringAsIntegerArray(S, ',', @Result.Left, 4);
end;

function acPointToString(const P: TPoint): string;
begin
  Result := Format('%d,%d', [P.X, P.Y]);
end;

function acSizeToString(const S: TSize): string;
begin
  Result := Format('%d,%d', [S.cx, S.cy]);
end;

function acRectToString(const R: TRect): string;
begin
  Result := Format('%d,%d,%d,%d', [R.Left, R.Top, R.Right, R.Bottom]);
end;

function acFontStyleEncode(Style: Integer): TFontStyles;
begin
  Result := [];
  if 1 and Style = 1 then
    Result := Result + [TFontStyle.fsItalic];
  if 2 and Style = 2 then
    Result := Result + [TFontStyle.fsBold];
  if 4 and Style = 4 then
    Result := Result + [TFontStyle.fsUnderline];
  if 8 and Style = 8 then
    Result := Result + [TFontStyle.fsStrikeOut];
end;

function acFontStyleDecode(const Style: TFontStyles): Byte;
begin
  Result := 0;
  if TFontStyle.fsItalic in Style then
    Result := 1;
  if TFontStyle.fsBold in Style then
    Result := Result or 2;
  if TFontStyle.fsUnderline in Style then
    Result := Result or 4;
  if TFontStyle.fsStrikeOut in Style then
    Result := Result or 8;
end;

function acFontToString(const AName: string;
  AColor: TColor; AHeight: Integer; AStyle: TFontStyles): string; overload;
begin
  Result := Format('%s,%d,%d,%d', [AName, AColor, AHeight, acFontStyleDecode(AStyle)]);
end;

{$IFNDEF ACL_BASE_NOVCL}
function acFontToString(AFont: TFont): string; overload;
begin
  Result := acFontToString(AFont.Name, AFont.Color, AFont.Height, AFont.Style);
end;

procedure acStringToFont(const S: string; const Font: TFont);
var
  AFontData: TACLFontData;
begin
  acStringToFontData(S, AFontData);
  Font.Name := AFontData[0];
  Font.Color := StrToIntDef(AFontData[1], 0);
  Font.Height := StrToIntDef(AFontData[2], 0);
  Font.Style := acFontStyleEncode(StrToIntDef(AFontData[3], 0));
end;
{$ENDIF}

procedure acStringToFontData(const S: string; out AFontData: TACLFontData);
var
  ALen: Integer;
  APos: Integer;
  AStart, AScan: PChar;
begin
  AScan := PChar(S);
  ALen := Length(S);
  AStart := AScan;
  APos := 0;
  while (ALen >= 0) and (APos <= High(AFontData)) do
  begin
    if (AScan^ = ',') or (ALen = 0) then
    begin
      AFontData[APos] := acMakeString(AStart, AScan);
      AStart := AScan;
      Inc(AStart);
      Inc(APos);
    end;
    Dec(ALen);
    Inc(AScan);
  end;
end;

// ---------------------------------------------------------------------------------------------------------------------
// Formatting
// ---------------------------------------------------------------------------------------------------------------------

function acFormatFloat(const AFormat: string; const AValue: Double): string;
begin
  Result := FormatFloat(AFormat, AValue, InvariantFormatSettings);
end;

function acFormatFloat(const AFormat: string; const AValue: Double; AShowPlusSign: Boolean): string;
const
  SignsMap: array[Boolean] of string = ('', '+');
begin
  Result := SignsMap[(AValue >= 0) and AShowPlusSign] + acFormatFloat(AFormat, AValue);
end;

function acFormatSize(const AValue: Int64; AAllowGigaBytes: Boolean = True): string;
begin
  if AValue < 0 then
    Exit('-' + acFormatSize(-AValue, AAllowGigaBytes));

  if AValue < SIZE_ONE_KILOBYTE then
    Result := IntToStr(AValue) + ' ' + acLangSizeSuffixB
  else if AValue < SIZE_ONE_MEGABYTE then
    Result := FormatFloat('0.00', AValue / SIZE_ONE_KILOBYTE) + ' ' + acLangSizeSuffixKB
  else if not AAllowGigaBytes or (AValue < SIZE_ONE_GIGABYTE)then
    Result := FormatFloat('0.00', AValue / SIZE_ONE_MEGABYTE) + ' ' + acLangSizeSuffixMB
  else
    Result := FormatFloat('0.00', AValue / SIZE_ONE_GIGABYTE) + ' ' + acLangSizeSuffixGB;
end;

function acFormatTrackNo(ATrack: Integer): string;
begin
  if (ATrack >= 0) and (ATrack < 10) then
    Result := '0' + IntToStr(ATrack)
  else
    Result := IntToStr(ATrack);
end;

// -----------------------------------------------------------------------------
// Text Conversions
// -----------------------------------------------------------------------------

function acGetActualCodePage(ACodePage: Integer): Integer;
begin
  if ACodePage < 0 then
    ACodePage := DefaultCodePage;
{$IFDEF MSWINDOWS}
  if ACodePage = CP_ACP then
  begin
    ACodePage := GetACP;
    // В случае CP_ACP, программа ожидает single-byte кодировку на основе локали системы,
    // одноко Windows 11 может вернуть UTF8, если включена соответствующая опция.
    // В этом случае у нас ломается чтение тегов, т.к. штатный MultiByteToWideChar
    // в случае невалидной последовательности UTF8 выдаёт ерунду.
    if (ACodePage = CP_UTF7) or (ACodePage = CP_UTF8) then // since Win11
      ACodePage := 1250;
  end;
{$ENDIF}
  Result := ACodePage;
end;

function acAString(const S: string): AnsiString;
begin
{$IF DEFINED(UNICODE)}
  Result := acUStringToAnsiString(S, CP_ACP);
{$ELSE}
  Result := S;
{$ENDIF}
end;

function acString(const S: AnsiString): string;
begin
{$IF DEFINED(UNICODE)}
  Result := acUStringFromAnsiString(S, CP_ACP);
{$ELSE}
  Result := S;
{$ENDIF}
end;

function acString(const S: UnicodeString): string; inline;
begin
{$IF DEFINED(UNICODE)}
  Result := S;
{$ELSEIF DEFINED(FPC)}
  Result := acEncodeUtf8(S);
{$ELSE}
  Result := acStringToAnsiString(S, CP_ACP);
{$ENDIF}
end;

function acStringIsRealUnicode(const S: string): Boolean;
var
  I: Integer;
  L: Integer;
  P: PChar;
begin
  L := Length(S);
  P := PChar(S);
  for I := 1 to L do
  begin
    if Ord(P^) >= $7F then
      Exit(True); // Unicode (inc.UTF8) or Extended ASCII
    Inc(P);
  end;
  Result := False;
end;

function acStringFromAnsiString(const S: AnsiString; CodePage: Integer = -1): string;
begin
  Result := acString(acUStringFromAnsiString(S, CodePage));
end;

function acStringToAnsiString(const S: string; CodePage: Integer = -1): AnsiString;
begin
  Result := acUStringToAnsiString(acUString(S), CodePage);
end;

function acUString(const S: string): UnicodeString; inline;
begin
{$IF DEFINED(UNICODE)}
  Result := S;
{$ELSEIF DEFINED(FPC)}
  Result := acDecodeUtf8(S);
{$ELSE}
  Result := acUStringFromAnsiString(S, CP_ACP);
{$ENDIF}
end;

function acUStringToAnsiString(const S: UnicodeString; CodePage: Integer): AnsiString; overload;
{$IFDEF FPC}
var
  LData: TBytes;
begin
  LData := TACLEncodings.Get(CodePage).GetBytes(S);
  Result := acMakeString(PAnsiChar(@LData[0]), Length(LData));
{$ELSE}
var
  LLen: Integer;
  LTmp: PWideChar;
begin
  CodePage := acGetActualCodePage(CodePage);
  LTmp := PWideChar(S);
  LLen := LocaleCharsFromUnicode(CodePage, 0, LTmp, Length(S), nil, 0, nil, nil);
  SetLength(Result, LLen);
  LocaleCharsFromUnicode(CodePage, 0, LTmp, Length(S), PAnsiChar(Result), LLen, nil, nil);
{$ENDIF}
end;

function acUStringToBytes(W: PWideChar; ACount: Integer): RawByteString;
var
  B: PByte;
begin
  SetLength(Result{%H-}, ACount);
  if ACount > 0 then
  begin
    B := @Result[1];
    while ACount > 0 do
    begin
      B^ := Byte(W^);
      Dec(ACount);
      Inc(W);
      Inc(B);
    end;
  end;
end;

function acUStringFromAnsiString(const S: AnsiString): UnicodeString;
begin
  Result := acUStringFromAnsiString(S, DefaultCodePage);
end;

function acUStringFromAnsiString(const S: AnsiChar): WideChar;
begin
{$IFDEF FPC}
  Result := PWideChar(acUStringFromAnsiString(PAnsiChar(@S), 1, DefaultCodePage))^;
{$ELSE}
  UnicodeFromLocaleChars(acGetActualCodePage(DefaultCodePage), 0, @S, 1, @Result, 1);
{$ENDIF}
end;

function acUStringFromAnsiString(const S: PAnsiChar; Length, CodePage: Integer): UnicodeString;
{$IFDEF FPC}
var
  LTxt: TBytes;
  LUni: TUnicodeCharArray;
begin
{$MESSAGE WARN 'OPTIMIZE'}
  SetLength(LTxt{%H-}, Length);
  Move(S^, LTxt[0], Length);
  LUni := TACLEncodings.Get(CodePage).GetChars(LTxt);
  Result := acMakeString(PWideChar(@LUni[0]), System.Length(LUni));
{$ELSE}
var
  LLen: Integer;
begin
  CodePage := acGetActualCodePage(CodePage);
  LLen := UnicodeFromLocaleChars(CodePage, 0, S, Length, nil, 0);
  SetLength(Result, LLen);
  UnicodeFromLocaleChars(CodePage, 0, S, Length, PWideChar(Result), LLen);
{$ENDIF}
end;

function acUStringFromAnsiString(const S: AnsiString; CodePage: Integer): UnicodeString;
begin
  Result := acUStringFromAnsiString(PAnsiChar(S), Length(S), CodePage);
end;

function acUStringFromBytes(const Bytes: TBytes): UnicodeString;
var
  LCount: Integer;
begin
  LCount := Length(Bytes);
  if LCount > 0 then
    Result := acUStringFromBytes(@Bytes[0], LCount)
  else
    Result := acEmptyStrU;
end;

function acUStringFromBytes(const Bytes: PByte; Count: Integer): UnicodeString;
var
  B: PByte;
  W: PWord;
begin
  if Count <= 0 then
    Exit(acEmptyStrU);

  SetLength(Result{%H-}, Count);
  B := Bytes;
  W := @Result[1];
  while Count > 0 do
  begin
    W^ := B^;
    Dec(Count);
    Inc(W);
    Inc(B);
  end;
end;

//==============================================================================
// Search
//==============================================================================

function acContains(const AChar: AnsiChar; const AString: AnsiString): Boolean;
begin
  Result := acStrScan(Pointer(AString), Length(AString), AChar) <> nil;
end;

function acContains(const AChar: WideChar; const AString: UnicodeString): Boolean;
begin
  Result := acStrScan(Pointer(AString), Length(AString), AChar) <> nil;
end;

function acContains(const ASubStr, AString: string; AIgnoreCase: Boolean = False): Boolean;
begin
  Result := acPos(ASubStr, AString, AIgnoreCase) > 0;
end;

function acContains(const AStr: string; const AList: TStringDynArray; AIgnoreCase: Boolean = False): Boolean;
var
  I: Integer;
begin
  if AIgnoreCase then
  begin
    for I := Low(AList) to High(AList) do
    begin
      if acSameText(AList[I], AStr) then
        Exit(True);
    end
  end
  else
    for I := Low(AList) to High(AList) do
    begin
      if AList[I] = AStr then
        Exit(True);
    end;

  Result := False;
end;

function FindDataInMemory(const AData, AMem: PByte;
  ADataSize, AMemSize, AMemOffset: Integer; out AOffset: Integer): Boolean;
var
  P: PByte;
  C: Integer;
begin
  Result := False;
  if ADataSize = 0 then Exit;
  P := AMem + AMemOffset;
  C := AMemSize - AMemOffset;
  while C >= ADataSize do
  begin
    Result :=
      (PByteArray(P)^[0] = PByteArray(AData)^[0]) and
      (PByteArray(P)^[ADataSize - 1] = PByteArray(AData)^[ADataSize - 1]) and
      (CompareMem(P, AData, ADataSize));

    if Result then
    begin
      AOffset := AMemSize - C;
      Break;
    end;
    Dec(C);
    Inc(P);
  end;
end;

function acFindStringInMemoryA(const S: AnsiString;
  AMem: PByte; AMemSize, AMemOffset: Integer; out AOffset: Integer): Boolean;
begin
  Result := FindDataInMemory(PByte(@S[1]), AMem, Length(S), AMemSize, AMemOffset, AOffset);
end;

function acFindStringInMemoryW(const S: UnicodeString;
  AMem: PByte; AMemSize, AMemOffset: Integer; out AOffset: Integer): Boolean;
begin
  Result := FindDataInMemory(PByte(@S[1]), AMem, Length(S) * SizeOf(WideChar), AMemSize, AMemOffset, AOffset);
end;

function acPos(const ACharToSearch: AnsiChar; const AString: AnsiString): Integer;
var
  P, R: PAnsiChar;
begin
  P := PAnsiChar(AString);
  R := acStrScan(P, Length(AString), ACharToSearch);
  if R <> nil then
    Result := 1 + (R - P)
  else
    Result := 0
end;

function acPos(const ACharToSearch: WideChar; const AString: UnicodeString): Integer;
var
  P, R: PWideChar;
begin
  P := PWideChar(AString);
  R := acStrScan(P, Length(AString), ACharToSearch);
  if R <> nil then
    Result := 1 + (R - P)
  else
    Result := 0
end;

function acPos(const ASubStr, AString: string; AIgnoreCase: Boolean = False; AOffset: Integer = 1): Integer;
begin
  if AIgnoreCase then
    Result := Pos(acUpperCase(ASubStr), acUpperCase(AString), AOffset)
  else
    Result := Pos(ASubStr, AString, AOffset);
end;

function acPos(const ASubStr, AString: string; AIgnoreCase, AWholeWords: Boolean; AOffset: Integer = 1): Integer;
var
  AStrLen: Integer;
  ASubStrLen: Integer;
begin
  if AWholeWords then
  begin
    AStrLen := Length(AString);
    ASubStrLen := Length(ASubStr);
    Result := AOffset;
    repeat
      Result := acPos(ASubStr, AString, AIgnoreCase, Result);
      if Result > 0 then
      begin
        if ((Result = 1) or (acPos(AString[Result - 1], acParserDefaultDelimiterChars) > 0)) and
           ((Result + ASubStrLen > AStrLen) or (acPos(AString[Result + ASubStrLen], acParserDefaultDelimiterChars) > 0))
        then
          Break;
        Inc(Result, ASubStrLen);
      end
      else
        Break;
    until False;
  end
  else
    Result := acPos(ASubStr, AString, AIgnoreCase, AOffset);
end;

//==============================================================================
// Allocation
//==============================================================================

function acAllocStr(const S: string): PChar;
var
  L: Integer;
begin
  Result := acAllocStr(S, L);
end;

function acAllocStr(const S: string; out ALength: Integer): PChar;
begin
  ALength := Length(S);
  Result := AllocMem((ALength + 1) * SizeOf(Char));
  FastMove(S[1], Result^, ALength * SizeOf(Char));
end;

function acMakeString(const P: PAnsiChar; L: Integer): AnsiString; inline;
begin
  if L > 0 then
    SetString(Result, P, L)
  else
    Result := '';
end;

function acMakeString(const P: PWideChar; L: Integer): UnicodeString;
begin
  if L > 0 then
    SetString(Result, P, L)
  else
    Result := '';
end;

function acMakeString(const AScanStart, AScanNext: PAnsiChar): AnsiString; overload;
begin
  SetString(Result, AScanStart, acStringLength(AScanStart, AScanNext));
end;

function acMakeString(const AScanStart, AScanNext: PWideChar): UnicodeString;
begin
  SetString(Result, AScanStart, acStringLength(AScanStart, AScanNext));
end;

function acStringLength(const AScanStart, AScanNext: PAnsiChar): Integer;
begin
  if AScanNext > AScanStart then
    Result := AScanNext - AScanStart
  else
    Result := 0;
end;

function acStringLength(const AScanStart, AScanNext: PWideChar): Integer;
begin
  if AScanNext > AScanStart then
    Result := AScanNext - AScanStart
  else
    Result := 0;
end;

//==============================================================================
// UTF8
//==============================================================================

function acUnicodeToUtf8(Dest: PAnsiChar; MaxDestChars: Integer; Source: PWideChar; SourceLen: Integer): Integer;
begin
  Result := System.UnicodeToUtf8(Dest, MaxDestChars, Source, SourceLen);
end;

function acUtf8CharLength(Source: PAnsiChar): Integer;
begin
  // Assume that Source is valid utf 8 sequence
  case Byte(Source^) of
    000..191: Result := 1;
    192..223: Result := 2;
    224..239: Result := 3;
    240..247: Result := 4;
    // UTF-8 supports length up to 7, but RFC 3629 limits it to 1-4 bytes.
//    248..251: Result := 5;
//    252..253: Result := 6;
//    254     : Result := 7;
  else
    Result := 1;
  end;
end;

function acUtf8IsWellformed(Source: PAnsiChar; SourceBytes: Integer): Boolean;
begin
  Result := acUtf8ToUnicode(nil, MaxInt, Source, SourceBytes) > 0;
end;

function acUtf8ToUnicode(Dest: PWideChar; MaxDestChars: Integer; Source: PAnsiChar; SourceBytes: Integer): Integer;
const
  Masks: array[1..3] of Byte = ($3F, $1F, $F);
var
  LByte: Byte;
  LByteRemaining: Integer;
  LCharAccumulator: Cardinal;
begin
  if Source = nil then
    Exit(0);

  Result := 0;
  if Dest <> nil then
    FastZeroMem(Dest, MaxDestChars * SizeOf(WideChar));

  while (SourceBytes > 0) and (Result < MaxDestChars) do
  begin
    LByte := Cardinal(Source^);
    Dec(SourceBytes);
    Inc(Source);

    // Aggregate the char
    LCharAccumulator := LByte;
    if LByte and $80 <> 0 then // non-single byte
    begin
      if LByte and $F0 = $F0 then
        LByteRemaining := 3 // 4 byte-wide
      else if LByte and $E0 = $E0 then
        LByteRemaining := 2 // 3 byte-wide
      else if LByte and $C0 = $C0 then
        LByteRemaining := 1 // 2 byte-wide
      else
        Exit(-1); // malformed bit-stream

      if LByteRemaining > SourceBytes then
        Exit(-1); // incomplete multibyte char

      LCharAccumulator := LByte and Masks[LByteRemaining];
      while LByteRemaining > 0 do
      begin
        LByte := Byte(Source^);
        if LByte and $C0 <> $80 then
          Exit(-1); // malformed trail byte or out of range char
        LCharAccumulator := (LCharAccumulator shl 6) or (LByte and $3F);
        Dec(LByteRemaining);
        Dec(SourceBytes);
        Inc(Source);
      end;
    end;

    // Post the char
    if LCharAccumulator > MaxWord then // Surrogate
    begin
      if Result + 2 > MaxDestChars then
        Break;
      if Dest <> nil then
      begin
        Dec(LCharAccumulator, acUCS4Base);
        Dest^ := WideChar(acMinHighSurrogate or ((LCharAccumulator shr acHighSurrogateShift) and $3FF));
        Inc(Dest);
        Dest^ := WideChar(acMinLowSurrogate  or ((LCharAccumulator and $3FF)));
        Inc(Dest);
      end;
      Inc(Result, 2);
    end
    else
    begin
      if Dest <> nil then
      begin
        Dest^ := WideChar(LCharAccumulator);
        Inc(Dest);
      end;
      Inc(Result);
    end;
  end;
end;

function acDecodeUtf8(const Source: AnsiString): UnicodeString;
var
  L: Integer;
begin
  L := Length(Source);
  if L > 0 then
  begin
    SetLength(Result{%H-}, L);
    L := acUtf8ToUnicode(PWideChar(Result), L, PAnsiChar(Source), L);
    if L > 0 then
      SetLength(Result, L);
  end;
  if L <= 0 then
    Result := '';
end;

function acEncodeUtf8(const Source: UnicodeString): AnsiString;
var
  L: Integer;
begin
  Result := '';
  L := Length(Source);
  if L > 0 then
  begin
    SetLength(Result, L * 3); // SetLength includes space for null terminator
    L := System.UnicodeToUtf8(PAnsiChar(Result), Length(Result) + 1, PWideChar(Source), L);
    if L > 0 then
      SetLength(Result, L - 1)
  end;
end;

function acStringToUtf8(const S: string): AnsiString;
begin
{$IF DEFINED(UNICODE)}
  Result := acEncodeUtf8(S);
{$ELSE}
  Result := S;
{$ENDIF}
end;

function acStringFromUtf8(const S: AnsiString): string;
begin
{$IF DEFINED(UNICODE)}
  Result := acDecodeUtf8(S);
{$ELSE}
  Result := S;
{$ENDIF}
end;

// -----------------------------------------------------------------------------
// Characters
// -----------------------------------------------------------------------------

function acCharCopy(const S: string; AIndex, ACount: Integer): string;
begin
{$IFDEF UNICODE}
  Result := Copy(S, AIndex, ACount);
{$ELSE}
  Result := UTF8Copy(S, AIndex, ACount);
{$ENDIF}
end;

function acCharCount(const S: string): Integer;
begin
{$IFDEF UNICODE}
  Result := Length(S);
{$ELSE}
  Result := UTF8Length(S);
{$ENDIF}
end;

function acCharCount(const S, ACharacters: string): Integer;
begin
  Result := acCharCount(PChar(S), Length(S), ACharacters);
end;

function acCharCount(P: PChar; ALength: Integer; const ACharacters: string): Integer;
begin
  Result := 0;
  while ALength > 0 do
  begin
    if acContains(P^, ACharacters) then
      Inc(Result);
    Dec(ALength);
    Inc(P);
  end;
end;

function acCharLength(const P: PChar): Integer;
begin
{$IFDEF UNICODE}
  Result := 1 + Ord(P^.IsHighSurrogate);
{$ELSE}
  Result := acUtf8CharLength(P);
{$ENDIF}
end;

function acCharLength(const S: string; Index: Integer): Integer;
begin
  Result := acCharLength(@S[Index]);
end;

function acCharPrevLength(const S: string; Index: Integer): Integer;
{$IFDEF UNICODE}
begin
  if Index > 1 then
    Result := 1 + Ord(S[Index - 1].IsLowSurrogate)
  else
    Result := 0
{$ELSE}
var
  LLen: Integer;
  LPos: Integer;
begin
  if Index <= 1 then Exit(0);

  LPos := Index - 1;
  while (LPos > 0) and (LPos + 7 > Index) do
  begin
    LLen := acUtf8CharLength(@S[LPos]);
    if LLen > 1 then
    begin
      if LPos + LLen = Index then
        Exit(LLen);
      Break;
    end;
    Dec(LPos);
  end;
  Result := 1;
{$ENDIF}
end;

function acCharUCS4(const S: string; AIndex: Integer): UCS4Char;
var
  LCharLen: Integer;
begin
  Result := acCharUCS4FromString(@S[AIndex], Length(S) - AIndex + 1, LCharLen);
end;

function acCharUCS4(const AHighSurrogate, ALowSurrogate: WideChar): UCS4Char;
var
  H, L: Integer;
begin
  H := Ord(AHighSurrogate) - acMinHighSurrogate;
  if (H < 0) or (H > $3FF) then Exit(0);
  L := Ord(ALowSurrogate)  - acMinLowSurrogate;
  if (L < 0) or (L > $3FF) then Exit(0);
  Result := acUCS4Base + H shl acHighSurrogateShift + L;
end;

function acCharUCS4FromString(Source: PChar; SourceLen: Integer; out CharLen: Integer{>=1}): UCS4Char;
begin
{$IFDEF UNICODE}
  CharLen := 1; // !
  if (Source = nil) or (SourceLen = 0) then
    Exit(0);
  if Source^.IsHighSurrogate and (SourceLen > 1) then
  begin
    Result := acCharUCS4(Source^, (Source + 1)^);
    if Result <> 0 then
    begin
      CharLen := 2;
      Exit;
    end;
  end;
  Result := UCS4Char(Source^);
{$ELSE}
  Result := acCharUCS4FromUtf8(Source, SourceLen, CharLen);
{$ENDIF}
end;

function acCharUCS4FromUtf8(Source: PAnsiChar; SourceLen: Integer; out CharLen: Integer{>=1}): UCS4Char;
var
  LChars: array[0..1] of WideChar;
begin
  Result := 0;
  CharLen := 1; // !
  if (Source = nil) or (SourceLen = 0) then Exit;
  CharLen := acUtf8CharLength(Source);
  if CharLen > SourceLen then Exit;
  case acUtf8ToUnicode(@LChars[0], 2, Source, CharLen) of
    1: Exit(UCS4Char(LChars[0]));
    2: Exit(acCharUCS4(LChars[0], LChars[1]));
  end;
end;

// -----------------------------------------------------------------------------
// Join / Split String
// -----------------------------------------------------------------------------

function acJoinStrings(const AValues: array of string; const ADelimiter: string): string;
var
  LBuilder: TACLStringBuilder;
  I: Integer;
begin
  if Length(AValues) = 0 then
    Exit('');
  if Length(AValues) = 1 then
    Exit(AValues[0]);

  LBuilder := TACLStringBuilder.Get;
  try
    for I := Low(AValues) to High(AValues) do
    begin
      if AValues[I] <> '' then
      begin
        if LBuilder.Length > 0 then
          LBuilder.Append(ADelimiter);
        LBuilder.Append(AValues[I]);
      end;
    end;
    Result := LBuilder.ToString;
  finally
    LBuilder.Release;
  end;
end;

function acSplitString(AScan: PAnsiChar; AScanCount: Integer;
  const ADelimiters: AnsiString; ACallback: TAnsiSplitStringCallback;
  const AOptions: TSplitStringOptions = []): Integer;
var
  LCursor1: PAnsiChar;
  LCursor2: PAnsiChar;
  LDelimChar: AnsiChar;
  LIsDelimiter: Boolean;
  LIsFastWay: Boolean;
begin
  Result := 0;
  if AScanCount > 0 then
  begin
    LCursor1 := AScan;

    LIsFastWay := Length(ADelimiters) = 1;
    if LIsFastWay then
      LDelimChar := ADelimiters[1]
    else
      LDelimChar := #0;

    while AScanCount >= 0 do
    begin
      if LIsFastWay then
        LIsDelimiter := AScan^ = LDelimChar
      else
        LIsDelimiter := acContains(AScan^, ADelimiters);

      if (AScanCount = 0) or LIsDelimiter then
      begin
        LCursor2 := AScan;
        if ssoTrim in AOptions then
        begin
          while (LCursor1 < LCursor2) and (LCursor1^ <= ' ') do
            Inc(LCursor1);
          while (LCursor2 > LCursor1) and ((LCursor2 - 1)^ <= ' ') do // LCursor2 refs to next char
            Dec(LCursor2);
        end;
        if (LCursor2 > LCursor1) or not (ssoNonEmpty in AOptions) then
        begin
          ACallback(LCursor1, LCursor2);
          Inc(Result);
        end;
        LCursor1 := AScan + 1;
      end;
      Dec(AScanCount);
      Inc(AScan);
    end;
  end;
end;

function acSplitString(AScan: PWideChar; AScanCount: Integer;
  const ADelimiters: UnicodeString; ACallback: TWideSplitStringCallback;
  const AOptions: TSplitStringOptions = []): Integer;
var
  LCursor1: PWideChar;
  LCursor2: PWideChar;
  LDelimChar: WideChar;
  LIsDelimiter: Boolean;
  LIsFastWay: Boolean;
begin
  Result := 0;
  if AScanCount > 0 then
  begin
    LCursor1 := AScan;

    LIsFastWay := Length(ADelimiters) = 1;
    if LIsFastWay then
      LDelimChar := ADelimiters[1]
    else
      LDelimChar := #0;

    while AScanCount >= 0 do
    begin
      if LIsFastWay then
        LIsDelimiter := AScan^ = LDelimChar
      else
        LIsDelimiter := acContains(AScan^, ADelimiters);

      if (AScanCount = 0) or LIsDelimiter then
      begin
        LCursor2 := AScan;
        if ssoTrim in AOptions then
        begin
          while (LCursor1 < LCursor2) and (LCursor1^ <= ' ') do
            Inc(LCursor1);
          while (LCursor2 > LCursor1) and ((LCursor2 - 1)^ <= ' ') do // LCursor2 refs to next char
            Dec(LCursor2);
        end;
        if (LCursor2 > LCursor1) or not (ssoNonEmpty in AOptions) then
        begin
          ACallback(LCursor1, LCursor2);
          Inc(Result);
        end;
        LCursor1 := AScan + 1;
      end;
      Dec(AScanCount);
      Inc(AScan);
    end;
  end;
end;

function acSplitString(const S, ADelimiters: string;
  out AParts: TStringDynArray; const AOptions: TSplitStringOptions = []): Integer;
var
  LArray: PString;
  LArrayLength: Integer;
  LScan: PChar;
  LScanCount: Integer;
begin
  if S = '' then
    Exit(0);

  LScan := PChar(S);
  LScanCount := Length(S);

  Result := acCharCount(LScan, LScanCount, ADelimiters) + 1;
  SetLength(AParts{%H-}, Result);
  if Result > 0 then
  begin
    LArray := @AParts[0];
    LArrayLength := Result;
    acSplitString(LScan, LScanCount, ADelimiters,
      procedure (ACursorStart, ACursorNext: PChar)
      begin
        if LArrayLength > 0 then
        begin
          LArray^ := acMakeString(ACursorStart, ACursorNext);
          Dec(LArrayLength);
          Inc(LArray);
        end;
      end, AOptions);

    if LArrayLength > 0 then
      SetLength(AParts, Length(AParts) - LArrayLength);
    Result := Length(AParts);
  end;
end;

function acSplitString(
  const S, ADelimiters: AnsiString; ACallback: TAnsiSplitStringCallback;
  const AOptions: TSplitStringOptions = []): Integer;
begin
  Result := acSplitString(PAnsiChar(S), Length(S), ADelimiters, ACallback, AOptions);
end;

function acSplitString(
  const S, ADelimiters: UnicodeString; ACallback: TWideSplitStringCallback;
  const AOptions: TSplitStringOptions = []): Integer;
begin
  Result := acSplitString(PWideChar(S), Length(S), ADelimiters, ACallback, AOptions);
end;

function acSplitStringAsIntegerArray(const S: string;
  ADelimiter: Char; AArray: PInteger; AArrayLength: Integer): Integer;
begin
  if (AArray = nil) or (AArrayLength <= 0) then
    Result := 0
  else
    Result := acSplitString(PChar(S), Length(S), ADelimiter,
      procedure (ACursorStart, ACursorNext: PChar)
      begin
        if AArrayLength > 0 then
        begin
          AArray^ := acPCharToIntDef(ACursorStart, acStringLength(ACursorStart, ACursorNext));
          Dec(AArrayLength);
          Inc(AArray);
        end;
      end);
end;

//==============================================================================
// Charcase
//==============================================================================

//  Test('swoosh fever (extended version)', 'Swoosh Fever (Extended Version)');
//  Test('there''s nothing to do', 'There''s Nothing To Do');
//  Test('21th', '21th');
//  Test('dear monsters, be patient', 'Dear Monsters, Be Patient');
function acAllWordsWithCaptialLetter(const S: string; IgnoreSourceCase: Boolean = False): string;
var
  LChar: WideChar;
  LDelims: UnicodeString;
  LEndOfWordFound: Boolean;
  LPos, LLen: Cardinal;
  LStr: UnicodeString;
begin
  if IgnoreSourceCase then
    LStr := acUString(S)
  else
    LStr := acUString(acLowerCase(S));

  LPos := 1;
  LLen := Length(LStr);
  LDelims := acParserDefaultDelimiterChars;
  LEndOfWordFound := True;
  while LPos <= LLen do
  begin
    LChar := LStr[LPos];
    if LEndOfWordFound then
      LStr[LPos] := acUpperCase(LChar);
    LEndOfWordFound := (LChar <> #39) and acContains(LChar, LDelims);
    Inc(LPos);
  end;
  Result := acString(LStr);
end;

function acFirstWordWithCaptialLetter(const S: string): string;
var
  Ch1, Ch2: WideChar;
  Pos, Len: Cardinal;
  Str: UnicodeString;
begin
  Str := acUString(acLowerCase(S));
  Len := Length(Str);
  Pos := 0;
  if Len > 0 then
  repeat
    Inc(Pos);
    Ch1 := Str[Pos];
    Ch2 := acUpperCase(Ch1);
    if Ch1 <> Ch2 then
    begin
      Str[Pos] := Ch2;
      Break;
    end;
  until Pos + 1 > Len;
  Result := acString(Str);
end;

function acTestCase(const S: string): TACLTestCaseResult;
var
  L, U, N: Integer;
  Len: Cardinal;
  Scn: PWideChar;
  Str: UnicodeString;
begin
  if S = '' then
    Exit(TACLTestCaseResult.Neutral);

  Str := acUString(S);
  Scn := PWideChar(Str);
  Len := Length(Str);
  L := 0; N := 0; U := 0;
  while Len > 0 do
  begin
    if Scn^ <> acUpperCase(Scn^) then // lower
      Inc(L)
    else if Scn^ = acLowerCase(Scn^) then // neutral
      Inc(N)
    else
    begin
      Inc(U);
      if (L > 0) or (N > 0) then // upper after lower or neutral
        Exit(TACLTestCaseResult.Mixed);
    end;
    Inc(Scn);
    Dec(Len);
  end;

  if (U > 0) and (L = 0) and (N = 0) then
    Exit(TACLTestCaseResult.Upper);
  if (L > 0) and (U = 0) {and (N = 0)} then
    Exit(TACLTestCaseResult.Lower);
  if (N > 0) and (L = 0) and (U = 0) then
    Exit(TACLTestCaseResult.Neutral);
  if (U = 1) then
    Exit(TACLTestCaseResult.FirstUpper);
  Result := TACLTestCaseResult.Mixed;
end;

function acLowerCase(const S: string): string;
begin
  Result := AnsiLowerCase(S);
end;

function acLowerCase(const S: AnsiChar): AnsiChar;
begin
  Result := AnsiLowerCase(S)[1];
end;

function acLowerCase(const S: WideChar): WideChar;
begin
  Result := S.ToLower
end;

function acUpperCase(const S: string): string;
begin
  Result := AnsiUpperCase(S);
end;

function acUpperCase(const S: AnsiChar): AnsiChar;
begin
  Result := AnsiUpperCase(S)[1];
end;

function acUpperCase(const S: WideChar): WideChar;
begin
  Result := S.ToUpper;
end;

//==============================================================================
// Comparing
//==============================================================================

function acBeginsWith(const S, ATestPrefix: string; AIgnoreCase: Boolean = True): Boolean;
var
  L: Integer;
begin
  L := Length(ATestPrefix);
  Result := (Length(S) >= L) and (acCompareStrings(PChar(S), PChar(ATestPrefix), L, L, AIgnoreCase) = 0);
end;

function acEndsWith(const S, ATestSuffix: string; AIgnoreCase: Boolean = True): Boolean;
var
  LS: Integer;
  LT: Integer;
begin
  LS := Length(S);
  LT := Length(ATestSuffix);
  Result := (LS >= LT) and (acCompareStrings(PChar(S) + LS - LT, PChar(ATestSuffix), LT, LT, AIgnoreCase) = 0);
end;

function acCompareStringByMask(const AMask, AStr: string): Boolean;
var
  LComparer: TACLSearchString;
begin
  LComparer := TACLSearchString.Create;
  try
    LComparer.Separator := '*';
    LComparer.IgnoreCase := True;
    LComparer.Value := AMask;
    Result := LComparer.Compare(AStr);
  finally
    LComparer.Free;
  end;
end;

function acCompareStrings(const S1, S2: string; AIgnoreCase: Boolean = True): Integer;
begin
{$IFDEF MSWINDOWS}
  Result := acCompareStrings(PChar(S1), PChar(S2), Length(S1), Length(S2), AIgnoreCase);
{$ELSE}
  if AIgnoreCase then
    Result := AnsiCompareText(S1, S2)
  else
    Result := AnsiCompareStr(S1, S2);
{$ENDIF}
end;

function acCompareStrings(P1, P2: PChar; L1, L2: Integer; AIgnoreCase: Boolean = True): Integer;
{$IFDEF MSWINDOWS}
const
  CaseMap: array[Boolean] of Integer = (0, NORM_IGNORECASE);
begin
  Result := CompareStringW(LOCALE_USER_DEFAULT, CaseMap[AIgnoreCase], P1, L1, P2, L2) - CSTR_EQUAL;
end;
{$ELSE}
begin
  Result := acCompareStrings(acMakeString(P1, L1), acMakeString(P2, L2), AIgnoreCase);
end;
{$ENDIF}

function acLogicalCompare(const S1, S2: string; AIgnoreCase: Boolean = True): Integer;
begin
  Result := acLogicalCompare(PChar(S1), PChar(S2), Length(S1), Length(S2), AIgnoreCase);
end;

function acLogicalCompare(P1, P2: PChar; P1Len, P2Len: Integer; AIgnoreCase: Boolean = True): Integer;
var
  LIsDigit1: Boolean;
  LIsDigit2: Boolean;
  SL1, SL2: Integer;
begin
  Result := 0;
  while P1Len > 0 do
  begin
    if P2Len = 0 then
      Exit(1);

    LIsDigit1 := acIsDigit(P1^);
    LIsDigit2 := acIsDigit(P2^);
    if LIsDigit1 and LIsDigit2 then
    begin
      SL1 := 0;
      SL2 := 0;
      while (SL1 < P1Len) and acIsDigit((P1 + SL1)^) do
        Inc(SL1);
      while (SL2 < P2Len) and acIsDigit((P2 + SL2)^) do
        Inc(SL2);
      Result := Sign(acPCharToIntDef(P1, SL1, 0) - acPCharToIntDef(P2, SL2, 0));
      if Result <> 0 then Exit;
      Dec(P1Len, SL1);
      Dec(P2Len, SL2);
      Inc(P1, SL1);
      Inc(P2, SL2);
    end
    else
    begin
      SL1 := 0;
      SL2 := 0;
      while (SL1 < P1Len) and not acIsDigit((P1 + SL1)^) do
        Inc(SL1);
      while (SL2 < P2Len) and not acIsDigit((P2 + SL2)^) do
        Inc(SL2);
      SL1 := Max(Min(SL1, SL2), 1);
      SL2 := SL1;
      Result := acCompareStrings(P1, P2, SL1, SL2, AIgnoreCase);
      if Result <> 0 then Exit;
      Dec(P1Len, SL1);
      Dec(P2Len, SL2);
      Inc(P1, SL1);
      Inc(P2, SL2);
    end;
  end;
  if P2Len > 0 then
    Result := -1;
end;

function acSameText(const S1, S2: string): Boolean;
var
  L1, L2: Integer;
begin
  L1 := Length(S1);
  L2 := Length(S2);
  Result := (L1 = L2) and (acCompareStrings(S1, S2) = 0);
end;

function acSameTextEx(const S: string; const AStrs: array of string): Boolean;
var
  I: Integer;
begin
  for I := 0 to Length(AStrs) - 1 do
  begin
    if acSameText(S, AStrs[I]) then
      Exit(True);
  end;
  Result := False;
end;

// ---------------------------------------------------------------------------------------------------------------------
// acDetectEncoding
// ---------------------------------------------------------------------------------------------------------------------

function acDetectEncoding(ABuffer: PByte; ABufferSize: Integer; ADefaultEncoding: TEncoding = nil): TEncoding;
var
  LBytes: TBytes;
begin
  SetLength(LBytes{%H-}, Min(ABufferSize, MaxPreambleLength));
  FastMove(ABuffer^, LBytes, Length(LBytes));
  acDetectEncoding(LBytes, Result, ADefaultEncoding);
end;

function acDetectEncoding(ABuffer: TBytes; out AEncoding: TEncoding; ADefaultEncoding: TEncoding = nil): Integer;
begin
  AEncoding := nil;
  if ADefaultEncoding = nil then
    ADefaultEncoding := TACLEncodings.SystemDefault;
  Result := TEncoding.GetBufferEncoding(ABuffer, AEncoding, ADefaultEncoding);
end;

function acDetectEncoding(AStream: TStream; ADefaultEncoding: TEncoding = nil): TEncoding;
var
  ABytes: TBytes;
  ASavedPosition: Int64;
begin
  ASavedPosition := AStream.Position;
  try
    SetLength(ABytes{%H-}, MaxPreambleLength);
    SetLength(ABytes, Max(0, AStream.Read(ABytes, Length(ABytes))));
    Inc(ASavedPosition, acDetectEncoding(ABytes, Result, ADefaultEncoding))
  finally
    AStream.Position := ASavedPosition;
  end;
end;

function acIsNativeStringEncoding(AEncoding: TEncoding): Boolean;
begin
{$IF DEFINED(UNICODE)}
  Result := AEncoding = TEncoding.Unicode;
{$ELSEIF DEFINED(LINUX)}
  Result := AEncoding = TEncoding.UTF8;
{$ELSE}
  Result := False;
{$ENDIF}
end;

// ---------------------------------------------------------------------------------------------------------------------
// Load/Save String
// ---------------------------------------------------------------------------------------------------------------------

function acLoadString(AStream: TStream; AEncoding: TEncoding = nil): string;
var
  LUnused: TEncoding;
begin
  Result := acLoadString(AStream, AEncoding, LUnused);
end;

function acLoadString(AStream: TStream; ADefaultEncoding: TEncoding; out AEncoding: TEncoding): string;
var
  LBytes: TBytes;
  LSize: Int64;
begin
  AEncoding := acDetectEncoding(AStream, ADefaultEncoding);
  LSize := AStream.Available;
  if LSize <= 0 then
    Exit(acEmptyStr);
  if acIsNativeStringEncoding(AEncoding) then
  begin
    SetLength(Result{%H-}, LSize div SizeOf(Char));
    AStream.ReadBuffer(PChar(Result)^, LSize);
  {$IFNDEF UNICODE}
    if AEncoding.CodePage = CP_UTF8 then
    begin
      if not acUtf8IsWellformed(PAnsiChar(Result), Length(Result)) then
        Result := acStringFromAnsiString(Result);
    end;
  {$ENDIF}
  end
  else
  begin
    SetLength(LBytes{%H-}, LSize);
    AStream.ReadBuffer(LBytes[0], LSize);
    try
      Result := acString(AEncoding.GetString(LBytes));
    except
      AEncoding := TACLEncodings.Default;
      Result := acString(AEncoding.GetString(LBytes));
    end;
  end;
end;

function acLoadString(const AFileName: string; AEncoding: TEncoding = nil): string;
var
  LStream: TStream;
begin
  if TACLBufferedFileStream.TryCreate(AFileName, fmOpenReadOnly, LStream) then
  try
    Result := acLoadString(LStream, AEncoding);
  finally
    LStream.Free;
  end
  else
    Result := acEmptyStr;
end;

procedure acSaveString(const AStream: TStream; const AString: UnicodeString;
  AEncoding: TEncoding = nil; AWriteBOM: Boolean = True);
begin
  if AWriteBOM then
    AStream.WriteBOM(AEncoding);
  AStream.WriteString(AString, AEncoding);
end;

procedure acSaveString(const AFileName: string; const AString: UnicodeString;
  AEncoding: TEncoding = nil; AWriteBOM: Boolean = True);
var
  LStream: TStream;
begin
  LStream := TACLBufferedFileStream.Create(AFileName, fmCreateShared);
  try
    acSaveString(LStream, AString, AEncoding, AWriteBOM);
  finally
    LStream.Free;
  end;
end;

{$IF DEFINED(FPC) AND NOT DEFINED(UNICODE)}
procedure acSaveString(const AStream: TStream; const AString: string;
  AEncoding: TEncoding = nil; AWriteBOM: Boolean = True);
begin
  if AWriteBOM then
    AStream.WriteBOM(AEncoding);
  {$MESSAGE 'TODO - Utf8 optimization'}
  if AEncoding = TEncoding.UTF8 then
    AStream.WriteStringA(AString)
  else
    AStream.WriteString(AString, AEncoding);
end;

procedure acSaveString(const AFileName: string; const AString: string;
  AEncoding: TEncoding = nil; AWriteBOM: Boolean = True);
var
  LStream: TStream;
begin
  LStream := TACLBufferedFileStream.Create(AFileName, fmCreateShared);
  try
    acSaveString(LStream, AString, AEncoding, AWriteBOM);
  finally
    LStream.Free;
  end;
end;
{$IFEND}

// ---------------------------------------------------------------------------------------------------------------------
// Replacing
// ---------------------------------------------------------------------------------------------------------------------

function acStringReplace(const S, OldPattern, NewPattern: string; AIgnoreCase, AWholeWords: Boolean): string;
var
 ALength: Integer;
 AOffset: Integer;
 AOffsetNew: Integer;
 APattern: string;
 ASearchStr: string;
begin
  if AIgnoreCase then
  begin
    APattern := acUpperCase(OldPattern);
    ASearchStr := acUpperCase(S);
  end
  else
  begin
    APattern := OldPattern;
    ASearchStr := S;
  end;

  Result := '';
  AOffset := 1;
  ALength := Length(S);
  while AOffset <= ALength do
  begin
    AOffsetNew := acPos(APattern, ASearchStr, False, AWholeWords, AOffset);
    if AOffsetNew = 0 then
    begin
      if AOffset = 1 then
        Exit(S);
      Result := Result + Copy(S, AOffset, ALength - AOffset + 1);
      Break;
    end;
    Result := Result + Copy(S, AOffset, AOffsetNew - AOffset) + NewPattern;
    AOffset := AOffsetNew + Length(APattern);
  end;
end;

function acRemoveChar(const S: string; ACharToRemove: Char): string;
begin
  if acContains(ACharToRemove, S) then
    Result := acStringReplace(S, ACharToRemove, '')
  else
    Result := S;
end;

function acRemoveDiacritic(const S: string): string;
var
  B: TACLStringBuilder;
  C: WideChar;
  U: UnicodeString;
begin
  B := TACLStringBuilder.Get(Length(S));
  try
    U := acUString(S);
    for C in U do
    begin
      case Word(C) of
        $C0..$C6: B.Append('A');
        $C8..$CB: B.Append('E');
        $CC..$CF: B.Append('I');
        $D2..$D6: B.Append('O');
        $D9..$DC: B.Append('U');
        $E0..$E6: B.Append('a');
        $E8..$EB: B.Append('e');
        $EC..$EF: B.Append('I');
        $F2..$F6: B.Append('o');
        $F9..$FC: B.Append('u');
        $000010D: B.Append('c'); // č
        $0000159: B.Append('r'); // ř
        $000017E: B.Append('z'); // ž
        $0000401: B.Append(#$0415); // Ё
        $0000451: B.Append(#$0435); // ё
      else
        B.Append(C);
      end;
    end;
    Result := B.ToString;
  finally
    B.Release;
  end;
end;

function acRemoveSurrogates(const S: UnicodeString; AReplaceBy: WideChar = #0): UnicodeString;
var
  ABuffer: TACLStringBuilder;
  AHasSurrogates: Boolean;
  AScan: PWideChar;
begin
  AHasSurrogates := False;
  AScan := PWideChar(S);
  while Ord(AScan^) <> 0 do
  begin
    if Ord(AScan^) >= acMinHighSurrogate then
    begin
      AHasSurrogates := True;
      Break;
    end;
    Inc(AScan);
  end;

  if AHasSurrogates then
  begin
    ABuffer := TACLStringBuilder.Get(Length(S));
    try
      AScan := PWideChar(S);
      while Ord(AScan^) <> 0 do
      begin
        if (Ord(AScan^) >= acMinHighSurrogate) and
           (Ord(PWideChar(AScan + 1)^) and acMinLowSurrogate = acMinLowSurrogate) then
        begin
          if Ord(AReplaceBy) <> 0 then
            ABuffer.Append(AReplaceBy);
          Inc(AScan, 2);
        end
        else
        begin
          ABuffer.Append(AScan^);
          Inc(AScan);
        end;
      end;
      Result := acUString(ABuffer.ToString);
    finally
      ABuffer.Release;
    end;
  end
  else
    Result := S;
end;

function acReplaceChar(const S: string; ACharToReplace, AReplaceBy: Char): string;
var
  P: PChar;
begin
  if ACharToReplace = AReplaceBy then
    Exit(S);
  if not acContains(ACharToReplace, S) then
    Exit(S);

  Result := S;
  UniqueString(Result);
  P := PChar(Result);
  while P^ <> #0 do
  begin
    if P^ = ACharToReplace then
      P^ := AReplaceBy;
    Inc(P);
  end;
end;

function acReplaceChars(const S, ACharsToReplace: string; AReplaceBy: Char = '_'): string;
var
  AChar: Char;
begin
  Result := S;
  for AChar in ACharsToReplace do
    Result := acReplaceChar(Result, AChar, AReplaceBy);
end;

// ---------------------------------------------------------------------------------------------------------------------
// Integer <> PChar
// ---------------------------------------------------------------------------------------------------------------------

function acIsDigit(AChar: Char): Boolean;
begin
  Result :=
  {$IFDEF UNICODE}
    (Ord(AChar) >= $FF10) and (Ord(AChar) <= $FF19) or
  {$ENDIF}
    (Ord(AChar) >= Ord('0')) and (Ord(AChar) <= Ord('9'));
end;

function acTryPCharToInt(AChars: PChar; ACount: Integer; out AValue: Int64): Boolean;
var
  ADigit: Integer;
  ANegative: Boolean;
  AWord: Word;
begin
  if ACount = 0 then
    Exit(False);

  ANegative := AChars^ = '-';
  if ANegative then
  begin
    Inc(AChars);
    Dec(ACount);
    if ACount = 0 then
      Exit(False);
  end;

  AValue := 0;
  while ACount > 0 do
  begin
    AWord := Ord(AChars^);
  {$IFDEF UNICODE}
    if AWord >= $FF10 then // fullwidth numbers
      ADigit := AWord - $FF10
    else
  {$ENDIF}
      ADigit := AWord - Ord('0');

    if (ADigit < 0) or (ADigit > 9) then
      Exit(False);
    AValue := AValue * 10 + ADigit;
    Dec(ACount);
    Inc(AChars);
  end;

  if ANegative then
    AValue := -AValue;
  Result := True;
end;

function acPCharToIntDef(AChars: PChar; ACount: Integer; ADefaultValue: Int64): Int64;
begin
  if not acTryPCharToInt(AChars, ACount, Result) then
    Result := ADefaultValue;
end;

function acDecodeLineBreaks(const S: string): string;
begin
  Result := acStringReplace(S, acLineBreakMacro, sLineBreak);
end;

function acEncodeLineBreaks(const S: string): string;
begin
  Result := acReplaceLineBreaks(S, acLineBreakMacro);
end;

function acRemoveLineBreaks(const S: string): string;
begin
  Result := acReplaceLineBreaks(S, '');
end;

function acReplaceLineBreaks(const S, ReplaceBy: string): string;
begin
  Result := acStringReplace(S, acCRLF, ReplaceBy);
  Result := acStringReplace(Result, #13, ReplaceBy);
  Result := acStringReplace(Result, #10, ReplaceBy);
end;

function IfThenW(ACondition: Boolean; const ATrue, AFalse: string): string;
begin
  if ACondition then
    Result := ATrue
  else
    Result := AFalse;
end;

function IfThenW(const A, B: AnsiString): AnsiString;
begin
  if A = '' then
    Result := B
  else
    Result := A;
end;

function IfThenW(const A, B: UnicodeString): UnicodeString;
begin
  if A = '' then
    Result := B
  else
    Result := A;
end;

function acDupeString(const AText: string; ACount: Integer): string;
var
  ABuffer: TACLStringBuilder;
  ACapacity: Integer;
begin
  ACapacity := Length(AText) * ACount;
  if ACapacity <= 0 then
    Exit('');

  ABuffer := TACLStringBuilder.Get(ACapacity);
  try
    while ACount > 0 do
    begin
      ABuffer.Append(AText);
      Dec(ACount);
    end;
    Result := ABuffer.ToString;
  finally
    ABuffer.Release
  end;
end;

function acTrim(const S: string): string;
var
  I, E, L: Integer;
begin
  I := 1;
  L := Length(S);
  E := L;
  while (I <= E) and (S[I] <= ' ') do
    Inc(I);
  while (E >= I) and (S[E] <= ' ') do
    Dec(E);
  if (I > 1) or (E < L) then
    Result := Copy(S, I, E - I + 1)
  else
    Result := S;
end;

procedure acStrLCopy(ADest: PAnsiChar; const ASource: AnsiString; AMax: Integer);
begin
  FastZeroMem(ADest, AMax);
  FastMove(PAnsiChar(ASource)^, ADest^, Min(AMax, Length(ASource)));
end;

procedure acStrLCopy(ADest: PWideChar; const ASource: UnicodeString; AMax: Integer);
begin
  FastZeroMem(ADest, AMax * SizeOf(WideChar));
  FastMove(PWideChar(ASource)^, ADest^, SizeOf(WideChar) * Min(AMax, Length(ASource)));
end;

function acStrLen(S: PAnsiChar; AMaxScanCount: Integer): Integer;
begin
  Result := 0;
  if S <> nil then
    while (S^ <> #0) and (AMaxScanCount > 0) do
    begin
      Dec(AMaxScanCount);
      Inc(Result);
      Inc(S);
    end;
end;

function acStrLen(S: PWideChar; AMaxScanCount: Integer): Integer;
begin
  Result := 0;
  if S <> nil then
    while (S^ <> #0) and (AMaxScanCount > 0) do
    begin
      Dec(AMaxScanCount);
      Inc(Result);
      Inc(S);
    end;
end;

function acStrScan(Str: PAnsiChar; C: AnsiChar): PAnsiChar;
begin
  Result := Str;
  if Result <> nil then
    while Result^ <> C do
    begin
      if Result^ = #0 then
        Exit(nil);
      Inc(Result);
    end;
end;

function acStrScan(Str: PAnsiChar; ACount: Integer; C: AnsiChar): PAnsiChar; overload; inline;
begin
  Result := Str;
  while (Result <> nil) and (Result^ <> C) do
  begin
    Dec(ACount);
    Inc(Result);
    if ACount <= 0 then
      Exit(nil);
  end;
end;

function acStrScan(Str: PWideChar; C: WideChar): PWideChar;
begin
  Result := Str;
  if Result <> nil then
    while Result^ <> C do
    begin
      if Result^ = #0 then
        Exit(nil);
      Inc(Result);
    end;
end;

function acStrScan(Str: PWideChar; ACount: Integer; C: WideChar): PWideChar;
begin
  Result := Str;
  while (Result <> nil) and (Result^ <> C) do
  begin
    Dec(ACount);
    Inc(Result);
    if ACount <= 0 then
      Exit(nil);
  end;
end;

function acURLDecode(const S: string): string;
var
  LAsumeUtf8: TACLBoolean;
  LBuffer: TACLStringBuilder;
  LCode: Byte;
  LLen: Integer;
  LSrc: PChar;
begin
  LSrc := PChar(S);
  LLen := Length(S);
  LAsumeUtf8 := TACLBoolean.Default;
  LBuffer := TACLStringBuilder.Get(LLen);
  try
    while LLen > 0 do
    begin
      if (LSrc^ = '%') and (LLen > 2) and TACLHexcode.Decode((LSrc + 1)^, (LSrc + 2)^, LCode) then
      begin
        if (LCode > $7F) and (LAsumeUtf8 = TACLBoolean.Default) then
          LAsumeUtf8 := TACLBoolean.True;
        LBuffer.Append(AnsiChar(LCode));
        Dec(LLen, 3);
        Inc(LSrc, 3);
      end
      else
      begin
      {$IFDEF UNICODE}
        if Ord(LSrc^) > $FF then
          LAsumeUtf8 := TACLBoolean.False;
      {$ENDIF}
        LBuffer.Append(LSrc^);
        Dec(LLen);
        Inc(LSrc);
      end;
    end;
  {$IFDEF UNICODE}
    if LAsumeUtf8 = TACLBoolean.True then
    begin
      Result := acDecodeUtf8(acUStringToBytes(@LBuffer.Chars[0], LBuffer.Length));
      if Result <> '' then Exit;
    end;
  {$ENDIF}
    Result := LBuffer.ToString;
  finally
    LBuffer.Release;
  end;
end;

function acURLEncode(const S: string): string;
var
  A: AnsiString;
  B: TACLStringBuilder;
  C: AnsiChar;
begin
  A := acStringToUtf8(S);
  B := TACLStringBuilder.Get(Length(A) * 3);
  try
    for C in A do
    begin
      if (Ord(C) > $20) and (Ord(C) < $7F) then
        B.Append(C)
      else
        B.Append('%').Append(TACLHexcode.Encode(C));
    end;
    Result := B.ToString;
  finally
    B.Release;
  end;
end;

function acURLEscape(const S: string): string;
const
  ReservedChars = '% <>#{}|\^~'#13#10'[]`;/?:@=&$';
var
  B: TACLStringBuilder;
  C: Char;
begin
	B := TACLStringBuilder.Get(Length(S));
  try
    for C in S do
    begin
      if acContains(C, ReservedChars) then
        B.Append('%').Append(TACLHexcode.Encode(Byte(C)))
      else
        B.Append(C);
    end;
    Result := B.ToString;
  finally
    B.Release;
  end;
end;

{ TACLEncodings }

class constructor TACLEncodings.Create;
begin
  FMap := TACLDictionary<Integer, TEncoding>.Create([doOwnsValues]);
  FMapLock := TACLCriticalSection.Create;
end;

class destructor TACLEncodings.Destroy;
begin
  FreeAndNil(FCodePages);
  FreeAndNil(FMapLock);
  FreeAndNil(FMap);
end;

class function TACLEncodings.ASCII: TEncoding;
begin
  try
    Result := TEncoding.ASCII;
  except
    // EEncodingError: Invalid code page
    Result := TEncoding.ANSI;
  end;
end;

{$IFDEF MSWINDOWS}
class function TACLEncodings.CodePageEnumProc(lpCodePageString: PWideChar): Cardinal; stdcall;
var
  LCodePage: Integer;
  LCodePageInfo: TCPInfoEx;
begin
  LCodePage := StrToIntDef(lpCodePageString, -1);
  if (LCodePage > 0) and GetCPInfoEx(LCodePage, 0, LCodePageInfo) and (LCodePageInfo.MaxCharSize = 1) then
    TACLStringList(FCodePages).Add(LCodePageInfo.CodePageName, LCodePage);
  Result := 1;
end;
{$ENDIF}

class procedure TACLEncodings.EnumAnsiCodePages(const AProc: TCallback);
var
  I: Integer;
begin
  if FCodePages = nil then
  begin
    FCodePages := TACLStringList.Create;
  {$IFDEF FPC}
    TACLStringList(FCodePages).Add('windows-1250', 1250);
    TACLStringList(FCodePages).Add('windows-1251', 1251);
    TACLStringList(FCodePages).Add('windows-1252', 1252);
    TACLStringList(FCodePages).Add('windows-1253', 1253);
    TACLStringList(FCodePages).Add('windows-1254', 1254);
    TACLStringList(FCodePages).Add('windows-1255', 1255);
    TACLStringList(FCodePages).Add('windows-1256', 1256);
    TACLStringList(FCodePages).Add('windows-1257', 1257);
    TACLStringList(FCodePages).Add('windows-1258', 1258);
  {$ELSE}
    EnumSystemCodePagesW(@CodePageEnumProc, CP_INSTALLED);
  {$ENDIF}
    TACLStringList(FCodePages).SortLogical;
    TACLStringList(FCodePages).Insert(0, 'Default', TObject(CP_ACP));
  end;
  for I := 0 to TACLStringList(FCodePages).Count - 1 do
    AProc(Integer(
      TACLStringList(FCodePages).Objects[I]),
      TACLStringList(FCodePages).Strings[I]);
end;

class function TACLEncodings.Get(const CodePage: Integer): TEncoding;
var
  LMap: TACLDictionary<Integer, TEncoding>;
begin
  if CodePage < 0 then
    Exit(Get(DefaultCodePage));
  if CodePage = CP_ACP then
    Exit(SingleByteDefault); // fetched from String-to-AnsiString conversion functions

  LMap := TACLDictionary<Integer, TEncoding>(FMap);
  if not LMap.TryGetValue(CodePage, Result) then
  begin
    FMapLock.Enter;
    try
      if not LMap.TryGetValue(CodePage, Result) then
      begin
        Result := TEncoding.GetEncoding(CodePage);
        LMap.Add(CodePage, Result)
      end;
    finally
      FMapLock.Leave;
    end;
  end;
end;

class function TACLEncodings.Get(const Name: string): TEncoding;
begin
  if acSameText(Name, 'utf-16be') or acSameText(Name, 'utf16be') then
    Exit(TEncoding.BigEndianUnicode);
  if acSameText(Name, 'utf-16') or acSameText(Name, 'utf16') then
    Exit(TEncoding.Unicode);
  if acSameText(Name, 'utf-8') or acSameText(Name, 'utf8') then
    Exit(TEncoding.UTF8);
{$IFDEF FPC}
  Result := Get(CodePageNameToCodePage(Name));
{$ELSE}
  // По-хорошему, надо бы тут использовать GetCodePageFromEncodingName, но она спрятана в SysUtils.
  // Пока используем такой вот костыльный подход.
  // TODO: сделать свой аналог GetCodePageFromEncodingName
  with TEncoding.GetEncoding(Name) do
  try
    Result := Get(CodePage);
  finally
    Free;
  end;
{$ENDIF}
end;

class function TACLEncodings.Default: TEncoding;
begin
  Result := Get(DefaultCodePage);
end;

class function TACLEncodings.SingleByteDefault: TEncoding;
begin
  Result := TEncoding.Default;
  if not Result.IsSingleByte then
    Result := ASCII;
end;

class function TACLEncodings.SystemDefault: TEncoding;
begin
  Result := TEncoding.Default;//Get(CP_ACP);
end;

{ TACLTimeFormat }

class function TACLTimeFormat.Build(ATimeInSeconds: Single): string;
var
  LParts: TACLFormatTimeParts;
begin
  LParts := [ftpSeconds, ftpMinutes];
  if ATimeInSeconds >= 3600 then
    Include(LParts, ftpHours);
  if ATimeInSeconds >= 86400 then
    Include(LParts, ftpDays);
  Result := Build(ATimeInSeconds, LParts, True);
end;

class function TACLTimeFormat.Build(ATimeInSeconds: Single;
  AParts: TACLFormatTimeParts; ASuppressZeroValues: Boolean): string;
begin
  Result := Build(ATimeInSeconds, AParts, ':', ASuppressZeroValues);
end;

class function TACLTimeFormat.Build(ATimeInSeconds: Single;
  AParts: TACLFormatTimeParts; const APartDelimiter: string;
  ASuppressZeroValues: Boolean): string;

  function Split(var AValue: Single; ADivFactor: Integer): Integer; inline;
  begin
    Result := Trunc(AValue / ADivFactor);
    AValue := AValue - Result * ADivFactor;
  end;

  procedure UpTo(var AValue: Single; ADivFactor: Integer); inline;
  begin
    AValue := Ceil(AValue / ADivFactor) * ADivFactor;
  end;

const
  Factors: array[TACLFormatTimePart] of Integer = (1, 1, SecsPerMin, SecsPerHour, SecsPerDay);
var
  LBuffer: TACLStringBuilder;
  LHasSign: Boolean;
  LPart: TACLFormatTimePart;
  LPartValue: Integer;
begin
  LHasSign := ATimeInSeconds < 0;
  ATimeInSeconds := Abs(ATimeInSeconds);

  // Rounding
  for LPart := Low(TACLFormatTimePart) to ftpHours do
  begin
    if LPart in AParts then
      Break
    else
      UpTo(ATimeInSeconds, Factors[TACLFormatTimePart(Ord(LPart) + 1)]);
  end;

  // format
  LBuffer := TACLStringBuilder.Get(16);
  try
    for LPart := High(TACLFormatTimePart) downto ftpSeconds do
    begin
      if LPart in AParts then
      begin
        if LBuffer.Length > 0 then
          ASuppressZeroValues := False;
        LPartValue := Split(ATimeInSeconds, Factors[LPart]);
        if (LPartValue = 0) and ASuppressZeroValues and (LPart > ftpMinutes) then
          Continue;
        if LBuffer.Length > 0 then
          LBuffer.Append(APartDelimiter);
        if not ASuppressZeroValues and (LPartValue < 10) then
          LBuffer.Append('0');
        LBuffer.Append(LPartValue);
      end;
    end;
    if ftpMilliSeconds in AParts then
    begin
      if LBuffer.Length > 0 then
        LBuffer.Append('.');
      LBuffer.Append(FormatFloat('000', ATimeInSeconds * 1000));
    end;
    if LHasSign and (LBuffer.Length > 0) then
      LBuffer.Insert(0, '-');
    Result := LBuffer.ToString;
  finally
    LBuffer.Release;
  end;
end;

class function TACLTimeFormat.Build(ATimeInSeconds: Single; const AFormatString: string): string;

  function GetPartValue(var AParts: TStringDynArray;
    AIndex: Integer; const ADefaultValue: string = ''): string;
  begin
    if (AIndex >= 0) and (AIndex < Length(AParts)) then
      Result := AParts[AIndex]
    else
      Result := ADefaultValue;
  end;

  function GetTimeParts(const S: string): TACLFormatTimeParts;
  const
    Map: array[TACLFormatTimePart] of Char = ('Z', 'S', 'M', 'H', 'D');
  var
    LPart: TACLFormatTimePart;
  begin
    Result := [];
    for LPart := Low(TACLFormatTimePart) to High(TACLFormatTimePart) do
    begin
      if acContains(Map[LPart], S) then
        Include(Result, LPart);
    end;
  end;

var
  LParts: TStringDynArray;
begin
  acSplitString(AFormatString, ';', LParts);
  Result := Build(ATimeInSeconds, GetTimeParts(GetPartValue(LParts, 0)),
    GetPartValue(LParts, 1, ':'), acContains('Z', GetPartValue(LParts, 2)));
end;

class function TACLTimeFormat.BuildMS(ATimeInMilliSeconds: Int64;
  AParts: TACLFormatTimeParts; ASuppressZeroValues: Boolean): string;
begin
  Result := Build(ATimeInMilliSeconds / 1000, AParts, ':', ASuppressZeroValues);
end;

class function TACLTimeFormat.Parse(var Scan: PChar;
  ScanEnd: PChar; out ATimeInSeconds: Single): Boolean;
const
  Digits = ['0'..'9'];
var
  LCurr, LCurr2: PChar;
  LTime: Int64;
begin
  if Scan + 2 >= ScanEnd then
    Exit(False);

  LCurr := Scan;
  if CharInSet(LCurr^, ['[', '(']) then
    Inc(LCurr);
  if not CharInSet(LCurr^, Digits) then
    Exit(False);

  // [h]h or [m]m
  ATimeInSeconds := Ord(LCurr^) - Ord('0');
  Inc(LCurr);
  if CharInSet(LCurr^, Digits) then
  begin
    ATimeInSeconds := ATimeInSeconds * 10 + Ord(LCurr^) - Ord('0');
    Inc(LCurr);
  end;
  if LCurr >= ScanEnd then
    Exit(False);
  if LCurr^ <> ':' then
    Exit(False);

  // mm or ss
  if (LCurr + 2 < ScanEnd) and
     CharInSet((LCurr + 1)^, Digits) and
     CharInSet((LCurr + 2)^, Digits) then
  begin
    ATimeInSeconds := ATimeInSeconds * 60 +
      (Ord((LCurr + 1)^) - Ord('0')) * 10 +
      (Ord((LCurr + 2)^) - Ord('0'));
    Inc(LCurr, 3);
  end
  else
    Exit(False);

  // ss
  if (LCurr + 2 < ScanEnd) and (LCurr^ = ':') then
  begin
    if CharInSet((LCurr + 1)^, Digits) and CharInSet((LCurr + 2)^, Digits) then
    begin
      ATimeInSeconds := ATimeInSeconds * 60 +
        (Ord((LCurr + 1)^) - Ord('0')) * 10 +
        (Ord((LCurr + 2)^) - Ord('0'));
      Inc(LCurr, 3);
    end
    else
      Exit(False);
  end;

  // milliseconds
  if (LCurr + 1 < ScanEnd) and (LCurr^ = '.') then
  begin
    Inc(LCurr);
    LCurr2 := LCurr;
    while (LCurr2 < ScanEnd) and CharInSet(LCurr2^, Digits) do
      Inc(LCurr2);
    if acTryPCharToInt(LCurr, LCurr2 - LCurr, LTime) and (LTime < 1000) then
    begin
      if LTime > 0 then
        ATimeInSeconds := ATimeInSeconds + LTime / 1000;
      LCurr := LCurr2;
    end
    else
      Exit(False);
  end;

  // Brakets
  if Scan^ = '[' then
  begin
    Result := (LCurr < ScanEnd) and (LCurr^ = ']');
    Inc(LCurr);
  end
  else
    if Scan^ = '(' then
    begin
      Result := (LCurr < ScanEnd) and (LCurr^ = ')');
      Inc(LCurr);
    end
    else
      Result := (LCurr = ScanEnd) or (LCurr^ = ' ');

  if Result then
    Scan := LCurr;
end;

class function TACLTimeFormat.Parse(const S: string; out ATimeInSeconds: Single): Boolean;
var
  P, E: PChar;
begin
  P := PChar(S);
  E := P + Length(S);
  while (P < E) and (P^ <= ' ') do Inc(P);
  Result := Parse(P, E, ATimeInSeconds);
end;

{ TACLSearchString }

constructor TACLSearchString.Create;
begin
  inherited Create;
  FLock := TACLCriticalSection.Create;
  FEmpty := True;
  FIgnoreCase := True;
  FIgnoreDiacritic := True;
  FIgnoreJoinChars := True;
  FSeparator := ' ';
end;

constructor TACLSearchString.Create(const AMask: string; AIgnoreCase: Boolean = True);
begin
  Create;
  IgnoreCase := AIgnoreCase;
  Value := AMask;
end;

destructor TACLSearchString.Destroy;
begin
  FreeAndNil(FLock);
  inherited Destroy;
end;

function TACLSearchString.Compare(const S: string): Boolean;
begin
  BeginComparing;
  AddToCompare(S);
  Result := EndComparing;
end;

procedure TACLSearchString.BeginComparing;
var
  I: Integer;
begin
  FLock.Enter;
  for I := 0 to Length(FMaskResult) - 1 do
    FMaskResult[I] := False;
end;

procedure TACLSearchString.AddToCompare(S: string);
var
  ACur: Integer;
  AMask: string;
  AScan: PByte;
  ASize: Integer;
  I: Integer;
begin
  S := PrepareString(S);
  UniqueString(S);
  AScan := PByte(@S[1]);
  ASize := Length(S) * SizeOf(Char);
  for I := 0 to Length(FMask) - 1 do
  begin
    if not FMaskResult[I] then
    begin
      AMask := FMask[I];
    {$IFDEF UNICODE}
      if acFindStringInMemoryW(AMask, AScan, ASize, 0, ACur) then
    {$ELSE}
      if acFindStringInMemoryA(AMask, AScan, ASize, 0, ACur) then
    {$ENDIF}
      begin
        FastZeroMem(AScan + ACur, Length(AMask) * SizeOf(Char));
        FMaskResult[I] := True;
      end
      else
        FMaskResult[I] := AMask = '';
    end;
  end;
end;

function TACLSearchString.EndComparing: Boolean;
var
  I: Integer;
begin
  Result := True;
  for I := 0 to Length(FMaskResult) - 1 do
    Result := Result and FMaskResult[I];
  FLock.Leave;
end;

function TACLSearchString.GetValueIsNumeric: Boolean;
var
  X: Integer;
begin
  Result := TryStrToInt(Value, X);
end;

function TACLSearchString.PrepareString(const AValue: string): string;
begin
  Result := AValue;
  if IgnoreDiacritic then
    Result := acRemoveDiacritic(Result);
  if IgnoreCase then
    Result := acUpperCase(Result);
  if IgnoreJoinChars then
  begin
    Result := acRemoveChar(acReplaceChars(Result, JoinCharsToRemove, #1), #1);
    if acContains('_', Result) then
      Result := acReplaceChars(Result, '_', ' ');
    if acContains('&', Result) then
      Result := acStringReplace(Result, '&', ' & ');
  end;
end;

procedure TACLSearchString.SetValue(AValue: string);
begin
  FLock.Enter;
  try
    FValue := AValue;
    FEmpty := AValue = '';
    if Empty then
    begin
      SetLength(FMask, 0);
      SetLength(FMaskResult, 0);
    end
    else
    begin
      if acUnquot(AValue) then
      begin
        SetLength(FMask, 1);
        FMask[0] := PrepareString(AValue);
      end
      else
        acSplitString(PrepareString(AValue), Separator, FMask);

      SetLength(FMaskResult, Length(FMask));
    end;
  finally
    FLock.Leave;
  end;
end;

{ TACLLCSCalculator }

class function TACLLCSCalculator.Compliance(const ASource, ATarget: string): Single;
var
  AEqualsCount: Integer;
  ASourceLength, ATargetLength: Integer;
begin
  ASourceLength := Length(ASource);
  ATargetLength := Length(ATarget);
  if (ASourceLength = 0) and (ATargetLength = 0) then
    Exit(1);

  AEqualsCount := 0;
  Difference(ASourceLength, ATargetLength,
    function (ASourceIndex, ATargetIndex: Integer): Boolean
    begin
      Result :=
        acLowerCase(ASource[ASourceIndex + 1]) =
        acLowerCase(ATarget[ATargetIndex + 1]);
    end,
    procedure ({%H-}AIndex: Integer; AState: TDiffState)
    begin
      if AState = tsEquals then
        Inc(AEqualsCount);
    end,
    DefaultEqualsNearbyChars
  );
  Result := AEqualsCount / Max(ASourceLength, ATargetLength);
end;

class function TACLLCSCalculator.Compliance(const ASource, ATarget: TStrings): Single;
var
  AEqualsCount: Integer;
  ASourceLength, ATargetLength: Integer;
begin
  ASourceLength := ASource.Count;
  ATargetLength := ATarget.Count;
  if (ASourceLength = 0) and (ATargetLength = 0) then
    Exit(1);

  AEqualsCount := 0;
  Difference(ASourceLength, ATargetLength,
    function (ASourceIndex, ATargetIndex: Integer): Boolean
    begin
      Result := SameText(ASource[ASourceIndex], ATarget[ATargetIndex]);
    end,
    procedure ({%H-}AIndex: Integer; AState: TDiffState)
    begin
      if AState = tsEquals then
        Inc(AEqualsCount);
    end,
    DefaultEqualsNearbyChars
  );
  Result := AEqualsCount / Max(ASourceLength, ATargetLength);
end;

class function TACLLCSCalculator.Difference(const ASource, ATarget: string): TList<TStringDiff>;
var
  ADifferences: TList<TStringDiff>;
  ASourceLength, ATargetLength: Integer;
begin
  ASourceLength := Length(ASource);
  ATargetLength := Length(ATarget);

  ADifferences := TList<TStringDiff>.Create;
  ADifferences.Capacity := Max(ASourceLength, ATargetLength);

  Difference(ASourceLength, ATargetLength,
    function (ASourceIndex, ATargetIndex: Integer): Boolean
    begin
      Result := ASource[ASourceIndex + 1] = ATarget[ATargetIndex + 1];
    end,
    procedure (AIndex: Integer; AState: TDiffState)
    var
      AChar: Char;
    begin
      if AState = tsInserted then
        AChar := ATarget[AIndex + 1]
      else
        AChar := ASource[AIndex + 1];

      ADifferences.Add(TStringDiff.Create(AChar, AState));
    end,
    DefaultEqualsNearbyChars
  );
  Result := ADifferences;
end;

class procedure TACLLCSCalculator.Difference(const ASourceLength, ATargetLength: Integer;
  const ACompareProc: TDiffCompareProc; const AResultProc: TDiffResultProc; const AEqualsNearbyTokens: Integer);
type
  TDiffMatrix = array of array of Integer;

  function CreateMatrix: TDiffMatrix;
  var
    S, T: Integer;
  begin
    SetLength(Result{%H-}, ASourceLength + 1, ATargetLength + 1);
    for S := 0 to ASourceLength do
      Result[S, 0] := 0;
    for T := 0 to ATargetLength do
      Result[0, T] := 0;
    for S := 1 to ASourceLength do
      for T := 1 to ATargetLength do
      begin
        if ACompareProc(S - 1, T - 1) then
          Result[S, T] := Result[S - 1, T - 1] + 1
        else
          Result[S, T] := Max(Result[S, T - 1], Result[S - 1, T]);
      end;
  end;

  function CheckEquals(S, T: Integer): Boolean;

    procedure CheckNeighbors(S, T, ADelta: Integer; var AResult: Integer);
    begin
      while (AResult < AEqualsNearbyTokens) and
        InRange(S, 1, ASourceLength) and
        InRange(T, 1, ATargetLength) and ACompareProc(S - 1, T - 1) do
      begin
        Inc(S, ADelta);
        Inc(T, ADelta);
        Inc(AResult);
      end;
    end;

  var
    AEquals: Integer;
  begin
    Result := ACompareProc(S - 1, T - 1);
    if Result and (AEqualsNearbyTokens > 1) then
    begin
      AEquals := 1;
      CheckNeighbors(S + 1, T + 1, 1, AEquals);
      CheckNeighbors(S - 1, T - 1, -1, AEquals);
      Result := AEquals >= AEqualsNearbyTokens;
    end;
  end;

  procedure ComputeDifferences(const AMatrix: TDiffMatrix; S, T: Integer);
  begin
    if (S > 0) and (T > 0) and CheckEquals(S, T) then
    begin
      ComputeDifferences(AMatrix, S - 1, T - 1);
      AResultProc(S - 1, tsEquals);
    end
    else

    if (T > 0) and ((S = 0) or (AMatrix[S, T - 1] >= AMatrix[S - 1, T])) then
    begin
      ComputeDifferences(AMatrix, S, T - 1);
      AResultProc(T - 1, tsInserted);
    end
    else

    if (S > 0) and ((T = 0) or (AMatrix[S, T - 1] < AMatrix[S - 1, T])) then
    begin
      ComputeDifferences(AMatrix, S - 1, T);
      AResultProc(S - 1, tsDeleted);
    end;
  end;

begin
  ComputeDifferences(CreateMatrix, ASourceLength, ATargetLength);
end;

{ TACLStringBuilder }

constructor TACLStringBuilder.Create(ACapacity: Integer);
begin
  Capacity := ACapacity;
end;

class destructor TACLStringBuilder.Finalize;
var
  I: Integer;
begin
  for I := 0 to CacheSize - 1 do
    FreeAndNil(Cache[I]);
end;

class function TACLStringBuilder.Get(ACapacity: Integer): TACLStringBuilder;
var
  AIndex: Integer;
begin
  AIndex := 0;
  Result := nil;
  while (Result = nil) and (AIndex < CacheSize) do
  begin
    Result := AtomicExchange(Pointer(Cache[AIndex]), nil);
    Inc(AIndex);
  end;

  if Result <> nil then
  begin
    Result.Length := 0; // first
    Result.Capacity := ACapacity;
  end
  else
    Result := TACLStringBuilder.Create(ACapacity);
end;

function TACLStringBuilder.Append(const AValue: PChar; ALength: Integer): TACLStringBuilder;
var
  ANewLength: Integer;
begin
  if ALength > 0 then
  begin
    ANewLength := FDataLength + ALength;
    if ANewLength > Capacity then
      GrowCapacity(ANewLength);
    FastMove(AValue^, FData[FDataLength], ALength * SizeOf(Char));
    FDataLength := ANewLength;
  end;
  Result := Self;
end;

function TACLStringBuilder.Append(const AValue: string): TACLStringBuilder;
begin
  Result := Append(PChar(AValue), System.Length(AValue));
end;

function TACLStringBuilder.Append(const AValue: AnsiChar): TACLStringBuilder;
begin
  if FDataLength = Capacity then
    GrowCapacity(FDataLength + 1);
  FData[FDataLength] := Char(AValue);
  Inc(FDataLength);
  Result := Self;
end;

function TACLStringBuilder.Append(const AValue: WideChar): TACLStringBuilder;
begin
{$IF DEFINED(UNICODE)}
  if FDataLength = Capacity then
    GrowCapacity(FDataLength + 1);
  FData[FDataLength] := AValue;
  Inc(FDataLength);
  Result := Self;
{$ELSEIF DEFINED(FPC)}
  Result := Append(acString(AValue));
{$ELSE}
  Result := Append(AnsiChar(AValue));
{$ENDIF}
end;

function TACLStringBuilder.Append(const AValue: string; AStartIndex, ACount: Integer): TACLStringBuilder;
begin
  if ACount < 0 then
    ACount := System.Length(AValue) - AStartIndex;
  if AStartIndex + ACount > System.Length(AValue) then
    raise ERangeError.CreateResFmt(@SListIndexError, [AStartIndex]);
  if AStartIndex < 0 then
    raise ERangeError.CreateResFmt(@SListIndexError, [AStartIndex]);
  if ACount > 0 then
    Append(@AValue[AStartIndex + Low(string)], ACount);
  Result := Self;
end;

function TACLStringBuilder.AppendLine: TACLStringBuilder;
begin
  Result := Append(sLineBreak);
end;

function TACLStringBuilder.Insert(AIndex: Integer; const AValue: string): TACLStringBuilder;
var
  ALength: Integer;
begin
  if AIndex < 0 then
    raise ERangeError.CreateResFmt(@SParamIsNegative, ['Index']); // DO NOT LOCALIZE
  if AIndex > Length then
    raise ERangeError.CreateResFmt(@SListIndexError, [AIndex]);
  ALength := System.Length(AValue);
  if ALength > 0 then
  begin
    if FDataLength > AIndex then
      FastMove(FData[AIndex], FData[AIndex + ALength], (FDataLength - AIndex) * SizeOf(Char));
    FastMove(AValue[Low(string)], FData[AIndex], ALength * SizeOf(Char));
    Inc(FDataLength, ALength);
  end;
  Result := Self;
end;

procedure TACLStringBuilder.GrowCapacity(ACountNeeded: Integer);
var
  ANewCapacity: Integer;
begin
  ANewCapacity := (Capacity * 3) div 2;
  if ANewCapacity < ACountNeeded then
    ANewCapacity := ACountNeeded * 2; // this line may overflow ANewCapacity to a negative value
  if ANewCapacity < 0 then // if ANewCapacity has been overflowed
    ANewCapacity := ACountNeeded;
  Capacity := ANewCapacity;
end;

procedure TACLStringBuilder.Release;
var
  ABuilder: TACLStringBuilder;
  AIndex: Integer;
begin
  ABuilder := Self;
  if ABuilder.Capacity < HugeCapacityThreshold then
  begin
    AIndex := 0;
    while (ABuilder <> nil) and (AIndex < CacheSize) do
    begin
      ABuilder := AtomicExchange(Pointer(Cache[AIndex]), Pointer(ABuilder));
      Inc(AIndex);
    end;
  end;
  FreeAndNil(ABuilder);
end;

procedure TACLStringBuilder.SetCapacity(AValue: Integer);
begin
  if AValue <> Capacity then
  begin
    if AValue < Length then
      raise ERangeError.CreateResFmt(@SListCapacityError, [AValue]);
    FCapacity := AValue;
    SetLength(FData, Capacity);
  end;
end;

procedure TACLStringBuilder.SetDataLength(AValue: Integer);
begin
  // Keep the order
  if AValue < 0 then
    raise ERangeError.CreateResFmt(@SParamIsNegative, ['Value']);
  if AValue > Capacity then
    GrowCapacity(AValue);
  FDataLength := AValue;
end;

function TACLStringBuilder.ToString: string;
begin
  if Length > 0 then
    SetString(Result, PChar(@FData[0]), Length)
  else
    Result := '';
end;

function TACLStringBuilder.ToTrimmedString: string;
var
  S, L, LCount: Integer;
begin
  S := 0;
  L := FDataLength - 1;
  while (S <= L) and (FData[S] <= ' ') do
    Inc(S);
  while (L >= 1) and (FData[L] <= ' ') do
    Dec(L);
  LCount := L - S + 1;
  if LCount > 0 then
    Result := ToString(S, LCount)
  else
    Result := '';
end;

function TACLStringBuilder.ToString(AStartIndex, ACount: Integer): string;
begin
  if ACount = 0 then
    Exit(acEmptyStr);
  if ACount < 0 then
    raise ERangeError.CreateResFmt(@SParamIsNegative, ['ACount']);
  if not InRange(AStartIndex, 0, FDataLength - 1) then
    raise ERangeError.CreateResFmt(@SListIndexError, [AStartIndex]);
  if not InRange(AStartIndex + ACount, 0, FDataLength) then
    raise ERangeError.CreateResFmt(@SListIndexError, [AStartIndex + ACount - 1]);
  SetString(Result, PChar(@FData[AStartIndex]), ACount);
end;

function TACLStringBuilder.Append(const AValue: Currency): TACLStringBuilder;
begin
  Result := Append(CurrToStr(AValue));
end;

function TACLStringBuilder.Append(const AValue: Double): TACLStringBuilder;
begin
  Result := Append(FloatToStr(AValue));
end;

function TACLStringBuilder.Append(const AValue: Int64): TACLStringBuilder;
begin
  Result := Append(IntToStr(AValue));
end;

function TACLStringBuilder.Append(const AValue: Boolean): TACLStringBuilder;
begin
  Result := Append(BoolToStr(AValue, True));
end;

function TACLStringBuilder.Append(const AValue: Byte): TACLStringBuilder;
begin
  Result := Append(IntToStr(AValue));
end;

function TACLStringBuilder.Append(const AValue: Cardinal): TACLStringBuilder;
begin
  Result := Append(UIntToStr(AValue));
end;

function TACLStringBuilder.Append(const AValue: Integer): TACLStringBuilder;
begin
  Result := Append(IntToStr(AValue));
end;

function TACLStringBuilder.Append(const AValue: TObject): TACLStringBuilder;
begin
  Result := Append(AValue.ToString);
end;

function TACLStringBuilder.Append(const AValue: UInt64): TACLStringBuilder;
begin
  Result := Append(UIntToStr(AValue));
end;

function TACLStringBuilder.Append(const AValue: Word): TACLStringBuilder;
begin
  Result := Append(IntToStr(AValue));
end;

function TACLStringBuilder.AppendFormat(const AFormat: string; const AArgs: array of const): TACLStringBuilder;
begin
  Result := Append(Format(AFormat, AArgs));
end;

function TACLStringBuilder.AppendLine(const AValue: string): TACLStringBuilder;
begin
  Result := Append(AValue).AppendLine;
end;

function TACLStringBuilder.Append(const AValue: Shortint): TACLStringBuilder;
begin
  Result := Append(IntToStr(AValue));
end;

function TACLStringBuilder.Append(const AValue: Single): TACLStringBuilder;
begin
  Result := Append(FloatToStr(AValue));
end;

function TACLStringBuilder.Append(const AValue: Smallint): TACLStringBuilder;
begin
  Result := Append(IntToStr(AValue));
end;

function TACLStringBuilder.Append(const AValue: TArray<AnsiChar>; AStartIndex, ACount: Integer): TACLStringBuilder;
begin
{$IFDEF UNICODE}
  Result := Append(acUStringFromAnsiString(PAnsiChar(@AValue[AStartIndex]), ACount, DefaultCodePage));
{$ELSE}
  Result := Append(@AValue[AStartIndex], ACount);
{$ENDIF}
end;

function TACLStringBuilder.Append(const AValue: TArray<WideChar>; AStartIndex, ACount: Integer): TACLStringBuilder;
begin
{$IFDEF UNICODE}
  Result := Append(@AValue[AStartIndex], ACount);
{$ELSE}
  Result := Append(acString(acMakeString(PWideChar(@AValue[AStartIndex]), ACount)));
{$ENDIF}
end;

{ TACLAppVersion }

class function TACLAppVersion.Create(AVersion, ABuildNumber: Integer;
  const ABuildSuffix: string; ABuildDate: TDateTime): TACLAppVersion;
begin
  if ABuildDate = TACLAppVersion.DateTimeNow then
    ABuildDate := Now;
  Result.BuildDate := ABuildDate;
  Result.BuildNumber := ABuildNumber;
  Result.BuildSuffix := ABuildSuffix;

  Result.MajorVersion := AVersion div 1000;
  AVersion := AVersion mod 1000;
  Result.MinorVersion1 := AVersion div 100;
  AVersion := AVersion mod 100;
  Result.MinorVersion2 := AVersion div 10;
end;

class function TACLAppVersion.FormatBuildDate(const ADate: TDateTime): string;
begin
  Result := FormatDateTime('(dd.MM.yyyy)', ADate);
end;

function TACLAppVersion.ID: Integer;
begin
  Result := MajorVersion * 1000 + MinorVersion1 * 100 + MinorVersion2 * 10;
end;

function TACLAppVersion.ToDisplayString: string;
begin
  Result := 'v' + ToString;
  if BuildDate > 0 then
    Result := Result + ' ' + FormatBuildDate(BuildDate);
end;

function TACLAppVersion.ToScriptString: string;
var
  ABuffer: TACLStringBuilder;
begin
  ABuffer := TACLStringBuilder.Get;
  try
    ABuffer.Append(MajorVersion);
    ABuffer.Append('.');
    ABuffer.Append(MinorVersion1);
    ABuffer.Append('.');
    ABuffer.Append(MinorVersion2);
    ABuffer.Append('.');
    ABuffer.Append(BuildNumber);
    Result := ABuffer.ToString;
  finally
    ABuffer.Release;
  end;
end;

function TACLAppVersion.ToString: string;
var
  ABuffer: TACLStringBuilder;
begin
  ABuffer := TACLStringBuilder.Get;
  try
    ABuffer.Append(MajorVersion);
    ABuffer.Append('.');
    ABuffer.Append(MinorVersion1);
    ABuffer.Append(MinorVersion2);
    if BuildNumber > 0 then
      ABuffer.Append('.').Append(BuildNumber);
    if BuildSuffix <> '' then
      ABuffer.Append(' ').Append(BuildSuffix);
    Result := ABuffer.ToString;
  finally
    ABuffer.Release
  end;
end;

{ TACLBinToTextEncoding }

class function TACLBinToTextEncoding.Decode(const ACode: AnsiString): TBytesStream;
begin
{$IFDEF UNICODE}
  Result := Decode(acUStringFromBytes(PByte(PAnsiChar(ACode)), Length(ACode)));
{$ELSE}
  Result := Decode(PChar(ACode), Length(ACode));
{$ENDIF}
end;

class function TACLBinToTextEncoding.Decode(const ACode: UnicodeString): TBytesStream;
begin
{$IFDEF UNICODE}
  Result := Decode(PChar(ACode), Length(ACode));
{$ELSE}
  Result := Decode(acUStringToBytes(PWideChar(ACode), Length(ACode)));
{$ENDIF}
end;

//class function TACLBinToTextEncoding.DecodeBytes(const ACode: string): TBytes;
//var
//  LStream: TBytesStream;
//begin
//  Result := nil;
//  LStream := Decode(ACode);
//  if LStream <> nil then
//  try
//    SetLength(Result, LStream.Size);
//    LStream.ReadBuffer(Result[0], LStream.Size);
//  finally
//    LStream.Free;
//  end;
//end;

class function TACLBinToTextEncoding.DecodeString(const ACode: string): string;
var
  LStream: TBytesStream;
begin
  Result := '';
  if ACode <> '' then
  begin
    LStream := Decode(ACode);
    if LStream <> nil then
    try
    {$IFDEF UNICODE}
      Result := TEncoding.UTF8.GetString(LStream.Bytes, 0, LStream.Size);
    {$ELSE}
      Result := acMakeString(PChar(@LStream.Bytes[0]), LStream.Size);
    {$ENDIF}
    finally
      LStream.Free;
    end;
  end;
end;

class function TACLBinToTextEncoding.Encode(ABytes: PByte; ACount: Integer): string;
begin
  if ACount > 0 then
    Result := Encode(ACount).Put(ABytes, ACount).ToString
  else
    Result := '';
end;

class function TACLBinToTextEncoding.Encode(
  AStream: TStream; const APreamble: string = ''): string;
const
  DataSize = 8192;
var
  LData: PByte;
  LDataRead: Integer;
  LEncoder: TEncoder;
  LPreamble: TBytes;
begin
  LPreamble := TEncoding.UTF8.GetBytes(APreamble);
  LEncoder := Encode(AStream.Size + Length(LPreamble));
  try
    LEncoder.SetPreamble(LPreamble);
    if AStream is TCustomMemoryStream then
      LEncoder.Put(TCustomMemoryStream(AStream).Memory, AStream.Size)
    else
    begin
      LData := AllocMem(DataSize);
      try
        AStream.Position := 0;
        repeat
          LDataRead := AStream.Read(LData^, DataSize);
          if LDataRead > 0 then
            LEncoder.Put(LData, LDataRead);
        until LDataRead <= 0;
      finally
        FreeMem(LData, DataSize);
      end;
    end;
  finally
    Result := LEncoder.ToString;
  end;
end;

//class function TACLBinToTextEncoding.EncodeBytes(const ACode: TBytes): string;
//begin
//  if Length(ACode) > 0 then
//    Result := Encode(@ACode[0], Length(ACode))
//  else
//    Result := '';
//end;

class function TACLBinToTextEncoding.EncodeString(const AValue: AnsiString): string;
begin
  if AValue <> '' then
    Result := Encode(PByte(PAnsiChar(AValue)), Length(AValue))
  else
    Result := '';
end;

class function TACLBinToTextEncoding.EncodeString(const AValue: UnicodeString): string;
begin
  if AValue <> '' then
    Result := EncodeString(acEncodeUtf8(AValue))
  else
    Result := '';
end;

{ TACLBinToTextEncoding.TEncoder }

constructor TACLBinToTextEncoding.TEncoder.Create(ACapacity: Integer);
begin
  SetLength(FOutput, ACapacity);
end;

procedure TACLBinToTextEncoding.TEncoder.EnsureCapacity(ACount: Integer);
begin
  Inc(ACount, FOutputUsage);
  if ACount > Length(FOutput) then
    SetLength(FOutput, ACount + ACount div 2);
end;

function TACLBinToTextEncoding.TEncoder.Finalize: Boolean;
begin
  Result := FOutputUsage > 0;
end;

function TACLBinToTextEncoding.TEncoder.SetPreamble(const ABytes: TBytes): TEncoder;
var
  LLength: Integer;
begin
  if FOutputUsage > 0 then
    raise EInvalidOperation.Create(ClassName + ': cannot set preamble, because output is already started');
  LLength := Length(ABytes);
  if LLength > 0 then
  begin
    EnsureCapacity(LLength);
    FastMove(ABytes[0], FOutput[0], LLength);
    FOutputUsage := LLength;
  end;
  Result := Self;
end;

function TACLBinToTextEncoding.TEncoder.ToAnsiString: AnsiString;
begin
  if Finalize then
    Result := acMakeString(PAnsiChar(@FOutput[0]), FOutputUsage)
  else
    Result := '';
  Free;
end;

function TACLBinToTextEncoding.TEncoder.ToString: string;
begin
{$IFDEF UNICODE}
  if Finalize then
    Result := acUStringFromBytes(@FOutput[0], FOutputUsage)
  else
    Result := '';
  Free;
{$ELSE}
  Result := ToAnsiString;
{$ENDIF}
end;

{ TACLHexcode }

class constructor TACLHexcode.Create;
var
  B: Byte;
begin
  for B := Low(Byte) to High(Byte) do
    FByteToHexMap[B] := Map[B shr 4] + Map[B and $F];
end;

class function TACLHexcode.Decode(const AChar1, AChar2: Char): Byte;
begin
  if not Decode(AChar1, AChar2, Result) then
    Result := 0;
end;

class function TACLHexcode.Decode(const AChar1, AChar2: Char; out AValue: Byte): Boolean;
var
  X1, X2: Byte;
begin
  Result := Decode(AChar1, X1) and Decode(AChar2, X2);
  if Result then
    AValue := X1 shl 4 or X2;
end;

class function TACLHexcode.Decode(ACode: PChar; ACount: Integer): TBytesStream;
var
  LByte: Byte;
  LIndex: Integer;
begin
  Result := nil;
  if (ACount > 0) and (ACount mod 2 = 0) then
  begin
    ACount := ACount div 2;
    Result := TBytesStream.Create;
    Result.Size := ACount;
    for LIndex := 0 to ACount - 1 do
    begin
      if Decode(ACode^, (ACode + 1)^, LByte) then
        Result.Bytes[LIndex] := LByte
      else
      begin
        FreeAndNil(Result);
        Exit;
      end;
      Inc(ACode, 2);
    end;
  end;
end;

class function TACLHexcode.Decode(const AChar1: Char; out AValue: Byte): Boolean;
begin
  Result := True;
  case AChar1 of
    '0'..'9':
      AValue := Ord(AChar1) - Ord('0');
    'A'..'F':
      AValue := Ord(AChar1) - Ord('A') + 10;
    'a'..'f':
      AValue := Ord(AChar1) - Ord('a') + 10;
  else
    Result := False;
  end;
end;

class function TACLHexcode.Encode(AByte: Byte): string;
begin
  Result := FByteToHexMap[AByte];
end;

class function TACLHexcode.Encode(AChar: WideChar): string;
begin
  Result := FByteToHexMap[Ord(AChar) shr 8] + FByteToHexMap[Ord(AChar) and $FF];
end;

class function TACLHexcode.Encode(AChar: WideChar; ABuffer: PWideChar): PWideChar;
var
  AScan: PCardinal absolute ABuffer;
begin
  AScan^ := PCardinal(FByteToHexMap[Ord(AChar) shr 8])^;
  Inc(AScan);
  AScan^ := PCardinal(FByteToHexMap[Ord(AChar) and $FF])^;
  Inc(AScan);
  Result := ABuffer;
end;

class function TACLHexcode.Encode(AChar: AnsiChar): string;
begin
  Result := FByteToHexMap[Ord(AChar)];
end;

class function TACLHexcode.Encode(ACapacity: NativeUInt): TEncoder;
begin
  Result := TEncoderImpl.Create(ACapacity * 2);
end;

{ TACLHexcode.TEncoderImpl }

function TACLHexcode.TEncoderImpl.Put(ABytes: PByte; ACount: Integer): TEncoder;
begin
  EnsureCapacity(ACount);
  while ACount > 0 do
  begin
    FOutput[FOutputUsage] := Byte(Map[ABytes^ shr 4]);
    Inc(FOutputUsage);
    FOutput[FOutputUsage] := Byte(Map[ABytes^ and $F]);
    Inc(FOutputUsage);
    Inc(ABytes);
    Dec(ACount);
  end;
  Result := Self;
end;

{ TACLMimecode }

class function TACLMimecode.Decode(ACode: PChar; ACount: Integer): TBytesStream;

  function CalcDiscardValue(AScan: PChar; ACount: Integer): Integer;
  begin
    if (ACount > 1) and (AScan[ACount - 2] = PadByte) then
      Exit(2 * Ord(AScan[ACount - 1] = PadByte));
    if ACount > 0 then
      Exit(Ord(AScan[ACount - 1] = PadByte));
    Result := 0;
  end;

  function CheckCodeAlphabet(AScan: PChar; ACount: Integer): Boolean;
  begin
    Result := True;
    while ACount > 0 do
    begin
    {$IFDEF UNICODE}
      if Word(AScan^) > $FF then
        Exit(False);
    {$ENDIF}
      if DecodeTable[Byte(AScan^)] = $FF then
        Exit(False);
      Dec(ACount);
      Inc(AScan);
    end;
  end;

var
  LData: LongWord;
begin
  Result := nil;
  if (ACount > 0) and CheckCodeAlphabet(ACode, ACount) then
  begin
    Dec(ACount, CalcDiscardValue(ACode, ACount));
    if ACount < 1 then Exit;
    Result := TBytesStream.Create;
    Result.Size := (3 * ACount) div 4 + 1;
    while ACount > 0 do
    begin
      LData := DecodeTable[Byte(ACode^)] shl 18;
      Inc(ACode);
      LData := LData or DecodeTable[Byte(ACode^)] shl 12;
      Inc(ACode);
      LData := LData or DecodeTable[Byte(ACode^)] shl 6;
      Inc(ACode);
      LData := LData or DecodeTable[Byte(ACode^)];
      Inc(ACode);
      LData :=
        ((LData and $00FF00)) or
        ((LData and $0000FF) shl 16) or
        ((LData and $FF0000) shr 16);
      Result.Write(LData, Min(ACount - 1, 3));
      Dec(ACount, 4);
    end;
    Result.Size := Result.Position;
    Result.Position := 0;
  end;
end;

class function TACLMimecode.Encode(ACapacity: NativeUInt): TEncoder;
begin
  // на каждые 3 байта пишется 4 символа,
  // если размер некратен 3м, то хвост всё равно состоит из 4х символов.
  Result := TEncoderImpl.Create(4 * (ACapacity div 3 + 1));
end;

{ TACLMimecode.TEncoderImpl }

function TACLMimecode.TEncoderImpl.Finalize: Boolean;
var
  LBank: Integer;
begin
  case BufferUsage of
    1:
    begin
      EnsureCapacity(4);
      LBank := Buffer[0] shl 4;
      FOutput[FOutputUsage + 3] := Ord(PadByte);
      FOutput[FOutputUsage + 2] := Ord(PadByte);
      FOutput[FOutputUsage + 1] := EncodeTable[LBank and $3F];
      FOutput[FOutputUsage    ] := EncodeTable[LBank shr 6];
      Inc(FOutputUsage, 4);
    end;

    2:
    begin
      EnsureCapacity(4);
      LBank := Buffer[0] shl 10 + Buffer[1] shl 2;
      FOutput[FOutputUsage + 3] := Ord(PadByte);
      FOutput[FOutputUsage + 2] := EncodeTable[LBank and $3F];
      LBank := LBank shr 6;
      FOutput[FOutputUsage + 1] := EncodeTable[LBank and $3F];
      FOutput[FOutputUsage    ] := EncodeTable[LBank shr 6];
      Inc(FOutputUsage, 4);
    end;
  end;
  Result := inherited;
end;

function TACLMimecode.TEncoderImpl.Put(ABytes: PByte; ACount: Integer): TEncoder;
var
  LBank: Integer;
begin
  EnsureCapacity(4 * (ACount div 3));
  while ACount > 0 do
  begin
    Buffer[BufferUsage] := ABytes^;
    Inc(BufferUsage);
    Inc(ABytes);
    Dec(ACount);
    if BufferUsage = 3 then
    begin
      BufferUsage := 0;
      EnsureCapacity(4);
      LBank := (Buffer[0] shl 16) or (Buffer[1] shl 8) or (Buffer[2]);
      FOutput[FOutputUsage + 3] := EncodeTable[LBank and $3F];
      LBank := LBank shr 6;
      FOutput[FOutputUsage + 2] := EncodeTable[LBank and $3F];
      LBank := LBank shr 6;
      FOutput[FOutputUsage + 1] := EncodeTable[LBank and $3F];
      FOutput[FOutputUsage    ] := EncodeTable[LBank shr 6];
      Inc(FOutputUsage, 4);
    end;
  end;
  Result := Self;
end;

{ TACLPunycode }

class function TACLPunycode.Decode(const S: AnsiString): UnicodeString;
var
  AOutputLength: Cardinal;
begin
  AOutputLength := 0;
  if (Decode(PByte(S), Length(S), AOutputLength) = apcOK) and (Cardinal(Length(S)) <> AOutputLength) then
  begin
    SetLength(Result{%H-}, AOutputLength);
    Decode(PByte(S), Length(S), AOutputLength, PWordArray(Result));
  end
  else
    Result := UnicodeString(S);
end;

class function TACLPunycode.Decode(Input: PByte; InputLength: Cardinal;
  var OutputLength: Cardinal; Output: PWordArray = nil): TACLPunycodeStatus;
var
  ABasicPoints: Cardinal;
  ABias: Cardinal;
  ADigit: Cardinal;
  AIndex: Cardinal;
  AInputValue: Byte;
  AOutIndex: Cardinal;
  APrevI: Cardinal;
  I, W, K, T, N: Cardinal;
  J: Integer;
begin
  if InputLength = 0 then
    Exit(apcErrorBadInput);

  AOutIndex := 0;
  ABias := PUNY_INITIAL_BIAS;
  N := PUNY_INITIAL_N;
  I := 0;

  ABasicPoints := 0;
  for J := 0 to InputLength - 1 do
    if Input[J] = PUNY_DELIMITER then
    begin
      ABasicPoints := J;
      Break;
    end;

  if (Output <> nil) and (ABasicPoints > OutputLength) then
    Exit(apcErrorInsufficientBuffer);

  for J := 0 to ABasicPoints - 1 do
  begin
    AInputValue := Input[J];
    if AInputValue >= $80 then
      Exit(apcErrorBadInput);
    if Output <> nil then
      Output[AOutIndex] := AInputValue;
    Inc(AOutIndex);
  end;

  if ABasicPoints > 0 then
    AIndex := ABasicPoints + 1
  else
    AIndex := 0;

  while AIndex < InputLength do
  begin
    APrevI := I;
    W := 1;
    K := PUNY_BASE;
    while True do
    begin
      if AIndex >= InputLength then
        Exit(apcErrorBadInput);

      ADigit := DecodeDigit(Input[AIndex]);
      Inc(AIndex);
      if ADigit >= PUNY_BASE then
        Exit(apcErrorBadInput);

      if ADigit > (MaxWord - I) / W then
        Exit(apcErrorOverflow);
      Inc(I, ADigit * W);

      if K <= ABias then
        T := PUNY_TMIN
      else
        if K >= ABias + PUNY_TMAX then
          T := PUNY_TMAX
        else
          T := K - ABias;

      if ADigit < T then
        Break;
      if W > MaxWord / (PUNY_BASE - T) then
        Exit(apcErrorOverflow);
      W := W * (PUNY_BASE - T);
      Inc(K, PUNY_BASE);
    end;

    ABias := AdaptBias(I - APrevI, AOutIndex + 1, APrevI = 0);

    if I / (AOutIndex + 1) > MaxWord - N then
      Exit(apcErrorOverflow);
    Inc(N, I div (AOutIndex + 1));
    I := I mod (AOutIndex + 1);

    if Output <> nil then
    begin
      if AOutIndex >= OutputLength then
        Exit(apcErrorInsufficientBuffer);
      FastMove(Output[I], Output[I + 1], (AOutIndex - I) * SizeOf(Word));
      Output[i] := N;
    end;
    Inc(AOutIndex);
    Inc(I);
  end;

  OutputLength := AOutIndex;
  Result := apcOK;
end;

class function TACLPunycode.DecodeDomain(const S: AnsiString): UnicodeString;
var
  LResult: UnicodeString;
begin
  LResult := '';
  acSplitString(PAnsiChar(S), Length(S), '.',
    procedure (ACursorStart, ACursorFinish: PAnsiChar)
    var
      A: AnsiString;
    begin
      A := acMakeString(ACursorStart, ACursorFinish);
      if LResult <> '' then
        LResult := LResult + '.';
      if {$IFDEF UNICODE}System.AnsiStrings.{$ENDIF}StartsStr('xn--', A) then
        LResult := LResult + Decode(Copy(A, 5))
      else
        LResult := LResult + UnicodeString(A);
    end);
  Result := LResult;
end;

class function TACLPunycode.Encode(const S: UnicodeString): AnsiString;
begin
  if not Encode(S, Result) then
    Result := AnsiString(S);
end;

class function TACLPunycode.Encode(const S: UnicodeString; out A: AnsiString): Boolean;
var
  AOutputLength: Cardinal;
begin
  AOutputLength := 0;
  Result := (Encode(PWordArray(S), Length(S), AOutputLength) = apcOK) and (Cardinal(Length(S) + 1) <> AOutputLength);
  if Result then
  begin
    SetLength(A{%H-}, AOutputLength);
    Encode(PWordArray(S), Length(S), AOutputLength, PByte(A));
  end;
end;

class function TACLPunycode.Encode(Input: PWordArray; InputLength: Cardinal;
  var OutputLength: Cardinal; Output: PByte = nil): TACLPunycodeStatus;
var
  ABasicPointsCount: Cardinal;
  ABias: Cardinal;
  ADelta: Cardinal;
  AInputValue: Word;
  AOutIndex: Cardinal;
  N, H, M, Q, K, T: Cardinal;
  J: Integer;
begin
  if InputLength = 0 then
    Exit(apcErrorBadInput);

  ABias := PUNY_INITIAL_BIAS;
  ADelta := 0;
  AOutIndex := 0;
  N := PUNY_INITIAL_N;

  for J := 0 to InputLength - 1 do
  begin
    AInputValue := Input[J];
    if AInputValue < $80 then
    begin
      if Output <> nil then
      begin
        if OutputLength - AOutIndex < 2 then
          Exit(apcErrorInsufficientBuffer);
        Output[AOutIndex] := AInputValue;
      end;
      Inc(AOutIndex);
    end;
  end;

  ABasicPointsCount := AOutIndex;
  if ABasicPointsCount > 0 then
  begin
    if Output <> nil then
      Output[AOutIndex] := PUNY_DELIMITER;
    Inc(AOutIndex);
  end;

  H := ABasicPointsCount;
  while H < InputLength do
  begin
    M := MaxWord;
    for J := 0 to InputLength - 1 do
    begin
      AInputValue := Input[J];
      if (AInputValue >= N) and (AInputValue < M) then
        M := AInputValue;
    end;

    if M - N > (MaxWord - ADelta) / (H + 1) then
      Exit(apcErrorOverflow);
    Inc(ADelta, (M - N) * (H + 1));
    N := M;

    for J := 0 to InputLength - 1 do
    begin
      if Input[J] < N then
      begin
        Inc(ADelta);
        if ADelta = 0 then
          Exit(apcErrorOverflow);
      end;

      if Input[J] = N then
      begin
        Q := ADelta;
        K := PUNY_BASE;
        while True do
        begin
          if (Output <> nil) and (AOutIndex >= OutputLength) then
            Exit(apcErrorInsufficientBuffer);

          if K <= ABias then
            T := PUNY_TMIN
          else
            if K >= ABias + PUNY_TMAX then
              T := PUNY_TMAX
            else
              T := K - ABias;

          if Q < T then
            Break;

          if Output <> nil then
            Output[AOutIndex] := EncodeDigit(T + (Q - T) mod (PUNY_BASE - T));

          Q := (Q - T) div (PUNY_BASE - T);
          Inc(K, PUNY_BASE);
          Inc(AOutIndex);
        end;

        if Output <> nil then
          Output[AOutIndex] := EncodeDigit(Q);
        Inc(AOutIndex);

        ABias := AdaptBias(ADelta, H + 1, H = ABasicPointsCount);
        ADelta := 0;
        Inc(H);
      end;
    end;

    Inc(ADelta);
    Inc(N);
  end;

  OutputLength := AOutIndex;
  Result := apcOK;
end;

class function TACLPunycode.EncodeDomain(const S: UnicodeString): AnsiString;
var
  AResult: AnsiString;
begin
  AResult := '';
  acSplitString(S, '.',
    procedure (ACursorStart, ACursorNext: PWideChar)
    var
      A: AnsiString;
      U: UnicodeString;
    begin
      U := acMakeString(ACursorStart, ACursorNext);
      if AResult <> '' then
        AResult := AResult + '.';
      if Encode(U, A) then
        AResult := AResult + 'xn--' + A
      else
        AResult := AResult + AnsiString(U);
    end);
  Result := AResult;
end;

class function TACLPunycode.AdaptBias(ADelta, ANumPoints: Cardinal; AIsFirstTime: Boolean): Cardinal;
var
  K: Word;
begin
  if AIsFirstTime then
    ADelta := ADelta div PUNY_DAMP
  else
    ADelta := ADelta shr 1;

  Inc(ADelta, ADelta div ANumPoints);

  K := 0;
  while ADelta > ((PUNY_BASE - PUNY_TMIN) * PUNY_TMAX) / 2 do
  begin
    ADelta := ADelta div (PUNY_BASE - PUNY_TMIN);
    Inc(K, PUNY_BASE);
  end;

  Result := K + (PUNY_BASE - PUNY_TMIN + 1) * ADelta div (ADelta + PUNY_SKEW);
end;

class function TACLPunycode.DecodeDigit(ACodePoint: Cardinal): Cardinal;
begin
  if ACodePoint - 48 < 10 then
    Result := ACodePoint - 22
  else
    if ACodePoint - 65 < 26 then
      Result := ACodePoint - 65
    else
      if ACodePoint - 97 < 26 then
        Result := ACodePoint - 97
      else
        Result := PUNY_BASE;
end;

class function TACLPunycode.EncodeDigit(ADigit: Cardinal): Byte;
begin
  Result := ADigit + 22 + 75 * Byte(ADigit < 26);
end;

{ TACLTranslit }

{$IFNDEF UNICODE}
class function TACLTranslit.Decode(const S: string): string;
begin
  Result := acString(Decode(acUString(S)));
end;

class function TACLTranslit.Encode(const S: string): string;
begin
  Result := acString(Encode(acUString(S)));
end;
{$ENDIF}

class function TACLTranslit.Decode(const S: UnicodeString): UnicodeString;
var
  I, ID: Integer;
  IsUpper: Boolean;
  LenS: Integer;

  function FindID(const AStr: UnicodeString): Integer;
  var
    J: Integer;
  begin
    for J := 1 to ColChar do
    begin
    {$IFDEF FPC}
      if Translit[J].Equals(AStr, True) then
    {$ELSE}
      if acSameText(AStr, Translit[J]) then
    {$ENDIF}
        Exit(J);
    end;
    Result := -1;
  end;

begin
  Result := '';
  LenS := Length(S);
  I := 1;
  while I <= LenS do
  begin
    IsUpper := S[I] <> acLowerCase(S[I]);
    ID := -1;

    if I + 2 <= LenS then
    begin
      ID := FindID(S[I] + S[I + 1] + S[I + 2]);
      if ID > 0 then
        Inc(I, 2);
    end;

    if (ID = -1) and (I + 1 <= LenS) then
    begin
      ID := FindID(S[I] + S[I + 1]);
      if ID > 0 then
        Inc(I);
    end;

    if ID = -1 then
      ID := FindID(S[I]);

    if ID <= 0 then
      Result := Result + S[I]
    else
      if IsUpper then
        Result := Result + acUpperCase(RArrayL[ID])
      else
        Result := Result + RArrayL[ID];

    Inc(I);
  end;
end;

class function TACLTranslit.Encode(const S: UnicodeString): UnicodeString;
var
  I: Integer;
  IsUpper: Boolean;
  LenS: Integer;
  P: integer;
  C: WideChar;
begin
  Result := '';
  LenS := Length(S);
  for I := 1 to LenS do
  begin
    C := acLowerCase(S[I]);
    IsUpper := C <> S[I];
    P := acPos(C, RArrayL);
    if P = 0 then
      Result := Result + S[I]
    else if IsUpper then
      Result := Result + acUString(acFirstWordWithCaptialLetter(acString(Translit[p])))
    else
      Result := Result + Translit[p];
  end;
end;

end.
