{$I WMTools.inc}

unit WMProfileUtils;

interface

uses
  System.SysUtils, System.Classes, System.Variants,
  Vcl.Controls, Vcl.StdCtrls,
  Winapi.Windows, Winapi.Messages, Winapi.DirectShow9, Winapi.WMF9,
  Winapi.MMSystem;

resourcestring
  IDS_Fatal_error         = 'An unexpected error has occured, and GenProfile may be unstable.  Please restart this program.';
  IDS_Audio               = 'Audio';
  IDS_Video               = 'Video';
  IDS_Script              = 'Script';
  IDS_Image               = 'Image';
  IDS_Web                 = 'Web';
  IDS_File                = 'File';
  IDS_Stream_in_multiple_mutexes_error
                          = 'One or more of the streams are in another bitrate mutex.  A stream can only be in 1 bitrate mutex at a time.  The conflicting streams have been removed.';
  IDS_Stream_remove_from_mutexes
                          = 'Selected stream has been removed from any mutual exclusion objects.';

  IDS_1Pass_CBR   = 'One pass, constant bit rate(CBR)';
  IDS_2Pass_CBR   = 'Two pass, constant bit rate(CBR)';
  IDS_1Pass_Quality_based_VBR   = 'One pass, variable bit rate(VBR) quality';
  IDS_2Pass_Constrained_VBR     = 'Two pass, variable bit rate(VBR) constrained';
  IDS_2Pass_Unconstrained_VBR   = 'Two pass, variable bit rate(VBR) unconstrained';

  IDS_Quality_based_VBR   = 'Quality';
  IDS_Constrained_VBR     = 'Constrained';
  IDS_Unconstrained_VBR   = 'Unconstrained';

  IDS_No_IWMCodecInfo3_error
                          = 'Unable to create the IWMCodecInfo3 object. Please make sure that you have installed the correct version of the WMFSDK.  This program will now terminate.';
  IDS_Cant_create_profile_error
                          = 'There was a problem creating the profile.  The profile was not saved.';
  IDS_Profile_saved       = 'Profile saved successfully!';

  IDS_No_audio_formats_error
                          = 'There are no formats supported on any audio codec!';
  IDS_No_video_formats_error
                          = 'There are no formats supported on any video codec!';
  IDS_Multiple_stream_types_in_mutex_error 
                          = 'One or more of the streams are not the same type.  All streams in the mutex should be the same type (audio, video, etc.).  Defaulting to streams that match the first selected stream.';
  IDS_Stream_directions   = 'Select the settings for the stream, first choosing the type of stream, then the codec, then the format settings (if applicable)';
  IDS_String_load_error   = 'There was an error loading a string resource!';
  IDS_Mutex_directions    = 'All highlighted streams are in the mutex.  Use the mouse/keyboard to select streams to put in the mutex.';
  IDS_Bandwidth_directions
                          = 'All highlighted streams are sharing bandwidth.  Use the mouse/keyboard to select / remove streams.';
  IDS_Prioritization_directions 
                          = 'The streams at the top of the list have the highest prioritity.  Move a stream by selecting it and using the = ''up'' and = ''down'' buttons.';

  IDS_ComplexityLiveFast  = 'Live Fast';
  IDS_ComplexityLiveNormal
                          = 'Live Normal';
  IDS_ComplexityOfflineFast
                          = 'Offline Fast';
  IDS_ComplexityOfflineNormal
                          = 'Offline Normal';
  IDS_ComplexityOfflineSlow
                          = 'Offline Slow';

  IDS_Progressive         = 'Progressive';
  IDS_InterlacedTop       = 'Interlace - Upper field first';
  IDS_InterlacedBottom    = 'Interlace - Lower field first';

  IDS_Invalid_Bitrate     = 'Bitrate should be between 4k and 2000k.';
  IDS_Invalid_MaxBitrate  = 'Max bitrate should be grater then this bitrate.';

  IDS_Invalid_BufferWindow
                          = 'Buffer window should be between 1 to 100.';

  IDS_Invalid_KeyframeSecond
                          = 'Key frame spacing should be between 0 and 100.';

type
  // Enumeration of the different kinds of streams
  TStreamType = (
	  ST_Unknown,		              // Unknown streamtype
    ST_Audio,                   // Audio stream
    ST_Video,                   // Video stream
    ST_Script,                  // Script stream
    ST_Image,                   // Image stream
    ST_Web,                     // Web stream
    ST_File,                    // File stream
    ST_Arbitrary                // Arbitrary data stream
    );

{  TVideoVbrMode = (
    VBR_OFF,                    // VBR is not used (CBR)
    VBR_QUALITYBASED,           // Quality based VBR, generally one pass encoding
    VBR_CONSTRAINED,            // Constrain the Peak Bitrate and also ( optionally ) the peak bufferwindow, 2 Pass
    VBR_UNCONSTRAINED           // No constraint on the Peak Bitrate, generally 2 pass
    );
}
  TVBRMode = (
    VBR_OFF,                    // VBR is not used (CBR)
    VBR_QUALITYBASED,           // Quality based VBR, generally one pass encoding
    VBR_CONSTRAINED,            // Constrain the Peak Bitrate and also ( optionally ) the peak bufferwindow, 2 Pass
    VBR_UNCONSTRAINED           // No constraint on the Peak Bitrate, generally 2 pass
    );

  TCodingMethod = (
    CBR_1PASS,                  // VBR is not used (CBR)
    CBR_2PASS,                  // VBR is not used (CBR)
    VBR_1PASS_QUALITYBASED,     // Quality based VBR, generally one pass encoding
    VBR_2PASS_CONSTRAINED,      // Constrain the Peak Bitrate and also ( optionally ) the peak bufferwindow, 2 Pass
    VBR_2PASS_UNCONSTRAINED     // No constraint on the Peak Bitrate, generally 2 pass
    );

  TMutexType = (
    MT_Bitrate,                 // Exclude the streams based on bitrate
    MT_Language,                // Exclude the streams based on language
    MT_Presentation             // Exclude the streams based on the presentation format (for example, different aspect ratios)
    );

  TPixelFormat = record
    GUIDFormat: PGUID;
    FourCC: Cardinal;
    BitsPerPixel: Word;
  end;

  TComplexityType = (
    CT_None,
    CT_LiveFast,
    CT_LiveNormal,
    CT_OfflineFast,
    CT_OfflineNormal,
    CT_OfflineSlow
    );

  TDecoderComplexityType = (
    DT_Auto,                    // AU 자동
    DT_MainProfile,             // MP 기본
    DT_SimpleProfile,           // SP 단순
    DT_ComplexProfile           // CP 복잡
    );

  TFrameType = (
    FT_Progressive,
    FT_Interlaced_BottomFieldFirst,
    FT_Interlaced_TopFieldFirst,
    FT_Deinterlace,
    FT_Inverse_Telecine_Auto,
    FT_Inverse_Telecine_AA_Bottom,
    FT_Inverse_Telecine_BB_Bottom,
    FT_Inverse_Telecine_BC_Bottom,
    FT_Inverse_Telecine_CD_Bottom,
    FT_Inverse_Telecine_DD_Bottom,
    FT_Inverse_Telecine_AA_Top,
    FT_Inverse_Telecine_BB_Top,
    FT_Inverse_Telecine_BC_Top,
    FT_Inverse_Telecine_CD_Top,
    FT_Inverse_Telecine_DD_Top
    );

  TPixelAspectRatio = (
    PAR_Square,
    PAR_D1_DV_NTSC,
    PAR_D1_DV_NTSC_Wide,
    PAR_D1_DV_PAL,
    PAR_D1_DV_PAL_Wide,
    PAR_Anamorphic,
    PAR_HD_Anamorphic,
    PAR_DVCPRO_HD
    );

const
  PixelFormats: array [0..8] of TPixelFormat = (
    (GUIDFormat: @WMMEDIASUBTYPE_RGB555; FourCC: BI_RGB; BitsPerPixel: 16),
    (GUIDFormat: @WMMEDIASUBTYPE_RGB24; FourCC: BI_RGB; BitsPerPixel: 24),
    (GUIDFormat: @WMMEDIASUBTYPE_RGB32; FourCC: BI_RGB; BitsPerPixel: 32),
    (GUIDFormat: @WMMEDIASUBTYPE_I420; FourCC: $30323449; BitsPerPixel: 12),
    (GUIDFormat: @WMMEDIASUBTYPE_IYUV; FourCC: $56555949; BitsPerPixel: 12),
    (GUIDFormat: @WMMEDIASUBTYPE_YV12; FourCC: $32315659; BitsPerPixel: 12),
    (GUIDFormat: @WMMEDIASUBTYPE_YUY2; FourCC: $32595559; BitsPerPixel: 16),
    (GUIDFormat: @WMMEDIASUBTYPE_UYVY; FourCC: $59565955; BitsPerPixel: 16),
    (GUIDFormat: @WMMEDIASUBTYPE_YVYU; FourCC: $55595659; BitsPerPixel: 16));

  WaveFrequency: array [0..10] of Cardinal = (8000, 11025, 12000, 16000, 22050, 24000, 32000, 44100, 48000, 88200, 96000);

  KeyFrameSpacings: array [0..15] of Cardinal = (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 20, 30, 40, 50, 100);

  BufferWindows: array [0..14] of Cardinal = (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 20, 30, 40, 50, 100);

  VBR_OFFSET = 5000; // The offset used to tell if a particular format is VBR and how many passes it is

  function CopyMediaType(var Destination: PWMMediaType; const Source: PWMMediaType): HRESULT;
  function EnsureIWMCodecInfo3(var CodecInfo3: IWMCodecInfo3): HRESULT;
  function SetCodecVBRSettings(var CodecInfo3: IWMCodecInfo3; CodecType: TGUID; CodecIndex: Cardinal; VBR: BOOL; VBRPasses: Cardinal): HRESULT;
  function SetStreamLanguage(var StreamConfig: IWMStreamConfig; Language: LCID): HRESULT;

  { Functions that create media types for the various stream types }
  function CreateUncompressedAudioMediaType(var PMediaType: PWMMediaType; SamplesPerSecond: Cardinal; NumChannels, BitsPerSample: Word): HRESULT;
  function CreateVideoMediaType(var PMediaType: PWMMediaType; var CodecInfo3: IWMCodecInfo3; CodecIndex, Width, Height, Bitrate: Cardinal; FPS: Double;  VBR: BOOL; NumberOfPasses: Cardinal): HRESULT;
  function CreateUncompressedVideoMediaType(var PMediaType: PWMMediaType; FormatGUID: TGUID; FourCC: Cardinal; BitsPerPixel: Word; PaletteData: PByte; PaletteDataSize, Width, Height: Cardinal; FPS: Double): HRESULT;
  function CreateScriptMediaType(var PMediaType: PWMMediaType): HRESULT;
  function CreateImageMediaType(var PMediaType: PWMMediaType; Width, Height, Bitrate: Cardinal): HRESULT;
  function CreateWebMediaType(var PMediaType: PWMMediaType): HRESULT;
  function CreateFileMediaType(var PMediaType: PWMMediaType): HRESULT;

  // Functions that create various stream types
  function CreateAudioStream(var StreamConfig: IWMStreamConfig; var CodecInfo3: IWMCodecInfo3; Profile: IWMProfile;
                             BufferWindow, CodecIndex, FormatIndex: Cardinal;
                             CodingMethod: TCodingMethod; VBRQuality, MaxBitrate, MaxBufferWindow: Cardinal; Language: LCID): HRESULT;
  function CreateUncompressedAudioStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; SamplesPerSecond: Cardinal; NumChannels, BitsPerSample: Word; Language: LCID): HRESULT;
  function CreateVideoStream(var StreamConfig: IWMStreamConfig; var CodecInfo3: IWMCodecInfo3; Profile: IWMProfile;
                             CodecIndex, Bitrate, BufferWindow, Width, Height, Quality, SecPerKey: Cardinal; DecoderComplexity: TDecoderComplexityType; FPS: Double;
                             CodingMethod: TCodingMethod; VBRQuality, MaxBitrate, MaxBufferWindow: Cardinal;
                             FrameType: TFrameType; PixelAspectRatio: TPixelAspectRatio; Language: LCID): HRESULT;
  function CreateUncompressedVideoStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; FormatGUID: TGUID; FourCC: Cardinal; BitsPerPixel: Word; PaletteData: PByte; PaletteDataSize, Width, Height, FPS: Cardinal; Language: LCID): HRESULT;
  function CreateScriptStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; Bitrate, BufferWindow: Cardinal; Language: LCID): HRESULT;
  function CreateImageStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; Bitrate, BufferWindow, Width, Height: Cardinal; Language: LCID): HRESULT;
  function CreateWebStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; Bitrate, BufferWindow: Cardinal; Language: LCID): HRESULT;
  function CreateFileStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; Bitrate, BufferWindow: Cardinal; MaxFilenameLength: Word; Language: LCID): HRESULT;

  function CreateMediaTypeForFormat(var PMediaType: PWMMediaType; var CodecInfo3: IWMCodecInfo3; var FormatConfig: IWMStreamConfig; CodecType: TGUID; CodecIndex, FormatIndex: Cardinal; VBR: BOOL; VBRPasses: Cardinal): HRESULT; overload;
  function CreateMediaTypeForFormat(var PMediaType: PWMMediaType; var CodecInfo3: IWMCodecInfo3; var FormatConfig: IWMStreamConfig; CodecType: TGUID; CodecIndex, FormatIndex: Cardinal): HRESULT; overload;

  function WriteProfileAsPRX(Filename: PChar; ProfileData: PWideChar; ProfileDataLength: Cardinal): HRESULT;
  function AddSMPTEExtensionToStream(Stream: IWMStreamConfig): HRESULT;
  function GetUncompressedWaveFormatCount(var Count: Cardinal): HRESULT;
  function GetUncompressedWaveFormat(Index: Cardinal; var SamplesPerSecond: Cardinal; var NumChannels, BitsPerSample: Word): HRESULT;
  function GetUncompressedPixelFormatCount(var Count: Cardinal): HRESULT;
  function GetUncompressedPixelFormat(Index: Cardinal; var FormatGUID: TGUID; var FourCC: Cardinal; var BitsPerPixel: Word): HRESULT;

type
  TProfileObjectType = (
    OT_Unknown = 0,
    OT_Stream = $1,
    OT_Mutex = $2,
    OT_StreamPrioritization = $4,
    OT_BandwidthSharing = $8
    );

  TProfileObject = class(TObject)
  private
    FProfileObjectType: TProfileObjectType;
  public
    constructor Create;
    destructor Destroy; virtual;
    function NotifyObjectDeleted(ProfileObject: TProfileObject): HRESULT; virtual;
    procedure PrepareForDeletion; virtual;
    property ProfileObjectType: TProfileObjectType read FProfileObjectType;
  end;

  TStream = class(TProfileObject)
  private
    FDependentObjects: TList;
    FStreamName: String;
    FStreamType: TStreamType;
    FStreamFormatIndex: Cardinal;
    FStreamFormatStringIndex: Cardinal;
    FStreamBufferWindow: Cardinal;
    FVideoWidth: Cardinal;
    FVideoHeight: Cardinal;
    FStreamBitrate: Cardinal;
    FVideoFPS: Cardinal;
    FVideoSecondsPerKeyframe: Cardinal;
    FVideoQuality: Cardinal;
    FArbitraryType: TGUID;
    FDecoderComplexityType: TDecoderComplexityType;
    FIsVBR: Boolean;
    FCodingMethod: TCodingMethod;
    FVideoMaxBitrate: Cardinal;
    FVideoMaxBufferWindow: Cardinal;
    FIsSMPTE: Boolean;
    FIsUncompressed: Boolean;
    FStreamNumber: Word;
    FStreamCodecIndex: Cardinal;
    FVBRQuality: Cardinal;
    FPixelFormatIndex: Cardinal;
    FPixelFormatStringIndex: Cardinal;
    FWaveFormatIndex: Cardinal;
    FWaveFormatStringIndex: Cardinal;
    FFrameType: TFrameType;
    FAspectRatio: Double;
    FLanguageLCID: Cardinal;

    procedure SetStreamName(Value: String);
    procedure SetStreamType(Value: TStreamType);
    procedure SetStreamFormatIndex(Value: Cardinal);
    procedure SetStreamFormatStringIndex(Value: Cardinal);
    procedure SetStreamBufferWindow(Value: Cardinal);
    procedure SetVideoWidth(Value: Cardinal);
    procedure SetVideoHeight(Value: Cardinal);
    procedure SetStreamBitrate(Value: Cardinal);
    procedure SetVideoFPS(Value: Cardinal);
    procedure SetVideoQuality(Value: Cardinal);
    procedure SetVideoSecondsPerKeyframe(Value: Cardinal);
    procedure SetArbitraryType(Value: TGUID);
    procedure SetDecoderComplexityType(Value: TDecoderComplexityType);
    procedure SetIsVBR(Value: Boolean);
    procedure SetCodingMethod(Value: TCodingMethod);
    procedure SetVideoMaxBitrate(Value: Cardinal);
    procedure SetVideoMaxBufferWindow(Value: Cardinal);
    procedure SetIsSMPTE(Value: Boolean);
    procedure SetIsUncompressed(Value: Boolean);
    procedure SetStreamNumber(Value: Word);  // Only used during profile creation process
    procedure SetStreamCodecIndex(Value: Cardinal);
    procedure SetVBRQuality(Value: Cardinal);
    procedure SetPixelFormatIndex(Value: Cardinal);
    procedure SetPixelFormatStringIndex(Value: Cardinal);
    procedure SetWaveFormatIndex(Value: Cardinal);
    procedure SetWaveFormatStringIndex(Value: Cardinal);
    procedure SetFrameType(Value: TFrameType);
    procedure SetAspectRatio(Value: Double);
    procedure SetLanguageLCID(Value: Cardinal);
  public
    constructor Create;
    destructor Destroy; override;
    function NotifyObjectDeleted(ProfileObject: TProfileObject): HRESULT; override;
    procedure PrepareForDeletion; override;

    function AddDependent(var ProfileObject: TProfileObject): HResult;
    function RemoveDependent(var ProfileObject: TProfileObject): HResult;
    function DependentCount: Cardinal;
    function GetDependent(Index: Integer; var ProfileObject: TProfileObject): HResult;

    property ProfileObjectType;
    property StreamName: String read FStreamName write SetStreamName;
    property StreamType: TStreamType read FStreamType write SetStreamType;
    property StreamFormatIndex: Cardinal read FStreamFormatIndex write SetStreamFormatIndex;
    property StreamFormatStringIndex: Cardinal read FStreamFormatStringIndex write SetStreamFormatStringIndex;
    property StreamBufferWindow: Cardinal read FStreamBufferWindow write SetStreamBufferWindow;
    property VideoWidth: Cardinal read FVideoWidth write SetVideoWidth;
    property VideoHeight: Cardinal read FVideoHeight write SetVideoHeight;
    property StreamBitrate: Cardinal read FStreamBitrate write SetStreamBitrate;
    property VideoFPS: Cardinal read FVideoFPS write SetVideoFPS;
    property VideoQuality: Cardinal read FVideoQuality write SetVideoQuality;
    property VideoSecondsPerKeyframe: Cardinal read FVideoSecondsPerKeyframe write SetVideoSecondsPerKeyframe;
    property ArbitraryType: TGUID read FArbitraryType write SetArbitraryType;
    property DecoderComplexityType: TDecoderComplexityType read FDecoderComplexityType write SetDecoderComplexityType;
    property IsVBR: Boolean read FIsVBR write SetIsVBR;
    property CodingMethod: TCodingMethod read FCodingMethod write SetCodingMethod;
    property VideoMaxBitrate: Cardinal read FVideoMaxBitrate write SetVideoMaxBitrate;
    property VideoMaxBufferWindow: Cardinal read FVideoMaxBufferWindow write SetVideoMaxBufferWindow;
    property IsSMPTE: Boolean read FIsSMPTE write SetIsSMPTE;
    property IsUncompressed: Boolean read FIsUncompressed write SetIsUncompressed;
    property StreamNumber: Word read FStreamNumber write SetStreamNumber; // Only used during profile creation process
    property StreamCodecIndex: Cardinal read FStreamCodecIndex write SetStreamCodecIndex;
    property VBRQuality: Cardinal read FVBRQuality write SetVBRQuality;
    property PixelFormatIndex: Cardinal read FPixelFormatIndex write SetPixelFormatIndex;
    property PixelFormatStringIndex: Cardinal read FPixelFormatStringIndex write SetPixelFormatStringIndex;
    property WaveFormatIndex: Cardinal read FWaveFormatIndex write SetWaveFormatIndex;
    property WaveFormatStringIndex: Cardinal read FWaveFormatStringIndex write SetWaveFormatStringIndex;
    property FrameType: TFrameType read FFrameType write SetFrameType;
    property AspectRatio: Double read FAspectRatio write SetAspectRatio;
    property LanguageLCID: Cardinal read FLanguageLCID write SetLanguageLCID;
  end;

  TMutex = class(TProfileObject)
  private
    FStreamsInMutex: TList;
    FMutexType: TMutexType;
    procedure SetMutexType(Value: TMutexType);
  public
    constructor Create;
    destructor Destroy; override;
    function NotifyObjectDeleted(ProfileObject: TProfileObject): HRESULT; override;
    procedure PrepareForDeletion; override;

    function AddStream(Stream: TStream): HResult;
    function RemoveStream(var Stream: TStream): HResult;
    function InObject(Stream: TStream): Boolean;
    function RemoveAllStreams: HResult;
    function GetStream(StreamIndex: Integer; var Stream: TStream): HResult;
    function StreamCount: Integer;


    property ProfileObjectType;
    property MutexType: TMutexType read FMutexType write SetMutexType;
  end;

  TStreamPrioritizationObject = class(TProfileObject)
  private
    FStreamPriorities: TList;
    FMandatoryStreams: TList;
  public
    constructor Create;
    destructor Destroy; override;
    function NotifyObjectDeleted(ProfileObject: TProfileObject): HRESULT; override;
    procedure PrepareForDeletion; override;

    function AddStream(Stream: TStream): HResult;
    function SetStreamMandatory(var Stream: TStream; IsMandatory: Boolean): HResult;
    function ClearMandatoryStreams: HResult;
    function GetStreamMandatory(Stream: TStream; var IsMandatory: Boolean): HResult;
    function IncreasePriority(Stream: TStream): HResult;
    function DecreasePriority(Stream: TStream): HResult;
    function GetStreamWithPriority(PriorityIndex: Integer; var Stream: TStream): HResult;
    function StreamCount: Integer;

    property ProfileObjectType;
  end;

  TBandwidthSharingObject = class(TProfileObject)
  private
    FStreamsSharingBandwidth: TList;
    FBufferWindow: Cardinal;
    FBandwidthSharingType: TGUID;
    FSharedBitrate: Cardinal;

	  procedure SetSharedBitrate(Value: Cardinal);
	  procedure SetBufferWindow(Value: Cardinal);
	  procedure SetBandwidthSharingType(Value: TGUID);
  public
    constructor Create;
    destructor Destroy; override;
    function NotifyObjectDeleted(ProfileObject: TProfileObject): HRESULT; override;
    procedure PrepareForDeletion; override;

    function AddStream(Stream: TStream): HResult;
    function RemoveStream(var Stream: TStream): HResult;
    function InObject(Stream: TStream): Boolean;
    function RemoveAllStreams: HResult;
    function GetStream(StreamIndex: Integer; var Stream: TStream): HResult;
    function StreamCount: Integer;

    property ProfileObjectType;

	  property BufferWindow: Cardinal read FBufferWindow write SetBufferWindow;
	  property BandwidthSharingType: TGUID read FBandwidthSharingType write SetBandwidthSharingType;
	  property SharedBitrate: Cardinal read FSharedBitrate write SetSharedBitrate;
  end;
  
implementation

//------------------------------------------------------------------------------
// Name: CopyMediaType()
// Desc: Allocates memory for a WM_MEDIA_TYPE and its format data and
//       copies an existing media type into it.
//------------------------------------------------------------------------------
function CopyMediaType(var Destination: PWMMediaType; const Source: PWMMediaType): HRESULT;
var
a: Integer;
begin
  if Source = nil then
  begin
    Result := E_NOTIMPL;
    exit;
  end;

  // Create enough space for the media type and its format data
//  a := SizeOf(TWMMediaType) + Source^.cbFormat;
//  ShowMessage(IntToStr(a));
//  Destination := GetMemory(SizeOf(TWMMediaType) + Source^.cbFormat);
  Destination := GetMemory(SizeOf(TWMMediaType));
  if Destination = nil then
  begin
    Result := E_OUTOFMEMORY;
    exit;
  end;
  Destination^.pbFormat := GetMemory(Source^.cbFormat);

  // Copy the media type and the format data
  CopyMemory(Destination, Source, SizeOf(TWMMediaType));
//  Destination^.pbFormat := PByte(Destination)) + SizeOf(TWMMediaType));
  CopyMemory(Destination^.pbFormat, Source^.pbFormat, SizeOf(Source^.cbFormat));
end;

//------------------------------------------------------------------------------
// Name: EnsureIWMCodecInfo3()
// Desc: Creates an IWMCodecInfo3 interface if none exists, and ensures
//       an outstanding reference either way.  This way the IWMCodecInfo3
//       object is guaranteed to exist and isn't released too many times.
//------------------------------------------------------------------------------
function EnsureIWMCodecInfo3(var CodecInfo3: IWMCodecInfo3): HRESULT;
var
  ProfileManager: IWMProfileManager;
begin
  WMCreateProfileManager(ProfileManager);
  Result := ProfileManager.QueryInterface(IID_IWMCodecInfo3, CodecInfo3);
end;

//------------------------------------------------------------------------------
// Name: SetCodecVBRSettings()
// Desc: Enables VBR with the specified number of passes, or disables it.
//------------------------------------------------------------------------------
function SetCodecVBRSettings(var CodecInfo3: IWMCodecInfo3; CodecType: TGUID; CodecIndex: Cardinal; VBR: BOOL; VBRPasses: Cardinal): HRESULT;
var
  H: HResult;
  A: WMT_ATTR_DATATYPE;
  D, C: DWORD;
begin
  if CodecInfo3 = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  Result := CodecInfo3.SetCodecEnumerationSetting(CodecType, CodecIndex, g_wszVBREnabled, WMT_TYPE_BOOL, PByte(@VBR), SizeOf(BOOL));
  if Failed(Result) then
  begin
    // If VBR is requested, then it's a problem, but otherwise the codec may just not support VBR
    if not (VBR) and (Result = NS_E_UNSUPPORTED_PROPERTY) then Result := S_OK
    else exit;
  end;

  if VBR then Result := CodecInfo3.SetCodecEnumerationSetting(CodecType, CodecIndex, g_wszNumPasses, WMT_TYPE_DWORD, PByte(@VBRPasses), SizeOf(DWORD));
  if Failed(Result) then exit;

{//  H := CodecInfo3.GetCodecEnumerationSetting(CodecType, CodecIndex, g_wszNumPasses, A, nil, C);
//  if Failed(H) then exit;
  A := WMT_TYPE_DWORD;
{  C := 4;
//  D := 2; }
{  C := SizeOf(D);
  H := CodecInfo3.GetCodecEnumerationSetting(CodecType, CodecIndex, g_wszNumPasses, A, PByte(@D), C);
  if Failed(H) then exit;  }
end;

//------------------------------------------------------------------------------
// Name: SetStreamLanguage()
// Desc: Sets the language in the stream configuration.
//------------------------------------------------------------------------------
function SetStreamLanguage(var StreamConfig: IWMStreamConfig; Language: LCID): HRESULT;
var
  StreamConfig3: IWMStreamConfig3;
//  MultiLanguage: IMultiLanguage;
  LanguageBSTR: WideString;
begin
{  Result := CoCreateInstance(CLSID_CMultiLanguage, nil, CLSCTX_ALL, IID_IMultiLanguage, MultiLanguage);
  if Failed(Result) then exit;

  Result := MultiLanguage.GetRfc1766FromLcid(Language, Language);
  if Failed(Result) then exit; }

  Result := StreamConfig.QueryInterface(IID_IWMStreamConfig3, StreamConfig3);
  if Failed(Result) then exit;

  Result := StreamConfig3.SetLanguage(PWideChar(LanguageBSTR));
  if Failed(Result) then exit;

//  MultiLanguage := nil;
  StreamConfig3 := nil;
end;

{ Functions that create media types for the various stream types }
//------------------------------------------------------------------------------
// Name: CreateUncompressedAudioMediaType()
// Desc: Initializes a WM_MEDIA_TYPE for uncompressed audio.
//------------------------------------------------------------------------------
function CreateUncompressedAudioMediaType(var PMediaType: PWMMediaType; SamplesPerSecond: Cardinal; NumChannels, BitsPerSample: Word): HRESULT;
var
  UncompressedAudioMediaType: TWMMediaType;
  UncompressedAudioWaveFormatEx: TWaveFormatEx;
begin
  // pCodecInfo3 is allowed to be NULL, since CreateMediatypeForFormat calls EnsureIWMCodecInfo3

  // Setup the local copy of the uncompressed media type
//  ZeroMemory(@UncompressedAudioMediaType, SizeOf(TWMMediaType));
  FillChar(UncompressedAudioMediaType, SizeOf(TWMMediaType), #0);
  with UncompressedAudioMediaType do
  begin
    majortype := WMMEDIATYPE_Audio;
    subtype := WMMEDIASUBTYPE_PCM;
    bFixedSizeSamples := True;
    bTemporalCompression := False;
    lSampleSize := NumChannels * BitsPerSample div 8;
    formattype := WMFORMAT_WaveFormatEx;
    pUnk := nil;
    cbFormat := SizeOf(TWaveFormatEx);
    pbFormat := PByte(@UncompressedAudioWaveFormatEx);
  end;

  // Configure the WAVEFORMATEX structure for the uncompressed audio
//  ZeroMemory(@UncompressedAudioWaveFormatEx, SizeOf(TWaveFormatEx));
  FillChar(UncompressedAudioWaveFormatEx, SizeOf(TWaveFormatEx), #0);
  with UncompressedAudioWaveFormatEx do
  begin
    wFormatTag := 1;
    nChannels := NumChannels;
    nSamplesPerSec := SamplesPerSecond;
    nAvgBytesPerSec := SamplesPerSecond * (NumChannels * BitsPerSample div 8);
    nBlockAlign := NumChannels * BitsPerSample div 8;
    wBitsPerSample := BitsPerSample;
    cbSize := SizeOf(TWaveFormatEx);
  end;

  // Return a copy of the media type to the caller, since the mediatype is on the stack
  Result := CopyMediaType(PMediaType, @UncompressedAudioMediaType);
  if Failed(Result) then exit;
end;

//------------------------------------------------------------------------------
// Name: CreateVideoMediaType()
// Desc: Initializes a WM_MEDIA_TYPE for video.
//------------------------------------------------------------------------------
function CreateVideoMediaType(var PMediaType: PWMMediaType; var CodecInfo3: IWMCodecInfo3; CodecIndex, Width, Height, Bitrate: Cardinal; FPS: Double; VBR: BOOL; NumberOfPasses: Cardinal): HRESULT;
var
  PVideoMediaType: PWMMediaType;
  PVideoInfoHeader: PWMVideoInfoHeader;
  FormatConfig: IWMStreamConfig;
begin
  // pCodecInfo3 is allowed to be NULL, since CreateMediatypeForFormat calls EnsureIWMCodecInfo3
  // Get the mediatype for the codec
  Result := CreateMediatypeForFormat(PVideoMediaType, CodecInfo3, FormatConfig, WMMEDIATYPE_Video, CodecIndex, 0, VBR, NumberOfPasses);
  if Failed(Result) then exit;

  try
    // Configure the WMVIDEOINFOHEADER structure of the media type
    PVideoInfoHeader := PWMVideoInfoHeader(PVideoMediaType^.pbFormat);
    with PVideoInfoHeader^ do
    begin
      dwBitrate := Bitrate;
      rcSource.right := Width;
      rcSource.bottom := Height;
      rcTarget.right := Width;
      rcTarget.bottom := Height;
      bmiHeader.biWidth := Width;
      bmiHeader.biHeight := Height;

      AvgTimePerFrame := Trunc(10000000 / FPS);
    end;

    // Return a copy of the media type to the caller
    Result := CopyMediaType(PMediaType, PVideoMediaType);
    if Failed(Result) then exit;
  finally
    if PVideoMediaType <> nil then FreeMemory(PVideoMediaType);
  end;
end;

//------------------------------------------------------------------------------
// Name: CreateUncompressedVideoMediaType()
// Desc: Initializes a WM_MEDIA_TYPE for uncompressed video.
//------------------------------------------------------------------------------
function CreateUncompressedVideoMediaType(var PMediaType: PWMMediaType; FormatGUID: TGUID; FourCC: Cardinal; BitsPerPixel: Word; PaletteData: PByte; PaletteDataSize, Width, Height: Cardinal; FPS: Double): HRESULT;
const
  BITFIELD_DATA_SIZE = SizeOf(RGBQUAD) * 3;
var
  UncompressedVideoMediaType: TWMMediaType;
  PUncompressedVideoInfoHeader: PWMVideoInfoHeader;
  FormatData: PByte;
  FormatDataSize: Cardinal;
  MaxColors: Cardinal;
  PalettePresent: Boolean;
  PostVIHData: PByte;
  ExpectedPostVIHDataSize: Cardinal;
  BitfieldsPresent: Boolean;
begin
  // pCodecInfo3 is allowed to be NULL, since CreateMediatypeForFormat calls EnsureIWMCodecInfo3

  // The width must be on a byte boundry
  if (Width * BitsPerPixel mod 8) <> 0 then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  // The width, height, and frames per second must all be non-zero
  if (Width = 0) or (Height = 0) or (FPS < 1000) then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  // Allocate space for the format data ( WMVIDEOINFOHEADER + pallete data )
  FormatDataSize := SizeOf(TWMVideoInfoHeader);
  ExpectedPostVIHDataSize := 0;

  // If there are <= 8 bits / pixel, then there needs to be palette data following the WMVIDEOINFOHEADER
  PalettePresent := (BitsPerPixel <= 8);
  if PalettePresent then
  begin
    MaxColors := (1 shl BitsPerPixel);
    ExpectedPostVIHDataSize := SizeOf(RGBQUAD) * MaxColors;
  end;

  // If the format uses bitfields, then make sure the data is following
  BitfieldsPresent := (BI_BITFIELDS = FourCC);
  if BitfieldsPresent then ExpectedPostVIHDataSize := BITFIELD_DATA_SIZE;

  if PalettePresent or BitfieldsPresent then
  begin
    Inc(FormatDataSize, ExpectedPostVIHDataSize);
    if (PaletteData = nil) or (PaletteDataSize <> ExpectedPostVIHDataSize) then
    begin
      Result := E_INVALIDARG;
      exit;
    end;
  end;

  FormatData := GetMemory(FormatDataSize);
  if FormatData = nil then
  begin
    Result := E_OUTOFMEMORY;
    exit;
  end;

  try
    ZeroMemory(FormatData, FormatDataSize);
//    PostVIHData := FormatData + SizeOf(TWMVideoInfoHeader);
    PostVIHData := FormatData;
    Inc(PostVIHData, SizeOf(TWMVideoInfoHeader));

    PUncompressedVideoInfoHeader := PWMVideoInfoHeader(FormatData);
    // Set up the local copy of the uncompressed media type
    ZeroMemory(@UncompressedVideoMediaType, SizeOf(TWMMediaType));
    with UncompressedVideoMediaType do
    begin
      majortype := WMMEDIATYPE_Video;
      subtype := FormatGUID;
      bFixedSizeSamples := True;
      bTemporalCompression := False;
      lSampleSize := (BitsPerPixel * Width * Height) div 8;
      formattype := WMFORMAT_VideoInfo;
      pUnk := nil;
      cbFormat := FormatDataSize;
      pbFormat := PByte(FormatData);
    end;

    // Configure the WMVIDEOINFOHEADER structure for uncompressed video
    with PUncompressedVideoInfoHeader^ do
    begin
      dwBitRate := UncompressedVideoMediaType.lSampleSize * Trunc(FPS / 1000) * 8;

      rcSource.right := Width;
      rcSource.bottom := Height;
      rcTarget.right := Width;
      rcTarget.bottom := Height;

      bmiHeader.biSizeImage := UncompressedVideoMediaType.lSampleSize;
      bmiHeader.biPlanes := 1;
      bmiHeader.biSize := SizeOf(TBitmapInfoHeader);
      bmiHeader.biWidth := Width;
      bmiHeader.biHeight := Height;
      bmiHeader.biCompression := FourCC;
      bmiHeader.biBitCount := BitsPerPixel;

      AvgTimePerFrame := Trunc(10000000 / FPS);
    end;

    // Copy the palette information, if present
    if (PalettePresent or BitfieldsPresent) and (PaletteData <> nil) then
      CopyMemory(PostVIHData, PaletteData, ExpectedPostVIHDataSize);

    // Return a copy of the media type to the caller, since the media type is on the stack
    Result := CopyMediaType(PMediaType, @UncompressedVideoMediaType);
    if Failed(Result) then exit;
  finally
    FreeMemory(FormatData);
  end;
end;

//------------------------------------------------------------------------------
// Name: CreateScriptMediaType()
// Desc: Initializes a WM_MEDIA_TYPE for script.
//------------------------------------------------------------------------------
function CreateScriptMediaType(var PMediaType: PWMMediaType): HRESULT;
var
  MediaType: TWMMediaType;
  ScriptFormat: TWMScriptFormat;
begin
  ZeroMemory(@MediaType, SizeOf(TWMMediaType));

  // Configure media type
  with MediaType do
  begin
		majortype             := WMMEDIATYPE_Script;
		subtype               := GUID_NULL;
		bFixedSizeSamples     := False;
		bTemporalCompression  := True;
		lSampleSize           := 0;
    formattype            := WMFORMAT_Script;
		cbFormat              := SizeOf(TWMScriptFormat);
		pbFormat              := PByte(@ScriptFormat);
  end;

  ScriptFormat.scriptType := WMSCRIPTTYPE_TwoStrings;

  // Return a copy of the media type to the caller
  Result := CopyMediaType(PMediaType, @MediaType);
  if Failed(Result) then exit;
end;

//------------------------------------------------------------------------------
// Name: CreateImageMediaType()
// Desc: Initializes a WM_MEDIA_TYPE for image.
//------------------------------------------------------------------------------
function CreateImageMediaType(var PMediaType: PWMMediaType; Width, Height, Bitrate: Cardinal): HRESULT;
const
  BIT_COUNT: Word = 24;
var
  MediaType: TWMMediaType;
  VideoInfo: TWMVideoInfoHeader;
begin
  ZeroMemory(@MediaType, SizeOf(TWMMediaType));

  // Set up the WM_MEDIA_TYPE structure
  with MediaType do
  begin
  	majortype             := WMMEDIATYPE_Image;
		subtype               := WMMEDIASUBTYPE_RGB24;
		bFixedSizeSamples     := False;
		bTemporalCompression  := False;
		lSampleSize			      := 0;
		bFixedSizeSamples     := False;
		bTemporalCompression  := False;
		lSampleSize           := 0;

		formattype            := WMFORMAT_VideoInfo;
		pUnk                  := nil;
		cbFormat              := SizeOf(TWMVideoInfoHeader);
		pbFormat              := PByte(@VideoInfo);
  end;

  // Set up the WMVIDEOINFOHEADER structure
	ZeroMemory(@VideoInfo, SizeOf(TWMVideoInfoHeader));
  with VideoInfo do
  begin
    rcSource.left             := 0;
		rcSource.top              := 0;
		rcSource.bottom           := Height;
		rcSource.right            := Width;
		rcTarget                  := rcSource;

    dwBitRate                 := Bitrate;
		dwBitErrorRate            := 0;
		AvgTimePerFrame           := 0;

		bmiHeader.biSize          := SizeOf(TBitmapInfoHeader);
		bmiHeader.biWidth         := Width;
		bmiHeader.biHeight        := Height;
		bmiHeader.biPlanes        := 1;
		bmiHeader.biBitCount      := BIT_COUNT;
		bmiHeader.biCompression   := BI_RGB;
		bmiHeader.biSizeImage     := (Height * Width * bmiHeader.biBitCount) div 8;
		bmiHeader.biXPelsPerMeter := 0;
		bmiHeader.biYPelsPerMeter := 0;
		bmiHeader.biClrUsed       := 0;
		bmiHeader.biClrImportant  := 0;
  end;

  // Return a copy of the media type to the caller
  Result := CopyMediaType(PMediaType, @MediaType);
  if Failed(Result) then exit;
end;

//------------------------------------------------------------------------------
// Name: CreateWebMediaType()
// Desc: Initializes a WM_MEDIA_TYPE for Web media.
//------------------------------------------------------------------------------
function CreateWebMediaType(var PMediaType: PWMMediaType): HRESULT;
var
  MediaType: TWMMediaType;
  WebFormat: TWMTWebStreamFormat;
begin
  ZeroMemory(@MediaType, SizeOf(TWMMediaType));

  // Configure media type
  with MediaType do
  begin
		majortype             := WMMEDIATYPE_FileTransfer;
		subtype               := WMMEDIASUBTYPE_WebStream;
		bFixedSizeSamples     := False;
		bTemporalCompression  := True;
		lSampleSize           := 0;
		formattype            := WMFORMAT_WebStream;
		pUnk                  := nil;
		cbFormat              := SizeOf(TWMTWebStreamFormat);
		pbFormat              := PByte(@WebFormat);
  end;

	ZeroMemory(@WebFormat, SizeOf(TWMTWebStreamFormat));
  with WebFormat do
  begin
    cbSize                  := SizeOf(TWMTWebStreamFormat);
    cbSampleHeaderFixedData := SizeOf(TWMTWebStreamSampleHeader);
    wVersion                := 1;
    wReserved               := 0;
  end;

  // Return a copy of the media type to the caller
  Result := CopyMediaType(PMediaType, @MediaType);
  if Failed(Result) then exit;
end;

//------------------------------------------------------------------------------
// Name: CreateFileMediaType()
// Desc: Initializes a WM_MEDIA_TYPE for file transfer.
//------------------------------------------------------------------------------
function CreateFileMediaType(var PMediaType: PWMMediaType): HRESULT;
var
  MediaType: TWMMEdiaType;
begin
  ZeroMemory(@MediaType, SizeOf(TWMMediaType));

  // Configure media type
  with MediaType do
  begin
		majortype             := WMMEDIATYPE_FileTransfer;
		subtype               := GUID_NULL;
		bFixedSizeSamples     := False;
		bTemporalCompression  := False;
		lSampleSize           := 0;
  end;

  // Return a copy of the media type to the caller
  Result := CopyMediaType(PMediaType, @MediaType);
  if Failed(Result) then exit;
end;

// Functions that create various stream types

//------------------------------------------------------------------------------
// Name: CreateAudioStream()
// Desc: Creates an audio stream and returns its configuration object.
//------------------------------------------------------------------------------
function CreateAudioStream(var StreamConfig: IWMStreamConfig; var CodecInfo3: IWMCodecInfo3; Profile: IWMProfile;
                           BufferWindow, CodecIndex, FormatIndex: Cardinal;
                           CodingMethod: TCodingMethod; VBRQuality, MaxBitrate, MaxBufferWindow: Cardinal; Language: LCID): HRESULT;
var
//  WMStreamConfig: IWMStreamConfig;
  FormatConfig: IWMStreamConfig;
  PropertyVault: IWMPropertyVault;
  PMediaType: PWMMediaType;
  AudioMediaProps: IWMMediaProps;
  Bitrate: Cardinal;
  VBR: BOOL;
  NumberOfPasses: Cardinal;

  A: WMT_ATTR_DATATYPE;
  B: Boolean;
  C, D: Cardinal;
begin
{  if StreamConfig = nil then
  begin
    Result := E_POINTER;
    exit;
  end; }

  if Profile = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  VBR := CodingMethod in [VBR_1Pass_QUALITYBASED, VBR_2Pass_CONSTRAINED, VBR_2Pass_UNCONSTRAINED];

  case CodingMethod of
    CBR_1Pass: NumberOfPasses := 0;
    CBR_2Pass: NumberOfPasses := 2;
    VBR_1Pass_QUALITYBASED: NumberOfPasses := 1;
    VBR_2Pass_CONSTRAINED: NumberOfPasses := 2;
    VBR_2Pass_UNCONSTRAINED: NumberOfPasses := 2;
    else Result := E_FAIL;
  end;

  // pCodecInfo3 is allowed to be NULL, since CreateMediatypeForFormat calls EnsureIWMCodecInfo3

  // Create the audio stream
  Result := Profile.CreateNewStream(WMMEDIATYPE_Audio, StreamConfig);
  if Failed(Result) then exit;

  PMediaType := nil;
  try
    // Create the media type and get the format's stream configuration
    Result := CreateMediatypeForFormat(PMediaType, CodecInfo3, FormatConfig, WMMEDIATYPE_Audio, CodecIndex, FormatIndex, VBR, NumberOfPasses);
    if Failed(Result) then exit;

  //  WMFormatConfig.GetBufferWindow(Bitrate);
  //  ShowMessage(IntToStr(Bitrate));
    // Configure the new audio stream
    Result := FormatConfig.GetBitrate(Bitrate);
    if Failed(Result) then exit;

    Result := StreamConfig.SetBitrate(Bitrate);
    if Failed(Result) then exit;

    Result := StreamConfig.SetBufferWindow(BufferWindow);
    if Failed(Result) then exit;

    // Set the media type on the stream
    Result := StreamConfig.QueryInterface(IID_IWMMediaProps, AudioMediaProps);
    if Failed(Result) then exit;

    Result := AudioMediaProps.SetMediaType(PMediaType);
    if Failed(Result) then exit;

    // If this profile will be used by the writer, we should set
    // the VBREnabled attribute properly
    if Succeeded(StreamConfig.QueryInterface(IID_IWMPropertyVault, PropertyVault)) then
    begin
      PropertyVault.SetProperty(g_wszVBREnabled, WMT_TYPE_BOOL, PByte(@VBR), SizeOf(BOOL));
  {    B := True;
      Result := PropertyVault.SetProperty(g_wszVBREnabled, WMT_TYPE_BOOL, PByte(@B), SizeOf(BOOL));
    if Failed(Result) then exit;
      Result := PropertyVault.GetPropertyByName(g_wszVBREnabled, A, PByte(@B), D);
    if Failed(Result) then exit;
      Result := PropertyVault.GetPropertyByName(g_wszNumPasses, A, PByte(@C), D);
    if Failed(Result) then exit; }
  //    WMPropertyVault := nil;
      case CodingMethod of
        // Only the quality needs to be set
        VBR_1Pass_QUALITYBASED: Result := PropertyVault.SetProperty(g_wszVBRQuality, WMT_TYPE_DWORD, PByte(@VBRQuality), SizeOf(DWORD));
        // The peak bitrate and, optionally, max buffer window need to be set
        VBR_2Pass_CONSTRAINED:
          begin
            Result := PropertyVault.SetProperty(g_wszVBRBitrateMax, WMT_TYPE_DWORD, PByte(@MaxBitrate), SizeOf(DWORD));
            if Failed(Result) then exit;

            if (MaxBufferWindow <> 0) then
              Result := PropertyVault.SetProperty(g_wszVBRBufferWindowMax, WMT_TYPE_DWORD, PByte(@MaxBufferWindow), SizeOf(DWORD));
          end;
        VBR_2Pass_UNCONSTRAINED: ;
        CBR_1Pass, CBR_2Pass: ;
      end;
      if Failed(Result) then exit;
    end;

    Result := SetStreamLanguage(StreamConfig, Language);
    if Failed(Result) then exit;

  finally
    FormatConfig := nil;
    PropertyVault := nil;
    AudioMediaProps := nil;

    if Assigned(PMediaType) then FreeMemory(PMediaType);
  end;
  // Return the pStreamConfig to the caller
//  StreamConfig := WMStreamConfig;

//  WMStreamConfig := nil;
end;

//------------------------------------------------------------------------------
// Name: CreateUncompressedAudioStream()
// Desc: Creates an audio stream and returns its configuration object.
//------------------------------------------------------------------------------
function CreateUncompressedAudioStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; SamplesPerSecond: Cardinal; NumChannels, BitsPerSample: Word; Language: LCID): HRESULT;
var
  PropertyVault: IWMPropertyVault;
  PMediaType: PWMMediaType;
  MediaProps: IWMMediaProps;
  VBRFlag: BOOL;
begin
  if Profile = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  VBRFlag := False;

  // pCodecInfo3 is allowed to be NULL, since CreateMediatypeForFormat calls EnsureIWMCodecInfo3

  // Create the audio stream
  Result := Profile.CreateNewStream(WMMEDIATYPE_Audio, StreamConfig);
  if Failed(Result) then exit;

  // Create the media type for the uncompressed audio
  Result := CreateUncompressedAudioMediaType(PMediaType, SamplesPerSecond, NumChannels, BitsPerSample);
  if Failed(Result) then exit;

  try
    // Configure the new audio stream
    Result := StreamConfig.SetBitrate(SamplesPerSecond * NumChannels *BitsPerSample);
    if Failed(Result) then exit;

    Result := StreamConfig.SetBufferWindow(0);
    if Failed(Result) then exit;

    // Set the media type on the stream
    Result := StreamConfig.QueryInterface(IID_IWMMediaProps, MediaProps);
    if Failed(Result) then exit;

    Result := MediaProps.SetMediaType(PMediaType);
    if Failed(Result) then exit;

    // If this profile will be used by the writer, we should set
    // VBREnabled attribute properly
    if Succeeded(StreamConfig.QueryInterface(IID_IWMPropertyVault, PropertyVault)) then
    begin
      PropertyVault.SetProperty(g_wszVBREnabled, WMT_TYPE_BOOL, PByte(@VBRFlag), SizeOf(BOOL));
      PropertyVault := nil;
    end;

    Result := SetStreamLanguage(StreamConfig, Language);
    if Failed(Result) then exit;
  finally
    MediaProps := nil;
    FreeMemory(PMediaType);
  end;
end;

//------------------------------------------------------------------------------
// Name: CreateVideoStream()
// Desc: Creates a video stream and returns its configuration object.
//------------------------------------------------------------------------------
function CreateVideoStream(var StreamConfig: IWMStreamConfig; var CodecInfo3: IWMCodecInfo3; Profile: IWMProfile;
                           CodecIndex, Bitrate, BufferWindow, Width, Height, Quality, SecPerKey: Cardinal; DecoderComplexity: TDecoderComplexityType; FPS: Double;
                           CodingMethod: TCodingMethod; VBRQuality, MaxBitrate, MaxBufferWindow: Cardinal;
                           FrameType: TFrameType; PixelAspectRatio: TPixelAspectRatio; Language: LCID): HRESULT;
var
  PropertyVault: IWMPropertyVault;
  PMediaType: PWMMediaType;
  VideoMediaProps: IWMVideoMediaProps;
  VBR: BOOL;
  NumberOfPasses: Cardinal;
  DecoderComplexityValue: PWideChar;

  StreamConfig2: IWMStreamConfig2;
  A: WMT_ATTR_DATATYPE;
  B: Boolean;
  C, D: DWORD;
begin
  Result := S_OK;
  if Profile = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  // pCodecInfo3 is allowed to be NULL, since CreateMediatypeForFormat calls EnsureIWMCodecInfo3

  VBR := CodingMethod in [VBR_1Pass_QUALITYBASED, VBR_2Pass_CONSTRAINED, VBR_2Pass_UNCONSTRAINED];

  case CodingMethod of
    CBR_1Pass: NumberOfPasses := 0;
    CBR_2Pass: NumberOfPasses := 2;
    VBR_1Pass_QUALITYBASED: NumberOfPasses := 1;
    VBR_2Pass_CONSTRAINED: NumberOfPasses := 2;
    VBR_2Pass_UNCONSTRAINED: NumberOfPasses := 2;
    else Result := E_FAIL;
  end;

  if Failed(Result) then exit;

  // Create the video stream
  Result := Profile.CreateNewStream(WMMEDIATYPE_Video, StreamConfig);
  if Failed(Result) then exit;

  Result := StreamConfig.QueryInterface(IID_IWMStreamConfig2, StreamConfig2);
  if Failed(Result) then exit;

  if FrameType <> FT_Progressive then
  begin
    Result := StreamConfig2.AddDataUnitExtension(WM_SampleExtensionGUID_ContentType, WM_SampleExtension_ContentType_Size, nil, 0);
    if Failed(Result) then exit;
  end;

  if PixelAspectRatio <> PAR_Square then
  begin
    Result := StreamConfig2.AddDataUnitExtension(WM_SampleExtensionGUID_PixelAspectRatio, WM_SampleExtension_PixelAspectRatio_Size, nil, 0);
    if Failed(Result) then exit;
  end;
  StreamConfig2 := nil;

  // Configure the new video stream
  Result := StreamConfig.SetBitrate(Bitrate);
  if Failed(Result) then exit;

  Result := StreamConfig.SetBufferWindow(BufferWindow);
  if Failed(Result) then exit;

  PMediaType := nil;
  try
    // Set the media type for the stream
    Result := CreateVideoMediaType(PMediaType, CodecInfo3, CodecIndex, Width, Height, Bitrate, FPS, VBR, NumberOfPasses);
    if Failed(Result) then exit;

    Result := StreamConfig.QueryInterface(IID_IWMVideoMediaProps, VideoMediaProps);
    if Failed(Result) then exit;

    Result := VideoMediaProps.SetMediaType(PMediaType);
    if Failed(Result) then exit;

    // Set quality and MaxKeyFrameSpacing on the IWMVideoMediaProps object
    Result := VideoMediaProps.SetQuality(Quality);
    if Failed(Result) then exit;

    Result := VideoMediaProps.SetMaxKeyFrameSpacing(SecPerKey * 10000000);
    if Failed(Result) then exit;

    // If this profile will be used by writer, we should set the properties
    // on the stream configuration
    if Succeeded(StreamConfig.QueryInterface(IID_IWMPropertyVault, PropertyVault)) then
    begin
{      D := 2;
      Result := PropertyVault.SetProperty(g_wszWMVCPassesRecommended, WMT_TYPE_DWORD, PByte(@D), SizeOf(WMT_TYPE_DWORD));
      if Failed(Result) then exit;


      Result := PropertyVault.GetPropertyByName(g_wszWMVCPassesRecommended, A, nil, C);
      if Failed(Result) then exit;
      Result := PropertyVault.GetPropertyByName(g_wszWMVCPassesRecommended, A, PByte(@D), C);
      if Failed(Result) then exit; }

      Result := PropertyVault.SetProperty(g_wszVBREnabled, WMT_TYPE_BOOL, PByte(@VBR), SizeOf(BOOL));
      if Failed(Result) then exit;

{      Result := PropertyVault.SetProperty(g_wszVBREnabled, WMT_TYPE_BOOL, PByte(@VBR), SizeOf(BOOL));
      if Failed(Result) then exit;  }

{      Result := PropertyVault.GetPropertyByName(g_wszVBREnabled, A, nil, C);
      if Failed(Result) then exit;
      Result := PropertyVault.GetPropertyByName(g_wszVBREnabled, A, PByte(@B), C);
      if Failed(Result) then exit;  }
      case CodingMethod of
        // Only the quality needs to be set
        VBR_1Pass_QUALITYBASED: Result := PropertyVault.SetProperty(g_wszVBRQuality, WMT_TYPE_DWORD, PByte(@VBRQuality), SizeOf(DWORD));
        // The peak bitrate and, optionally, max buffer window need to be set
        VBR_2Pass_CONSTRAINED:
          begin
            Result := PropertyVault.SetProperty(g_wszVBRBitrateMax, WMT_TYPE_DWORD, PByte(@MaxBitrate), SizeOf(DWORD));
            if Failed(Result) then exit;

            if (MaxBufferWindow <> 0) then
              Result := PropertyVault.SetProperty(g_wszVBRBufferWindowMax, WMT_TYPE_DWORD, PByte(@MaxBufferWindow), SizeOf(DWORD));
          end;
        VBR_2Pass_UNCONSTRAINED: ;
        CBR_1Pass, CBR_2Pass: ;
        else  Result := E_FAIL;
      end;
      if Failed(Result) then exit;

      case DecoderComplexity of
        DT_Auto: DecoderComplexityValue := 'AU';
        DT_MainProfile: DecoderComplexityValue := 'MP';
        DT_SimpleProfile: DecoderComplexityValue := 'SP';
        DT_ComplexProfile: DecoderComplexityValue := 'CP';
        else DecoderComplexityValue := 'AU';
      end;

      Result := PropertyVault.SetProperty(g_wszDecoderComplexityRequested, WMT_TYPE_STRING, PByte(DecoderComplexityValue), SizeOf(DecoderComplexityValue));
      if Failed(Result) then exit;
    end;
    Result := SetStreamLanguage(StreamConfig, Language);
    if Failed(Result) then exit;

  finally
    PropertyVault := nil;
    VideoMediaProps := nil;
    if Assigned(PMediaType) then FreeMemory(PMediaType);
  end;
end;

//------------------------------------------------------------------------------
// Name: CreateUncompressedVideoStream()
// Desc: Creates an uncompressed video stream and returns its configuration object.
//------------------------------------------------------------------------------
function CreateUncompressedVideoStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; FormatGUID: TGUID; FourCC: Cardinal; BitsPerPixel: Word; PaletteData: PByte; PaletteDataSize, Width, Height, FPS: Cardinal; Language: LCID): HRESULT;
var
  PropertyVault: IWMPropertyVault;
  PMediaType: PWMMediaType;
  VideoMediaProps: IWMVideoMediaProps;
  VBRFlag: BOOL;
begin
  if Profile = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  VBRFlag := False;

  // pCodecInfo3 is allowed to be NULL, since CreateMediatypeForFormat calls EnsureIWMCodecInfo3

  // Create the video stream
  Result := Profile.CreateNewStream(WMMEDIATYPE_Video, StreamConfig);
  if Failed(Result) then exit;

  // Configure the new video stream
  Result := StreamConfig.SetBitrate(BitsPerPixel * Width * Height * FPS);
  if Failed(Result) then exit;

  Result := StreamConfig.SetBufferWindow(0);
  if Failed(Result) then exit;

  // Set the media type for the stream
  Result := CreateUncompressedVideoMediaType(PMediaType,
                                             FormatGUID,
                                             FourCC,
                                             BitsPerPixel,
                                             PaletteData,
                                             PaletteDataSize,
                                             FPS,
                                             Width,
                                             Height);
  if Failed(Result) then exit;

  try
    Result := StreamConfig.QueryInterface(IID_IWMVideoMediaProps, VideoMediaProps);
    if Failed(Result) then exit;

    Result := VideoMediaProps.SetMediaType(PMediaType);
    if Failed(Result) then exit;

    // If this profile will be used by writer, we should set the properties
    // on the stream configuration
    if Succeeded(StreamConfig.QueryInterface(IID_IWMPropertyVault, PropertyVault)) then
    begin
      Result := PropertyVault.SetProperty(g_wszVBREnabled, WMT_TYPE_BOOL, PByte(@VBRFlag), SizeOf(BOOL));
      if Failed(Result) then exit;
      PropertyVault := nil;
    end;

    Result := SetStreamLanguage(StreamConfig, Language);
  finally
    PropertyVault := nil;
    VideoMediaProps := nil;
    if Assigned(PMediaType) then FreeMemory(PMediaType);
  end;

  // Return the pStreamConfig to the caller
end;

//------------------------------------------------------------------------------
// Name: CreateScriptStream()
// Desc: Creates a scripat stream and returns its configuration object.
//------------------------------------------------------------------------------
function CreateScriptStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; Bitrate, BufferWindow: Cardinal; Language: LCID): HRESULT;
var
  PMediaType: PWMMediaType;
  MediaProps: IWMVideoMediaProps;
begin
  if Profile = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  // Create the script stream
  Result := Profile.CreateNewStream(WMMEDIATYPE_Script, StreamConfig);
  if Failed(Result) then exit;

  // Configure the new stream
  Result := StreamConfig.SetBitrate(Bitrate);
  if Failed(Result) then exit;

  Result := StreamConfig.SetBufferWindow(BufferWindow);
  if Failed(Result) then exit;

  // Set the media type for the script stream
  Result := CreateScriptMediaType(PMediaType);
  if Failed(Result) then exit;

  try
    Result := StreamConfig.QueryInterface(IID_IWMMediaProps, MediaProps);
    if Failed(Result) then exit;

    Result := MediaProps.SetMediaType(PMediaType);
    if Failed(Result) then exit;


    Result :=SetStreamLanguage(StreamConfig, Language);
    if Failed(Result) then exit;
  finally
    MediaProps := nil;
    if Assigned(PMediaType) then FreeMemory(PMediaType);
  end;
end;

//------------------------------------------------------------------------------
// Name: CreateImageStream()
// Desc: Creates an image stream and returns its configuration object.
//------------------------------------------------------------------------------
function CreateImageStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; Bitrate, BufferWindow, Width, Height: Cardinal; Language: LCID): HRESULT;
var
  PMediaType: PWMMediaType;
  MediaProps: IWMVideoMediaProps;
begin
  if Profile = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  // Create the image stream
  Result := Profile.CreateNewStream(WMMEDIATYPE_Image, StreamConfig);
  if Failed(Result) then exit;

  // Configure the new stream
  Result := StreamConfig.SetBitrate(Bitrate);
  if Failed(Result) then exit;

  Result := StreamConfig.SetBufferWindow(BufferWindow);
  if Failed(Result) then exit;

  // Set the media type for the image stream
  Result := CreateImageMediaType(PMediaType, Bitrate, Width, Height);
  if Failed(Result) then exit;

  try
    Result := StreamConfig.QueryInterface(IID_IWMMediaProps, MediaProps);
    if Failed(Result) then exit;

    Result := MediaProps.SetMediaType(PMediaType);
    if Failed(Result) then exit;

    Result := SetStreamLanguage(StreamConfig, Language);
    if Failed(Result) then exit;
  finally
    MediaProps := nil;
    if Assigned(PMediaType) then FreeMemory(PMediaType);
  end;
end;

//------------------------------------------------------------------------------
// Name: CreateWebStream()
// Desc: Creates a Web stream and returns its configuration object.
//------------------------------------------------------------------------------
function CreateWebStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; Bitrate, BufferWindow: Cardinal; Language: LCID): HRESULT;
var
  PMediaType: PWMMediaType;
  MediaProps: IWMVideoMediaProps;
begin
  if Profile = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  // Create the Web stream
  Result := Profile.CreateNewStream(WMMEDIATYPE_FileTransfer, StreamConfig);
  if Failed(Result) then exit;

  // Configure the new stream
  Result := StreamConfig.SetBitrate(Bitrate);
  if Failed(Result) then exit;

  Result := StreamConfig.SetBufferWindow(BufferWindow);
  if Failed(Result) then exit;

  // Set the media type for the stream
  Result := CreateWebMediaType(PMediaType);
  if Failed(Result) then exit;

  try
    Result := StreamConfig.QueryInterface(IID_IWMMediaProps, MediaProps);
    if Failed(Result) then exit;

    Result := MediaProps.SetMediaType(PMediaType);
    if Failed(Result) then exit;

    Result := SetStreamLanguage(StreamConfig, Language);
    if Failed(Result) then exit;
  finally
    MediaProps := nil;
    if Assigned(PMediaType) then FreeMemory(PMediaType);
  end;
end;

//------------------------------------------------------------------------------
// Name: CreateFileStream()
// Desc: Creates a file stream and returns its configuration object.
//------------------------------------------------------------------------------
function CreateFileStream(var StreamConfig: IWMStreamConfig; Profile: IWMProfile; Bitrate, BufferWindow: Cardinal; MaxFilenameLength: Word; Language: LCID): HRESULT;
var
  StreamConfig2: IWMStreamConfig2;
  PMediaType: PWMMediaType;
  MediaProps: IWMVideoMediaProps;
begin
  if Profile = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  // Create the file stream
  Result := Profile.CreateNewStream(WMMEDIATYPE_FileTransfer, StreamConfig);
  if Failed(Result) then exit;

  // Configure the new stream
  Result := StreamConfig.SetBitrate(Bitrate);
  if Failed(Result) then exit;

  Result := StreamConfig.SetBufferWindow(BufferWindow);
  if Failed(Result) then exit;

  // Set the media type for the stream
  Result := CreateFileMediaType(PMediaType);
  if Failed(Result) then exit;

  try
    Result := StreamConfig.QueryInterface(IID_IWMMediaProps, MediaProps);
    if Failed(Result) then exit;

    Result := MediaProps.SetMediaType(PMediaType);
    if Failed(Result) then exit;

    // Add the filename data unit extension to the stream
    Result := StreamConfig.QueryInterface(IID_IWMStreamConfig2, StreamConfig2);
    if Failed(Result) then exit;

    Result := StreamConfig2.AddDataUnitExtension(WM_SampleExtensionGUID_FileName,
                                                 MaxFilenameLength, nil, 0);
    if Failed(Result) then exit;

    Result := SetStreamLanguage(StreamConfig, Language);
    if Failed(Result) then exit;
  finally
    StreamConfig2 := nil;
    MediaProps := nil;
    if Assigned(PMediaType) then FreeMemory(PMediaType);
  end;
end;

//------------------------------------------------------------------------------
// Name: CreateMediatypeForFormat()
// Desc: Initializes a WM_MEDIA_TYPE for a codec format, setting VBR attributes.
//------------------------------------------------------------------------------
function CreateMediaTypeForFormat(var PMediaType: PWMMediaType; var CodecInfo3: IWMCodecInfo3; var FormatConfig: IWMStreamConfig; CodecType: TGUID; CodecIndex, FormatIndex: Cardinal; VBR: BOOL; VBRPasses: Cardinal): HRESULT; overload;
//var
//  WMProfileManager: IWMProfileManager;
//  WMStreamConfig: IWMStreamConfig;
//  WMMediaProps: IWMMediaProps;
begin
  // Make sure the pCodecInfo3 exists, and there's an outstanding reference
  Result := EnsureIWMCodecInfo3(CodecInfo3);
  if Failed(Result) then exit;

  // Set the VBR settings appropriately
  Result := SetCodecVBRSettings(CodecInfo3, CodecType, CodecIndex, VBR, VBRPasses);
  if Failed(Result) then exit;

  // Call the version that doesn't set the VBR attributes
  Result := CreateMediatypeForFormat(PMediaType, CodecInfo3, FormatConfig, CodecType, CodecIndex, FormatIndex);
  if Failed(Result) then exit;

  CodecInfo3 := nil;
//  WMProfileManager := nil;
//  WMStreamConfig := nil;
//  WMMediaProps := nil;
end;

//------------------------------------------------------------------------------
// Name: CreateMediatypeForFormat() (Overloaded)
// Desc: Initializes a WM_MEDIA_TYPE for a codec format, without setting
//       VBR attributes.
//------------------------------------------------------------------------------
function CreateMediaTypeForFormat(var PMediaType: PWMMediaType; var CodecInfo3: IWMCodecInfo3; var FormatConfig: IWMStreamConfig; CodecType: TGUID; CodecIndex, FormatIndex: Cardinal): HRESULT; overload;
var
  ProfileManager: IWMProfileManager;
//  StreamConfig: IWMStreamConfig;
  MediaProps: IWMMediaProps;
  MediaTypeLength: Cardinal;
  A: Cardinal;
begin
  // Make sure the pCodecInfo3 exists, and there's an outstanding reference
{  Result := EnsureIWMCodecInfo3(CodecInfo3);
  if Failed(Result) then exit; }

  // Get the stream configuration for the given format
  Result := CodecInfo3.GetCodecFormat(CodecType, CodecIndex, FormatIndex, FormatConfig);
//  FormatConfig.GetBitrate(A);
//  ShowMessage(IntToStr(A));
  if Failed(Result) then exit;

  // Get the media type for the requested format
  Result := FormatConfig.QueryInterface(IID_IWMMediaProps, MediaProps);
  if Failed(Result) then exit;

  MediaTypeLength := 0;
  Result := MediaProps.GetMediaType(nil, MediaTypeLength);
  if Failed(Result) then exit;

//  MediaType := New(PWMMediaType);
  PMediaType := GetMemory(MediaTypeLength);
//  try
    Result := MediaProps.GetMediaType(PMediaType, MediaTypeLength);
//  finally
//    FreeMemory(PMediaType);
//  end;
  if Failed(Result) then exit;

//  CopyMemory(@FormatConfig, @WMStreamConfig, SizeOf(IWMStreamConfig));
//  FormatConfig := WMStreamConfig;

  CodecInfo3 := nil;
  ProfileManager := nil;
//  StreamConfig := nil;
  MediaProps := nil;
end;

//------------------------------------------------------------------------------
// Name: WriteProfileAsPRX()
// Desc: Writes a profile to a PRX file.
//------------------------------------------------------------------------------
function WriteProfileAsPRX(FileName: PChar; ProfileData: PWideChar; ProfileDataLength: Cardinal): HRESULT;
var
  FileHandle: THandle;
  ByteWritten: Cardinal;
  ResultValue: Boolean;
  Head: Integer;
begin
  // Create the file, overwriting any existing file
  FileHandle := CreateFile(FileName, GENERIC_WRITE, 0, nil, CREATE_ALWAYS, 0, 0);
  if FileHandle = INVALID_HANDLE_VALUE then
  begin
    Result := HResultFromWin32(GetLastError);
    exit;
  end;

  // Write the profile data to the file
  Head := $FEFF;
  ResultValue := WriteFile(FileHandle, Head, 2, ByteWritten, nil);
  ResultValue := WriteFile(FileHandle, ProfileData[0], ProfileDataLength, ByteWritten, nil);
  if not ResultValue then
  begin
    Result := HResultFromWin32(GetLastError);
    exit;
  end
  else Result := S_OK;

  // Close the file, if it was opened successfully
  CloseHandle(FileHandle);
end;

//------------------------------------------------------------------------------
// Name: AddSMPTEExtensionToStream()
// Desc: Add a data unit extension for SMPTE time code.
//------------------------------------------------------------------------------
function AddSMPTEExtensionToStream(Stream: IWMStreamConfig): HRESULT;
var
  StreamConfig2: IWMStreamConfig2;
begin
  if Stream = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  // Get the IWMStreamConfig2 interface
  Result := Stream.QueryInterface(IID_IWMStreamConfig2, StreamConfig2);
  if Failed(Result) then exit;

  // Add SMPTE extension
  Result := StreamConfig2.AddDataUnitExtension(WM_SampleExtensionGUID_Timecode,
                                               SizeOf(WMT_TIMECODE_EXTENSION_DATA), nil, 0);
  if Failed(Result) then exit;

  StreamConfig2 := nil;
end;

//------------------------------------------------------------------------------
// Name: GetUncompressedWaveFormatCount()
// Desc: Returns the number of uncompressed wave formats, four for each
//       frequency in the WaveFrequency array.
//------------------------------------------------------------------------------
function GetUncompressedWaveFormatCount(var Count: Cardinal): HRESULT;
begin
  Count := (4 * SizeOf(WaveFrequency)) div SizeOf(WaveFrequency[0]);
  Result := S_OK;
end;

//------------------------------------------------------------------------------
// Name: GetUncompressedWaveFormat()
// Desc: Retrieves wave format parameters by index.
//------------------------------------------------------------------------------
function GetUncompressedWaveFormat(Index: Cardinal; var SamplesPerSecond: Cardinal; var NumChannels, BitsPerSample: Word): HRESULT;
var
  Count: Cardinal;
begin
  Result := GetUncompressedWaveFormatCount(Count);
  if Failed(Result) then exit;

  if (Index >= Count) then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  SamplesPerSecond := WaveFrequency[Index div 4 ];

  case Index mod 4 of
    0:
      begin
        BitsPerSample := 8;
        NumChannels := 1;
      end;
    1:
      begin
        BitsPerSample := 8;
        NumChannels := 2;
      end;
    2:
      begin
        BitsPerSample := 16;
        NumChannels := 1;
      end;
    3:
      begin
        BitsPerSample := 16;
        NumChannels := 2;
      end;
  end;

  Result := S_OK;
end;

//------------------------------------------------------------------------------
// Name: GetUncompressedPixelFormatCount()
// Desc: Returns the number of formats in the PixelFormats array.
//------------------------------------------------------------------------------
function GetUncompressedPixelFormatCount(var Count: Cardinal): HRESULT;
begin
  Count := SizeOf(PixelFormats) div SizeOf(PixelFormats[0]);
  Result := S_OK;
end;

//------------------------------------------------------------------------------
// Name: GetUncompressedPixelFormat()
// Desc: Retrieves pixel format parameters by index.
//------------------------------------------------------------------------------
function GetUncompressedPixelFormat(Index: Cardinal; var FormatGUID: TGUID; var FourCC: Cardinal; var BitsPerPixel: Word): HRESULT;
var
  Count: Cardinal;
begin
  Count := SizeOf(PixelFormats) div SizeOf(PixelFormats[0]);
  if (Index > Count) then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  FormatGUID := PixelFormats[Index].GUIDFormat^;
  FourCC := PixelFormats[Index].FourCC;
  BitsPerPixel := PixelFormats[Index].BitsPerPixel;

  Result := S_OK;
end;

// TProfileObject
constructor TProfileObject.Create;
begin
  //
end;

destructor TProfileObject.Destroy;
begin
  //
end;

function TProfileObject.NotifyObjectDeleted(ProfileObject: TProfileObject): HRESULT;
begin
end;

procedure TProfileObject.PrepareForDeletion;
begin
end;

// TStream
constructor TStream.Create;
begin
  FDependentObjects := TList.Create;
  FProfileObjectType := OT_Stream;
  
  FStreamType := ST_Arbitrary;
  FStreamFormatIndex := 0 ;
  FStreamFormatStringIndex := 0;
  FStreamBufferWindow := 3000;
  FVideoWidth := 320;
  FVideoHeight := 200;
  FVideoSecondsPerKeyframe := 3000;
  FVideoFPS := 30;
  FVideoQuality := 100;
  FStreamBitrate := 100000;
  FArbitraryType := GUID_NULL;
  FIsVBR := False;
  FVideoMaxBufferWindow := 0;
  FVideoMaxBitrate := 10000;
  FCodingMethod := CBR_1PASS;
  FIsSMPTE := False;
  FStreamNumber := 0;
  FStreamCodecIndex := 0;
  FVBRQuality := 0;
  FIsUncompressed := False;
  FPixelFormatIndex := 0;
  FPixelFormatStringIndex := 0;
  FWaveFormatIndex := 0;
  FWaveFormatStringIndex := 0;
  FLanguageLCID := GetSystemDefaultLCID;
end;

destructor TStream.Destroy;
begin
  PrepareForDeletion;
  FDependentObjects.Free;
end;

function TStream.NotifyObjectDeleted(ProfileObject: TProfileObject): HRESULT;
var
  I: Integer;
begin
  if ProfileObject = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  for I := 0 to FDependentObjects.Count - 1 do
    if FDependentObjects[I] = ProfileObject then
    begin
      FDependentObjects.Remove(ProfileObject);
      break;
    end;

  Result := S_OK;
end;

procedure TStream.PrepareForDeletion;
var
  I: Integer;
  ProfileObject: TProfileObject;
begin
  for I := 0 to FDependentObjects.Count - 1 do
  begin
    ProfileObject := TProfileObject(FDependentObjects[I]);
    ProfileObject.NotifyObjectDeleted(ProfileObject);
    ProfileObject.Free;
  end;
  FDependentObjects.Clear;
end;

function TStream.AddDependent(var ProfileObject: TProfileObject): HResult;
begin
  if ProfileObject = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  FDependentObjects.Add(ProfileObject);
  Result := S_OK;
end;

function TStream.RemoveDependent(var ProfileObject: TProfileObject): HResult;
var
  I: Integer;
begin
  if ProfileObject = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  for I := 0 to FDependentObjects.Count - 1 do
    if FDependentObjects[I] = ProfileObject then
    begin
      FDependentObjects.Remove(ProfileObject);
      ProfileObject.Free;
      break;
    end;

  Result := S_OK;
end;

function TStream.DependentCount: Cardinal;
begin
  Result := FDependentObjects.Count;
end;

function TStream.GetDependent(Index: Integer; var ProfileObject: TProfileObject): HResult;
begin
  if ProfileObject = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  if (Index < 0) or (Index >= FDependentObjects.Count) then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  ProfileObject := TProfileObject(FDependentObjects[Index]);
  Result := S_OK;
end;

procedure TStream.SetStreamName(Value: String);
begin
  FStreamName := Value;
end;

procedure TStream.SetStreamType(Value: TStreamType);
begin
  FStreamType := Value;
end;

procedure TStream.SetStreamFormatIndex(Value: Cardinal);
begin
  FStreamFormatIndex := Value;
end;

procedure TStream.SetStreamFormatStringIndex(Value: Cardinal);
begin
  FStreamFormatStringIndex := Value;
end;

procedure TStream.SetStreamBufferWindow(Value: Cardinal);
begin
  FStreamBufferWindow := Value;
end;

procedure TStream.SetVideoWidth(Value: Cardinal);
begin
  FVideoWidth := Value;
end;

procedure TStream.SetVideoHeight(Value: Cardinal);
begin
  FVideoHeight := Value;
end;

procedure TStream.SetStreamBitrate(Value: Cardinal);
begin
  FStreamBitrate := Value;
end;

procedure TStream.SetVideoFPS(Value: Cardinal);
begin
  FVideoFPS := Value;
end;

procedure TStream.SetVideoSecondsPerKeyframe(Value: Cardinal);
begin
  FVideoSecondsPerKeyframe := Value;
end;

procedure TStream.SetVideoQuality(Value: Cardinal);
begin
  if (Value >= 0) and (Value <= 100) then
    FVideoQuality := Value;
end;

procedure TStream.SetArbitraryType(Value: TGUID);
begin
  FArbitraryType := Value;
end;

procedure TStream.SetDecoderComplexityType(Value: TDecoderComplexityType);
begin
  FDecoderComplexityType := Value;
end;

procedure TStream.SetIsVBR(Value: Boolean);
begin
  FIsVBR := Value;
end;

procedure TStream.SetCodingMethod(Value: TCodingMethod);
begin
  FCodingMethod := Value;
end;

procedure TStream.SetVideoMaxBitrate(Value: Cardinal);
begin
  FVideoMaxBitrate := Value;
end;

procedure TStream.SetVideoMaxBufferWindow(Value: Cardinal);
begin
  FVideoMaxBufferWindow := Value;
end;

procedure TStream.SetIsSMPTE(Value: Boolean);
begin
  FIsSMPTE := Value;
end;

procedure TStream.SetIsUncompressed(Value: Boolean);
begin
  FIsUncompressed := Value;
end;

procedure TStream.SetStreamNumber(Value: Word);
begin
  FStreamNumber := Value;
end;

procedure TStream.SetStreamCodecIndex(Value: Cardinal);
begin
  FStreamCodecIndex := Value;
end;

procedure TStream.SetVBRQuality(Value: Cardinal);
begin
  FVBRQuality := Value;
end;

procedure TStream.SetPixelFormatIndex(Value: Cardinal);
begin
  FPixelFormatIndex := Value;
end;

procedure TStream.SetPixelFormatStringIndex(Value: Cardinal);
begin
  FPixelFormatStringIndex := Value;
end;

procedure TStream.SetWaveFormatIndex(Value: Cardinal);
begin
  FWaveFormatIndex := Value;
end;

procedure TStream.SetWaveFormatStringIndex(Value: Cardinal);
begin
  FWaveFormatStringIndex := Value;
end;

procedure TStream.SetFrameType(Value: TFrameType);
begin
  FFrameType := Value;
end;

procedure TStream.SetAspectRatio(Value: Double);
begin
  FAspectRatio := Value;
end;

procedure TStream.SetLanguageLCID(Value: Cardinal);
begin
  FLanguageLCID := Value;
end;

// TMutex
constructor TMutex.Create;
begin
  FStreamsInMutex := TList.Create;
  FProfileObjectType := OT_Mutex;

  FMutexType := MT_Bitrate;
end;

destructor TMutex.Destroy;
begin
  PrepareForDeletion;
  FStreamsInMutex.Free;
end;

function TMutex.NotifyObjectDeleted(ProfileObject: TProfileObject): HRESULT;
var
  I: Integer;
begin
  if ProfileObject = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  for I := 0 to FStreamsInMutex.Count - 1 do
    if FStreamsInMutex[I] = ProfileObject then
    begin
      FStreamsInMutex.Remove(ProfileObject);
      break;
    end;

  Result := S_OK;
end;

procedure TMutex.PrepareForDeletion;
var
  I: Integer;
  ProfileObject: TProfileObject;
begin
  for I := 0 to FStreamsInMutex.Count - 1 do
  begin
    ProfileObject := TProfileObject(FStreamsInMutex[I]);
    ProfileObject.NotifyObjectDeleted(ProfileObject);
    ProfileObject.Free;
  end;
  FStreamsInMutex.Clear;
end;

function TMutex.AddStream(Stream: TStream): HResult;
begin
  if Stream = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  FStreamsInMutex.Add(Stream);
  Stream.AddDependent(TProfileObject(Stream));

  Result := S_OK;
end;

function TMutex.RemoveStream(var Stream: TStream): HResult;
var
  I: Integer;
begin
  if Stream = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  for I := 0 to FStreamsInMutex.Count - 1 do
    if FStreamsInMutex[I] = Stream then
    begin
      FStreamsInMutex.Remove(Stream);
      Stream.Free;
      break;
    end;

  Result := S_OK;
end;

function TMutex.InObject(Stream: TStream): Boolean;
var
  I: Integer;
begin
  if Stream = nil then
  begin
    Result := False;
    exit;
  end;

  Result := False;
  for I := 0 to FStreamsInMutex.Count - 1 do
    if FStreamsInMutex[I] = Stream then
    begin
      Result := True;
      break;
    end;
end;

function TMutex.RemoveAllStreams: HResult;
var
  I: Integer;
  Stream: TStream;
begin
  for I := 0 to FStreamsInMutex.Count - 1 do
  begin
    Stream := TStream(FStreamsInMutex[I]);
    RemoveStream(Stream);
  end;
end;

function TMutex.GetStream(StreamIndex: Integer; var Stream: TStream): HResult;
begin
  if Stream = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  if (StreamIndex < 0) or (StreamIndex >= FStreamsInMutex.Count) then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  Stream := TStream(FStreamsInMutex[StreamIndex]);
  Result := S_OK;
end;

function TMutex.StreamCount: Integer;
begin
  Result := FStreamsInMutex.Count;
end;

procedure TMutex.SetMutexType(Value: TMutexType);
begin
  FMutexType := Value;
end;

// TStreamPrioritizationObject
constructor TStreamPrioritizationObject.Create;
begin
  FStreamPriorities := TList.Create;
  FMandatoryStreams := TList.Create;
  FProfileObjectType := OT_StreamPrioritization;
end;

destructor TStreamPrioritizationObject.Destroy;
begin
  PrepareForDeletion;
  FStreamPriorities.Free;
  FMandatoryStreams.Free;
end;

function TStreamPrioritizationObject.NotifyObjectDeleted(ProfileObject: TProfileObject): HRESULT;
var
  I: Integer;
begin
  if ProfileObject = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  for I := 0 to FStreamPriorities.Count - 1 do
    if FStreamPriorities[I] = ProfileObject then
    begin
      FStreamPriorities.Remove(ProfileObject);
      break;
    end;

  for I := 0 to FMandatoryStreams.Count - 1 do
    if FMandatoryStreams[I] = ProfileObject then
    begin
      FMandatoryStreams.Remove(ProfileObject);
      break;
    end;

  Result := S_OK;
end;

procedure TStreamPrioritizationObject.PrepareForDeletion;
var
  I: Integer;
  ProfileObject: TProfileObject;
begin
  for I := 0 to FMandatoryStreams.Count - 1 do
  begin
    ProfileObject := TProfileObject(FMandatoryStreams[I]);
    ProfileObject.NotifyObjectDeleted(ProfileObject);
  end;

  for I := 0 to FStreamPriorities.Count - 1 do
  begin
    ProfileObject := TProfileObject(FStreamPriorities[I]);
    ProfileObject.NotifyObjectDeleted(ProfileObject);
    ProfileObject.Free;
  end;

  FStreamPriorities.Clear;
  FMandatoryStreams.Clear;
end;

function TStreamPrioritizationObject.AddStream(Stream: TStream): HResult;
begin
  if Stream = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  FStreamPriorities.Add(Stream);
  Stream.AddDependent(TProfileObject(Stream));

  Result := S_OK;
end;

function TStreamPrioritizationObject.SetStreamMandatory(var Stream: TStream; IsMandatory: Boolean): HResult;
var
  I: Integer;
  Found: Boolean;
begin
  if Stream = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  Found := False;
  for I := 0 to FMandatoryStreams.Count - 1 do
    if FMandatoryStreams[I] = Stream then
    begin
      Found := True;
      break;
    end;

  if Found then
  begin
    if not IsMandatory then
    begin
      FMandatoryStreams.Remove(Stream);
      Stream.Free;
    end;
  end
  else
  begin
    if IsMandatory then
    begin
      FMandatoryStreams.Add(Stream);
    end;
  end;

  Result := S_OK;
end;

function TStreamPrioritizationObject.ClearMandatoryStreams: HResult;
var
  I: Integer;
  Stream: TStream;
begin
  Result := S_OK;
  for I := 0 to FMandatoryStreams.Count - 1 do
  begin
    Stream := TStream(FMandatoryStreams[I]);
    Result := SetStreamMandatory(Stream, False);
    if Failed(Result) then break;
  end;
end;

function TStreamPrioritizationObject.GetStreamMandatory(Stream: TStream; var IsMandatory: Boolean): HResult;
var
  I: Integer;
begin
  if Stream = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  IsMandatory := False;
  for I := 0 to FMandatoryStreams.Count - 1 do
    if FMandatoryStreams[I] = Stream then
    begin
      IsMandatory := True;
      break;
    end;

  Result := S_OK;
end;

function TStreamPrioritizationObject.IncreasePriority(Stream: TStream): HResult;
var
  I: Integer;
begin
  if Stream = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  for I := 0 to FStreamPriorities.Count - 1 do
    if FStreamPriorities[I] = Stream then
    begin
      FStreamPriorities.Remove(Stream);
      FStreamPriorities.Insert(I - 1, Stream);
      Result := S_OK;
      exit;
    end;
    
  Result := E_FAIL;
end;

function TStreamPrioritizationObject.DecreasePriority(Stream: TStream): HResult;
var
  I: Integer;
begin
  if Stream = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  for I := 0 to FStreamPriorities.Count - 1 do
    if FStreamPriorities[I] = Stream then
    begin
      FStreamPriorities.Remove(Stream);
      FStreamPriorities.Insert(I + 1, Stream);
      Result := S_OK;
      exit;
    end;
    
  Result := E_FAIL;
end;

function TStreamPrioritizationObject.GetStreamWithPriority(PriorityIndex: Integer; var Stream: TStream): HResult;
begin
  if Stream = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  if (PriorityIndex < 0) or (PriorityIndex >= FStreamPriorities.Count) then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  Stream := TStream(FStreamPriorities[PriorityIndex]);
  Result := S_OK;
end;

function TStreamPrioritizationObject.StreamCount: Integer;
begin
  Result := FStreamPriorities.Count;
end;

// TStreamPrioritizationObject
constructor TBandwidthSharingObject.Create;
begin
  FStreamsSharingBandwidth := TList.Create;
  FProfileObjectType := OT_BandwidthSharing;

  FSharedBitrate := 100000;
  FBufferWindow := 3000;
  FBandwidthSharingType := CLSID_WMBandwidthSharing_Exclusive;
end;

destructor TBandwidthSharingObject.Destroy;
begin
  PrepareForDeletion;
  FStreamsSharingBandwidth.Free;
end;

function TBandwidthSharingObject.NotifyObjectDeleted(ProfileObject: TProfileObject): HRESULT;
var
  I: Integer;
begin
  if ProfileObject = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  for I := 0 to FStreamsSharingBandwidth.Count - 1 do
    if FStreamsSharingBandwidth[I] = ProfileObject then
    begin
      FStreamsSharingBandwidth.Remove(ProfileObject);
      break;
    end;

  Result := S_OK;
end;

procedure TBandwidthSharingObject.PrepareForDeletion;
var
  I: Integer;
  ProfileObject: TProfileObject;
begin
  for I := 0 to FStreamsSharingBandwidth.Count - 1 do
  begin
    ProfileObject := TProfileObject(FStreamsSharingBandwidth[I]);
    ProfileObject.NotifyObjectDeleted(ProfileObject);
    ProfileObject.Free;
  end;

  FStreamsSharingBandwidth.Clear;
end;

function TBandwidthSharingObject.AddStream(Stream: TStream): HResult;
begin
  if Stream = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  FStreamsSharingBandwidth.Add(Stream);
  Stream.AddDependent(TProfileObject(Stream));

  Result := S_OK;
end;

function TBandwidthSharingObject.RemoveStream(var Stream: TStream): HResult;
var
  I: Integer;
begin
  if Stream = nil then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  for I := 0 to FStreamsSharingBandwidth.Count - 1 do
    if FStreamsSharingBandwidth[I] = Stream then
    begin
      FStreamsSharingBandwidth.Remove(Stream);
      Stream.Free;
      break;
    end;

  Result := S_OK;
end;

function TBandwidthSharingObject.InObject(Stream: TStream): Boolean;
var
  I: Integer;
begin
  if Stream = nil then
  begin
    Result := False;
    exit;
  end;

  Result := False;
  for I := 0 to FStreamsSharingBandwidth.Count - 1 do
    if FStreamsSharingBandwidth[I] = Stream then
    begin
      Result := True;
      break;
    end;
end;

function TBandwidthSharingObject.RemoveAllStreams: HResult;
var
  I: Integer;
  Stream: TStream;
begin
  for I := 0 to FStreamsSharingBandwidth.Count - 1 do
  begin
    Stream := TStream(FStreamsSharingBandwidth[I]);
    RemoveStream(Stream);
  end;
end;

function TBandwidthSharingObject.GetStream(StreamIndex: Integer; var Stream: TStream): HResult;
begin
  if Stream = nil then
  begin
    Result := E_POINTER;
    exit;
  end;

  if (StreamIndex < 0) or (StreamIndex >= FStreamsSharingBandwidth.Count) then
  begin
    Result := E_INVALIDARG;
    exit;
  end;

  Stream := TStream(FStreamsSharingBandwidth[StreamIndex]);
  Result := S_OK;
end;

function TBandwidthSharingObject.StreamCount: Integer;
begin
  Result := FStreamsSharingBandwidth.Count;
end;

procedure TBandwidthSharingObject.SetSharedBitrate(Value: Cardinal);
begin
  FSharedBitrate := Value;
end;

procedure TBandwidthSharingObject.SetBufferWindow(Value: Cardinal);
begin
  FBufferWindow := Value;
end;

procedure TBandwidthSharingObject.SetBandwidthSharingType(Value: TGUID);
begin
  FBandwidthSharingType := Value;
end;

end.
