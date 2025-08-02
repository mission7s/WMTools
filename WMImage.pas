unit WMImage;

{$MINENUMSIZE 4}
{$DEFINE REGISTER_TDPXIMAGE}

interface

uses Windows, Classes, Dialogs, SysUtils, Graphics, Jpeg, WinSock, DateUtils, Consts;

resourcestring
{$IFNDEF REGISTER_TDPXIMAGE}
  SDPXToClipboard	= 'Clipboard operations not supported for DPX objects';
{$ELSE}
  SFailedPaste = 'Failed to store DPX on clipboard';
{$ENDIF}
  SInvalidDpx = 'DPX image is not valid';
  SScanLine = 'Scan line index out of range';
  // File filter name
  SDPXImageFile		= 'DPX Image';
  SUnknownMagicNum = 'Unknown DPX magic number';

  SInvalidElement = 'Element number id not valid';

  SEmptyImage	= 'Image is empty';

const
  // Progress messages
  SProgressLoading	= 'Loading...';
  SProgressSaving	= 'Saving...';
  SProgressConverting	= 'Converting...';
  SProgressRendering	= 'Rendering...';
  SProgressCopying	= 'Copying...';
  SProgressOptimizing	= 'Optimizing...';

  SDPX_MAGIC_NUM = $58504453;
  XPDS_MAGIC_NUM = $53445058;

  MASK: array[0..31] of Cardinal =
  ( $00000000, $00000001, $00000003, $00000007, $0000000f,
    $0000001f, $0000003f, $0000007f, $000000ff, $000001ff,
    $000003ff, $000007ff, $00000fff, $00001fff, $00003fff,
    $00007fff, $0000ffff, $0001ffff, $0003ffff, $0007ffff,
    $000fffff, $001fffff, $003fffff, $007fffff, $00ffffff,
    $01ffffff, $03ffffff, $07ffffff, $0fffffff, $1fffffff,
    $3fffffff, $7fffffff );

{  MASK: array[0..31] of Cardinal =
  ( $00000000, $80000000, $c0000000, $e0000000, $f0000000,
    $f8000000, $fc000000, $fe000000, $ff000000, $ff800000,
    $ffc00000, $ffe00000, $fff00000, $fff80000, $fffc0000,
    $fffe0000, $ffff0000, $ffff8000, $ffffc000, $ffffe000,
    $fffff000, $fffff800, $fffffc00, $fffffe00, $ffffff00,
    $ffffff80, $ffffffc0, $ffffffe0, $fffffff0, $fffffff8,
    $fffffffc, $fffffffe ); }
type
  TEndianType = (etUndefined, etMSBEndian, etLSBEndian);

  TPackingType = (ptPacked, ptFilledA, ptFilledB);

  TPixelType = (
    ptUndefined,
    ptAlpha,
    ptBlack,
    ptBlue,
    ptCMYKA,
    ptCMYK,
    ptCyan,
    ptGrayAlpha,
    ptGray,
    ptGreen,
    ptIndexAlpha,
    ptIndex,
    ptMagenta,
    ptOpacity,
    ptRed,
    ptRGBA,
    ptRGBO,
    ptRGB,
    ptYellow,
    ptGrayPad,  // deprecated
    ptRGBPad
    );

  TColorSpaceType = (
    csUndefined,
    csRGB,
    csGRAY,
    csTransparent,
    csOHTA,
    csLab,
    csXYZ,
    csYCbCr,
    csYCC,
    csYIQ,
    csYPbPr,
    csYUV,
    csCMYK,
    cssRGB,
    csHSB,
    csHSL,
    csHWB,
    csRec601Luma,
    csRec601YCbCr,
    csRec709Luma,
    csRec709YCbCr,
    csLog,
    csCMY
    );

  T4Byte = array [0..3] of Byte;
  T4ByteArray = array [0..$effffff] of T4Byte;
  P4ByteArray = ^T4ByteArray;

  TRGBTripleArray = array [0..0] of TRGBTriple;
  PRGBTripleArray = ^TRGBTripleArray;

  TRGBQuadArray = array [0..0] of TRGBQuad;
  PRGBQuadArray = ^TRGBQuadArray;

  TRGBWord = record
    B: Word;
    G: Word;
    R: Word;
  end;

  TInt64Array = array[0..0] of Int64;
  PInt64Array = ^TInt64Array;

{  T3Word = array [0..3] of Word;
  T6ByteArray = array [0..0] of T6Byte;
  P6ByteArray = ^T6ByteArray; }

  TPixelBufferArray = array [0..0] of Word;
  PPixelBufferArray = ^TPixelBufferArray;

  TBitsPerPixel = (
    bp1Bit = 1,
    bp4Bit = 4,
    bp8Bit = 8,
    bp10Bit = 10,
    bp12Bit = 12,
    bp16Bit = 16,
    bp32Bit = 32,
    bp64Bit = 64
    );

  TColorMetric = (
    cmUserDefined = 0,
    cmPrintingDensity = 1,
    cmLinear = 2,
    cmLogarithmic = 3,
    cmUnspecifiedVideo = 4,
    cmSMTPE_240M = 5,
    cmCCIR709_1= 6,
    cmCCIR601_2_B_G= 7,
    cmCCIR601_2_M = 8,
    cmNTSCCompositeVideo = 9,
    cmPALCompositeVideo = 10,
    cmZLinear = 11,
    cmZHomogeneous = 12
    );

  TComponentType = (
    ctUndefined = 0,
    ctRed = 1,
    ctGreen = 2,
    ctBlue = 3,
    ctAlpha = 4,
    ctLuminance = 6,
    ctChrominance = 7,
    ctDepth = 8,
    ctCompositeVideo = 9,
    ctRGB = 50,
    ctRGBA = 51,
    ctABGR = 52,
    ctCbYCrY422 = 100,
    ctCbYACrYA4224 = 101,
    ctCbYCr444 = 102,
    ctCbYCrA4444 = 103,
    ctUserDef2Element = 150,
    ctUserDef3Element = 151,
    ctUserDef4Element = 152,
    ctUserDef5Element = 153,
    ctUserDef6Element = 154,
    ctUserDef7Element = 155,
    UserDef8Element = 156
    );

  // byte reversed float
  TReserveSingle = record
     case VType: Integer of
        0:(I: Cardinal);
        1:(F: Single);
  end;

  // Image 8 bit <-> 10 bit conversion parameters.
  TByteConversionParameters = record
    Gamma: Single;
    BlackPoint: Integer;
    WhitePoint: Integer;
  end;
  PByteConversionParameters = ^TByteConversionParameters;

  TDpxFileInfo = record
    MagicNum: Cardinal;                             // magic number $53445058 (SDPX) or $58504453 (XPDS)
    Offset: Cardinal;                               // offset to image data in bytes
    Vers: array[0..7] of Char;                      // which header format version is being used (v1.0)
    FileSize: Cardinal;                             // file size in bytes
    DittoKey: Cardinal;                             // read time short cut - 0 = same, 1 = new
    GenHdrSize: Cardinal;                           // generic header length in bytes
    IndHdrSize: Cardinal;                           // industry header length in bytes
    UserDataSize: Cardinal;                         // user-defined data length in bytes
    FileName: array[0..99] of Char;                 // image file name
    CreateDateTime: array[0..23] of Char;           // file creation date, yyyy:mm:dd:hh:mm:ss:LTZ
    Creator: array[0..99] of Char;                  // file creator's name
    Project: array[0..199] of Char;                 // project name
    Copyright: array[0..199] of Char;               // right to use or copyright info
    EncryptKey: Cardinal;                           // encryption key, FFFFFFF = unencrypted
    Reserved: array[0..103] of Char;                // reserved field TBD (need to pad)
  end;
  PDpxFileInfo = ^TDpxFileInfo;

  TDpxElementInfo = record
    DataSign: Cardinal;                             // data sign, 0 = unsigned, 1 = signed
                                                    // "Core set images are unsigned"
    RefLowData: Cardinal;                           // reference low data code value
    RefLowQuantity: Single;                         // reference low quantity represented
    RefHighData: Cardinal;                          // reference high data code value
    RefHighQuantity: Single;                        // reference high quantity represented
    Descriptor: Byte;                               // descriptor for image element
    Transfer: Byte;                                 // transfer characteristics for element
    Colorimetrc: Byte;                              // colormetric specification for element
    BitSize: Byte;                                  // bit size for element
    Packing: Word;                                  // packing for element
    Encoding: Word;                                 // encoding for element
    DataOffset: Cardinal;                           // offset to data of element
    EndOfLinePadding: Cardinal;                     // end of line padding used in element
    EndOfImagePadding: Cardinal;                    // end of image padding used in element
    Description: array[0..31] of Char;              // description of element
  end;
  PDpxElementInfo = ^TDpxElementInfo;

  TDpxImageInfo = record
    Orientation: Word;                              // image orientation
    NumberElements: Word;                           // number of image elements
    PixelsPerLine: Cardinal;                        // or x value
    LinesPerElement: Cardinal;                      // or y value, per element
    Elements: array[0..7] of TDpxElementInfo;       // NOTE THERE ARE EIGHT OF THESE 
    Reserved: array[0..51] of Char;                 // reserved for future use (padding)
  end;
  PDpxImageInfo = ^TDpxImageInfo;

  TDpxOriginationInfo = record
    XOffset: Cardinal;                              // X offset
    YOffset: Cardinal;                              // Y offset
    XCenter: Single;                                // X center
    YCenter: Single;                                // Y center
    XOriginalSize: Cardinal;                        // X original size
    YOriginalSize: Cardinal;                        // Y original size
    FileName: array[0..99] of Char;                 // source image file name
    CreationDateTime: array[0..23] of Char;         // source image creation date and time
    InputDevice: array[0..31] of Char;              // input device name
    InputSerialNumber: array[0..31] of Char;        // input device serial number
    Border: array[0..3] of Word;                    // border validity (XL, XR, YT, YB)
    AspectRatio: array[0..1] of Cardinal;           // pixel aspect ratio (H:V)
    Reserved: array[0..27] of Char;                 // reserved for future use (padding)
  end;
  PDpxOriginationInfo = ^TDpxOriginationInfo;

  TDpxFilmInfo = record
    FilmManufacturerId: array[0..1] of Char;        // film manufacturer ID code (2 digits from film edge code)
    FilmType: array[0..1] of Char;                  // file type (2 digits from film edge code)
    Offset: array[0..1] of Char;                    // offset in perfs (2 digits from film edge code)
    Prefix: array[0..5] of Char;                    // prefix (6 digits from film edge code)
    Count: array[0..3] of Char;                     // count (4 digits from film edge code)
    Format: array[0..31] of Char;                   // format (i.e. academy)
    FramePosition: Cardinal;                        // frame position in sequence
    SequenceLen: Cardinal;                          // sequence length in frames
    HeldCount: Cardinal;                            // held count (1 = default)
    FrameRate: Single;                              // frame rate of original in frames/sec
    ShutterAngle: Single;                           // shutter angle of camera in degrees
    FrameID: array[0..31] of Char;                  // frame identification (i.e. keyframe)
    SlateInfo: array[0..99] of Char;                // slate information
    Reserved: array[0..55] of Char;                 // reserved for future use (padding)
  end;
  PDpxFilmInfo = ^TDpxFilmInfo;

  TDpxTelevisionInfo = record
    TimeCode: Cardinal;                             // SMPTE time code
    UserBits: Cardinal;                             // SMPTE user bits
    Interlace: Byte;                                // interlace ( 0 = noninterlaced, 1 = 2:1 interlace
    FieldNum: Byte;                                 // field number
    VideoSignal: Byte;                              // video signal standard (table 4)
    UnUsed: Byte;                                   // used for byte alignment only
    HorSampleRate: Single;                          // horizontal sampling rate in Hz
    VerSampleRate: Single;                          // vertical sampling rate in Hz
    FrameRate: Single;                              // temporal sampling rate or frame rate in Hz
    TimeOffset: Single;                             // time offset from sync to first pixel
    Gamma: Single;                                  // gamma value
    BlackLevel: Single;                             // black level code value
    BlackGain: Single;                              // black gain
    BreakPoint: Single;                             // breakpoint
    WhiteLevel: Single;                             // reference white level code value
    IntegrationTimes: Single;                       // integration time(s)
    Reserved: array[0..75] of Byte;                 // reserved for future use (padding)
  end;
  PDpxTelevisionInfo = ^TDpxTelevisionInfo;

  TDpxUserDefinedInfo = record
    UserID: array[0..31] of Char;                   // user defined identifacation string
    Data: PByte;                                    // user defined data
  end;
  PDpxUserDefinedInfo = ^TDpxUserDefinedInfo;

  TDpxHeader = record
    FileInfo: TDpxFileInfo;
    ImageInfo: TDpxImageInfo;
    OriginationInfo: TDpxOriginationInfo;
    FilmInfo: TDpxFilmInfo;
    TelevisionInfo: TDpxTelevisionInfo;
    UserDefinedInfo: TDpxUserDefinedInfo;
  end;
  PDpxHeader = ^TDpxHeader;

{  TBitmapImage = class(TSharedImage)
  private
    FHandle: HBITMAP;     // DDB or DIB handle, used for drawing
    FMaskHandle: HBITMAP; // DDB handle
    FPalette: HPALETTE;
    FDIBHandle: HBITMAP;  // DIB handle corresponding to TDIBSection
    FDIB: TDIBSection;
    FSaveStream: TMemoryStream; // Save original RLE stream until image is modified
    FOS2Format: Boolean;  // Write BMP file header, color table in OS/2 format
    FHalftone: Boolean;   // FPalette is halftone; don't write to file
  protected
    procedure FreeHandle; override;
  public
    destructor Destroy; override;
  end; }

  TWMImage = class;
//  TWMSubImage = class;

  TWMImageItem = class(TPersistent)
  private
    FWMImage: TWMImage;
  protected
  public
    constructor Create(AWMImage: TWMImage); virtual;

    procedure SaveToStream(Stream: TStream); virtual; abstract;
    procedure LoadFromStream(Stream: TStream); virtual; abstract;
    procedure SaveToFile(const Filename: string); virtual;
    procedure LoadFromFile(const Filename: string); virtual;
    property Image: TWMImage read FWMImage;
  end;

  TWMImageList = class(TPersistent)
  private
    FItems: TList;
    FImage: TWMImage;
  protected
    function GetItem(AIndex: Integer): TWMImageItem;
    procedure SetItem(AIndex: Integer; AItem: TWMImageItem);
    function GetCount: Integer;
  public
    constructor Create(AImage: TWMImage);
    destructor Destroy; override;

    function Add(AItem: TWMImageItem): Integer;
    procedure Clear;
    procedure Delete(AIndex: Integer);
    procedure Exchange(AIndex1, AIndex2: Integer);
    function First: TWMImageItem;
    function IndexOf(AItem: TWMImageItem): Integer;
    procedure Insert(AIndex: Integer; AItem: TWMImageItem);
    function Last: TWMImageItem;
    procedure Move(ACurIndex, ANewIndex: Integer);
    function Remove(AItem: TWMImageItem): Integer;
    procedure SaveToStream(AStream: TStream); virtual;
    procedure LoadFromStream(AStream: TStream; AParent: TObject); virtual; abstract;

    property Items[Index: Integer]: TWMImageItem read GetItem write SetItem; default;
    property Count: Integer read GetCount;
    property List: TList read FItems;
    property Image: TWMImage read FImage;
  end;

  TWMSubImage = class(TWMImageItem)
  private
    FBitmap: TBitmap;
    FMask: HBitmap;
    FNeedMask: Boolean;
    FLocalPalette: HPalette;
    FData: Pointer;
    FDataSize: Integer;
    FTransparent: Boolean;

    FEndianType: TEndianType;
    FPackingType: TPackingType;
    FBitsPerPixel: TBitsPerPixel;
    FComponentType: TComponentType;
    FSamplesPerPixel: Word;
    FPixelType: TPixelType;
    FColorSpaceType: TColorSpaceType;

{    FPixelData: Pointer;
    FPixelDataSize: Integer;
    FPixelLineSize: Cardinal;

    FData: Pointer;
    FDataSize: Integer; }
    FDataLineSize: Cardinal;

    FWidth: Integer;
    FHeight: Integer;

    procedure SetWidth(Value: Integer);
    procedure SetHeight(Value: Integer);

    procedure Compress(AStream: TStream);
    procedure Decompress(AStream: TStream);
  protected
    function GetBitsPerPixel: TBitsPerPixel;
    procedure AssignTo(ADest: TPersistent); override;
    function DoGetBitmap: TBitmap;
    function DoGetDitherBitmap: TBitmap;
    function GetBitmap: TBitmap;
    procedure SetBitmap(Value: TBitmap);
    procedure FreeMask;
    function GetEmpty: Boolean;
    function GetPalette: HPalette;
    procedure SetPalette(Value: HPalette);
    function GetPixel(AX, AY: Integer): BYTE;
    function GetScanline(ARow: Integer): Pointer;
    procedure NewBitmap;
    procedure FreeBitmap;
    procedure NewImage;
    procedure FreeImage;
    procedure NeedImage;
    function HasMask: Boolean;
    function GetHasBitmap: Boolean;
    procedure SetHasBitmap(Value: Boolean);
  public
    constructor Create(AWMImage: TWMImage); override;
    destructor Destroy; override;
    procedure Clear;
    procedure SaveToStream(AStream: TStream); override;
    procedure LoadFromStream(AStream: TStream); override;
    procedure Assign(ASource: TPersistent); override;
    procedure Draw(ACanvas: TCanvas; const ARect: TRect; ATransparent, ATile: Boolean);
    procedure StretchDraw(ACanvas: TCanvas; const ARect: TRect; ATransparent, ATile: Boolean);
    procedure Crop;
    procedure Merge(APrevious: TWMSubImage);
    property Width: Integer read FWidth write SetWidth;
    property Height: Integer read FHeight write SetHeight;
    property HasBitmap: Boolean read GetHasBitmap write SetHasBitmap;
    property Data: Pointer read FData;
    property DataSize: Integer read FDataSize;
    property BitsPerPixel: TBitsPerPixel read GetBitsPerPixel;
    property Bitmap: TBitmap read GetBitmap write SetBitmap;
    property Mask: HBitmap read FMask;
    property Palette: HPalette read GetPalette write SetPalette;
    property Empty: Boolean read GetEmpty;
    property Transparent: Boolean read FTransparent;
    property Pixels[AX, AY: Integer]: Byte read GetPixel;
    property Scanline[ARow: Integer]: Pointer read GetScanline;
  end;

  TWMImage = class(TGraphic)
  private
    FBitmap: TBitmap;
    FHeader: TDpxHeader;
    FIsImageInfo: Boolean;
    FIsOriginationInfo: Boolean;
    FIsFilmInfo: Boolean;
    FIsTelevisionInfo: Boolean;
    FIsUserDefinedInfo: Boolean;

    FEndianType: TEndianType;
    FPackingType: TPackingType;
    FBitsPerPixel: TBitsPerPixel;
    FComponentType: TComponentType;
    FSamplesPerPixel: Word;
    FPixelType: TPixelType;
    FColorSpaceType: TColorSpaceType;


    FBmpLineSize: Integer;
    FBmpData: Pointer;
    FBmpDataSize: Integer;

    FPixelData: Pointer;
    FPixelDataSize: Integer;
    FPixelLineSize: Cardinal;

    FData: Pointer;
    FDataSize: Integer;
    FDataLineSize: Cardinal;

    FIsDrawing: Boolean;

    FImages		: TWMImageList;

    function GetScanline(ARow: Integer): Pointer;

    function GetBitsPerPixel: TBitsPerPixel;
    function GetPackingType: TPackingType;
    function GetSamplesPerPixel: Word;

    procedure SetBitsPerPixel(Value: TBitsPerPixel);
    procedure SetEndianType(Value: TEndianType);
    procedure SetPackingType(Value: TPackingType);
    procedure SetSamplesPerPixel(Value: Word);

    procedure ReadStream(AStream: TStream; ASize: Longint);
    procedure ReadHeader(AStream: TStream; AMagicNum: Cardinal);
    procedure Decode(AStream: TStream; AOffSet: Cardinal);

    procedure GrayFill1Bit;
    procedure GrayFill4Bit;
    procedure GrayFill8Bit;
    procedure GrayFill10Bit;

    procedure RGBFill8Bit;
    procedure RGBFill10Bit;
    procedure RGBFill12Bit;
    procedure RGBFill16Bit;
    procedure RGBFill32Bit;
    procedure RGBFill64Bit;
    procedure WriteStream(AStream: TStream; AWriteSize: Boolean);
    procedure WriteHeader(AStream: TStream);
  protected
    // pnm, tiff only
    FMinIsWhite: Boolean;
    FElementNumber: Integer;


    procedure Changed(Sender: TObject); override;
//    function GetEmpty: Boolean; override;
    function GetHeight: Integer; override;
//    function GetPalette: HPALETTE; override;
    function GetWidth: Integer; override;

    function GetEmpty: Boolean; override;

    function GetElementNumber: Integer;

    procedure Draw(ACanvas: TCanvas; const Rect: TRect); override;
    function Equals(Graphic: TGraphic): Boolean; override;

    function GetDoDither: boolean;

    procedure AssignTo(Dest: TPersistent); override;
    procedure ReadData(AStream: TStream); override;
    procedure SetHeight(Value: Integer); override;
//    procedure SetPalette(Value: HPALETTE); override;
    procedure SetWidth(Value: Integer); override;
    procedure SetElementNumber(Value: Integer);
    procedure WriteData(AStream: TStream); override;

    procedure NewBitmap;
    procedure FreeBitmap;

    procedure NewImage;
    property SamplesPerPixel: Word read GetSamplesPerPixel write SetSamplesPerPixel;

    property DoDither: boolean read GetDoDither;
  public
    constructor Create; override;
    destructor Destroy; override;
//    procedure Assign(Source: TPersistent); override;
    procedure FreeImage;

    procedure Assign(Source: TPersistent); override;

    procedure LoadFromClipboardFormat(AFormat: Word; AData: THandle;
      APalette: HPALETTE); override;
    procedure LoadFromStream(AStream: TStream); override;

    procedure SaveToStream(AStream: TStream); override;

    property BitsPerPixel: TBitsPerPixel read GetBitsPerPixel write SetBitsPerPixel;
    property Data: Pointer read FData;
    property DataSize: integer read FDataSize;
    property EndianType: TEndianType read FEndianType write SetEndianType;

    property Empty: boolean read GetEmpty;
    property Header: TDpxHeader read FHeader;
    property PackingType: TPackingType read GetPackingType write SetPackingType;
    property ScanLine[Row: Integer]: Pointer read GetScanLine;

    property Bitmap: TBitmap read FBitmap;

    property Images: TWMImageList read FImages;

    property IsImageInfo: Boolean read FIsImageInfo;
    property IsOriginationInfo: Boolean read FIsOriginationInfo;
    property IsFilmInfo: Boolean read FIsFilmInfo;
    property IsTelevisionInfo: Boolean read FIsTelevisionInfo;
    property IsUserDefinedInfo: Boolean read FIsUserDefinedInfo;
  end;

var
  CF_DPX: WORD;

implementation

{ Exception routines }

procedure InvalidOperation(Str: PResStringRec);
begin
  raise EInvalidGraphicOperation.CreateRes(Str);
end;

procedure InvalidDpx;
begin
  raise EInvalidGraphic.CreateRes(@SInvalidDpx);
end;

// byte reversed single
function htonf(F: Single): Single;
var
  R: TReserveSingle;
begin
  R.F := F;
  R.I := htonl(R.I);
  Result := R.F;
end;

function ntohf(F: Single): Single;
var
  R: TReserveSingle;
begin
  R.F := F;
  R.I := ntohl(R.I);
  Result := R.F;
end;

function ReadShortValue(AEndianType: TEndianType; AValue: Word): Word;
begin
  case AEndianType of
    etMSBEndian: Result := ntohs(AVAlue);
    etLSBEndian: Result := AValue;
    else Result := 0;
  end;
end;

function ReadLongValue(AEndianType: TEndianType; AValue: Cardinal): Cardinal;
begin
  case AEndianType of
    etMSBEndian: Result := ntohl(AVAlue);
    etLSBEndian: Result := AValue;
    else Result := 0;
  end;
end;

function ReadSingleValue(AEndianType: TEndianType; AValue: Single): Single;
begin
  case AEndianType of
    etMSBEndian: Result := ntohf(AVAlue);
    etLSBEndian: Result := AValue;
    else Result := 0;
  end;
end;

function WriteShortValue(AEndianType: TEndianType; AValue: Word): Word;
begin
  case AEndianType of
    etMSBEndian: Result := htons(AVAlue);
    etLSBEndian: Result := AValue;
    else Result := 0;
  end;
end;

function WriteLongValue(AEndianType: TEndianType; AValue: Cardinal): Cardinal;
begin
  case AEndianType of
    etMSBEndian: Result := htonl(AVAlue);
    etLSBEndian: Result := AValue;
    else Result := 0;
  end;
end;

function WriteSingleValue(AEndianType: TEndianType; AValue: Single): Single;
begin
  case AEndianType of
    etMSBEndian: Result := htonf(AVAlue);
    etLSBEndian: Result := AValue;
    else Result := 0;
  end;
end;

function BytesPerDpxLine(APixelsPerLine, ASamplesPerPixel: Cardinal; ABitsPerPixel: TBitsPerPixel; APackingType: TPackingType): Integer;
begin
  case ABitsPerPixel of
    bp1Bit: Result := 4 * (((ASamplesPerPixel * APixelsPerLine * Integer(ABitsPerPixel)) + 31) div 32);
    bp8Bit: Result := 4 * (((ASamplesPerPixel * APixelsPerLine * Integer(ABitsPerPixel)) + 31) div 32);
    bp10Bit:
      case APackingType of
        ptPacked: Result := Round((ASamplesPerPixel * Integer(ABitsPerPixel) / 32 * APixelsPerLine) + 0.5) * 32 div 8;
//        else Result := ((((ASamplesPerPixel * Integer(ABitsPerPixel)) + 31) and not 31) * APixelsPerLine) div 8;
        else Result := 4 * Round(((Round(32 * (ASamplesPerPixel * APixelsPerLine) / 3 + 0.5) + 31) / 32) + 0.5);
//        else Result := 4*(((size_t) (32*((samples_per_pixel*columns)/3))+31)/32);
      end;
    bp12Bit:
      case APackingType of
        ptPacked: Result := Round((ASamplesPerPixel * Integer(ABitsPerPixel) / 32 * APixelsPerLine) + 0.5) * 32 div 8;
        else Result := 2 * (((16 * ASamplesPerPixel * APixelsPerLine) + 15) div 16);
      end;
    bp16Bit: Result := 2 * (((ASamplesPerPixel * APixelsPerLine * Integer(ABitsPerPixel)) + 8) div 16);
    bp32Bit: Result := 4 * (((ASamplesPerPixel * APixelsPerLine * Integer(ABitsPerPixel)) + 31) div 32);
    bp64Bit: Result := 8 * (((ASamplesPerPixel * APixelsPerLine * Integer(ABitsPerPixel)) + 63) div 64);
  end;
//  ShowMessage(IntToStr(Result));
end;

function BytesPerPixelLine(APixelsPerLine, ASamplesPerPixel: Cardinal; ABitsPerPixel: TBitsPerPixel): Integer;
var
  SampleSize: Integer;
begin
  case ABitsPerPixel of
    bp1Bit,
    bp8Bit: SampleSize := 8;
    bp10Bit,
    bp12Bit,
    bp16Bit: SampleSize := 16;
    bp32Bit: SampleSize := 32;
    bp64Bit: SampleSize := 64;
  end;

  Result := ((ASamplesPerPixel * SampleSize) * APixelsPerLine) div 8;
end;

function BytesPerScanline(APixelsPerScanline, ABitsPerPixel, AAlignment: Longint): Longint;
begin
  // Packed
  Dec(AAlignment);
  Result := ((APixelsPerScanline * ABitsPerPixel) + AAlignment) and not AAlignment;
  Result := Result div 8;
//  ShowMessage(IntToStr(Result));
end;

procedure GetBitmapInfoHeader(Bitmap: HBITMAP; var Info: TBitmapInfoHeader;
  PixelFormat: TPixelFormat);
// From graphics.pas, "optimized" for our use
var
  DIB		: TDIBSection;
  Bytes		: Integer;
begin
  DIB.dsbmih.biSize := 0;
  Bytes := GetObject(Bitmap, SizeOf(DIB), @DIB);
  if (Bytes = 0) then InvalidOperation(@SInvalidBitmap);

  if (Bytes >= (sizeof(DIB.dsbm) + sizeof(DIB.dsbmih))) and
    (DIB.dsbmih.biSize >= sizeof(DIB.dsbmih)) then
    Info := DIB.dsbmih
  else
  begin
    FillChar(Info, sizeof(Info), 0);
    with Info, DIB.dsbm do
    begin
      biSize := SizeOf(Info);
      biWidth := bmWidth;
      biHeight := bmHeight;
    end;
  end;
  case PixelFormat of
    pf1bit: Info.biBitCount := 1;
    pf4bit: Info.biBitCount := 4;
    pf8bit: Info.biBitCount := 8;
    pf24bit: Info.biBitCount := 24;
  else
    InvalidOperation(@SInvalidPixelFormat);
    // Info.biBitCount := DIB.dsbm.bmBitsPixel * DIB.dsbm.bmPlanes;
  end;
  Info.biPlanes := 1;
  Info.biCompression := BI_RGB; // Always return data in RGB format
  Info.biSizeImage := BytesPerScanline(Info.biWidth, Info.biBitCount, 32) * Cardinal(Abs(Info.biHeight));
end;

////////////////////////////////////////////////////////////////////////////////
//
//			Utilities
//
////////////////////////////////////////////////////////////////////////////////
//: Creates a 216 color uniform non-dithering Netscape palette.
function WebPalette: HPalette;
type
  TLogWebPalette	= packed record
    palVersion		: word;
    palNumEntries	: word;
    PalEntries		: array[0..5,0..5,0..5] of TPaletteEntry;
  end;
var
  r, g, b		: byte;
  LogWebPalette		: TLogWebPalette;
  LogPalette		: TLogpalette absolute LogWebPalette; // Stupid typecast
begin
  with LogWebPalette do
  begin
    palVersion:= $0300;
    palNumEntries:= 216;
    for r:=0 to 5 do
      for g:=0 to 5 do
        for b:=0 to 5 do
        begin
          with PalEntries[r,g,b] do
          begin
            peRed := 51 * r;
            peGreen := 51 * g;
            peBlue := 51 * b;
            peFlags := 0;
          end;
        end;
  end;
  Result := CreatePalette(Logpalette);
end;

{ TWMImageItem}

constructor TWMImageItem.Create(AWMImage: TWMImage);
begin
  inherited Create;
  FWMImage := AWMImage;
end;

procedure TWMImageItem.LoadFromFile(const Filename: String);
var
  Stream: TStream;
begin
  Stream := TFileStream.Create(Filename, fmOpenRead or fmShareDenyWrite);
  try
    LoadFromStream(Stream);
  finally
    Stream.Free;
  end;
end;

procedure TWMImageItem.SaveToFile(const Filename: String);
var
  Stream: TStream;
begin
  Stream := TFileStream.Create(FileName, fmCreate);
  try
    SaveToStream(Stream);
  finally
    Stream.Free;
  end;
end;

{ TWMImageList }

constructor TWMImageList.Create(AImage: TWMImage);
begin
  inherited Create;
  FImage := AImage;
  FItems := TList.Create;
end;

destructor TWMImageList.Destroy;
begin
  Clear;
  FItems.Free;
  inherited Destroy;
end;

function TWMImageList.GetItem(AIndex: Integer): TWMImageItem;
begin
  Result := TWMImageItem(FItems[AIndex]);
end;

procedure TWMImageList.SetItem(AIndex: Integer; AItem: TWMImageItem);
begin
  FItems[AIndex] := AItem;
end;

function TWMImageList.GetCount: Integer;
begin
  Result := FItems.Count;
end;

function TWMImageList.Add(AItem: TWMImageItem): Integer;
begin
  Result := FItems.Add(AItem);
end;

procedure TWMImageList.Clear;
begin
  while (FItems.Count > 0) do
    Delete(0);
end;

procedure TWMImageList.Delete(AIndex: Integer);
var
  Item: TWMImageItem;
begin
  Item := TWMImageItem(FItems[AIndex]);
  // Delete before item is destroyed to avoid recursion
  FItems.Delete(AIndex);
  Item.Free;
end;

procedure TWMImageList.Exchange(AIndex1, AIndex2: Integer);
begin
  FItems.Exchange(AIndex1, AIndex2);
end;

function TWMImageList.First: TWMImageItem;
begin
  Result := TWMImageItem(FItems.First);
end;

function TWMImageList.IndexOf(AItem: TWMImageItem): Integer;
begin
  Result := FItems.IndexOf(AItem);
end;

procedure TWMImageList.Insert(AIndex: Integer; AItem: TWMImageItem);
begin
  FItems.Insert(AIndex, AItem);
end;

function TWMImageList.Last: TWMImageItem;
begin
  Result := TWMImageItem(FItems.Last);
end;

procedure TWMImageList.Move(ACurIndex, ANewIndex: Integer);
begin
  FItems.Move(ACurIndex, ANewIndex);
end;

function TWMImageList.Remove(AItem: TWMImageItem): Integer;
begin
  // Note: TGIFList.Remove must not destroy item
  Result := FItems.Remove(AItem);
end;

procedure TWMImageList.SaveToStream(AStream: TStream);
var
  I: Integer;
begin
  for I := 0 to FItems.Count - 1 do
    TWMImageItem(FItems[i]).SaveToStream(AStream);
end;

{ TWMSubImage }

constructor TWMSubImage.Create(AWMImage: TWMImage);
begin
  inherited Create(AWMImage);
  FBitmap := nil;
  FMask := 0;
  FNeedMask := True;
  FData := nil;
  FDataSize := 0;
  FTransparent := False;
  // Remember to synchronize with TWMSubImage.Clear
end;

destructor TWMSubImage.Destroy;
begin
  if (FWMImage <> nil) then FWMImage.Images.Remove(self);
  Clear;
  if (FLocalPalette <> 0) then DeleteObject(FLocalPalette);
  inherited Destroy;
end;

procedure TWMSubImage.Clear;
begin
  FreeImage;
  Height := 0;
  Width := 0;
  FTransparent := False;
  FreeBitmap;
  FreeMask;
  // Remember to synchronize with TWMSubImage.Create
end;

procedure TWMSubImage.SetWidth(Value: Integer);
begin
  if FWidth <> Value then
  begin
    FWidth := Value;
    // Image redraw
  end;
end;

procedure TWMSubImage.SetHeight(Value: Integer);
begin
  if FHeight <> Value then
  begin
    FHeight := Value;
    // Image redraw
  end;
end;

function TWMSubImage.GetEmpty: Boolean;
begin
  Result := ((FData = nil) or (FDataSize = 0) or (Height = 0) or (Width = 0));
end;

function TWMSubImage.GetPalette: HPalette;
begin
  if (FBitmap <> nil) and (FBitmap.Palette <> 0) then
    // Use bitmaps own palette if possible
    Result := FBitmap.Palette
  else if (FLocalPalette <> 0) then
    // Or a previously exported local palette
    Result := FLocalPalette
  else if (Image.DoDither) then
  begin
    // or create a new dither palette
    FLocalPalette := WebPalette;
    Result := FLocalPalette;
  end
  else
    // Use global palette if everything else fails
    Result := Image.Palette;
end;

procedure TWMSubImage.SetPalette(Value: HPalette);
var
  NeedNewBitmap		: boolean;
begin
  if (Value <> FLocalPalette) then
  begin
    // Zap old palette
    if (FLocalPalette <> 0) then
      DeleteObject(FLocalPalette);
    // Zap bitmap unless new palette is same as bitmaps own
    NeedNewBitmap := (FBitmap <> nil) and (Value <> FBitmap.Palette);

    // Use new palette
    FLocalPalette := Value;
    if (NeedNewBitmap) then
    begin
      // Need to create new bitmap and repaint
      FreeBitmap;
      Image.PaletteModified := True;
      Image.Changed(Self);
    end;
  end;
end;

procedure TWMSubImage.NeedImage;
begin
  if (FData = nil) then NewImage;
  if (FDataSize = 0) then InvalidOperation(@SEmptyImage);
end;

procedure TWMSubImage.NewImage;
var
  NewSize: LongInt;
begin
  FreeImage;
  NewSize := Height * Width;
  if (NewSize <> 0) then
  begin
    GetMem(FData, NewSize);
    FillChar(FData^, NewSize, 0);
  end
  else
    FData := nil;
  FDataSize := NewSize;
end;

procedure TWMSubImage.FreeImage;
begin
  if (FData <> nil) then FreeMem(FData);
  FDataSize := 0;
  FData := nil;
end;

function TWMSubImage.GetHasBitmap: boolean;
begin
  Result := (FBitmap <> nil);
end;

procedure TWMSubImage.SetHasBitmap(Value: boolean);
begin
  if (Value <> (FBitmap <> nil)) then
  begin
    if (Value) then
      Bitmap // Referencing Bitmap will automatically create it
    else
      FreeBitmap;
  end;
end;

procedure TWMSubImage.NewBitmap;
begin
  FreeBitmap;
  FBitmap := TBitmap.Create;
end;

procedure TWMSubImage.FreeBitmap;
begin
  if (FBitmap <> nil) then
  begin
    FBitmap.Free;
    FBitmap := nil;
  end;
end;

procedure TWMSubImage.FreeMask;
begin
  if (FMask <> 0) then
  begin
    DeleteObject(FMask);
    FMask := 0;
  end;
  FNeedMask := True;
end;

function TWMSubImage.HasMask: boolean;
begin
  if (FNeedMask) and (Transparent) then
  begin
    // Zap old bitmap
    FreeBitmap;
    // Create new bitmap and mask
    GetBitmap;
  end;
  Result := (FMask <> 0);
end;

function TWMSubImage.GetBitmap: TBitmap;
begin
  Result := FBitmap;
end;

procedure TWMSubImage.SetBitmap(Value: TBitmap);
begin
  if (Value <> nil) then Assign(Value);
end;

function TWMSubImage.GetBitsPerPixel: TBitsPerPixel;
begin
  Result := FBitsPerPixel;
end;

function TWMSubImage.GetPixel(AX, AY: Integer): Byte;
begin
  if (AX < 0) or (AY > Width-1) then
    InvalidOperation(@SBadPixelCoordinates);
  Result := Byte(PChar(LongInt(Scanline[AY]) + X)^);
end;

function TWMSubImage.GetScanline(y: integer): pointer;
begin
  if (y < 0) or (y > Height-1) then
    Error(sBadPixelCoordinates);
  NeedImage;
  Result := pointer(longInt(FData) + y * Width);
end;

procedure TWMSubImage.Prepare;
var
  Pack			: BYTE;
begin
  Pack := FImageDescriptor.PackedFields;
  if (ColorMap.Count > 0) then
  begin
    Pack := idLocalColorTable;
    if (ColorMap.Optimized) then
      Pack := Pack OR idSort;
    Pack := (Pack AND NOT(idColorTableSize)) OR (ColorResolution AND idColorTableSize);
  end else
    Pack := Pack AND NOT(idLocalColorTable OR idSort OR idColorTableSize);
  FImageDescriptor.PackedFields := Pack;
end;

procedure TWMSubImage.SaveToStream(Stream: TStream);
begin
  FExtensions.SaveToStream(Stream);
  if (Empty) then
    exit;
  Prepare;
  Stream.Write(FImageDescriptor, sizeof(TImageDescriptor));
  ColorMap.SaveToStream(Stream);
  Compress(Stream);
end;

procedure TWMSubImage.LoadFromStream(Stream: TStream);
var
  ColorCount		: integer;
  b			: BYTE;
begin
  Clear;
  FExtensions.LoadFromStream(Stream, self);
  // Check for extension without image
  if (Stream.Read(b, 1) <> 1) then
    exit;
  Stream.Seek(-1, soFromCurrent);
  if (b = bsTrailer) or (b = 0) then
    exit;

  ReadCheck(Stream, FImageDescriptor, sizeof(TImageDescriptor));

  // From Mozilla source:
  // Work around more broken GIF files that have zero image
  // width or height
  if (FImageDescriptor.Height = 0) or (FImageDescriptor.Width = 0) then
  begin
    FImageDescriptor.Height := Image.Height;
    FImageDescriptor.Width := Image.Width;
    Warning(gsWarning, sScreenSizeExceeded);
  end;

  if (FImageDescriptor.PackedFields AND idLocalColorTable = idLocalColorTable) then
  begin
    ColorCount := 2 SHL (FImageDescriptor.PackedFields AND idColorTableSize);
    if (ColorCount < 2) or (ColorCount > 256) then
      Error(sImageBadColorSize);
    ColorMap.LoadFromStream(Stream, ColorCount);
  end;

  Decompress(Stream);

  // On-load rendering
  if (GIFImageRenderOnLoad) then
    // Touch bitmap to force frame to be rendered
    Bitmap;
end;

procedure TWMSubImage.AssignTo(Dest: TPersistent);
begin
  if (Dest is TBitmap) then
    Dest.Assign(Bitmap)
  else
    inherited AssignTo(Dest);
end;

procedure TWMSubImage.Assign(Source: TPersistent);
var
  MemoryStream		: TMemoryStream;
  i			: integer;
  PixelFormat		: TPixelFormat;
  DIBSource		: TDIB;
  ABitmap		: TBitmap;

  procedure Import8Bit(Dest: PChar);
  var
    y			: integer;
  begin
    // Copy colormap
{$ifdef VER10_PLUS}
    if (FBitmap.HandleType = bmDIB) then
      FColorMap.ImportDIBColors(FBitmap.Canvas.Handle)
    else
{$ENDIF}
      FColorMap.ImportPalette(FBitmap.Palette);
    // Copy pixels
    for y := 0 to Height-1 do
    begin
      if ((y AND $1F) = 0) then
        Image.Progress(Self, psRunning, MulDiv(y, 100, Height), False, Rect(0,0,0,0), sProgressConverting);
      Move(DIBSource.Scanline[y]^, Dest^, Width);
      inc(Dest, Width);
    end;
  end;

  procedure Import4Bit(Dest: PChar);
  var
    x, y		: integer;
    Scanline		: PChar;
  begin
    // Copy colormap
    FColorMap.ImportPalette(FBitmap.Palette);
    // Copy pixels
    for y := 0 to Height-1 do
    begin
      if ((y AND $1F) = 0) then
        Image.Progress(Self, psRunning, MulDiv(y, 100, Height), False, Rect(0,0,0,0), sProgressConverting);
      ScanLine := DIBSource.Scanline[y];
      for x := 0 to Width-1 do
      begin
        if (x AND $01 = 0) then
          Dest^ := chr(ord(ScanLine^) SHR 4)
        else
        begin
          Dest^ := chr(ord(ScanLine^) AND $0F);
          inc(ScanLine);
        end;
        inc(Dest);
      end;
    end;
  end;

  procedure Import1Bit(Dest: PChar);
  var
    x, y		: integer;
    Scanline		: PChar;
    Bit			: integer;
    Byte		: integer;
  begin
    // Copy colormap
    FColorMap.ImportPalette(FBitmap.Palette);
    // Copy pixels
    for y := 0 to Height-1 do
    begin
      if ((y AND $1F) = 0) then
        Image.Progress(Self, psRunning, MulDiv(y, 100, Height), False, Rect(0,0,0,0), sProgressConverting);
      ScanLine := DIBSource.Scanline[y];
      x := Width;
      Bit := 0;
      Byte := 0; // To avoid compiler warning
      while (x > 0) do
      begin
        if (Bit = 0) then
        begin
          Bit := 8;
          Byte := ord(ScanLine^);
          inc(Scanline);
        end;
        Dest^ := chr((Byte AND $80) SHR 7);
        Byte := Byte SHL 1;
        inc(Dest);
        dec(Bit);
        dec(x);
      end;
    end;
  end;

  procedure Import24Bit(Dest: PChar);
  type
    TCacheEntry = record
      Color		: TColor;
      Index		: integer;
    end;
  const
    // Size of palette cache. Must be 2^n.
    // The cache holds the palette index of the last "CacheSize" colors
    // processed. Hopefully the cache can speed things up a bit... Initial
    // testing shows that this is indeed the case at least for non-dithered
    // bitmaps.
    // All the same, a small hash table would probably be much better.
    CacheSize		= 8;
  var
    i			: integer;
    Cache		: array[0..CacheSize-1] of TCacheEntry;
    LastEntry		: integer;
    Scanline		: PRGBTriple;
    Pixel		: TColor;
    RGBTriple		: TRGBTriple absolute Pixel;
    x, y		: integer;
    ColorMap		: PColorMap;
    t			: byte;
  label
    NextPixel;
  begin
    for i := 0 to CacheSize-1 do
      Cache[i].Index := -1;
    LastEntry := 0;

    // Copy all pixels and build colormap
    for y := 0 to Height-1 do
    begin
      if ((y AND $1F) = 0) then
        Image.Progress(Self, psRunning, MulDiv(y, 100, Height), False, Rect(0,0,0,0), sProgressConverting);
      ScanLine := DIBSource.Scanline[y];
      for x := 0 to Width-1 do
      begin
        Pixel := 0;
        RGBTriple := Scanline^;
        // Scan cache for color from most recently processed color to last
        // recently processed. This is done because TColorMap.AddUnique is very slow.
        i := LastEntry;
        repeat
          if (Cache[i].Index = -1) then
            break;
          if (Cache[i].Color = Pixel) then
          begin
            Dest^ := chr(Cache[i].Index);
            LastEntry := i;
            goto NextPixel;
          end;
          if (i = 0) then
            i := CacheSize-1
          else
            dec(i);
        until (i = LastEntry);
        // Color not found in cache, do it the slow way instead
        Dest^ := chr(FColorMap.AddUnique(Pixel));
        // Add color and index to cache
        LastEntry := (LastEntry + 1) AND (CacheSize-1);
        Cache[LastEntry].Color := Pixel;
        Cache[LastEntry].Index := ord(Dest^);

        NextPixel:
        Inc(Dest);
        Inc(Scanline);
      end;
    end;
    // Convert colors in colormap from BGR to RGB
    ColorMap := FColorMap.Data;
    i := FColorMap.Count;
    while (i > 0) do
    begin
      t := ColorMap^[0].Red;
      ColorMap^[0].Red := ColorMap^[0].Blue;
      ColorMap^[0].Blue := t;
      inc(integer(ColorMap), sizeof(TGIFColor));
      dec(i);
    end;
  end;

  procedure ImportViaDraw(ABitmap: TBitmap; Graphic: TGraphic);
  begin
    ABitmap.Height := Graphic.Height;
    ABitmap.Width := Graphic.Width;

    // Note: Disable the call to SafeSetPixelFormat below to import
    // in max number of colors with the risk of having to use
    // TCanvas.Pixels to do it (very slow).

    // Make things a little easier for TWMSubImage.Assign by converting
    // pfDevice to a more import friendly format
{$ifdef SLOW_BUT_SAFE}
    SafeSetPixelFormat(ABitmap, pf8bit);
{$else}
{$ifndef VER9x}
    SetPixelFormat(ABitmap, pf24bit);
{$endif}
{$endif}
    ABitmap.Canvas.Draw(0, 0, Graphic);
  end;

  procedure AddMask(Mask: TBitmap);
  var
    DIBReader		: TDIBReader;
    TransparentIndex	: integer;
    i			,
    j			: integer;
    GIFPixel		,
    MaskPixel		: PChar;
    WasTransparent	: boolean;
    GCE			: TGIFGraphicControlExtension;
  begin
    // Optimize colormap to make room for transparent color
    ColorMap.Optimize;
    // Can't make transparent if no color or colormap full
    if (ColorMap.Count = 0) or (ColorMap.Count = 256) then
      exit;

    // Add the transparent color to the color map
    TransparentIndex := ColorMap.Add(TColor(0));
    WasTransparent := False;

    DIBReader := TDIBReader.Create(Mask, pf8bit);
    try
      for i := 0 to Height-1 do
      begin
        MaskPixel := DIBReader.Scanline[i];
        GIFPixel := Scanline[i];
        for j := 0 to Width-1 do
        begin
          // Change all unmasked pixels to transparent
          if (MaskPixel^ <> #0) then
          begin
            GIFPixel^ := chr(TransparentIndex);
            WasTransparent := True;
          end;
          inc(MaskPixel);
          inc(GIFPixel);
        end;
      end;
    finally
      DIBReader.Free;
    end;

    // Add a Graphic Control Extension if any part of the mask was transparent
    if (WasTransparent) then
    begin
      GCE := TGIFGraphicControlExtension.Create(self);
      GCE.Transparent := True;
      GCE.TransparentColorIndex := TransparentIndex;
      Extensions.Add(GCE);
    end else
      // Otherwise removed the transparency color since it wasn't used
      ColorMap.Delete(TransparentIndex);
  end;

  procedure AddMaskOnly(hMask: hBitmap);
  var
    Mask		: TBitmap;
  begin
    if (hMask = 0) then
      exit;

    // Encapsulate the mask
    Mask := TBitmap.Create;
    try
      Mask.Handle := hMask;
      AddMask(Mask);
    finally
      Mask.ReleaseHandle;
      Mask.Free;
    end;
  end;

  procedure AddIconMask(Icon: TIcon);
  var
    IconInfo		: TIconInfo;
  begin
    if (not GetIconInfo(Icon.Handle, IconInfo)) then
      exit;

    // Extract the icon mask
    AddMaskOnly(IconInfo.hbmMask);
  end;

  procedure AddMetafileMask(Metafile: TMetaFile);
  var
    Mask1		,
    Mask2		: TBitmap;

    procedure DrawMetafile(ABitmap: TBitmap; Background: TColor);
    begin
      ABitmap.Width := Metafile.Width;
      ABitmap.Height := Metafile.Height;
{$ifndef VER9x}
      SetPixelFormat(ABitmap, pf24bit);
{$endif}
      ABitmap.Canvas.Brush.Color := Background;
      ABitmap.Canvas.Brush.Style := bsSolid;
      ABitmap.Canvas.FillRect(ABitmap.Canvas.ClipRect);
      ABitmap.Canvas.Draw(0,0, Metafile);
    end;

  begin
    // Create the metafile mask
    Mask1 := TBitmap.Create;
    try
      Mask2 := TBitmap.Create;
      try
        DrawMetafile(Mask1, clWhite);
        DrawMetafile(Mask2, clBlack);
        Mask1.Canvas.CopyMode := cmSrcInvert;
        Mask1.Canvas.Draw(0,0, Mask2);
        AddMask(Mask1);
      finally
        Mask2.Free;
      end;
    finally
      Mask1.Free;
    end;
  end;

begin
  if (Source = self) then
    exit;
  if (Source = nil) then
  begin
    Clear;
  end else
  //
  // TWMSubImage import
  //
  if (Source is TWMSubImage) then
  begin
    // Zap existing colormap, extensions and bitmap
    Clear;
    if (TWMSubImage(Source).Empty) then
      exit;
    // Copy source data
    FImageDescriptor := TWMSubImage(Source).FImageDescriptor;
    FTransparent := TWMSubImage(Source).Transparent;
    // Copy image data
    NewImage;
    if (FData <> nil) and (TWMSubImage(Source).Data <> nil) then
      Move(TWMSubImage(Source).Data^, FData^, FDataSize);
    // Copy palette
    FColorMap.Assign(TWMSubImage(Source).ColorMap);
    // Copy extensions
    if (TWMSubImage(Source).Extensions.Count > 0) then
    begin
      MemoryStream := TMemoryStream.Create;
      try
        TWMSubImage(Source).Extensions.SaveToStream(MemoryStream);
        MemoryStream.Seek(0, soFromBeginning);
        Extensions.LoadFromStream(MemoryStream, Self);
      finally
        MemoryStream.Free;
      end;
    end;

    // Copy bitmap representation
    // (Not really nescessary but improves performance if the bitmap is needed
    // later on)
    if (TWMSubImage(Source).HasBitmap) then
    begin
      NewBitmap;
      FBitmap.Assign(TWMSubImage(Source).Bitmap);
    end;
  end else
  //
  // Bitmap import
  //
  if (Source is TBitmap) then
  begin
    // Zap existing colormap, extensions and bitmap
    Clear;
    if (TBitmap(Source).Empty) then
      exit;

    Width := TBitmap(Source).Width;
    Height := TBitmap(Source).Height;

    PixelFormat := GetPixelFormat(TBitmap(Source));
{$ifdef VER9x}
    // Delphi 2 TBitmaps are always DDBs. This means that if a 24 bit
    // bitmap is loaded in 8 bit device mode, TBitmap.PixelFormat will
    // be pf8bit, but TBitmap.Palette will be 0!
    if (TBitmap(Source).Palette = 0) then
      PixelFormat := pfDevice;
{$endif}
    if (PixelFormat > pf8bit) or (PixelFormat = pfDevice) then
    begin
      // Convert image to 8 bits/pixel or less
      FBitmap := ReduceColors(TBitmap(Source), Image.ColorReduction,
        Image.DitherMode, Image.ReductionBits, 0);
      PixelFormat := GetPixelFormat(FBitmap);
    end else
    begin
      // Create new bitmap and copy
      NewBitmap;
      FBitmap.Assign(TBitmap(Source));
    end;

    // Allocate new buffer
    NewImage;

    Image.Progress(Self, psStarting, 0, False, Rect(0,0,0,0), sProgressConverting);
    try
{$ifdef VER9x}
      // This shouldn't happen, but better safe...
      if (FBitmap.Palette = 0) then
        PixelFormat := pf24bit;
{$endif}
      if (not(PixelFormat in [pf1bit, pf4bit, pf8bit, pf24bit])) then
        PixelFormat := pf24bit;
      DIBSource := TDIBReader.Create(FBitmap, PixelFormat);
      try
        // Copy pixels
        case (PixelFormat) of
          pf8bit: Import8Bit(Fdata);
          pf4bit: Import4Bit(Fdata);
          pf1bit: Import1Bit(Fdata);
        else
//        Error(sUnsupportedBitmap);
          Import24Bit(Fdata);
        end;

      finally
        DIBSource.Free;
      end;

{$ifdef VER10_PLUS}
      // Add mask for transparent bitmaps
      if (TBitmap(Source).Transparent) then
        AddMaskOnly(TBitmap(Source).MaskHandle);
{$endif}

    finally
      if ExceptObject = nil then
        i := 100
      else
        i := 0;
      Image.Progress(Self, psEnding, i, Image.PaletteModified, Rect(0,0,0,0), sProgressConverting);
    end;
  end else
  //
  // TGraphic import
  //
  if (Source is TGraphic) then
  begin
    // Zap existing colormap, extensions and bitmap
    Clear;
    if (TGraphic(Source).Empty) then
      exit;

    ABitmap := TBitmap.Create;
    try
      // Import TIcon and TMetafile by drawing them onto a bitmap...
      // ...and then importing the bitmap recursively
      if (Source is TIcon) or (Source is TMetafile) then
      begin
        try
          ImportViaDraw(ABitmap, TGraphic(Source))
        except
          // If import via TCanvas.Draw fails (which it shouldn't), we try the
          // Assign mechanism instead
          ABitmap.Assign(Source);
        end;
      end else
        try
          ABitmap.Assign(Source);
        except
          // If automatic conversion to bitmap fails, we try and draw the
          // graphic on the bitmap instead
          ImportViaDraw(ABitmap, TGraphic(Source));
        end;
      // Convert the bitmap to a GIF frame recursively
      Assign(ABitmap);
    finally
      ABitmap.Free;
    end;

    // Import transparency mask
    if (Source is TIcon) then
      AddIconMask(TIcon(Source));
    if (Source is TMetaFile) then
      AddMetafileMask(TMetaFile(Source));

  end else
  //
  // TPicture import
  //
  if (Source is TPicture) then
  begin
    // Recursively import TGraphic
    Assign(TPicture(Source).Graphic);
  end else
    // Unsupported format - fall back to Source.AssignTo
    inherited Assign(Source);
end;

// Copied from D3 graphics.pas
// Fixed by Brian Lowe of Acro Technology Inc. 30Jan98
function TransparentStretchBlt(DstDC: HDC; DstX, DstY, DstW, DstH: Integer;
  SrcDC: HDC; SrcX, SrcY, SrcW, SrcH: Integer; MaskDC: HDC; MaskX,
  MaskY: Integer): Boolean;
const
  ROP_DstCopy		= $00AA0029;
var
  MemDC			,
  OrMaskDC		: HDC;
  MemBmp		,
  OrMaskBmp		: HBITMAP;
  Save			,
  OrMaskSave		: THandle;
  crText, crBack	: TColorRef;
  SavePal		: HPALETTE;

begin
  Result := True;
  if (Win32Platform = VER_PLATFORM_WIN32_NT) and (SrcW = DstW) and (SrcH = DstH) then
  begin
    MemBmp := GDICheck(CreateCompatibleBitmap(SrcDC, 1, 1));
    MemBmp := SelectObject(MaskDC, MemBmp);
    try
      MaskBlt(DstDC, DstX, DstY, DstW, DstH, SrcDC, SrcX, SrcY, MemBmp, MaskX,
        MaskY, MakeRop4(ROP_DstCopy, SrcCopy));
    finally
      MemBmp := SelectObject(MaskDC, MemBmp);
      DeleteObject(MemBmp);
    end;
    Exit;
  end;

  SavePal := 0;
  MemDC := GDICheck(CreateCompatibleDC(DstDC));
  try
    { Color bitmap for combining OR mask with source bitmap }
    MemBmp := GDICheck(CreateCompatibleBitmap(DstDC, SrcW, SrcH));
    try
      Save := SelectObject(MemDC, MemBmp);
      try
        { This bitmap needs the size of the source but DC of the dest }
        OrMaskDC := GDICheck(CreateCompatibleDC(DstDC));
        try
          { Need a monochrome bitmap for OR mask!! }
          OrMaskBmp := GDICheck(CreateBitmap(SrcW, SrcH, 1, 1, nil));
          try
            OrMaskSave := SelectObject(OrMaskDC, OrMaskBmp);
            try

              // OrMask := 1
              // Original: BitBlt(OrMaskDC, SrcX, SrcY, SrcW, SrcH, OrMaskDC, SrcX, SrcY, WHITENESS);
              // Replacement, but not needed: PatBlt(OrMaskDC, SrcX, SrcY, SrcW, SrcH, WHITENESS);
              // OrMask := OrMask XOR Mask
              // Not needed: BitBlt(OrMaskDC, SrcX, SrcY, SrcW, SrcH, MaskDC, SrcX, SrcY, SrcInvert);
              // OrMask := NOT Mask
              BitBlt(OrMaskDC, SrcX, SrcY, SrcW, SrcH, MaskDC, SrcX, SrcY, NotSrcCopy);

              // Retrieve source palette (with dummy select)
              SavePal := SelectPalette(SrcDC, SystemPalette16, False);
              // Restore source palette
              SelectPalette(SrcDC, SavePal, False);
              // Select source palette into memory buffer
              if SavePal <> 0 then
                SavePal := SelectPalette(MemDC, SavePal, True)
              else
                SavePal := SelectPalette(MemDC, SystemPalette16, True);
              RealizePalette(MemDC);

              // Mem := OrMask
              BitBlt(MemDC, SrcX, SrcY, SrcW, SrcH, OrMaskDC, SrcX, SrcY, SrcCopy);
              // Mem := Mem AND Src
{$IFNDEF GIF_TESTMASK} // Define GIF_TESTMASK if you want to know what it does...
              BitBlt(MemDC, SrcX, SrcY, SrcW, SrcH, SrcDC, SrcX, SrcY, SrcAnd);
{$ELSE}
              StretchBlt(DstDC, DstX, DstY, DstW DIV 2, DstH, MemDC, SrcX, SrcY, SrcW, SrcH, SrcCopy);
              StretchBlt(DstDC, DstX+DstW DIV 2, DstY, DstW DIV 2, DstH, SrcDC, SrcX, SrcY, SrcW, SrcH, SrcCopy);
              exit;
{$ENDIF}
            finally
              if (OrMaskSave <> 0) then
                SelectObject(OrMaskDC, OrMaskSave);
            end;
          finally
            DeleteObject(OrMaskBmp);
          end;
        finally
          DeleteDC(OrMaskDC);
        end;

        crText := SetTextColor(DstDC, $00000000);
        crBack := SetBkColor(DstDC, $00FFFFFF);

        { All color rendering is done at 1X (no stretching),
          then final 2 masks are stretched to dest DC }
        // Neat trick!
        // Dst := Dst AND Mask
        StretchBlt(DstDC, DstX, DstY, DstW, DstH, MaskDC, SrcX, SrcY, SrcW, SrcH, SrcAnd);
        // Dst := Dst OR Mem
        StretchBlt(DstDC, DstX, DstY, DstW, DstH, MemDC, SrcX, SrcY, SrcW, SrcH, SrcPaint);

        SetTextColor(DstDC, crText);
        SetTextColor(DstDC, crBack);

      finally
        if (Save <> 0) then
          SelectObject(MemDC, Save);
      end;
    finally
      DeleteObject(MemBmp);
    end;
  finally
    if (SavePal <> 0) then
      SelectPalette(MemDC, SavePal, False);
    DeleteDC(MemDC);
  end;
end;

procedure TWMSubImage.Draw(ACanvas: TCanvas; const Rect: TRect;
  DoTransparent, DoTile: boolean);
begin
  if (DoTile) then
    StretchDraw(ACanvas, Rect, DoTransparent, DoTile)
  else
    StretchDraw(ACanvas, ScaleRect(Rect), DoTransparent, DoTile);
end;

type
  // Dummy class used to gain access to protected method TCanvas.Changed
  TChangableCanvas = class(TCanvas)
  end;

procedure TWMSubImage.StretchDraw(ACanvas: TCanvas; const Rect: TRect;
  DoTransparent, DoTile: boolean);
var
  MaskDC		: HDC;
  Save			: THandle;
  Tile			: TRect;
{$ifdef DEBUG_DRAWPERFORMANCE}
  ImageCount		,
  TimeStart		,
  TimeStop		: DWORD;
{$endif}

begin
{$ifdef DEBUG_DRAWPERFORMANCE}
  TimeStart := timeGetTime;
  ImageCount := 0;
{$endif}
  if (DoTransparent) and (Transparent) and (HasMask) then
  begin
    // Draw transparent using mask
    Save := 0;
    MaskDC := 0;
    try
      MaskDC := GDICheck(CreateCompatibleDC(0));
      Save := SelectObject(MaskDC, FMask);

      if (DoTile) then
      begin
        Tile.Left := Rect.Left+Left;
        Tile.Right := Tile.Left + Width;
        while (Tile.Left < Rect.Right) do
        begin
          Tile.Top := Rect.Top+Top;
          Tile.Bottom := Tile.Top + Height;
          while (Tile.Top < Rect.Bottom) do
          begin
            TransparentStretchBlt(ACanvas.Handle, Tile.Left, Tile.Top, Width, Height,
              Bitmap.Canvas.Handle, 0, 0, Width, Height, MaskDC, 0, 0);
            Tile.Top := Tile.Top + Image.Height;
            Tile.Bottom := Tile.Bottom + Image.Height;
{$ifdef DEBUG_DRAWPERFORMANCE}
            inc(ImageCount);
{$endif}
          end;
          Tile.Left := Tile.Left + Image.Width;
          Tile.Right := Tile.Right + Image.Width;
        end;
      end else
        TransparentStretchBlt(ACanvas.Handle, Rect.Left, Rect.Top,
          Rect.Right - Rect.Left, Rect.Bottom - Rect.Top,
          Bitmap.Canvas.Handle, 0, 0, Width, Height, MaskDC, 0, 0);

      // Since we are not using any of the TCanvas functions (only handle)
      // we need to fire the TCanvas.Changed method "manually".
      TChangableCanvas(ACanvas).Changed;

    finally
      if (Save <> 0) then
        SelectObject(MaskDC, Save);
      if (MaskDC <> 0) then
        DeleteDC(MaskDC);
    end;
  end else
  begin
    if (DoTile) then
    begin
      Tile.Left := Rect.Left+Left;
      Tile.Right := Tile.Left + Width;
      while (Tile.Left < Rect.Right) do
      begin
        Tile.Top := Rect.Top+Top;
        Tile.Bottom := Tile.Top + Height;
        while (Tile.Top < Rect.Bottom) do
        begin
          ACanvas.StretchDraw(Tile, Bitmap);
          Tile.Top := Tile.Top + Image.Height;
          Tile.Bottom := Tile.Bottom + Image.Height;
{$ifdef DEBUG_DRAWPERFORMANCE}
          inc(ImageCount);
{$endif}
        end;
        Tile.Left := Tile.Left + Image.Width;
        Tile.Right := Tile.Right + Image.Width;
      end;
    end else
      ACanvas.StretchDraw(Rect, Bitmap);
  end;
{$ifdef DEBUG_DRAWPERFORMANCE}
  if (GetAsyncKeyState(VK_CONTROL) <> 0) then
  begin
    TimeStop := timeGetTime;
    ShowMessage(format('Draw %d images in %d mS, Rate %d images/mS (%d images/S)',
      [ImageCount, TimeStop-TimeStart,
      ImageCount DIV (TimeStop-TimeStart+1),
      MulDiv(ImageCount, 1000, TimeStop-TimeStart+1)]));
  end;
{$endif}
end;

// Given a destination rect (DestRect) calculates the
// area covered by this sub image
function TWMSubImage.ScaleRect(DestRect: TRect): TRect;
var
  HeightMul		,
  HeightDiv		: integer;
  WidthMul		,
  WidthDiv		: integer;
begin
  HeightDiv := Image.Height;
  HeightMul := DestRect.Bottom-DestRect.Top;
  WidthDiv := Image.Width;
  WidthMul := DestRect.Right-DestRect.Left;

  Result.Left := DestRect.Left + muldiv(Left, WidthMul, WidthDiv);
  Result.Top := DestRect.Top + muldiv(Top, HeightMul, HeightDiv);
  Result.Right := DestRect.Left + muldiv(Left+Width, WidthMul, WidthDiv);
  Result.Bottom := DestRect.Top + muldiv(Top+Height, HeightMul, HeightDiv);
end;

procedure TWMSubImage.Crop;
var
  TransparentColorIndex	: byte;
  CropLeft		,
  CropTop		,
  CropRight		,
  CropBottom		: integer;
  WasTransparent	: boolean;
  i			: integer;
  NewSize		: integer;
  NewData		: PChar;
  NewWidth		,
  NewHeight		: integer;
  pSource		,
  pDest			: PChar;
begin
  if (Empty) or (not Transparent) then
    exit;
  TransparentColorIndex := GraphicControlExtension.TransparentColorIndex;
  CropLeft := 0;
  CropRight := Width - 1;
  CropTop := 0;
  CropBottom := Height - 1;
  // Find left edge
  WasTransparent := True;
  while (CropLeft <= CropRight) and (WasTransparent) do
  begin
    for i := CropTop to CropBottom do
      if (Pixels[CropLeft, i] <> TransparentColorIndex) then
      begin
        WasTransparent := False;
        break;
      end;
    if (WasTransparent) then
      inc(CropLeft);
  end;
  // Find right edge
  WasTransparent := True;
  while (CropLeft <= CropRight) and (WasTransparent) do
  begin
    for i := CropTop to CropBottom do
      if (pixels[CropRight, i] <> TransparentColorIndex) then
      begin
        WasTransparent := False;
        break;
      end;
    if (WasTransparent) then
      dec(CropRight);
  end;
  if (CropLeft <= CropRight) then
  begin
    // Find top edge
    WasTransparent := True;
    while (CropTop <= CropBottom) and (WasTransparent) do
    begin
      for i := CropLeft to CropRight do
        if (pixels[i, CropTop] <> TransparentColorIndex) then
        begin
          WasTransparent := False;
          break;
        end;
      if (WasTransparent) then
        inc(CropTop);
    end;
    // Find bottom edge
    WasTransparent := True;
    while (CropTop <= CropBottom) and (WasTransparent) do
    begin
      for i := CropLeft to CropRight do
        if (pixels[i, CropBottom] <> TransparentColorIndex) then
        begin
          WasTransparent := False;
          break;
        end;
      if (WasTransparent) then
        dec(CropBottom);
    end;
  end;

  if (CropLeft > CropRight) or (CropTop > CropBottom) then
  begin
    // Cropped to nothing - frame is invisible
    Clear;
  end else
  begin
    // Crop frame - move data
    NewWidth := CropRight - CropLeft + 1;
    Newheight := CropBottom - CropTop + 1;
    NewSize := NewWidth * NewHeight;
    GetMem(NewData, NewSize);
    pSource := PChar(integer(FData) + CropTop * Width + CropLeft);
    pDest := NewData;
    for i := 0 to NewHeight-1 do
    begin
      Move(pSource^, pDest^, NewWidth);
      inc(pSource, Width);
      inc(pDest, NewWidth);
    end;
    FreeImage;
    FData := NewData;
    FDataSize := NewSize;
    inc(FImageDescriptor.Left, CropLeft);
    inc(FImageDescriptor.Top, CropTop);
    FImageDescriptor.Width := NewWidth;
    FImageDescriptor.Height := NewHeight;
    FreeBitmap;
    FreeMask
  end;
end;

procedure TWMSubImage.Merge(Previous: TWMSubImage);
var
  SourceIndex		,
  DestIndex		: byte;
  SourceTransparent	: boolean;
  NeedTransparentColorIndex: boolean;
  PreviousRect		,
  ThisRect		,
  MergeRect		: TRect;
  PreviousY		,
  X			,
  Y			: integer;
  pSource		,
  pDest			: PChar;
  pSourceMap		,
  pDestMap		: PColorMap;
  GCE			: TGIFGraphicControlExtension;

  function CanMakeTransparent: boolean;
  begin
    // Is there a local color map...
    if (ColorMap.Count > 0) then
      // ...and is there room in it?
      Result := (ColorMap.Count < 256)
    // Is there a global color map...
    else if (Image.GlobalColorMap.Count > 0) then
      // ...and is there room in it?
      Result := (Image.GlobalColorMap.Count < 256)
    else
      Result := False;
  end;

  function GetTransparentColorIndex: byte;
  var
    i			: integer;
  begin
    if (ColorMap.Count > 0) then
    begin
      // Get the transparent color from the local color map
      Result := ColorMap.Add(TColor(0));
    end else
    begin
      // Are any other frames using the global color map for transparency
      for i := 0 to Image.Images.Count-1 do
        if (Image.Images[i] <> self) and (Image.Images[i].Transparent) and
          (Image.Images[i].ColorMap.Count = 0) then
        begin
          // Use the same transparency color as the other frame
          Result := Image.Images[i].GraphicControlExtension.TransparentColorIndex;
          exit;
        end;
      // Get the transparent color from the global color map
      Result := Image.GlobalColorMap.Add(TColor(0));
    end;
  end;

begin
  // Determine if it is possible to merge this frame
  if (Empty) or (Previous = nil) or (Previous.Empty) or
    ((Previous.GraphicControlExtension <> nil) and
     (Previous.GraphicControlExtension.Disposal in [dmBackground, dmPrevious])) then
    exit;

  PreviousRect := Previous.BoundsRect;
  ThisRect := BoundsRect;

  // Cannot merge unless the frames intersect
  if (not IntersectRect(MergeRect, PreviousRect, ThisRect)) then
    exit;

  // If the frame isn't already transparent, determine
  // if it is possible to make it so
  if (Transparent) then
  begin
    DestIndex := GraphicControlExtension.TransparentColorIndex;
    NeedTransparentColorIndex := False;
  end else
  begin
    if (not CanMakeTransparent) then
      exit;
    DestIndex := 0; // To avoid compiler warning
    NeedTransparentColorIndex := True;
  end;

  SourceTransparent := Previous.Transparent;
  if (SourceTransparent) then
    SourceIndex := Previous.GraphicControlExtension.TransparentColorIndex
  else
    SourceIndex := 0; // To avoid compiler warning

  PreviousY := MergeRect.Top - Previous.Top;

  pSourceMap := Previous.ActiveColorMap.Data;
  pDestMap := ActiveColorMap.Data;

  for Y := MergeRect.Top - Top to MergeRect.Bottom - Top-1 do
  begin
    pSource := PChar(integer(Previous.Scanline[PreviousY]) + MergeRect.Left - Previous.Left);
    pDest := PChar(integer(Scanline[Y]) + MergeRect.Left - Left);

    for X := MergeRect.Left to MergeRect.Right-1 do
    begin
      // Ignore pixels if either this frame's or the previous frame's pixel is transparent
      if (
            not(
              ((not NeedTransparentColorIndex) and (pDest^ = char(DestIndex))) or
              ((SourceTransparent) and (pSource^ = char(SourceIndex)))
            )
          ) and (
            // Replace same colored pixels with transparency
            ((pDestMap = pSourceMap) and (pDest^ = pSource^)) or
            (CompareMem(@(pDestMap^[ord(pDest^)]), @(pSourceMap^[ord(pSource^)]), sizeof(TGIFColor)))
          ) then
      begin
        if (NeedTransparentColorIndex) then
        begin
          NeedTransparentColorIndex := False;
          DestIndex := GetTransparentColorIndex;
        end;
        pDest^ := char(DestIndex);
      end;
      inc(pDest);
      inc(pSource);
    end;
    inc(PreviousY);
  end;

  (*
  ** Create a GCE if the frame wasn't already transparent and any
  ** pixels were made transparent
  *)
  if (not Transparent) and (not NeedTransparentColorIndex) then
  begin
    if (GraphicControlExtension = nil) then
    begin
      GCE := TGIFGraphicControlExtension.Create(self);
      Extensions.Add(GCE);
    end else
      GCE := GraphicControlExtension;
    GCE.Transparent := True;
    GCE.TransparentColorIndex := DestIndex;
  end;

  FreeBitmap;
  FreeMask
end;

{ TWMImage }

constructor TWMImage.Create;
begin
  FillChar(FHeader, SizeOf(TDpxHeader), #0);
  FIsImageInfo := False;
  FIsOriginationInfo := False;
  FIsFilmInfo := False;
  FIsTelevisionInfo := False;
  FIsUserDefinedInfo := False;

  FMinIsWhite := False;

  FBitmap := TBitmap.Create;
  FBitmap.PixelFormat := pf24bit;
  inherited Create;
end;

destructor TWMImage.Destroy;
begin
  if (FBitmap <> nil) then
  begin
    FBitmap.Free;
    FBitmap := nil;
  end;

  FreeImage;
  inherited Destroy;
end;

function TWMImage.GetScanLine(ARow: Integer): Pointer;
begin
//  Changing(Self);
  if (ARow < 0) or (ARow >= Height) or (FBitmap = nil) then
      InvalidOperation(@SScanLine);

  Result := FBitmap.ScanLine[ARow];
     
{  Integer(Result) := Integer(FBmpData) +
    ARow * BytesPerScanline(Width, Integer(FScanLineFormat), 32); }
end;

procedure TWMImage.Changed(Sender: TObject);
begin
//  FMaskBitsValid := False;
  inherited Changed(Sender);
end;

function TWMImage.GetHeight: Integer;
begin
  Result := FHeader.ImageInfo.LinesPerElement;
end;

function TWMImage.GetWidth: Integer;
begin
  Result := FHeader.ImageInfo.PixelsPerLine;
end;

function TWMImage.GetEmpty: Boolean;
begin
  Result := ((FData = nil) or (FDataSize = 0) or (Height = 0) or (Width = 0));
end;

function TWMImage.GetElementNumber: Integer;
begin
  Result := FElementNumber;
end;

function TWMImage.GetBitsPerPixel: TBitsPerPixel;
begin
  Result := TBitsPerPixel(FHeader.ImageInfo.Elements[0].BitSize);
end;

function TWMImage.GetPackingType: TPackingType;
begin
  Result := TPackingType(FHeader.ImageInfo.Elements[0].Packing);
end;

function TWMImage.GetSamplesPerPixel: Word;
begin
  Result := FSamplesPerPixel;
end;

procedure TWMImage.SetBitsPerPixel(Value: TBitsPerPixel);
begin
  if FBitsPerPixel <> Value then
  begin
    FBitsPerPixel := Value;
    FHeader.ImageInfo.Elements[0].BitSize := Byte(Value);

    // 이미지 포인터 조절 해야 함
  end;
end;

procedure TWMImage.SetEndianType(Value: TEndianType);
begin
  if FEndianType <> Value then
  begin
    FEndianType := Value;
    case Value of
      etMSBEndian: FHeader.FileInfo.MagicNum := SDPX_MAGIC_NUM;
      etLSBEndian: FHeader.FileInfo.MagicNum := XPDS_MAGIC_NUM;
      else InvalidOperation(@SUnknownMagicNum);
    end;

    // Endian에 따라 Header 데이터 값 다시 써야 함.
  end;
end;

procedure TWMImage.SetPackingType(Value: TPackingType);
begin
  if FPackingType <> Value then
  begin
    FPackingType := Value;
    FHeader.ImageInfo.Elements[0].Packing := Word(Value);

    // 이미지 포인터 조절 해야 함
  end;
end;

procedure TWMImage.SetSamplesPerPixel(Value: Word);
begin
  if FSamplesPerPixel <> Value then
  begin
    FSamplesPerPixel := Value;
    if FBitmap <> nil then
      if Value < 4 then
        FBitmap.PixelFormat := pf24bit
      else FBitmap.PixelFormat := pf32bit;
  end;
end;

procedure TWMImage.SetHeight(Value: Integer);
begin
  if FHeader.ImageInfo.LinesPerElement <> Value then
  begin
    FHeader.ImageInfo.LinesPerElement := Value;
    Changed(Self);
  end;
  if FBitmap <> nil then FBitmap.Height := FHeader.ImageInfo.LinesPerElement;
end;

procedure TWMImage.SetWidth(Value: Integer);
begin
  FHeader.ImageInfo.PixelsPerLine := Value;
  if FBitmap <> nil then FBitmap.Width := Value;
  Changed(Self);
end;

procedure TWMImage.SetElementNumber(Value: Integer);
begin
  if (Value < 0) or (Value > 7) then InvalidOperation(@SInvalidElement);
  if FElementNumber <> Value then
  begin

  end;
end;

procedure TWMImage.WriteData(AStream: TStream);
begin
  WriteStream(AStream, True);
end;

procedure TWMImage.WriteStream(AStream: TStream; AWriteSize: Boolean);
const
  PalSize: array [Boolean] of Byte = (sizeof(TRGBQuad), sizeof(TRGBTriple));
var
  Size, ColorCount: DWORD;
  HeaderSize: DWORD;
  BMF: TBitmapFileHeader;
  Save: THandle;
  BC: TBitmapCoreHeader;
  Colors: array [Byte] of TRGBQuad;
  OffSet: Cardinal;
begin
  if FData <> nil then
  begin
    OffSet := FHeader.FileInfo.Offset;
    if AWriteSize then
    begin
      Size := OffSet + FDataSize;
      AStream.WriteBuffer(Size, Sizeof(Size));
    end;
    WriteHeader(AStream);
    AStream.Seek(Offset, soFromBeginning);
    AStream.WriteBuffer(FData^, FDataSize);
  end;
end;

procedure TWMImage.WriteHeader(AStream: TStream);
var
  I: Integer;
  DataSize: Integer;
begin
  with FHeader do
  begin
    with FileInfo do
    begin
      Offset := WriteLongValue(FEndianType, Offset);
      FileSize := WriteLongValue(FEndianType, FileSize);
      DittoKey := WriteLongValue(FEndianType, DittoKey);
      GenHdrSize := WriteLongValue(FEndianType, GenHdrSize);
      IndHdrSize := WriteLongValue(FEndianType, IndHdrSize);
      UserDataSize := WriteLongValue(FEndianType, UserDataSize);
      EncryptKey := WriteLongValue(FEndianType, EncryptKey);
    end;
    AStream.WriteBuffer(FileInfo, SizeOf(TDpxFileInfo));

    // Image Information
    if FIsImageInfo then
    begin
      with ImageInfo do
      begin
        Orientation := WriteShortValue(FEndianType, Orientation);
        NumberElements := WriteShortValue(FEndianType, NumberElements);
        PixelsPerLine := WriteLongValue(FEndianType, PixelsPerLine);
        LinesPerElement := WriteLongValue(FEndianType, LinesPerElement);
        for I := 0 to 7 do
          with Elements[I] do
          begin
            DataSign := WriteLongValue(FEndianType, DataSign);
            RefLowData := WriteLongValue(FEndianType, RefLowData);
            RefLowQuantity := WriteSingleValue(FEndianType, RefLowQuantity);
            RefHighData := WriteLongValue(FEndianType, RefHighData);
            RefHighQuantity := WriteSingleValue(FEndianType, RefHighQuantity);
            Packing := WriteShortValue(FEndianType, Packing);
            Encoding := WriteShortValue(FEndianType, Encoding);
            DataOffset := WriteLongValue(FEndianType, DataOffset);
            EndOfLinePadding := WriteLongValue(FEndianType, EndOfLinePadding);
            EndOfImagePadding := WriteLongValue(FEndianType, EndOfImagePadding);
          end;
      end;
      AStream.WriteBuffer(ImageInfo, SizeOf(TWMImageInfo));
    end;

    // Origination Information
    if FIsOriginationInfo then
    begin
      with OriginationInfo do
      begin
        XOffset := WriteLongValue(FEndianType, XOffset);
        YOffset := WriteLongValue(FEndianType, YOffset);
        XCenter := WriteSingleValue(FEndianType, XCenter);
        YCenter := WriteSingleValue(FEndianType, YCenter);
        XOriginalSize := WriteLongValue(FEndianType, XOriginalSize);
        YOriginalSize := WriteLongValue(FEndianType, YOriginalSize);
        for I := 0 to 3 do
          Border[I] := WriteShortValue(FEndianType, Border[I]);
        for I := 0 to 1 do
          AspectRatio[I] := WriteLongValue(FEndianType, AspectRatio[I]);
      end;
      AStream.WriteBuffer(OriginationInfo, SizeOf(TDpxOriginationInfo));
    end;

    // Film Info
    if FIsFilmInfo then
    begin
      with FilmInfo do
      begin
        FramePosition := WriteLongValue(FEndianType, FramePosition);
        SequenceLen := WriteLongValue(FEndianType, SequenceLen);
        HeldCount := WriteLongValue(FEndianType, HeldCount);
        FrameRate := WriteSingleValue(FEndianType, FrameRate);
        ShutterAngle := WriteSingleValue(FEndianType, ShutterAngle);
      end;
      AStream.WriteBuffer(FilmInfo, SizeOf(TDpxFilmInfo));
    end;

    // Television Info
    if FIsTelevisionInfo then
    begin
      with TelevisionInfo do
      begin
        TimeCode := WriteLongValue(FEndianType, TimeCode);
        UserBits := WriteLongValue(FEndianType, UserBits);
        HorSampleRate := WriteSingleValue(FEndianType, HorSampleRate);
        VerSampleRate := WriteSingleValue(FEndianType, VerSampleRate);
        FrameRate := WriteSingleValue(FEndianType, FrameRate);
        TimeOffset := WriteSingleValue(FEndianType, TimeOffset);
        Gamma := WriteSingleValue(FEndianType, Gamma);
        BlackLevel := WriteSingleValue(FEndianType, BlackLevel);
        BlackGain := WriteSingleValue(FEndianType, BlackGain);
        BreakPoint := WriteSingleValue(FEndianType, BreakPoint);
        WhiteLevel := WriteSingleValue(FEndianType, WhiteLevel);
      end;
      AStream.WriteBuffer(TelevisionInfo, SizeOf(TDpxTelevisionInfo));
    end;

    // User defined Info
    if FIsUserDefinedInfo then
    begin
      DataSize := ReadLongValue(FEndianType, FileInfo.UserDataSize) - StrLen(UserDefinedInfo.UserID);
      if DataSize > 0 then
      begin
        AStream.WriteBuffer(UserDefinedInfo.Data^, DataSize);
      end;
    end;
  end;
end;

procedure TWMImage.NewBitmap;
begin
  FreeBitmap;
  FBitmap := TBitmap.Create;
end;

procedure TWMImage.FreeBitmap;
begin
  if (FBitmap <> nil) then
  begin
    FBitmap.Free;
    FBitmap := nil;
  end;
end;

procedure TWMImage.NewImage;
var
  DpxSize: Integer;
  PixelSize: Integer;
//  BitmapSize: Integer;
begin
  FreeImage;

  FDataLineSize := BytesPerDpxLine(Width, FSamplesPerPixel, FBitsPerPixel, FPackingType);
  DpxSize := FDataLineSize * Height;
  if (DpxSize <> 0) then
  begin
    GetMem(FData, DpxSize);
//    FillChar(FData^, DpxSize, 0);
  end
  else FData := nil;
  FDataSize := DpxSize;

  FPixelLineSize := BytesPerPixelLine(Width, FSamplesPerPixel, FBitsPerPixel);
  PixelSize := FPixelLineSize * Height;
  if (PixelSize <> 0) then
  begin
    GetMem(FPixelData, PixelSize);
//    FillChar(FPixelData^, PixelSize, 0);
  end
  else FPixelData := nil;
  FPixelDataSize := PixelSize;

{  FBmpLineSize := BytesPerScanline(Width, Integer(FScanLineFormat), 32);
  BitmapSize := FBmpLineSize * Height;
  if (BitmapSize <> 0) then
  begin
    GetMem(FBmpData, BitmapSize);
//    FillChar(FBmpData^, BitmapSize, 0);
  end
  else FBmpData := nil; }
end;

procedure TWMImage.FreeImage;
begin
  if (FData <> nil) then FreeMem(FData);
  FDataSize := 0;
  FDataLineSize := 0;
  FData := nil;

  if (FPixelData <> nil) then FreeMem(FPixelData);
  FPixelLineSize := 0;
  FPixelData := nil;

{  if (FBmpData <> nil) then FreeMem(FBmpData);
  FBmpLineSize := 0;
  FBmpData := nil;  }

  if (FIsUserDefinedInfo) and (Assigned(FHeader.UserDefinedInfo.Data)) then
  begin
    FreeMem(FHeader.UserDefinedInfo.Data);
    FHeader.UserDefinedInfo.Data := nil;
  end;
end;

procedure TWMImage.ReadStream(AStream: TStream; ASize: Longint);
begin
  if ASize = 0 then
  begin
    FreeImage;
  end
  else
  begin
    AStream.ReadBuffer(FHeader.FileInfo, SizeOf(TDpxFileInfo));
    if (FHeader.FileInfo.MagicNum <> SDPX_MAGIC_NUM) and
       (FHeader.FileInfo.MagicNum <> XPDS_MAGIC_NUM) then InvalidDpx;
    ReadHeader(AStream, FHeader.FileInfo.MagicNum);
    Decode(AStream, FHeader.FileInfo.Offset);
  end;
end;

procedure TWMImage.ReadHeader(AStream: TStream; AMagicNum: Cardinal);
var
  I: Integer;
  DataSize: Integer;
begin
  case AMagicNum of
    SDPX_MAGIC_NUM: FEndianType := etMSBEndian;
    XPDS_MAGIC_NUM: FEndianType := etLSBEndian;
    else FEndianType := etUndefined;
  end;

  with FHeader do
  begin
    with FileInfo do
    begin
      Offset := ReadLongValue(FEndianType, Offset);
      FileSize := ReadLongValue(FEndianType, FileSize);
      DittoKey := ReadLongValue(FEndianType, DittoKey);
      GenHdrSize := ReadLongValue(FEndianType, GenHdrSize);
      IndHdrSize := ReadLongValue(FEndianType, IndHdrSize);
      UserDataSize := ReadLongValue(FEndianType, UserDataSize);
      EncryptKey := ReadLongValue(FEndianType, EncryptKey);
    end;

    // Image Information
    if FileInfo.GenHdrSize > SizeOf(TDpxFileInfo) then
    begin
      AStream.ReadBuffer(ImageInfo, SizeOf(TWMImageInfo));
      with ImageInfo do
      begin
        Orientation := ReadShortValue(FEndianType, Orientation);
        NumberElements := ReadShortValue(FEndianType, NumberElements);
        PixelsPerLine := ReadLongValue(FEndianType, PixelsPerLine);
        LinesPerElement := ReadLongValue(FEndianType, LinesPerElement);
        for I := 0 to 7 do
          with Elements[I] do
          begin
            DataSign := ReadLongValue(FEndianType, DataSign);
            RefLowData := ReadLongValue(FEndianType, RefLowData);
            RefLowQuantity := ReadSingleValue(FEndianType, RefLowQuantity);
            RefHighData := ReadLongValue(FEndianType, RefHighData);
            RefHighQuantity := ReadSingleValue(FEndianType, RefHighQuantity);
            Packing := ReadShortValue(FEndianType, Packing);
            Encoding := ReadShortValue(FEndianType, Encoding);
            DataOffset := ReadLongValue(FEndianType, DataOffset);
            EndOfLinePadding := ReadLongValue(FEndianType, EndOfLinePadding);
            EndOfImagePadding := ReadLongValue(FEndianType, EndOfImagePadding);
          end;

        Width := PixelsPerLine;
        Height := LinesPerElement;
      end;
      FIsImageInfo := True;
    end;

    // Origination Information
    if FileInfo.GenHdrSize > (SizeOf(TDpxFileInfo) + SizeOf(TWMImageInfo)) then
    begin
      AStream.ReadBuffer(OriginationInfo, SizeOf(TDpxOriginationInfo));
      with OriginationInfo do
      begin
        XOffset := ReadLongValue(FEndianType, XOffset);
        YOffset := ReadLongValue(FEndianType, YOffset);
        XCenter := ReadSingleValue(FEndianType, XCenter);
        YCenter := ReadSingleValue(FEndianType, YCenter);
        XOriginalSize := ReadLongValue(FEndianType, XOriginalSize);
        YOriginalSize := ReadLongValue(FEndianType, YOriginalSize);
        for  I := 0 to 3 do
          Border[I] := ReadShortValue(FEndianType, Border[I]);
        for  I := 0 to 1 do
          AspectRatio[I] := ReadLongValue(FEndianType, AspectRatio[I]);
      end;
      FIsOriginationInfo := True;
    end;

    // Film Info
    if FileInfo.IndHdrSize > 0 then
    begin
      AStream.ReadBuffer(FilmInfo, SizeOf(TDpxFilmInfo));
      with FilmInfo do
      begin
        FramePosition := ReadLongValue(FEndianType, FramePosition);
        SequenceLen := ReadLongValue(FEndianType, SequenceLen);
        HeldCount := ReadLongValue(FEndianType, HeldCount);
        FrameRate := ReadSingleValue(FEndianType, FrameRate);
        ShutterAngle := ReadSingleValue(FEndianType, ShutterAngle);
      end;
      FIsFilmInfo := True;
    end;

    // Television Info
    if FileInfo.IndHdrSize > SizeOf(TDpxFilmInfo) then
    begin
      AStream.ReadBuffer(TelevisionInfo, SizeOf(TDpxTelevisionInfo));
      with TelevisionInfo do
      begin
        TimeCode := ReadLongValue(FEndianType, TimeCode);
        UserBits := ReadLongValue(FEndianType, UserBits);
        HorSampleRate := ReadSingleValue(FEndianType, HorSampleRate);
        VerSampleRate := ReadSingleValue(FEndianType, VerSampleRate);
        FrameRate := ReadSingleValue(FEndianType, FrameRate);
        TimeOffset := ReadSingleValue(FEndianType, TimeOffset);
        Gamma := ReadSingleValue(FEndianType, Gamma);
        BlackLevel := ReadSingleValue(FEndianType, BlackLevel);
        BlackGain := ReadSingleValue(FEndianType, BlackGain);
        BreakPoint := ReadSingleValue(FEndianType, BreakPoint);
        WhiteLevel := ReadSingleValue(FEndianType, WhiteLevel);
      end;
      FIsTelevisionInfo := True;
    end;

    // User defined Info
    if FileInfo.UserDataSize > 0 then
    begin
      AStream.ReadBuffer(UserDefinedInfo.UserID, SizeOf(UserDefinedInfo.UserID));
      DataSize := FileInfo.UserDataSize - StrLen(UserDefinedInfo.UserID);
      if DataSize > 0 then
      begin
        UserDefinedInfo.Data := GetMemory(DataSize);
        AStream.ReadBuffer(UserDefinedInfo.Data^, DataSize);
      end;
      FIsUserDefinedInfo := True;
    end;

    FPackingType := TPackingType(ImageInfo.Elements[0].Packing);
    FBitsPerPixel := TBitsPerPixel(ImageInfo.Elements[0].BitSize);
    FComponentType := TComponentType(ImageInfo.Elements[0].Descriptor);

    FSamplesPerPixel := 1;
    FPixelType := ptGray;
		case FComponentType of
      ctCbYCrY422: FSamplesPerPixel := 2;
      ctCbYACrYA4224,
      ctCbYCr444,
      ctRGB:
        begin
          FSamplesPerPixel := 3;
          FPixelType := ptRGB;
        end;
      ctABGR,
      ctRGBA:
        begin
          FSamplesPerPixel := 4;
          FPixelType := ptRGBA;
        end;
    end;

		case FComponentType of
      ctCbYCr444: FColorSpaceType := csRec709YCbCr;
      ctLuminance: FColorSpaceType := csRGB;
      else
      begin
        FColorSpaceType := csRGB;
        if (TColorMetric(ImageInfo.Elements[0].Transfer) = cmPrintingDensity) then
          FColorSpaceType := csLog;
      end;
    end;
    FDataSize := AStream.Size - FileInfo.Offset;
    ShowMessage(IntToStr(FDataSize));
{    NewImage;

    FDataLineSize := BytesPerDpxLine(Width, FSamplesPerPixel, FBitsPerPixel, FPackingType);

    FDataSize := AStream.Size - FileInfo.Offset;
    FData := GetMemory(FDataSize);
//    NewImage;
    AStream.Seek(FileInfo.Offset, soFromBeginning);
    AStream.ReadBuffer(FData^, FDataSize);

    AllocBitmapBits(Width, Height, FScanLineFormat);
    FillBitmapBits(FBitsPerPixel, FSamplesPerPixel, FComponentType); }
  end;
end;

procedure TWMImage.Decode(AStream: TStream; AOffSet: Cardinal);
begin
  NewImage;
//    ShowMessage(IntToStr(FDataSize));
  AStream.Seek(AOffset, soFromBeginning);
  AStream.ReadBuffer(FData^, FDataSize);

  case FPixelType of
    ptGray:
      case FBitsPerPixel of
        bp1Bit: GrayFill1Bit;
        bp4Bit: GrayFill4Bit;
        bp8Bit: GrayFill8Bit;
        bp10Bit: GrayFill10Bit;
      end;
    ptRGB:
      case FBitsPerPixel of
        bp8Bit: RGBFill8Bit;
        bp10Bit: RGBFill10Bit;
        bp12Bit: RGBFill12Bit;
        bp16Bit: RGBFill16Bit;
        bp32Bit: RGBFill32Bit;
      end;
  end;

{  case FBitsPerPixel of
    bp1Bit: ;
    bp8Bit: Fill10BitFilledA(FSamplesPerPixel, FComponentType);
    bp10Bit:
      case FPackingType of
        ptPacked: Fill10BitPacked(FSamplesPerPixel, FComponentType);
        ptFilledA: Fill10BitFilledA(FSamplesPerPixel, FComponentType);
        ptFilledB: Fill10BitFilledB(FSamplesPerPixel, FComponentType);
      end;
  end; }
end;

// Gray 1bit structure
//           |12345678|12345678|12345678|12345678|
//           -------------------------------------
//           |                               <-PP|
procedure TWMImage.GrayFill1Bit;
var
  Data, PixelData: Pointer;
  BmpData: PRGBTripleArray;
  X, Y, I: Integer;
  P: Byte;
  DataValue: Cardinal;
begin
  Data := FData;
  PixelData := FPixelData;

//  A := 1;
  for Y := 0 to Height - 1 do
  begin
    BmpData := FBitmap.ScanLine[Y];
    for X := 0 to (FDataLineSize div 4) - 1 do //Width - 1 do
    begin
      DataValue := ReadLongValue(FEndianTYpe, PIntegerArray(Data)^[X]);
      for I := 0 to 31 do
      begin
        P := (DataValue and (1 shl (I))) shr ((I div 8) * 8);
        case P of
          0: P := 0;
          else P := 255;
        end;
        PByteArray(PixelData)^[X] := P;

        BmpData^[X * 32 + I].rgbtBlue   := P;
        BmpData^[X * 32 + I].rgbtGreen  := P;
        BmpData^[X * 32 + I].rgbtRed    := P;
      end;
    end;
    Inc(LongInt(Data), FDataLineSize);
    Inc(LongInt(PixelData), FPixelLineSize);
  end;
end;

// Gray 4bit structure
//           |12345678|12345678|12345678|12345678|
//           -------------------------------------
//           | P1 | P2|
// 추가적인 테스트 및 수정 필요
procedure TWMImage.GrayFill4Bit;
var
  Data, PixelData: Pointer;
  BmpData: PRGBTripleArray;
  X, Y, I: Integer;
  DataValue: Byte;
begin
  Data := FData;
  PixelData := FPixelData;

  for Y := 0 to Height - 1 do
  begin
    BmpData := FBitmap.ScanLine[Y];
    for X := 0 to (Width div 2) - 1 do
    begin
      DataValue := PByteArray(Data)^[X];

      PByteArray(PixelData)^[X] := DataValue shr 4 and $f;

      BmpData^[X].rgbtBlue   := DataValue shr 4 and $f;
      BmpData^[X].rgbtGreen  := DataValue shr 4 and $f;
      BmpData^[X].rgbtRed    := DataValue shr 4 and $f;

      PByteArray(PixelData)^[X * 2 + 1] := DataValue and $f;

      BmpData^[X * 2 + 1].rgbtBlue   := DataValue and $f;
      BmpData^[X * 2 + 1].rgbtGreen  := DataValue and $f;
      BmpData^[X * 2 + 1].rgbtRed    := DataValue and $f;
    end;
    Inc(LongInt(Data), FDataLineSize);
    Inc(LongInt(PixelData), FPixelLineSize);
  end;
end;

// Gray 8bit structure
//           |12345678|12345678|12345678|12345678|
//           -------------------------------------
//           |   P1   |   P2   |   P3   |   P4   |
procedure TWMImage.GrayFill8Bit;
var
  Data, PixelData: Pointer;
  BmpData: PRGBTripleArray;
  X, Y, I: Integer;
  DataValue: Byte;
begin
  Data := FData;
  PixelData := FPixelData;

  for Y := 0 to Height - 1 do
  begin
    BmpData := FBitmap.ScanLine[Y];
    for X := 0 to Width - 1 do
    begin
      DataValue := PByteArray(Data)^[X];
      if FMinIsWhite then Dec(DataValue, 255);

      PByteArray(PixelData)^[X] := DataValue;

      BmpData^[X].rgbtBlue   := DataValue;
      BmpData^[X].rgbtGreen  := DataValue;
      BmpData^[X].rgbtRed    := DataValue;
    end;
    Inc(LongInt(Data), FDataLineSize);
    Inc(LongInt(PixelData), FPixelLineSize);
  end;
end;

// Gray 10bit structure
//           |12345678|12345678|12345678|12345678|
//           -------------------------------------
//           |   P1   |   P2   |   P3   |   P4   |
// RGB 10bit structure
//           |12345678|12345678|12345678|12345678|12345678|12345678|12345678|12345678|
//           -------------------------------------------------------------------------
// Filled A  |    R     |    G     |    B     |
//           -------------------------------------------------------------------------
// Filled B     |    R     |    G     |    B     |
//           -------------------------------------------------------------------------
// Packed    NB2|    R1    |    G1    |    B1    | NB3|    R2    |    G2    |   NB2
//           -------------------------------------------------------------------------
procedure TWMImage.GrayFill10Bit;
var
  Data, PixelData: Pointer;
  BmpData: PRGBTripleArray;
  X, Y, I, A: Integer;
  R, G, B: Word;
  P: Word;
  DataValue: Cardinal;
  ShrValue: Word;

  RemainValue: Cardinal;
  Padding: Integer;
begin
  Data := FData;
  PixelData := FPixelData;

  if FPackingType <> ptPacked then
  begin
    case FPackingType of
      ptFilledA: ShrValue := 2;
      ptFilledB: ShrValue := 0;
      else ShrValue := 0;
    end;
{    for Y := 0 to Height - 1 do
    begin
      BmpData := FBitmap.ScanLine[Y];
      I := 0;
      for X := 0 to Width - 1 do
      begin
        case (X mod 3) of
          0:
            begin
              DataValue := ReadLongValue(FEndianType, PIntegerArray(Data)^[I]);
              P := DataValue shr ShrValue and $3ff;

              Inc(I);
            end;
          1:
            begin
              P := DataValue shr ShrValue + 10 and $3ff;
            end;
          2:
            begin
              P := DataValue shr ShrValue + 20 and $3ff;
            end;
        end;
        PWordArray(PixelData)^[X] := P;

        BmpData^[X].rgbtBlue   := P shr 2;
        BmpData^[X].rgbtGreen  := P shr 2;
        BmpData^[X].rgbtRed    := P shr 2;
      end;
      Inc(LongInt(Data), FDataLineSize);
      Inc(LongInt(PixelData), FPixelLineSize);
    end; }
    for Y := 0 to Height - 1 do
    begin
      BmpData := FBitmap.ScanLine[Y];
      A := 0;
      for X := 0 to (Width div 3) - 1 do
      begin
        DataValue := ReadLongValue(FEndianType, PIntegerArray(Data)^[A]);
        for I := 0 to 2 do
        begin
          P := DataValue shr (ShrValue + I * 10) and $3ff;

          PWordArray(PixelData)^[X * 3 + I] := P;

          BmpData^[X * 3 + I].rgbtBlue   := P shr 2;
          BmpData^[X * 3 + I].rgbtGreen  := P shr 2;
          BmpData^[X * 3 + I].rgbtRed    := P shr 2;
        end;
        Inc(A, 1);
      end;
      Inc(LongInt(Data), 176);
      Inc(LongInt(PixelData), FPixelLineSize);
    end;
  end
  else
    for Y := 0 to Height - 1 do
    begin
      BmpData := FBitmap.ScanLine[Y];
      RemainValue := 0;
      Padding := 0;
      I := 0;
      for X := 0 to Width - 1 do
      begin
        case Padding of
          30:
            begin
              DataValue := RemainValue;
              RemainValue := 0;
              Padding := 0;
            end;
          else
            begin
              DataValue := ReadLongValue(FEndianType, PIntegerArray(Data)^[I]);
              DataValue := (DataValue shl (Padding)) or RemainValue;

              Inc(Padding, 2);
              RemainValue := (ReadLongValue(FEndianType, PIntegerArray(Data)^[I]) shr (32 - Padding)) and MASK[Padding];
              Inc(I);
            end;
        end;

        B := DataValue shr 20 and $3ff;
        G := DataValue shr 10 and $3ff;
        R := DataValue shr 0 and $3ff;

        PWordArray(PixelData)^[X * 3] := B;
        PWordArray(PixelData)^[X * 3 + 1] := G;
        PWordArray(PixelData)^[X * 3 + 2] := R;

        BmpData^[X].rgbtBlue   := B shr 2;
        BmpData^[X].rgbtGreen  := G shr 2;
        BmpData^[X].rgbtRed    := R shr 2;
      end;
      Inc(LongInt(Data), FDataLineSize);
      Inc(LongInt(PixelData), FPixelLineSize);
    end;
end;

// RGB 8bit structure
//           |12345678|12345678|12345678|
//           ----------------------------
//           |    R   |    G   |    B   |
procedure TWMImage.RGBFill8Bit;
var
  Data, PixelData: Pointer;
  BmpData: PRGBTripleArray;
  X, Y, I: Integer;
  R, G, B: Byte;
begin
  Data := FData;
  PixelData := FPixelData;

  for Y := 0 to Height - 1 do
  begin
    BmpData := FBitmap.ScanLine[Y];
    for X := 0 to Width - 1 do
    begin
      B := PByteArray(Data)^[X * 3 + 2];
      G := PByteArray(Data)^[X * 3 + 1];
      R := PByteArray(Data)^[X * 3];

      PByteArray(PixelData)^[X * 3] := B;
      PByteArray(PixelData)^[X * 3 + 1] := G;
      PByteArray(PixelData)^[X * 3 + 2] := R;

      BmpData^[X].rgbtBlue   := B;
      BmpData^[X].rgbtGreen  := G;
      BmpData^[X].rgbtRed    := R;
    end;
    Inc(LongInt(Data), FDataLineSize);
    Inc(LongInt(PixelData), FPixelLineSize);
  end;
end;

// RGB 10bit structure
//           |12345678|12345678|12345678|12345678|12345678|12345678|12345678|12345678|
//           -------------------------------------------------------------------------
// Filled A  |    R     |    G     |    B     |
//           -------------------------------------------------------------------------
// Filled B     |    R     |    G     |    B     |
//           -------------------------------------------------------------------------
// Packed    NB2|    R1    |    G1    |    B1    | NB3|    R2    |    G2    |   NB2
//           -------------------------------------------------------------------------
procedure TWMImage.RGBFill10Bit;
var
  Data, PixelData: Pointer;
  BmpData: PRGBTripleArray;
  X, Y, I: Integer;
  R, G, B: Word;
  DataValue: Cardinal;
  ShrValue: Word;

  RemainValue: Cardinal;
  Padding: Integer;
begin
  Data := FData;
  PixelData := FPixelData;

  if FPackingType <> ptPacked then
  begin
    case FPackingType of
      ptFilledA: ShrValue := 2;
      ptFilledB: ShrValue := 0;
      else ShrValue := 0;
    end;
    for Y := 0 to Height - 1 do
    begin
      BmpData := FBitmap.ScanLine[Y];
      for X := 0 to Width - 1 do
      begin
        DataValue := ReadLongValue(FEndianType, PIntegerArray(Data)^[X]);
        B := DataValue shr ShrValue and $3ff;
        G := DataValue shr (ShrValue + 10) and $3ff;
        R := DataValue shr (ShrValue + 20) and $3ff;

        PWordArray(PixelData)^[X * 3] := B;
        PWordArray(PixelData)^[X * 3 + 1] := G;
        PWordArray(PixelData)^[X * 3 + 2] := R;

        BmpData^[X].rgbtBlue   := B shr 2;
        BmpData^[X].rgbtGreen  := G shr 2;
        BmpData^[X].rgbtRed    := R shr 2;
      end;
      Inc(LongInt(Data), FDataLineSize);
      Inc(LongInt(PixelData), FPixelLineSize);
    end;
  end
  else
    for Y := 0 to Height - 1 do
    begin
      BmpData := FBitmap.ScanLine[Y];
      RemainValue := 0;
      Padding := 0;
      I := 0;
      for X := 0 to Width - 1 do
      begin
        case Padding of
          30:
            begin
              DataValue := RemainValue;
              RemainValue := 0;
              Padding := 0;
            end;
          else
            begin
              DataValue := ReadLongValue(FEndianType, PIntegerArray(Data)^[I]);
              DataValue := (DataValue shl (Padding)) or RemainValue;

              Inc(Padding, 2);
              RemainValue := (ReadLongValue(FEndianType, PIntegerArray(Data)^[I]) shr (32 - Padding)) and MASK[Padding];
              Inc(I);
            end;
        end;

        B := DataValue shr 20 and $3ff;
        G := DataValue shr 10 and $3ff;
        R := DataValue shr 0 and $3ff;

        PWordArray(PixelData)^[X * 3] := B;
        PWordArray(PixelData)^[X * 3 + 1] := G;
        PWordArray(PixelData)^[X * 3 + 2] := R;

        BmpData^[X].rgbtBlue   := B shr 2;
        BmpData^[X].rgbtGreen  := G shr 2;
        BmpData^[X].rgbtRed    := R shr 2;
      end;
      Inc(LongInt(Data), FDataLineSize);
      Inc(LongInt(PixelData), FPixelLineSize);
    end;
end;

// RGB 12bit structure
//           |12345678|12345678|12345678|12345678|12345678|12345678|12345678|12345678|
//           -------------------------------------------------------------------------
// Filled A  |     R      | BL |     G      | BL |     B      | BL |
//           -------------------------------------------------------------------------
// Filled B  | BL |     R      | BL |     G      | BL |     B      |
//           -------------------------------------------------------------------------
// Packed    |   NR1  |      G1     |     B1     | NR2|     G2     |    B2      | NR1
//           -------------------------------------------------------------------------
procedure TWMImage.RGBFill12Bit;
var
  Data, PixelData: Pointer;
  BmpData: PRGBTripleArray;
  BmpData1: PByteArray;
  X, Y, I, J, C: Integer;
  R, G, B: Word;
  DataValue: Cardinal;
  ShrValue: Word;

  RemainValue: Cardinal;
  Padding: Integer;
begin
  Data := FData;
  PixelData := FPixelData;

  if FPackingType <> ptPacked then
  begin
    case FPackingType of
      ptFilledA: ShrValue := 4;
      ptFilledB: ShrValue := 0;
      else ShrValue := 0;
    end;

    for Y := 0 to Height - 1 do
    begin
      BmpData := FBitmap.ScanLine[Y];
      for X := 0 to Width - 1 do
      begin
        DataValue := ReadShortValue(FEndianType, PWordArray(Data)^[X * 3 + 2]);
        B := DataValue shr ShrValue and $fff;

        DataValue := ReadShortValue(FEndianType, PWordArray(Data)^[X * 3 + 1]);
        G := DataValue shr ShrValue and $fff;

        DataValue := ReadShortValue(FEndianType, PWordArray(Data)^[X * 3]);
        R := DataValue shr ShrValue and $fff;

        PWordArray(PixelData)^[X * 3] := B;
        PWordArray(PixelData)^[X * 3 + 1] := G;
        PWordArray(PixelData)^[X * 3 + 2] := R;

        BmpData^[X].rgbtBlue   := B shr 4;
        BmpData^[X].rgbtGreen  := G shr 4;
        BmpData^[X].rgbtRed    := R shr 4;
      end;
      Inc(LongInt(Data), FDataLineSize);
      Inc(LongInt(PixelData), FPixelLineSize);
    end;
  end
  else
    for Y := 0 to Height - 1 do
    begin
      BmpData := FBitmap.ScanLine[Y];
      RemainValue := 0;
      Padding := 0;
      I := 0;
      C := 0;
      X := 0;
      while X <= Width - 1 do
      begin
        case Padding of
          24:
            begin
              DataValue := RemainValue;
              RemainValue := 0;
              Padding := 0;
            end;
          else
            begin
              DataValue := ReadLongValue(FEndianType, PIntegerArray(Data)^[I]);
              DataValue := (DataValue shl (Padding)) or RemainValue;

              Inc(Padding, 8);
              RemainValue := (ReadLongValue(FEndianType, PIntegerArray(Data)^[I]) shr (32 - Padding)) and MASK[Padding];
              Inc(I);
            end;
        end;

        for J := 0 to 1 do
        begin
          case J of
            0: ShrValue := 0;
            1: ShrValue := 12;
            else ShrValue := 0;
          end;
          case (C mod 3) of
            0: B := DataValue shr ShrValue and $fff;
            1: G := DataValue shr ShrValue and $fff;
            2:
              begin
                R := DataValue shr ShrValue and $fff;
                PWordArray(PixelData)^[X * 3] := B;
                PWordArray(PixelData)^[X * 3 + 1] := G;
                PWordArray(PixelData)^[X * 3 + 2] := R;

                BmpData^[X].rgbtRed := B shr 4;
                BmpData^[X].rgbtGreen := G shr 4;
                BmpData^[X].rgbtBlue := R shr 4;
                Inc(X);
              end;
          end;
          Inc(C);
        end;
      end;
      Inc(LongInt(Data), FDataLineSize);
      Inc(LongInt(PixelData), FPixelLineSize);
    end;
end;

// RGB 16bit structure
//           |12345678|12345678|12345678|12345678|12345678|12345678|
//           -------------------------------------------------------
//           |        R        |        G        |        B        |
procedure TWMImage.RGBFill16Bit;
var
  Data, PixelData: Pointer;
  BmpData: PRGBTripleArray;
  X, Y, I: Integer;
  R, G, B: Word;
begin
  Data := FData;
  PixelData := FPixelData;

  for Y := 0 to Height - 1 do
  begin
    BmpData := FBitmap.ScanLine[Y];
    for X := 0 to Width - 1 do
    begin
      B := ReadShortValue(FEndianType, PWordArray(Data)^[X * 3 + 2]);
      G := ReadShortValue(FEndianType, PWordArray(Data)^[X * 3 + 1]);
      R := ReadShortValue(FEndianType, PWordArray(Data)^[X * 3]);

      PWordArray(PixelData)^[X * 3] := B;
      PWordArray(PixelData)^[X * 3 + 1] := G;
      PWordArray(PixelData)^[X * 3 + 2] := R;

      BmpData^[X].rgbtBlue   := B shr 8;
      BmpData^[X].rgbtGreen  := G shr 8;
      BmpData^[X].rgbtRed    := R shr 8;
    end;
    Inc(LongInt(Data), FDataLineSize);
    Inc(LongInt(PixelData), FPixelLineSize);
  end;
end;

// RGB 32bit structure
//           |12345678|12345678|12345678|12345678|12345678|12345678|12345678|12345678|
//           -------------------------------------------------------------------------
//           |                 R                 |                 G                 |
procedure TWMImage.RGBFill32Bit;
var
  Data, PixelData: Pointer;
  BmpData: PRGBTripleArray;
  X, Y, I: Integer;
  R, G, B: Cardinal;
begin
  Data := FData;
  PixelData := FPixelData;

  for Y := 0 to Height - 1 do
  begin
    BmpData := FBitmap.ScanLine[Y];
    for X := 0 to Width - 1 do
    begin
      B := ReadLongValue(FEndianType, PIntegerArray(Data)^[X * 3 + 2]);
      G := ReadLongValue(FEndianType, PIntegerArray(Data)^[X * 3 + 1]);
      R := ReadLongValue(FEndianType, PIntegerArray(Data)^[X * 3]);

      PIntegerArray(PixelData)^[X * 3] := B;
      PIntegerArray(PixelData)^[X * 3 + 1] := G;
      PIntegerArray(PixelData)^[X * 3 + 2] := R;

      BmpData^[X].rgbtBlue   := B shr 24;
      BmpData^[X].rgbtGreen  := G shr 24;
      BmpData^[X].rgbtRed    := R shr 24;
    end;
    Inc(LongInt(Data), FDataLineSize);
    Inc(LongInt(PixelData), FPixelLineSize);
  end;
end;

// RGB 64bit structure
//           |12345678|12345678|12345678|12345678|12345678|12345678|12345678|12345678|
//           -------------------------------------------------------------------------
//           |                R-2                |                R-1                |
procedure TWMImage.RGBFill64Bit;
var
  Data, PixelData: Pointer;
  BmpData: PRGBTripleArray;
  X, Y, I: Integer;
  R, G, B: Int64;
begin
  Data := FData;
  PixelData := FPixelData;

  for Y := 0 to Height - 1 do
  begin
    BmpData := FBitmap.ScanLine[Y];
    for X := 0 to Width - 1 do
    begin
      B := ReadLongValue(FEndianType, PIntegerArray(Data)^[X * 3 + 5]);
      B := (B shl 32) or ReadLongValue(FEndianType, PIntegerArray(Data)^[X * 3 + 4]);
      G := ReadLongValue(FEndianType, PIntegerArray(Data)^[X * 3 + 3]);
      G := (B shl 32) or ReadLongValue(FEndianType, PIntegerArray(Data)^[X * 3 + 2]);
      R := ReadLongValue(FEndianType, PIntegerArray(Data)^[X * 3 + 1]);
      R := (B shl 32) or ReadLongValue(FEndianType, PIntegerArray(Data)^[X * 3]);

      PInt64Array(PixelData)^[X * 3] := B;
      PInt64Array(PixelData)^[X * 3 + 1] := G;
      PInt64Array(PixelData)^[X * 3 + 2] := R;

      BmpData^[X].rgbtBlue   := B shr 56;
      BmpData^[X].rgbtGreen  := G shr 56;
      BmpData^[X].rgbtRed    := R shr 56;
    end;
    Inc(LongInt(Data), FDataLineSize);
    Inc(LongInt(PixelData), FPixelLineSize);
  end;
end;

procedure TWMImage.ReadData(AStream: TStream);
var
  Size: Longint;
begin
  AStream.Read(Size, SizeOf(Size));
  ReadStream(AStream, Size);
end;

procedure TWMImage.LoadFromClipboardFormat(AFormat: Word; AData: THandle;
  APalette: HPALETTE);
{$IFDEF REGISTER_TWMImage}
var
  Size: Longint;
  Buffer: Pointer;
  Stream: TMemoryStream;
  Bmp: TBitmap;
begin
  if (AData = 0) then AData := GetClipboardData(AFormat);
  if (AData <> 0) and (AFormat = CF_DPX) then
  begin
    // Get size and pointer to data
    Size := GlobalSize(AData);
    Buffer := GlobalLock(AData);
    try
      Stream := TMemoryStream.Create;
      try
        // Copy data to a stream
        Stream.SetSize(Size);
        Move(Buffer^, Stream.Memory^, Size);
        // Load DPX from stream
        LoadFromStream(Stream);
      finally
        Stream.Free;
      end;
    finally
      GlobalUnlock(AData);
    end;
  end
  else if (AData <> 0) and (AFormat = CF_BITMAP) then
  begin
    // No GIF on clipboard - try loading a bitmap instead
    Bmp := TBitmap.Create;
    try
      Bmp.LoadFromClipboardFormat(AFormat, AData, APalette);
      Assign(Bmp);
    finally
      Bmp.Free;
    end;
  end
  else
    InvalidOperation(@SUnknownClipboardFormat);
end;
{$ELSE}
begin
  InvalidOperation(@SDPXToClipboard);
end;
{$ENDIF}

procedure TWMImage.LoadFromStream(AStream: TStream);
begin
  ReadStream(AStream, AStream.Size - AStream.Position);
end;

procedure TWMImage.SaveToStream(AStream: TStream);
begin
  WriteStream(AStream, False);
end;

procedure TWMImage.AssignTo(Dest: TPersistent);
begin
  if (Dest is TBitmap) or (Dest is TJpegImage) then
    Dest.Assign(Bitmap)
  else
    inherited AssignTo(Dest);
end;

procedure TWMImage.Assign(Source: TPersistent);
begin
  if (Source = Self) then exit;

  if (Source = nil) then FreeImage
  // TWMImage import
  else if (Source is TWMImage) then
  begin
    FreeImage;
    if (TWMImage(Source).Empty) then exit;

    FEndianType := TWMImage(Source).EndianType;
    FHeader := TWMImage(Source).Header;
    FSamplesPerPixel := TWMImage(Source).SamplesPerPixel;
    FBitsPerPixel := TWMImage(Source).BitsPerPixel;
    FPackingType := TWMImage(Source).PackingType;

    FIsImageInfo := TWMImage(Source).IsImageInfo;
    FIsOriginationInfo := TWMImage(Source).IsOriginationInfo;
    FIsFilmInfo := TWMImage(Source).IsFilmInfo;
    FIsTelevisionInfo := TWMImage(Source).IsTelevisionInfo;
    FIsUserDefinedInfo := TWMImage(Source).IsUserDefinedInfo;

    NewImage;

    if (FData <> nil) and (TWMImage(Source).Data <> nil) then
      Move(TWMImage(Source).Data^, FData^, FDataSize);

    FBitmap.Assign(TWMImage(Source).Bitmap);
  end
  // Bitmap import
  else if (Source is TBitmap) then
  begin
    FreeImage;
    if (TBitmap(Source).Empty) then exit;

    FillChar(FHeader, SizeOf(TDpxHeader), #0);
    FHeader.FileInfo.MagicNum := SDPX_MAGIC_NUM;
    FHeader.FileInfo.Offset := 8092;
    FHeader.ImageInfo.PixelsPerLine := TBitmap(Source).Width;
    FHeader.ImageInfo.LinesPerElement := TBitmap(Source).Height;

    FSamplesPerPixel := 3;
    FBitsPerPixel := bp8Bit;
    FPackingType := ptFilledA;

    FIsImageInfo := True;
    FIsOriginationInfo := False;
    FIsFilmInfo := False;
    FIsTelevisionInfo := False;
    FIsUserDefinedInfo := False;

    NewImage;

    FBitmap.Assign(TBitmap(Source));

{        // Copy pixels
        case (PixelFormat) of
          pf8bit: Import8Bit(Fdata);
          pf4bit: Import4Bit(Fdata);
          pf1bit: Import1Bit(Fdata);
        else
//        Error(sUnsupportedBitmap);
          Import24Bit(Fdata);
        end; }
  end;
end;

procedure TWMImage.Draw(ACanvas: TCanvas; const Rect: TRect);
var
  OldPalette: HPalette;
  RestorePalette: Boolean;
  DoHalftone: Boolean;
  Pt: TPoint;
  BPP: Integer;
  MaskDC: HDC;
  Save: THandle;

  Info: TBitmapInfoHeader;
begin
  with Rect, FBitmap do
  begin
    GetBitmapInfoHeader(Handle, Info, PixelFormat);

    if Palette <> 0 then
    begin
      OldPalette := SelectPalette(ACanvas.Handle, Palette, True);
      RealizePalette(ACanvas.Handle);
      RestorePalette := True;
    end;
    BPP := GetDeviceCaps(ACanvas.Handle, BITSPIXEL) * GetDeviceCaps(ACanvas.Handle, PLANES);
    DoHalftone := (BPP <= 8) and (BPP < (Info.biBitCount * Info.biPlanes));
    if DoHalftone then
    begin
      GetBrushOrgEx(ACanvas.Handle, pt);
      SetStretchBltMode(ACanvas.Handle, HALFTONE);
      SetBrushOrgEx(ACanvas.Handle, pt.x, pt.y, @pt);
    end
    else if not Monochrome then
      SetStretchBltMode(ACanvas.Handle, STRETCH_DELETESCANS);
    try
      if Transparent then
      begin
        Save := 0;
        MaskDC := 0;
        try
          MaskDC := CreateCompatibleDC(0);
          Save := SelectObject(MaskDC, MaskHandle);
          TransparentStretchBlt(ACanvas.Handle, Left, Top, Right - Left,
            Bottom - Top, Canvas.Handle, 0, 0, Info.biWidth,
            Info.biHeight, MaskDC, 0, 0);
        finally
          if Save <> 0 then SelectObject(MaskDC, Save);
          if MaskDC <> 0 then DeleteDC(MaskDC);
        end;
      end
      else
        StretchBlt(ACanvas.Handle, Left, Top, Right - Left, Bottom - Top,
          Canvas.Handle, 0, 0, Info.biWidth,
          Info.biHeight, ACanvas.CopyMode);
    finally
      if RestorePalette then
        SelectPalette(ACanvas.Handle, OldPalette, True);
    end;
  end;
end;

function TWMImage.Equals(Graphic: TGraphic): Boolean;
begin
  Result := (Graphic = self);
end;

initialization
{$IFDEF REGISTER_TWMImage}
  TPicture.RegisterFileFormat('DPX', SDPXImageFile, TWMImage);
  CF_DPX := RegisterClipboardFormat(PChar(SDPXImageFile));
  TPicture.RegisterClipboardFormat(CF_DPX, TWMImage);
{$ENDIF}

finalization
{$IFDEF REGISTER_TWMImage}
  TPicture.UnregisterGraphicClass(TWMImage);
{$ENDIF}
end.
