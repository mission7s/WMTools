
    (*********************************************************************
     *  WMUtils - Base of DXSUtil.pas - DSPack 2.3.3                     *
     *                                                                   *
     *  home page : http://www.progdigy.com                              *
     *  email     : hgourvest@progdigy.com                               *
     *   Thanks to Michael Andersen. (DSVideoWindowEx)                   *
     *                                                                   *
     *  date      : 21-02-2003                                           *
     *                                                                   *
     *  The contents of this file are used with permission, subject to   *
     *  the Mozilla Public License Version 1.1 (the "License"); you may  *
     *  not use this file except in compliance with the License. You may *
     *  obtain a copy of the License at                                  *
     *  http://www.mozilla.org/MPL/MPL-1.1.html                          *
     *                                                                   *
     *  Software distributed under the License is distributed on an      *
     *  "AS IS" basis, WITHOUT WARRANTY OF ANY KIND, either express or   *
     *  implied. See the License for the specific language governing     *
     *  rights and limitations under the License.                        *
     *                                                                   *
     *  Contributor(s)                                                   *
     *    Peter J. Haas     <DSPack@pjh2.de>                             *
     *    Andriy Nevhasymyy <a.n@email.com>                              *
     *    Milenko Mitrovic  <dcoder@dsp-worx.de>                         *
     *    Michael Andersen  <michael@mechdata.dk>                        *
     *    Martin Offenwanger <coder@dsplayer.de>                         *
     *                                                                   *
     *********************************************************************)

unit WMUtils;
{$B-}  // needed at least for TSysDevEnum.FilterIndexOfFriendlyName
{$I WMTools.inc}
{$IFDEF COMPILER7_UP}
  {$WARN UNSAFE_CODE OFF}
  {$WARN UNSAFE_TYPE OFF}
  {$WARN UNSAFE_CAST OFF}
{$ENDIF}

interface

uses
  {$IFDEF COMPILER6_UP} Variants, {$ENDIF}
  Windows, SysUtils, ActiveX, Classes, MMSystem, DirectShow9, WMF9, DirectDraw,
  DxDiag, Messages, Vcl.Controls, Vcl.Graphics, WinSock;

// martin begin - added missing FPC activex declarations
{$IFDEF FPC}
const
  {$EXTERNALSYM PROPPAGESTATUS_DIRTY}
  PROPPAGESTATUS_DIRTY  = 1;  // Values in page have changed

type
  // TCAUUID structure - a counted array of TGUID
  PGUIDList = ^TGUIDList;
  TGUIDList = array[0..65535] of TGUID;
  PCAGUID = ^TCAGUID;
  {$EXTERNALSYM tagCAUUID}
  tagCAUUID = record
    cElems: Longint;
    pElems: PGUIDList;
  end;
  TCAGUID = tagCAUUID;
  {$EXTERNALSYM CAUUID}
  CAUUID = TCAGUID;

  // Unknown lists }
  PUnknownList = ^TUnknownList;
  TUnknownList = array[0..65535] of IUnknown;

  // TPropPageInfo structure - information about a property page
  PPropPageInfo = ^TPropPageInfo;
  {$EXTERNALSYM tagPROPPAGEINFO}
  tagPROPPAGEINFO = record
    cb: Longint;
    pszTitle: POleStr;
    size: TSize;
    pszDocString: POleStr;
    pszHelpFile: POleStr;
    dwHelpContext: Longint;
  end;
  TPropPageInfo = tagPROPPAGEINFO;
  {$EXTERNALSYM PROPPAGEINFO}
  PROPPAGEINFO = TPropPageInfo;

  // IPropertyPageSite interface
  {$EXTERNALSYM IPropertyPageSite}
  IPropertyPageSite = interface
    ['{B196B28C-BAB4-101A-B69C-00AA00341D07}']
    function OnStatusChange(flags: Longint): HResult; stdcall;
    function GetLocaleID(out localeID: TLCID): HResult; stdcall;
    function GetPageContainer(out unk: IUnknown): HResult; stdcall;
    function TranslateAccelerator(msg: PMsg): HResult; stdcall;
  end;

  // IPropertyPage interface
  {$EXTERNALSYM IPropertyPage}
  IPropertyPage = interface
    ['{B196B28D-BAB4-101A-B69C-00AA00341D07}']
    function SetPageSite(const pageSite: IPropertyPageSite): HResult; stdcall;
    function Activate(hwndParent: HWnd; const rc: TRect; bModal: BOOL): HResult;
      stdcall;
    function Deactivate: HResult; stdcall;
    function GetPageInfo(out pageInfo: TPropPageInfo): HResult; stdcall;
    function SetObjects(cObjects: Longint; pUnkList: PUnknownList): HResult; stdcall;
    function Show(nCmdShow: Integer): HResult; stdcall;
    function Move(const rect: TRect): HResult; stdcall;
    function IsPageDirty: HResult; stdcall;
    function Apply: HResult; stdcall;
    function Help(pszHelpDir: POleStr): HResult; stdcall;
    function TranslateAccelerator(msg: PMsg): HResult; stdcall;
  end;

  // ISpecifyPropertyPages interface
  {$EXTERNALSYM ISpecifyPropertyPages}
  ISpecifyPropertyPages = interface
    ['{B196B28B-BAB4-101A-B69C-00AA00341D07}']
    function GetPages(out pages: TCAGUID): HResult; stdcall;
  end;

  {$EXTERNALSYM OleCreatePropertyFrame}
  function OleCreatePropertyFrame(hwndOwner: HWnd; x, y: Integer;
    lpszCaption: POleStr; cObjects: Integer; pObjects: Pointer;
    cPages: Integer; pPageCLSIDs: Pointer; lcid: TLCID; dwReserved: Longint;
    pvReserved: Pointer): HResult; stdcall; external 'olepro32.dll' name
    'OleCreatePropertyFrame';
  {$EXTERNALSYM VariantInit}
  procedure VariantInit(var varg: OleVariant); stdcall; external
    'oleaut32.dll' name 'VariantInit';
  {$EXTERNALSYM VariantClear}
  function VariantClear(var varg: OleVariant): HResult; stdcall; external
    'oleaut32.dll' name 'VariantClear';

  function FindVarData(const V: Variant): PVarData;
  function VarIsType(const V: Variant; AVarType: TVarType): Boolean;

{$ENDIF}
// martin end

const
  IID_IPropertyBag          : TGUID = '{55272A00-42CB-11CE-8135-00AA004BB851}';
  IID_ISpecifyPropertyPages : TGUID = '{B196B28B-BAB4-101A-B69C-00AA00341D07}';
  IID_IPersistStream        : TGUID = '{00000109-0000-0000-C000-000000000046}';
  IID_IMoniker              : TGUID = '{0000000F-0000-0000-C000-000000000046}';

  // MS Mepg4 DMO
  MEDIASUBTYPE_MP42         : TGUID = '{3234504D-0000-0010-8000-00AA00389B71}';
  // DIVX
  MEDIASUBTYPE_DIVX         : TGUID = '{58564944-0000-0010-8000-00AA00389B71}';
  // VoxWare MetaSound
  MEDIASUBTYPE_VOXWARE      : TGUID = '{00000075-0000-0010-8000-00AA00389B71}';

  MiliSecPerDay : Cardinal = 86400000;
  MAX_TIME : Int64 = $7FFFFFFFFFFFFFFF;

  bits555: array[0..2] of DWord = ($007C00, $0003E0, $00001F);
  bits565: array[0..2] of DWord = ($00F800, $0007E0, $00001F);
  bits888: array[0..2] of DWord = ($FF0000, $00FF00, $0000FF);

////////////////////////////////////////////////////////////////////////////////
// DIVX ressources translated from latest OpenDivx DirectX Codec

  // divx
  CLSID_DIVX    : TGUID = '{78766964-0000-0010-8000-00aa00389b71}';
  // DIVX
  CLSID_DivX_U  : TGUID = '{58564944-0000-0010-8000-00aa00389b71}';
  // dvx1
  CLSID_DivX_   : TGUID = '{31787664-0000-0010-8000-00aa00389b71}';
  // DVX1
  CLSID_DivX__U : TGUID = '{31585644-0000-0010-8000-00aa00389b71}';
  // dx50
  CLSID_dx50    : TGUID = '{30357864-0000-0010-8000-00aa00389b71}';
  // DX50
  CLSID_DX50_   : TGUID = '{30355844-0000-0010-8000-00aa00389b71}';
  // div6
  CLSID_div6    : TGUID = '{36766964-0000-0010-8000-00aa00389b71}';
  // DIV6
  CLSID_DIV6_   : TGUID = '{36564944-0000-0010-8000-00aa00389b71}';
  // div5
  CLSID_div5    : TGUID = '{35766964-0000-0010-8000-00aa00389b71}';
  // DIV5
  CLSID_DIV5_   : TGUID = '{35564944-0000-0010-8000-00aa00389b71}';
  // div4
  CLSID_div4    : TGUID = '{34766964-0000-0010-8000-00aa00389b71}';
  // DIV4
  CLSID_DIV4_   : TGUID = '{34564944-0000-0010-8000-00aa00389b71}';
  // div3
  CLSID_div3    : TGUID = '{33766964-0000-0010-8000-00aa00389b71}';
  // DIV3
  CLSID_DIV3_   : TGUID = '{33564944-0000-0010-8000-00aa00389b71}';

  CLSID_DIVXCodec           : TGUID = '{78766964-0000-0010-8000-00aa00389b71}';
  IID_IIDivXFilterInterface : TGUID = '{D132EE97-3E38-4030-8B17-59163B30A1F5}';
  CLSID_DivXPropertiesPage  : TGUID = '{310e42a0-f913-11d4-887c-006008dc5c26}';

  // sb, lee start 2014-08-05
  // Windows Media Advanced
  MEDIASUBTYPE_WVC1         : TGUID = '{31435657-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_WMAUDIO2     : TGUID = '{00000161-0000-0010-8000-00AA00389B71}';

  CLSID_FileSourceAsync     : TGUID = '{E436EBB5-524F-11CE-9F53-0020AF0BA770}';
  CLSID_WMAudioDecoderDMO   : TGUID = '{2EEB4ADF-4578-4D10-BCA7-BB955F56320A}';
  CLSID_WavDest             : TGUID = '{3C78B8E2-6C4D-11D1-ADE2-0000F8754B99}';
  CLSID_WavParser           : TGUID = '{D51BD5A1-7548-11CF-A520-0080C77EF58A}';
  CLSID_MP3Dest             : TGUID = '{C58D264D-386D-46FD-B9B1-5F3BCE893FB2}';

  CLSID_WaveformDest        : TGUID = '{3487143E-1B88-408E-B517-2EF59EB367EE}';
  IID_IWaveformDest         : TGUID = '{D21715D3-22F5-4E43-870B-A5E35CFBA31E}';
  MEDIASUBTYPE_Waveform     : TGUID = '{AC8B6BBA-B203-44A3-825A-7B743E520CC9}';

  CLSID_PeakmeterDest       : TGUID = '{AB6B3560-BA1B-496A-8587-EE9BBB7DE9D3}';
  IID_IPeakmeterDest        : TGUID = '{19577B93-12EB-4C2D-AF9D-718C912D9A3F}';
  MEDIASUBTYPE_Peakmeter    : TGUID = '{E5A5B2E5-63B7-40D2-BA91-75A5B90B7EDE}';

  CLSID_SonyMXFSplitter     : TGUID = '{CCE7BD95-3BC4-4CFB-9664-0BF83201BE09}';
  MEDIASUBTYPE_SonyMXF      : TGUID = '{CCE7BD95-3BC4-4CFB-9664-0BF83201BE09}';
  CLSID_SonyMpegDecoder     : TGUID = '{31BBD420-05DA-44E3-AB44-1AEE05CD96DF}';
  CLSID_SonyTimecodeRenderer: TGUID = '{DA3E0EC5-9CB0-423D-B454-4EFD21C98313}';
  CLSID_SonyAudioMixer      : TGUID = '{EB8EE358-DCD8-4D8E-A989-27DA8E5C6B49}';
  IID_ISonyBasicTimecode    : TGUID = '{A7A6312B-2E1F-4CD6-A728-B3C92C15EF5D}';
  MEDIATYPE_SonyTimecode    : TGUID = '{0482DEE3-7817-11CF-8A03-00AA006ECB65}';

  CLSID_GDCLMP4Splitter     : TGUID = '{025BE2E4-1787-4DA4-A585-C5B2B9EEB57C}';
  CLSID_MonogramMP4Splitter : TGUID = '{61F47056-E400-43D3-AF1E-AB7DFFD4C4AD}';
  MEDIASUBTYPE_H264_AAC_MP4 : TGUID = '{08E22ADA-B715-45ED-9D20-7B87750301D4}';

  CLSID_GSVideoConfirming   : TGUID = '{03CC25BF-B348-48ba-A52F-C15C88085B33}';
  CLSID_GSVideoConfirmingProp: TGUID = '{3715A88A-F18D-4fd6-8A01-652A0258A1CC}';
  IID_IGSVideoConfirming    : TGUID = '{0E4071DD-534E-416e-A5D0-3733CCEC9C43}';

  CLSID_GSAudioConfirming   : TGUID = '{19877E56-DD13-4AEB-86BD-46102CE2D34A}';
  CLSID_GSAudioConfirmingProp: TGUID = '{AEEB070F-942A-4742-8B64-2E2CC0C09AE2}';
  IID_IGSAudioConfirming    : TGUID = '{2B91F6BD-7CCB-467F-B650-72838761DF71}';
  IID_IGSAudioConfirming2   : TGUID = '{D4BB55EC-81CC-4765-A939-F4F85E729A0B}';

  CLSID_MainConceptMXFDemultiplexer: TGUID = '{00098205-76CC-497E-98A1-6EF10D0BF26C}';
  CLSID_MainConceptDecoder: TGUID = '{BC4EB321-771F-4E9F-AF67-37C631ECA106}';

  CLSID_AudioTypeConverter: TGUID = '{495AA21A-1093-4B7E-90BB-3EC9555F7511}';

	CLSID_MLAudioMixer: TGUID = '{C54EAA68-7047-415D-A7EB-5131A655A6CD}';
  IID_IMLAudioMixer: TGUID = '{2F20BB48-8D2B-4d09-AC15-0ACC8DDE8BD5}';

//  CLSID_WMAudioMixer: TGUID = '{8D629C61-0E85-4D57-ABD4-20979A675292}';
  CLSID_AudioMixer: TGUID = '{D86A38E4-ACC5-4053-A384-E2A08D1124A6}';
  CLSID_AudioMixerPropertyPage: TGUID = '{FDA73553-7A60-4B58-B6B0-1F753C069E98}';

  IID_IAudioMixer: TGUID = '{67F96898-3B42-4599-90C6-9B237C9D43D7}';

  CLSID_GSAudioMultiplexerFilter: TGUID = '{E3E8305B-5764-4766-B921-12EDEC386E86}';
  CLSID_GSFileSourceAyncFilter: TGUID = '{5E947E0D-6B3F-4A7A-8566-DB94DD6A438A}';

  FrameRate23_98: Double = 23.98;
  FrameRate23_976: Double = 23.976;
  FrameRate29_97: Double = 29.97;
  FrameRate30_00: Double = 30.00;
  FrameRate59_94: Double = 59.94;
  FrameRate60_00: Double = 60.00;

  JPGHeader = $e0ffd8ff;
  GIFHeader = $38464947;
  BMPHeader = $38764D42;
  // sb, lee end

  // sb, lee start 2016-08-10
  MEDIASUBTYPE_AVC1: TGUID = '{31435641-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_dvc: TGUID = '{20637664-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_FLV1: TGUID = '{31564C46-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_FMP4: TGUID = '{34504D46-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_H263: TGUID = '{33363248-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_H264: TGUID = '{34363248-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_H265: TGUID = '{35363268-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_HEVC: TGUID = '{31435648-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_HVC1: TGUID = '{43564548-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_XVID: TGUID = '{44495658-0000-0010-8000-00AA00389B71}';

  MEDIASUBTYPE_I420: TGUID = '{30323449-0000-0010-8000-00AA00389B71}';

  MEDIASUBTYPE_PCM: TGUID = '{00000001-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_ADTS: TGUID = '{53544441-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_AMR: TGUID = '{726D6173-0000-0010-8000-00AA00389B71}';
  MEDIASUBTYPE_MP2: TGUID = '{E06D802B-DB46-11CF-B4D1-00805F6CBBEA}';
  // sb, lee end

type
  // sb, lee start 2018-04-12
  TFrameTypes = (
    ftProgressive = 0,
    ftTopFF = 1,
    ftBottomFF = 2
    );

  // sb, lee end


{$IFDEF VER130}
  PPointer = ^Pointer;
{$ENDIF}
{$IFNDEF UNICODE}
  UnicodeString = WideString;
{$ENDIF}

  { Interface to control the Divx Decoder filter.
    TODO: discover the last function ... }
  IDivXFilterInterface = interface(IUnknown)
	['{D132EE97-3E38-4030-8B17-59163B30A1F5}']
    { OpenDivx }
    // current postprocessing level 0..100
    function get_PPLevel(out PPLevel: integer): HRESULT; stdcall;
    // new postprocessing level 0..100
    function put_PPLevel(PPLevel: integer): HRESULT; stdcall;
    // Put the default postprocessing = 0
    function put_DefaultPPLevel: HRESULT; stdcall;
    { DIVX }
    function put_MaxDelayAllowed(maxdelayallowed: integer): HRESULT; stdcall;
    function put_Brightness(brightness: integer): HRESULT; stdcall;
    function put_Contrast(contrast: integer): HRESULT; stdcall;
    function put_Saturation(saturation: integer): HRESULT; stdcall;
    function get_MaxDelayAllowed(out maxdelayallowed: integer): HRESULT; stdcall;
    function get_Brightness(out brightness: integer): HRESULT; stdcall;
    function get_Contrast(out contrast: integer): HRESULT; stdcall;
    function get_Saturation(out saturation: integer): HRESULT; stdcall;
    function put_AspectRatio(x, y: integer): HRESULT; stdcall;
    function get_AspectRatio(out x, y: integer): HRESULT; stdcall;
  end;

  // sb, lee start 2014-08-05
  { Interface to control the sony timecoderenderer filter.
    TODO: discover the last function ... }
  ISonyBasicTimecode = interface(IUnknown)
	['{A7A6312B-2E1F-4CD6-A728-B3C92C15EF5D}']
    function GetConnectionTimecode(out pTimecodeSample: TTimeCodeSample): HResult; stdcall;
    function GetCurrentTimecode(out pTimecodeSample: TTimeCodeSample): HResult; stdcall;
    function get_Timecode(out pTimecodeSample: TTimeCodeSample): HResult; stdcall;
    function getTimecodeString(out pTimecodeString: PWideChar): HResult; stdcall;
  end;

  { Interface to control the gemini-soft videoconfirming filter.
    TODO: discover the last function ... }
  TGSSpeedChangeAlgorithms = (
    saDropNCopy = 0,
    saBlend	    = 1
    );

  TGSResizeMethods = (
    rmStretch	     = 0,
    rmInscribe     = 1,
    rmCircumscribe = 2
    );

  TGSResizeAlgorithms = (
    raLanczos	 = 0,
    raBicubic	 = 1,
    raBilinear= 2
    );

  TGSDeinterlaceAlgorithms = (
    daBlend	= 0,
    daCAVT	= 1
    );

  TGSVideoParams = record
    Width: Integer;
    Height: Integer;
    AspectX: Integer;
    AspectY: Integer;
    FrameDuration: Int64;
    Interlaced: Integer;
    TopFieldFirst: Integer;
    BottomUp: Integer;
    Region: TRect;
  end;
  PGSVideoParams = ^TGSVideoParams;

  TGSVideoConformingParams = record
    VideoParams: TGSVideoParams;
    UseSize: Integer;
    UseRegion: Integer;
    UseAspect: Integer;
    ResizeMethods: TGSResizeMethods;
    ResizeAlgorithms: TGSResizeAlgorithms;
    UseFrameDuration: Integer;
    SpeedChangeAlgorithms: TGSSpeedChangeAlgorithms;
    UseInterlaced: Integer;
    DeinterlaceAlgorithms: TGSDeinterlaceAlgorithms;
    UseVideoInfo2: Integer;
    EnableRGB32Output: Integer;
    EnableRGB24Output: Integer;
    EnableYV12Output: Integer;
    EnableYUY2Output: Integer;
  end;
  PGSVideoConformingParams = ^TGSVideoConformingParams;

  IGSVideoConfirming = interface(IUnknown)
	['{0E4071DD-534E-416e-A5D0-3733CCEC9C43}']
    function SetInputParamsForcing(pParams: PGSVideoConformingParams): HResult; stdcall;
    function GetInputParamsForcing(out pParams: TGSVideoConformingParams): HResult; stdcall;
    function SetParams(pParams: PGSVideoConformingParams): HResult; stdcall;
    function GetParams(out pParams: TGSVideoConformingParams): HResult; stdcall;
    function GetInputVideoParams(out pParams: TGSVideoParams): HResult; stdcall;
  end;

  { Interface to control the gemini-soft audioconfirming filter.
    TODO: discover the last function ... }
  TGSMixerModes = (
    mmAsIs = 0,
    mmCustom = 1
    );

  TGSAudioParams = record
    SampleRate: Integer;
    ChannelsCount: Integer;
  end;
  PGSAudioParams = ^TGSAudioParams;

  TGSAudioConformingParams = record
    Params: TGSAudioParams;
    UseSampleRate: Integer;
    UseChannelsCount: Integer;
    MixerMode: TGSMixerModes;
  end;
  PGSAudioConformingParams = ^TGSAudioConformingParams;

  TGSBitsPerSampleFormats = (
    bpsf8Integer = 1,
    bpsf16Integer = 2,
    bpsf24Integer = 4,
    bpsf32Integer = 8,
    bpsf32Float = 16
    );

  TGSAudioParams2 = record
    SampleRate: Integer;
    ChannelsCount: Integer;
    Format: TGSBitsPerSampleFormats;
  end;
  PGSAudioParams2 = ^TGSAudioParams2;

  TGSAudioConformingParams2 = record
    Params: TGSAudioParams2;
    UseSampleRate: Integer;
    UseChannelsCount: Integer;
    UseFormat: Integer;
    MixerMode: TGSMixerModes;
    AllowedInputFormats: Integer;
  end;
  PGSAudioConformingParams2 = ^TGSAudioConformingParams2;

  IGSAudioConfirming = interface(IUnknown)
	['{2B91F6BD-7CCB-467f-B650-72838761DF71}']
    function SetParams(pParams: PGSAudioConformingParams): HResult; stdcall;
    function GetParams(out pParams: TGSAudioConformingParams): HResult; stdcall;
    function GetInputAudioParams(out pParams: TGSAudioParams): HResult; stdcall;
    function SetMatrix(OutChannelIndex: Integer; InChannelIndex: Integer; pValue: Double): HResult; stdcall;
    function GetMatrix(OutChannelIndex: Integer; InChannelIndex: Integer; out pValue: Double): HResult; stdcall;
  end;

  IGSAudioConfirming2 = interface(IGSAudioConfirming)
	['{D4BB55EC-81CC-4765-A939-F4F85E729A0B}']
    function SetParams2(pParams2: PGSAudioConformingParams2): HResult; stdcall;
    function GetParams2(out pParams2: TGSAudioConformingParams2): HResult; stdcall;
    function GetInputAudioParams2(out pParams: TGSAudioParams2): HResult; stdcall;
  end;

  TMLAudioMixerMode = (
    AM_STEREO_TO_STEREO	= 0,
	  AM_MONO_TO_STEREO	= 1,
	  AM_MONO_TO_MONO	= 2 ,
	  AM_CUSTOM	= 3
    );

  IMLAudioMixer = interface(IUnknown)
	['{2F20BB48-8D2B-4d09-AC15-0ACC8DDE8BD5}']
    function SetMode(eMode: TMLAudioMixerMode): HResult; stdcall;
    function GetMode(out eMode: TMLAudioMixerMode): HResult; stdcall;
    function GetInputPinCount(out pnCount: Integer): HResult; stdcall;
    function GetOutputPinCount(out pnCount: Integer): HResult; stdcall;
    function QueryInputPinConnected(nInputPin: Integer; out pbConnected: Boolean): HResult; stdcall;
    function QueryOutputPinConnected(nOutputPin: Integer; out pbConnected: Boolean): HResult; stdcall;
    function GetOutputChannels(nOutputPin: Integer; out pnChannels, pnChannelMask, pnFrequency, pnBitsPerSample: Integer): HResult; stdcall;
    function SetOutputChannels(nOutputPin, pnChannels, pnChannelMask, pnFrequency, pnBitsPerSample: Integer): HResult; stdcall;
    function GetInputChannels(nInputPin: Integer; out pnChannels, pnChannelMask, pnFrequency, pnBitsPerSample: Integer): HResult; stdcall;
    function GetGain(nInputPin, nInputChannel, nOutputPin, nOutputChannel: Integer; out dblGain: Double): HResult; stdcall;
    function SetGain(nInputPin, nInputChannel, nOutputPin, nOutputChannel: Integer; dblGain: Double): HResult; stdcall;
    function SetRangeCompression(nOutputPin, nOutputChannel: Integer; dblThreshold, dblRatio: Double): HResult; stdcall;
    function GetRangeCompression(nOutputPin, nOutputChannel: Integer; out dblThreshold, dblRatio: Double): HResult; stdcall;
    function SetEOSUsage(bWaitAll: Boolean): HResult; stdcall;
    function GetEOSUsage(out bWaitAll: Boolean): HResult; stdcall;
    function SetDelay(nDelay: Integer): HResult; stdcall;
    function GetDelay(out pnDelay: Integer): HResult; stdcall;
    function FillGaps(bFill: Boolean; nMasterPin: Integer): HResult; stdcall;
    function IsGapsFilling(out bFill: Boolean; out nMasterPin: Integer): HResult; stdcall;
  end;

type
  TAudioMixerDefaultMode = (
    DM_MONO,
    DM_STEREO,
    DM_5_1,
    DM_7_1,
    DM_CUSTOM
    );

  IAudioMixer = interface(IunKnown)
  ['{67F96898-3B42-4599-90C6-9B237C9D43D7}']
    function SetPassthru(Passthru: Boolean): HRESULT; stdcall;
    function GetPassthru(out Passthru: Boolean): HRESULT; stdcall;

    function SetDefaultMode(DefaultMode: TAudioMixerDefaultMode): HRESULT; stdcall;
    function GetDefaultMode(out DefaultMode: TAudioMixerDefaultMode): HRESULT; stdcall;

    function GetInputCount(out Pins: Integer): HRESULT; stdcall;
    function GetInputChannels(PinNum: Integer; out Channels: Word): HRESULT; stdcall;
    function QueryInputConnected(PinNum: Integer; out Connected: Boolean): HRESULT; stdcall;

    function GetOutputCount(out Pins: Integer): HRESULT; stdcall;
    function SetOutputChannels(PinNum, Channels: Word): HRESULT; stdcall;
    function GetOutputChannels(PinNum: Integer; out Channels: Word): HRESULT; stdcall;
    function SetOutputSampleRate(PinNum, SampleRate: DWORD): HRESULT; stdcall;
    function GetOutputSampleRate(PinNum: Integer; out SampleRate: DWORD): HRESULT; stdcall;
    function SetOutputBits(PinNum, Bits: Word): HRESULT; stdcall;
    function GetOutputBits(PinNum: Integer; out Bits: Word): HRESULT; stdcall;
    function QueryOutputConnected(PinNum: Integer; out Connected: Boolean): HRESULT; stdcall;

    function SetGain(InPinNum, InChannelNum, OutPinNum, OutCahnnelNum: Integer; Gain: Double): HRESULT; stdcall;
    function GetGain(InPinNum, InChannelNum, OutPinNum, OutCahnnelNum: Integer; out Gain: Double): HRESULT; stdcall;

    function SetRangeCompression(PinNum, ChannelNum: Integer; Threshold, Ratio: Double): HRESULT; stdcall;
    function GetRangeCompression(PinNum, ChannelNum: Integer; out Threshold, Ratio: Double): HRESULT; stdcall;

    function SetWaitAllEOS(WaitAll: Boolean): HRESULT; stdcall;
    function GetWaitAllEOS(out WaitAll: Boolean): HRESULT; stdcall;

    function SetDelay(DontCorecctDelay: Boolean; Delay: Word): HRESULT; stdcall;
    function GetDelay(out DontCorecctDelay: Boolean; out Delay: Word): HRESULT; stdcall;

    function SetFillGaps(Fill: Boolean; MasterPinNum: Integer): HRESULT; stdcall;
    function GetFillGaps(out Fill: Boolean; out MasterPinNum: Integer): HRESULT; stdcall;
  end;
  // sb, lee end

////////////////////////////////////////////////////////////////////////////////
// Ogg Vorbis

type
  TVORBISFORMAT = record
    nChannels:        WORD;
    nSamplesPerSec:   Longword;
    nMinBitsPerSec:   Longword;
    nAvgBitsPerSec:   Longword;
    nMaxBitsPerSec:   Longword;
    fQuality:         Double;
  end;

const

  // f07e245f-5a1f-4d1e-8bff-dc31d84a55ab
  CLSID_OggSplitter: TGUID = '{f07e245f-5a1f-4d1e-8bff-dc31d84a55ab}';

  // {078C3DAA-9E58-4d42-9E1C-7C8EE79539C5}
  CLSID_OggSplitPropPage: TGUID = '{078C3DAA-9E58-4d42-9E1C-7C8EE79539C5}';

  // 8cae96b7-85b1-4605-b23c-17ff5262b296
  CLSID_OggMux: TGUID = '{8cae96b7-85b1-4605-b23c-17ff5262b296}';

  // {AB97AFC3-D08E-4e2d-98E0-AEE6D4634BA4}
  CLSID_OggMuxPropPage: TGUID = '{AB97AFC3-D08E-4e2d-98E0-AEE6D4634BA4}';

  // {889EF574-0656-4B52-9091-072E52BB1B80}
  CLSID_VorbisEnc: TGUID = '{889EF574-0656-4B52-9091-072E52BB1B80}';

  // {c5379125-fd36-4277-a7cd-fab469ef3a2f}
  CLSID_VorbisEncPropPage: TGUID = '{c5379125-fd36-4277-a7cd-fab469ef3a2f}';

  // 02391f44-2767-4e6a-a484-9b47b506f3a4
  CLSID_VorbisDec: TGUID = '{02391f44-2767-4e6a-a484-9b47b506f3a4}';

  // 77983549-ffda-4a88-b48f-b924e8d1f01c
  CLSID_OggDSAboutPage: TGUID = '{77983549-ffda-4a88-b48f-b924e8d1f01c}';

  // {D2855FA9-61A7-4db0-B979-71F297C17A04}
  MEDIASUBTYPE_Ogg: TGUID = '{D2855FA9-61A7-4db0-B979-71F297C17A04}';

  // cddca2d5-6d75-4f98-840e-737bedd5c63b
  MEDIASUBTYPE_Vorbis: TGUID = '{cddca2d5-6d75-4f98-840e-737bedd5c63b}';

  // 6bddfa7e-9f22-46a9-ab5e-884eff294d9f
  FORMAT_VorbisFormat: TGUID = '{6bddfa7e-9f22-46a9-ab5e-884eff294d9f}';

// sb, lee start 2014-08-05
// WAVE and AVI Codec Registries
const
  // Audio Codecs from the Microsoft WAVE Registry
//  TWaveFormatTag = (
  WAVE_FORMAT_UNKNOWN                   = $0000; // Microsoft Unknown Wave Format
//  WAVE_FORMAT_PCM                       = $0001; // Microsoft PCM Format, Already exist in MMSystem unis.
  WAVE_FORMAT_ADPCM                     = $0002; // Microsoft ADPCM Format
  WAVE_FORMAT_IEEE_FLOAT                = $0003; // IEEE Float
  WAVE_FORMAT_VSELP                     = $0004; // Compaq Computer's VSELP
  WAVE_FORMAT_IBM_CVSD                  = $0005; // IBM CVSD
  WAVE_FORMAT_ALAW                      = $0006; // Microsoft ALAW
  WAVE_FORMAT_MULAW                     = $0007; // Microsoft MULAW
  WAVE_FORMAT_DTS                       = $0008; // Microsoft Corporation
  WAVE_FORMAT_OKI_ADPCM                 = $0010; // OKI ADPCM
  WAVE_FORMAT_DVI_ADPCM                 = $0011; // Intel's DVI ADPCM
  WAVE_FORMAT_MEDIASPACE_ADPCM          = $0012; // Videologic's MediaSpace ADPCM
  WAVE_FORMAT_SIERRA_ADPCM              = $0013; // Sierra ADPCM
  WAVE_FORMAT_G723_ADPCM                = $0014; // G.723 ADPCM
  WAVE_FORMAT_DIGISTD                   = $0015; // DSP Solution's DIGISTD
  WAVE_FORMAT_DIGIFIX                   = $0016; // DSP Solution's DIGIFIX
  WAVE_FORMAT_DIALOGIC_OKI_ADPCM        = $0017; // Dialogic OKI ADPCM
  WAVE_FORMAT_MEDIAVISION_ADPCM         = $0018; // MediaVision ADPCM
  WAVE_FORMAT_CU_CODEC                  = $0019; // Hewlett-Packard CU
  WAVE_FORMAT_YAMAHA_ADPCM              = $0020; // Yamaha ADPCM
  WAVE_FORMAT_SONARC                    = $0021; // Speech Compression's Sonarc
  WAVE_FORMAT_DSPGROUP_TRUESPEECH       = $0022; // DSP Group's True Speech
  WAVE_FORMAT_ECHOSC1                   = $0023; // Echo Speech's EchoSC1
  WAVE_FORMAT_AUDIOFILE_AF36            = $0024; // Audiofile AF36
  WAVE_FORMAT_APTX                      = $0025; // Audio Processing Technology APTX
  WAVE_FORMAT_AUDIOFILE_AF10            = $0026; // AudioFile AF10
  WAVE_FORMAT_PROSODY_1612              = $0027; // Prosody 1612
  WAVE_FORMAT_LRC                       = $0028; // Merging Technologies S.A. LRC
  WAVE_FORMAT_DOLBY_AC2                 = $0030; // Dolby AC2
  WAVE_FORMAT_GSM610                    = $0031; // GSM610
  WAVE_FORMAT_MSNAUDIO                  = $0032; // MSNAudio
  WAVE_FORMAT_ANTEX_ADPCME              = $0033; // Antex Electronics ADPCME
  WAVE_FORMAT_CONTROL_RES_VQLPC         = $0034; // Control Resources VQLPC
  WAVE_FORMAT_DIGIREAL                  = $0035; // Digireal
  WAVE_FORMAT_DIGIADPCM                 = $0036; // DigiADPCM
  WAVE_FORMAT_CONTROL_RES_CR10          = $0037; // Control Resources CR10
  WAVE_FORMAT_NMS_VBXADPCM              = $0038; // Natural MicroSystems VBXADPCM
  WAVE_FORMAT_ROLAND_RDAC               = $0039; // Roland RDAC
  WAVE_FORMAT_ECHOSC3                   = $003A; // EchoSC3
  WAVE_FORMAT_ROCKWELL_ADPCM            = $003B; // Rockwell ADPCM
  WAVE_FORMAT_ROCKWELL_DIGITALK         = $003C; // RRockwell Digit LK
  WAVE_FORMAT_XEBEC                     = $003D; // Xebec
  WAVE_FORMAT_G721_ADPCM                = $0040; // Antex Electronics G.721
  WAVE_FORMAT_G728_CELP                 = $0041; // G.728 CELP
  WAVE_FORMAT_MSG723                    = $0042; // MSG723
  WAVE_FORMAT_MPEG                      = $0050; // MPEG
  WAVE_FORMAT_RT24                      = $0052; // RT24
  WAVE_FORMAT_PAC                       = $0053; // PAC
  WAVE_FORMAT_MPEGLAYER3                = $0055; // MPEG Layer 3
  WAVE_FORMAT_LUCENT_G723               = $0059; // Lucent G.723
  WAVE_FORMAT_CIRRUS                    = $0060; // Cirrus Logic
  WAVE_FORMAT_ESPCM                     = $0061; // ESPCM
  WAVE_FORMAT_VOXWARE                   = $0062; // Voxware
  WAVE_FORMAT_CANOPUS_ATRAC             = $0063; // Canopus Atrac
  WAVE_FORMAT_G726_ADPCM                = $0064; // G.726 ADPCM
  WAVE_FORMAT_G722_ADPCM                = $0065; // G.722 ADPCM
  WAVE_FORMAT_DSAT                      = $0066; // DSAT
  WAVE_FORMAT_DSAT_DISPLAY              = $0067; // DSAT Display
  WAVE_FORMAT_VOXWARE_BYTE_ALIGNED      = $0069; // Voxware Byte Aligned
  WAVE_FORMAT_VOXWARE_AC8               = $0070; // Voxware AC8
  WAVE_FORMAT_VOXWARE_AC10              = $0071; // Voxware AC10
  WAVE_FORMAT_VOXWARE_AC16              = $0072; // Voxware AC16
  WAVE_FORMAT_VOXWARE_AC20              = $0073; // Voxware AC20
  WAVE_FORMAT_VOXWARE_RT24              = $0074; // Voxware MetaVoice
  WAVE_FORMAT_VOXWARE_RT29              = $0075; // Voxware MetaSound
  WAVE_FORMAT_VOXWARE_RT29HW            = $0076; // Voxware RT29HW
  WAVE_FORMAT_VOXWARE_VR12              = $0077; // Voxware VR12
  WAVE_FORMAT_VOXWARE_VR18              = $0078; // Voxware VR18
  WAVE_FORMAT_VOXWARE_TQ40              = $0079; // Voxware TQ40
  WAVE_FORMAT_SOFTSOUND                 = $0080; // Softsound
  WAVE_FORMAT_VOXWARE_TQ60              = $0081; // Voxware TQ60
  WAVE_FORMAT_MSRT24                    = $0082; // MSRT24
  WAVE_FORMAT_G729A                     = $0083; // G.729A
  WAVE_FORMAT_MVI_MVI2                  = $0084; // MVI MV12
  WAVE_FORMAT_DF_G726                   = $0085; // DataFusion G.726
  WAVE_FORMAT_DF_GSM610                 = $0086; // DataFusion GSM610
  WAVE_FORMAT_ISIAUDIO                  = $0088; // ISIAudio
  WAVE_FORMAT_ONLIVE                    = $0089; // Onlive
  WAVE_FORMAT_SBC24                     = $0091; // SBC24
  WAVE_FORMAT_DOLBY_AC3_SPDIF           = $0092; // Dolby AC3 SPDIF
  WAVE_FORMAT_MEDIASONIC_G723           = $0093; // MediaSonic
  WAVE_FORMAT_PROSODY_8KBPS             = $0094; // Aculab plc
  WAVE_FORMAT_ZYXEL_ADPCM               = $0097; // ZyXEL ADPCM
  WAVE_FORMAT_PHILIPS_LPCBB             = $0098; // Philips Speech Processing
  WAVE_FORMAT_PACKED                    = $0099; // Studer Professional Audio AG
  WAVE_FORMAT_MALDEN_PHONYTALK          = $00A0; // Malden Electronics
  WAVE_FORMAT_RHETOREX_ADPCM            = $0100; // Rhetorex ADPCM
  WAVE_FORMAT_IRAT                      = $0101; // BeCubed Software's IRAT
  WAVE_FORMAT_VIVO_G723                 = $0111; // Vivo G.723
  WAVE_FORMAT_VIVO_SIREN                = $0112; // Vivo Siren
  WAVE_FORMAT_DIGITAL_G723              = $0123; // Digital G.723
  WAVE_FORMAT_SANYO_LD_ADPCM            = $0125; // Sanyo Electric ADPCM
  WAVE_FORMAT_SIPROLAB_ACEPLNET         = $0130; // Sipro Lab Telecom ACEPLNET
  WAVE_FORMAT_SIPROLAB_ACELP4800        = $0131; // Sipro Lab Telecom ACELP4800
  WAVE_FORMAT_SIPROLAB_ACELP8V3         = $0132; // Sipro Lab Telecom ACELP8V3
  WAVE_FORMAT_SIPROLAB_G729             = $0133; // Sipro Lab Telecom G729
  WAVE_FORMAT_SIPROLAB_G729A            = $0134; // Sipro Lab Telecom G729A
  WAVE_FORMAT_SIPROLAB_KELVIN           = $0135; // Sipro Lab Telecom KELVIN
  WAVE_FORMAT_G726ADPCM                 = $0140; // Dictaphone G726 ADPCM
  WAVE_FORMAT_QUALCOMM_PUREVOICE        = $0150; // Qualcomm PUREVOICE
  WAVE_FORMAT_QUALCOMM_HALFRATE         = $0151; // Qualcomm HALFRATE
  WAVE_FORMAT_TUBGSM                    = $0155; // Ring Zero Systems TUBGSM
  WAVE_FORMAT_MSAUDIO1                  = $0160; // Microsoft Soft Audio1
  WAVE_FORMAT_CREATIVE_ADPCM            = $0200; // Creative ADPCM
  WAVE_FORMAT_CREATIVE_FASTSPEECH8      = $0202; // Creative FastSpeech8
  WAVE_FORMAT_CREATIVE_FASTSPEECH10     = $0203; // Creative FastSpeech10
  WAVE_FORMAT_UHER_ADPCM                = $0210; // UHER informatic GmbH ADPCM
  WAVE_FORMAT_QUARTERDECK               = $0220; // Quarterdeck
  WAVE_FORMAT_ILINK_VC                  = $0230; // I-link VC
  WAVE_FORMAT_RAW_SPORT                 = $0240; // Aureal Semiconductor ROW SPORT
  WAVE_FORMAT_IPI_HSX                   = $0250; // Interactive Products HSX
  WAVE_FORMAT_IPI_RPELP                 = $0251; // Interactive Products RPELP
  WAVE_FORMAT_CS2                       = $0260; // Consistent Software CS2
  WAVE_FORMAT_SONY_SCX                  = $0270; // Sony SCX
  WAVE_FORMAT_FM_TOWNS_SND              = $0300; // Fujitsu FM Towns Snd
  WAVE_FORMAT_BTV_DIGITAL               = $0400; // Brooktree BTV Digital
  WAVE_FORMAT_QDESIGN_MUSIC             = $0450; // QDesign Music
  WAVE_FORMAT_VME_VMPCM                 = $0680; // VME VMPCM
  WAVE_FORMAT_TPC                       = $0681; // AT&T Labs; Inc.
  WAVE_FORMAT_OLIGSM                    = $1000; // OLIGSM
  WAVE_FORMAT_OLIADPCM                  = $1001; // OLIADPCM
  WAVE_FORMAT_OLICELP                   = $1002; // OLICELP
  WAVE_FORMAT_OLISBC                    = $1003; // OLISBC
  WAVE_FORMAT_OLIOPR                    = $1004; // OLIOPR
  WAVE_FORMAT_LH_CODEC                  = $1100; // LH Codec
  WAVE_FORMAT_NORRIS                    = $1400; // Norris
//  WAVE_FORMAT_ISIAUDIO                  = $1401; // ISIAudio
  WAVE_FORMAT_SOUNDSPACE_MUSICOMPRESS   = $1500; // Soundspace Music Compression
  WAVE_FORMAT_DVM                       = $2000; // DVM

  // Windows Media
  WAVE_FORMAT_ASF_AUDIO                 = $0161; // Windows Media Audio 7, 8, 9
  WAVE_FORMAT_ASF_AUDIO9_PRO            = $0162; // Windows Media Audio 9 Professional
  WAVE_FORMAT_ASF_AUDIO9_LOSS           = $0163; // Windows Media Audio 9 Lossless
  WAVE_FORMAT_ASF_GSM_AMR               = $7A21; // Windows Media Audio Fixed bit rate, no SID
  WAVE_FORMAT_ASF_GSM_AMR_SID           = $7A22; // Windows Media Audio Variable bit rate, including SID
//    );

  // Audio Codecs Name
  WAVE_FORMAT_NAME_UNKNOWN                   = 'Microsoft Unknown Wave Format';
  WAVE_FORMAT_NAME_PCM                       = 'Microsoft PCM Format';
  WAVE_FORMAT_NAME_ADPCM                     = 'Microsoft ADPCM Format';
  WAVE_FORMAT_NAME_IEEE_FLOAT                = 'IEEE Float';
  WAVE_FORMAT_NAME_VSELP                     = 'Compaq Computer''s VSELP';
  WAVE_FORMAT_NAME_IBM_CVSD                  = 'IBM CVSD';
  WAVE_FORMAT_NAME_ALAW                      = 'Microsoft ALAW';
  WAVE_FORMAT_NAME_MULAW                     = 'Microsoft MULAW';
  WAVE_FORMAT_NAME_DTS                       = 'Microsoft Corporation';
  WAVE_FORMAT_NAME_OKI_ADPCM                 = 'OKI ADPCM';
  WAVE_FORMAT_NAME_DVI_ADPCM                 = 'Intel''s DVI ADPCM';
  WAVE_FORMAT_NAME_MEDIASPACE_ADPCM          = 'Videologic''s MediaSpace ADPCM';
  WAVE_FORMAT_NAME_SIERRA_ADPCM              = 'Sierra ADPCM';
  WAVE_FORMAT_NAME_G723_ADPCM                = 'G.723 ADPCM';
  WAVE_FORMAT_NAME_DIGISTD                   = 'DSP Solution''s DIGISTD';
  WAVE_FORMAT_NAME_DIGIFIX                   = 'DSP Solution''s DIGIFIX';
  WAVE_FORMAT_NAME_DIALOGIC_OKI_ADPCM        = 'Dialogic OKI ADPCM';
  WAVE_FORMAT_NAME_MEDIAVISION_ADPCM         = 'MediaVision ADPCM';
  WAVE_FORMAT_NAME_CU_CODEC                  = 'Hewlett-Packard CU';
  WAVE_FORMAT_NAME_YAMAHA_ADPCM              = 'Yamaha ADPCM';
  WAVE_FORMAT_NAME_SONARC                    = 'Speech Compression''s Sonarc';
  WAVE_FORMAT_NAME_DSPGROUP_TRUESPEECH       = 'DSP Group''s True Speech';
  WAVE_FORMAT_NAME_ECHOSC1                   = 'Echo Speech''s EchoSC1';
  WAVE_FORMAT_NAME_AUDIOFILE_AF36            = 'Audiofile AF36';
  WAVE_FORMAT_NAME_APTX                      = 'Audio Processing Technology APTX';
  WAVE_FORMAT_NAME_AUDIOFILE_AF10            = 'AudioFile AF10';
  WAVE_FORMAT_NAME_PROSODY_1612              = 'Prosody 1612';
  WAVE_FORMAT_NAME_LRC                       = 'Merging Technologies S.A. LRC';
  WAVE_FORMAT_NAME_DOLBY_AC2                 = 'Dolby AC2';
  WAVE_FORMAT_NAME_GSM610                    = 'GSM610';
  WAVE_FORMAT_NAME_MSNAUDIO                  = 'MSNAudio';
  WAVE_FORMAT_NAME_ANTEX_ADPCME              = 'Antex Electronics ADPCME';
  WAVE_FORMAT_NAME_CONTROL_RES_VQLPC         = 'Control Resources VQLPC';
  WAVE_FORMAT_NAME_DIGIREAL                  = 'Digireal';
  WAVE_FORMAT_NAME_DIGIADPCM                 = 'DigiADPCM';
  WAVE_FORMAT_NAME_CONTROL_RES_CR10          = 'Control Resources CR10';
  WAVE_FORMAT_NAME_NMS_VBXADPCM              = 'Natural MicroSystems VBXADPCM';
  WAVE_FORMAT_NAME_ROLAND_RDAC               = 'Roland RDAC';
  WAVE_FORMAT_NAME_ECHOSC3                   = 'EchoSC3';
  WAVE_FORMAT_NAME_ROCKWELL_ADPCM            = 'Rockwell ADPCM';
  WAVE_FORMAT_NAME_ROCKWELL_DIGITALK         = 'RRockwell Digit LK';
  WAVE_FORMAT_NAME_XEBEC                     = 'Xebec';
  WAVE_FORMAT_NAME_G721_ADPCM                = 'Antex Electronics G.721';
  WAVE_FORMAT_NAME_G728_CELP                 = 'G.728 CELP';
  WAVE_FORMAT_NAME_MSG723                    = 'MSG723';
  WAVE_FORMAT_NAME_MPEG                      = 'MPEG';
  WAVE_FORMAT_NAME_RT24                      = 'RT24';
  WAVE_FORMAT_NAME_PAC                       = 'PAC';
  WAVE_FORMAT_NAME_MPEGLAYER3                = 'MPEG Layer 3';
  WAVE_FORMAT_NAME_LUCENT_G723               = 'Lucent G.723';
  WAVE_FORMAT_NAME_CIRRUS                    = 'Cirrus Logic';
  WAVE_FORMAT_NAME_ESPCM                     = 'ESPCM';
  WAVE_FORMAT_NAME_VOXWARE                   = 'Voxware';
  WAVE_FORMAT_NAME_CANOPUS_ATRAC             = 'Canopus Atrac';
  WAVE_FORMAT_NAME_G726_ADPCM                = 'G.726 ADPCM';
  WAVE_FORMAT_NAME_G722_ADPCM                = 'G.722 ADPCM';
  WAVE_FORMAT_NAME_DSAT                      = 'DSAT';
  WAVE_FORMAT_NAME_DSAT_DISPLAY              = 'DSAT Display';
  WAVE_FORMAT_NAME_VOXWARE_BYTE_ALIGNED      = 'Voxware Byte Aligned';
  WAVE_FORMAT_NAME_VOXWARE_AC8               = 'Voxware AC8';
  WAVE_FORMAT_NAME_VOXWARE_AC10              = 'Voxware AC10';
  WAVE_FORMAT_NAME_VOXWARE_AC16              = 'Voxware AC16';
  WAVE_FORMAT_NAME_VOXWARE_AC20              = 'Voxware AC20';
  WAVE_FORMAT_NAME_VOXWARE_RT24              = 'Voxware MetaVoice';
  WAVE_FORMAT_NAME_VOXWARE_RT29              = 'Voxware MetaSound';
  WAVE_FORMAT_NAME_VOXWARE_RT29HW            = 'Voxware RT29HW';
  WAVE_FORMAT_NAME_VOXWARE_VR12              = 'Voxware VR12';
  WAVE_FORMAT_NAME_VOXWARE_VR18              = 'Voxware VR18';
  WAVE_FORMAT_NAME_VOXWARE_TQ40              = 'Voxware TQ40';
  WAVE_FORMAT_NAME_SOFTSOUND                 = 'Softsound';
  WAVE_FORMAT_NAME_VOXWARE_TQ60              = 'Voxware TQ60';
  WAVE_FORMAT_NAME_MSRT24                    = 'MSRT24';
  WAVE_FORMAT_NAME_G729A                     = 'G.729A';
  WAVE_FORMAT_NAME_MVI_MVI2                  = 'MVI MV12';
  WAVE_FORMAT_NAME_DF_G726                   = 'DataFusion G.726';
  WAVE_FORMAT_NAME_DF_GSM610                 = 'DataFusion GSM610';
  WAVE_FORMAT_NAME_ISIAUDIO                  = 'ISIAudio';
  WAVE_FORMAT_NAME_ONLIVE                    = 'Onlive';
  WAVE_FORMAT_NAME_SBC24                     = 'SBC24';
  WAVE_FORMAT_NAME_DOLBY_AC3_SPDIF           = 'Dolby AC3 SPDIF';
  WAVE_FORMAT_NAME_MEDIASONIC_G723           = 'MediaSonic';
  WAVE_FORMAT_NAME_PROSODY_8KBPS             = 'Aculab plc';
  WAVE_FORMAT_NAME_ZYXEL_ADPCM               = 'ZyXEL ADPCM';
  WAVE_FORMAT_NAME_PHILIPS_LPCBB             = 'Philips Speech Processing';
  WAVE_FORMAT_NAME_PACKED                    = 'Studer Professional Audio AG';
  WAVE_FORMAT_NAME_MALDEN_PHONYTALK          = 'Malden Electronics';
  WAVE_FORMAT_NAME_RHETOREX_ADPCM            = 'Rhetorex ADPCM';
  WAVE_FORMAT_NAME_IRAT                      = 'BeCubed Software''s IRAT';
  WAVE_FORMAT_NAME_VIVO_G723                 = 'Vivo G.723';
  WAVE_FORMAT_NAME_VIVO_SIREN                = 'Vivo Siren';
  WAVE_FORMAT_NAME_DIGITAL_G723              = 'Digital G.723';
  WAVE_FORMAT_NAME_SANYO_LD_ADPCM            = 'Sanyo Electric ADPCM';
  WAVE_FORMAT_NAME_SIPROLAB_ACEPLNET         = 'Sipro Lab Telecom ACEPLNET';
  WAVE_FORMAT_NAME_SIPROLAB_ACELP4800        = 'Sipro Lab Telecom ACELP4800';
  WAVE_FORMAT_NAME_SIPROLAB_ACELP8V3         = 'Sipro Lab Telecom ACELP8V3';
  WAVE_FORMAT_NAME_SIPROLAB_G729             = 'Sipro Lab Telecom G729';
  WAVE_FORMAT_NAME_SIPROLAB_G729A            = 'Sipro Lab Telecom G729A';
  WAVE_FORMAT_NAME_SIPROLAB_KELVIN           = 'Sipro Lab Telecom KELVIN';
  WAVE_FORMAT_NAME_G726ADPCM                 = 'Dictaphone G726 ADPCM';
  WAVE_FORMAT_NAME_QUALCOMM_PUREVOICE        = 'Qualcomm PUREVOICE';
  WAVE_FORMAT_NAME_QUALCOMM_HALFRATE         = 'Qualcomm HALFRATE';
  WAVE_FORMAT_NAME_TUBGSM                    = 'Ring Zero Systems TUBGSM';
  WAVE_FORMAT_NAME_MSAUDIO1                  = 'Microsoft Soft Audio1';
  WAVE_FORMAT_NAME_CREATIVE_ADPCM            = 'Creative ADPCM';
  WAVE_FORMAT_NAME_CREATIVE_FASTSPEECH8      = 'Creative FastSpeech8';
  WAVE_FORMAT_NAME_CREATIVE_FASTSPEECH10     = 'Creative FastSpeech10';
  WAVE_FORMAT_NAME_UHER_ADPCM                = 'UHER informatic GmbH ADPCM';
  WAVE_FORMAT_NAME_QUARTERDECK               = 'Quarterdeck';
  WAVE_FORMAT_NAME_ILINK_VC                  = 'I-link VC';
  WAVE_FORMAT_NAME_RAW_SPORT                 = 'Aureal Semiconductor ROW SPORT';
  WAVE_FORMAT_NAME_IPI_HSX                   = 'Interactive Products HSX';
  WAVE_FORMAT_NAME_IPI_RPELP                 = 'Interactive Products RPELP';
  WAVE_FORMAT_NAME_CS2                       = 'Consistent Software CS2';
  WAVE_FORMAT_NAME_SONY_SCX                  = 'Sony SCX';
  WAVE_FORMAT_NAME_FM_TOWNS_SND              = 'Fujitsu FM Towns Snd';
  WAVE_FORMAT_NAME_BTV_DIGITAL               = 'Brooktree BTV Digital';
  WAVE_FORMAT_NAME_QDESIGN_MUSIC             = 'QDesign Music';
  WAVE_FORMAT_NAME_VME_VMPCM                 = 'VME VMPCM';
  WAVE_FORMAT_NAME_TPC                       = 'AT&T Labs; Inc.';
  WAVE_FORMAT_NAME_OLIGSM                    = 'OLIGSM';
  WAVE_FORMAT_NAME_OLIADPCM                  = 'OLIADPCM';
  WAVE_FORMAT_NAME_OLICELP                   = 'OLICELP';
  WAVE_FORMAT_NAME_OLISBC                    = 'OLISBC';
  WAVE_FORMAT_NAME_OLIOPR                    = 'OLIOPR';
  WAVE_FORMAT_NAME_LH_CODEC                  = 'LH Codec';
  WAVE_FORMAT_NAME_NORRIS                    = 'Norris';
//  WAVE_FORMAT_NAME_ISIAUDIO                  = 'ISIAudio';
  WAVE_FORMAT_NAME_SOUNDSPACE_MUSICOMPRESS   = 'Soundspace Music Compression';
  WAVE_FORMAT_NAME_DVM                       = 'VM';
  // Windows Media
  WAVE_FORMAT_NAME_ASF_AUDIO                 = 'Windows Media Audio 7, 8, 9';
  WAVE_FORMAT_NAME_ASF_AUDIO9_PRO            = 'Windows Media Audio 9 Professional';
  WAVE_FORMAT_NAME_ASF_AUDIO9_LOSS           = 'Windows Media Audio 9 Lossless';
  WAVE_FORMAT_NAME_ASF_GSM_AMR               = 'Windows Media Audio Fixed bit rate, no SID';
  WAVE_FORMAT_NAME_ASF_GSM_AMR_SID           = 'Windows Media Audio Variable bit rate, including SID';

  // Video Codecs from the Microsoft AVI Registry
  FOURCC_3IV1                           = Byte('3') or (Byte('I') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // 3ivx
  FOURCC_3IV2                           = Byte('3') or (Byte('I') shl 8) or (Byte('V') shl 16) or (Byte('2') shl 24); // 3ivx
  FOURCC_8BPS                           = Byte('8') or (Byte('B') shl 8) or (Byte('P') shl 16) or (Byte('S') shl 24); // Planar RGB Codec
  FOURCC_AASC                           = Byte('A') or (Byte('A') shl 8) or (Byte('S') shl 16) or (Byte('C') shl 24); // Autodesk Animator codec
  FOURCC_ABYR                           = Byte('A') or (Byte('B') shl 8) or (Byte('Y') shl 16) or (Byte('R') shl 24); // Kensington codec
  FOURCC_ADV1                           = Byte('A') or (Byte('D') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // WaveCodec
  FOURCC_ADVJ                           = Byte('A') or (Byte('D') shl 8) or (Byte('V') shl 16) or (Byte('J') shl 24); // Avid M-JPEG
  FOURCC_AEMI                           = Byte('A') or (Byte('E') shl 8) or (Byte('M') shl 16) or (Byte('I') shl 24); // Array VideoONE MPEG1-I Capture
  FOURCC_AFLI                           = Byte('A') or (Byte('F') shl 8) or (Byte('L') shl 16) or (Byte('I') shl 24); // Autodesk Animator codec FLI
  FOURCC_AFLC                           = Byte('A') or (Byte('F') shl 8) or (Byte('L') shl 16) or (Byte('C') shl 24); // Autodesk Animator codec FLC
  FOURCC_AJPG                           = Byte('A') or (Byte('J') shl 8) or (Byte('P') shl 16) or (Byte('G') shl 24); // 22fps JPEG-based codec used for movie capture by some digital cameras
  FOURCC_AMPG                           = Byte('A') or (Byte('M') shl 8) or (Byte('P') shl 16) or (Byte('G') shl 24); // Array VideoONE MPEG
  FOURCC_ANIM                           = Byte('A') or (Byte('N') shl 8) or (Byte('I') shl 16) or (Byte('M') shl 24); // Intel RDX
  FOURCC_AP41                           = Byte('A') or (Byte('P') shl 8) or (Byte('4') shl 16) or (Byte('1') shl 24); // AngelPotion Definitive
  FOURCC_ASLC                           = Byte('A') or (Byte('S') shl 8) or (Byte('L') shl 16) or (Byte('C') shl 24); // Alparysoft Lossless Codec
  FOURCC_ASV1                           = Byte('A') or (Byte('S') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // Asus Video
  FOURCC_ASV2                           = Byte('A') or (Byte('S') shl 8) or (Byte('V') shl 16) or (Byte('2') shl 24); // Asus Video (2)
  FOURCC_ASVX                           = Byte('A') or (Byte('S') shl 8) or (Byte('V') shl 16) or (Byte('X') shl 24); // Asus Video 2.0
  FOURCC_AUR2                           = Byte('A') or (Byte('U') shl 8) or (Byte('R') shl 16) or (Byte('2') shl 24); // Aura 2 Codec - YUV 422
  FOURCC_AURA                           = Byte('A') or (Byte('U') shl 8) or (Byte('R') shl 16) or (Byte('A') shl 24); // Aura 1 Codec - YUV 411
//  FOURCC_avc1                           = Byte('a') or (Byte('v') shl 8) or (Byte('c') shl 16) or (Byte('1') shl 24); // H.264
  FOURCC_AVC1                           = Byte('S') or (Byte('V') shl 8) or (Byte('C') shl 16) or (Byte('1') shl 24); // H.264
  FOURCC_AVRN                           = Byte('A') or (Byte('V') shl 8) or (Byte('R') shl 16) or (Byte('n') shl 24); // Avid M-JPEG
  FOURCC_BA81                           = Byte('B') or (Byte('A') shl 8) or (Byte('8') shl 16) or (Byte('1') shl 24); // Raw 8bit RGB Bayer
  FOURCC_BINK                           = Byte('B') or (Byte('I') shl 8) or (Byte('N') shl 16) or (Byte('K') shl 24); // Bink Video
  FOURCC_BLZ0                           = Byte('B') or (Byte('L') shl 8) or (Byte('Z') shl 16) or (Byte('0') shl 24); // MPEG-4 codec used in WarCraft 3 movies
  FOURCC_BT20                           = Byte('B') or (Byte('T') shl 8) or (Byte('2') shl 16) or (Byte('0') shl 24); // Prosumer Video
  FOURCC_BTCV                           = Byte('B') or (Byte('T') shl 8) or (Byte('C') shl 16) or (Byte('V') shl 24); // Composite Video Codec
  FOURCC_BW10                           = Byte('B') or (Byte('W') shl 8) or (Byte('Q') shl 16) or (Byte('0') shl 24); // Broadway MPEG Capture/Compression
  FOURCC_BYR1                           = Byte('B') or (Byte('Y') shl 8) or (Byte('R') shl 16) or (Byte('1') shl 24); // Raw 8bit RGB Bayer
  FOURCC_BYR2                           = Byte('B') or (Byte('Y') shl 8) or (Byte('R') shl 16) or (Byte('2') shl 24); // Raw 16bit RGB Bayer
  FOURCC_CC12                           = Byte('C') or (Byte('C') shl 8) or (Byte('1') shl 16) or (Byte('2') shl 24); // YUV12 Codec
  FOURCC_CDVC                           = Byte('C') or (Byte('D') shl 8) or (Byte('V') shl 16) or (Byte('C') shl 24); // Canopus DV Codec
  FOURCC_CFCC                           = Byte('C') or (Byte('F') shl 8) or (Byte('C') shl 16) or (Byte('C') shl 24); // DPS Perception
  FOURCC_CGDI                           = Byte('C') or (Byte('G') shl 8) or (Byte('D') shl 16) or (Byte('I') shl 24); // Camcorder Video
  FOURCC_CHAM                           = Byte('C') or (Byte('H') shl 8) or (Byte('A') shl 16) or (Byte('M') shl 24); // Caviara Champagne
  FOURCC_CMYK                           = Byte('C') or (Byte('M') shl 8) or (Byte('Y') shl 16) or (Byte('K') shl 24); // Uncompressed CMYK
  FOURCC_CJPG                           = Byte('C') or (Byte('J') shl 8) or (Byte('P') shl 16) or (Byte('G') shl 24); // WebCam JPEG
  FOURCC_CPLA                           = Byte('C') or (Byte('P') shl 8) or (Byte('L') shl 16) or (Byte('A') shl 24); // YUV 4:2:0
  FOURCC_CRAM                           = Byte('C') or (Byte('R') shl 8) or (Byte('A') shl 16) or (Byte('M') shl 24); // Microsoft Video 1
  FOURCC_CSCD                           = Byte('C') or (Byte('S') shl 8) or (Byte('C') shl 16) or (Byte('D') shl 24); // CamStudio Codec
  FOURCC_CTRX                           = Byte('C') or (Byte('T') shl 8) or (Byte('R') shl 16) or (Byte('X') shl 24); // Citrix Scalable Video Codec
  FOURCC_CVID                           = Byte('C') or (Byte('V') shl 8) or (Byte('I') shl 16) or (Byte('D') shl 24); // Cinepak
  FOURCC_CWLT                           = Byte('C') or (Byte('W') shl 8) or (Byte('L') shl 16) or (Byte('T') shl 24); // Color WLT DIB
  FOURCC_CXY1                           = Byte('C') or (Byte('X') shl 8) or (Byte('Y') shl 16) or (Byte('1') shl 24); // Conexant YUV 4:1:1
  FOURCC_CXY2                           = Byte('C') or (Byte('X') shl 8) or (Byte('Y') shl 16) or (Byte('2') shl 24); // Conexant YUV 4:2:2
  FOURCC_CYUV                           = Byte('C') or (Byte('Y') shl 8) or (Byte('U') shl 16) or (Byte('V') shl 24); // Creative YUV
  FOURCC_CYUY                           = Byte('C') or (Byte('Y') shl 8) or (Byte('U') shl 16) or (Byte('Y') shl 24); // ATI Technologies YUY
  FOURCC_D261                           = Byte('D') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('1') shl 24); // H.261
  FOURCC_D263                           = Byte('D') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('3') shl 24); // H.263
  FOURCC_davc                           = Byte('d') or (Byte('a') shl 8) or (Byte('v') shl 16) or (Byte('c') shl 24); // MPEG-4/H.264
  FOURCC_DCL1                           = Byte('D') or (Byte('C') shl 8) or (Byte('L') shl 16) or (Byte('1') shl 24); // Data Connection Conferencing Codec
  FOURCC_DCL2                           = Byte('D') or (Byte('C') shl 8) or (Byte('L') shl 16) or (Byte('2') shl 24); // Data Connection Multimedia Conferencing Codec
  FOURCC_DCL3                           = Byte('D') or (Byte('C') shl 8) or (Byte('L') shl 16) or (Byte('3') shl 24); // Data Connection Enhanced Conferencing Codec
  FOURCC_DCL4                           = Byte('D') or (Byte('C') shl 8) or (Byte('L') shl 16) or (Byte('4') shl 24); // Data Connection Extended Conferencing Codec
  FOURCC_DCL5                           = Byte('D') or (Byte('C') shl 8) or (Byte('L') shl 16) or (Byte('5') shl 24); // Data Connection Media Conferencing Codec
  FOURCC_DIV3                           = Byte('D') or (Byte('I') shl 8) or (Byte('V') shl 16) or (Byte('3') shl 24); // DivX MPEG-4 Low motion codec
  FOURCC_DIV4                           = Byte('D') or (Byte('I') shl 8) or (Byte('V') shl 16) or (Byte('4') shl 24); // DivX MPEG-4 Fast motion codec
  FOURCC_DIV5                           = Byte('D') or (Byte('I') shl 8) or (Byte('V') shl 16) or (Byte('5') shl 24); // Apparently almost as old as DIV3 and DIV4. Changing DIV5 AVI's FOURCC to DIV3 or DIV4 seems to allow them to play just fine
  FOURCC_DIVX                           = Byte('D') or (Byte('I') shl 8) or (Byte('V') shl 16) or (Byte('X') shl 24); // DivX OpenDivX
  FOURCC_divx1                          = Byte('d') or (Byte('i') shl 8) or (Byte('v') shl 16) or (Byte('x') shl 24); // Apparently used interchangeably with "DIVX"
  FOURCC_DM4V                           = Byte('D') or (Byte('M') shl 8) or (Byte('4') shl 16) or (Byte('V') shl 24); // MPEG4 codec compatible with DivX4 and 5
  FOURCC_dmb1                           = Byte('d') or (Byte('m') shl 8) or (Byte('b') shl 16) or (Byte('1') shl 24); // Rainbow Runner hardware compression
  FOURCC_DMB2                           = Byte('D') or (Byte('M') shl 8) or (Byte('B') shl 16) or (Byte('2') shl 24); // MJPEG codec used by Paradigm
  FOURCC_DMK2                           = Byte('D') or (Byte('M') shl 8) or (Byte('K') shl 16) or (Byte('2') shl 24); // Movies generated by a ViewSonic V36 PDA appear to be AVI files using this video codec
  FOURCC_DSVD                           = Byte('D') or (Byte('S') shl 8) or (Byte('V') shl 16) or (Byte('D') shl 24); // DV Codec
  FOURCC_DUCK                           = Byte('D') or (Byte('U') shl 8) or (Byte('C') shl 16) or (Byte('K') shl 24); // TrueMotion S
  FOURCC_dv25                           = Byte('d') or (Byte('v') shl 8) or (Byte('2') shl 16) or (Byte('5') shl 24); // DVCPRO
  FOURCC_dv50                           = Byte('d') or (Byte('v') shl 8) or (Byte('5') shl 16) or (Byte('0') shl 24); // DVCPRO 50
  FOURCC_DVAN                           = Byte('D') or (Byte('V') shl 8) or (Byte('A') shl 16) or (Byte('N') shl 24); // ?
  FOURCC_DVCS                           = Byte('D') or (Byte('V') shl 8) or (Byte('C') shl 16) or (Byte('S') shl 24); // DV Video
  FOURCC_DVE2                           = Byte('D') or (Byte('V') shl 8) or (Byte('E') shl 16) or (Byte('2') shl 24); // DVE-2 Videoconferencing Codec
  FOURCC_dvh1                           = Byte('d') or (Byte('v') shl 8) or (Byte('h') shl 16) or (Byte('1') shl 24); // SMPTE 370M
  FOURCC_dvhd                           = Byte('d') or (Byte('v') shl 8) or (Byte('h') shl 16) or (Byte('d') shl 24); // 50Mbps Consumer DV
  FOURCC_dvsd1                          = Byte('d') or (Byte('v') shl 8) or (Byte('s') shl 16) or (Byte('d') shl 24); // MiroVideo DV300 SW only CoDec
  FOURCC_DVSD                           = Byte('D') or (Byte('V') shl 8) or (Byte('S') shl 16) or (Byte('D') shl 24); // 25Mbps Consumer DV
  FOURCC_dvsl                           = Byte('d') or (Byte('v') shl 8) or (Byte('s') shl 16) or (Byte('l') shl 24); // 12.5Mbps Consumer DV
  FOURCC_DVX1                           = Byte('D') or (Byte('V') shl 8) or (Byte('X') shl 16) or (Byte('1') shl 24); // DVX1000SP Video Decoder
  FOURCC_DVX2                           = Byte('D') or (Byte('V') shl 8) or (Byte('X') shl 16) or (Byte('2') shl 24); // DVX2000S Video Decoder
  FOURCC_DVX3                           = Byte('D') or (Byte('V') shl 8) or (Byte('X') shl 16) or (Byte('3') shl 24); // DVX3000S Video Decoder
  FOURCC_DX50                           = Byte('D') or (Byte('X') shl 8) or (Byte('5') shl 16) or (Byte('0') shl 24); // DivX MPEG-4 version 5
  FOURCC_DXGM                           = Byte('D') or (Byte('X') shl 8) or (Byte('G') shl 16) or (Byte('M') shl 24); // The movies in the game "Lord of the Rings: Return of the King" are encoded in this format
  FOURCC_DXTn                           = Byte('D') or (Byte('X') shl 8) or (Byte('T') shl 16) or (Byte('n') shl 24); // DirectX Compressed Texture
  FOURCC_DXTC                           = Byte('D') or (Byte('X') shl 8) or (Byte('T') shl 16) or (Byte('C') shl 24); // DirectX Texture Compression
  FOURCC_ELK0                           = Byte('E') or (Byte('L') shl 8) or (Byte('K') shl 16) or (Byte('0') shl 24); // Codec used by some Elsa graphics cards
  FOURCC_EKQ0                           = Byte('E') or (Byte('K') shl 8) or (Byte('Q') shl 16) or (Byte('0') shl 24); // Elsa Quick Codec
  FOURCC_EM2V                           = Byte('E') or (Byte('M') shl 8) or (Byte('2') shl 16) or (Byte('V') shl 24); // Etymonix MPEG-2 Video
  FOURCC_ES07                           = Byte('E') or (Byte('S') shl 8) or (Byte('0') shl 16) or (Byte('7') shl 24); // Eyestream 7 Codec
  FOURCC_ESCP                           = Byte('E') or (Byte('S') shl 8) or (Byte('C') shl 16) or (Byte('P') shl 24); // Escape Codec
  FOURCC_ETV1                           = Byte('E') or (Byte('T') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // eTreppid Video Codec
  FOURCC_ETV2                           = Byte('E') or (Byte('T') shl 8) or (Byte('V') shl 16) or (Byte('2') shl 24); // eTreppid Video Codec
  FOURCC_ETV3                           = Byte('E') or (Byte('T') shl 8) or (Byte('V') shl 16) or (Byte('3') shl 24); // eTreppid Video Codec
  FOURCC_FFV1                           = Byte('F') or (Byte('F') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // FFMPEG Codec
  FOURCC_FLJP                           = Byte('F') or (Byte('L') shl 8) or (Byte('J') shl 16) or (Byte('P') shl 24); // Field Encoded Motion JPEG
  FOURCC_FMP4                           = Byte('F') or (Byte('M') shl 8) or (Byte('P') shl 16) or (Byte('4') shl 24); // FFMpeg
  FOURCC_FMVC                           = Byte('F') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('C') shl 24); // FM Screen Capture Codec
  FOURCC_FPS1                           = Byte('F') or (Byte('P') shl 8) or (Byte('S') shl 16) or (Byte('1') shl 24); // Fraps Codec
  FOURCC_FRWA                           = Byte('F') or (Byte('R') shl 8) or (Byte('W') shl 16) or (Byte('A') shl 24); // Forward Motion JPEG with alpha channel
  FOURCC_FRWD                           = Byte('F') or (Byte('R') shl 8) or (Byte('W') shl 16) or (Byte('D') shl 24); // Forward Motion JPEG
  FOURCC_FVF1                           = Byte('F') or (Byte('V') shl 8) or (Byte('F') shl 16) or (Byte('1') shl 24); // Fractal Video Frame
  FOURCC_GEOX                           = Byte('G') or (Byte('E') shl 8) or (Byte('O') shl 16) or (Byte('X') shl 24); // GEOMPEG4
  FOURCC_GJPG                           = Byte('G') or (Byte('J') shl 8) or (Byte('P') shl 16) or (Byte('G') shl 24); // GT891x Codec
  FOURCC_GLZW                           = Byte('G') or (Byte('L') shl 8) or (Byte('Z') shl 16) or (Byte('W') shl 24); // Motion LZW
  FOURCC_GPEG                           = Byte('G') or (Byte('P') shl 8) or (Byte('E') shl 16) or (Byte('G') shl 24); // Motion JPEG
  FOURCC_GWLT                           = Byte('G') or (Byte('W') shl 8) or (Byte('L') shl 16) or (Byte('T') shl 24); // Greyscale WLT DIB
  FOURCC_H260                           = Byte('H') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('0') shl 24); // ITU H.260
  FOURCC_H261                           = Byte('H') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('1') shl 24); // ITU H.261
  FOURCC_H262                           = Byte('H') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('2') shl 24); // ITU H.262
  FOURCC_H263                           = Byte('H') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('3') shl 24); // ITU H.263
  FOURCC_H264                           = Byte('H') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('4') shl 24); // ITU H.264
  FOURCC_H265                           = Byte('H') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('5') shl 24); // ITU H.265
  FOURCC_H266                           = Byte('H') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('6') shl 24); // ITU H.266
  FOURCC_H267                           = Byte('H') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('7') shl 24); // ITU H.267
  FOURCC_H268                           = Byte('H') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('8') shl 24); // ITU H.268
  FOURCC_H269                           = Byte('H') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('9') shl 24); // ITU H.269
  FOURCC_HDYC                           = Byte('H') or (Byte('D') shl 8) or (Byte('Y') shl 16) or (Byte('C') shl 24); // Raw YUV 4:2:2
  FOURCC_HDV1                           = Byte('H') or (Byte('D') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // JVC records at 19 megabits per second in MPEG-2 with a resolution of 1280x720(progressive)
  FOURCC_HDV2                           = Byte('H') or (Byte('D') shl 8) or (Byte('V') shl 16) or (Byte('2') shl 24); // Sony and Canon records in MPEG-2 at 25 megabits per second with a resolution of 1920x1080(interlaced)
  FOURCC_HFYU                           = Byte('H') or (Byte('F') shl 8) or (Byte('Y') shl 16) or (Byte('U') shl 24); // Huffman Lossless Codec
  FOURCC_HMCR                           = Byte('H') or (Byte('M') shl 8) or (Byte('C') shl 16) or (Byte('R') shl 24); // Rendition Motion Compensation Format
  FOURCC_HMRR                           = Byte('H') or (Byte('M') shl 8) or (Byte('R') shl 16) or (Byte('R') shl 24); // Rendition Motion Compensation Format
  FOURCC_i263                           = Byte('i') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('3') shl 24); // ITU H.263
  FOURCC_IAN                            = Byte('I') or (Byte('A') shl 8) or (Byte('N') shl 16) or (Byte(' ') shl 24); // Indeo 4 Codec
  FOURCC_ICLB                           = Byte('I') or (Byte('C') shl 8) or (Byte('L') shl 16) or (Byte('B') shl 24); // CellB Videoconferencing Codec
  FOURCC_IGOR                           = Byte('I') or (Byte('G') shl 8) or (Byte('O') shl 16) or (Byte('R') shl 24); // Power DVD
  FOURCC_IJPG                           = Byte('I') or (Byte('J') shl 8) or (Byte('P') shl 16) or (Byte('G') shl 24); // Intergraph JPEG
  FOURCC_ILVC                           = Byte('I') or (Byte('L') shl 8) or (Byte('V') shl 16) or (Byte('C') shl 24); // Layered Video
  FOURCC_ILVR                           = Byte('I') or (Byte('L') shl 8) or (Byte('V') shl 16) or (Byte('R') shl 24); // ITU H.263+ Codec
  FOURCC_IPDV                           = Byte('I') or (Byte('P') shl 8) or (Byte('D') shl 16) or (Byte('V') shl 24); // Giga AVI DV Codec
  FOURCC_IR21                           = Byte('I') or (Byte('R') shl 8) or (Byte('2') shl 16) or (Byte('1') shl 24); // Indeo 2.1
  FOURCC_IRAW                           = Byte('I') or (Byte('R') shl 8) or (Byte('A') shl 16) or (Byte('W') shl 24); // Intel Uncompressed UYUV
  FOURCC_ISME                           = Byte('I') or (Byte('S') shl 8) or (Byte('M') shl 16) or (Byte('E') shl 24); // May be installed by Roxio DVD Creator 6
  FOURCC_IV30                           = Byte('I') or (Byte('V') shl 8) or (Byte('3') shl 16) or (Byte('0') shl 24); // Indeo 3.0
  FOURCC_IV31                           = Byte('I') or (Byte('V') shl 8) or (Byte('3') shl 16) or (Byte('1') shl 24); // Indeo 3.1
  FOURCC_IV32                           = Byte('I') or (Byte('V') shl 8) or (Byte('3') shl 16) or (Byte('2') shl 24); // Indeo 3.2
  FOURCC_IV33                           = Byte('I') or (Byte('V') shl 8) or (Byte('3') shl 16) or (Byte('3') shl 24); // Indeo 3.3
  FOURCC_IV34                           = Byte('I') or (Byte('V') shl 8) or (Byte('3') shl 16) or (Byte('4') shl 24); // Indeo 3.4
  FOURCC_IV35                           = Byte('I') or (Byte('V') shl 8) or (Byte('3') shl 16) or (Byte('5') shl 24); // Indeo 3.5
  FOURCC_IV36                           = Byte('I') or (Byte('V') shl 8) or (Byte('3') shl 16) or (Byte('6') shl 24); // Indeo 3.6
  FOURCC_IV37                           = Byte('I') or (Byte('V') shl 8) or (Byte('3') shl 16) or (Byte('7') shl 24); // Indeo 3.7
  FOURCC_IV38                           = Byte('I') or (Byte('V') shl 8) or (Byte('3') shl 16) or (Byte('8') shl 24); // Indeo 3.8
  FOURCC_IV39                           = Byte('I') or (Byte('V') shl 8) or (Byte('3') shl 16) or (Byte('9') shl 24); // Indeo 3.9
  FOURCC_IV40                           = Byte('I') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('0') shl 24); // Indeo Interactive 4.0
  FOURCC_IV41                           = Byte('I') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('1') shl 24); // Indeo Interactive 4.1
  FOURCC_IV42                           = Byte('I') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('2') shl 24); // Indeo Interactive 4.2
  FOURCC_IV43                           = Byte('I') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('3') shl 24); // Indeo Interactive 4.3
  FOURCC_IV44                           = Byte('I') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('4') shl 24); // Indeo Interactive 4.4
  FOURCC_IV45                           = Byte('I') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('5') shl 24); // Indeo Interactive 4.5
  FOURCC_IV46                           = Byte('I') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('6') shl 24); // Indeo Interactive 4.6
  FOURCC_IV47                           = Byte('I') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('7') shl 24); // Indeo Interactive 4.7
  FOURCC_IV48                           = Byte('I') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('8') shl 24); // Indeo Interactive 4.8
  FOURCC_IV49                           = Byte('I') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('9') shl 24); // Indeo Interactive 4.9
  FOURCC_IV50                           = Byte('I') or (Byte('V') shl 8) or (Byte('5') shl 16) or (Byte('0') shl 24); // Indeo Interactive 5.0
  FOURCC_JBYR                           = Byte('J') or (Byte('B') shl 8) or (Byte('Y') shl 16) or (Byte('R') shl 24); // Kensington
  FOURCC_jpeg                           = Byte('j') or (Byte('p') shl 8) or (Byte('e') shl 16) or (Byte('g') shl 24); // JPEG Still Image
  FOURCC_JPGL                           = Byte('J') or (Byte('P') shl 8) or (Byte('G') shl 16) or (Byte('L') shl 24); // PICVideo™ Lossless JPEG Codec
  FOURCC_KMVC                           = Byte('K') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('C') shl 24); // Karl Morton's Video Codec (presumably)
  FOURCC_L261                           = Byte('L') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('1') shl 24); // LEAD H.261
  FOURCC_L263                           = Byte('L') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('3') shl 24); // LEAD H.263
  FOURCC_LBYR                           = Byte('L') or (Byte('B') shl 8) or (Byte('Y') shl 16) or (Byte('R') shl 24); // Creative WebCam codec
  FOURCC_LCMW                           = Byte('L') or (Byte('C') shl 8) or (Byte('M') shl 16) or (Byte('W') shl 24); // LEAD MCMW Video Codec
  FOURCC_LCW2                           = Byte('L') or (Byte('C') shl 8) or (Byte('W') shl 16) or (Byte('2') shl 24); // LEAD MJPEG2000
  FOURCC_LEAD                           = Byte('L') or (Byte('E') shl 8) or (Byte('A') shl 16) or (Byte('D') shl 24); // LEAD Video Codec
  FOURCC_LGRY                           = Byte('L') or (Byte('G') shl 8) or (Byte('R') shl 16) or (Byte('Y') shl 24); // Grayscale Image
  FOURCC_LJ11                           = Byte('L') or (Byte('J') shl 8) or (Byte('1') shl 16) or (Byte('1') shl 24); // LEAD JPEG 4:1:1
  FOURCC_LJ22                           = Byte('L') or (Byte('J') shl 8) or (Byte('2') shl 16) or (Byte('2') shl 24); // LEAD JPEG 4:2:2
  FOURCC_LJ2K                           = Byte('L') or (Byte('J') shl 8) or (Byte('2') shl 16) or (Byte('K') shl 24); // LEAD MJPEG 2000
  FOURCC_LJ44                           = Byte('L') or (Byte('J') shl 8) or (Byte('4') shl 16) or (Byte('4') shl 24); // LEAD JPEG 4:4:4
  FOURCC_Ljpg                           = Byte('L') or (Byte('j') shl 8) or (Byte('p') shl 16) or (Byte('g') shl 24); // LEAD MJPEG CoDec
  FOURCC_LMP2                           = Byte('L') or (Byte('M') shl 8) or (Byte('P') shl 16) or (Byte('2') shl 24); // LEAD MPEG-2 Video Codec
  FOURCC_LMP4                           = Byte('L') or (Byte('M') shl 8) or (Byte('P') shl 16) or (Byte('4') shl 24); // LEAD MPEG-4 Video Codec
  FOURCC_LSVC                           = Byte('L') or (Byte('S') shl 8) or (Byte('V') shl 16) or (Byte('C') shl 24); // Lightning Strike Video Codec Old Version
  FOURCC_LSVM                           = Byte('L') or (Byte('S') shl 8) or (Byte('V') shl 16) or (Byte('M') shl 24); // Lightning Strike Video Codec Old Version
  FOURCC_LSVX                           = Byte('L') or (Byte('S') shl 8) or (Byte('V') shl 16) or (Byte('X') shl 24); // Lightning Strike Video Codec
  FOURCC_LZO1                           = Byte('L') or (Byte('Z') shl 8) or (Byte('O') shl 16) or (Byte('1') shl 24); // Lempel-Ziv-Oberhumer Codec
  FOURCC_M261                           = Byte('M') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('1') shl 24); // H.261
  FOURCC_M263                           = Byte('M') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('3') shl 24); // H.263
  FOURCC_M4CC                           = Byte('M') or (Byte('4') shl 8) or (Byte('C') shl 16) or (Byte('C') shl 24); // MPEG-4
  FOURCC_m4cc1                          = Byte('m') or (Byte('4') shl 8) or (Byte('c') shl 16) or (Byte('c') shl 24); // MPEG-4
  FOURCC_M4S2                           = Byte('M') or (Byte('4') shl 8) or (Byte('S') shl 16) or (Byte('2') shl 24); // MPEG-4(automatic WMP download) compliant to MPEG-4 version 2 simple profile
  FOURCC_MC12                           = Byte('M') or (Byte('C') shl 8) or (Byte('1') shl 16) or (Byte('2') shl 24); // Motion Compensation Format
  FOURCC_MCAM                           = Byte('M') or (Byte('C') shl 8) or (Byte('A') shl 16) or (Byte('M') shl 24); // Motion Compensation Format
  FOURCC_MJ2C                           = Byte('M') or (Byte('J') shl 8) or (Byte('2') shl 16) or (Byte('C') shl 24); // Motion JPEG 2000
  FOURCC_mJPG1                          = Byte('m') or (Byte('J') shl 8) or (Byte('P') shl 16) or (Byte('G') shl 24); // Motion JPEG including Huffman Tables
  FOURCC_MJPG                           = Byte('M') or (Byte('J') shl 8) or (Byte('P') shl 16) or (Byte('G') shl 24); // Motion JPEG
  FOURCC_MMES                           = Byte('M') or (Byte('M') shl 8) or (Byte('E') shl 16) or (Byte('S') shl 24); // MPEG-2 ES
  FOURCC_MP2A                           = Byte('M') or (Byte('P') shl 8) or (Byte('2') shl 16) or (Byte('A') shl 24); // Eval download MPEG-2 Audio
  FOURCC_MP2T                           = Byte('M') or (Byte('P') shl 8) or (Byte('2') shl 16) or (Byte('T') shl 24); // Eval download MPEG-2 Transport Stream
  FOURCC_MP2V                           = Byte('M') or (Byte('P') shl 8) or (Byte('2') shl 16) or (Byte('V') shl 24); // Eval download MPEG-2 Video
  FOURCC_MP42                           = Byte('M') or (Byte('P') shl 8) or (Byte('4') shl 16) or (Byte('2') shl 24); // MPEG-4(automatic WMP download) Windows Media Codecs 8.0 for IT Professionals
  FOURCC_MP43                           = Byte('M') or (Byte('P') shl 8) or (Byte('4') shl 16) or (Byte('3') shl 24); // MPEG-4(automatic WMP download)
  FOURCC_MP4A                           = Byte('M') or (Byte('P') shl 8) or (Byte('4') shl 16) or (Byte('A') shl 24); // Eval download MPEG-4 Audio
  FOURCC_MP4S                           = Byte('M') or (Byte('P') shl 8) or (Byte('4') shl 16) or (Byte('S') shl 24); // MPEG-4(automatic WMP download) first ISO standard codec
  FOURCC_MP4T                           = Byte('M') or (Byte('P') shl 8) or (Byte('4') shl 16) or (Byte('T') shl 24); // Eval download MPEG-4 Transport Stream
  FOURCC_mp4v1                          = Byte('m') or (Byte('p') shl 8) or (Byte('4') shl 16) or (Byte('v') shl 24); // MPEG-4 Video
  FOURCC_MP4V                           = Byte('M') or (Byte('P') shl 8) or (Byte('4') shl 16) or (Byte('V') shl 24); // Eval download MPEG-4 Video
  FOURCC_MPEG                           = Byte('M') or (Byte('P') shl 8) or (Byte('E') shl 16) or (Byte('G') shl 24); // MPEG Video
  FOURCC_MPG4                           = Byte('M') or (Byte('P') shl 8) or (Byte('G') shl 16) or (Byte('4') shl 24); // MPEG-4 Video High Speed Compressor
  FOURCC_MPGI                           = Byte('M') or (Byte('P') shl 8) or (Byte('G') shl 16) or (Byte('I') shl 24); // Editable MPEG codec
  FOURCC_MRCA                           = Byte('M') or (Byte('R') shl 8) or (Byte('C') shl 16) or (Byte('A') shl 24); // MrCodec
  FOURCC_MRLE                           = Byte('M') or (Byte('R') shl 8) or (Byte('L') shl 16) or (Byte('E') shl 24); // Microsoft RLE
  FOURCC_MSVC                           = Byte('M') or (Byte('S') shl 8) or (Byte('V') shl 16) or (Byte('C') shl 24); // Microsoft Video 1
  FOURCC_MSZH                           = Byte('M') or (Byte('S') shl 8) or (Byte('Z') shl 16) or (Byte('H') shl 24); // AVImszh
  FOURCC_MTX1                           = Byte('M') or (Byte('T') shl 8) or (Byte('X') shl 16) or (Byte('1') shl 24); // Matrox 1
  FOURCC_MTX2                           = Byte('M') or (Byte('T') shl 8) or (Byte('X') shl 16) or (Byte('2') shl 24); // Matrox 2
  FOURCC_MTX3                           = Byte('M') or (Byte('T') shl 8) or (Byte('X') shl 16) or (Byte('3') shl 24); // Matrox 3
  FOURCC_MTX4                           = Byte('M') or (Byte('T') shl 8) or (Byte('X') shl 16) or (Byte('4') shl 24); // Matrox 4
  FOURCC_MTX5                           = Byte('M') or (Byte('T') shl 8) or (Byte('X') shl 16) or (Byte('5') shl 24); // Matrox 5
  FOURCC_MTX6                           = Byte('M') or (Byte('T') shl 8) or (Byte('X') shl 16) or (Byte('6') shl 24); // Matrox 6
  FOURCC_MTX7                           = Byte('M') or (Byte('T') shl 8) or (Byte('X') shl 16) or (Byte('7') shl 24); // Matrox 7
  FOURCC_MTX8                           = Byte('M') or (Byte('T') shl 8) or (Byte('X') shl 16) or (Byte('8') shl 24); // Matrox 8
  FOURCC_MTX9                           = Byte('M') or (Byte('T') shl 8) or (Byte('X') shl 16) or (Byte('9') shl 24); // Matrox 9
  FOURCC_MVI1                           = Byte('M') or (Byte('V') shl 8) or (Byte('I') shl 16) or (Byte('1') shl 24); // Motion Pixels MVI1 Codec
  FOURCC_MVI2                           = Byte('M') or (Byte('V') shl 8) or (Byte('I') shl 16) or (Byte('2') shl 24); // Motion Pixels MVI2 Codec
  FOURCC_MWV1                           = Byte('M') or (Byte('W') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // Aware Motion Wavelets
  FOURCC_nAVI                           = Byte('n') or (Byte('A') shl 8) or (Byte('V') shl 16) or (Byte('I') shl 24); // SMR Codec (hack of Microsoft Mpeg-4)
  FOURCC_NDSC                           = Byte('N') or (Byte('D') shl 8) or (Byte('S') shl 16) or (Byte('C') shl 24); // Nero Digital Cinema
  FOURCC_ndsm                           = Byte('n') or (Byte('d') shl 8) or (Byte('s') shl 16) or (Byte('m') shl 24); // Nero MPEG-4
  FOURCC_NDSP                           = Byte('N') or (Byte('D') shl 8) or (Byte('S') shl 16) or (Byte('P') shl 24); // Nero Digital Portable
  FOURCC_ndsp1                          = Byte('n') or (Byte('d') shl 8) or (Byte('s') shl 16) or (Byte('p') shl 24); // Nero Digital Portable
  FOURCC_NDSS                           = Byte('N') or (Byte('D') shl 8) or (Byte('S') shl 16) or (Byte('S') shl 24); // Nero Digital Standard
  FOURCC_ndss1                          = Byte('N') or (Byte('d') shl 8) or (Byte('s') shl 16) or (Byte('s') shl 24); // Nero Digital Standard
  FOURCC_NDXC                           = Byte('N') or (Byte('D') shl 8) or (Byte('X') shl 16) or (Byte('C') shl 24); // Nero Digital AVC Cinema
  FOURCC_NDXH                           = Byte('N') or (Byte('D') shl 8) or (Byte('X') shl 16) or (Byte('H') shl 24); // Nero Digital AVC HDTV
  FOURCC_NDXP                           = Byte('N') or (Byte('D') shl 8) or (Byte('X') shl 16) or (Byte('P') shl 24); // Nero Digital AVC Portable
  FOURCC_NDXS                           = Byte('N') or (Byte('D') shl 8) or (Byte('X') shl 16) or (Byte('S') shl 24); // Nero Digital AVC Standard
  FOURCC_NTN1                           = Byte('N') or (Byte('T') shl 8) or (Byte('N') shl 16) or (Byte('1') shl 24); // Video Compression 1
  FOURCC_NTN2                           = Byte('N') or (Byte('T') shl 8) or (Byte('N') shl 16) or (Byte('2') shl 24); // Video Compression 2
  FOURCC_NVDS                           = Byte('N') or (Byte('V') shl 8) or (Byte('D') shl 16) or (Byte('S') shl 24); // NVidia Texture Format
  FOURCC_NVHS                           = Byte('N') or (Byte('V') shl 8) or (Byte('H') shl 16) or (Byte('S') shl 24); // NVidia Texture Format
  FOURCC_NHVU                           = Byte('N') or (Byte('H') shl 8) or (Byte('V') shl 16) or (Byte('U') shl 24); // NVidia Texture Format
  FOURCC_NVS0                           = Byte('N') or (Byte('V') shl 8) or (Byte('S') shl 16) or (Byte('0') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 0
  FOURCC_NVS1                           = Byte('N') or (Byte('V') shl 8) or (Byte('S') shl 16) or (Byte('1') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 1
  FOURCC_NVS2                           = Byte('N') or (Byte('V') shl 8) or (Byte('S') shl 16) or (Byte('2') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 2
  FOURCC_NVS3                           = Byte('N') or (Byte('V') shl 8) or (Byte('S') shl 16) or (Byte('3') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 3
  FOURCC_NVS4                           = Byte('N') or (Byte('V') shl 8) or (Byte('S') shl 16) or (Byte('4') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 4
  FOURCC_NVS5                           = Byte('N') or (Byte('V') shl 8) or (Byte('S') shl 16) or (Byte('5') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 5
  FOURCC_NVT0                           = Byte('N') or (Byte('V') shl 8) or (Byte('T') shl 16) or (Byte('0') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 0
  FOURCC_NVT1                           = Byte('N') or (Byte('V') shl 8) or (Byte('T') shl 16) or (Byte('1') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 1
  FOURCC_NVT2                           = Byte('N') or (Byte('V') shl 8) or (Byte('T') shl 16) or (Byte('2') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 2
  FOURCC_NVT3                           = Byte('N') or (Byte('V') shl 8) or (Byte('T') shl 16) or (Byte('3') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 3
  FOURCC_NVT4                           = Byte('N') or (Byte('V') shl 8) or (Byte('T') shl 16) or (Byte('4') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 4
  FOURCC_NVT5                           = Byte('N') or (Byte('V') shl 8) or (Byte('T') shl 16) or (Byte('5') shl 24); // GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 5
  FOURCC_PDVC                           = Byte('P') or (Byte('D') shl 8) or (Byte('V') shl 16) or (Byte('C') shl 24); // DVC codec
  FOURCC_PGVV                           = Byte('P') or (Byte('G') shl 8) or (Byte('V') shl 16) or (Byte('V') shl 24); // Radius Video Vision
  FOURCC_PHMO                           = Byte('P') or (Byte('H') shl 8) or (Byte('M') shl 16) or (Byte('O') shl 24); // Photomotion
  FOURCC_PIM1                           = Byte('P') or (Byte('I') shl 8) or (Byte('M') shl 16) or (Byte('1') shl 24); // Pinnacle MPEG-1 based codec
  FOURCC_PIM2                           = Byte('P') or (Byte('I') shl 8) or (Byte('M') shl 16) or (Byte('2') shl 24); // Pinnacle DC1000 firewire video editing card supports this format
  FOURCC_pimj                           = Byte('p') or (Byte('i') shl 8) or (Byte('m') shl 16) or (Byte('j') shl 24); // Pegasus Lossless JPEG
  FOURCC_PIXL                           = Byte('P') or (Byte('I') shl 8) or (Byte('X') shl 16) or (Byte('L') shl 24); // Video XL
  FOURCC_PJPG                           = Byte('P') or (Byte('J') shl 8) or (Byte('P') shl 16) or (Byte('G') shl 24); // PA MJPEG
  FOURCC_PVEZ                           = Byte('P') or (Byte('V') shl 8) or (Byte('E') shl 16) or (Byte('Z') shl 24); // PowerEZ
  FOURCC_PVMM                           = Byte('P') or (Byte('V') shl 8) or (Byte('M') shl 16) or (Byte('M') shl 24); // PacketVideo Corporation MPEG-4
  FOURCC_PVW2                           = Byte('P') or (Byte('V') shl 8) or (Byte('W') shl 16) or (Byte('2') shl 24); // Pegasus Wavelet 2000 Compression
  FOURCC_QPEG                           = Byte('Q') or (Byte('P') shl 8) or (Byte('E') shl 16) or (Byte('Q') shl 24); // QPEG
  FOURCC_qpeq1                          = Byte('q') or (Byte('p') shl 8) or (Byte('e') shl 16) or (Byte('q') shl 24); // QPEG 1.1
  FOURCC_raw                            = Byte('r') or (Byte('a') shl 8) or (Byte('w') shl 16) or (Byte(' ') shl 24); // Raw RGB
  FOURCC_RGBT                           = Byte('R') or (Byte('G') shl 8) or (Byte('B') shl 16) or (Byte('T') shl 24); // Raw RGB 32Bit
  FOURCC_rle1                           = Byte('r') or (Byte('l') shl 8) or (Byte('e') shl 16) or (Byte(' ') shl 24); // Apple Animation
  FOURCC_RLE                            = Byte('R') or (Byte('L') shl 8) or (Byte('E') shl 16) or (Byte(' ') shl 24); // Run Length Encoder
  FOURCC_RLE4                           = Byte('R') or (Byte('L') shl 8) or (Byte('E') shl 16) or (Byte('4') shl 24); // 4bpp Run Length Encoder
  FOURCC_RLE8                           = Byte('R') or (Byte('L') shl 8) or (Byte('E') shl 16) or (Byte('8') shl 24); // 8bpp Run Length Encoder
  FOURCC_RMP4                           = Byte('R') or (Byte('M') shl 8) or (Byte('P') shl 16) or (Byte('4') shl 24); // MPEG-4 AS Profile Codec
  FOURCC_RPZA                           = Byte('R') or (Byte('P') shl 8) or (Byte('Z') shl 16) or (Byte('A') shl 24); // Apple Video
  FOURCC_RT21                           = Byte('R') or (Byte('T') shl 8) or (Byte('2') shl 16) or (Byte('1') shl 24); // Real Time Video 2.1
  FOURCC_rv20                           = Byte('r') or (Byte('v') shl 8) or (Byte('2') shl 16) or (Byte('0') shl 24); // RealVideo G2
  FOURCC_rv30                           = Byte('r') or (Byte('v') shl 8) or (Byte('3') shl 16) or (Byte('0') shl 24); // RealVideo 8
  FOURCC_RV40                           = Byte('R') or (Byte('V') shl 8) or (Byte('4') shl 16) or (Byte('0') shl 24); // RealVideo 10
  FOURCC_RVX                            = Byte('R') or (Byte('V') shl 8) or (Byte('x') shl 16) or (Byte(' ') shl 24); // RDX
  FOURCC_s422                           = Byte('s') or (Byte('4') shl 8) or (Byte('2') shl 16) or (Byte('2') shl 24); // VideoCap C210 YUV Codec
  FOURCC_SAN3                           = Byte('S') or (Byte('A') shl 8) or (Byte('N') shl 16) or (Byte('3') shl 24); // DivX 3
  FOURCC_SDCC                           = Byte('S') or (Byte('D') shl 8) or (Byte('C') shl 16) or (Byte('C') shl 24); // Digital Camera Codec
  FOURCC_SEDG                           = Byte('S') or (Byte('E') shl 8) or (Byte('D') shl 16) or (Byte('G') shl 24); // Samsung MPEG-4
  FOURCC_SFMC                           = Byte('S') or (Byte('F') shl 8) or (Byte('M') shl 16) or (Byte('C') shl 24); // Surface Fitting Method
  FOURCC_SMC                            = Byte('S') or (Byte('M') shl 8) or (Byte('C') shl 16) or (Byte(' ') shl 24); // Apple Graphics
  FOURCC_SMP4                           = Byte('S') or (Byte('M') shl 8) or (Byte('P') shl 16) or (Byte('4') shl 24); // Samsung VP-ms15 Digicam
  FOURCC_SMSC                           = Byte('S') or (Byte('M') shl 8) or (Byte('S') shl 16) or (Byte('C') shl 24); // Proprietary codec
  FOURCC_SMSD                           = Byte('S') or (Byte('M') shl 8) or (Byte('S') shl 16) or (Byte('D') shl 24); // Proprietary codec
  FOURCC_smsv                           = Byte('s') or (Byte('m') shl 8) or (Byte('s') shl 16) or (Byte('v') shl 24); // Wavelet Video
  FOURCC_SP40                           = Byte('S') or (Byte('P') shl 8) or (Byte('4') shl 16) or (Byte('0') shl 24); // uncompressed YUV format
  FOURCC_SP44                           = Byte('S') or (Byte('P') shl 8) or (Byte('4') shl 16) or (Byte('4') shl 24); // Presumably a precursor to SP54
  FOURCC_SPIG                           = Byte('S') or (Byte('P') shl 8) or (Byte('I') shl 16) or (Byte('G') shl 24); // Spigot
  FOURCC_SQZ2                           = Byte('S') or (Byte('Q') shl 8) or (Byte('Z') shl 16) or (Byte('2') shl 24); // VXTreme Video Codec V2
  FOURCC_SV10                           = Byte('S') or (Byte('V') shl 8) or (Byte('1') shl 16) or (Byte('0') shl 24); // Video R1
  FOURCC_STVA                           = Byte('S') or (Byte('T') shl 8) or (Byte('V') shl 16) or (Byte('A') shl 24); // ST CMOS Imager Data (Bayer)
  FOURCC_STVB                           = Byte('S') or (Byte('T') shl 8) or (Byte('V') shl 16) or (Byte('B') shl 24); // ST CMOS Imager Data (Nudged Bayer)
  FOURCC_STVC                           = Byte('S') or (Byte('T') shl 8) or (Byte('V') shl 16) or (Byte('C') shl 24); // ST CMOS Imager Data (Bunched)
  FOURCC_STVX                           = Byte('S') or (Byte('T') shl 8) or (Byte('V') shl 16) or (Byte('X') shl 24); // ST CMOS Imager Data (Extended CODEC Data Format)
  FOURCC_STVY                           = Byte('S') or (Byte('T') shl 8) or (Byte('V') shl 16) or (Byte('Y') shl 24); // ST CMOS Imager Data (Extended CODEC Data Format with Correction Data)
  FOURCC_SVQ1                           = Byte('S') or (Byte('V') shl 8) or (Byte('Q') shl 16) or (Byte('1') shl 24); // Sorenson Video 1
  FOURCC_SVQ3                           = Byte('S') or (Byte('V') shl 8) or (Byte('Q') shl 16) or (Byte('3') shl 24); // Sorenson Video 3
  FOURCC_TLMS                           = Byte('T') or (Byte('L') shl 8) or (Byte('M') shl 16) or (Byte('S') shl 24); // Motion Intraframe Codec
  FOURCC_TLST                           = Byte('T') or (Byte('L') shl 8) or (Byte('S') shl 16) or (Byte('T') shl 24); // Motion Intraframe Codec
  FOURCC_TM20                           = Byte('T') or (Byte('M') shl 8) or (Byte('2') shl 16) or (Byte('0') shl 24); // TrueMotion 2.0
  FOURCC_TM2X                           = Byte('T') or (Byte('M') shl 8) or (Byte('2') shl 16) or (Byte('X') shl 24); // TrueMotion 2X
  FOURCC_TMIC                           = Byte('T') or (Byte('M') shl 8) or (Byte('I') shl 16) or (Byte('C') shl 24); // Motion Intraframe Codec
  FOURCC_TMOT                           = Byte('T') or (Byte('M') shl 8) or (Byte('O') shl 16) or (Byte('T') shl 24); // TrueMotion S
  FOURCC_TR20                           = Byte('T') or (Byte('R') shl 8) or (Byte('2') shl 16) or (Byte('0') shl 24); // TrueMotion RT 2.0
  FOURCC_TSCC                           = Byte('T') or (Byte('S') shl 8) or (Byte('C') shl 16) or (Byte('C') shl 24); // TechSmith Screen Capture Codec
  FOURCC_TV10                           = Byte('T') or (Byte('V') shl 8) or (Byte('1') shl 16) or (Byte('0') shl 24); // Tecomac Low-Bit Rate Codec
  FOURCC_TVJP                           = Byte('T') or (Byte('V') shl 8) or (Byte('J') shl 16) or (Byte('P') shl 24); // Pinnacle Targa 2000 board
  FOURCC_TVMJ                           = Byte('T') or (Byte('V') shl 8) or (Byte('M') shl 16) or (Byte('J') shl 24); // Pinnacle Targa 2000 board
  FOURCC_TY2C                           = Byte('T') or (Byte('Y') shl 8) or (Byte('2') shl 16) or (Byte('C') shl 24); // Trident Decompression Driver
  FOURCC_TY2N                           = Byte('T') or (Byte('Y') shl 8) or (Byte('2') shl 16) or (Byte('N') shl 24); // Trident Microsystems
  FOURCC_TY0N                           = Byte('T') or (Byte('Y') shl 8) or (Byte('0') shl 16) or (Byte('N') shl 24); // Trident Microsystems
  FOURCC_UCOD                           = Byte('U') or (Byte('C') shl 8) or (Byte('O') shl 16) or (Byte('D') shl 24); // ClearVideo
  FOURCC_ULTI                           = Byte('U') or (Byte('L') shl 8) or (Byte('T') shl 16) or (Byte('I') shl 24); // Ultimotion
  FOURCC_v210                           = Byte('v') or (Byte('2') shl 8) or (Byte('1') shl 16) or (Byte('0') shl 24); // 10-bit 4:2:2 Component YCbCr
  FOURCC_V261                           = Byte('V') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('1') shl 24); // Lucent VX2000S
  FOURCC_V655                           = Byte('V') or (Byte('6') shl 8) or (Byte('5') shl 16) or (Byte('5') shl 24); // YUV 4:2:2
  FOURCC_VCR1                           = Byte('V') or (Byte('C') shl 8) or (Byte('R') shl 16) or (Byte('1') shl 24); // ATI Video Codec 1
  FOURCC_VCR2                           = Byte('V') or (Byte('C') shl 8) or (Byte('R') shl 16) or (Byte('2') shl 24); // ATI Video Codec 2
  FOURCC_VCR3                           = Byte('V') or (Byte('C') shl 8) or (Byte('R') shl 16) or (Byte('3') shl 24); // ATI Video Codec 3
  FOURCC_VCR4                           = Byte('V') or (Byte('C') shl 8) or (Byte('R') shl 16) or (Byte('4') shl 24); // ATI Video Codec 4
  FOURCC_VCR5                           = Byte('V') or (Byte('C') shl 8) or (Byte('R') shl 16) or (Byte('5') shl 24); // ATI Video Codec 5
  FOURCC_VCR6                           = Byte('V') or (Byte('C') shl 8) or (Byte('R') shl 16) or (Byte('6') shl 24); // ATI Video Codec 6
  FOURCC_VCR7                           = Byte('V') or (Byte('C') shl 8) or (Byte('R') shl 16) or (Byte('7') shl 24); // ATI Video Codec 7
  FOURCC_VCR8                           = Byte('V') or (Byte('C') shl 8) or (Byte('R') shl 16) or (Byte('8') shl 24); // ATI Video Codec 8
  FOURCC_VCR9                           = Byte('V') or (Byte('C') shl 8) or (Byte('R') shl 16) or (Byte('9') shl 24); // ATI Video Codec 9
  FOURCC_VDCT                           = Byte('V') or (Byte('D') shl 8) or (Byte('C') shl 16) or (Byte('T') shl 24); // VideoMaker Pro DIB
  FOURCC_VDOM                           = Byte('V') or (Byte('D') shl 8) or (Byte('O') shl 16) or (Byte('M') shl 24); // VDOWave
  FOURCC_VDOW                           = Byte('V') or (Byte('D') shl 8) or (Byte('O') shl 16) or (Byte('W') shl 24); // VDOLive
  FOURCC_VDTZ                           = Byte('V') or (Byte('D') shl 8) or (Byte('T') shl 16) or (Byte('Z') shl 24); // VideoTizer YUV Codec
  FOURCC_VGPX                           = Byte('V') or (Byte('G') shl 8) or (Byte('P') shl 16) or (Byte('X') shl 24); // VideoGramPix
  FOURCC_VIFP                           = Byte('V') or (Byte('I') shl 8) or (Byte('F') shl 16) or (Byte('P') shl 24); // VFAPI Codec
  FOURCC_VIDS                           = Byte('V') or (Byte('I') shl 8) or (Byte('D') shl 16) or (Byte('S') shl 24); // YUV 4:2:2 CCIR 601 for V422
  FOURCC_VIVO                           = Byte('V') or (Byte('I') shl 8) or (Byte('V') shl 16) or (Byte('O') shl 24); // Vivo H.263
  FOURCC_VIXL                           = Byte('V') or (Byte('I') shl 8) or (Byte('X') shl 16) or (Byte('L') shl 24); // Video XL
  FOURCC_VLV1                           = Byte('V') or (Byte('L') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // VideoLogic's Captivator product
  FOURCC_VP30                           = Byte('V') or (Byte('P') shl 8) or (Byte('3') shl 16) or (Byte('0') shl 24); // VP3
  FOURCC_VP31                           = Byte('V') or (Byte('P') shl 8) or (Byte('3') shl 16) or (Byte('1') shl 24); // VP31
  FOURCC_VP40                           = Byte('V') or (Byte('P') shl 8) or (Byte('4') shl 16) or (Byte('0') shl 24); // VP4
  FOURCC_VP50                           = Byte('V') or (Byte('P') shl 8) or (Byte('5') shl 16) or (Byte('0') shl 24); // VP5
  FOURCC_VP60                           = Byte('V') or (Byte('P') shl 8) or (Byte('6') shl 16) or (Byte('0') shl 24); // VP6
  FOURCC_VP61                           = Byte('V') or (Byte('P') shl 8) or (Byte('6') shl 16) or (Byte('1') shl 24); // VP61
  FOURCC_VP62                           = Byte('V') or (Byte('P') shl 8) or (Byte('6') shl 16) or (Byte('2') shl 24); // VP62
  FOURCC_VQC1                           = Byte('V') or (Byte('Q') shl 8) or (Byte('C') shl 16) or (Byte('1') shl 24); // VideoQuest Codec 1
  FOURCC_VQC2                           = Byte('V') or (Byte('Q') shl 8) or (Byte('C') shl 16) or (Byte('2') shl 24); // VideoQuest Codec 2
  FOURCC_VQJC                           = Byte('V') or (Byte('Q') shl 8) or (Byte('J') shl 16) or (Byte('C') shl 24); // VQJC Decompression
  FOURCC_vssv                           = Byte('v') or (Byte('s') shl 8) or (Byte('s') shl 16) or (Byte('v') shl 24); // VSS Video
  FOURCC_VUUU                           = Byte('V') or (Byte('U') shl 8) or (Byte('U') shl 16) or (Byte('U') shl 24); // ?
  FOURCC_VX1K                           = Byte('V') or (Byte('X') shl 8) or (Byte('1') shl 16) or (Byte('K') shl 24); // VX1000S Video Codec
  FOURCC_VX2K                           = Byte('V') or (Byte('X') shl 8) or (Byte('2') shl 16) or (Byte('K') shl 24); // VX2000S Video Codec
  FOURCC_VXSP                           = Byte('V') or (Byte('X') shl 8) or (Byte('S') shl 16) or (Byte('P') shl 24); // VX1000SP Video Codec
  FOURCC_VYU9                           = Byte('V') or (Byte('Y') shl 8) or (Byte('U') shl 16) or (Byte('9') shl 24); // ATI YUV
  FOURCC_VYUY                           = Byte('V') or (Byte('Y') shl 8) or (Byte('U') shl 16) or (Byte('Y') shl 24); // ATI YUV
  FOURCC_WBVC                           = Byte('W') or (Byte('B') shl 8) or (Byte('V') shl 16) or (Byte('C') shl 24); // W9960
  FOURCC_WHAM                           = Byte('W') or (Byte('H') shl 8) or (Byte('A') shl 16) or (Byte('M') shl 24); // Microsoft Video 1
  FOURCC_WINX                           = Byte('W') or (Byte('I') shl 8) or (Byte('N') shl 16) or (Byte('X') shl 24); // Winnov Software Compression
  FOURCC_WJPG                           = Byte('W') or (Byte('J') shl 8) or (Byte('P') shl 16) or (Byte('G') shl 24); // Winbond JPEG
  FOURCC_WMV1                           = Byte('W') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // Windows Media Video 7
  FOURCC_WMV2                           = Byte('W') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('2') shl 24); // Windows Media Video 8
  FOURCC_WMV3                           = Byte('W') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('3') shl 24); // Windows Media Video 9
  FOURCC_WMVA                           = Byte('W') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('A') shl 24); // Windows Media Video 9 Advanced Profile
  FOURCC_WNV1                           = Byte('W') or (Byte('N') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // Winnov Hardware Compression
  FOURCC_WVC1                           = Byte('W') or (Byte('V') shl 8) or (Byte('C') shl 16) or (Byte('1') shl 24); // SMPTE VC1
  FOURCC_x263                           = Byte('x') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('3') shl 24); // H.263 codec. This one is apparently used by an IBM-branded webcam
  FOURCC_X264                           = Byte('X') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('4') shl 24); // H.264
  FOURCC_XVID                           = Byte('X') or (Byte('V') shl 8) or (Byte('I') shl 16) or (Byte('D') shl 24); // XVID MPEG-4
  FOURCC_XLV0                           = Byte('X') or (Byte('V') shl 8) or (Byte('V') shl 16) or (Byte('0') shl 24); // XL Video Decoder
  FOURCC_XMPG                           = Byte('X') or (Byte('M') shl 8) or (Byte('P') shl 16) or (Byte('G') shl 24); // XING MPEG
  FOURCC_XWV0                           = Byte('X') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('0') shl 24); // XiWave Video Codec 0
  FOURCC_XWV1                           = Byte('X') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // XiWave Video Codec 1
  FOURCC_XWV2                           = Byte('X') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('2') shl 24); // XiWave Video Codec 2
  FOURCC_XWV3                           = Byte('X') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('3') shl 24); // XiWave Video Codec 3
  FOURCC_XWV4                           = Byte('X') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('4') shl 24); // XiWave Video Codec 4
  FOURCC_XWV5                           = Byte('X') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('5') shl 24); // XiWave Video Codec 5
  FOURCC_XWV6                           = Byte('X') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('6') shl 24); // XiWave Video Codec 6
  FOURCC_XWV7                           = Byte('X') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('7') shl 24); // XiWave Video Codec 7
  FOURCC_XWV8                           = Byte('X') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('8') shl 24); // XiWave Video Codec 8
  FOURCC_XWV9                           = Byte('X') or (Byte('M') shl 8) or (Byte('V') shl 16) or (Byte('9') shl 24); // XiWave Video Codec 9
  FOURCC_XXAN                           = Byte('X') or (Byte('C') shl 8) or (Byte('A') shl 16) or (Byte('N') shl 24); // Wing Commander 3 and 4 movies
  FOURCC_Y16                            = Byte('Y') or (Byte('1') shl 8) or (Byte('6') shl 16) or (Byte(' ') shl 24); // 16bpp Grayscale Video
  FOURCC_Y411                           = Byte('Y') or (Byte('4') shl 8) or (Byte('1') shl 16) or (Byte('1') shl 24); // YUV 4:1:1
  FOURCC_Y41P                           = Byte('Y') or (Byte('4') shl 8) or (Byte('1') shl 16) or (Byte('P') shl 24); // Brooktree YUV 4:1:1
  FOURCC_Y444                           = Byte('Y') or (Byte('4') shl 8) or (Byte('4') shl 16) or (Byte('4') shl 24); // Format provided by the Windows 2000 drivers for the iRez Stealth Fire camera. Seems to be a copy of IYU2
  FOURCC_Y8                             = Byte('Y') or (Byte('8') shl 8) or (Byte(' ') shl 16) or (Byte(' ') shl 24); // Grayscale video
  FOURCC_YC12                           = Byte('Y') or (Byte('C') shl 8) or (Byte('1') shl 16) or (Byte('2') shl 24); // YUV 12 codec
  FOURCC_YUV8                           = Byte('Y') or (Byte('U') shl 8) or (Byte('V') shl 16) or (Byte('8') shl 24); // Caviar YUV8
  FOURCC_YUV9                           = Byte('Y') or (Byte('U') shl 8) or (Byte('V') shl 16) or (Byte('9') shl 24); // YUV9 Raw Format
  FOURCC_YUVP                           = Byte('Y') or (Byte('U') shl 8) or (Byte('V') shl 16) or (Byte('P') shl 24); // An uncompressed YCrCb 4:2:2 format using 10-bit precision components ordered Y0 U0 Y1 V0
  FOURCC_YUY2                           = Byte('Y') or (Byte('U') shl 8) or (Byte('Y') shl 16) or (Byte('2') shl 24); // Raw, uncompressed YUV 4:2:2
  FOURCC_YUYV                           = Byte('Y') or (Byte('U') shl 8) or (Byte('Y') shl 16) or (Byte('V') shl 24); // Compressed YUV format
  FOURCC_YV12                           = Byte('Y') or (Byte('V') shl 8) or (Byte('1') shl 16) or (Byte('2') shl 24); // YUV 4:2:0 Planar
  FOURCC_YV16                           = Byte('Y') or (Byte('V') shl 8) or (Byte('1') shl 16) or (Byte('6') shl 24); // YUV 4:2:2 Planar
  FOURCC_YV92                           = Byte('Y') or (Byte('V') shl 8) or (Byte('9') shl 16) or (Byte('2') shl 24); // Intel's Smart Video Recorder
  FOURCC_ZLIB                           = Byte('Z') or (Byte('L') shl 8) or (Byte('I') shl 16) or (Byte('B') shl 24); // generic lossless codec
  FOURCC_ZMBV                           = Byte('Z') or (Byte('M') shl 8) or (Byte('B') shl 16) or (Byte('V') shl 24); // The DoxBox Project
  FOURCC_ZPEG                           = Byte('Z') or (Byte('P') shl 8) or (Byte('E') shl 16) or (Byte('G') shl 24); // Video Zipper
  FOURCC_ZyGo                           = Byte('Z') or (Byte('y') shl 8) or (Byte('g') shl 16) or (Byte('o') shl 24); // ZyGoVideo
  FOURCC_ZYYY                           = Byte('Z') or (Byte('Y') shl 8) or (Byte('Y') shl 16) or (Byte('Y') shl 24); // ?

  //---2009-12-17
  FOURCC_AVD1                           = Byte('A') or (Byte('V') shl 8) or (Byte('D') shl 16) or (Byte('1') shl 24); // Avid DVCPro HD
  FOURCC_AVDJ                           = Byte('A') or (Byte('V') shl 8) or (Byte('D') shl 16) or (Byte('J') shl 24); // Avid Meridian JFIF Compressed Independent JPEG Group
  FOURCC_AVdn                           = Byte('A') or (Byte('V') shl 8) or (Byte('d') shl 16) or (Byte('n') shl 24); // Avid DNxHD
  FOURCC_AVdv                           = Byte('A') or (Byte('V') shl 8) or (Byte('d') shl 16) or (Byte('v') shl 24); // Avid DV25 & 50
  FOURCC_AV1x                           = Byte('A') or (Byte('V') shl 8) or (Byte('1') shl 16) or (Byte('x') shl 24); // Avid 1:1x MXF Uncompressed
  FOURCC_dvc                            = Byte('d') or (Byte('v') shl 8) or (Byte('c') shl 16) or (Byte(' ') shl 24); // Apple QuickTime DV (DVCPRO NTSC)
  FOURCC_dvcp                           = Byte('d') or (Byte('v') shl 8) or (Byte('c') shl 16) or (Byte('p') shl 24); // Apple QuickTime DV (DVCPRO PAL)
  //---

  //---2016-08-09
  FOURCC_FLV1                           = Byte('F') or (Byte('L') shl 8) or (Byte('V') shl 16) or (Byte('1') shl 24); // Sorenson Spark
  FOURCC_HVC1                           = Byte('H') or (Byte('V') shl 8) or (Byte('C') shl 16) or (Byte('1') shl 24); // High Efficiency Video Coding
  FOURCC_s263                           = Byte('s') or (Byte('2') shl 8) or (Byte('6') shl 16) or (Byte('3') shl 24); // Same ITU H.263
  //---

  // Video Codecs Name
  FOURCC_NAME_3IV1                      = '3ivx';
  FOURCC_NAME_3IV2                      = '3ivx';
  FOURCC_NAME_8BPS                      = 'Planar RGB Codec';
  FOURCC_NAME_AASC                      = 'Autodesk Animator codec';
  FOURCC_NAME_ABYR                      = 'Kensington codec';
  FOURCC_NAME_ADV1                      = 'WaveCodec';
  FOURCC_NAME_ADVJ                      = 'Avid M-JPEG';
  FOURCC_NAME_AEMI                      = 'Array VideoONE MPEG1-I Capture';
  FOURCC_NAME_AFLI                      = 'Autodesk Animator codec FLI';
  FOURCC_NAME_AFLC                      = 'Autodesk Animator codec FLC';
  FOURCC_NAME_AJPG                      = '22fps JPEG-based codec used for movie capture by some digital cameras';
  FOURCC_NAME_AMPG                      = 'Array VideoONE MPEG';
  FOURCC_NAME_ANIM                      = 'Intel RDX';
  FOURCC_NAME_AP41                      = 'AngelPotion Definitive';
  FOURCC_NAME_ASLC                      = 'Alparysoft Lossless Codec';
  FOURCC_NAME_ASV1                      = 'Asus Video';
  FOURCC_NAME_ASV2                      = 'Asus Video (2)';
  FOURCC_NAME_ASVX                      = 'Asus Video 2.0';
  FOURCC_NAME_AUR2                      = 'Aura 2 Codec - YUV 422';
  FOURCC_NAME_AURA                      = 'Aura 1 Codec - YUV 411';
//  FOURCC_NAME_avc1                      = 'H.264';
  FOURCC_NAME_AVC1                      = 'Advanced Video Coding';
  FOURCC_NAME_AVRN                      = 'Avid M-JPEG';
  FOURCC_NAME_BA81                      = 'Raw 8bit RGB Bayer';
  FOURCC_NAME_BINK                      = 'Bink Video';
  FOURCC_NAME_BLZ0                      = 'MPEG-4 codec used in WarCraft 3 movies';
  FOURCC_NAME_BT20                      = 'Prosumer Video';
  FOURCC_NAME_BTCV                      = 'Composite Video Codec';
  FOURCC_NAME_BW10                      = 'Broadway MPEG Capture/Compression';
  FOURCC_NAME_BYR1                      = 'Raw 8bit RGB Bayer';
  FOURCC_NAME_BYR2                      = 'Raw 16bit RGB Bayer';
  FOURCC_NAME_CC12                      = 'YUV12 Codec';
  FOURCC_NAME_CDVC                      = 'Canopus DV Codec';
  FOURCC_NAME_CFCC                      = 'DPS Perception';
  FOURCC_NAME_CGDI                      = 'Camcorder Video';
  FOURCC_NAME_CHAM                      = 'Caviara Champagne';
  FOURCC_NAME_CMYK                      = 'Uncompressed CMYK';
  FOURCC_NAME_CJPG                      = 'WebCam JPEG';
  FOURCC_NAME_CPLA                      = 'YUV 4:2:0';
  FOURCC_NAME_CRAM                      = 'Microsoft Video 1';
  FOURCC_NAME_CSCD                      = 'CamStudio Codec';
  FOURCC_NAME_CTRX                      = 'Citrix Scalable Video Codec';
  FOURCC_NAME_CVID                      = 'Cinepak';
  FOURCC_NAME_CWLT                      = 'Color WLT DIB';
  FOURCC_NAME_CXY1                      = 'Conexant YUV 4:1:1';
  FOURCC_NAME_CXY2                      = 'Conexant YUV 4:2:2';
  FOURCC_NAME_CYUV                      = 'Creative YUV';
  FOURCC_NAME_CYUY                      = 'ATI Technologies YUY';
  FOURCC_NAME_D261                      = 'H.261';
  FOURCC_NAME_D263                      = 'H.263';
  FOURCC_NAME_davc                      = 'MPEG-4/H.264';
  FOURCC_NAME_DCL1                      = 'Data Connection Conferencing Codec';
  FOURCC_NAME_DCL2                      = 'Data Connection Multimedia Conferencing Codec';
  FOURCC_NAME_DCL3                      = 'Data Connection Enhanced Conferencing Codec';
  FOURCC_NAME_DCL4                      = 'Data Connection Extended Conferencing Codec';
  FOURCC_NAME_DCL5                      = 'Data Connection Media Conferencing Codec';
  FOURCC_NAME_DIV3                      = 'DivX MPEG-4 Low motion codec';
  FOURCC_NAME_DIV4                      = 'DivX MPEG-4 Fast motion codec';
  FOURCC_NAME_DIV5                      = 'Apparently almost as old as DIV3 and DIV4. Changing DIV5 AVI''s FOURCC to DIV3 or DIV4 seems to allow them to play just fine';
  FOURCC_NAME_DIVX                      = 'DivX OpenDivX';
  FOURCC_NAME_divx1                     = 'Apparently used interchangeably with "DIVX"';
  FOURCC_NAME_DM4V                      = 'MPEG4 codec compatible with DivX4 and 5';
  FOURCC_NAME_dmb1                      = 'Rainbow Runner hardware compression';
  FOURCC_NAME_DMB2                      = 'MJPEG codec used by Paradigm';
  FOURCC_NAME_DMK2                      = 'Movies generated by a ViewSonic V36 PDA appear to be AVI files using this video codec';
  FOURCC_NAME_DSVD                      = 'DV Codec';
  FOURCC_NAME_DUCK                      = 'TrueMotion S';
  FOURCC_NAME_dv25                      = 'DVCPRO';
  FOURCC_NAME_dv50                      = 'DVCPRO 50';
  FOURCC_NAME_DVAN                      = '?';
  FOURCC_NAME_DVCS                      = 'DV Video';
  FOURCC_NAME_DVE2                      = 'DVE-2 Videoconferencing Codec';
  FOURCC_NAME_dvh1                      = 'SMPTE 370M';
  FOURCC_NAME_dvhd                      = '50Mbps Consumer DV';
  FOURCC_NAME_dvsd1                     = 'MiroVideo DV300 SW only CoDec';
  FOURCC_NAME_DVSD                      = '25Mbps Consumer DV';
  FOURCC_NAME_dvsl                      = '12.5Mbps Consumer DV';
  FOURCC_NAME_DVX1                      = 'DVX1000SP Video Decoder';
  FOURCC_NAME_DVX2                      = 'DVX2000S Video Decoder';
  FOURCC_NAME_DVX3                      = 'DVX3000S Video Decoder';
  FOURCC_NAME_DX50                      = 'DivX MPEG-4 version 5';
  FOURCC_NAME_DXGM                      = 'The movies in the game "Lord of the Rings: Return of the King" are encoded in this format';
  FOURCC_NAME_DXTn                      = 'DirectX Compressed Texture';
  FOURCC_NAME_DXTC                      = 'DirectX Texture Compression';
  FOURCC_NAME_ELK0                      = 'Codec used by some Elsa graphics cards';
  FOURCC_NAME_EKQ0                      = 'Elsa Quick Codec';
  FOURCC_NAME_EM2V                      = 'Etymonix MPEG-2 Video';
  FOURCC_NAME_ES07                      = 'Eyestream 7 Codec';
  FOURCC_NAME_ESCP                      = 'Escape Codec';
  FOURCC_NAME_ETV1                      = 'eTreppid Video Codec';
  FOURCC_NAME_ETV2                      = 'eTreppid Video Codec';
  FOURCC_NAME_ETV3                      = 'eTreppid Video Codec';
  FOURCC_NAME_FFV1                      = 'FFMPEG Codec';
  FOURCC_NAME_FLJP                      = 'Field Encoded Motion JPEG';
  FOURCC_NAME_FMP4                      = 'FFMpeg';
  FOURCC_NAME_FMVC                      = 'FM Screen Capture Codec';
  FOURCC_NAME_FPS1                      = 'Fraps Codec';
  FOURCC_NAME_FRWA                      = 'Forward Motion JPEG with alpha channel';
  FOURCC_NAME_FRWD                      = 'Forward Motion JPEG';
  FOURCC_NAME_FVF1                      = 'Fractal Video Frame';
  FOURCC_NAME_GEOX                      = 'GEOMPEG4';
  FOURCC_NAME_GJPG                      = 'GT891x Codec';
  FOURCC_NAME_GLZW                      = 'Motion LZW';
  FOURCC_NAME_GPEG                      = 'Motion JPEG';
  FOURCC_NAME_GWLT                      = 'Greyscale WLT DIB';
  FOURCC_NAME_H260                      = 'ITU H.260';
  FOURCC_NAME_H261                      = 'ITU H.261';
  FOURCC_NAME_H262                      = 'ITU H.262';
  FOURCC_NAME_H263                      = 'ITU H.263';
  FOURCC_NAME_H264                      = 'ITU H.264';
  FOURCC_NAME_H265                      = 'ITU H.265';
  FOURCC_NAME_H266                      = 'ITU H.266';
  FOURCC_NAME_H267                      = 'ITU H.267';
  FOURCC_NAME_H268                      = 'ITU H.268';
  FOURCC_NAME_H269                      = 'ITU H.269';
  FOURCC_NAME_HDYC                      = 'Raw YUV 4:2:2';
  FOURCC_NAME_HDV1                      = 'JVC records at 19 megabits per second in MPEG-2 with a resolution of 1280x720(progressive)';
  FOURCC_NAME_HDV2                      = 'Sony and Canon records in MPEG-2 at 25 megabits per second with a resolution of 1920x1080(interlaced)';
  FOURCC_NAME_HFYU                      = 'Huffman Lossless Codec';
  FOURCC_NAME_HMCR                      = 'Rendition Motion Compensation Format';
  FOURCC_NAME_HMRR                      = 'Rendition Motion Compensation Format';
  FOURCC_NAME_i263                      = 'ITU H.263';
  FOURCC_NAME_IAN                       = 'Indeo 4 Codec';
  FOURCC_NAME_ICLB                      = 'CellB Videoconferencing Codec';
  FOURCC_NAME_IGOR                      = 'Power DVD';
  FOURCC_NAME_IJPG                      = 'Intergraph JPEG';
  FOURCC_NAME_ILVC                      = 'Layered Video';
  FOURCC_NAME_ILVR                      = 'ITU H.263+ Codec';
  FOURCC_NAME_IPDV                      = 'Giga AVI DV Codec';
  FOURCC_NAME_IR21                      = 'Indeo 2.1';
  FOURCC_NAME_IRAW                      = 'Intel Uncompressed UYUV';
  FOURCC_NAME_ISME                      = 'May be installed by Roxio DVD Creator 6';
  FOURCC_NAME_IV30                      = 'Indeo 3.0';
  FOURCC_NAME_IV31                      = 'Indeo 3.1';
  FOURCC_NAME_IV32                      = 'Indeo 3.2';
  FOURCC_NAME_IV33                      = 'Indeo 3.3';
  FOURCC_NAME_IV34                      = 'Indeo 3.4';
  FOURCC_NAME_IV35                      = 'Indeo 3.5';
  FOURCC_NAME_IV36                      = 'Indeo 3.6';
  FOURCC_NAME_IV37                      = 'Indeo 3.7';
  FOURCC_NAME_IV38                      = 'Indeo 3.8';
  FOURCC_NAME_IV39                      = 'Indeo 3.9';
  FOURCC_NAME_IV40                      = 'Indeo Interactive 4.0';
  FOURCC_NAME_IV41                      = 'Indeo Interactive 4.1';
  FOURCC_NAME_IV42                      = 'Indeo Interactive 4.2';
  FOURCC_NAME_IV43                      = 'Indeo Interactive 4.3';
  FOURCC_NAME_IV44                      = 'Indeo Interactive 4.4';
  FOURCC_NAME_IV45                      = 'Indeo Interactive 4.5';
  FOURCC_NAME_IV46                      = 'Indeo Interactive 4.6';
  FOURCC_NAME_IV47                      = 'Indeo Interactive 4.7';
  FOURCC_NAME_IV48                      = 'Indeo Interactive 4.8';
  FOURCC_NAME_IV49                      = 'Indeo Interactive 4.9';
  FOURCC_NAME_IV50                      = 'Indeo Interactive 5.0';
  FOURCC_NAME_JBYR                      = 'Kensington';
  FOURCC_NAME_jpeg                      = 'JPEG Still Image';
  FOURCC_NAME_JPGL                      = 'PICVideo™ Lossless JPEG Codec';
  FOURCC_NAME_KMVC                      = 'Karl Morton''s Video Codec (presumably)';
  FOURCC_NAME_L261                      = 'LEAD H.261';
  FOURCC_NAME_L263                      = 'LEAD H.263';
  FOURCC_NAME_LBYR                      = 'Creative WebCam codec';
  FOURCC_NAME_LCMW                      = 'LEAD MCMW Video Codec';
  FOURCC_NAME_LCW2                      = 'LEAD MJPEG2000';
  FOURCC_NAME_LEAD                      = 'LEAD Video Codec';
  FOURCC_NAME_LGRY                      = 'Grayscale Image';
  FOURCC_NAME_LJ11                      = 'LEAD JPEG 4:1:1';
  FOURCC_NAME_LJ22                      = 'LEAD JPEG 4:2:2';
  FOURCC_NAME_LJ2K                      = 'LEAD MJPEG 2000';
  FOURCC_NAME_LJ44                      = 'LEAD JPEG 4:4:4';
  FOURCC_NAME_Ljpg                      = 'LEAD MJPEG CoDec';
  FOURCC_NAME_LMP2                      = 'LEAD MPEG-2 Video Codec';
  FOURCC_NAME_LMP4                      = 'LEAD MPEG-4 Video Codec';
  FOURCC_NAME_LSVC                      = 'Lightning Strike Video Codec Old Version';
  FOURCC_NAME_LSVM                      = 'Lightning Strike Video Codec Old Version';
  FOURCC_NAME_LSVX                      = 'Lightning Strike Video Codec';
  FOURCC_NAME_LZO1                      = 'Lempel-Ziv-Oberhumer Codec';
  FOURCC_NAME_M261                      = 'H.261';
  FOURCC_NAME_M263                      = 'H.263';
  FOURCC_NAME_M4CC                      = 'MPEG-4';
  FOURCC_NAME_m4cc1                     = 'MPEG-4';
  FOURCC_NAME_M4S2                      = 'MPEG-4(automatic WMP download) compliant to MPEG-4 version 2 simple profile';
  FOURCC_NAME_MC12                      = 'Motion Compensation Format';
  FOURCC_NAME_MCAM                      = 'Motion Compensation Format';
  FOURCC_NAME_MJ2C                      = 'Motion JPEG 2000';
  FOURCC_NAME_mJPG1                     = 'Motion JPEG including Huffman Tables';
  FOURCC_NAME_MJPG                      = 'Motion JPEG';
  FOURCC_NAME_MMES                      = 'MPEG-2 ES';
  FOURCC_NAME_MP2A                      = 'Eval download MPEG-2 Audio';
  FOURCC_NAME_MP2T                      = 'Eval download MPEG-2 Transport Stream';
  FOURCC_NAME_MP2V                      = 'Eval download MPEG-2 Video';
  FOURCC_NAME_MP42                      = 'MPEG-4(automatic WMP download) Windows Media Codecs 8.0 for IT Professionals';
  FOURCC_NAME_MP43                      = 'MPEG-4(automatic WMP download)';
  FOURCC_NAME_MP4A                      = 'Eval download MPEG-4 Audio';
  FOURCC_NAME_MP4S                      = 'MPEG-4(automatic WMP download) first ISO standard codec';
  FOURCC_NAME_MP4T                      = 'Eval download MPEG-4 Transport Stream';
  FOURCC_NAME_mp4v1                     = 'MPEG-4 Video';
  FOURCC_NAME_MP4V                      = 'Eval download MPEG-4 Video';
  FOURCC_NAME_MPEG                      = 'MPEG Video';
  FOURCC_NAME_MPG4                      = 'MPEG-4 Video High Speed Compressor';
  FOURCC_NAME_MPGI                      = 'Editable MPEG codec';
  FOURCC_NAME_MRCA                      = 'MrCodec';
  FOURCC_NAME_MRLE                      = 'Microsoft RLE';
  FOURCC_NAME_MSVC                      = 'Microsoft Video 1';
  FOURCC_NAME_MSZH                      = 'AVImszh';
  FOURCC_NAME_MTX1                      = 'Matrox 1';
  FOURCC_NAME_MTX2                      = 'Matrox 2';
  FOURCC_NAME_MTX3                      = 'Matrox 3';
  FOURCC_NAME_MTX4                      = 'Matrox 4';
  FOURCC_NAME_MTX5                      = 'Matrox 5';
  FOURCC_NAME_MTX6                      = 'Matrox 6';
  FOURCC_NAME_MTX7                      = 'Matrox 7';
  FOURCC_NAME_MTX8                      = 'Matrox 8';
  FOURCC_NAME_MTX9                      = 'Matrox 9';
  FOURCC_NAME_MVI1                      = 'Motion Pixels MVI1 Codec';
  FOURCC_NAME_MVI2                      = 'Motion Pixels MVI2 Codec';
  FOURCC_NAME_MWV1                      = 'Aware Motion Wavelets';
  FOURCC_NAME_nAVI                      = 'SMR Codec (hack of Microsoft Mpeg-4)';
  FOURCC_NAME_NDSC                      = 'Nero Digital Cinema';
  FOURCC_NAME_ndsm                      = 'Nero MPEG-4';
  FOURCC_NAME_NDSP                      = 'Nero Digital Portable';
  FOURCC_NAME_ndsp1                     = 'Nero Digital Portable';
  FOURCC_NAME_NDSS                      = 'Nero Digital Standard';
  FOURCC_NAME_ndss1                     = 'Nero Digital Standard';
  FOURCC_NAME_NDXC                      = 'Nero Digital AVC Cinema';
  FOURCC_NAME_NDXH                      = 'Nero Digital AVC HDTV';
  FOURCC_NAME_NDXP                      = 'Nero Digital AVC Portable';
  FOURCC_NAME_NDXS                      = 'Nero Digital AVC Standard';
  FOURCC_NAME_NTN1                      = 'Video Compression 1';
  FOURCC_NAME_NTN2                      = 'Video Compression 2';
  FOURCC_NAME_NVDS                      = 'NVidia Texture Format';
  FOURCC_NAME_NVHS                      = 'NVidia Texture Format';
  FOURCC_NAME_NHVU                      = 'NVidia Texture Format';
  FOURCC_NAME_NVS0                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 0';
  FOURCC_NAME_NVS1                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 1';
  FOURCC_NAME_NVS2                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 2';
  FOURCC_NAME_NVS3                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 3';
  FOURCC_NAME_NVS4                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 4';
  FOURCC_NAME_NVS5                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 5';
  FOURCC_NAME_NVT0                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 0';
  FOURCC_NAME_NVT1                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 1';
  FOURCC_NAME_NVT2                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 2';
  FOURCC_NAME_NVT3                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 3';
  FOURCC_NAME_NVT4                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 4';
  FOURCC_NAME_NVT5                      = 'GEForce 2 GTS Pro / 64Mb DDR. Possibly a texture format 5';
  FOURCC_NAME_PDVC                      = 'DVC codec';
  FOURCC_NAME_PGVV                      = 'Radius Video Vision';
  FOURCC_NAME_PHMO                      = 'Photomotion';
  FOURCC_NAME_PIM1                      = 'Pinnacle MPEG-1 based codec';
  FOURCC_NAME_PIM2                      = 'Pinnacle DC1000 firewire video editing card supports this format';
  FOURCC_NAME_pimj                      = 'Pegasus Lossless JPEG';
  FOURCC_NAME_PIXL                      = 'Video XL';
  FOURCC_NAME_PJPG                      = 'PA MJPEG';
  FOURCC_NAME_PVEZ                      = 'PowerEZ';
  FOURCC_NAME_PVMM                      = 'PacketVideo Corporation MPEG-4';
  FOURCC_NAME_PVW2                      = 'Pegasus Wavelet 2000 Compression';
  FOURCC_NAME_QPEG                      = 'QPEG';
  FOURCC_NAME_qpeq1                     = 'QPEG 1.1';
  FOURCC_NAME_raw                       = 'Raw RGB';
  FOURCC_NAME_RGBT                      = 'Raw RGB 32Bit';
  FOURCC_NAME_rle1                      = 'Apple Animation';
  FOURCC_NAME_RLE                       = 'Run Length Encoder';
  FOURCC_NAME_RLE4                      = '4bpp Run Length Encoder';
  FOURCC_NAME_RLE8                      = '8bpp Run Length Encoder';
  FOURCC_NAME_RMP4                      = 'MPEG-4 AS Profile Codec';
  FOURCC_NAME_RPZA                      = 'Apple Video';
  FOURCC_NAME_RT21                      = 'Real Time Video 2.1';
  FOURCC_NAME_rv20                      = 'RealVideo G2';
  FOURCC_NAME_rv30                      = 'RealVideo 8';
  FOURCC_NAME_RV40                      = 'RealVideo 10';
  FOURCC_NAME_RVX                       = 'RDX';
  FOURCC_NAME_s422                      = 'VideoCap C210 YUV Codec';
  FOURCC_NAME_SAN3                      = 'DivX 3';
  FOURCC_NAME_SDCC                      = 'Digital Camera Codec';
  FOURCC_NAME_SEDG                      = 'Samsung MPEG-4';
  FOURCC_NAME_SFMC                      = 'Surface Fitting Method';
  FOURCC_NAME_SMC                       = 'Apple Graphics';
  FOURCC_NAME_SMP4                      = 'Samsung VP-ms15 Digicam';
  FOURCC_NAME_SMSC                      = 'Proprietary codec';
  FOURCC_NAME_SMSD                      = 'Proprietary codec';
  FOURCC_NAME_smsv                      = 'Wavelet Video';
  FOURCC_NAME_SP40                      = 'uncompressed YUV format';
  FOURCC_NAME_SP44                      = 'Presumably a precursor to SP54';
  FOURCC_NAME_SPIG                      = 'Spigot';
  FOURCC_NAME_SQZ2                      = 'VXTreme Video Codec V2';
  FOURCC_NAME_SV10                      = 'Video R1';
  FOURCC_NAME_STVA                      = 'ST CMOS Imager Data (Bayer)';
  FOURCC_NAME_STVB                      = 'ST CMOS Imager Data (Nudged Bayer)';
  FOURCC_NAME_STVC                      = 'ST CMOS Imager Data (Bunched)';
  FOURCC_NAME_STVX                      = 'ST CMOS Imager Data (Extended CODEC Data Format)';
  FOURCC_NAME_STVY                      = 'ST CMOS Imager Data (Extended CODEC Data Format with Correction Data)';
  FOURCC_NAME_SVQ1                      = 'Sorenson Video 1';
  FOURCC_NAME_SVQ3                      = 'Sorenson Video 3';
  FOURCC_NAME_TLMS                      = 'Motion Intraframe Codec';
  FOURCC_NAME_TLST                      = 'Motion Intraframe Codec';
  FOURCC_NAME_TM20                      = 'TrueMotion 2.0';
  FOURCC_NAME_TM2X                      = 'TrueMotion 2X';
  FOURCC_NAME_TMIC                      = 'Motion Intraframe Codec';
  FOURCC_NAME_TMOT                      = 'TrueMotion S';
  FOURCC_NAME_TR20                      = 'TrueMotion RT 2.0';
  FOURCC_NAME_TSCC                      = 'TechSmith Screen Capture Codec';
  FOURCC_NAME_TV10                      = 'Tecomac Low-Bit Rate Codec';
  FOURCC_NAME_TVJP                      = 'Pinnacle Targa 2000 board';
  FOURCC_NAME_TVMJ                      = 'Pinnacle Targa 2000 board';
  FOURCC_NAME_TY2C                      = 'Trident Decompression Driver';
  FOURCC_NAME_TY2N                      = 'Trident Microsystems';
  FOURCC_NAME_TY0N                      = 'Trident Microsystems';
  FOURCC_NAME_UCOD                      = 'ClearVideo';
  FOURCC_NAME_ULTI                      = 'Ultimotion';
  FOURCC_NAME_v210                      = '10-bit 4:2:2 Component YCbCr';
  FOURCC_NAME_V261                      = 'Lucent VX2000S';
  FOURCC_NAME_V655                      = 'YUV 4:2:2';
  FOURCC_NAME_VCR1                      = 'ATI Video Codec 1';
  FOURCC_NAME_VCR2                      = 'ATI Video Codec 2';
  FOURCC_NAME_VCR3                      = 'ATI Video Codec 3';
  FOURCC_NAME_VCR4                      = 'ATI Video Codec 4';
  FOURCC_NAME_VCR5                      = 'ATI Video Codec 5';
  FOURCC_NAME_VCR6                      = 'ATI Video Codec 6';
  FOURCC_NAME_VCR7                      = 'ATI Video Codec 7';
  FOURCC_NAME_VCR8                      = 'ATI Video Codec 8';
  FOURCC_NAME_VCR9                      = 'ATI Video Codec 9';
  FOURCC_NAME_VDCT                      = 'VideoMaker Pro DIB';
  FOURCC_NAME_VDOM                      = 'VDOWave';
  FOURCC_NAME_VDOW                      = 'VDOLive';
  FOURCC_NAME_VDTZ                      = 'VideoTizer YUV Codec';
  FOURCC_NAME_VGPX                      = 'VideoGramPix';
  FOURCC_NAME_VIFP                      = 'VFAPI Codec';
  FOURCC_NAME_VIDS                      = 'YUV 4:2:2 CCIR 601 for V422';
  FOURCC_NAME_VIVO                      = 'Vivo H.263';
  FOURCC_NAME_VIXL                      = 'Video XL';
  FOURCC_NAME_VLV1                      = 'VideoLogic''s Captivator product';
  FOURCC_NAME_VP30                      = 'VP3';
  FOURCC_NAME_VP31                      = 'VP31';
  FOURCC_NAME_VP40                      = 'VP4';
  FOURCC_NAME_VP50                      = 'VP5';
  FOURCC_NAME_VP60                      = 'VP6';
  FOURCC_NAME_VP61                      = 'VP61';
  FOURCC_NAME_VP62                      = 'VP62';
  FOURCC_NAME_VQC1                      = 'VideoQuest Codec 1';
  FOURCC_NAME_VQC2                      = 'VideoQuest Codec 2';
  FOURCC_NAME_VQJC                      = 'VQJC Decompression';
  FOURCC_NAME_vssv                      = 'VSS Video';
  FOURCC_NAME_VUUU                      = '?';
  FOURCC_NAME_VX1K                      = 'VX1000S Video Codec';
  FOURCC_NAME_VX2K                      = 'VX2000S Video Codec';
  FOURCC_NAME_VXSP                      = 'VX1000SP Video Codec';
  FOURCC_NAME_VYU9                      = 'ATI YUV';
  FOURCC_NAME_VYUY                      = 'ATI YUV';
  FOURCC_NAME_WBVC                      = 'W9960';
  FOURCC_NAME_WHAM                      = 'Microsoft Video 1';
  FOURCC_NAME_WINX                      = 'Winnov Software Compression';
  FOURCC_NAME_WJPG                      = 'Winbond JPEG';
  FOURCC_NAME_WMV1                      = 'Windows Media Video 7';
  FOURCC_NAME_WMV2                      = 'Windows Media Video 8';
  FOURCC_NAME_WMV3                      = 'Windows Media Video 9';
  FOURCC_NAME_WMVA                      = 'Windows Media Video 9 Advanced Profile';
  FOURCC_NAME_WNV1                      = 'Winnov Hardware Compression';
  FOURCC_NAME_WVC1                      = 'SMPTE VC1';
  FOURCC_NAME_x263                      = 'H.263 codec. This one is apparently used by an IBM-branded webcam';
  FOURCC_NAME_X264                      = 'H.264';
  FOURCC_NAME_XVID                      = 'XVID MPEG-4';
  FOURCC_NAME_XLV0                      = 'XL Video Decoder';
  FOURCC_NAME_XMPG                      = 'XING MPEG';
  FOURCC_NAME_XWV0                      = 'XiWave Video Codec 0';
  FOURCC_NAME_XWV1                      = 'XiWave Video Codec 1';
  FOURCC_NAME_XWV2                      = 'XiWave Video Codec 2';
  FOURCC_NAME_XWV3                      = 'XiWave Video Codec 3';
  FOURCC_NAME_XWV4                      = 'XiWave Video Codec 4';
  FOURCC_NAME_XWV5                      = 'XiWave Video Codec 5';
  FOURCC_NAME_XWV6                      = 'XiWave Video Codec 6';
  FOURCC_NAME_XWV7                      = 'XiWave Video Codec 7';
  FOURCC_NAME_XWV8                      = 'XiWave Video Codec 8';
  FOURCC_NAME_XWV9                      = 'XiWave Video Codec 9';
  FOURCC_NAME_XXAN                      = 'Wing Commander 3 and 4 movies';
  FOURCC_NAME_Y16                       = '16bpp Grayscale Video';
  FOURCC_NAME_Y411                      = 'YUV 4:1:1';
  FOURCC_NAME_Y41P                      = 'Brooktree YUV 4:1:1';
  FOURCC_NAME_Y444                      = 'Format provided by the Windows 2000 drivers for the iRez Stealth Fire camera. Seems to be a copy of IYU2';
  FOURCC_NAME_Y8                        = 'Grayscale video';
  FOURCC_NAME_YC12                      = 'YUV 12 codec';
  FOURCC_NAME_YUV8                      = 'Caviar YUV8';
  FOURCC_NAME_YUV9                      = 'YUV9 Raw Format';
  FOURCC_NAME_YUVP                      = 'An uncompressed YCrCb 4:2:2 format using 10-bit precision components ordered Y0 U0 Y1 V0';
  FOURCC_NAME_YUY2                      = 'Raw, uncompressed YUV 4:2:2';
  FOURCC_NAME_YUYV                      = 'Compressed YUV format';
  FOURCC_NAME_YV12                      = 'YUV 4:2:0 Planar';
  FOURCC_NAME_YV16                      = 'YUV 4:2:2 Planar';
  FOURCC_NAME_YV92                      = 'Intel''s Smart Video Recorder';
  FOURCC_NAME_ZLIB                      = 'generic lossless codec';
  FOURCC_NAME_ZMBV                      = 'The DoxBox Project';
  FOURCC_NAME_ZPEG                      = 'Video Zipper';
  FOURCC_NAME_ZyGo                      = 'ZyGoVideo';
  FOURCC_NAME_ZYYY                      = '?';

  //---2009-12-17
  FOURCC_NAME_AVD1                      = 'Avid DVCPro HD';
  FOURCC_NAME_AVDJ                      = 'Avid Meridian JFIF Compressed Independent JPEG Group';
  FOURCC_NAME_AVdn                      = 'Avid DNxHD';
  FOURCC_NAME_AVdv                      = 'Avid DV25 & 50';
  FOURCC_NAME_AV1x                      = 'Avid 1:1x MXF Uncompressed';
  FOURCC_NAME_dvc                       = 'Apple QuickTime DV (DVCPRO NTSC)';
  FOURCC_NAME_dvcp                      = 'Apple QuickTime DV (DVCPRO PAL)';
  //---

  //---2016-08-09
  FOURCC_NAME_FLV1                      = 'Sorenson Spark';
  FOURCC_NAME_HVC1                      = 'High Efficiency Video Coding';
  FOURCC_NAME_s263                      = 'H.263';
  //---
  // sb, end

////////////////////////////////////////////////////////////////////////////////
// WMF9 Utils
type
  TWMProfiles8 = (
    wmp_V80_255VideoPDA,
    wmp_V80_150VideoPDA,
    wmp_V80_28856VideoMBR,
    wmp_V80_100768VideoMBR,
    wmp_V80_288100VideoMBR,
    wmp_V80_288Video,
    wmp_V80_56Video,
    wmp_V80_100Video,
    wmp_V80_256Video,
    wmp_V80_384Video,
    wmp_V80_768Video,
    wmp_V80_700NTSCVideo,
    wmp_V80_1400NTSCVideo,
    wmp_V80_384PALVideo,
    wmp_V80_700PALVideo,
    wmp_V80_288MonoAudio,
    wmp_V80_288StereoAudio,
    wmp_V80_32StereoAudio,
    wmp_V80_48StereoAudio,
    wmp_V80_64StereoAudio,
    wmp_V80_96StereoAudio,
    wmp_V80_128StereoAudio,
    wmp_V80_288VideoOnly,
    wmp_V80_56VideoOnly,
    wmp_V80_FAIRVBRVideo,
    wmp_V80_HIGHVBRVideo,
    wmp_V80_BESTVBRVideo
  );

const
   WMProfiles8 : array[TWMProfiles8] of TGUID =
    ('{FEEDBCDF-3FAC-4c93-AC0D-47941EC72C0B}',
     '{AEE16DFA-2C14-4a2f-AD3F-A3034031784F}',
     '{D66920C4-C21F-4ec8-A0B4-95CF2BD57FC4}',
     '{5BDB5A0E-979E-47d3-9596-73B386392A55}',
     '{D8722C69-2419-4b36-B4E0-6E17B60564E5}',
     '{3DF678D9-1352-4186-BBF8-74F0C19B6AE2}',
     '{254E8A96-2612-405c-8039-F0BF725CED7D}',
     '{A2E300B4-C2D4-4fc0-B5DD-ECBD948DC0DF}',
     '{BBC75500-33D2-4466-B86B-122B201CC9AE}',
     '{29B00C2B-09A9-48bd-AD09-CDAE117D1DA7}',
     '{74D01102-E71A-4820-8F0D-13D2EC1E4872}',
     '{C8C2985F-E5D9-4538-9E23-9B21BF78F745}',
     '{931D1BEE-617A-4bcd-9905-CCD0786683EE}',
     '{9227C692-AE62-4f72-A7EA-736062D0E21E}',
     '{EC298949-639B-45e2-96FD-4AB32D5919C2}',
     '{7EA3126D-E1BA-4716-89AF-F65CEE0C0C67}',
     '{7E4CAB5C-35DC-45bb-A7C0-19B28070D0CC}',
     '{60907F9F-B352-47e5-B210-0EF1F47E9F9D}',
     '{5EE06BE5-492B-480a-8A8F-12F373ECF9D4}',
     '{09BB5BC4-3176-457f-8DD6-3CD919123E2D}',
     '{1FC81930-61F2-436f-9D33-349F2A1C0F10}',
     '{407B9450-8BDC-4ee5-88B8-6F527BD941F2}',
     '{8C45B4C7-4AEB-4f78-A5EC-88420B9DADEF}',
     '{6E2A6955-81DF-4943-BA50-68A986A708F6}',
     '{3510A862-5850-4886-835F-D78EC6A64042}',
     '{0F10D9D3-3B04-4fb0-A3D3-88D4AC854ACC}',
     '{048439BA-309C-440e-9CB4-3DCCA3756423}');

  // sb, lee start 2014-08-05
  WMProfilesNames8 : array[TWMProfiles8] of String =
    ('V80_255VideoPDA',
     'V80_150VideoPDA',
     'V80_28856VideoMBR',
     'V80_100768VideoMBR',
     'V80_288100VideoMBR',
     'V80_288Video',
     'V80_56Video',
     'V80_100Video',
     'V80_256Video',
     'V80_384Video',
     'V80_768Video',
     'V80_700NTSCVideo',
     'V80_1400NTSCVideo',
     'V80_384PALVideo',
     'V80_700PALVideo',
     'V80_288MonoAudio',
     'V80_288StereoAudio',
     'V80_32StereoAudio',
     'V80_48StereoAudio',
     'V80_64StereoAudio',
     'V80_96StereoAudio',
     'V80_128StereoAudio',
     'V80_288VideoOnly',
     'V80_56VideoOnly',
     'V80_FAIRVBRVideo',
     'V80_HIGHVBRVideo',
     'V80_BESTVBRVideo');
  // sb, lee end

  function ProfileFromGUID(const GUID: TGUID): TWMProfiles8;
////////////////////////////////////////////////////////////////////////////////

  { Frees an object reference and replaces the reference with Nil. (Delphi4 compatibility)}
  procedure FreeAndNil(var Obj);

  { Enable Graphedit to connect with a filter graph.<br>
    The application must register the filter graph instance in the Running Object
    Table (ROT). The ROT is a globally accessible look-up table that keeps track
    of running objects. Objects are registered in the ROT by moniker. To connect
    to the graph, GraphEdit searches the ROT for monikers whose display name matches
    a particular format: !FilterGraph X pid Y.<br>
    <b>Graph:</b> a graph interface (IGraphBuilder, IFilterGraph, IFilterGraph2).<br>
    <b>ID:</b> return the ROT identifier.}
  function AddGraphToRot(Graph: IFilterGraph; out ID: integer): HRESULT;

  { Disable Graphedit to connect with your filter graph.<br>
    <b>ID:</b> identifier provided by the @link(AddGraphToRot) method.}
  function RemoveGraphFromRot(ID: integer): HRESULT;

type
  TWMDVDTimecode = record
    Hours1    : byte;
    Hours10   : byte;
    Minutes1  : byte;
    Minutes10 : byte;
    Seconds1  : byte;
    Seconds10 : byte;
    Frames1   : byte;
    Frames10  : byte;
    FrameRateCode: byte;
  end;

  { deprecated, convert a Time code event to TDVD_TimeCode record. }
  function IntToTimeCode(x : longint): TWMDVDTimecode;

  { Return a string explaining a filter graph event. }
  function  GetEventCodeDef(code: longint): string;

  { General purpose function to delete a heap allocated TAM_MEDIA_TYPE structure
    which is useful when calling IEnumMediaTypes.Next as the interface
    implementation allocates the structures which you must later delete
    the format block may also be a pointer to an interface to release. }
  procedure DeleteMediaType(pmt: PAMMediaType);

  { The CreateMediaType function allocates a new AM_MEDIA_TYPE structure,
    including the format block. This also comes in useful when using the
    IEnumMediaTypes interface so that you can copy a media type, you can do
    nearly the same by creating a TMediaType class but as soon as it goes out
    of scope the destructor will delete the memory it allocated
    (this takes a copy of the memory). }
  function  CreateMediaType(pSrc: PAMMediaType): PAMMediaType;

  { The CopyMediaType function copies an AM_MEDIA_TYPE structure into another
    structure, including the format block. This function allocates the memory
    for the format block. If the pmtTarget parameter already contains an allocated
    format block, a memory leak will occur. To avoid a memory leak, call
    FreeMediaType before calling this function. }
  procedure CopyMediaType(pmtTarget: PAMMediaType; pmtSource: PAMMediaType);

  { The FreeMediaType function frees the format block in an AM_MEDIA_TYPE structure.
    Use this function to free just the format block. To delete the AM_MEDIA_TYPE
    structure, call DeleteMediaType. }
  procedure FreeMediaType(mt: PAMMediaType);

  { The CreateAudioMediaType function initializes a media type from a TWAVEFORMATEX structure.
    If the bSetFormat parameter is TRUE, the method allocates the memory for the format
    block. If the pmt parameter already contains an allocated format block, a memory
    leak will occur. To avoid a memory leak, call FreeMediaType before calling this function.
    After the method returns, call FreeMediaType again to free the format block. }
  function CreateAudioMediaType(pwfx: PWaveFormatEx; pmt: PAMMediaType; bSetFormat: boolean): HRESULT;

  { Find the name wich identifi a audio codec. }
  function GetWaveFormatName(WaveFormat: Word): string;

  { The FOURCCMap function provides conversion between GUID media subtypes and
    old-style FOURCC 32-bit media tags. In the original Microsoft?Windows?
    multimedia APIs, media types were tagged with 32-bit values created from
    four 8-bit characters and were known as FOURCCs. Microsoft DirectShow?media
    types have GUIDs for the subtype, partly because these are simpler to create
    (creation of a new FOURCC requires its registration with Microsoft).
    Because FOURCCs are unique, a one-to-one mapping has been made possible by
    allocating a range of 4,000 million GUIDs representing FOURCCs. This range
    is all GUIDs of the form: XXXXXXXX-0000-0010-8000-00AA00389B71. }
  function FOURCCMap(Fourcc: Cardinal): TGUID;

  { Find the four-character codes wich identifi a codec. }
  function GetFOURCC(Fourcc: Cardinal): string;

  { Find the name wich identifi a video codec. }
  function GetFOURCCName(Fourcc: Cardinal): string;

  { Convert a FCC (Four Char Codes) to Cardinal. A FCC identifie a media type.}
  function FCC(str: String): Cardinal;

  { Create the four-character codes from a Cardinal value. }
  function MAKEFOURCC(ch0, ch1, ch2, ch3: AnsiChar): Cardinal;

  { The GetErrorString function retrieves the error message for a given return
    code, using the current language setting.}
  function GetErrorString(hr: HRESULT): string;

  { This function examine a media type and return a short description like GraphEdit. }
  function GetMediaTypeDescription(MediaType: PAMMediaType): string;

  { Retrieve the Size needed to store a bitmat }
  function GetBitmapSize(Header: PBitmapInfoHeader): DWORD;

  function GetBitmapSubtype(bmiHeader: PBitmapInfoHeader): TGUID; stdcall;

  function GetTrueColorType(bmiHeader: PBitmapInfoHeader): TGUID; stdcall;

  function GetDXSDKMediaPath : String;

  function CopyScreenToBitmap(Rect : TRect; pData : PByte; pHeader : PBitmapInfo) : HBitmap;

  { Resize region }
  function GetResizeRegion(ASrcWidth, ASrcHeight, ADstWidth, ADstHeight: Integer; APixelAspectRatio: Double): TRect;

type
  { Property pages.<br>See also: @link(ShowFilterPropertyPage), @link:(HaveFilterPropertyPage).}
  TPropertyPage = (
    ppDefault,       // Simple property page.
    ppVFWCapDisplay, // Capture Video source dialog box.
    ppVFWCapFormat,  // Capture Video format dialog box.
    ppVFWCapSource,  // Capture Video source dialog box.
    ppVFWCompConfig, // Compress Configure dialog box.
    ppVFWCompAbout   // Compress About Dialog box.
  );

  { Show the property page associated with the Filter.
    A property page is one way for a filter to support properties that the user can set.
    Many of the filters provided with DirectShow support property pages, they are
    intended for debugging purposes, and are not recommended for application use.
    In most cases the equivalent functionality is provided through a custom interface
    on the filter. An application should control these filters programatically,
    rather than expose their property pages to users. }
  function ShowFilterPropertyPage(parent: THandle; Filter: IBaseFilter;
    PropertyPage: TPropertyPage = ppDefault): HRESULT;

  { Return true if the specified property page is provided by the Filter.}
  function HaveFilterPropertyPage(Filter: IBaseFilter;
    PropertyPage: TPropertyPage = ppDefault): boolean;

  { Show the property page associated with the Pin. <br>
    <b>See also: </b> @link:(ShowFilterPropertyPage).}
  function ShowPinPropertyPage(parent: THandle; Pin: IPin): HRESULT;

  { Convert 100 nano sec unit to milisecondes. }
  function RefTimeToMiliSec(RefTime: Int64): Cardinal;

  { Convert 100 nano sec unit to sample time. }
  function RefTimeToSampleTime(RefTime: Int64): Double;

  { Convert milisecondes to 100 nano sec unit}
  function MiliSecToRefTime(Milisec: Int64): Int64;

  { Convert sample time to 100 nano sec unit}
  function SampleTimeToRefTime(SampleTime: Double): Int64;

{  The mechanism for describing a bitmap format is with the BITMAPINFOHEADER
   This is really messy to deal with because it invariably has fields that
   follow it holding bit fields, palettes and the rest. This function gives
   the number of bytes required to hold a VIDEOINFO that represents it. This
   count includes the prefix information (like the rcSource rectangle) the
   BITMAPINFOHEADER field, and any other colour information on the end.

   WARNING If you want to copy a BITMAPINFOHEADER into a VIDEOINFO always make
   sure that you use the HEADER macro because the BITMAPINFOHEADER field isn't
   right at the start of the VIDEOINFO (there are a number of other fields),

       CopyMemory(HEADER(pVideoInfo),pbmi,sizeof(BITMAPINFOHEADER)); }
  function GetBitmapFormatSize(const Header: TBitmapInfoHeader): Integer;

  { Retrieve original source rectangle from a TAM_Media_type record.}
  function GetSourceRectFromMediaType(const MediaType: TAMMediaType): TRect;

  { TODO -oMichael Andersen: make documentation }
  function StretchRect(R, IR: TRect): TRect;

  // raise @link(EDirectShowException) exception if failed.
  function CheckDSError(HR: HRESULT): HRESULT;

  function WMWaveOutGetErrorText(Error: Integer): String;

  function WMWaveInGetErrorText(Error: Integer): String;

  function IsValidTimeCode(ATC: String; AFrameRate: Double = 29.97): Boolean;
  function FrameToTimeCode(AFrame: Integer; AFrameRate: Double = 29.97): String;
  function FrameToSampleTime(AFrame: Integer; AFrameRate: Double = 29.97): Double;
  function SampleTimeToTimeCode(ASampleTime: Double; AFrameRate: Double = 29.97): String;
  function SampleTimeToFrame(ASampleTime: Double; AFrameRate: Double = 29.97): Integer;
  function TimeCodeToSampleTime(ATC: String; AFrameRate: Double = 29.97): Double;
  function TimeCodeToFrame(ATC: String; AFrameRate: Double = 29.97): Integer;
  function GetMonikerByCLSID(CLSID: TGUID): IMoniker;

  procedure DrawParentImage(Control: TControl; Dest: TCanvas);
  procedure DrawBlendLine(ACanvas: TCanvas; ALeft, ATop, AWidth, AHeight: Integer; ABlendColor: TColor; ABlendFactor: Double);
  procedure Frame3DBorder(Canvas: TCanvas; Rect: TRect; TopColor, BottomColor: TColor; Width: Integer);

  function GetLocalIPAddress: String;

// milenko start (added functions from dshowutil.cpp)
  function FindRenderer(pGB: IGraphBuilder; const mediatype: PGUID; out ppFilter: IBaseFilter): HRESULT;
  function FindAudioRenderer(pGB: IGraphBuilder; out ppFilter: IBaseFilter): HRESULT;
  function FindVideoRenderer(pGB: IGraphBuilder; out ppFilter: IBaseFilter): HRESULT;
  function CountFilterPins(pFilter: IBaseFilter; out pulInPins: Cardinal; out pulOutPins: Cardinal): HRESULT; overload;
  function CountFilterPins(pFilter: IBaseFilter; pPinDir: TPinDirection; out pulPins: Cardinal): HRESULT; overload;
  function CountFilterPins(pFilter: IBaseFilter; const AFormatType: TGUID; out pulInPins: Cardinal; out pulOutPins: Cardinal): HRESULT; overload;
  function CountFilterPins(pFilter: IBaseFilter; pPinDir: TPinDirection; const AFormatType: TGUID; out pulPins: Cardinal): HRESULT; overload;
  function CountTotalFilterPins(pFilter: IBaseFilter; out pulPins: Cardinal): HRESULT;
  function GetPin(pFilter: IBaseFilter; dirrequired: TPinDirection; iNum: integer; out ppPin: IPin): HRESULT; overload;
  function GetPin(pFilter: IBaseFilter; dirrequired: TPinDirection; iNum: integer; formattype: TGUID; out ppPin: IPin): HRESULT; overload;
  function GetInPin(pFilter: IBaseFilter; nPin: integer): IPin;
  function GetOutPin(pFilter: IBaseFilter; nPin: integer): IPin;
  function ConnectFilters(pGraph: IGraphBuilder; pUpstream: IBaseFilter; pUpstreamPinNum: Integer; pDownstream: IBaseFilter; pDownstreamPinNum: Integer): HRESULT; overload;
  function ConnectFilters(pGraph: IGraphBuilder; pUpstream: IBaseFilter; pDownstream: IBaseFilter; formattype: TGUID): HRESULT; overload;
  function FindPinOnFilter(const AFilter: IBaseFilter; const APinDir: TPinDirection; out APin: IPin): HRESULT; overload;
  function FindPinOnFilter(const AFilter: IBaseFilter; const APinDir: TPinDirection; const APinNo: Cardinal; out APin: IPin): HRESULT; overload;
  function FindPinOnFilter(const AFilter: IBaseFilter; const APinDir: TPinDirection; const AFormatType: TGUID; out APin: IPin): HRESULT; overload;
  function FindPinOnFilter(const AFilter: IBaseFilter; const APinDir: TPinDirection; const APinNo: Cardinal; const AFormatType: TGUID; out APin: IPin): HRESULT; overload;
  function FindOtherSplitterPin(pPinIn: IPin; guid: TGUID; nStream: integer; out ppSplitPin: IPin): HRESULT;
  function SeekNextFrame(pSeeking: IMediaSeeking; FPS: Double; Frame: LongInt): HRESULT;
  procedure ShowFilenameByCLSID(clsid: TGUID; out szFilename: UnicodeString);
  function GetFileDurationString(pMS: IMediaSeeking; out szDuration: UnicodeString): HRESULT;
  function CanFrameStep(pGB: IGraphBuilder): Boolean;
  procedure UtilFreeMediaType(pmt: PAMMediaType);
  procedure UtilDeleteMediaType(pmt: PAMMediaType);
  function SaveGraphFile(pGraph: IGraphBuilder; wszPath: UnicodeString): HRESULT;
  function LoadGraphFile(pGraph: IGraphBuilder; const wszName: UnicodeString): HRESULT;
// milenko end

  // Added by Michael. Used to Detect installed DirectX Version. (Source from getdxver.cpp)
  function GetDXVersion(var pdwDirectXVersion :  DWORD; out strDirectXVersion : String) : HResult;

  // sb, lee start 2014-08-15
type
  TSquareFrameSize = (
    SF_601_NTSC_4x3,
    SF_601_NTSC_16x9,
    SF_DV_NTSC_4x3,
    SF_DV_NTSC_16x9,
    SF_601_DV_PAL_4x3,
    SF_601_DV_PAL_16x9,
    SF_720,
    SF_1080,
    SF_2K,
    SF_4K
    );

  TSquareFrameFormat = record
    FrameSize: TSquareFrameSize;
    Width: Word;
    Height: Word;
  end;

const
  SquareFrameSizeNames: array[SF_601_NTSC_4x3..SF_4K] of String = (
    '601-NTSC 4:3',
    '601-NTSC 16:9 Anamorphic',
    'DV-NTSC 4:3',
    'DV-NTSC 16:9 Anamorphic',
    '601/DV-PAL 4:3',
    '601/DV-PAL 16:9 Anamorphic',
    '720i/p high definition',
    '1080i/p high definition',
    '2K',
    '4K UHD'
    );

  SquareFrameFormats: array[SF_601_NTSC_4x3..SF_4K] of TSquareFrameFormat = (
    (FrameSize: SF_601_NTSC_4x3; Width: 720; Height: 547),
    (FrameSize: SF_601_NTSC_16x9; Width: 853; Height: 486),
    (FrameSize: SF_DV_NTSC_4x3; Width: 720; Height: 540),
    (FrameSize: SF_DV_NTSC_16x9; Width: 853; Height: 480),
    (FrameSize: SF_601_DV_PAL_4x3; Width: 768; Height: 576),
    (FrameSize: SF_601_DV_PAL_16x9; Width: 1024; Height: 576),
    (FrameSize: SF_720; Width: 1280; Height: 720),
    (FrameSize: SF_1080; Width: 1920; Height: 1080),
    (FrameSize: SF_2K; Width: 2048; Height: 858),
    (FrameSize: SF_4K; Width: 3840; Height: 2160)
    );


  // 최대공약수 greatest common divisor
  function GetGCD(AX, AY: Integer): Integer;
  // 최소공배수 Lowest common denominator
  function GetLCD(AX, AY: Integer): Integer;

  // 종횡비 (SAR, PAR)
  function GetAspectRatio(AWidth, AHeight: DWORD): Single;
  procedure CalcAspectRatio(AWidth, AHeight: DWORD; var AX, AY: DWORD; var ARatio: Single);

  // 픽셀 종횡비 (PAR)
  function GetPixelAspectRatio(AFrameX, AFrameY, ADisplayX, ADisplayY: DWORD): Single;

  // 2012-09-15 SBS 미디어넷 추가
  // Sony XDCAM MXF의 실제 시작 프레임의 미디어타임 얻어오기
  function GetSonyXDCAMStartMediaTime(AFileName: WideString; var AStartPos, ADuration: TReferenceTime; var AFrameRate: Double): HResult;
  procedure YUY2ToRGB24(const AWidth, AHeight: Integer; AYUY2Buf, ARGB24Buf: Pointer);
  procedure NV12ToRGB24(const AWidth, AHeight: Integer; ANV12Buf, ARGB24Buf: Pointer);

  // 2015-03-04 채널 A 추가
  // Bitmap의 Region 구함
  function BitmapToRegion(ABitmap: TBitmap; ATransparentColor: TColor = clBlack;
                          ARedTol: Byte = 1; AGreenTol: Byte = 1; ABlueTol: Byte = 1): HRGN;

  // 2015-12-03
  procedure FillWord(var X; Count: Integer; Value: Word); register;
  procedure FillDWORD(var X; Count: Integer; Value: DWORD); register;
  procedure FillDouble(var X; Count: Integer; Value: Double); register; // 64bit는 오류 있음
  // sb, lee end

type
  // DirectShow Exception class
  EDirectShowException = class(Exception)
    ErrorCode: Integer;
  end;

  EWMToolException = class(Exception)
    ErrorCode: Integer;
  end;

// *****************************************************************************
//  TSysDevEnum
// *****************************************************************************
  {@exclude}
  PFilCatNode = ^TFilCatNode;
  {@exclude}
  TFilCatNode = record
    FriendlyName : Shortstring;
    CLSID        : TGUID;
  end;

  { Usefull class to enumerate availables filters.
    See "Filter Enumerator" sample. }
  TSysDevEnum = class
  private
    FGUID       : TGUID;
    FCategories : TList;
    FFilters    : TList;
    ACategory   : PFilCatNode;
    procedure   GetCat(catlist: TList; CatGUID: TGUID);
    function    GetCountCategories: integer;
    function    GetCountFilters: integer;
    function    GetCategory(item: integer): TFilCatNode;
    function    GetFilter(item: integer): TFilCatNode;
  public
    { Select the main category by GUID. For example CLSID_VideoCompressorCategory
      to enumerate Video Compressors. }
    procedure SelectGUIDCategory(GUID: TGUID);
    { Select the main category by Index. }
    procedure SelectIndexCategory(index: integer);
    { Call CountCategories to retrieve categories count.}
    property CountCategories: integer read GetCountCategories;
    { Call CountFilters to retrieve the number of Filte within a Category. }
    property CountFilters: integer read GetCountFilters;
    { Call Categories to read Category Name and GUID. }
    property Categories[item: integer]: TFilCatNode read GetCategory;
    { Call Filters to read Filter Name and GUID. }
    property Filters[item: integer]: TFilCatNode read GetFilter;
    { Find filter index by FriendlyName; -1, if not found }
    function FilterIndexOfFriendlyName(const FriendlyName: string): Integer;
    { Call GetBaseFilter to retrieve the IBaseFilter interface corresponding to index. }
    function GetBaseFilter(index: integer): IBaseFilter; overload;
    { Call GetBaseFilter to retrieve the IBaseFilter interface corresponding to GUID. }
    function GetBaseFilter(GUID: TGUID): IBaseFilter; overload;
    { Call GetMoniker to retrieve the IMoniker interface corresponding to index.
      This interface can be used to store a filter with the @link(TBaseFiter) class. }
    function GetMoniker(index: integer): IMoniker;
    { constructor }
    constructor Create; overload;
    { constructor. Create the class and initialize the main category with the GUID. }
    constructor Create(guid: TGUID); overload;
    { destructor }
    destructor Destroy; override;
  end;

// sb, lee start 2014-08-15
// *****************************************************************************
//  TMixerDevEnum
// *****************************************************************************
type
  PMixerInfo = ^TMixerInfo;
	TMixerInfo = record
    ManufactureID: WORD;
    ProductID: WORD;
    DriverVersion: MMVERSION;
    ProductName: ShortString;
    SupportBits: DWORD;
    DestinationsCount: DWORD;
	end;

  TMixerDevEnum = class
  private
    FMixerInfos: TList;
    function GetCount: Integer;
    function GetMixerInfo(Item: Integer): PMixerInfo;
    procedure SetMixerInfoList(MixerInfoList: TList);
  public
    Constructor Create; overload;
    destructor Destroy; override;

    property Count: Integer read GetCount;
    property Items[Item: Integer]: PMixerInfo read GetMixerInfo;
  end;

// *****************************************************************************
//  TWaveInDevEnum
// *****************************************************************************
type
  PWaveInInfo = ^TWaveInInfo;
	TWaveInInfo = record
    ManufactureID: WORD;
    ProductID: WORD;
    DriverVersion: MMVERSION;
    ProductName: ShortString;
    SupportFormat: DWORD;
    Channels: Word;
    Reserved1: Word;
	end;

  TWaveInDevEnum = class
  private
    FWaveInInfos: TList;
    function GetCount: Integer;
    function GetWaveInInfo(Item: Integer): PWaveInInfo;
    procedure SetWaveInInfoList(WaveInInfoList: TList);
  public
    Constructor Create; overload;
    destructor Destroy; override;

    property Count: Integer read GetCount;
    property Items[Item: Integer]: PWaveInInfo read GetWaveInInfo;
  end;
// sb, lee end

// *****************************************************************************
//  TFilterList
// *****************************************************************************

  { This class can enumerate all filters in a FilterGraph. }
  TFilterList = class(TInterfaceList)
  private
    Graph : IFilterGraph;
    function  GetFilter(Index: Integer): IBaseFilter;
    procedure PutFilter(Index: Integer; Item: IBaseFilter);
    function  GetFilterInfo(index: integer): TFilterInfo;
  public
    { Create a list based on a FilterGraph. }
    constructor Create(FilterGraph: IFilterGraph); overload;
    { Destructor. }
    destructor Destroy; override;
    { Update the list. }
    procedure Update;
    { Reload the list from another FilterGraph.}
    procedure Assign(FilterGraph: IFilterGraph);
    { Call First to obtain the first interface in the list. }
    function First: IBaseFilter;
    { Call IndexOf to obtain the index of an interface. }
    function IndexOf(Item: IBaseFilter): Integer;
    { Call Add to add an interface to the list. }
    function Add(Item: IBaseFilter): Integer;
    { Call Insert to insert an interface into the list. Item is the interface to
      insert, and Index indicates the position (zero-offset) where the interface
      should be added. }
    procedure Insert(Index: Integer; Item: IBaseFilter);
    { Call Last to obtain the last interface in the list. }
    function Last: IBaseFilter;
    { Call Remove to remove an interface from the list. Remove returns the index
      of the removed interface, or ? if the interface was not found. }
    function Remove(Item: IBaseFilter): Integer;
    { Use Items to directly access an interface in the list. Index identifies each
      interface by its position in the list. }
    property Items[Index: Integer]: IBaseFilter read GetFilter write PutFilter; default;
    { call FilterInfo to retrieve the Filer name and his FilterGraph. }
    property FilterInfo[Index: Integer] : TFilterInfo read GetFilterInfo;
  end;

//******************************************************************************
//  TPinList
//******************************************************************************

  {Helper class to enumerate pins on a filter. }
  TPinList = class(TInterfaceList)
  private
    Filter: IBaseFilter;
    function  GetPin(Index: Integer): IPin;
    procedure PutPin(Index: Integer; Item: IPin);
    function  GetPinInfo(index: integer): TPinInfo;
    function GetConnected(Index: Integer): boolean;
  public
    { Create a Pin list from the IBaseFilter interface. }
    constructor Create(BaseFilter: IBaseFilter); overload;
    { Destructor. }
    destructor Destroy; override;
    { Update the Pin list. }
    procedure Update;
    { Load a Pin list from the IBaseFilter Interface. }
    procedure Assign(BaseFilter: IBaseFilter);
    { Return the First Pin from in the list. }
    function First: IPin;
    { Return the index of Pin in the list. }
    function IndexOf(Item: IPin): Integer;
    { Add A Pin to the list. }
    function Add(Item: IPin): Integer;
    { Insert a pin at the given position. }
    procedure Insert(Index: Integer; Item: IPin);
    { Return the last pin in the list. }
    function Last: IPin;
    { Remove a pin from the lis. }
    function Remove(Item: IPin): Integer;
    { Return the the pin interface at the defined position. }
    property Items[Index: Integer]: IPin read GetPin write PutPin; default;
    { Retrieve informations on a pin. }
    property PinInfo[Index: Integer]: TPinInfo read GetPinInfo;
    property Connected[Index: Integer]: boolean read GetConnected;
  end;

// *****************************************************************************
//  TMediaType
// *****************************************************************************

  { Uses TMediaType to configure media types. This class have a special property editor.
    See @link(TSampleGrabber)}
  TMediaType = class(TPersistent)
  private
    function GetMajorType: TGUID;
    procedure SetMajorType(MT: TGUID);
    function GetSubType: TGUID;
    procedure SetSubType(ST: TGUID);
    procedure SetFormatType(const GUID: TGUID);
    function GetFormatType: TGUID;
    procedure ReadData(Stream: TStream);
    procedure WriteData(Stream: TStream);
  protected
    { @exclude}
    procedure DefineProperties(Filer: TFiler); override;
  public
    { Local copy of the Media Type. }
    AMMediaType: PAMMediaType;
    { Destructor method. }
    destructor Destroy; override;
    { Constructor method. }
    constructor Create; overload;
    { Constructor method. Initialised with majortype. }
    constructor Create(majortype: TGUID); overload;
    { Constructor method. Initialised with another media type. }
    constructor Create(mediatype: PAMMediaType); overload;
    { Constructor method. Initialised with another TMediaType}
    constructor Create(MTClass: TMediaType); overload;
    { Copy from another TMediaType. }
    procedure Assign(Source: TPersistent); override;
    { Copy from another PAM_MEDIA_TYPE. }
    procedure Read(mediatype: PAMMediaType);
    { Tests for equality between TMediaType objects.<br>
      <b>rt:</b> Reference to the TMediaType object to compare.<br>
      Returns TRUE if rt is equal to this object. Otherwise, returns FALSE. }
    function Equal(MTClass: TMediaType): boolean; overload;
    { Tests for inequality between TMediaType objects.<br>
      <b>rt:</b> Reference to the TMediaType object to compare.<br>
      Returns TRUE if rt is not equal to this object. Otherwise, returns FALSE. }
    function NotEqual(MTClass: TMediaType): boolean; overload;
    { The IsValid method determines whether a major type has been assigned to this object.
      Returns TRUE if a major type has been assigned to this object. Otherwise, returns FALSE.
      By default, TMediaType objects are initialized with a major type of GUID_NULL.
      Call this method to determine whether the object has been correctly initialized.}
    function IsValid: boolean;
    { The IsFixedSize method determines if the samples have a fixed size or a variable size.
      Returns the value of the bFixedSizeSamples member.}
    function IsFixedSize: boolean;
    { The IsTemporalCompressed method determines if the stream uses temporal compression.
      Returns the value of the bTemporalCompression member. }
    function IsTemporalCompressed: boolean;
    { The GetSampleSize method retrieves the sample size.
      If the sample size is fixed, returns the sample size in bytes. Otherwise,
      returns zero. }
    function GetSampleSize: ULONG;
    { The SetSampleSize method specifies a fixed sample size, or specifies that
      samples have a variable size. If value of sz is zero, the media type uses
      variable sample sizes. Otherwise, the sample size is fixed at sz bytes. }
    procedure SetSampleSize(SZ: ULONG);
    { The SetVariableSize method specifies that samples do not have a fixed size.
      This method sets the bFixedSizeSamples member to FALSE. Subsequent calls to the TMediaType.GetSampleSize method return zero. }
    procedure SetVariableSize;
    { The SetTemporalCompression method specifies whether samples are compressed
      using temporal (interframe) compression. }
    procedure SetTemporalCompression(bCompressed: boolean);
    { read/write pointer to format - can't change length without
      calling SetFormat, AllocFormatBuffer or ReallocFormatBuffer}
    function Format: pointer;
    { The FormatLength method retrieves the length of the format block. }
    function FormatLength: ULONG;
    { The SetFormat method specifies the format block.<br>
      <b>pFormat:</b> Pointer to a block of memory that contains the format block.<br>
      <b>length:</b> Length of the format block, in bytes. }
    function SetFormat(pFormat: pointer; length: ULONG): boolean;
    { The ResetFormatBuffer method deletes the format block. }
    procedure ResetFormatBuffer;
    { The AllocFormatBuffer method allocates memory for the format block.<br>
      <b>length:</b> Size required for the format block, in bytes.<br>
      Returns a pointer to the new block if successful. Otherwise, returns nil.<br>
      If the method successfully allocates a new format block, it frees the existing
      format block. If the allocation fails, the method leaves the existing format block. }
    function AllocFormatBuffer(length: ULONG): pointer;
    { The ReallocFormatBuffer method reallocates the format block to a new size.<br>
      <b>length:</b> New size required for the format block, in bytes. Must be greater
      than zero.<br>
      Returns a pointer to the new block if successful. Otherwise, returns either
      a pointer to the old format block, or nil.
      This method allocates a new format block. It copies as much of the existing
      format block as possible into the new format block. If the new block is
      smaller than the existing block, the existing format block is truncated.
      If the new block is larger, the contents of the additional space are undefined.
      They are not explicitly set to zero. }
    function ReallocFormatBuffer(length: ULONG): pointer;
    { The InitMediaType method initializes the media type.
      This method zeroes the object's memory, sets the fixed-sample-size property
      to TRUE, and sets the sample size to 1. }
    procedure InitMediaType;
    { The MatchesPartial method determines if this media type matches a partially
      specified media type. The media type specified by ppartial can have a value
      of GUID_NULL for the major type, subtype, or format type. Any members with
      GUID_NULL values are not tested. (In effect, GUID_NULL acts as a wildcard.)
      Members with values other than GUID_NULL must match for the media type to match.}
    function MatchesPartial(ppartial: TMediaType): boolean;
    { The IsPartiallySpecified method determines if the media type is partially
      defined. A media type is partial if the major type, subtype, or format type
      is GUID_NULL. The IPin.Connect method can accept partial media types.
      The implementation does not actually test the subtype. If there is a specified
      format type, the media type is not considered partial, even if the subtype is GUID_NULL. }
    function IsPartiallySpecified: boolean;
    { Set or retrieve the MajorType GUID. }
    property MajorType: TGUID read GetMajorType write SetMajorType;
    { Set or retrieve the SubType GUID. }
    property SubType: TGUID read GetSubType write SetSubType;
    { Set or retrieve the FormatType GUID. }
    property FormatType: TGUID read GetFormatType write SetFormatType;
  end;

// *****************************************************************************
//  TEnumMediaType
// *****************************************************************************

  { This class can retrieve all media types from a pin, a file or an IEnumMediaTypes interface. }
  TEnumMediaType = class(TObject)
  private
    FList      : TList;
    function   GetItem(Index: Integer): TMediaType;
    procedure  SetItem(Index: Integer; Item: TMediaType);
    function   GetMediaDescription(Index: Integer): string;
    function   GetCount: integer;
  public
    { Constructor method.}
    constructor Create; overload;
    { Constructor method enumerating all media types on a pin. }
    constructor Create(Pin: IPin); overload;
    { Constructor method enumerating media types provided by a IEnumMediaType interface. }
    constructor Create(EnumMT: IEnumMediaTypes); overload;
    { Constructor method enumerating all media types availables in a media file.
      Support WMF files. }
    constructor Create(FileName: TFileName); overload;
    { Destructor method. }
    destructor  Destroy; override;
    { Enumerate all media types on a pin.}
    procedure   Assign(Pin: IPin); overload;
    { Enumerate media types provided by a IEnumMediaType interface. }
    procedure   Assign(EnumMT: IEnumMediaTypes); overload;
    { Enumerate all media types availables in a media file. Support WMF files. }
    procedure   Assign(FileName: TFileName); overload;
    { Add a media type to the list. }
    function    Add(Item: TMediaType): Integer;
    { Clear the list. }
    procedure   Clear;
    { Remove a media type from the list. }
    procedure   Delete(Index: Integer);
    { Retrieve a mediaa type. }
    property    Items[Index: Integer]: TMediaType read GetItem write SetItem;
    { Return a string describing the media type. }
    property    MediaDescription[Index: Integer]: string read GetMediaDescription;
    { Number of items in the list. }
    property    Count: integer read GetCount;
  end;

// *****************************************************************************
//  TPersistentMemory
// *****************************************************************************

  { For internal use. This class is designed to store a custom memory stream with
    a form. It is the ancestor of @link(TBaseFilter).}
  TPersistentMemory = class(TPersistent)
    private
      FData: pointer;
      FDataLength: Cardinal;
      procedure ReadData(Stream: TStream);
      procedure WriteData(Stream: TStream);
      function Equal(Memory: TPersistentMemory): boolean;
      procedure AllocateMemory(ALength: Cardinal);
    protected
      { @exclude }
      procedure AssignTo(Dest: TPersistent); override;
      { @exclude }
      procedure DefineProperties(Filer: TFiler); override;
    public
      { Set/Get the buffer length. }
      property DataLength: Cardinal read FDataLength write AllocateMemory;
      { Pointer to buffer. }
      property Data: Pointer read FData;
      { Constructor }
      constructor Create; virtual;
      { Destructor }
      destructor Destroy; override;
      { Call Assign to copy the properties or other attributes of one object from another. }
      procedure Assign(Source: TPersistent); override;
  end;

// *****************************************************************************
//  TBaseFilter
// *****************************************************************************

  { This class can store a custom filter as a moniker within the dfm file. }
  TBaseFilter = class(TPersistentMemory)
  private
    procedure SetMoniker(Moniker: IMoniker);
    function GetMoniker: IMoniker;
  public
    { Set or retrieve the moniker interface.}
    property Moniker: IMoniker read GetMoniker write SetMoniker;
    { Read a property bag. For example you can read the GUID identifier (PropertyBag('CLSID'))}
    {$IFDEF FPC}
    // martin begin
    function PropertyBag(Name: UnicodeString): Variant;
    // martin end
    {$ELSE}
    function PropertyBag(Name: UnicodeString): OleVariant;
    {$ENDIF}
    {Return the IBaseFilter interface corresponding to filter.}
    function CreateFilter: IBaseFilter;
  end;

type
  TPListFreeItemNotify = procedure(Value: Pointer) of object;

  TPointerList = class(TObject)
  private
    FOnFreeItem: TPListFreeItemNotify;
    Items: TList;
  protected
    function GetPointer(Index: Integer): Pointer;
    function GetCount: Integer;
  public
    constructor Create;
    destructor Destroy; override;
    procedure Clear;
    procedure Add(Value: Pointer);
    property Count: Integer read GetCount;
    property Pointer[Index: Integer]: Pointer read GetPointer; default;
    property OnFreeItem: TPListFreeItemNotify read FOnFreeItem write FOnFreeItem;
  end;

// *****************************************************************************
//  DxDiag.h
// *****************************************************************************

const
  // This identifier is passed to IDxDiagProvider::Initialize in order to ensure that an
  // application was built against the correct header files. This number is
  // incremented whenever a header (or other) change would require applications
  // to be rebuilt. If the version doesn't match, IDxDiagProvider::Initialize will fail.
  // (The number itself has no meaning.)
  DXDIAG_DX9_SDK_VERSION       = 111;

 (****************************************************************************
  *
  * DxDiag Errors
  *
  ****************************************************************************)
  DXDIAG_E_INSUFFICIENT_BUFFER = HResult($8007007A);

 (****************************************************************************
  *
  * DxDiag CLSIDs
  *
  ****************************************************************************)
  CLSID_DxDiagProvider         : TGUID = '{A65B8071-3BFE-4213-9A5B-491DA4461CA7}';

 (****************************************************************************
  *
  * DxDiag Interface IIDs
  *
  ****************************************************************************)
  IID_IDxDiagProvider          : TGUID = '{9C6B4CB0-23F8-49CC-A3ED-45A55000A6D2}';
  IID_IDxDiagContainer         : TGUID = '{7D0F462F-4064-4862-BC7F-933E5058C10F}';

Type
 (****************************************************************************
  *
  * DxDiag Structures
  *
  ****************************************************************************)

  PDXDIAG_INIT_PARAMS = ^TDxDiagInitParams;
  _DXDIAG_INIT_PARAMS = record
    dwSize                : DWORD;   // Size of this structure.
    dwDxDiagHeaderVersion : DWORD;   // Pass in DXDIAG_DX9_SDK_VERSION.  This verifies
                                     // the header and dll are correctly matched.
    bAllowWHQLChecks      : Boolean; // If true, allow dxdiag to check if drivers are
                                     // digital signed as logo'd by WHQL which may
                                     // connect via internet to update WHQL certificates.
    pReserved             : Pointer; // Reserved. Must be NULL.
  End;

  {$EXTERNALSYM _DXDIAG_INIT_PARAMS}
  DXDIAG_INIT_PARAMS = _DXDIAG_INIT_PARAMS;
  {$EXTERNALSYM DXDIAG_INIT_PARAMS}
  TDxDiagInitParams = _DXDIAG_INIT_PARAMS;

 (****************************************************************************
  *
  * DxDiag Application Interfaces
  *
  ****************************************************************************)

  IDxDiagProvider  = interface;
  IDxDiagContainer = interface;

  IDxDiagProvider = interface(IUnknown)
    ['{9C6B4CB0-23F8-49CC-A3ED-45A55000A6D2}']
    // *** IDxDiagProvider methods *** //
    function Initialize(pParams : PDXDIAG_INIT_PARAMS): HResult; stdcall;
    function GetRootContainer(Out ppInstance : IDxDiagContainer): HResult; stdcall;
  End;

  IDxDiagContainer = interface(IUnknown)
    ['{7D0F462F-4064-4862-BC7F-933E5058C10F}']
    // *** IDxDiagContainer methods *** //
    function GetNumberOfChildContainers(Out pdwCount : dword) : HResult; stdcall;
    function EnumChildContainerNames(dwIndex : dword; pwszContainer : PWideChar; cchContainer : DWord) : HResult; stdcall;
    function GetChildContainer(pwszContainer : PWideChar; Out ppInstance : IDxDiagContainer) : Hresult; stdcall;
    function GetNumberOfProps(Out pdwCount : dword) : HResult; stdcall;
    function EnumPropNames(dwIndex : dword; pwszPropName : PWideChar; cchPropName : dword) : HResult; stdcall;
    function GetProp(pwszPropName : PWideChar; Out pvarProp : OleVariant) : HResult; stdcall;
  End;

// milenko start DMO TMediaBuffer implementation
  TMediaBuffer = class(TObject, IMediaBuffer, IUnKnown)
  private
    FRefCount: integer;
    FLength: DWORD;
    FMaxLength: DWORD;
    FData: PByte;
  public
    constructor Create(MaxLen: DWORD);
    destructor Destroy; override;
    class function CreateBuffer(MaxLen: DWORD; const IID: TGUID; out Obj): HRESULT;
    // IUnknown
    function QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
    function _AddRef: Integer; stdcall;
    function _Release: Integer; stdcall;
    // IMediaBuffer methods
    function SetLength(cbLength: DWORD): HResult; stdcall;
    function GetMaxLength(out pcbMaxLength: DWORD): HResult; stdcall;
    function GetBufferAndLength(out ppBuffer: PByte; // not filled if NULL
                                out pcbLength: DWORD    // not filled if NULL
                                ): HResult; stdcall;
  end;
// milenko end

// milenko start wxutil implementation
const
  RESOLUTION = DWORD(1);                  // High resolution timer
  ADVISE_CACHE = integer(4);              // Default cache size

  MILLISECONDS = LONGLONG(1000);         // 10 ^ 3
  NANOSECONDS_ = LONGLONG(1000000000);    // 10 ^ 9
  UNITS = LONGLONG(NANOSECONDS_ div 100); // 10 ^ 7

  TimeZero = LONGLONG(0);

type
  DWORDLONG = LONGLONG;  // Should be unsigned Int64 !!!
  {$EXTERNALSYM DWORDLONG}
  ULONGLONG = DWORDLONG; // Should be unsigned Int64 !!!
  {$EXTERNALSYM ULONGLONG}

  function UInt32x32To64(a, b: DWORD): ULONGLONG;
  {$EXTERNALSYM UInt32x32To64}
  function Int32x32To64(a, b: integer): Int64;
  {$EXTERNALSYM Int32x32To64}
  function Int64x32Div32(a: LONGLONG; b, c, d: LongInt): LONGLONG;
  {$EXTERNALSYM Int64x32Div32}
  function HRESULT_FROM_WIN32(x: DWORD): HRESULT;
  function MILLISECONDS_TO_100NS_UNITS(Ms: LONGLONG): LONGLONG;

  function llMulDiv(a, b, c, d: LONGLONG): LONGLONG;
  function AmGetLastErrorToHResult: HRESULT;
  function IsEqualObject(pFirst, pSecond: IUnknown): Boolean;
// milenko end

// milenko start namedguid implementation
const
  IID_IDirectDrawKernel       : TGUID = '{8D56C120-6A08-11D0-9B06-00A0C903A3B8}';
  IID_IDirectDrawSurfaceKernel: TGUID = '{60755DA0-6A40-11D0-9B06-00A0C903A3B8}';

  function GetGUIDString(GUID: TGUID): String;
// milenko end

// sb, lee start 2016-08-10
  function GetMediaSubTypeName(SubType: TGUID): String;
// sb, lee end

// milenko start (usefull functions to get linear amplification)
  function GetBasicAudioVolume(Value : integer) : integer;
  function SetBasicAudioVolume(Value : integer) : integer;
  function GetBasicAudioPan(Value : integer) : integer;
  function SetBasicAudioPan(Value : integer) : integer;
// milenko end

// milenok start (yet another delphi5 compatibility ...)
{$IFDEF VER130}
  function GUIDToString(const GUID: TGUID): string;
  function StringToGUID(const S: string): TGUID;
  function EnsureRange(const AValue, AMin, AMax: Integer): Integer;
{$ENDIF}
// milenko end

{$IFNDEF COMPILER6_UP}
  procedure Set8087CW(NewCW: Word);
  // martin begin - asm ref 15,32 bit is not supported with 64bit fpc compiler
  {$IFNDEF FPC}
  function Get8087CW: Word;
  {$ENDIF}
  // martin end
{$ENDIF}

// previously TMPEGHeaderBitsWrapper
  function MPEGHeaderBitsGetSectionLength(Header: PMPEGHeaderBits) : Word;
  function MPEGHeaderBitsGetReserved(Header: PMPEGHeaderBits): WORD;
  function MPEGHeaderBitsGetPrivateIndicator(Header: PMPEGHeaderBits): WORD;
  function MPEGHeaderBitsGetSectionSyntaxIndicator(Header: PMPEGHeaderBits): WORD;
  procedure MPEGHeaderBitsSetSectionLength(Header: PMPEGHeaderBits; AValue: WORD);
  procedure MPEGHeaderBitsSetReserved(Header: PMPEGHeaderBits; AValue: WORD);
  procedure MPEGHeaderBitsSetPrivateIndicator(Header: PMPEGHeaderBits; AValue: WORD);
  procedure MPEGHeaderBitsSetSectionSyntaxIndicator(Header: PMPEGHeaderBits; AValue: WORD);

// previously TPIDBitsWrapper
  function PIDBitsGetReserved(PIDBits: PPIDBits): WORD;
  function PIDBitsGetProgramId(PIDBits: PPIDBits): WORD;
  procedure PIDBitsSetReserved(PIDBits: PPIDBits; AValue: WORD);
  procedure PIDBitsSetProgramId(PIDBits: PPIDBits; AValue: WORD);

// previously TPIDBitsWrapper
  function MPEGHeaderVersionBitsGetCurrentNextIndicator(MPEGHeaderVersionBits: PMPEGHeaderVersionBits): Byte;
  function MPEGHeaderVersionBitsGetVersionNumber(MPEGHeaderVersionBits: PMPEGHeaderVersionBits): Byte;
  function MPEGHeaderVersionBitsGetReserved(MPEGHeaderVersionBits: PMPEGHeaderVersionBits): Byte;
  procedure MPEGHeaderVersionBitsSetCurrentNextIndicator(MPEGHeaderVersionBits: PMPEGHeaderVersionBits; AValue: Byte);
  procedure MPEGHeaderVersionBitsSetVersionNumber(MPEGHeaderVersionBits: PMPEGHeaderVersionBits; AValue: Byte);
  procedure MPEGHeaderVersionBitsSetReserved(MPEGHeaderVersionBits: PMPEGHeaderVersionBits; AValue: Byte);

implementation
uses
  DirectSound, Math, ComObj, Registry, WMTools;
{$IFNDEF COMPILER6_UP}
var
  Default8087CW: Word = $1372;

  procedure Set8087CW(NewCW: Word);
  begin
    Default8087CW := NewCW;
    asm
      FNCLEX
      FLDCW Default8087CW
    end;
  end;

// martin begin - asm ref 15,32 bit is not supported with 64bit fpc compiler
{$IFNDEF FPC}
  function Get8087CW: Word;
  asm
    PUSH   0
    FNSTCW [ESP].Word
    POP    EAX
  end;
{$ENDIF}
// martin end


{$ENDIF}

// martin begin - added missing FPC activex implementations
{$IFDEF FPC}
  function FindVarData(const V: Variant): PVarData;
  begin
    Result := @TVarData(V);
    while Result.VType = varByRef or varVariant do
      Result := PVarData(Result.VPointer);
  end;

  function VarIsType(const V: Variant; AVarType: TVarType): Boolean;
  begin
    Result := FindVarData(V)^.VType = AVarType;
  end;
{$ENDIF}
// martin end

  function ProfileFromGUID(const GUID: TGUID): TWMProfiles8;
  begin
    for result := low(TWMProfiles8) to high(TWMProfiles8) do
      if IsEqualGUID(GUID, WMProfiles8[result]) then Exit;
    Result := TWMProfiles8(-1);
  end;

 //----------------------------------------------------------------------------
 // Retrieve the Size needed to store a bitmat
 //----------------------------------------------------------------------------
  function GetBitmapSize(Header: PBitmapInfoHeader): DWORD;
  var
    width, height: DWORD;
  begin
    width := DWORD(Header.biWidth) * DWORD(Header.biBitCount);
    height := Abs(Header.biHeight);
    result := (((width + 31) and not 31) shr 3) * height;
  end;


// This is called if the header has a 16 bit colour depth and needs to work
// out the detailed type from the bit fields (either RGB 565 or RGB 555)

function GetTrueColorType(bmiHeader: PBitmapInfoHeader): TGUID; stdcall;
var
  bmInfo: PBitmapInfo;
begin
  bmInfo := PBitmapInfo(bmiHeader);
  ASSERT(bmiHeader.biBitCount = 16);

  // If its BI_RGB then it's RGB 555 by default
  if (bmiHeader.biCompression = BI_RGB) then
  begin
    Result := MEDIASUBTYPE_RGB555;
    Exit;
  end;

  if CompareMem(@bmInfo.bmiColors, @bits555, SizeOf(bits555)) then
    Result := MEDIASUBTYPE_RGB555 else
    if CompareMem(@bmInfo.bmiColors, @bits565, SizeOf(bits565)) then
      Result := MEDIASUBTYPE_RGB565 else
      Result := GUID_NULL;
end;

// Given a BITMAPINFOHEADER structure this returns the GUID sub type that is
// used to describe it in format negotiations. For example a video codec fills
// in the format block with a VIDEOINFO structure, it also fills in the major
// type with MEDIATYPE_VIDEO and the subtype with a GUID that matches the bit
// count, for example if it is an eight bit image then MEDIASUBTYPE_RGB8

function GetBitmapSubtype(bmiHeader: PBitmapInfoHeader): TGUID; stdcall;
begin
  ASSERT(bmiHeader <> nil);
  // If it's not RGB then create a GUID from the compression type
  if (bmiHeader.biCompression <> BI_RGB) then
    if (bmiHeader.biCompression <> BI_BITFIELDS) then
    begin
      Result := FourCCMap(bmiHeader.biCompression);
      Exit;
    end;

  // Map the RGB DIB bit depth to a image GUID
  case (bmiHeader.biBitCount) of
    1  :   result := MEDIASUBTYPE_RGB1;
    4  :   result := MEDIASUBTYPE_RGB4;
    8  :   result := MEDIASUBTYPE_RGB8;
    16 :   result := GetTrueColorType(bmiHeader);
    24 :   result := MEDIASUBTYPE_RGB24;
    32 :   result := MEDIASUBTYPE_RGB32;
  else
    result := GUID_NULL;
  end;

end;

 //----------------------------------------------------------------------------
 // Frees an object reference and replaces the reference with Nil.
 //----------------------------------------------------------------------------
  procedure FreeAndNil(var Obj);
  var
    Temp: TObject;
  begin
    Temp := TObject(Obj);
    Pointer(Obj) := nil;
    Temp.Free;
  end;

  //----------------------------------------------------------------------------
  // Enable Graphedit to connect with your filter graph
  //----------------------------------------------------------------------------
  function AddGraphToRot(Graph: IFilterGraph; out ID: integer): HRESULT;
  var
    Moniker: IMoniker;
    ROT    : IRunningObjectTable;
    wsz    : UnicodeString;
    // martin begin
    {$IFDEF FPC}
    lwID   : DWORD;
    {$ENDIF}
    // martin end
  begin
    result := GetRunningObjectTable(0, ROT);
    if (result <> S_OK) then exit;
    wsz := format('FilterGraph %p pid %x',[pointer(graph),GetCurrentProcessId()]);
    result  := CreateItemMoniker('!', PWideChar(wsz), Moniker);
    if (result <> S_OK) then exit;
    {$IFDEF FPC}
    // martin begin - fpc qnat a uint (DWORD) as ID
    result  := ROT.Register(0, Graph, Moniker, lwID);
    ID := Integer(lwID);
    // martin end
    {$ELSE}
    result  := ROT.Register(0, Graph, Moniker, ID);
    {$ENDIF}
    Moniker := nil;
  end;

  //----------------------------------------------------------------------------
  // Disable Graphedit to connect with your filter graph
  //----------------------------------------------------------------------------
  function RemoveGraphFromRot(ID: integer): HRESULT;
  var ROT: IRunningObjectTable;
  begin
    result := GetRunningObjectTable(0, ROT);
    if (result <> S_OK) then exit;
    result := ROT.Revoke(ID);
    ROT := nil;
  end;

  function IntToTimeCode(x : LongInt): TWMDVDTimecode;
  begin
    Result.Hours1        := (x and $F0000000) shr 28;
    Result.Hours10       := (x and $0F000000) shr 24;
    Result.Minutes1      := (x and $00F00000) shr 20;
    Result.Minutes10     := (x and $000F0000) shr 16;
    Result.Seconds1      := (x and $0000F000) shr 12;
    Result.Seconds10     := (x and $00000F00) shr 08;
    Result.Frames1       := (x and $000000F0) shr 04;
    Result.Frames10      := (x and $0000000C) shr 02;
    Result.FrameRateCode := (x and $00000003) shr 00;
  end;

  function  GetEventCodeDef(code: longint): string;
  begin
    case code of
      EC_ACTIVATE                  : result:= 'EC_ACTIVATE - A video window is being activated or deactivated.';
      EC_BUFFERING_DATA            : result:= 'EC_BUFFERING_DATA - The graph is buffering data, or has stopped buffering data.';
      EC_CLOCK_CHANGED             : result:= 'EC_CLOCK_CHANGED - The reference clock has changed.';
      EC_COMPLETE                  : result:= 'EC_COMPLETE - All data from a particular stream has been rendered.';
      EC_DEVICE_LOST               : result:= 'EC_DEVICE_LOST - A Plug and Play device was removed or has become available again.';
      EC_DISPLAY_CHANGED           : result:= 'EC_DISPLAY_CHANGED - The display mode has changed.';
      EC_END_OF_SEGMENT            : result:= 'EC_END_OF_SEGMENT - The end of a segment has been reached.';
      EC_ERROR_STILLPLAYING        : result:= 'EC_ERROR_STILLPLAYING - An asynchronous command to run the graph has failed.';
      EC_ERRORABORT                : result:= 'EC_ERRORABORT - An operation was aborted because of an error.';
      EC_FULLSCREEN_LOST           : result:= 'EC_FULLSCREEN_LOST - The video renderer is switching out of full-screen mode.';
      EC_GRAPH_CHANGED             : result:= 'EC_GRAPH_CHANGED - The filter graph has changed.';
      EC_NEED_RESTART              : result:= 'EC_NEED_RESTART - A filter is requesting that the graph be restarted.';
      EC_NOTIFY_WINDOW             : result:= 'EC_NOTIFY_WINDOW - Notifies a filter of the video renderer''s window.';
      EC_OLE_EVENT                 : result:= 'EC_OLE_EVENT - A filter is passing a text string to the application.';
      EC_OPENING_FILE              : result:= 'EC_OPENING_FILE - The graph is opening a file, or has finished opening a file.';
      EC_PALETTE_CHANGED           : result:= 'EC_PALETTE_CHANGED - The video palette has changed.';
      EC_PAUSED                    : result:= 'EC_PAUSED - A pause request has completed.';
      EC_QUALITY_CHANGE            : result:= 'EC_QUALITY_CHANGE - The graph is dropping samples, for quality control.';
      EC_REPAINT                   : result:= 'EC_REPAINT - A video renderer requires a repaint.';
      EC_SEGMENT_STARTED           : result:= 'EC_SEGMENT_STARTED - A new segment has started.';
      EC_SHUTTING_DOWN             : result:= 'EC_SHUTTING_DOWN - The filter graph is shutting down, prior to being destroyed.';
      EC_SNDDEV_IN_ERROR           : result:= 'EC_SNDDEV_IN_ERROR - An audio device error has occurred on an input pin.';
      EC_SNDDEV_OUT_ERROR          : result:= 'EC_SNDDEV_OUT_ERROR - An audio device error has occurred on an output pin.';
      EC_STARVATION                : result:= 'EC_STARVATION - A filter is not receiving enough data.';
      EC_STEP_COMPLETE             : result:= 'EC_STEP_COMPLETE - A filter performing frame stepping has stepped the specified number of frames.';
      EC_STREAM_CONTROL_STARTED    : result:= 'EC_STREAM_CONTROL_STARTED - A stream-control start command has taken effect.';
      EC_STREAM_CONTROL_STOPPED    : result:= 'EC_STREAM_CONTROL_STOPPED - A stream-control start command has taken effect.';
      EC_STREAM_ERROR_STILLPLAYING : result:= 'EC_STREAM_ERROR_STILLPLAYING - An error has occurred in a stream. The stream is still playing.';
      EC_STREAM_ERROR_STOPPED      : result:= 'EC_STREAM_ERROR_STOPPED - A stream has stopped because of an error.';
      EC_USERABORT                 : result:= 'EC_USERABORT - The user has terminated playback.';
      EC_VIDEO_SIZE_CHANGED        : result:= 'EC_VIDEO_SIZE_CHANGED - The native video size has changed.';
      EC_WINDOW_DESTROYED          : result:= 'EC_WINDOW_DESTROYED - The video renderer was destroyed or removed from the graph.';
      EC_TIMECODE_AVAILABLE        : result:= 'EC_TIMECODE_AVAILABLE- Sent by filter supporting timecode.';
      EC_EXTDEVICE_MODE_CHANGE     : result:= 'EC_EXTDEVICE_MODE_CHANGE - Sent by filter supporting IAMExtDevice.';
      EC_CLOCK_UNSET               : result:= 'EC_CLOCK_UNSET - notify the filter graph to unset the current graph clock.';
      EC_TIME                      : result:= 'EC_TIME - The requested reference time occurred (currently not used).';
      EC_VMR_RENDERDEVICE_SET      : result:= 'EC_VMR_RENDERDEVICE_SET - Identifies the type of rendering mechanism the VMR is using to display video.';

      EC_DVD_ANGLE_CHANGE              : result:= 'EC_DVD_ANGLE_CHANGE - Signals that either the number of available angles changed or that the current angle number changed.';
      EC_DVD_ANGLES_AVAILABLE          : result:= 'EC_DVD_ANGLES_AVAILABLE - Indicates whether an angle block is being played and angle changes can be performed.';
      EC_DVD_AUDIO_STREAM_CHANGE       : result:= 'EC_DVD_AUDIO_STREAM_CHANGE - Signals that the current audio stream number changed for the main title.';
      EC_DVD_BUTTON_AUTO_ACTIVATED     : result:= 'EC_DVD_BUTTON_AUTO_ACTIVATED - Signals that a menu button has been automatically activated per instructions on the disc.';
      EC_DVD_BUTTON_CHANGE             : result:= 'EC_DVD_BUTTON_CHANGE - Signals that either the number of available buttons changed or that the currently selected button number changed.';
      EC_DVD_CHAPTER_AUTOSTOP          : result:= 'EC_DVD_CHAPTER_AUTOSTOP - Indicates that playback stopped as the result of a call to the IDvdControl2::PlayChaptersAutoStop method.';
      EC_DVD_CHAPTER_START             : result:= 'EC_DVD_CHAPTER_START - Signals that the DVD Navigator started playback of a new chapter in the current title.';
      EC_DVD_CMD_START                 : result:= 'EC_DVD_CMD_START - Signals that a particular command has begun.';
      EC_DVD_CMD_END                   : result:= 'EC_DVD_CMD_END - Signals that a particular command has completed.';
      EC_DVD_CURRENT_HMSF_TIME         : result:= 'EC_DVD_CURRENT_HMSF_TIME - Signals the current time in DVD_HMSF_TIMECODE format at the beginning of every VOBU, which occurs every .4 to 1.0 sec.';
      EC_DVD_CURRENT_TIME              : result:= 'EC_DVD_CURRENT_TIME - Signals the beginning of every video object unit (VOBU), a video segment which is 0.4 to 1.0 seconds in length.';
      EC_DVD_DISC_EJECTED              : result:= 'EC_DVD_DISC_EJECTED - Signals that a disc has been ejected from the drive.';
      EC_DVD_DISC_INSERTED             : result:= 'EC_DVD_DISC_INSERTED - Signals that a disc has been inserted into the drive.';
      EC_DVD_DOMAIN_CHANGE             : result:= 'EC_DVD_DOMAIN_CHANGE - Indicates the DVD Navigator''s new domain.';
      EC_DVD_ERROR                     : result:= 'EC_DVD_ERROR - Signals a DVD error condition.';
      EC_DVD_KARAOKE_MODE              : result:= 'EC_DVD_KARAOKE_MODE - Indicates that the Navigator has either begun playing or finished playing karaoke data.';
      EC_DVD_NO_FP_PGC                 : result:= 'EC_DVD_NO_FP_PGC - Indicates that the DVD disc does not have a FP_PGC (First Play Program Chain).';
      EC_DVD_PARENTAL_LEVEL_CHANGE     : result:= 'EC_DVD_PARENTAL_LEVEL_CHANGE - Signals that the parental level of the authored content is about to change.';
      EC_DVD_PLAYBACK_RATE_CHANGE      : result:= 'EC_DVD_PLAYBACK_RATE_CHANGE - Indicates that a playback rate change has been initiated and the new rate is in the parameter.';
      EC_DVD_PLAYBACK_STOPPED          : result:= 'EC_DVD_PLAYBACK_STOPPED - Indicates that playback has been stopped. The DVD Navigator has completed playback of the title and did not find any other branching instruction for subsequent playback.';
      EC_DVD_PLAYPERIOD_AUTOSTOP       : result:= 'EC_DVD_PLAYPERIOD_AUTOSTOP - Indicates that the Navigator has finished playing the segment specified in a call to PlayPeriodInTitleAutoStop.';
      EC_DVD_STILL_OFF                 : result:= 'EC_DVD_STILL_OFF - Signals the end of any still.';
      EC_DVD_STILL_ON                  : result:= 'EC_DVD_STILL_ON - Signals the beginning of any still.';
      EC_DVD_SUBPICTURE_STREAM_CHANGE  : result:= 'EC_DVD_SUBPICTURE_STREAM_CHANGE - Signals that the current subpicture stream number changed for the main title.';
      EC_DVD_TITLE_CHANGE              : result:= 'EC_DVD_TITLE_CHANGE - Indicates when the current title number changes.';
      EC_DVD_VALID_UOPS_CHANGE         : result:= 'EC_DVD_VALID_UOPS_CHANGE - Signals that the available set of IDVDControl2 interface methods has changed.';
      EC_DVD_WARNING                   : result:= 'EC_DVD_WARNING - Signals a DVD warning condition.'
    else
      result := format('Unknow Graph Event ($%x)',[code]);
    end;
  end;

  // general purpose function to delete a heap allocated AM_MEDIA_TYPE structure
  // which is useful when calling IEnumMediaTypes::Next as the interface
  // implementation allocates the structures which you must later delete
  // the format block may also be a pointer to an interface to release
  procedure DeleteMediaType(pmt: PAMMediaType);
  begin
    // allow nil pointers for coding simplicity
    if (pmt = nil) then exit;
    FreeMediaType(pmt);
    CoTaskMemFree(pmt);
  end;

  // this also comes in useful when using the IEnumMediaTypes interface so
  // that you can copy a media type, you can do nearly the same by creating
  // a CMediaType object but as soon as it goes out of scope the destructor
  // will delete the memory it allocated (this takes a copy of the memory)
  function  CreateMediaType(pSrc: PAMMediaType): PAMMediaType;
  var pMediaType: PAMMediaType;
  begin
    ASSERT(pSrc<>nil);

    // Allocate a block of memory for the media type
    pMediaType := CoTaskMemAlloc(sizeof(TAMMediaType));
    if (pMediaType = nil) then
    begin
      result := nil;
      exit;
    end;

    // Copy the variable length format block
    CopyMediaType(pMediaType,pSrc);
    result := pMediaType;
  end;

  //----------------------------------------------------------------------------
  // Copies a task-allocated AM_MEDIA_TYPE structure.
  //----------------------------------------------------------------------------
  procedure CopyMediaType(pmtTarget: PAMMediaType; pmtSource: PAMMediaType);
  begin
    //  We'll leak if we copy onto one that already exists - there's one
    //  case we can check like that - copying to itself.
    ASSERT(pmtSource <> pmtTarget);
    //pmtTarget^ := pmtSource^;
    move(pmtSource^, pmtTarget^, SizeOf(TAMMediaType));
    if (pmtSource.cbFormat <> 0) then
    begin
      ASSERT(pmtSource.pbFormat <> nil);
      pmtTarget.pbFormat := CoTaskMemAlloc(pmtSource.cbFormat);
      if (pmtTarget.pbFormat = nil) then
        pmtTarget.cbFormat := 0
      else
        CopyMemory(pmtTarget.pbFormat, pmtSource.pbFormat, pmtTarget.cbFormat);
    end;
    if (pmtTarget.pUnk <> nil) then  pmtTarget.pUnk._AddRef;
  end;

  procedure FreeMediaType(mt: PAMMediaType);
  begin
    if (mt^.cbFormat <> 0) then
    begin
      CoTaskMemFree(mt^.pbFormat);
      // Strictly unnecessary but tidier
      mt^.cbFormat := 0;
      mt^.pbFormat := nil;
    end;
    if (mt^.pUnk <> nil) then mt^.pUnk := nil;
  end;

  //----------------------------------------------------------------------------
  //  Initializes a media type structure given a wave format structure.
  //----------------------------------------------------------------------------
  function CreateAudioMediaType(pwfx: PWaveFormatEx; pmt: PAMMediaType; bSetFormat: boolean): HRESULT;
  begin
    pmt.majortype := MEDIATYPE_Audio;
    if (pwfx.wFormatTag = WAVE_FORMAT_EXTENSIBLE) then
      pmt.subtype := PWAVEFORMATEXTENSIBLE(pwfx).SubFormat
    else
      pmt.subtype := FOURCCMap(pwfx.wFormatTag);
    pmt.formattype           := FORMAT_WaveFormatEx;
    pmt.bFixedSizeSamples    := TRUE;
    pmt.bTemporalCompression := FALSE;
    pmt.lSampleSize          := pwfx.nBlockAlign;
    pmt.pUnk                 := nil;
    if (bSetFormat) then
    begin
      if (pwfx.wFormatTag = WAVE_FORMAT_PCM) then
        pmt.cbFormat := sizeof(TWAVEFORMATEX)
      else
        pmt.cbFormat := sizeof(TWAVEFORMATEX) + pwfx.cbSize;
      pmt.pbFormat := CoTaskMemAlloc(pmt.cbFormat);
      if (pmt.pbFormat = nil) then
      begin
        result := E_OUTOFMEMORY;
        exit;
      end;
      if (pwfx.wFormatTag = WAVE_FORMAT_PCM) then
      begin
        CopyMemory(pmt.pbFormat, pwfx, sizeof(PCMWAVEFORMAT));
        PWAVEFORMATEX(pmt.pbFormat).cbSize := 0;
      end
      else
      begin
        CopyMemory(pmt.pbFormat, pwfx, pmt.cbFormat);
      end;
    end;
    result := S_OK;
  end;

function GetWaveFormatName(WaveFormat: Word): string;
begin
  case WaveFormat of
    WAVE_FORMAT_UNKNOWN                   : Result := WAVE_FORMAT_NAME_UNKNOWN;
    WAVE_FORMAT_PCM                       : Result := WAVE_FORMAT_NAME_PCM;
    WAVE_FORMAT_ADPCM                     : Result := WAVE_FORMAT_NAME_ADPCM;
    WAVE_FORMAT_IEEE_FLOAT                : Result := WAVE_FORMAT_NAME_IEEE_FLOAT;
    WAVE_FORMAT_VSELP                     : Result := WAVE_FORMAT_NAME_VSELP;
    WAVE_FORMAT_IBM_CVSD                  : Result := WAVE_FORMAT_NAME_IBM_CVSD;
    WAVE_FORMAT_ALAW                      : Result := WAVE_FORMAT_NAME_ALAW;
    WAVE_FORMAT_MULAW                     : Result := WAVE_FORMAT_NAME_MULAW;
    WAVE_FORMAT_DTS                       : Result := WAVE_FORMAT_NAME_DTS;                       
    WAVE_FORMAT_OKI_ADPCM                 : Result := WAVE_FORMAT_NAME_OKI_ADPCM;                 
    WAVE_FORMAT_DVI_ADPCM                 : Result := WAVE_FORMAT_NAME_DVI_ADPCM;                 
    WAVE_FORMAT_MEDIASPACE_ADPCM          : Result := WAVE_FORMAT_NAME_MEDIASPACE_ADPCM;          
    WAVE_FORMAT_SIERRA_ADPCM              : Result := WAVE_FORMAT_NAME_SIERRA_ADPCM;              
    WAVE_FORMAT_G723_ADPCM                : Result := WAVE_FORMAT_NAME_G723_ADPCM;                
    WAVE_FORMAT_DIGISTD                   : Result := WAVE_FORMAT_NAME_DIGISTD;                   
    WAVE_FORMAT_DIGIFIX                   : Result := WAVE_FORMAT_NAME_DIGIFIX;                   
    WAVE_FORMAT_DIALOGIC_OKI_ADPCM        : Result := WAVE_FORMAT_NAME_DIALOGIC_OKI_ADPCM;        
    WAVE_FORMAT_MEDIAVISION_ADPCM         : Result := WAVE_FORMAT_NAME_MEDIAVISION_ADPCM;         
    WAVE_FORMAT_CU_CODEC                  : Result := WAVE_FORMAT_NAME_CU_CODEC;                  
    WAVE_FORMAT_YAMAHA_ADPCM              : Result := WAVE_FORMAT_NAME_YAMAHA_ADPCM;              
    WAVE_FORMAT_SONARC                    : Result := WAVE_FORMAT_NAME_SONARC;                    
    WAVE_FORMAT_DSPGROUP_TRUESPEECH       : Result := WAVE_FORMAT_NAME_DSPGROUP_TRUESPEECH;       
    WAVE_FORMAT_ECHOSC1                   : Result := WAVE_FORMAT_NAME_ECHOSC1;                   
    WAVE_FORMAT_AUDIOFILE_AF36            : Result := WAVE_FORMAT_NAME_AUDIOFILE_AF36;            
    WAVE_FORMAT_APTX                      : Result := WAVE_FORMAT_NAME_APTX;                      
    WAVE_FORMAT_AUDIOFILE_AF10            : Result := WAVE_FORMAT_NAME_AUDIOFILE_AF10;            
    WAVE_FORMAT_PROSODY_1612              : Result := WAVE_FORMAT_NAME_PROSODY_1612;              
    WAVE_FORMAT_LRC                       : Result := WAVE_FORMAT_NAME_LRC;                       
    WAVE_FORMAT_DOLBY_AC2                 : Result := WAVE_FORMAT_NAME_DOLBY_AC2;                 
    WAVE_FORMAT_GSM610                    : Result := WAVE_FORMAT_NAME_GSM610;                    
    WAVE_FORMAT_MSNAUDIO                  : Result := WAVE_FORMAT_NAME_MSNAUDIO;                  
    WAVE_FORMAT_ANTEX_ADPCME              : Result := WAVE_FORMAT_NAME_ANTEX_ADPCME;              
    WAVE_FORMAT_CONTROL_RES_VQLPC         : Result := WAVE_FORMAT_NAME_CONTROL_RES_VQLPC;         
    WAVE_FORMAT_DIGIREAL                  : Result := WAVE_FORMAT_NAME_DIGIREAL;                  
    WAVE_FORMAT_DIGIADPCM                 : Result := WAVE_FORMAT_NAME_DIGIADPCM;                 
    WAVE_FORMAT_CONTROL_RES_CR10          : Result := WAVE_FORMAT_NAME_CONTROL_RES_CR10;          
    WAVE_FORMAT_NMS_VBXADPCM              : Result := WAVE_FORMAT_NAME_NMS_VBXADPCM;              
    WAVE_FORMAT_ROLAND_RDAC               : Result := WAVE_FORMAT_NAME_ROLAND_RDAC;               
    WAVE_FORMAT_ECHOSC3                   : Result := WAVE_FORMAT_NAME_ECHOSC3;                   
    WAVE_FORMAT_ROCKWELL_ADPCM            : Result := WAVE_FORMAT_NAME_ROCKWELL_ADPCM;            
    WAVE_FORMAT_ROCKWELL_DIGITALK         : Result := WAVE_FORMAT_NAME_ROCKWELL_DIGITALK;         
    WAVE_FORMAT_XEBEC                     : Result := WAVE_FORMAT_NAME_XEBEC;                     
    WAVE_FORMAT_G721_ADPCM                : Result := WAVE_FORMAT_NAME_G721_ADPCM;                
    WAVE_FORMAT_G728_CELP                 : Result := WAVE_FORMAT_NAME_G728_CELP;                 
    WAVE_FORMAT_MSG723                    : Result := WAVE_FORMAT_NAME_MSG723;                    
    WAVE_FORMAT_MPEG                      : Result := WAVE_FORMAT_NAME_MPEG;                      
    WAVE_FORMAT_RT24                      : Result := WAVE_FORMAT_NAME_RT24;                      
    WAVE_FORMAT_PAC                       : Result := WAVE_FORMAT_NAME_PAC;                       
    WAVE_FORMAT_MPEGLAYER3                : Result := WAVE_FORMAT_NAME_MPEGLAYER3;                
    WAVE_FORMAT_LUCENT_G723               : Result := WAVE_FORMAT_NAME_LUCENT_G723;
    WAVE_FORMAT_CIRRUS                    : Result := WAVE_FORMAT_NAME_CIRRUS;
    WAVE_FORMAT_ESPCM                     : Result := WAVE_FORMAT_NAME_ESPCM;                     
    WAVE_FORMAT_VOXWARE                   : Result := WAVE_FORMAT_NAME_VOXWARE;                   
    WAVE_FORMAT_CANOPUS_ATRAC             : Result := WAVE_FORMAT_NAME_CANOPUS_ATRAC;             
    WAVE_FORMAT_G726_ADPCM                : Result := WAVE_FORMAT_NAME_G726_ADPCM;                
    WAVE_FORMAT_G722_ADPCM                : Result := WAVE_FORMAT_NAME_G722_ADPCM;                
    WAVE_FORMAT_DSAT                      : Result := WAVE_FORMAT_NAME_DSAT;                      
    WAVE_FORMAT_DSAT_DISPLAY              : Result := WAVE_FORMAT_NAME_DSAT_DISPLAY;              
    WAVE_FORMAT_VOXWARE_BYTE_ALIGNED      : Result := WAVE_FORMAT_NAME_VOXWARE_BYTE_ALIGNED;      
    WAVE_FORMAT_VOXWARE_AC8               : Result := WAVE_FORMAT_NAME_VOXWARE_AC8;               
    WAVE_FORMAT_VOXWARE_AC10              : Result := WAVE_FORMAT_NAME_VOXWARE_AC10;              
    WAVE_FORMAT_VOXWARE_AC16              : Result := WAVE_FORMAT_NAME_VOXWARE_AC16;              
    WAVE_FORMAT_VOXWARE_AC20              : Result := WAVE_FORMAT_NAME_VOXWARE_AC20;              
    WAVE_FORMAT_VOXWARE_RT24              : Result := WAVE_FORMAT_NAME_VOXWARE_RT24;              
    WAVE_FORMAT_VOXWARE_RT29              : Result := WAVE_FORMAT_NAME_VOXWARE_RT29;              
    WAVE_FORMAT_VOXWARE_RT29HW            : Result := WAVE_FORMAT_NAME_VOXWARE_RT29HW;            
    WAVE_FORMAT_VOXWARE_VR12              : Result := WAVE_FORMAT_NAME_VOXWARE_VR12;              
    WAVE_FORMAT_VOXWARE_VR18              : Result := WAVE_FORMAT_NAME_VOXWARE_VR18;              
    WAVE_FORMAT_VOXWARE_TQ40              : Result := WAVE_FORMAT_NAME_VOXWARE_TQ40;              
    WAVE_FORMAT_SOFTSOUND                 : Result := WAVE_FORMAT_NAME_SOFTSOUND;                 
    WAVE_FORMAT_VOXWARE_TQ60              : Result := WAVE_FORMAT_NAME_VOXWARE_TQ60;              
    WAVE_FORMAT_MSRT24                    : Result := WAVE_FORMAT_NAME_MSRT24;                    
    WAVE_FORMAT_G729A                     : Result := WAVE_FORMAT_NAME_G729A;                     
    WAVE_FORMAT_MVI_MVI2                  : Result := WAVE_FORMAT_NAME_MVI_MVI2;                  
    WAVE_FORMAT_DF_G726                   : Result := WAVE_FORMAT_NAME_DF_G726;                   
    WAVE_FORMAT_DF_GSM610                 : Result := WAVE_FORMAT_NAME_DF_GSM610;                 
    WAVE_FORMAT_ISIAUDIO                  : Result := WAVE_FORMAT_NAME_ISIAUDIO;                  
    WAVE_FORMAT_ONLIVE                    : Result := WAVE_FORMAT_NAME_ONLIVE;                    
    WAVE_FORMAT_SBC24                     : Result := WAVE_FORMAT_NAME_SBC24;                     
    WAVE_FORMAT_DOLBY_AC3_SPDIF           : Result := WAVE_FORMAT_NAME_DOLBY_AC3_SPDIF;           
    WAVE_FORMAT_MEDIASONIC_G723           : Result := WAVE_FORMAT_NAME_MEDIASONIC_G723;           
    WAVE_FORMAT_PROSODY_8KBPS             : Result := WAVE_FORMAT_NAME_PROSODY_8KBPS;             
    WAVE_FORMAT_ZYXEL_ADPCM               : Result := WAVE_FORMAT_NAME_ZYXEL_ADPCM;               
    WAVE_FORMAT_PHILIPS_LPCBB             : Result := WAVE_FORMAT_NAME_PHILIPS_LPCBB;             
    WAVE_FORMAT_PACKED                    : Result := WAVE_FORMAT_NAME_PACKED;                    
    WAVE_FORMAT_MALDEN_PHONYTALK          : Result := WAVE_FORMAT_NAME_MALDEN_PHONYTALK;
    WAVE_FORMAT_RHETOREX_ADPCM            : Result := WAVE_FORMAT_NAME_RHETOREX_ADPCM;
    WAVE_FORMAT_IRAT                      : Result := WAVE_FORMAT_NAME_IRAT;                      
    WAVE_FORMAT_VIVO_G723                 : Result := WAVE_FORMAT_NAME_VIVO_G723;                 
    WAVE_FORMAT_VIVO_SIREN                : Result := WAVE_FORMAT_NAME_VIVO_SIREN;                
    WAVE_FORMAT_DIGITAL_G723              : Result := WAVE_FORMAT_NAME_DIGITAL_G723;              
    WAVE_FORMAT_SANYO_LD_ADPCM            : Result := WAVE_FORMAT_NAME_SANYO_LD_ADPCM;            
    WAVE_FORMAT_SIPROLAB_ACEPLNET         : Result := WAVE_FORMAT_NAME_SIPROLAB_ACEPLNET;         
    WAVE_FORMAT_SIPROLAB_ACELP4800        : Result := WAVE_FORMAT_NAME_SIPROLAB_ACELP4800;        
    WAVE_FORMAT_SIPROLAB_ACELP8V3         : Result := WAVE_FORMAT_NAME_SIPROLAB_ACELP8V3;         
    WAVE_FORMAT_SIPROLAB_G729             : Result := WAVE_FORMAT_NAME_SIPROLAB_G729;             
    WAVE_FORMAT_SIPROLAB_G729A            : Result := WAVE_FORMAT_NAME_SIPROLAB_G729A;            
    WAVE_FORMAT_SIPROLAB_KELVIN           : Result := WAVE_FORMAT_NAME_SIPROLAB_KELVIN;           
    WAVE_FORMAT_G726ADPCM                 : Result := WAVE_FORMAT_NAME_G726ADPCM;                 
    WAVE_FORMAT_QUALCOMM_PUREVOICE        : Result := WAVE_FORMAT_NAME_QUALCOMM_PUREVOICE;        
    WAVE_FORMAT_QUALCOMM_HALFRATE         : Result := WAVE_FORMAT_NAME_QUALCOMM_HALFRATE;         
    WAVE_FORMAT_TUBGSM                    : Result := WAVE_FORMAT_NAME_TUBGSM;                    
    WAVE_FORMAT_MSAUDIO1                  : Result := WAVE_FORMAT_NAME_MSAUDIO1;                  
    WAVE_FORMAT_CREATIVE_ADPCM            : Result := WAVE_FORMAT_NAME_CREATIVE_ADPCM;            
    WAVE_FORMAT_CREATIVE_FASTSPEECH8      : Result := WAVE_FORMAT_NAME_CREATIVE_FASTSPEECH8;      
    WAVE_FORMAT_CREATIVE_FASTSPEECH10     : Result := WAVE_FORMAT_NAME_CREATIVE_FASTSPEECH10;     
    WAVE_FORMAT_UHER_ADPCM                : Result := WAVE_FORMAT_NAME_UHER_ADPCM;                
    WAVE_FORMAT_QUARTERDECK               : Result := WAVE_FORMAT_NAME_QUARTERDECK;               
    WAVE_FORMAT_ILINK_VC                  : Result := WAVE_FORMAT_NAME_ILINK_VC;                  
    WAVE_FORMAT_RAW_SPORT                 : Result := WAVE_FORMAT_NAME_RAW_SPORT;                 
    WAVE_FORMAT_IPI_HSX                   : Result := WAVE_FORMAT_NAME_IPI_HSX;                   
    WAVE_FORMAT_IPI_RPELP                 : Result := WAVE_FORMAT_NAME_IPI_RPELP;                 
    WAVE_FORMAT_CS2                       : Result := WAVE_FORMAT_NAME_CS2;                       
    WAVE_FORMAT_SONY_SCX                  : Result := WAVE_FORMAT_NAME_SONY_SCX;                  
    WAVE_FORMAT_FM_TOWNS_SND              : Result := WAVE_FORMAT_NAME_FM_TOWNS_SND;              
    WAVE_FORMAT_BTV_DIGITAL               : Result := WAVE_FORMAT_NAME_BTV_DIGITAL;               
    WAVE_FORMAT_QDESIGN_MUSIC             : Result := WAVE_FORMAT_NAME_QDESIGN_MUSIC;             
    WAVE_FORMAT_VME_VMPCM                 : Result := WAVE_FORMAT_NAME_VME_VMPCM;                 
    WAVE_FORMAT_TPC                       : Result := WAVE_FORMAT_NAME_TPC;                       
    WAVE_FORMAT_OLIGSM                    : Result := WAVE_FORMAT_NAME_OLIGSM;                    
    WAVE_FORMAT_OLIADPCM                  : Result := WAVE_FORMAT_NAME_OLIADPCM;                  
    WAVE_FORMAT_OLICELP                   : Result := WAVE_FORMAT_NAME_OLICELP;                   
    WAVE_FORMAT_OLISBC                    : Result := WAVE_FORMAT_NAME_OLISBC;                    
    WAVE_FORMAT_OLIOPR                    : Result := WAVE_FORMAT_NAME_OLIOPR;                    
    WAVE_FORMAT_LH_CODEC                  : Result := WAVE_FORMAT_NAME_LH_CODEC;                  
    WAVE_FORMAT_NORRIS                    : Result := WAVE_FORMAT_NAME_NORRIS;                    
  //  WAVE_FORMAT_ISIAUDIO                  : Result := WAVE_FORMAT_NAME_ISIAUDIO;                
    WAVE_FORMAT_SOUNDSPACE_MUSICOMPRESS   : Result := WAVE_FORMAT_NAME_SOUNDSPACE_MUSICOMPRESS;   
    WAVE_FORMAT_DVM                       : Result := WAVE_FORMAT_NAME_DVM;                       
    // Windows Media
    WAVE_FORMAT_ASF_AUDIO                 : Result := WAVE_FORMAT_NAME_ASF_AUDIO;
    WAVE_FORMAT_ASF_AUDIO9_PRO            : Result := WAVE_FORMAT_NAME_ASF_AUDIO9_PRO;
    WAVE_FORMAT_ASF_AUDIO9_LOSS           : Result := WAVE_FORMAT_NAME_ASF_AUDIO9_LOSS;
    WAVE_FORMAT_ASF_GSM_AMR               : Result := WAVE_FORMAT_NAME_ASF_GSM_AMR;
    WAVE_FORMAT_ASF_GSM_AMR_SID           : Result := WAVE_FORMAT_NAME_ASF_GSM_AMR_SID;
  else
    result := 'Unknown audio format';
  end;
end;

function  FOURCCMap(Fourcc: Cardinal): TGUID;
const tmpguid : TGUID = '{00000000-0000-0010-8000-00AA00389B71}';
begin
  result := tmpguid;
  result.D1 := Fourcc;
end;

  { Convert a FCC (Four Char Codes) to Cardinal. A FCC identifie a media type.}
  {$NODEFINE FCC}
  function FCC(str: String): Cardinal;
  begin
    Assert(Length(str) >= 4);
    result := PDWORD(AnsiString(str))^;
  end;

  function GetFOURCC(Fourcc: Cardinal): string;
  type TFOURCC= array[0..3] of AnsiChar;
  var  CC: TFOURCC;
  begin
    case Fourcc of
      0 : result := 'RGB';
      1 : result := 'RLE8';
      2 : result := 'RLE4';
      3 : result := 'BITFIELDS';
    else
      PDWORD(@CC)^ := Fourcc; // abracadabra
      result := string(CC);
    end;
  end;

// sb, lee start 2014-08-15
function GetFOURCCName(Fourcc: Cardinal): string;
begin
  case Fourcc of
    0:            Result := 'RGB';
    1:            Result := 'RLE8';
    2:            Result := 'RLE4';
    3:            Result := 'BITFIELDS';
    FOURCC_3IV1:  Result := FOURCC_NAME_3IV1;
    FOURCC_3IV2:  Result := FOURCC_NAME_3IV2;
    FOURCC_8BPS:  Result := FOURCC_NAME_8BPS;
    FOURCC_AASC:  Result := FOURCC_NAME_AASC;
    FOURCC_ABYR:  Result := FOURCC_NAME_ABYR;
    FOURCC_ADV1:  Result := FOURCC_NAME_ADV1;
    FOURCC_ADVJ:  Result := FOURCC_NAME_ADVJ;
    FOURCC_AEMI:  Result := FOURCC_NAME_AEMI;
    FOURCC_AFLI:  Result := FOURCC_NAME_AFLI;
    FOURCC_AFLC:  Result := FOURCC_NAME_AFLC;
    FOURCC_AJPG:  Result := FOURCC_NAME_AJPG;
    FOURCC_AMPG:  Result := FOURCC_NAME_AMPG;
    FOURCC_ANIM:  Result := FOURCC_NAME_ANIM;
    FOURCC_AP41:  Result := FOURCC_NAME_AP41;
    FOURCC_ASLC:  Result := FOURCC_NAME_ASLC;
    FOURCC_ASV1:  Result := FOURCC_NAME_ASV1;
    FOURCC_ASV2:  Result := FOURCC_NAME_ASV2;
    FOURCC_ASVX:  Result := FOURCC_NAME_ASVX;
    FOURCC_AUR2:  Result := FOURCC_NAME_AUR2;
    FOURCC_AURA:  Result := FOURCC_NAME_AURA;
//    FOURCC_avc1:  Result := FOURCC_NAME_avc1;
    FOURCC_AVC1:  Result := FOURCC_NAME_AVC1;
    FOURCC_AVRN:  Result := FOURCC_NAME_AVRN;
    FOURCC_BA81:  Result := FOURCC_NAME_BA81;
    FOURCC_BINK:  Result := FOURCC_NAME_BINK;
    FOURCC_BLZ0:  Result := FOURCC_NAME_BLZ0;
    FOURCC_BT20:  Result := FOURCC_NAME_BT20;
    FOURCC_BTCV:  Result := FOURCC_NAME_BTCV;
    FOURCC_BW10:  Result := FOURCC_NAME_BW10;
    FOURCC_BYR1:  Result := FOURCC_NAME_BYR1;
    FOURCC_BYR2:  Result := FOURCC_NAME_BYR2;
    FOURCC_CC12:  Result := FOURCC_NAME_CC12;
    FOURCC_CDVC:  Result := FOURCC_NAME_CDVC;
    FOURCC_CFCC:  Result := FOURCC_NAME_CFCC;
    FOURCC_CGDI:  Result := FOURCC_NAME_CGDI;
    FOURCC_CHAM:  Result := FOURCC_NAME_CHAM;
    FOURCC_CMYK:  Result := FOURCC_NAME_CMYK;
    FOURCC_CJPG:  Result := FOURCC_NAME_CJPG;
    FOURCC_CPLA:  Result := FOURCC_NAME_CPLA;
    FOURCC_CRAM:  Result := FOURCC_NAME_CRAM;
    FOURCC_CSCD:  Result := FOURCC_NAME_CSCD;
    FOURCC_CTRX:  Result := FOURCC_NAME_CTRX;
    FOURCC_CVID:  Result := FOURCC_NAME_CVID;
    FOURCC_CWLT:  Result := FOURCC_NAME_CWLT;
    FOURCC_CXY1:  Result := FOURCC_NAME_CXY1;
    FOURCC_CXY2:  Result := FOURCC_NAME_CXY2;
    FOURCC_CYUV:  Result := FOURCC_NAME_CYUV;
    FOURCC_CYUY:  Result := FOURCC_NAME_CYUY;
    FOURCC_D261:  Result := FOURCC_NAME_D261;
    FOURCC_D263:  Result := FOURCC_NAME_D263;
    FOURCC_davc:  Result := FOURCC_NAME_davc;
    FOURCC_DCL1:  Result := FOURCC_NAME_DCL1;
    FOURCC_DCL2:  Result := FOURCC_NAME_DCL2;
    FOURCC_DCL3:  Result := FOURCC_NAME_DCL3;
    FOURCC_DCL4:  Result := FOURCC_NAME_DCL4;
    FOURCC_DCL5:  Result := FOURCC_NAME_DCL5;
    FOURCC_DIV3:  Result := FOURCC_NAME_DIV3;
    FOURCC_DIV4:  Result := FOURCC_NAME_DIV4;
    FOURCC_DIV5:  Result := FOURCC_NAME_DIV5;
    FOURCC_DIVX:  Result := FOURCC_NAME_DIVX;
    FOURCC_divx1: Result := FOURCC_NAME_divx1;
    FOURCC_DM4V:  Result := FOURCC_NAME_DM4V;
    FOURCC_dmb1:  Result := FOURCC_NAME_dmb1;
    FOURCC_DMB2:  Result := FOURCC_NAME_DMB2;
    FOURCC_DMK2:  Result := FOURCC_NAME_DMK2;
    FOURCC_DSVD:  Result := FOURCC_NAME_DSVD;
    FOURCC_DUCK:  Result := FOURCC_NAME_DUCK;
    FOURCC_dv25:  Result := FOURCC_NAME_dv25;
    FOURCC_dv50:  Result := FOURCC_NAME_dv50;
    FOURCC_DVAN:  Result := FOURCC_NAME_DVAN;
    FOURCC_DVCS:  Result := FOURCC_NAME_DVCS;
    FOURCC_DVE2:  Result := FOURCC_NAME_DVE2;
    FOURCC_dvh1:  Result := FOURCC_NAME_dvh1;
    FOURCC_dvhd:  Result := FOURCC_NAME_dvhd;
    FOURCC_dvsd1: Result := FOURCC_NAME_dvsd1;
    FOURCC_DVSD:  Result := FOURCC_NAME_DVSD;
    FOURCC_dvsl:  Result := FOURCC_NAME_dvsl;
    FOURCC_DVX1:  Result := FOURCC_NAME_DVX1;
    FOURCC_DVX2:  Result := FOURCC_NAME_DVX2;
    FOURCC_DVX3:  Result := FOURCC_NAME_DVX3;
    FOURCC_DX50:  Result := FOURCC_NAME_DX50;
    FOURCC_DXGM:  Result := FOURCC_NAME_DXGM;
    FOURCC_DXTn:  Result := FOURCC_NAME_DXTn;
    FOURCC_DXTC:  Result := FOURCC_NAME_DXTC;
    FOURCC_ELK0:  Result := FOURCC_NAME_ELK0;
    FOURCC_EKQ0:  Result := FOURCC_NAME_EKQ0;
    FOURCC_EM2V:  Result := FOURCC_NAME_EM2V;
    FOURCC_ES07:  Result := FOURCC_NAME_ES07;
    FOURCC_ESCP:  Result := FOURCC_NAME_ESCP;
    FOURCC_ETV1:  Result := FOURCC_NAME_ETV1;
    FOURCC_ETV2:  Result := FOURCC_NAME_ETV2;
    FOURCC_ETV3:  Result := FOURCC_NAME_ETV3;
    FOURCC_FFV1:  Result := FOURCC_NAME_FFV1;
    FOURCC_FLJP:  Result := FOURCC_NAME_FLJP;
    FOURCC_FMP4:  Result := FOURCC_NAME_FMP4;
    FOURCC_FMVC:  Result := FOURCC_NAME_FMVC;
    FOURCC_FPS1:  Result := FOURCC_NAME_FPS1;
    FOURCC_FRWA:  Result := FOURCC_NAME_FRWA;
    FOURCC_FRWD:  Result := FOURCC_NAME_FRWD;
    FOURCC_FVF1:  Result := FOURCC_NAME_FVF1;
    FOURCC_GEOX:  Result := FOURCC_NAME_GEOX;
    FOURCC_GJPG:  Result := FOURCC_NAME_GJPG;
    FOURCC_GLZW:  Result := FOURCC_NAME_GLZW;
    FOURCC_GPEG:  Result := FOURCC_NAME_GPEG;
    FOURCC_GWLT:  Result := FOURCC_NAME_GWLT;
    FOURCC_H260:  Result := FOURCC_NAME_H260;
    FOURCC_H261:  Result := FOURCC_NAME_H261;
    FOURCC_H262:  Result := FOURCC_NAME_H262;
    FOURCC_H263:  Result := FOURCC_NAME_H263;
    FOURCC_H264:  Result := FOURCC_NAME_H264;
    FOURCC_H265:  Result := FOURCC_NAME_H265;
    FOURCC_H266:  Result := FOURCC_NAME_H266;
    FOURCC_H267:  Result := FOURCC_NAME_H267;
    FOURCC_H268:  Result := FOURCC_NAME_H268;
    FOURCC_H269:  Result := FOURCC_NAME_H269;
    FOURCC_HDYC:  Result := FOURCC_NAME_HDYC;
    FOURCC_HDV1:  Result := FOURCC_NAME_HDV1;
    FOURCC_HDV2:  Result := FOURCC_NAME_HDV2;
    FOURCC_HFYU:  Result := FOURCC_NAME_HFYU;
    FOURCC_HMCR:  Result := FOURCC_NAME_HMCR;
    FOURCC_HMRR:  Result := FOURCC_NAME_HMRR;
    FOURCC_i263:  Result := FOURCC_NAME_i263;
    FOURCC_IAN:   Result := FOURCC_NAME_IAN;
    FOURCC_ICLB:  Result := FOURCC_NAME_ICLB;
    FOURCC_IGOR:  Result := FOURCC_NAME_IGOR;
    FOURCC_IJPG:  Result := FOURCC_NAME_IJPG;
    FOURCC_ILVC:  Result := FOURCC_NAME_ILVC;
    FOURCC_ILVR:  Result := FOURCC_NAME_ILVR;
    FOURCC_IPDV:  Result := FOURCC_NAME_IPDV;
    FOURCC_IR21:  Result := FOURCC_NAME_IR21;
    FOURCC_IRAW:  Result := FOURCC_NAME_IRAW;
    FOURCC_ISME:  Result := FOURCC_NAME_ISME;
    FOURCC_IV30:  Result := FOURCC_NAME_IV30;
    FOURCC_IV31:  Result := FOURCC_NAME_IV31;
    FOURCC_IV32:  Result := FOURCC_NAME_IV32;
    FOURCC_IV33:  Result := FOURCC_NAME_IV33;
    FOURCC_IV34:  Result := FOURCC_NAME_IV34;
    FOURCC_IV35:  Result := FOURCC_NAME_IV35;
    FOURCC_IV36:  Result := FOURCC_NAME_IV36;
    FOURCC_IV37:  Result := FOURCC_NAME_IV37;
    FOURCC_IV38:  Result := FOURCC_NAME_IV38;
    FOURCC_IV39:  Result := FOURCC_NAME_IV39;
    FOURCC_IV40:  Result := FOURCC_NAME_IV40;
    FOURCC_IV41:  Result := FOURCC_NAME_IV41;
    FOURCC_IV42:  Result := FOURCC_NAME_IV42;
    FOURCC_IV43:  Result := FOURCC_NAME_IV43;
    FOURCC_IV44:  Result := FOURCC_NAME_IV44;
    FOURCC_IV45:  Result := FOURCC_NAME_IV45;
    FOURCC_IV46:  Result := FOURCC_NAME_IV46;
    FOURCC_IV47:  Result := FOURCC_NAME_IV47;
    FOURCC_IV48:  Result := FOURCC_NAME_IV48;
    FOURCC_IV49:  Result := FOURCC_NAME_IV49;
    FOURCC_IV50:  Result := FOURCC_NAME_IV50;
    FOURCC_JBYR:  Result := FOURCC_NAME_JBYR;
    FOURCC_jpeg:  Result := FOURCC_NAME_jpeg;
    FOURCC_JPGL:  Result := FOURCC_NAME_JPGL;
    FOURCC_KMVC:  Result := FOURCC_NAME_KMVC;
    FOURCC_L261:  Result := FOURCC_NAME_L261;
    FOURCC_L263:  Result := FOURCC_NAME_L263;
    FOURCC_LBYR:  Result := FOURCC_NAME_LBYR;
    FOURCC_LCMW:  Result := FOURCC_NAME_LCMW;
    FOURCC_LCW2:  Result := FOURCC_NAME_LCW2;
    FOURCC_LEAD:  Result := FOURCC_NAME_LEAD;
    FOURCC_LGRY:  Result := FOURCC_NAME_LGRY;
    FOURCC_LJ11:  Result := FOURCC_NAME_LJ11;
    FOURCC_LJ22:  Result := FOURCC_NAME_LJ22;
    FOURCC_LJ2K:  Result := FOURCC_NAME_LJ2K;
    FOURCC_LJ44:  Result := FOURCC_NAME_LJ44;
    FOURCC_Ljpg:  Result := FOURCC_NAME_Ljpg;
    FOURCC_LMP2:  Result := FOURCC_NAME_LMP2;
    FOURCC_LMP4:  Result := FOURCC_NAME_LMP4;
    FOURCC_LSVC:  Result := FOURCC_NAME_LSVC;
    FOURCC_LSVM:  Result := FOURCC_NAME_LSVM;
    FOURCC_LSVX:  Result := FOURCC_NAME_LSVX;
    FOURCC_LZO1:  Result := FOURCC_NAME_LZO1;
    FOURCC_M261:  Result := FOURCC_NAME_M261;
    FOURCC_M263:  Result := FOURCC_NAME_M263;
    FOURCC_M4CC:  Result := FOURCC_NAME_M4CC;
    FOURCC_m4cc1: Result := FOURCC_NAME_m4cc1;
    FOURCC_M4S2:  Result := FOURCC_NAME_M4S2;
    FOURCC_MC12:  Result := FOURCC_NAME_MC12;
    FOURCC_MCAM:  Result := FOURCC_NAME_MCAM;
    FOURCC_MJ2C:  Result := FOURCC_NAME_MJ2C;
    FOURCC_mJPG1: Result := FOURCC_NAME_mJPG1;
    FOURCC_MJPG:  Result := FOURCC_NAME_MJPG;
    FOURCC_MMES:  Result := FOURCC_NAME_MMES;
    FOURCC_MP2A:  Result := FOURCC_NAME_MP2A;
    FOURCC_MP2T:  Result := FOURCC_NAME_MP2T;
    FOURCC_MP2V:  Result := FOURCC_NAME_MP2V;
    FOURCC_MP42:  Result := FOURCC_NAME_MP42;
    FOURCC_MP43:  Result := FOURCC_NAME_MP43;
    FOURCC_MP4A:  Result := FOURCC_NAME_MP4A;
    FOURCC_MP4S:  Result := FOURCC_NAME_MP4S;
    FOURCC_MP4T:  Result := FOURCC_NAME_MP4T;
    FOURCC_mp4v1: Result := FOURCC_NAME_mp4v1;
    FOURCC_MP4V:  Result := FOURCC_NAME_MP4V;
    FOURCC_MPEG:  Result := FOURCC_NAME_MPEG;
    FOURCC_MPG4:  Result := FOURCC_NAME_MPG4;
    FOURCC_MPGI:  Result := FOURCC_NAME_MPGI;
    FOURCC_MRCA:  Result := FOURCC_NAME_MRCA;
    FOURCC_MRLE:  Result := FOURCC_NAME_MRLE;
    FOURCC_MSVC:  Result := FOURCC_NAME_MSVC;
    FOURCC_MSZH:  Result := FOURCC_NAME_MSZH;
    FOURCC_MTX1:  Result := FOURCC_NAME_MTX1;
    FOURCC_MTX2:  Result := FOURCC_NAME_MTX2;
    FOURCC_MTX3:  Result := FOURCC_NAME_MTX3;
    FOURCC_MTX4:  Result := FOURCC_NAME_MTX4;
    FOURCC_MTX5:  Result := FOURCC_NAME_MTX5;
    FOURCC_MTX6:  Result := FOURCC_NAME_MTX6;
    FOURCC_MTX7:  Result := FOURCC_NAME_MTX7;
    FOURCC_MTX8:  Result := FOURCC_NAME_MTX8;
    FOURCC_MTX9:  Result := FOURCC_NAME_MTX9;
    FOURCC_MVI1:  Result := FOURCC_NAME_MVI1;
    FOURCC_MVI2:  Result := FOURCC_NAME_MVI2;
    FOURCC_MWV1:  Result := FOURCC_NAME_MWV1;
    FOURCC_nAVI:  Result := FOURCC_NAME_nAVI;
    FOURCC_NDSC:  Result := FOURCC_NAME_NDSC;
    FOURCC_ndsm:  Result := FOURCC_NAME_ndsm;
    FOURCC_NDSP:  Result := FOURCC_NAME_NDSP;
    FOURCC_ndsp1: Result := FOURCC_NAME_ndsp1;
    FOURCC_NDSS:  Result := FOURCC_NAME_NDSS;
    FOURCC_ndss1: Result := FOURCC_NAME_ndss1;
    FOURCC_NDXC:  Result := FOURCC_NAME_NDXC;
    FOURCC_NDXH:  Result := FOURCC_NAME_NDXH;
    FOURCC_NDXP:  Result := FOURCC_NAME_NDXP;
    FOURCC_NDXS:  Result := FOURCC_NAME_NDXS;
    FOURCC_NTN1:  Result := FOURCC_NAME_NTN1;
    FOURCC_NTN2:  Result := FOURCC_NAME_NTN2;
    FOURCC_NVDS:  Result := FOURCC_NAME_NVDS;
    FOURCC_NVHS:  Result := FOURCC_NAME_NVHS;
    FOURCC_NHVU:  Result := FOURCC_NAME_NHVU;
    FOURCC_NVS0:  Result := FOURCC_NAME_NVS0;
    FOURCC_NVS1:  Result := FOURCC_NAME_NVS1;
    FOURCC_NVS2:  Result := FOURCC_NAME_NVS2;
    FOURCC_NVS3:  Result := FOURCC_NAME_NVS3;
    FOURCC_NVS4:  Result := FOURCC_NAME_NVS4;
    FOURCC_NVS5:  Result := FOURCC_NAME_NVS5;
    FOURCC_NVT0:  Result := FOURCC_NAME_NVT0;
    FOURCC_NVT1:  Result := FOURCC_NAME_NVT1;
    FOURCC_NVT2:  Result := FOURCC_NAME_NVT2;
    FOURCC_NVT3:  Result := FOURCC_NAME_NVT3;
    FOURCC_NVT4:  Result := FOURCC_NAME_NVT4;
    FOURCC_NVT5:  Result := FOURCC_NAME_NVT5;
    FOURCC_PDVC:  Result := FOURCC_NAME_PDVC;
    FOURCC_PGVV:  Result := FOURCC_NAME_PGVV;
    FOURCC_PHMO:  Result := FOURCC_NAME_PHMO;
    FOURCC_PIM1:  Result := FOURCC_NAME_PIM1;
    FOURCC_PIM2:  Result := FOURCC_NAME_PIM2;
    FOURCC_pimj:  Result := FOURCC_NAME_pimj;
    FOURCC_PIXL:  Result := FOURCC_NAME_PIXL;
    FOURCC_PJPG:  Result := FOURCC_NAME_PJPG;
    FOURCC_PVEZ:  Result := FOURCC_NAME_PVEZ;
    FOURCC_PVMM:  Result := FOURCC_NAME_PVMM;
    FOURCC_PVW2:  Result := FOURCC_NAME_PVW2;
    FOURCC_QPEG:  Result := FOURCC_NAME_QPEG;
    FOURCC_qpeq1: Result := FOURCC_NAME_qpeq1;
    FOURCC_raw:   Result := FOURCC_NAME_raw;
    FOURCC_RGBT:  Result := FOURCC_NAME_RGBT;
    FOURCC_rle1:  Result := FOURCC_NAME_rle1;
    FOURCC_RLE:   Result := FOURCC_NAME_RLE;
    FOURCC_RLE4:  Result := FOURCC_NAME_RLE4;
    FOURCC_RLE8:  Result := FOURCC_NAME_RLE8;
    FOURCC_RMP4:  Result := FOURCC_NAME_RMP4;
    FOURCC_RPZA:  Result := FOURCC_NAME_RPZA;
    FOURCC_RT21:  Result := FOURCC_NAME_RT21;
    FOURCC_rv20:  Result := FOURCC_NAME_rv20;
    FOURCC_rv30:  Result := FOURCC_NAME_rv30;
    FOURCC_RV40:  Result := FOURCC_NAME_RV40;
    FOURCC_RVX:   Result := FOURCC_NAME_RVX;
    FOURCC_s422:  Result := FOURCC_NAME_s422;
    FOURCC_SAN3:  Result := FOURCC_NAME_SAN3;
    FOURCC_SDCC:  Result := FOURCC_NAME_SDCC;
    FOURCC_SEDG:  Result := FOURCC_NAME_SEDG;
    FOURCC_SFMC:  Result := FOURCC_NAME_SFMC;
    FOURCC_SMC:   Result := FOURCC_NAME_SMC;
    FOURCC_SMP4:  Result := FOURCC_NAME_SMP4;
    FOURCC_SMSC:  Result := FOURCC_NAME_SMSC;
    FOURCC_SMSD:  Result := FOURCC_NAME_SMSD;
    FOURCC_smsv:  Result := FOURCC_NAME_smsv;
    FOURCC_SP40:  Result := FOURCC_NAME_SP40;
    FOURCC_SP44:  Result := FOURCC_NAME_SP44;
    FOURCC_SPIG:  Result := FOURCC_NAME_SPIG;
    FOURCC_SQZ2:  Result := FOURCC_NAME_SQZ2;
    FOURCC_SV10:  Result := FOURCC_NAME_SV10;
    FOURCC_STVA:  Result := FOURCC_NAME_STVA;
    FOURCC_STVB:  Result := FOURCC_NAME_STVB;
    FOURCC_STVC:  Result := FOURCC_NAME_STVC;
    FOURCC_STVX:  Result := FOURCC_NAME_STVX;
    FOURCC_STVY:  Result := FOURCC_NAME_STVY;
    FOURCC_SVQ1:  Result := FOURCC_NAME_SVQ1;
    FOURCC_SVQ3:  Result := FOURCC_NAME_SVQ3;
    FOURCC_TLMS:  Result := FOURCC_NAME_TLMS;
    FOURCC_TLST:  Result := FOURCC_NAME_TLST;
    FOURCC_TM20:  Result := FOURCC_NAME_TM20;
    FOURCC_TM2X:  Result := FOURCC_NAME_TM2X;
    FOURCC_TMIC:  Result := FOURCC_NAME_TMIC;
    FOURCC_TMOT:  Result := FOURCC_NAME_TMOT;
    FOURCC_TR20:  Result := FOURCC_NAME_TR20;
    FOURCC_TSCC:  Result := FOURCC_NAME_TSCC;
    FOURCC_TV10:  Result := FOURCC_NAME_TV10;
    FOURCC_TVJP:  Result := FOURCC_NAME_TVJP;
    FOURCC_TVMJ:  Result := FOURCC_NAME_TVMJ;
    FOURCC_TY2C:  Result := FOURCC_NAME_TY2C;
    FOURCC_TY2N:  Result := FOURCC_NAME_TY2N;
    FOURCC_TY0N:  Result := FOURCC_NAME_TY0N;
    FOURCC_UCOD:  Result := FOURCC_NAME_UCOD;
    FOURCC_ULTI:  Result := FOURCC_NAME_ULTI;
    FOURCC_v210:  Result := FOURCC_NAME_v210;
    FOURCC_V261:  Result := FOURCC_NAME_V261;
    FOURCC_V655:  Result := FOURCC_NAME_V655;
    FOURCC_VCR1:  Result := FOURCC_NAME_VCR1;
    FOURCC_VCR2:  Result := FOURCC_NAME_VCR2;
    FOURCC_VCR3:  Result := FOURCC_NAME_VCR3;
    FOURCC_VCR4:  Result := FOURCC_NAME_VCR4;
    FOURCC_VCR5:  Result := FOURCC_NAME_VCR5;
    FOURCC_VCR6:  Result := FOURCC_NAME_VCR6;
    FOURCC_VCR7:  Result := FOURCC_NAME_VCR7;
    FOURCC_VCR8:  Result := FOURCC_NAME_VCR8;
    FOURCC_VCR9:  Result := FOURCC_NAME_VCR9;
    FOURCC_VDCT:  Result := FOURCC_NAME_VDCT;
    FOURCC_VDOM:  Result := FOURCC_NAME_VDOM;
    FOURCC_VDOW:  Result := FOURCC_NAME_VDOW;
    FOURCC_VDTZ:  Result := FOURCC_NAME_VDTZ;
    FOURCC_VGPX:  Result := FOURCC_NAME_VGPX;
    FOURCC_VIFP:  Result := FOURCC_NAME_VIFP;
    FOURCC_VIDS:  Result := FOURCC_NAME_VIDS;
    FOURCC_VIVO:  Result := FOURCC_NAME_VIVO;
    FOURCC_VIXL:  Result := FOURCC_NAME_VIXL;
    FOURCC_VLV1:  Result := FOURCC_NAME_VLV1;
    FOURCC_VP30:  Result := FOURCC_NAME_VP30;
    FOURCC_VP31:  Result := FOURCC_NAME_VP31;
    FOURCC_VP40:  Result := FOURCC_NAME_VP40;
    FOURCC_VP50:  Result := FOURCC_NAME_VP50;
    FOURCC_VP60:  Result := FOURCC_NAME_VP60;
    FOURCC_VP61:  Result := FOURCC_NAME_VP61;
    FOURCC_VP62:  Result := FOURCC_NAME_VP62;
    FOURCC_VQC1:  Result := FOURCC_NAME_VQC1;
    FOURCC_VQC2:  Result := FOURCC_NAME_VQC2;
    FOURCC_VQJC:  Result := FOURCC_NAME_VQJC;
    FOURCC_vssv:  Result := FOURCC_NAME_vssv;
    FOURCC_VUUU:  Result := FOURCC_NAME_VUUU;
    FOURCC_VX1K:  Result := FOURCC_NAME_VX1K;
    FOURCC_VX2K:  Result := FOURCC_NAME_VX2K;
    FOURCC_VXSP:  Result := FOURCC_NAME_VXSP;
    FOURCC_VYU9:  Result := FOURCC_NAME_VYU9;
    FOURCC_VYUY:  Result := FOURCC_NAME_VYUY;
    FOURCC_WBVC:  Result := FOURCC_NAME_WBVC;
    FOURCC_WHAM:  Result := FOURCC_NAME_WHAM;
    FOURCC_WINX:  Result := FOURCC_NAME_WINX;
    FOURCC_WJPG:  Result := FOURCC_NAME_WJPG;
    FOURCC_WMV1:  Result := FOURCC_NAME_WMV1;
    FOURCC_WMV2:  Result := FOURCC_NAME_WMV2;
    FOURCC_WMV3:  Result := FOURCC_NAME_WMV3;
    FOURCC_WMVA:  Result := FOURCC_NAME_WMVA;
    FOURCC_WNV1:  Result := FOURCC_NAME_WNV1;
    FOURCC_WVC1:  Result := FOURCC_NAME_WVC1;
    FOURCC_x263:  Result := FOURCC_NAME_x263;
    FOURCC_X264:  Result := FOURCC_NAME_X264;
    FOURCC_XVID:  Result := FOURCC_NAME_XVID;
    FOURCC_XLV0:  Result := FOURCC_NAME_XLV0;
    FOURCC_XMPG:  Result := FOURCC_NAME_XMPG;
    FOURCC_XWV0:  Result := FOURCC_NAME_XWV0;
    FOURCC_XWV1:  Result := FOURCC_NAME_XWV1;
    FOURCC_XWV2:  Result := FOURCC_NAME_XWV2;
    FOURCC_XWV3:  Result := FOURCC_NAME_XWV3;
    FOURCC_XWV4:  Result := FOURCC_NAME_XWV4;
    FOURCC_XWV5:  Result := FOURCC_NAME_XWV5;
    FOURCC_XWV6:  Result := FOURCC_NAME_XWV6;
    FOURCC_XWV7:  Result := FOURCC_NAME_XWV7;
    FOURCC_XWV8:  Result := FOURCC_NAME_XWV8;
    FOURCC_XWV9:  Result := FOURCC_NAME_XWV9;
    FOURCC_XXAN:  Result := FOURCC_NAME_XXAN;
    FOURCC_Y16:   Result := FOURCC_NAME_Y16;
    FOURCC_Y411:  Result := FOURCC_NAME_Y411;
    FOURCC_Y41P:  Result := FOURCC_NAME_Y41P;
    FOURCC_Y444:  Result := FOURCC_NAME_Y444;
    FOURCC_Y8:    Result := FOURCC_NAME_Y8;
    FOURCC_YC12:  Result := FOURCC_NAME_YC12;
    FOURCC_YUV8:  Result := FOURCC_NAME_YUV8;
    FOURCC_YUV9:  Result := FOURCC_NAME_YUV9;
    FOURCC_YUVP:  Result := FOURCC_NAME_YUVP;
    FOURCC_YUY2:  Result := FOURCC_NAME_YUY2;
    FOURCC_YUYV:  Result := FOURCC_NAME_YUYV;
    FOURCC_YV12:  Result := FOURCC_NAME_YV12;
    FOURCC_YV16:  Result := FOURCC_NAME_YV16;
    FOURCC_YV92:  Result := FOURCC_NAME_YV92;
    FOURCC_ZLIB:  Result := FOURCC_NAME_ZLIB;
    FOURCC_ZMBV:  Result := FOURCC_NAME_ZMBV;
    FOURCC_ZPEG:  Result := FOURCC_NAME_ZPEG;
    FOURCC_ZyGo:  Result := FOURCC_NAME_ZyGo;
    FOURCC_ZYYY:  Result := FOURCC_NAME_ZYYY;

    FOURCC_AVD1:  Result := FOURCC_NAME_AVD1;
    FOURCC_AVDJ:  Result := FOURCC_NAME_AVDJ;
    FOURCC_AVdn:  Result := FOURCC_NAME_AVdn;
    FOURCC_AVdv:  Result := FOURCC_NAME_AVdv;
    FOURCC_AV1x:  Result := FOURCC_NAME_AV1x;
    FOURCC_dvc:   Result := FOURCC_NAME_dvc;
    FOURCC_dvcp:  Result := FOURCC_NAME_dvcp;

    FOURCC_FLV1:  Result := FOURCC_NAME_FLV1;
    FOURCC_s263:  Result := FOURCC_NAME_s263;
    FOURCC_HVC1:  Result := FOURCC_NAME_HVC1;
  else
    result := 'Unknown video format';
  end;
end;
// sb, lee end

  {$NODEFINE MAKEFOURCC}
  function MAKEFOURCC(ch0, ch1, ch2, ch3: AnsiChar): Cardinal;
  begin
    result := Cardinal(BYTE(ch0)) or
    (Cardinal(BYTE(ch1)) shl 8)   or
    (Cardinal(BYTE(ch2)) shl 16)  or
    (Cardinal(BYTE(ch3)) shl 24)
  end;

  function GetErrorString(hr: HRESULT): string;
  var buffer: array[0..254] of char;
  begin
  {$IFDEF NOTUSEQUARTZLIB}
    FillChar(buffer, 255, #0);
  {$ELSE}
    AMGetErrorText(hr,@buffer,255);
  {$ENDIF}
    result := buffer;
  end;

  function GetMediaTypeDescription(MediaType: PAMMediaType): string;
  begin
    // major types
    result := 'Major Type: ';
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_AnalogAudio)   then result := result+'AnalogAudio'   else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_AnalogVideo)   then result := result+'Analogvideo'   else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_Audio)         then result := result+'Audio'         else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_AUXLine21Data) then result := result+'AUXLine21Data' else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_File)          then result := result+'File'          else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_Interleaved)   then result := result+'Interleaved'   else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_LMRT)          then result := result+'LMRT'          else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_Midi)          then result := result+'Midi'          else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_MPEG2_PES)     then result := result+'MPEG2_PES'     else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_ScriptCommand) then result := result+'ScriptCommand' else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_Stream)        then result := result+'Stream'        else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_Text)          then result := result+'Text'          else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_Timecode)      then result := result+'Timecode'      else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_URL_STREAM)    then result := result+'URL_STREAM'    else
    if IsEqualGUID(MediaType.majortype,MEDIATYPE_Video)         then result := result+'Video'         else
       result := result+'UnKnown ';
    // sub types
    result := result + ' - Sub Type: ';
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_CLPL) then result := result+'CLPL' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_YUYV) then result := result+'YUYV' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_IYUV) then result := result+'IYUV' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_YVU9) then result := result+'YVU9' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_Y411) then result := result+'Y411' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_Y41P) then result := result+'Y41P' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_YUY2) then result := result+'YUY2' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_YVYU) then result := result+'YVYU' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_UYVY) then result := result+'UYVY' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_Y211) then result := result+'Y211' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_YV12) then result := result+'YV12' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_CLJR) then result := result+'CLJR' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_IF09) then result := result+'IF09' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_CPLA) then result := result+'CPLA' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MJPG) then result := result+'MJPG' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_TVMJ) then result := result+'TVMJ' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_WAKE) then result := result+'WAKE' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_CFCC) then result := result+'CFCC' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_IJPG) then result := result+'IJPG' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_Plum) then result := result+'Plum' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DVCS) then result := result+'DVCS' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DVSD) then result := result+'DVSD' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MDVF) then result := result+'MDVF' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_RGB1) then result := result+'RGB1' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_RGB4) then result := result+'RGB4' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_RGB8) then result := result+'RGB8' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_RGB565) then result := result+'RGB565' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_RGB555) then result := result+'RGB555' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_RGB24) then result := result+'RGB24' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_RGB32) then result := result+'RGB32' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_ARGB32) then result := result+'ARGB32' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_Overlay) then result := result+'Overlay' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG1Packet) then result := result+'MPEG1Packet' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG1Payload) then result := result+'MPEG1Payload' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG1AudioPayload) then result := result+'MPEG1AudioPayload' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG1System) then result := result+'MPEG1System' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG1VideoCD) then result := result+'MPEG1VideoCD' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG1Video) then result := result+'MPEG1Video' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG1Audio) then result := result+'MPEG1Audio' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_Avi) then result := result+'Avi' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_Asf) then result := result+'Asf' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_QTMovie) then result := result+'QTMovie' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_QTRpza) then result := result+'QTRpza' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_QTSmc) then result := result+'QTSmc' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_QTRle) then result := result+'QTRle' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_QTJpeg) then result := result+'QTJpeg' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_PCMAudio_Obsolete) then result := result+'PCMAudio_Obsolete' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_PCM) then result := result+'PCM' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_WAVE) then result := result+'WAVE' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AU) then result := result+'AU' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AIFF) then result := result+'AIFF' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_dvsd_) then result := result+'dvsd_' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_dvhd) then result := result+'dvhd' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_dvsl) then result := result+'dvsl' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_Line21_BytePair) then result := result+'Line21_BytePair' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_Line21_GOPPacket) then result := result+'Line21_GOPPacket' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_Line21_VBIRawData) then result := result+'Line21_VBIRawData' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DRM_Audio) then result := result+'DRM_Audio' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_IEEE_FLOAT) then result := result+'IEEE_FLOAT' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DOLBY_AC3_SPDIF) then result := result+'DOLBY_AC3_SPDIF' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_RAW_SPORT) then result := result+'RAW_SPORT' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_SPDIF_TAG_241h) then result := result+'SPDIF_TAG_241h' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DssVideo) then result := result+'DssVideo' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DssAudio) then result := result+'DssAudio' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_VPVideo) then result := result+'VPVideo' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_VPVBI) then result := result+'VPVBI' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_NTSC_M) then result := result+'AnalogVideo_NTSC_M' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_PAL_B) then result := result+'AnalogVideo_PAL_B' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_PAL_D) then result := result+'AnalogVideo_PAL_D' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_PAL_G) then result := result+'AnalogVideo_PAL_G' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_PAL_H) then result := result+'AnalogVideo_PAL_H' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_PAL_I) then result := result+'AnalogVideo_PAL_I' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_PAL_M) then result := result+'AnalogVideo_PAL_M' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_PAL_N) then result := result+'AnalogVideo_PAL_N' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_PAL_N_COMBO) then result := result+'AnalogVideo_PAL_N_COMBO' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_SECAM_B) then result := result+'AnalogVideo_SECAM_B' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_SECAM_D) then result := result+'AnalogVideo_SECAM_D' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_SECAM_G) then result := result+'AnalogVideo_SECAM_G' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_SECAM_H) then result := result+'AnalogVideo_SECAM_H' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_SECAM_K) then result := result+'AnalogVideo_SECAM_K' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_SECAM_K1) then result := result+'AnalogVideo_SECAM_K1' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_AnalogVideo_SECAM_L) then result := result+'AnalogVideo_SECAM_L' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG2_VIDEO) then result := result+'MPEG2_VIDEO' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG2_PROGRAM) then result := result+'MPEG2_PROGRAM' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG2_TRANSPORT) then result := result+'MPEG2_TRANSPORT' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MPEG2_AUDIO) then result := result+'MPEG2_AUDIO' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DOLBY_AC3) then result := result+'DOLBY_AC3' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DVD_SUBPICTURE) then result := result+'DVD_SUBPICTURE' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DVD_LPCM_AUDIO) then result := result+'DVD_LPCM_AUDIO' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DTS) then result := result+'DTS' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_SDDS) then result := result+'SDDS' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DVD_NAVIGATION_PCI) then result := result+'PCI' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DVD_NAVIGATION_DSI) then result := result+'DSI' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DVD_NAVIGATION_PROVIDER) then result := result+'PROVIDER' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_MP42) then result := result+'MS-MPEG4' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_DIVX) then result := result+'DIVX' else
    if IsEqualGUID(MediaType.subtype,MEDIASUBTYPE_VOXWARE) then result := result+'VOXWARE_MetaSound' else
       result := result+'UnKnown ';

  // format
    result := result+ ' Format: ';
    if IsEqualGUID(MediaType.formattype,FORMAT_VideoInfo) then
    begin
      result := result+'VideoInfo ';
      if ((MediaType.cbFormat > 0) and assigned(MediaType.pbFormat)) then
      with PVideoInfoHeader(MediaType.pbFormat)^.bmiHeader do
      result := result + format('%s %dX%d, %d bits',
        [GetFOURCC(biCompression), biWidth, biHeight, biBitCount]);
    end
    else
    begin
      if IsEqualGUID(MediaType.formattype,FORMAT_VideoInfo2) then
      begin
        result := result+'VideoInfo2 ';
        if ((MediaType.cbFormat > 0) and assigned(MediaType.pbFormat)) then
        with PVideoInfoHeader2(MediaType.pbFormat)^.bmiHeader do
        result := result + format('%s %dX%d, %d bits',
          [GetFOURCC(biCompression), biWidth, biHeight, biBitCount]);
      end
      else
      begin
        if IsEqualGUID(MediaType.formattype,FORMAT_WaveFormatEx) then
        begin
          result := result+'WaveFormatEx: ';
          if ((MediaType.cbFormat > 0) and assigned(MediaType.pbFormat)) then
          begin
            case PWaveFormatEx(MediaType.pbFormat)^.wFormatTag of
              $0001: result := result+'PCM';  // common
              $0002: result := result+'ADPCM';
              $0003: result := result+'IEEE_FLOAT';
              $0005: result := result+'IBM_CVSD';
              $0006: result := result+'ALAW';
              $0007: result := result+'MULAW';
              $0010: result := result+'OKI_ADPCM';
              $0011: result := result+'DVI_ADPCM';
              $0012: result := result+'MEDIASPACE_ADPCM';
              $0013: result := result+'SIERRA_ADPCM';
              $0014: result := result+'G723_ADPCM';
              $0015: result := result+'DIGISTD';
              $0016: result := result+'DIGIFIX';
              $0017: result := result+'DIALOGIC_OKI_ADPCM';
              $0018: result := result+'MEDIAVISION_ADPCM';
              $0020: result := result+'YAMAHA_ADPCM';
              $0021: result := result+'SONARC';
              $0022: result := result+'DSPGROUP_TRUESPEECH';
              $0023: result := result+'ECHOSC1';
              $0024: result := result+'AUDIOFILE_AF36';
              $0025: result := result+'APTX';
              $0026: result := result+'AUDIOFILE_AF10';
              $0030: result := result+'DOLBY_AC2';
              $0031: result := result+'GSM610';
              $0032: result := result+'MSNAUDIO';
              $0033: result := result+'ANTEX_ADPCME';
              $0034: result := result+'CONTROL_RES_VQLPC';
              $0035: result := result+'DIGIREAL';
              $0036: result := result+'DIGIADPCM';
              $0037: result := result+'CONTROL_RES_CR10';
              $0038: result := result+'NMS_VBXADPCM';
              $0039: result := result+'CS_IMAADPCM';
              $003A: result := result+'ECHOSC3';
              $003B: result := result+'ROCKWELL_ADPCM';
              $003C: result := result+'ROCKWELL_DIGITALK';
              $003D: result := result+'XEBEC';
              $0040: result := result+'G721_ADPCM';
              $0041: result := result+'G728_CELP';
              $0050: result := result+'MPEG';
              $0055: result := result+'MPEGLAYER3';
              $0060: result := result+'CIRRUS';
              $0061: result := result+'ESPCM';
              $0062: result := result+'VOXWARE';
              $0063: result := result+'CANOPUS_ATRAC';
              $0064: result := result+'G726_ADPCM';
              $0065: result := result+'G722_ADPCM';
              $0066: result := result+'DSAT';
              $0067: result := result+'DSAT_DISPLAY';
              $0075: result := result+'VOXWARE'; // aditionnal  ???
              $0080: result := result+'SOFTSOUND';
              $0100: result := result+'RHETOREX_ADPCM';
              $0200: result := result+'CREATIVE_ADPCM';
              $0202: result := result+'CREATIVE_FASTSPEECH8';
              $0203: result := result+'CREATIVE_FASTSPEECH10';
              $0220: result := result+'QUARTERDECK';
              $0300: result := result+'FM_TOWNS_SND';
              $0400: result := result+'BTV_DIGITAL';
              $1000: result := result+'OLIGSM';
              $1001: result := result+'OLIADPCM';
              $1002: result := result+'OLICELP';
              $1003: result := result+'OLISBC';
              $1004: result := result+'OLIOPR';
              $1100: result := result+'LH_CODEC';
              $1400: result := result+'NORRIS';
            else
              result := result+'Unknown';
            end;

            with PWaveFormatEx(MediaType.pbFormat)^ do
            result := result + format(', %d Hertz, %d Bits, %d Channels',
              [nSamplesPerSec, wBitsPerSample, nChannels]);
          end;
        end
        else
        begin
          if IsEqualGUID(MediaType.formattype,FORMAT_MPEGVideo) then
          begin
            result := result+'MPEGVideo ';
            if ((MediaType.cbFormat > 0) and assigned(MediaType.pbFormat)) then
            with PMPEG1VIDEOINFO(MediaType.pbFormat)^.hdr.bmiHeader do
              result := result + format('%s %dX%d, %d bits',
              [GetFOURCC(biCompression), biWidth, biHeight, biBitCount]);

          end
          else
          begin
            if IsEqualGUID(MediaType.formattype,FORMAT_MPEG2Video) then
            begin
              result := result+'MPEGStreams ';
              if ((MediaType.cbFormat > 0) and assigned(MediaType.pbFormat)) then
              with PMPEG2VIDEOINFO(MediaType.pbFormat)^.hdr.bmiHeader do
                result := result + format('%s %dX%d, %d bits',
                [GetFOURCC(biCompression), biWidth, biHeight, biBitCount]);
            end
            else
            begin  // todo
              if IsEqualGUID(MediaType.formattype,FORMAT_DvInfo)        then result := result+'DvInfo' else
              if IsEqualGUID(MediaType.formattype,FORMAT_MPEGStreams)   then result := result+'MPEGStreams' else
              if IsEqualGUID(MediaType.formattype,FORMAT_DolbyAC3)      then result := result+'DolbyAC3' else
              if IsEqualGUID(MediaType.formattype,FORMAT_MPEG2Audio)    then result := result+'MPEG2Audio' else
              if IsEqualGUID(MediaType.formattype,FORMAT_DVD_LPCMAudio) then result := result+'DVD_LPCMAudio' else
                result := result+'Unknown';
            end;
          end;
        end;
      end;
    end;
  end;

  function ShowFilterPropertyPage(parent: THandle; Filter: IBaseFilter;
    PropertyPage: TPropertyPage = ppDefault): HRESULT;
  var
    SpecifyPropertyPages : ISpecifyPropertyPages;
    CaptureDialog : IAMVfwCaptureDialogs;
    CompressDialog: IAMVfwCompressDialogs;
    CAGUID  :TCAGUID;
    FilterInfo: TFilterInfo;
    Code: Integer;
  begin
    result := S_FALSE;
    code := 0;
    if Filter = nil then exit;

    ZeroMemory(@FilterInfo, SizeOf(TFilterInfo));

    case PropertyPage of
      ppVFWCapDisplay: code := VfwCaptureDialog_Display;
      ppVFWCapFormat : code := VfwCaptureDialog_Format;
      ppVFWCapSource : code := VfwCaptureDialog_Source;
      ppVFWCompConfig: code := VfwCompressDialog_Config;
      ppVFWCompAbout : code := VfwCompressDialog_About;
    end;

    case PropertyPage of
      ppDefault:
        begin
          result := Filter.QueryInterface(IID_ISpecifyPropertyPages, SpecifyPropertyPages);
          if result <> S_OK then exit;
          result := SpecifyPropertyPages.GetPages(CAGUID);
          if result <> S_OK then exit;
          result := Filter.QueryFilterInfo(FilterInfo);
          if result = S_OK then
          begin
            result := OleCreatePropertyFrame(parent, 0, 0, FilterInfo.achName, 1, @Filter, CAGUID.cElems, CAGUID.pElems, 0, 0, nil );
            FilterInfo.pGraph := nil;
          end;
          if Assigned(CAGUID.pElems) then CoTaskMemFree(CAGUID.pElems);
          SpecifyPropertyPages := nil;
        end;
      ppVFWCapDisplay..ppVFWCapSource:
        begin
          result := Filter.QueryInterface(IID_IAMVfwCaptureDialogs,CaptureDialog);
          if (result <> S_OK) then exit;
          result := CaptureDialog.HasDialog(code);
          if result <> S_OK then exit;
          result := CaptureDialog.ShowDialog(code,parent);
          CaptureDialog := nil;
        end;
      ppVFWCompConfig..ppVFWCompAbout:
        begin
          result := Filter.QueryInterface(IID_IAMVfwCompressDialogs, CompressDialog);
          if (result <> S_OK) then exit;
          case PropertyPage of
            ppVFWCompConfig: result := CompressDialog.ShowDialog(VfwCompressDialog_QueryConfig, 0);
            ppVFWCompAbout : result := CompressDialog.ShowDialog(VfwCompressDialog_QueryAbout, 0);
          end;
          if result = S_OK then result := CompressDialog.ShowDialog(code,parent);
          CompressDialog := nil;
        end;
    end;
  end;

  function HaveFilterPropertyPage(Filter: IBaseFilter;
    PropertyPage: TPropertyPage = ppDefault): boolean;
  var
    SpecifyPropertyPages : ISpecifyPropertyPages;
    CaptureDialog : IAMVfwCaptureDialogs;
    CompressDialog: IAMVfwCompressDialogs;
    Code: Integer;
    HR: HRESULT;
  begin
    result := false;
    code := 0;
    if Filter = nil then exit;

    case PropertyPage of
      ppVFWCapDisplay: code := VfwCaptureDialog_Display;
      ppVFWCapFormat : code := VfwCaptureDialog_Format;
      ppVFWCapSource : code := VfwCaptureDialog_Source;
      ppVFWCompConfig: code := VfwCompressDialog_QueryConfig;
      ppVFWCompAbout : code := VfwCompressDialog_QueryAbout;
    end;

    case PropertyPage of
      ppDefault:
      begin
        result := Succeeded(Filter.QueryInterface(IID_ISpecifyPropertyPages, SpecifyPropertyPages));
        SpecifyPropertyPages := nil;
      end;
      ppVFWCapDisplay..ppVFWCapSource:
        begin
          HR := Filter.QueryInterface(IID_IAMVfwCaptureDialogs,CaptureDialog);
          if (HR <> S_OK) then exit;
          result := Succeeded(CaptureDialog.HasDialog(code));
          CaptureDialog := nil;
        end;
      ppVFWCompConfig..ppVFWCompAbout:
        begin
          HR := Filter.QueryInterface(IID_IAMVfwCompressDialogs, CompressDialog);
          if (HR <> S_OK) then exit;
          result := Succeeded(CompressDialog.ShowDialog(code,0));
          CompressDialog := nil;
        end;
    end;
  end;

  function ShowPinPropertyPage(parent: THandle; Pin: IPin): HRESULT;
  var
    SpecifyPropertyPages: ISpecifyPropertyPages;
    CAGUID :TCAGUID;
    PinInfo: TPinInfo;
  begin
    result := S_FALSE;
    if Pin = nil then exit;
    result := Pin.QueryInterface(IID_ISpecifyPropertyPages, SpecifyPropertyPages);
    if result <> S_OK then exit;
    result := SpecifyPropertyPages.GetPages(CAGUID);
    if result <> S_OK then
    begin
      SpecifyPropertyPages := nil;
      Exit;
    end;
    result := Pin.QueryPinInfo(PinInfo);
    if result <> S_OK then exit;
    try
      result := OleCreatePropertyFrame(parent, 0, 0, PinInfo.achName, 1, @Pin,
                                       CAGUID.cElems, CAGUID.pElems, 0, 0, nil);
    finally
      CoTaskMemFree(CAGUID.pElems);
      PinInfo.pFilter := nil;
    end;
    SpecifyPropertyPages := nil;
  end;

  function RefTimeToMiliSec(RefTime: int64): Cardinal;
  begin
    result := Cardinal(RefTime div 10000);
  end;

function RefTimeToSampleTime(RefTime: Int64): Double;
begin
  Result := RefTime / 10000000;
end;

function MiliSecToRefTime(Milisec: Int64): Int64;
begin
  Result := Milisec * 10000;
end;

function SampleTimeToRefTime(SampleTime: Double): Int64;
begin
  Result := Trunc(SampleTime * 10000000);
end;

// The mechanism for describing a bitmap format is with the BITMAPINFOHEADER
// This is really messy to deal with because it invariably has fields that
// follow it holding bit fields, palettes and the rest. This function gives
// the number of bytes required to hold a VIDEOINFO that represents it. This
// count includes the prefix information (like the rcSource rectangle) the
// BITMAPINFOHEADER field, and any other colour information on the end.
//
// WARNING If you want to copy a BITMAPINFOHEADER into a VIDEOINFO always make
// sure that you use the HEADER macro because the BITMAPINFOHEADER field isn't
// right at the start of the VIDEOINFO (there are a number of other fields),
//
//     CopyMemory(HEADER(pVideoInfo),pbmi,sizeof(BITMAPINFOHEADER));
//

  function GetBitmapFormatSize(const Header: TBitmapInfoHeader): Integer;
  var Size, Entries: Integer;
  begin
    // Everyone has this to start with this
    Size := SIZE_PREHEADER + Header.biSize;

    ASSERT(Header.biSize >= sizeof(TBitmapInfoHeader));

    // Does this format use a palette, if the number of colours actually used
    // is zero then it is set to the maximum that are allowed for that colour
    // depth (an example is 256 for eight bits). Truecolour formats may also
    // pass a palette with them in which case the used count is non zero

    // This would scare me.
    ASSERT((Header.biBitCount <= iPALETTE) or (Header.biClrUsed = 0));

    if ((Header.biBitCount <= iPALETTE) or BOOL(Header.biClrUsed)) then
    begin
        Entries := DWORD(1) shl Header.biBitCount;
        if BOOL(Header.biClrUsed) then Entries := Header.biClrUsed;
        Size := Size + Entries * sizeof(RGBQUAD);
    end;

    // Truecolour formats may have a BI_BITFIELDS specifier for compression
    // type which means that room for three DWORDs should be allocated that
    // specify where in each pixel the RGB colour components may be found

    if (Header.biCompression = BI_BITFIELDS) then Size := Size + SIZE_MASKS;
    result := Size;
  end;


  function GetSourceRectFromMediaType(const MediaType: TAMMediaType): TRect;
    function GetbmiHeader(const MediaType: TAMMediaType): PBitmapInfoHeader;
    begin
      result := nil;
      if MediaType.pbFormat = nil then exit;
      if (IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo) and
          (MediaType.cbFormat >= sizeof(TVIDEOINFOHEADER))) then
        result := @PVIDEOINFOHEADER(MediaType.pbFormat)^.bmiHeader
      else if (IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo2) and
               (MediaType.cbFormat >= sizeof(TVIDEOINFOHEADER2))) then
        result := @PVIDEOINFOHEADER2(MediaType.pbFormat)^.bmiHeader;
    end;
  var bih: PBITMAPINFOHEADER;
  begin
    ZeroMemory(@Result,SizeOf(TRect));
    if MediaType.pbFormat = nil then exit;
    if (IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo) and
        (MediaType.cbFormat >= sizeof(TVIDEOINFOHEADER))) then
      result := PVideoInfoHeader(MediaType.pbFormat)^.rcSource
    else if (IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo2) and
             (MediaType.cbFormat >= sizeof(TVIDEOINFOHEADER2))) then
      result := PVIDEOINFOHEADER2(MediaType.pbFormat)^.rcSource;
    if IsRectEmpty(result) then
    begin
      bih := GetbmiHeader(MediaType);
      if bih <> nil then
        SetRect(result, 0, 0, abs(bih.biWidth), abs(bih.biHeight));
    end;
  end;

  function StretchRect(R, IR: TRect): TRect;
  var
    iW, iH: Integer;
    rW, rH: Integer;
  begin
    iW := IR.Right - IR.Left;
    iH := IR.Bottom - IR.Top;
    rW := R.Right - R.Left;
    rH := R.Bottom - R.Top;
    if (rW / iW) < (rH / iH) then
      begin
        iH := MulDiv(iH, rW, iW);
        iW := MulDiv(iW, rW, iW);
      end
    else
      begin
        iW := MulDiv(iW, rH, iH);
        iH := MulDiv(iH, rH, iH);
      end;
    SetRect(Result, 0, 0, iW, iH);
    OffsetRect(Result, R.Left + (rW - iW) div 2, R.Top + (rH - iH) div 2);
  end;

  function CheckDSError(HR: HRESULT): HRESULT;
  var Excep: EDirectShowException;
  begin
    Result := HR;
    if Failed(HR) then
    begin
      Excep := EDirectShowException.Create(format(GetErrorString(HR)+' ($%x).',[HR]));
      Excep.ErrorCode := HR;
      raise Excep;
    end;
  end;

function WMWaveOutGetErrorText(Error: Integer): string;
var
  ErrMsg: array[0..255] of Char;
begin
  waveOutGetErrorText(Error, ErrMsg, Sizeof(ErrMsg));
  Result := StrPas(ErrMsg);
end;

function WMWaveInGetErrorText(Error: Integer): string;
var
  ErrMsg: array[0..255] of Char;
begin
  waveInGetErrorText(Error, ErrMsg, Sizeof(ErrMsg));
  Result := StrPas(ErrMsg);
end;

function IsValidTimeCode(ATC: String; AFrameRate: Double): Boolean;
var
  Hour, Minute, Second, Frame: Integer;
  RatePerFrame: Word;
  DropFrame: Boolean;
begin
  Result := True;

  DropFrame := //(AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);
  if RatePerFrame <= 0 then RatePerFrame := 1;

  try
    Hour   := StrToInt(Copy(ATC, 1, 2));
    Minute := StrToInt(Copy(ATC, 4, 2));
    Second := StrToInt(Copy(ATC, 7, 2));
    Frame  := StrToInt(Copy(ATC, 10, 2));
  except
    Result := False;
    exit;
  end;

  if (Hour < 0) or (Minute < 0) or (Second < 0) or (Frame < 0) then
  begin
    Result := False;
    exit;
  end;

  if (Minute >= 60) or (Second >= 60) or (Frame >= RatePerFrame) then
  begin
    Result := False;
    exit;
  end;

  if (DropFrame) then
  begin
{    if (AFrameRate = FrameRate23_98) and ((((Minute mod 5) <> 0) and (Second = 0) and (Frame in [0])) or
                                 (((Minute mod 5) = 0) and (Hour <> 0) and (Minute <> 0) and (Second = 0) and (Frame in [0..1]))) then
    begin
      Result := False;
      exit;
    end
    else} if (AFrameRate = FrameRate29_97) and (((Minute mod 10) <> 0) and (Second = 0) and (Frame in [0..1])) then
    begin
      Result := False;
      exit;
    end
    else if (AFrameRate = FrameRate59_94) and (((Minute mod 10) <> 0) and (Second = 0) and (Frame in [0..3])) then
    begin
      Result := False;
      exit;
    end;
  end;
end;

function FrameToTimeCode(AFrame: Integer; AFrameRate: Double): String;
const
  INIT_TIMECODE = '00:00:00:00';
var
  HH, MI, SS, FF: Integer;
  F: Integer;
  RatePerFrame: Word;
  DropFrame: Boolean;
  SampleTime: Double;
begin
  DropFrame := //(AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);
  if RatePerFrame <= 0 then RatePerFrame := 1;

  F := AFrame;

  if (F = 0) then
  begin
    Result := INIT_TIMECODE;
    exit;
  end;

  F := Abs(F);
  if DropFrame then
  begin
{    if (AFrameRate = FrameRate23_98) then
    begin
      HH := (F div 86328);
      F  := (F mod 86328);
      MI := (F div 1440);
      F  := (F mod 1440) + (((MI - (MI div 10)) + (MI div 10) * 2));
      if (F >= 1440) then
      begin
        Inc(MI);
        Dec(F, 1440);
        if (MI >= 60) then
        begin
          Inc(HH);
          Dec(MI, 60);
        end;

        if ((MI mod 5) <> 0) then F := F + 1
        else if (MI <> 0) and ((MI mod 5) = 0) then F := F + 2;
      end;
    end
    else} if (AFrameRate = FrameRate29_97) then
    begin
      HH := (F div 107892);
      F  := (F mod 107892);
      MI := (F div 1800);
      F  := (F mod 1800) + (((MI - (MI div 10)) * 2));
      if (F >= 1800) then
      begin
        Inc(MI);
        Dec(F, 1800);
        if (MI >= 60) then
        begin
          Inc(HH);
          Dec(MI, 60);
        end;

        if ((MI mod 10) <> 0) then F := F + 2;
      end;
    end
    else if (AFrameRate = FrameRate59_94) then
    begin
      HH := (F div 215784);
      F  := (F mod 215784);
      MI := (F div 3600);
      F  := (F mod 3600) + (((MI - (MI div 10)) * 4));
      if (F >= 3600) then
      begin
        Inc(MI);
        Dec(F, 3600);
        if (MI >= 60) then
        begin
          Inc(HH);
          Dec(MI, 60);
        end;

        if ((MI mod 10) <> 0) then F := F + 4;
      end;
    end;

    SS := (F div RatePerFrame);
    F  := (F mod RatePerFrame);
    FF := (F);

{    HH := Trunc(F / (AFrameRate * 3600));
//    F  := (F mod (AFrameRate * 3600));
    MI := Trunc((F - (HH * (AFrameRate * 3600))) / (AFrameRate * 60));

{    if (AFrameRate = FrameRate23_98) and ((MI mod 5) <> 0) then F := (F mod (RatePerFrame * 60)) + 1
    else if (AFrameRate = FrameRate23_98) and (AFrame <> 1) and ((MI mod 5) = 0) then F := (F mod (RatePerFrame * 60)) + 2
    else if (AFrameRate = FrameRate29_97) and ((MI mod 10) <> 0) then F := (F mod (RatePerFrame * 60)) + 2
    else if (AFrameRate = FrameRate59_94) and ((MI mod 10) <> 0) then F := (F mod (RatePerFrame * 60)) + 4
    else F := (F mod (RatePerFrame * 60)); }
{    SS := Trunc(F - (HH * (AFrameRate * 3600)) - (MI * (AFrameRate * 60)) / AFrameRate);
    F := Trunc(F - (HH * (AFrameRate * 3600)) - (MI * (AFrameRate * 60)) - (SS * AFrameRate));

    if (F >= (RatePerFrame * 60)) then
    begin
      Inc(MI);
      Dec(F, (RatePerFrame * 60));
      if MI > 60 then
      begin
        Inc(HH);
        Dec(MI, 60);
      end;

      if (AFrameRate = FrameRate23_98) and ((MI mod 5) <> 0) then F := F + 1
      else if (AFrameRate = FrameRate23_98) and (AFrame <> 1) and ((MI mod 5) = 0) then F := F + 2
      else if (AFrameRate = FrameRate29_97) and ((MI mod 10) <> 0) then F := F + 2
      else if (AFrameRate = FrameRate59_94) and ((MI mod 10) <> 0) then F := F + 4;
    end;  }
  end
  else
  begin
    if (AFrameRate = FrameRate23_98) or
       (AFrameRate = FrameRate23_976) then
      SampleTime := F / RatePerFrame
    else
      SampleTime := F / AFrameRate;

    HH := (Trunc(SampleTime) div 3600);
    SampleTime := (SampleTime - (HH * 3600));
    MI := (Trunc(SampleTime) div 60);
    SampleTime := (SampleTime - (MI * 60));
    SS := (Trunc(SampleTime));
    SampleTime := (SampleTime - SS);
    FF := Round(SampleTime * RatePerFrame);

    if (FF >= RatePerFrame) then
    begin
      FF := 0;
      Inc(SS);

      if (SS >= 60) then
      begin
        Inc(MI);
        SS := 0;
      end;

      if (MI >= 60) then
      begin
        Inc(HH);
        MI := 0;
      end;
    end;
  end;

  if HH < 100 then
    Result := Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF])
  else
    Result := Format('%.3d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]);

  if (AFrame < 0) then
    Result := '-' + Result;
end;

function FrameToSampleTime(AFrame: Integer; AFrameRate: Double): Double;
const
  INIT_TIMECODE = '00:00:00:00';
var
  HH, MI, SS, FF: Integer;
  F: Integer;
  RatePerFrame: Word;
  DropFrame: Boolean;
  TC: String;
begin
  TC := FrameToTimeCode(AFrame, AFrameRate);
  Result := TimecodeToSampleTime(TC, AFrameRate);

{  OutputDebugString(PWideChar(FloatToStr(Result)));

  exit;
  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);
  if RatePerFrame <= 0 then RatePerFrame := 1;

  F := AFrame;

  if F <= 0 then
  begin
    Result := 0;
    exit;
  end;

//  if F > 0 then F := F - 1;
  if DropFrame then
  begin
    if (AFrameRate = FrameRate23_98) then
    begin
      HH := (F div 86328);
      F  := (F mod 86328);
      MI := (F div 1440);
      F  := (F mod 1440) + (((MI - (MI div 10)) + (MI div 10) * 2));
      if (F >= 1440) then
      begin
        Inc(MI);
        Dec(F, 1440);
        if MI > 60 then
        begin
          Inc(HH);
          Dec(MI, 60);
        end;

        if ((MI mod 5) <> 0) then F := F + 1
        else if (MI <> 0) and ((MI mod 5) = 0) then F := F + 2;
      end;
    end
    else if (AFrameRate = FrameRate29_97) then
    begin
      HH := (F div 107892);
      F  := (F mod 107892);
      MI := (F div 1800);
      F  := (F mod 1800) + (((MI - (MI div 10)) * 2));
      if (F >= 1800) then
      begin
        Inc(MI);
        Dec(F, 1800);
        if MI > 60 then
        begin
          Inc(HH);
          Dec(MI, 60);
        end;

        if ((MI mod 10) <> 0) then F := F + 2;
      end;
    end
    else if (AFrameRate = FrameRate59_94) then
    begin
      HH := (F div 215784);
      F  := (F mod 215784);
      MI := (F div 3600);
      F  := (F mod 3600) + (((MI - (MI div 10)) * 4));
      if (F >= 3600) then
      begin
        Inc(MI);
        Dec(F, 3600);
        if MI > 60 then
        begin
          Inc(HH);
          Dec(MI, 60);
        end;

        if ((MI mod 10) <> 0) then F := F + 4;
      end;
    end;
  end
  else
  begin
    HH := (F div (RatePerFrame * 3600));
    F  := (F mod (RatePerFrame * 3600));
    MI := (F div (RatePerFrame * 60));
    F  := (F mod (RatePerFrame * 60));
  end;
  SS := (F div RatePerFrame);
  F  := (F mod RatePerFrame);
  FF := (F);

  if DropFrame then
  begin
    if AFrameRate <> 0 then
      Result := (HH * (3600) + MI * (60) + SS + (FF / AFrameRate))
    else
      Result := (HH * (3600) + MI * (60) + SS);
  end
  else
  begin
    if RatePerFrame <> 0 then
      Result := (HH * (3600) + MI * (60) + SS + (FF / RatePerFrame))
    else
      Result := (HH * (3600) + MI * (60) + SS);
  end;

  exit;
  Result := 0;
  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);

  F := AFrame;

//  if F > 0 then F := F - 1;
  Result := F * (1/ AFrameRate);
  exit;
  HH := (F div (RatePerFrame * 3600));
  F  := (F mod (RatePerFrame * 3600));
  MI := (F div (RatePerFrame * 60));
  F  := (F mod (RatePerFrame * 60));
  SS := (F div RatePerFrame);
  F  := (F mod RatePerFrame);
  FF := (F);

  if (DropFrame) then
  begin
    if (AFrameRate = FrameRate23_98) and (FF = 0) and (SS = 0) and ((MI mod 5) <> 0) then FF := 1
    else if (AFrameRate = FrameRate23_98) and (HH <> 0) and (MI <> 0) and (FF = 0) and (SS = 0) and ((MI mod 5) = 0) then FF := 2
    else if (AFrameRate = FrameRate29_97) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 2
    else if (AFrameRate = FrameRate59_94) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 4;

    if AFrameRate <> 0 then
      Result := (HH * (3600) + MI * (60) + SS + (FF / AFrameRate))
    else
      Result := (HH * (3600) + MI * (60) + SS);
  end
  else
  begin
    if RatePerFrame <> 0 then
      Result := (HH * (3600) + MI * (60) + SS + (FF / RatePerFrame))
    else
      Result := (HH * (3600) + MI * (60) + SS);
  end; }
end;

function SampleTimeToTimeCode(ASampleTime: Double; AFrameRate: Double): String;
var
  HH, MI, SS, FF: Integer;
  MSec: Integer;
  MilliSec: Double;
  RatePerFrame: Word;
  DropFrame: Boolean;
begin
  Result := FrameToTimeCode(Round(ASampleTime * AFrameRate), AFrameRate);
  exit;

  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);
  if (RatePerFrame <= 0) then RatePerFrame := 1;

  MilliSec := Abs(ASampleTime * 1000);
  MSec := Trunc(MilliSec);
  HH   := MSec div 3600000;
  MSec := MSec mod 3600000;
  MI   := MSec div 60000;
  MSec := MSec mod 60000;
  SS   := MSec div 1000;
  MSec := MSec mod 1000;

  FF := Round(MSec * AFrameRate / 1000);

  if (DropFrame) then
  begin
    if (AFrameRate = FrameRate23_98) and (FF = 0) and (SS = 0) and ((MI mod 5) <> 0) then FF := 1
    else if (AFrameRate = FrameRate23_98) and (ASampleTime <> 0) and (FF in [0..1]) and (SS = 0) and ((MI mod 5) = 0) then FF := 2
    else if (AFrameRate = FrameRate29_97) and (FF in [0..1]) and (SS = 0) and ((MI mod 10) <> 0) then FF := 2
    else if (AFrameRate = FrameRate59_94) and (FF in [0..3]) and (SS = 0) and ((MI mod 10) <> 0) then FF := 4;
{    if (AFrameRate = FrameRate23_98) then
    begin
      if (SS = 0) and ((MI mod 5) <> 0) then FF := FF + 1
      else if (ASampleTime <> 0) and (SS = 0) and ((MI mod 5) = 0) then FF := FF + 2;

      if FF >= 24 then FF := 23;
    end
    else if (AFrameRate = FrameRate29_97) then
    begin
//      if (SS = 0) and ((MI mod 10) <> 0) then FF := FF + 2;

//      if FF >= 30 then FF := 29;
    end
    else if (AFrameRate = FrameRate59_94) then
    begin
      if (SS = 0) and ((MI mod 10) <> 0) then FF := FF + 4;

      if FF >= 60 then FF := 59;
    end; }
  end;

  if HH < 100 then
    Result := Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF])
  else
    Result := Format('%.3d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]);

  if (ASampleTime < 0) then
    Result := '-' + Result;
end;

function SampleTimeToFrame(ASampleTime: Double; AFrameRate: Double): Integer;
var
  HH, MI, SS, FF: Integer;
  MSec: Integer;
  MilliSec: Double;
  RatePerFrame: Word;
  DropFrame: Boolean;

  TC: String;
begin
  TC := SampleTimeToTimeCode(ASampleTime, AFrameRate);
  Result := TimecodeToFrame(TC, AFrameRate);

{  exit;
  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);
  if RatePerFrame <= 0 then RatePerFrame := 1;

  MilliSec := ASampleTime * 1000;
  MSec := Trunc(MilliSec);
  HH   := MSec div 3600000;
  MSec := MSec mod 3600000;
  MI   := MSec div 60000;
  MSec := MSec mod 60000;
  SS   := MSec div 1000;
  MSec := MSec mod 1000;

  FF := Round(MSec * AFrameRate / 1000);

//  Result := Trunc(ASampleTime * AFrameRate);
//  exit;
  if (DropFrame) then
  begin
    if (AFrameRate = FrameRate23_98) and (FF = 0) and (SS = 0) and ((MI mod 5) <> 0) then FF := 1
    else if (AFrameRate = FrameRate23_98) and (ASampleTime <> 0) and (FF in [0..1]) and (SS = 0) and ((MI mod 5) = 0) then FF := 2
    else if (AFrameRate = FrameRate29_97) and (FF in [0..1]) and (SS = 0) and ((MI mod 10) <> 0) then FF := 2
    else if (AFrameRate = FrameRate59_94) and (FF in [0..3]) and (SS = 0) and ((MI mod 10) <> 0) then FF := 4;

    if (AFrameRate = FrameRate23_98) then
    begin
      if (SS = 0) and ((MI mod 5) <> 0) then FF := FF + 1
      else if (ASampleTime <> 0) and (SS = 0) and ((MI mod 5) = 0) then FF := FF + 2;

      if FF >= 24 then FF := 23;
    end
    else if (AFrameRate = FrameRate29_97) then
    begin
      if (SS = 0) and ((MI mod 10) <> 0) then FF := FF + 2;

      if FF >= 30 then FF := 29;
    end
    else if (AFrameRate = FrameRate59_94) then
    begin
      if (SS = 0) and ((MI mod 10) <> 0) then FF := FF + 4;

      if FF >= 60 then FF := 59;
    end;
  end;

  Result := ((HH * 3600) + (MI * 60) + SS) * RatePerFrame + FF;//Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]); }
end;

function TimeCodeToSampleTime(ATC: String; AFrameRate: Double): Double;
var
  HH, MI, SS, FF: Integer;
  RatePerFrame: Word;
  DropFrame: Boolean;
  HHLen: Word;
begin
{  Result := 0;
  if Length(ATC) < 11 then exit;

  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);

  try
    HH := StrToInt(Copy(ATC, 1, 2));
    MI := StrToInt(Copy(ATC, 4, 2));
    SS := StrToInt(Copy(ATC, 7, 2));
    FF := StrToInt(Copy(ATC, 10, 2));

    if (DropFrame) then
    begin
      if (AFrameRate = FrameRate23_98) then
      begin
        if (FF = 0) and (SS = 0) and ((MI mod 5) <> 0) then FF := 1
        else if (MI <> 0) and (FF in [0..1]) and (SS = 0) and ((MI mod 5) = 0) then FF := 2
        else if FF >= 24 then FF := 23;
      end
      else if (AFrameRate = FrameRate29_97) then
      begin
        if (FF in [0..1]) and (SS = 0) and ((MI mod 10) <> 0) then FF := 2
        else if FF >= 30 then FF := 29;
      end
      else if (AFrameRate = FrameRate59_94) then
      begin
        if (FF in [0..3]) and (SS = 0) and ((MI mod 10) <> 0) then FF := 4
        else if FF >= 60 then FF := 59;
      end;

      if AFrameRate <> 0 then
        Result := (HH * (3600) + MI * (60) + SS + (FF / AFrameRate))
      else
        Result := (HH * (3600) + MI * (60) + SS);
    end
    else
    begin
      if RatePerFrame <> 0 then
        Result := (HH * (3600) + MI * (60) + SS + (FF / RatePerFrame))
      else
        Result := (HH * (3600) + MI * (60) + SS);
    end;
  except
    Result := 0;
  end;

  exit; }

  Result := TimecodeToFrame(ATC, AFrameRate) * (1 / AFrameRate);
  exit;


  Result := 0;
  if Length(ATC) < 11 then exit;

  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);
  if RatePerFrame <= 0 then RatePerFrame := 1;

  try
    HHLen := 2;
    if Length(ATC) >= 12 then
      HHLen := Length(ATC) - 9;

    HH := StrToInt(Copy(ATC, 1, HHLen));
    MI := StrToInt(Copy(ATC, HHLen + 2, 2));
    SS := StrToInt(Copy(ATC, HHLen + 5, 2));
    FF := StrToInt(Copy(ATC, HHLen + 8, 2));

    if (DropFrame) then
    begin
      if (AFrameRate = FrameRate23_98) and (FF = 0) and (SS = 0) and ((MI mod 5) <> 0) then FF := 1
      else if (AFrameRate = FrameRate23_98) and (HH <> 0) and (MI <> 0) and (FF = 0) and (SS = 0) and ((MI mod 5) = 0) then FF := 2
      else if (AFrameRate = FrameRate29_97) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 2
      else if (AFrameRate = FrameRate59_94) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 4;

{      if (AFrameRate = FrameRate29_97) then
      begin
        if (SS = 0) and ((MI mod 10) <> 0) then
          if (FF < 2) then FF := 0
          else FF := FF - 2;

        if FF >= 30 then FF := 29;
      end; }

      if AFrameRate <> 0 then
//        Result := (HH * (3600) + MI * (60) + SS + (FF / AFrameRate))
        Result := (HH * (3600) + MI * (60) + SS + (FF / RatePerFrame))
      else
        Result := (HH * (3600) + MI * (60) + SS);
    end
    else
    begin
      if FF >= RatePerFrame then FF := RatePerFrame - 1;

      if RatePerFrame <> 0 then
        Result := (HH * (3600) + MI * (60) + SS + (FF / RatePerFrame))
      else
        Result := (HH * (3600) + MI * (60) + SS);
    end;

    if (ATC[1] = '-') then
      Result := Result * -1;
  except
    Result := 0;
  end;
end;

function TimeCodeToFrame(ATC: String; AFrameRate: Double): Integer;
var
  HH, MI, SS, FF: Integer;
  RatePerFrame: Word;
  DropFrame: Boolean;
  HHLen: Word;
begin
  Result := 0;
  if Length(ATC) < 11 then exit;

  DropFrame := //(AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);
  if RatePerFrame <= 0 then RatePerFrame := 1;

  try
    HHLen := 2;
    if Length(ATC) >= 12 then
      HHLen := Length(ATC) - 9;

    HH := StrToInt(Copy(ATC, 1, HHLen));
    MI := StrToInt(Copy(ATC, HHLen + 2, 2));
    SS := StrToInt(Copy(ATC, HHLen + 5, 2));
    FF := StrToInt(Copy(ATC, HHLen + 8, 2));

    if (DropFrame) then
    begin
{      if (AFrameRate = FrameRate23_98) and (FF = 0) and (SS = 0) and ((MI mod 5) <> 0) then FF := 1
      else if (AFrameRate = FrameRate23_98) and (HH <> 0) and (MI <> 0) and (FF = 0) and (SS = 0) and ((MI mod 5) = 0) then FF := 2
      else if (AFrameRate = FrameRate29_97) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 2
      else if (AFrameRate = FrameRate59_94) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 4; }

{      if (AFrameRate = FrameRate23_98) then
      begin
        if (FF = 0) and (SS = 0) and ((MI mod 5) <> 0) then FF := 1
        else if (MI <> 0) and (FF in [0..1]) and (SS = 0) and ((MI mod 5) = 0) then FF := 2
        else if FF >= 24 then FF := 23;
        Result := (HH * 86328) + ((MI * 1440) - ((MI - (MI div 5)) + (MI div 5) * 2)) + (SS * RatePerFrame) + FF;
      end
      else }if (AFrameRate = FrameRate29_97) then
      begin
        if (FF in [0..1]) and (SS = 0) and ((MI mod 10) <> 0) then FF := 2
        else if FF >= 30 then FF := 29;
        Result := (HH * 107892) + ((MI * 1800) - ((MI - (MI div 10)) * 2)) + (SS * RatePerFrame) + FF;
      end
      else if (AFrameRate = FrameRate59_94) then
      begin
        if (FF in [0..3]) and (SS = 0) and ((MI mod 10) <> 0) then FF := 4
        else if FF >= 60 then FF := 59;
        Result := (HH * 215784) + ((MI * 3600) - ((MI - (MI div 10)) * 4)) + (SS * RatePerFrame) + FF;
      end;
    end
    else
    begin
      if FF >= RatePerFrame then FF := RatePerFrame - 1;

      if (AFrameRate = FrameRate23_98) or
         (AFrameRate = FrameRate23_976) then
        Result := Round((HH * 3600) + (MI * 60) + SS) * RatePerFrame + FF//Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]);
      else
        Result := Round(((HH * 3600) + (MI * 60) + SS) * AFrameRate) + FF;//Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]);
    end;

    if (ATC[1] = '-') then
      Result := Result * -1;
  except
    Result := 0;
  end;
end;

function GetMonikerByCLSID(CLSID: TGUID): IMoniker;
var
  I, J: Integer;
  AMoniker: IMoniker;
  Found: Boolean;
  SysDevEnum: TSysDevEnum;
begin
  SysDevEnum := TSysDevEnum.Create;
  Found := False;
  J := 0;
  for I := 0 to SysDevEnum.CountCategories - 1 do
  begin
    SysDevEnum.SelectIndexCategory(I);
    if SysDevEnum.CountFilters > 0 then
      for J := 0 to SysDevEnum.CountFilters - 1 do
      begin
        Found := IsEqualGUID(CLSID, SysDevEnum.Filters[J].CLSID);
        if Found then
        begin
          AMoniker := SysDevEnum.GetMoniker(J);
          Break;
        end;
      end;

    if Found then break;
  end;
  Result := AMoniker;
  AMoniker := nil;
  SysDevEnum.Free;
end;

procedure DrawParentImage(Control: TControl; Dest: TCanvas);
var
  SaveIndex: Integer;
  DC: HDC;
  Position: TPoint;
begin
  with Control do
  begin
    if Parent = nil then
      Exit;
    DC := Dest.Handle;
    SaveIndex := SaveDC(DC);
    {$IFDEF DFS_COMPILER_2}
    GetViewportOrgEx(DC, @Position);
    {$ELSE}
    GetViewportOrgEx(DC, Position);
    {$ENDIF}
    SetViewportOrgEx(DC, Position.X - Left, Position.Y - Top, nil);
    IntersectClipRect(DC, 0, 0, Parent.ClientWidth, Parent.ClientHeight);
    Parent.Perform(WM_ERASEBKGND, DC, 0);
    Parent.Perform(WM_PAINT, DC, 0);
    RestoreDC(DC, SaveIndex);
  end;
end;

procedure DrawBlendLine(ACanvas: TCanvas; ALeft, ATop, AWidth, AHeight: Integer; ABlendColor: TColor; ABlendFactor: Double);
var
  BR, BG, BB: Integer;
  DR, DG, DB: Double;

  X, Y: Integer;
  C: TColor;
  R, G, B: Integer;
begin
  BR :=(ABlendColor and $000000FF);          {Shift color value right by 0, 8, and 16 bit}
  BG :=((ABlendColor and $0000FF00) shr 8);  {positions to separate R,G,B colors}
  BB :=((ABlendColor and $00FF0000) shr 16);

  DR := ABlendFactor * BR;
  DG := ABlendFactor * BG;
  DB := ABlendFactor * BB;

  for X := ALeft to ALeft + AWidth - 1 do
  begin
    for Y := ATop to ATop + AHeight - 1 do
    begin
      C := ACanvas.Pixels[X, Y];

      R :=(C and $000000FF);          {Shift color value right by 0, 8, and 16 bit}
      G :=((C and $0000FF00) shr 8);  {positions to separate R,G,B colors}
      B :=((C and $00FF0000) shr 16);

      R:=round(((1 - ABlendFactor) * R) + DR);
      G:=round(((1 - ABlendFactor) * G) + DG);
      B:=round(((1 - ABlendFactor) * B) + DB);

      C := R + (G shl 8) + (B shl 16); {rebuild the the pixel}

      ACanvas.Pixels[X, Y]:= C;
    end;
  end;
end;

procedure Frame3DBorder (Canvas: TCanvas; Rect: TRect; TopColor, BottomColor: TColor; Width: Integer);

  procedure DoRect;
  var
    TopRight, BottomLeft: TPoint;
  begin
    with Canvas, Rect do
    begin
      TopRight.X := Right;
      TopRight.Y := Top;
      BottomLeft.X := Left;
      BottomLeft.Y := Bottom;
      Pen.Color := TopColor;
      PolyLine([BottomLeft, TopLeft, TopRight]);
      Pen.Color := BottomColor;
      Dec(BottomLeft.X);
      PolyLine([TopRight, BottomRight, BottomLeft]);
    end;
  end;

begin
  Canvas.Pen.Width := 1;
  Dec(Rect.Bottom); Dec(Rect.Right);
  while Width > 0 do
  begin
    Dec(Width);
    DoRect;
    InflateRect(Rect, -1, -1);
  end;
  Inc(Rect.Bottom); Inc(Rect.Right);
end;

function GetLocalIPAddress: String;
var
  WSAData: TWSAData;
  LocalName: array[0..255] of AnsiChar;
  Host: PHostEnt;
  Address: PChar;
begin
  Result := '';
  if (WSAStartup(MAKEWORD(1, 1), WSAData) <> 0) then exit;
  if (gethostname(LocalName, SizeOf(LocalName)) = SOCKET_ERROR) then exit;
  Host := gethostbyname(LocalName);
  if Host = nil then exit;
  Address := PChar(Host.h_addr_list^);
  Result := inet_ntoa(PInAddr(Address)^);
  WSACleanup();
end;


//-----------------------------------------------------------------------------
// Name: DXUtil_GetDXSDKMediaPath()
// Desc: Returns the DirectX SDK media path
//-----------------------------------------------------------------------------
function GetDXSDKMediaPath : String;
var
  strPath : array[1..MAX_PATH+10] of Char;
  Key : HKey;
  dwType, dwSize : DWord;
  lr : Longint;

  begin
    Key := 0;
    dwType := 0;
    dwSize := MAX_PATH;

    // Initialize to NULL
    strPath[1] := #0;

    // Open the appropriate registry key
    lr := RegOpenKeyEx(HKEY_LOCAL_MACHINE, 'Software\Microsoft\DirectX SDK',
      0, KEY_READ, Key);
    if(ERROR_SUCCESS <> lr) then
    begin
      Result := '';
      Exit;
    end;

    lr := RegQueryValueEx(Key, 'DX9SDK Samples Path', nil,
      @dwType, @strPath, @dwSize);

    if (ERROR_SUCCESS <> lr) then
    begin
      // Reset size field
      dwSize := MAX_PATH;
      lr := RegQueryValueEx(Key, 'DX81SDK Samples Path', nil,
        @dwType, @strPath, @dwSize);

      if (ERROR_SUCCESS <> lr) then
      begin
        // Reset size field
        dwSize := MAX_PATH;
        lr := RegQueryValueEx(Key, 'DX8SDK Samples Path', nil,
          @dwType, @strPath, @dwSize);

        if (ERROR_SUCCESS <> lr) then
        begin
          RegCloseKey(Key);
          Result := '';
          Exit;
        end;
      end;
    end;

    RegCloseKey(Key);
    Result := PChar(@strPath);
    Result := Result + '\Media\';
  end;

  function CopyScreenToBitmap(Rect : TRect; pData : PByte;
    pHeader : PBitmapInfo) : HBitmap;
  var
    // screen DC and memory DC
    hScrDC, hMemDC : HDC;
    // handles to deice-dependent bitmaps
    hBmp, hOldBmp : HBitmap;
     // coordinates of rectangle to grab
    nX, nY, nX2, nY2,
    // DIB width and height
    nWidth, nHeight,
    // screen resolution
    xScrn, yScrn : Integer;

  begin
    // check for an empty rectangle
    if IsRectEmpty(Rect) then
    begin
      Result := 0;
      Exit;
    end;

    // create a DC for the screen and create
    // a memory DC compatible to screen DC
    hScrDC := CreateDC('DISPLAY', nil, nil, nil);
    hMemDC := CreateCompatibleDC(hScrDC);

    // get points of rectangle to grab
    nX := Rect.Left;
    nY := Rect.Top;
    nX2:= Rect.Right;
    nY2:= Rect.Bottom;

    // get screen resolution
    xScrn := GetDeviceCaps(hScrDC, HORZRES);
    yScrn := GetDeviceCaps(hScrDC, VERTRES);

    //make sure bitmap rectangle is visible
    if (nX < 0) then
      nX := 0;
    if (nY < 0) then
      nY := 0;
    if (nX2 > xScrn) then
      nX2 := xScrn;
    if (nY2 > yScrn) then
      nY2 := yScrn;

    nWidth  := nX2 - nX;
    nHeight := nY2 - nY;

    // create a bitmap compatible with the screen DC
    hBmp := CreateCompatibleBitmap(hScrDC, nWidth, nHeight);

    // select new bitmap into memory DC
    hOldBmp := SelectObject(hMemDC, hBmp);

    // bitblt screen DC to memory DC
    BitBlt(hMemDC, 0, 0, nWidth, nHeight, hScrDC, nX, nY, SRCCOPY);

    // select old bitmap back into memory DC and get handle to
    // bitmap of the screen
    hBmp := SelectObject(hMemDC, hOldBmp);

    // Copy the bitmap data into the provided BYTE buffer
    GetDIBits(hScrDC, hBmp, 0, nHeight, pData, pHeader^, DIB_RGB_COLORS);

    // clean up
    DeleteDC(hScrDC);
    DeleteDC(hMemDC);

    // return handle to the bitmap
    Result := hBmp;
  end;

function GetResizeRegion(ASrcWidth, ASrcHeight, ADstWidth, ADstHeight: Integer; APixelAspectRatio: Double): TRect;
var
  W: Integer;
begin
  W := Round(ADstWidth * (ASrcHeight / ADstHeight) * APixelAspectRatio);
  Result := Rect(W div 2, 0, ASrcWidth - (W div 2), ASrcHeight);
end;

// *****************************************************************************
//  TSysDevEnum
// *****************************************************************************

  procedure TSysDevEnum.GetCat(catlist: TList; CatGUID: TGUID);
  var
    SysDevEnum : ICreateDevEnum;
    EnumCat    : IEnumMoniker;
    Moniker    : IMoniker;
    Fetched    : ULONG;
    PropBag    : IPropertyBag;
    {$IFDEF FPC}
    // martin begin
    Name       : variant;
    // martin end
    {$ELSE}
    Name       : olevariant;
    {$ENDIF}
    hr         : HRESULT;
    i          : integer;
  begin
    if catList.Count > 0 then
      for i := 0 to (catList.Count - 1) do
        if assigned(catList.Items[i]) then
          Dispose(PFilCatNode(catList.Items[i]));
    catList.Clear;
    CocreateInstance(CLSID_SystemDeviceEnum, nil, CLSCTX_INPROC, IID_ICreateDevEnum, SysDevEnum);
    hr := SysDevEnum.CreateClassEnumerator(CatGUID, EnumCat, 0);
    if (hr = S_OK) then
    begin
      // martin begin
      {$IFDEF FPC}
        while(EnumCat.Next(1, Moniker, Fetched) = S_OK) do
      {$ELSE}
        while(EnumCat.Next(1, Moniker, @Fetched) = S_OK) do
      {$ENDIF}
      // martin end
        begin
          Moniker.BindToStorage(nil, nil, IID_IPropertyBag, PropBag);
          new(ACategory);
          PropBag.Read('FriendlyName', Name, nil);
          ACategory^.FriendlyName := Name;
          if (PropBag.Read('CLSID',Name,nil) = S_OK) then
          begin
            try
              ACategory^.CLSID := StringToGUID(Name);
            except
              ACategory^.CLSID := GUID_NULL;
            end;
          end else
          begin
            ACategory^.CLSID := GUID_NULL;
          end;
          catlist.Add(ACategory);
          PropBag := nil;
          Moniker := nil;
        end;
    end;
    EnumCat :=nil;
    SysDevEnum :=nil;
  end;

  constructor TSysDevEnum.Create;
  begin
    FCategories := TList.Create;
    FFilters    := TList.Create;
    getcat(FCategories,CLSID_ActiveMovieCategories);
  end;

  constructor TSysDevEnum.create(guid: TGUID);
  begin
    FCategories := TList.Create;
    FFilters    := TList.Create;
    getcat(FCategories,CLSID_ActiveMovieCategories);
    SelectGUIDCategory(guid);
  end;

  destructor TSysDevEnum.Destroy;
  var i: integer;
  begin
    inherited Destroy;
    if FCategories.Count > 0 then
      for i := 0 to (FCategories.Count - 1) do
        if assigned(FCategories.Items[i]) then
          Dispose(PFilCatNode(FCategories.items[i]));
    FCategories.Clear;
    FreeAndNil(FCategories);
    if FFilters.Count > 0 then
      for i := 0 to (FFilters.Count - 1) do
        if assigned(FFilters.Items[i]) then
          Dispose(PFilCatNode(FFilters.Items[i]));
    FFilters.Clear;
    FreeAndNil(FFilters);
  end;

  function TSysDevEnum.GetCategory(item: integer): TFilCatNode;
  var PCategory: PFilCatNode;
  begin
    PCategory := FCategories.Items[item];
    result := PCategory^;
  end;

  function TSysDevEnum.GetFilter(item: integer): TFilCatNode;
  var PCategory: PFilCatNode;
  begin
    PCategory := FFilters.Items[item];
    result := PCategory^;
  end;

  function TSysDevEnum.GetCountCategories: integer;
  begin
    result := FCategories.Count;
  end;

  function TSysDevEnum.GetCountFilters: integer;
  begin
    result := FFilters.Count;
  end;

  // Find filter index by FriendlyName; -1, if not found
  function TSysDevEnum.FilterIndexOfFriendlyName(const FriendlyName: string): Integer;
  begin
    Result := FFilters.Count - 1;
    while (Result >= 0) and
          (AnsiCompareText(PFilCatNode(FFilters.Items[Result])^.FriendlyName, FriendlyName) <> 0) do
      Dec(Result);
  end;

  procedure TSysDevEnum.SelectGUIDCategory(GUID: TGUID);
  begin
    FGUID := GUID;
    getcat(FFilters,FGUID);
  end;

  procedure TSysDevEnum.SelectIndexCategory(index: integer);
  begin
    SelectGUIDCategory(Categories[index].CLSID);
  end;

  function TSysDevEnum.GetMoniker(index: integer): IMoniker;
  var
    SysDevEnum  : ICreateDevEnum;
    EnumCat     : IEnumMoniker;
    // martin begin
    {$IFDEF FPC}
    Fetched     : ULONG;
    {$ENDIF}
    // martin end
  begin
    result := nil;
   if ((index < CountFilters) and (index >= 0)) then
      begin
        CocreateInstance(CLSID_SystemDeviceEnum, nil, CLSCTX_INPROC, IID_ICreateDevEnum, SysDevEnum);
        SysDevEnum.CreateClassEnumerator(FGUID, EnumCat, 0);
        EnumCat.Skip(index);
        {$IFDEF FPC}
        // martin begin
        EnumCat.Next(1, Result, Fetched);
        // martin end
        {$ELSE}
        EnumCat.Next(1, Result, nil);
        {$ENDIF}
        EnumCat.Reset;
        SysDevEnum := nil;
        EnumCat    := nil;
      end
  end;

  function TSysDevEnum.GetBaseFilter(index: integer): IBaseFilter;
  var
    SysDevEnum  : ICreateDevEnum;
    EnumCat     : IEnumMoniker;
    Moniker     : IMoniker;
    // martin begin
    {$IFDEF FPC}
    Fetched     : ULONG;
    {$ENDIF}
    // martin end
  begin
    result := nil;
   if ((index < CountFilters) and (index >= 0)) then
      begin
        CocreateInstance(CLSID_SystemDeviceEnum, nil, CLSCTX_INPROC, IID_ICreateDevEnum, SysDevEnum);
        SysDevEnum.CreateClassEnumerator(FGUID, EnumCat, 0);
        EnumCat.Skip(index);
        {$IFDEF FPC}
        // martin begin
        EnumCat.Next(1, Result, Fetched);
        // martin end
        {$ELSE}
        EnumCat.Next(1, Result, nil);
        {$ENDIF}
        Moniker.BindToObject(nil, nil, IID_IBaseFilter, result);
        EnumCat.Reset;
        SysDevEnum := nil;
        EnumCat    := nil;
        Moniker    := nil;
      end
  end;

  function TSysDevEnum.GetBaseFilter(GUID: TGUID): IBaseFilter;
  var
    i: integer;
  begin
    result := nil;
    if countFilters > 0 then
    for i := 0 to CountFilters - 1 do
      if IsEqualGUID(GUID,Filters[i].CLSID) then
      begin
        result := GetBaseFilter(i);
        exit;
      end;
  end;

//******************************************************************************
//
//  TMixerDevEnum implementation
//
//******************************************************************************

constructor TMixerDevEnum.Create;
begin
  FMixerInfos := TList.Create;
  SetMixerInfoList(FMixerInfos);
end;

destructor TMixerDevEnum.Destroy;
var
  I: integer;
begin
  inherited Destroy;
  if FMixerInfos.Count > 0 then
    for I := 0 to (FMixerInfos.Count - 1) do
      if Assigned(FMixerInfos.Items[I]) then Dispose(FMixerInfos.Items[I]);
  FMixerInfos.Clear;
  FreeAndNil(FMixerInfos);
end;

procedure TMixerDevEnum.SetMixerInfoList(MixerInfoList: TList);
var
  I: Integer;
  MixerCaps: TMixerCaps;

  PItem: PMixerInfo;
begin
  for I := 0 to mixerGetNumDevs - 1 do
  begin
    if mixerGetDevCaps(I, @MixerCaps, SizeOf(TMixerCaps)) = MMSYSERR_NOERROR then
    begin
		  if MixerInfoList <> nil then
      begin
        New(PItem);
        PItem^.ManufactureID := MixerCaps.wMid;
        PItem^.ProductID := MixerCaps.wPid;
        PItem^.DriverVersion := MixerCaps.vDriverVersion;
        PItem^.ProductName := String(MixerCaps.szPName);
        PItem^.SupportBits := MixerCaps.fdwSupport;
        PItem^.DestinationsCount := MixerCaps.cDestinations;
        MixerInfoList.Add(PItem);
      end;
    end;
  end;
end;

function TMixerDevEnum.GetCount: Integer;
begin
  Result := FMixerInfos.Count;
end;

function TMixerDevEnum.GetMixerInfo(Item: Integer): PMixerInfo;
var
  PItem: PMixerInfo;
begin
  PItem := FMixerInfos.Items[Item];
  Result := PItem;
end;

//******************************************************************************
//
//  TWaveInDevEnum implementation
//
//******************************************************************************

constructor TWaveInDevEnum.Create;
begin
  FWaveInInfos := TList.Create;
  SetWaveInInfoList(FWaveInInfos);
end;

destructor TWaveInDevEnum.Destroy;
var
  I: integer;
begin
  inherited Destroy;
  if FWaveInInfos.Count > 0 then
    for I := 0 to (FWaveInInfos.Count - 1) do
      if Assigned(FWaveInInfos.Items[I]) then Dispose(FWaveInInfos.Items[I]);
  FWaveInInfos.Clear;
  FreeAndNil(FWaveInInfos);
end;

procedure TWaveInDevEnum.SetWaveInInfoList(WaveInInfoList: TList);
var
  I: Integer;
  WaveInCaps: TWaveInCaps;

  PItem: PWaveInInfo;
begin
  for I := 0 to waveInGetNumDevs - 1 do
  begin
    if waveInGetDevCaps(I, @WaveInCaps, SizeOf(TWaveInCaps)) = MMSYSERR_NOERROR then
    begin
		  if WaveInInfoList <> nil then
      begin
        New(PItem);
        PItem^.ManufactureID := WaveInCaps.wMid;
        PItem^.ProductID := WaveInCaps.wPid;
        PItem^.DriverVersion := WaveInCaps.vDriverVersion;
        PItem^.ProductName := String(WaveInCaps.szPName);
        PItem^.SupportFormat := WaveInCaps.dwFormats;
        PItem^.Channels := WaveInCaps.wChannels;
        PItem^.Reserved1 := WaveInCaps.wReserved1;
        WaveInInfoList.Add(PItem);
      end;
    end;
  end;
end;

function TWaveInDevEnum.GetCount: Integer;
begin
  Result := FWaveInInfos.Count;
end;

function TWaveInDevEnum.GetWaveInInfo(Item: Integer): PWaveInInfo;
var
  PItem: PWaveInInfo;
begin
  PItem := FWaveInInfos.Items[Item];
  Result := PItem;
end;

//******************************************************************************
//
//  TMediaType implementation
//
//******************************************************************************

  destructor TMediaType.Destroy;
  begin
    FreeMediaType(AMMediaType);
    dispose(AMMediaType);
    inherited Destroy;
  end;

  // copy constructor does a deep copy of the format block

  constructor TMediaType.Create;
  begin
    InitMediaType;
  end;

  constructor TMediaType.Create(majortype: TGUID);
  begin
    InitMediaType;
    AMMediaType.majortype := majortype;
  end;

  constructor TMediaType.Create(mediatype: PAMMediaType);
  begin
    InitMediaType;
    CopyMediaType(AMMediaType, mediatype);
  end;

  constructor TMediaType.Create(MTClass: TMediaType);
  begin
    InitMediaType;
    CopyMediaType(AMMediaType, MTClass.AMMediaType);
  end;

  procedure TMediaType.DefineProperties(Filer: TFiler);
    function DoWrite: Boolean;
    begin
      result := true;
      if Filer.Ancestor <> nil then
      begin
        Result := True;
        if Filer.Ancestor is TMediaType then
          Result := not Equal(TMediaType(Filer.Ancestor))
      end;
    end;
  begin
    Filer.DefineBinaryProperty('data', ReadData, WriteData, DoWrite);
  end;

  procedure TMediaType.ReadData(Stream: TStream);
  begin
    ResetFormatBuffer;
    Stream.Read(AMMediaType^, SizeOf(TAMMediaType));
    if FormatLength > 0 then
    begin
      AMMediaType.pbFormat := CoTaskMemAlloc(FormatLength);
      Stream.Read(AMMediaType.pbFormat^, FormatLength)
    end;
  end;

  procedure TMediaType.WriteData(Stream: TStream);
  begin
    Stream.Write(AMMediaType^, SizeOf(TAMMediaType));
    if FormatLength > 0 then
      Stream.Write(AMMediaType.pbFormat^, FormatLength);
  end;

  // copy MTClass.AMMediaType to current AMMediaType
  procedure TMediaType.Assign(Source: TPersistent);
  begin
    if Source is TMediaType then
    begin
      if (Source <> self) then
      begin
        FreeMediaType(AMMediaType);
        CopyMediaType(AMMediaType, TMediaType(Source).AMMediaType);
      end;
    end
    else
      inherited Assign(Source);
  end;

  // this class inherits publicly from AM_MEDIA_TYPE so the compiler could generate
  // the following assignment operator itself, however it could introduce some
  // memory conflicts and leaks in the process because the structure contains
  // a dynamically allocated block (pbFormat) which it will not copy correctly
  procedure TMediaType.Read(mediatype: PAMMediaType);
  begin
    if (mediatype <> self.AMMediaType) then
    begin
      FreeMediaType(AMMediaType);
      CopyMediaType(AMMediaType, mediatype);
    end;
  end;

  function TMediaType.Equal(MTClass: TMediaType): boolean;
  begin
    // I don't believe we need to check sample size or
    // temporal compression flags, since I think these must
    // be represented in the type, subtype and format somehow. They
    // are pulled out as separate flags so that people who don't understand
    // the particular format representation can still see them, but
    // they should duplicate information in the format block.
    result := ((IsEqualGUID(AMMediaType.majortype,MTClass.AMMediaType.majortype) = TRUE) and
        (IsEqualGUID(AMMediaType.subtype,MTClass.AMMediaType.subtype) = TRUE) and
        (IsEqualGUID(AMMediaType.formattype,MTClass.AMMediaType.formattype) = TRUE) and
        (AMMediaType.cbFormat = MTClass.AMMediaType.cbFormat) and
        ( (AMMediaType.cbFormat = 0) or
          (CompareMem(AMMediaType.pbFormat, MTClass.AMMediaType.pbFormat, AMMediaType.cbFormat))));
  end;

  // Check to see if they are equal
  function TMediaType.NotEqual(MTClass: TMediaType): boolean;
  begin
    if (self = MTClass) then
     result := FALSE
    else
     result := TRUE;
  end;

  // By default, TDSMediaType objects are initialized with a major type of GUID_NULL.
  // Call this method to determine whether the object has been correctly initialized.
  function TMediaType.IsValid: boolean;
  begin
    result := not IsEqualGUID(AMMediaType.majortype,GUID_NULL);
  end;

  // Determines if the samples have a fixed size or a variable size.
  function TMediaType.IsFixedSize: boolean;
  begin
    result := AMMediaType.bFixedSizeSamples;
  end;

  // Determines if the stream uses temporal compression.
  function TMediaType.IsTemporalCompressed: boolean;
  begin
    result := AMMediaType.bTemporalCompression;
  end;

  // If the sample size is fixed, returns the sample size in bytes. Otherwise,
  // returns zero.
  function TMediaType.GetSampleSize: ULONG;
  begin
    if IsFixedSize then
      result := AMMediaType.lSampleSize
    else
      result := 0;
  end;

  // If value of sz is zero, the media type uses variable sample sizes. Otherwise,
  // the sample size is fixed at sz bytes.
  procedure TMediaType.SetSampleSize(SZ: ULONG);
  begin
    if (sz = 0) then
    begin
      SetVariableSize;
    end
    else
    begin
      AMMediaType.bFixedSizeSamples := TRUE;
      AMMediaType.lSampleSize := sz;
    end;
  end;

  // Specifies that samples do not have a fixed size.
  procedure TMediaType.SetVariableSize;
  begin
    AMMediaType.bFixedSizeSamples := FALSE;
  end;

  // Specifies whether samples are compressed using temporal compression
  procedure TMediaType.SetTemporalCompression(bCompressed: boolean);
  begin
    AMMediaType.bTemporalCompression := bCompressed;
  end;

  // Retrieves a pointer to the format block.
  function TMediaType.Format: pointer;
  begin
    result := AMMediaType.pbFormat;
  end;

  //Retrieves the length of the format block.
  function TMediaType.FormatLength: ULONG;
  begin
    result := AMMediaType.cbFormat;
  end;

  function TMediaType.SetFormat(pFormat: pointer; length: ULONG): boolean;
  begin
    if (nil = AllocFormatBuffer(length)) then
    begin
       result := false;
       exit;
    end;
    ASSERT(AMMediatype.pbFormat<>nil);
    CopyMemory(AMMediatype.pbFormat,pFormat,length);
    result := true;
  end;

  // reset the format buffer
  procedure TMediaType.ResetFormatBuffer;
  begin
    if (AMMediaType.cbFormat <> 0) then
      CoTaskMemFree(AMMediaType.pbFormat);
    AMMediaType.cbFormat := 0;
    AMMediaType.pbFormat := nil;
  end;

  // allocate length bytes for the format and return a read/write pointer
  // If we cannot allocate the new block of memory we return NULL leaving
  // the original block of memory untouched (as does ReallocFormatBuffer)
  function TMediaType.AllocFormatBuffer(length: ULONG): pointer;
  var pNewFormat : pointer;
  begin
    ASSERT(length<>0);

    // do the types have the same buffer size
    if (AMMediaType.cbFormat = length) then
    begin
      result := AMMediaType.pbFormat;
      exit;
    end;

    // allocate the new format buffer
    pNewFormat := CoTaskMemAlloc(length);
    if (pNewFormat = nil) then
    begin
      if (length <= AMMediaType.cbFormat) then
      begin
        result :=  AMMediatype.pbFormat; //reuse the old block anyway.
        exit;
      end
      else
      begin
        result := nil;
        exit;
      end;
    end;

    // delete the old format
    if (AMMediaType.cbFormat <> 0) then
    begin
      ASSERT(AMMediaType.pbFormat<>nil);
      CoTaskMemFree(AMMediaType.pbFormat);
    end;

    AMMediaType.cbFormat := length;
    AMMediaType.pbFormat := pNewFormat;
    result := AMMediaType.pbFormat;
  end;

  // reallocate length bytes for the format and return a read/write pointer
  // to it. We keep as much information as we can given the new buffer size
  // if this fails the original format buffer is left untouched. The caller
  // is responsible for ensuring the size of memory required is non zero
  function TMediaType.ReallocFormatBuffer(length: ULONG): pointer;
  var pNewFormat: pointer;
  begin
    ASSERT(length<>0);

    // do the types have the same buffer size
    if (AMMediaType.cbFormat = length) then
    begin
      result := AMMediaType.pbFormat;
      exit;
    end;

    // allocate the new format buffer
    pNewFormat := CoTaskMemAlloc(length);
    if (pNewFormat = nil) then
    begin
      if (length <= AMMediaType.cbFormat) then
      begin
        result := AMMediaType.pbFormat; //reuse the old block anyway.
        exit;
      end
      else
      begin
        result := nil;
        exit;
      end;
    end;

    // copy any previous format (or part of if new is smaller)
    // delete the old format and replace with the new one
    if (AMMediaType.cbFormat <> 0) then
    begin
      ASSERT(AMMediaType.pbFormat<>nil);
      CopyMemory(pNewFormat, AMMediaType.pbFormat, min(length,AMMediaType.cbFormat));
      CoTaskMemFree(AMMediaType.pbFormat);
    end;

    AMMediaType.cbFormat := length;
    AMMediaType.pbFormat := pNewFormat;
    result := pNewFormat;
  end;

  // initialise a media type structure
  procedure TMediaType.InitMediaType;
  begin
    new(AMMediaType);
    ZeroMemory(AMMediaType, sizeof(TAMMediaType));
    AMMediaType.lSampleSize := 1;
    AMMediaType.bFixedSizeSamples := TRUE;
  end;

  //Determines if this media type matches a partially specified media type.
  function TMediaType.MatchesPartial(ppartial: TMediaType): boolean;
  begin
    if (not IsEqualGUID(ppartial.AMMediaType.majortype, GUID_NULL) and
        not IsEqualGUID(AMMediaType.majortype, ppartial.AMMediaType.majortype)) then
    begin
      result := false;
      exit;
    end;
    if (not IsEqualGUID(ppartial.AMMediaType.subtype, GUID_NULL) and
        not IsEqualGUID(AMMediaType.subtype, ppartial.AMMediaType.subtype)) then
    begin
      result := false;
      exit;
    end;

    if not IsEqualGUID(ppartial.AMMediaType.formattype, GUID_NULL) then
    begin
      // if the format block is specified then it must match exactly
      if not IsEqualGUID(AMMediaType.formattype, ppartial.AMMediaType.formattype) then
      begin
        result := FALSE;
        exit;
      end;
      if (AMMediaType.cbFormat <> ppartial.AMMediaType.cbFormat) then
      begin
        result := FALSE;
        exit;
      end;
        if ((AMMediaType.cbFormat <> 0) and
            (CompareMem(AMMediaType.pbFormat, ppartial.AMMediaType.pbFormat, AMMediaType.cbFormat) <> false)) then
        begin
          result := FALSE;
          exit;
        end;
    end;
    result := TRUE;
  end;

  // a partially specified media type can be passed to IPin::Connect
  // as a constraint on the media type used in the connection.
  // the type, subtype or format type can be null.
  function TMediaType.IsPartiallySpecified: boolean;
  begin
    if (IsEqualGUID(AMMediaType.majortype, GUID_NULL) or
        IsEqualGUID(AMMediaType.formattype, GUID_NULL)) then
    begin
      result := TRUE;
      exit;
    end
    else
    begin
      result := FALSE;
      exit;
    end;
  end;

  function TMediaType.GetMajorType: TGUID;
  begin
    result := AMMediaType.majortype;
  end;

  procedure TMediaType.SetMajorType(MT: TGUID);
  begin
    AMMediaType.majortype := MT;
  end;

  function TMediaType.GetSubType: TGUID;
  begin
    result := AMMediaType.subtype;
  end;

  procedure TMediaType.SetSubType(ST: TGUID);
  begin
    AMMediaType.subtype := ST;
  end;

  // set the type of the media type format block, this type defines what you
  // will actually find in the format pointer. For example FORMAT_VideoInfo or
  // FORMAT_WaveFormatEx. In the future this may be an interface pointer to a
  // property set. Before sending out media types this should be filled in.
  procedure TMediaType.SetFormatType(const GUID: TGUID);
  begin
    AMMediaType.formattype := GUID;
  end;

  function TMediaType.GetFormatType: TGUID;
  begin
    result := AMMediaType.formattype;
  end;

//******************************************************************************
//
//  TDSEnumMediaType Implementation
//
//******************************************************************************

  constructor TEnumMediaType.Create;
  begin
    FList      := TList.Create;
  end;

  constructor TEnumMediaType.Create(Pin: IPin);
  var EnumMT : IEnumMediaTypes;
      hr     : HRESULT;
  begin
    FList      := TList.Create;
    assert(pin <> nil,'IPin not assigned');
    hr := pin.EnumMediaTypes(EnumMT);
    if (hr <> S_OK) then exit;
    Create(ENumMT);
  end;

  constructor TEnumMediaType.Create(EnumMT: IEnumMediaTypes);
  var pmt: PAMMediaType;
  begin
    if (FList = nil) then FList := TList.Create;
    assert(EnumMT <> nil,'IEnumMediaType not assigned');
    while (EnumMT.Next(1,pmt,nil)= S_OK) do
    begin
      FList.Add(TMediaType.Create(pmt));
    end;
  end;

  constructor TEnumMediaType.Create(FileName: TFileName);
  begin
    FList := TList.Create;
    Assign(FileName);
  end;

  destructor TEnumMediaType.Destroy;
  begin
    Clear;
    FList.Free;
  end;

  procedure TEnumMediaType.Assign(Pin: IPin);
  var EnumMT : IEnumMediaTypes;
      hr     : HRESULT;
  begin
    Clear;
    assert(pin <> nil,'IPin not assigned');
    hr := pin.EnumMediaTypes(EnumMT);
    if (hr <> S_OK) then exit;
    Assign(ENumMT);
  end;

  procedure TEnumMediaType.Assign(EnumMT: IEnumMediaTypes);
  var pmt: PAMMediaType;
  begin
    if (count <> 0) then Clear;
    assert(EnumMT <> nil,'IEnumMediaType not assigned');
    while (EnumMT.Next(1,pmt,nil)= S_OK) do
    begin
      FList.Add(TMediaType.Create(pmt));
    end;
  end;

  procedure TEnumMediaType.Assign(FileName: TFileName);
  var
    MediaDet: IMediaDet;
    KeyProvider : IServiceProvider;
    hr: HRESULT;
    Streams: LongInt;
    i: longint;
    MediaType: TAMMediaType;
  begin
    Clear;
    hr := CoCreateInstance(CLSID_MediaDet, nil, CLSCTX_INPROC, IID_IMediaDet, MediaDet);
    // milenko start get rid of compiler warnings ...
    if (hr = S_OK) then
    begin
    end;
    // milenko end;
    assert(hr = S_OK, 'Media Detector not available');
    hr := MediaDet.put_Filename(FileName);
    if hr <> S_OK then
    begin
      MediaDet := nil;
      Exit;
    end;
    MediaDet.get_OutputStreams(Streams);
    if streams > 0 then
    begin
      for i := 0 to (streams - 1) do
      begin
        MediaDet.put_CurrentStream(i);
        MediaDet.get_StreamMediaType(MediaType);
        FList.Add(TMediaType.Create(@MediaType));
      end;
    end;
    KeyProvider := nil;
    MediaDet := nil;
  end;

  function TEnumMediaType.GetItem(Index: Integer): TMediaType;
  begin
    result := TMediaType(Flist.Items[index]);
  end;

  function TEnumMediaType.GetMediaDescription(Index: Integer): string;
  begin
    result := '';
    if ((index < count) and (index > -1)) then
      result := GetMediaTypeDescription(TMediaType(Flist.Items[index]).AMMediaType);
  end;

  procedure TEnumMediaType.SetItem(Index: Integer; Item: TMediaType);
  begin
    TMediaType(Flist.Items[index]).Assign(item);
  end;

  function TEnumMediaType.GetCount: integer;
  begin
    assert(FList<>nil,'TDSEnumMediaType not created');
    if (FList <> nil) then
      result := FList.Count
    else
      result := 0;
  end;

  function TEnumMediaType.Add(Item: TMediaType): Integer;
  begin
    result := FList.Add(Item);
  end;

  procedure TEnumMediaType.Clear;
  var i: Integer;
  begin
    if count <> 0 then
    for i := 0 to (count -1) do
    begin
      if (FList.Items[i]<>nil) then TMediaType(FList.Items[i]).Free;
    end;
    FList.Clear;
  end;

  procedure TEnumMediaType.Delete(Index: Integer);
  begin
    if (FList.Items[index]<>nil) then TMediaType(FList.Items[index]).Free;
    FList.Delete(index);
  end;

// *****************************************************************************
//  TDSFilterList implementation
// *****************************************************************************

  constructor TFilterList.Create(FilterGraph: IFilterGraph);
  begin
    inherited Create;
    Graph := FilterGraph;
    Update;
  end;

  destructor TFilterList.Destroy;
  begin
    inherited Destroy;
  end;

  procedure TFilterList.Update;
  var EnumFilters: IEnumFilters;
      Filter: IBaseFilter;
  begin
    if assigned(Graph) then
    Graph.EnumFilters(EnumFilters);
    while (EnumFilters.Next(1, Filter, nil) = S_OK) do add(Filter);
    EnumFilters := nil;
  end;

  procedure TFilterList.Assign(FilterGraph: IFilterGraph);
  begin
    Clear;
    Graph := FilterGraph;
    Update;
  end;

  function TFilterList.GetFilter(Index: Integer): IBaseFilter;
  begin
    result := get(index) as IBaseFilter;
  end;

  procedure TFilterList.PutFilter(Index: Integer; Item: IBaseFilter);
  begin
    put(index,Item);
  end;

  function TFilterList.First: IBaseFilter;
  begin
    result := GetFilter(0);
  end;

  function TFilterList.IndexOf(Item: IBaseFilter): Integer;
  begin
     result := inherited IndexOf(Item);
  end;

  function TFilterList.Add(Item: IBaseFilter): Integer;
  begin
    result := inherited Add(Item);
  end;

  procedure TFilterList.Insert(Index: Integer; Item: IBaseFilter);
  begin
    inherited Insert(index,item);
  end;

  function TFilterList.Last: IBaseFilter;
  begin
    result := inherited Last as IBaseFilter;
  end;

  function TFilterList.Remove(Item: IBaseFilter): Integer;
  begin
    result := inherited Remove(Item);
  end;

  function TFilterList.GetFilterInfo(index: integer): TFilterInfo;
  begin
    if assigned(items[index]) then items[index].QueryFilterInfo(result);
  end;

// *****************************************************************************
//  TPinList
// *****************************************************************************

  constructor TPinList.Create(BaseFilter: IBaseFilter);
  begin
    inherited Create;
    Filter := BaseFilter;
    Update;
  end;

  destructor TPinList.Destroy;
  begin
    Filter := nil;
    inherited Destroy;
  end;

  procedure TPinList.Update;
  var
    EnumPins : IEnumPins;
    Pin      : IPin;
  begin
    clear;
    if assigned(Filter) then Filter.EnumPins(EnumPins) else exit;
    while (EnumPins.Next(1, pin, nil) = S_OK) do add(Pin);
    EnumPins := nil;
  end;

  procedure TPinList.Assign(BaseFilter: IBaseFilter);
  begin
    Clear;
    Filter := BaseFilter;
    if Filter <> nil then Update;
  end;

  function TPinList.GetConnected(Index: Integer): boolean;
  var Pin: IPin;
  begin
    Items[Index].ConnectedTo(Pin);
    Result := (Pin <> nil);
  end;

  function TPinList.GetPin(Index: Integer): IPin;
  begin
    result := get(index) as IPin;
  end;

  procedure TPinList.PutPin(Index: Integer; Item: IPin);
  begin
    put(index,Item);
  end;

  function TPinList.First: IPin;
  begin
    result := GetPin(0);
  end;

  function TPinList.IndexOf(Item: IPin): Integer;
  begin
     result := inherited IndexOf(Item);
  end;

  function TPinList.Add(Item: IPin): Integer;
  begin
    result := inherited Add(Item);
  end;

  procedure TPinList.Insert(Index: Integer; Item: IPin);
  begin
    inherited Insert(index,item);
  end;

  function TPinList.Last: IPin;
  begin
    result := inherited Last as IPin;
  end;

  function TPinList.Remove(Item: IPin): Integer;
  begin
    result := inherited Remove(Item);
  end;

  function TPinList.GetPinInfo(index: integer): TPinInfo;
  begin
    if assigned(Items[index]) then Items[index].QueryPinInfo(result);
  end;

// *****************************************************************************
//  TPersistentMemory
// *****************************************************************************

  constructor TPersistentMemory.Create;
  begin
    FData := nil;
    FDataLength := 0;
  end;

  destructor TPersistentMemory.Destroy;
  begin
    AllocateMemory(0);
    inherited destroy;
  end;

  procedure TPersistentMemory.AllocateMemory(ALength: Cardinal);
  begin
    if (FDataLength > 0) and (FData <> nil) then
    begin
      FreeMem(FData, FDataLength);
      FData := nil;
      FDataLength := 0;
    end;
    if ALength > 0 then
      begin
        GetMem(FData, ALength);
        ZeroMemory(FData, ALength);
        FDataLength := ALength;
      end
  end;

  procedure TPersistentMemory.ReadData(Stream: TStream);
  var ALength: Cardinal;
  begin
    Stream.Read(ALength, SizeOf(Cardinal));
    AllocateMemory(ALength);
    if ALength > 0 then
      Stream.Read(FData^, ALength);
  end;

  procedure TPersistentMemory.WriteData(Stream: TStream);
  begin
    Stream.Write(FDataLength, SizeOf(Cardinal));
    if FDataLength > 0 then
      Stream.Write(FData^, FDataLength);
  end;

  procedure TPersistentMemory.Assign(Source: TPersistent);
  begin
    if Source is TPersistentMemory then
    begin
      if (Source <> self) then
      begin
        AllocateMemory(TPersistentMemory(Source).FDataLength);
        if FDataLength > 0 then
          move(TPersistentMemory(Source).FData^, FData^, FDataLength);
      end;
    end
    else
      inherited Assign(Source);
  end;

  procedure TPersistentMemory.AssignTo(Dest: TPersistent);
  begin
    Dest.Assign(self);
  end;

  function TPersistentMemory.Equal(Memory: TPersistentMemory): boolean;
  begin
    result := false;
    if (Memory.FDataLength > 0) and (Memory.FDataLength = FDataLength) and
       (Memory.FData <> nil) and (FData <> nil) then
    result := comparemem(Memory.FData, FData, FDataLength);
  end;

  procedure TPersistentMemory.DefineProperties(Filer: TFiler);
    function DoWrite: Boolean;
    begin
      result := true;
      if Filer.Ancestor <> nil then
      begin
        Result := True;
        if Filer.Ancestor is TPersistentMemory then
          Result := not Equal(TPersistentMemory(Filer.Ancestor))
      end;
    end;

  begin
    Filer.DefineBinaryProperty('data', ReadData, WriteData, DoWrite);
  end;

// *****************************************************************************
//  TBaseFilter
// *****************************************************************************

  procedure TBaseFilter.SetMoniker(Moniker: IMoniker);
  var
    MemStream    : TMemoryStream;
    AdaStream    : TStreamAdapter;
  begin
    if Moniker = nil then
    begin
      DataLength := 0;
      exit;
    end;
    MemStream := TMemoryStream.Create;
    AdaStream := TStreamAdapter.Create(MemStream, soReference);
    OleSaveToStream(Moniker, AdaStream);
    DataLength := MemStream.Size;
    move(MemStream.Memory^, Data^, DataLength);
    AdaStream.Free;
    MemStream.Free;
  end;

  function TBaseFilter.GetMoniker: IMoniker;
  var
    MemStream    : TMemoryStream;
    AdaStream    : TStreamAdapter;
  begin
    if DataLength > 0 then
      begin
        MemStream := TMemoryStream.Create;
        MemStream.SetSize(DataLength);
        move(Data^, MemStream.Memory^, DataLength);
        AdaStream := TStreamAdapter.Create(MemStream, soReference);
        OleLoadFromStream(AdaStream, IMoniker, result);
        AdaStream.Free;
        MemStream.Free;
      end
    else
      result := nil;
  end;

  function TBaseFilter.CreateFilter: IBaseFilter;
  var
    AMoniker     : IMoniker;
  begin
    AMoniker := Moniker;
    if AMoniker <> nil then
      begin
        AMoniker.BindToObject(nil, nil, IBaseFilter, result);
        AMoniker := nil;
      end
    else
      result := nil;
  end;

  {$IFDEF FPC}
  // martin begin
  function TBaseFilter.PropertyBag(Name: UnicodeString): Variant;
  // martin end
  {$ELSE}
  function TBaseFilter.PropertyBag(Name: UnicodeString): OleVariant;
  {$ENDIF}
  var
    AMoniker : IMoniker;
    PropBag  : IPropertyBag;
  begin
    AMoniker := Moniker;
    if AMoniker <> nil then
      begin
        AMoniker.BindToStorage(nil, nil, IID_IPropertyBag, PropBag);
        if PropBag <> nil then PropBag.Read(PWideChar(Name), result, nil);
        PropBag  := nil;
        AMoniker := nil;
      end
    else
      result := NULL;
  end;

// sb, lee 2014-08-15
// TPointerList
constructor TPointerList.Create;
begin
  Items := TList.Create;
end;

destructor TPointerList.Destroy;
begin
  Clear;
  Items.Free;
end;

procedure TPointerList.Add (Value: Pointer);
begin
  Items.Add(Value);
end;

function TPointerList.GetPointer(Index: Integer): Pointer;
begin
  Result := nil;
  if (Index < Count) then Result := Items[Index];
end;

procedure TPointerList.Clear;
var
  I: Integer;
begin
  for I := 0 to Items.Count - 1 do
  begin
    if Assigned(FOnFreeItem) then FOnFreeItem(Items[I])
  end;
  Items.Clear;
end;

function TPointerList.GetCount:Integer;
begin
  Result := Items.Count;
end;
// sb, lee end

// milenko start (added functions from dshowutil.cpp)
function FindRenderer(pGB: IGraphBuilder; const mediatype: PGUID; out ppFilter: IBaseFilter): HRESULT;
var
  Enum  : IEnumFilters;
  Filter: IBaseFilter;
  Pin   : IPin;
  Fetched,
  InPins,
  OutPins: Cardinal;
  Found: Boolean;
  MediaType_: TAMMediaType;
begin
  Found := False;

  // Verify graph builder interface
  if not Assigned(pGB) then
  begin
    Result := E_NOINTERFACE;
    Exit;
  end;

  // Verify that a media type was passed
  if not Assigned(mediatype) then
  begin
    Result := E_POINTER;
    Exit;
  end;

  // Clear the filter pointer in case there is no match
  if Assigned(@ppFilter) then ppFilter := nil;

  // Get filter enumerator
  Result := pGB.EnumFilters(Enum);
  if FAILED(Result) then Exit;

  Enum.Reset;

  // Enumerate all filters in the graph
  while((not Found) and  (Enum.Next(1, Filter, @Fetched) = S_OK)) do
  begin
    // Find a filter with one input and no output pins
    Result := CountFilterPins(Filter, InPins, OutPins);
    if FAILED(Result) then break;

    if ((InPins = 1) and (OutPins = 0)) then
    begin
      // Get the first pin on the filter
      Pin := nil;
      Pin := GetInPin(Filter, 0);

      // Read this pin's major media type
      Result := Pin.ConnectionMediaType(MediaType_);
      if FAILED(Result) then  break;

      // Is this pin's media type the requested type?
      // If so, then this is the renderer for which we are searching.
      // Copy the interface pointer and return.
      if IsEqualGUID(MediaType_.majortype,mediatype^) then
      begin
        // Found our filter
        ppFilter := Filter;
        Found := True;
      end else
      begin
        // This is not the renderer, so release the interface.
        Filter := nil;
      end;

      // Delete memory allocated by ConnectionMediaType()
      UtilFreeMediaType(@MediaType_);
    end else
    begin
      // No match, so release the interface
      Filter := nil;
    end;
  end;

  Enum := nil;
end;

function FindAudioRenderer(pGB: IGraphBuilder; out ppFilter: IBaseFilter): HRESULT;
begin
  Result := FindRenderer(pGB, @MEDIATYPE_Audio, ppFilter);
end;

function FindVideoRenderer(pGB: IGraphBuilder; out ppFilter: IBaseFilter): HRESULT;
begin
  Result := FindRenderer(pGB, @MEDIATYPE_Video, ppFilter);
end;

function CountFilterPins(pFilter: IBaseFilter; out pulInPins: Cardinal; out pulOutPins: Cardinal): HRESULT;
var
  Enum: IEnumPins;
  Found: Cardinal;
  Pin: IPin;
  PinDir: TPinDirection;
begin
  // Verify input
  if (not Assigned(pFilter) or not Assigned(@pulInPins) or not Assigned(@pulOutPins)) then
  begin
    Result := E_POINTER;
    Exit;
  end;

  // Clear number of pins found
  pulInPins := 0;
  pulOutPins := 0;

  // Get pin enumerator
  Result := pFilter.EnumPins(Enum);
  if FAILED(Result) then Exit;

  Enum.Reset;

  // Count every pin on the filter
  while(S_OK = Enum.Next(1, Pin, @Found)) do
  begin
    Result := Pin.QueryDirection(PinDir);
    if (PinDir = PINDIR_INPUT) then inc(pulInPins)
                               else inc(pulOutPins);
    Pin := nil;
  end;

  Enum := nil;
end;

function CountFilterPins(pFilter: IBaseFilter; pPinDir: TPinDirection; out pulPins: Cardinal): HRESULT;
var
  Enum: IEnumPins;
  Found: Cardinal;
  Pin: IPin;
  PinDir: TPinDirection;
begin
  // Verify input
  if (not Assigned(pFilter) or not Assigned(@pulPins)) then
  begin
    Result := E_POINTER;
    Exit;
  end;

  // Clear number of pins found
  pulPins := 0;

  // Get pin enumerator
  Result := pFilter.EnumPins(Enum);
  if FAILED(Result) then Exit;

  Enum.Reset;

  // Count every pin on the filter
  while(S_OK = Enum.Next(1, Pin, @Found)) do
  begin
    Result := Pin.QueryDirection(PinDir);
    if (PinDir = pPinDir) then inc(pulPins);
    Pin := nil;
  end;

  Enum := nil;
end;

function CountFilterPins(pFilter: IBaseFilter; const AFormatType: TGUID; out pulInPins: Cardinal; out pulOutPins: Cardinal): HRESULT;
var
  Enum: IEnumPins;
  Found: Cardinal;
  Pin: IPin;
  PinDir: TPinDirection;
  EnumMT: IEnumMediaTypes;
  pmt: PAMMediaType;
begin
  // Verify input
  if (not Assigned(pFilter) or not Assigned(@pulInPins) or not Assigned(@pulOutPins)) then
  begin
    Result := E_POINTER;
    Exit;
  end;

  // Clear number of pins found
  pulInPins := 0;
  pulOutPins := 0;

  // Get pin enumerator
  Result := pFilter.EnumPins(Enum);
  if FAILED(Result) then Exit;

  Enum.Reset;

  // Count every pin on the filter
  while(S_OK = Enum.Next(1, Pin, @Found)) do
  begin
    Result := Pin.QueryDirection(PinDir);
    if Succeeded(Result) then
    begin
      Pin.EnumMediaTypes(EnumMT);
      while (S_OK = EnumMT.Next(1, pmt, nil)) do
        if IsEqualGUID(pmt^.majortype, AFormatType) then
        begin
          if (PinDir = PINDIR_INPUT) then inc(pulInPins)
                                     else inc(pulOutPins);
          break;
        end;
      EnumMT := nil;
      pmt := nil;
    end;
    Pin := nil;
  end;

  Enum := nil;
end;

function CountFilterPins(pFilter: IBaseFilter; pPinDir: TPinDirection; const AFormatType: TGUID; out pulPins: Cardinal): HRESULT;
var
  Enum: IEnumPins;
  Found: Cardinal;
  Pin: IPin;
  PinDir: TPinDirection;
  EnumMT: IEnumMediaTypes;
  pmt: PAMMediaType;
begin
  // Verify input
  if (not Assigned(pFilter) or not Assigned(@pulPins)) then
  begin
    Result := E_POINTER;
    Exit;
  end;

  // Clear number of pins found
  pulPins := 0;

  // Get pin enumerator
  Result := pFilter.EnumPins(Enum);
  if FAILED(Result) then Exit;

  Enum.Reset;

  // Count every pin on the filter
  while(S_OK = Enum.Next(1, Pin, @Found)) do
  begin
    Result := Pin.QueryDirection(PinDir);
    if Succeeded(Result) then
    begin
      Pin.EnumMediaTypes(EnumMT);
      while (S_OK = EnumMT.Next(1, pmt, nil)) do
        if IsEqualGUID(pmt^.majortype, AFormatType) then
        begin
          if (PinDir = pPinDir) then inc(pulPins);
          break;
        end;
      EnumMT := nil;
      pmt := nil;
    end;
    Pin := nil;
  end;

  Enum := nil;
end;

function CountTotalFilterPins(pFilter: IBaseFilter; out pulPins: Cardinal): HRESULT;
var
  Enum: IEnumPins;
  Found: Cardinal;
  Pin: IPin;
begin
  // Verify input
  if (not Assigned(pFilter) or not Assigned(@pulPins)) then
  begin
    Result := E_POINTER;
    Exit;
  end;

  // Clear number of pins found
  pulPins := 0;

  // Get pin enumerator
  Result := pFilter.EnumPins(Enum);
  if FAILED(Result) then Exit;

  // Count every pin on the filter, ignoring direction
  while(S_OK = Enum.Next(1, Pin, @Found)) do
  begin
    inc(pulPins);
    Pin := nil;
  end;

  Enum := nil;
end;

function GetPin(pFilter: IBaseFilter; dirrequired: TPinDirection; iNum: integer; out ppPin: IPin): HRESULT;
var
  Enum: IEnumPins;
  Found: Cardinal;
  Pin: IPin;
  PinDir: TPinDirection;
begin
  ppPin := nil;

  if not Assigned(pFilter) then
  begin
    Result := E_POINTER;
    Exit;
  end;

  Result := pFilter.EnumPins(Enum);
  if FAILED(Result) then Exit;

  Result := E_FAIL;

  while(S_OK = Enum.Next(1, Pin, @Found)) do
  begin
    Pin.QueryDirection(PinDir);
    if (PinDir = dirrequired) then
    begin
      if (iNum = 0) then
      begin
        ppPin := Pin;  // Return the pin's interface
        Result := S_OK;      // Found requested pin, so clear error
        break;
      end;
      dec(iNum);
    end;
    Pin := nil;
  end;
  Enum := nil;
end;

function GetPin(pFilter: IBaseFilter; dirrequired: TPinDirection; iNum: integer; formattype: TGUID; out ppPin: IPin): HRESULT;
var
  Enum: IEnumPins;
  EnumMT: IEnumMediaTypes;
  pmt: PAMMediaType;
  Found: Cardinal;
  Pin: IPin;
  PinDir: TPinDirection;
  I, J: Integer;
begin
  ppPin := nil;

  if not Assigned(pFilter) then
  begin
    Result := E_POINTER;
    Exit;
  end;

  Result := pFilter.EnumPins(Enum);
  if FAILED(Result) then Exit;

  Result := E_FAIL;

  while(S_OK = Enum.Next(1, Pin, @Found)) do
  begin
    Pin.QueryDirection(PinDir);
    if (PinDir = dirrequired) then
    begin
      if (iNum = 0) then
      begin
        Pin.EnumMediaTypes(EnumMT);
        while (S_OK = EnumMT.Next(1, pmt, nil)) do
          if IsEqualGUID(pmt^.majortype, formattype) then
          begin
            ppPin := Pin;  // Return the pin's interface
            Result := S_OK;      // Found requested pin, so clear error
            break;
          end;
        if Succeeded(Result) then break;
      end;
      dec(iNum);
    end;
    Pin := nil;
  end;
  Enum := nil;
end;

function GetInPin(pFilter: IBaseFilter; nPin: integer): IPin;
begin
  GetPin(pFilter, PINDIR_INPUT, nPin, Result);
end;

function GetOutPin(pFilter: IBaseFilter; nPin: integer): IPin;
begin
  GetPin(pFilter, PINDIR_OUTPUT, nPin, Result);
end;

function ConnectFilters(pGraph: IGraphBuilder; pUpstream: IBaseFilter; pUpstreamPinNum: Integer; pDownstream: IBaseFilter; pDownstreamPinNum: Integer): HRESULT; overload;
var
  HR: HResult;
  pIPinOutput, pIPinInput: IPin;
begin
  HR := E_FAIL;
  try
    if Assigned(pUpstream) and Assigned(pDownstream) then
    begin
      pIPinOutput := nil;
			HR := GetPin(pUpstream, PINDIR_OUTPUT, pUpstreamPinNum, pIPinOutput);

      if Succeeded(HR) then
      begin
			  HR := GetPin(pDownstream, PINDIR_INPUT, pDownstreamPinNum, pIPinInput);
        if Succeeded(HR) then
				  HR := pGraph.Connect(pIPinOutput, pIPinInput);
      end;
    end;
  finally
    Result := HR;
  end;
end;

function ConnectFilters(pGraph: IGraphBuilder; pUpstream: IBaseFilter; pDownstream: IBaseFilter; formattype: TGUID): HRESULT; overload;
var
  HR: HResult;
  pIPinOutput, pIPinInput: IPin;
begin
  HR := E_FAIL;
  try
    if Assigned(pUpstream) and Assigned(pDownstream) then
    begin
      pIPinOutput := nil;
//			HR := GetPin(pUpstream, PINDIR_OUTPUT, pUpstreamPinNum, pIPinOutput);

      if Succeeded(HR) then
      begin
//			  HR := GetPin(pDownstream, PINDIR_INPUT, pDownstreamPinNum, pIPinInput);
        if Succeeded(HR) then
				  HR := pGraph.Connect(pIPinOutput, pIPinInput);
      end;
    end;
  finally
    Result := HR;
  end;
end;

function FindPinOnFilter(const AFilter: IBaseFilter; const APinDir: TPinDirection; out APin: IPin): HRESULT;
var
  HR: HRESULT;
  IsConnected: Boolean;
  EnumPin: IEnumPins;
  ConnectedPin: IPin;
  PinDir: TPinDirection;
begin
  HR := E_FAIL;
  try
    if not Assigned(AFilter) then exit;

    HR := AFilter.EnumPins(EnumPin);
    if Succeeded(HR) then
    begin
      while Succeeded(EnumPin.Next(1, APin, nil)) do
      begin
        if APin = nil then break;

        HR := APin.ConnectedTo(ConnectedPin);
        if Succeeded(HR) then
        begin
          IsConnected := True;
          ConnectedPin := nil;
        end
        else IsConnected := False;

        HR := APin.QueryDirection(PinDir);

        if Succeeded(HR) and (PinDir = APinDir) and not IsConnected then break;
        APin := nil;
      end;
      if APin = nil then HR := E_FAIL;
    end;
  finally
    EnumPin := nil;
    Result := HR;
  end;
end;

function FindPinOnFilter(const AFilter: IBaseFilter; const APinDir: TPinDirection; const APinNo: Cardinal; out APin: IPin): HRESULT;
var
  HR: HRESULT;
  I: Integer;
  EnumPin: IEnumPins;
  ConnectedPin: IPin;
  PinDir: TPinDirection;
begin
  HR := E_FAIL;
  try
    if not Assigned(AFilter) then exit;

    HR := AFilter.EnumPins(EnumPin);
    if Succeeded(HR) then
    begin
      I := 0;
      while Succeeded(EnumPin.Next(1, APin, nil)) do
      begin
        if APin = nil then break;

        HR := APin.QueryDirection(PinDir);

        if Succeeded(HR) and (PinDir = APinDir) then
          Inc(I);

        if (I = APinNo + 1) then break;
        APin := nil;

        Inc(I);
      end;
      if APin = nil then HR := E_FAIL;
    end;
  finally
    EnumPin := nil;
    Result := HR;
  end;
end;

function FindPinOnFilter(const AFilter: IBaseFilter; const APinDir: TPinDirection; const AFormatType: TGUID; out APin: IPin): HRESULT;
var
  HR: HRESULT;
  IsConnected: Boolean;
  EnumPin: IEnumPins;
  ConnectedPin: IPin;
  PinDir: TPinDirection;
  EnumMT: IEnumMediaTypes;
  pmt: PAMMediaType;
begin
  HR := E_FAIL;
  try
    if not Assigned(AFilter) then exit;

    HR := AFilter.EnumPins(EnumPin);
    if Succeeded(HR) then
    begin
      while Succeeded(EnumPin.Next(1, APin, nil)) do
      begin
        if APin = nil then break;

        HR := APin.ConnectedTo(ConnectedPin);
        if Succeeded(HR) then
        begin
          IsConnected := True;
          ConnectedPin := nil;
        end
        else IsConnected := False;

        HR := APin.QueryDirection(PinDir);

        if Succeeded(HR) and (PinDir = APinDir) and not IsConnected then
        begin
          HR := E_FAIL;
          APin.EnumMediaTypes(EnumMT);
          while (S_OK = EnumMT.Next(1, pmt, nil)) do
            if IsEqualGUID(pmt^.majortype, AFormatType) then
            begin
              HR := S_OK;      // Found requested pin, so clear error
              break;
            end;
          EnumMT := nil;
          pmt := nil;
          if Succeeded(HR) then break;
        end;
        APin := nil;
      end;
      if APin = nil then HR := E_FAIL;
    end;
  finally
    EnumPin := nil;
    Result := HR;
  end;
end;

function FindPinOnFilter(const AFilter: IBaseFilter; const APinDir: TPinDirection; const APinNo: Cardinal; const AFormatType: TGUID; out APin: IPin): HRESULT;
var
  HR: HRESULT;
  I: Integer;
  EnumPin: IEnumPins;
  ConnectedPin: IPin;
  PinDir: TPinDirection;
  EnumMT: IEnumMediaTypes;
  pmt: PAMMediaType;
begin
  HR := E_FAIL;
  try
    if not Assigned(AFilter) then exit;

    HR := AFilter.EnumPins(EnumPin);
    if Succeeded(HR) then
    begin
      I := 0;
      while Succeeded(EnumPin.Next(1, APin, nil)) do
      begin
        if APin = nil then break;

        HR := APin.QueryDirection(PinDir);

        if Succeeded(HR) and (PinDir = APinDir) then
        begin
          HR := E_FAIL;
          APin.EnumMediaTypes(EnumMT);
          while (S_OK = EnumMT.Next(1, pmt, nil)) do
            if IsEqualGUID(pmt^.majortype, AFormatType) then
            begin
              HR := S_OK;      // Found requested pin, so clear error
              Inc(I);
              break;
            end;
          EnumMT := nil;
          pmt := nil;
          if Succeeded(HR) and (I = APinNo + 1) then break;
        end;
        APin := nil;
      end;
      if APin = nil then HR := E_FAIL;
    end;
  finally
    EnumPin := nil;
    Result := HR;
  end;
end;

function FindOtherSplitterPin(pPinIn: IPin; guid: TGUID; nStream: integer; out ppSplitPin: IPin): HRESULT;
var
  PinOut: IPin;
  ThisPinInfo,
  pi: TPinInfo;
  EnumPins: IEnumPins;
  Fetched: Cardinal;
  Pin: IPin;
  MediaEnum: IEnumMediaTypes;
  MediaType: PAMMediaType;
begin
  if not Assigned(@ppSplitPin) then
  begin
    Result := E_POINTER;
    Exit;
  end;

  PinOut := pPinIn;

  while Assigned(PinOut) do
  begin
    PinOut.QueryPinInfo(ThisPinInfo);
    if Assigned(ThisPinInfo.pFilter) then
    begin
      PinOut := nil;
      ThisPinInfo.pFilter.EnumPins(EnumPins);
      if not Assigned(EnumPins) then
      begin
        Result := S_FALSE;
        Exit;
      end;

      // look at every pin on the current filter...
      while True do
      begin
        Fetched := 0;
        EnumPins.Next(1, Pin, @Fetched);
        if not BOOL(Fetched) then break;

        Pin.QueryPinInfo(pi);
        if Assigned(pi.pFilter) then pi.pFilter := nil;

        // if it's an input pin...
        if (pi.dir = PINDIR_INPUT) then
        begin
          // continue searching upstream from this pin
          Pin.ConnectedTo(PinOut);

          // a pin that supports the required media type is the
          // splitter pin we are looking for!  We are done
        end else
        begin
          Pin.EnumMediaTypes(MediaEnum);
          if Assigned(MediaEnum) then
          begin
            Fetched := 0;
            MediaEnum.Next(1, MediaType, @Fetched);
            if BOOL(Fetched) then
            begin
              if IsEqualGUID(MediaType.majortype,guid) then
              begin
                if(nStream = 0) then
                begin
                  UtilDeleteMediaType(MediaType);
                  ppSplitPin := Pin;
                  Result := S_OK;
                  Exit;
                end;
                dec(nStream);
              end;
              UtilDeleteMediaType(MediaType);
            end;
          end;
        end;
        // go try the next pin
      end;
      ThisPinInfo.pFilter := nil;
    end; // while
  end;

  Result := E_FAIL;
end;

function SeekNextFrame(pSeeking: IMediaSeeking; FPS: Double; Frame: LongInt): HRESULT;
var
  Pos: TReferenceTime;
begin
  // try seeking by frames first
  Pos := 0;
  Result := pSeeking.SetTimeFormat(TIME_FORMAT_FRAME);
  if not FAILED(Result) then
  begin
    pSeeking.GetCurrentPosition(Pos);
    inc(Pos);
  end else
  begin
    // couldn't seek by frames, use Frame and FPS to calculate time
    Pos := Round(Frame * UNITS / FPS);
    // add a half-frame to seek to middle of the frame
    Pos := Pos + Round(UNITS * 0.5 / FPS);
  end;

  Result :=  pSeeking.SetPositions(Pos, AM_SEEKING_AbsolutePositioning,
                                   Pos, AM_SEEKING_NoPositioning);
end;

procedure ShowFilenameByCLSID(clsid: TGUID; out szFilename: UnicodeString);
begin
  szFilename := '<Unknown>';
  with TRegistry.Create do
  begin
    RootKey := HKEY_LOCAL_MACHINE;
    if KeyExists('Software\Classes\CLSID\' + GUIDToString(clsid) + 'InprocServer32') then
    begin
      if OpenKeyReadOnly('Software\Classes\CLSID\' + GUIDToString(clsid) + 'InprocServer32') then
      begin
        szFilename := ReadString('');
        CloseKey;
      end;
    end;
    Free;
  end;
end;

function GetFileDurationString(pMS: IMediaSeeking; out szDuration: UnicodeString): HRESULT;
var
  guidOriginalFormat: TGUID;
  Duration: Int64;
  TotalMS: Cardinal;
  MS: integer;
  Seconds: integer;
  Minutes: integer;
begin
  if not Assigned(pMS) then
  begin
    Result := E_NOINTERFACE;
    Exit;
  end;

  if not Assigned(@szDuration) then
  begin
    Result := E_POINTER;
    Exit;
  end;

  // Initialize the display in case we can't read the duration
  szDuration := '<00:00.000>';

  // Is media time supported for this file?
  if (S_OK <> pMS.IsFormatSupported(TIME_FORMAT_MEDIA_TIME)) then
  begin
    Result := E_NOINTERFACE;
    Exit;
  end;

  // Read the time format to restore later
  Result := pMS.GetTimeFormat(guidOriginalFormat);
  if FAILED(Result) then Exit;

  // Ensure media time format for easy display
  Result := pMS.SetTimeFormat(TIME_FORMAT_MEDIA_TIME);
  if FAILED(Result) then Exit;

  // Read the file's duration
  Result := pMS.GetDuration(Duration);
  if FAILED(Result) then Exit;

  // Return to the original format
  if not IsEqualGUID(guidOriginalFormat,TIME_FORMAT_MEDIA_TIME) then
  begin
    Result := pMS.SetTimeFormat(guidOriginalFormat);
    if FAILED(Result) then Exit;
  end;

  // Convert the LONGLONG duration into human-readable format
  TotalMS := Cardinal(Duration div 10000); // 100ns -> ms
  MS := TotalMS mod 1000;
  Seconds := TotalMS div 1000;
  Minutes := Seconds div 60;
  Seconds := Seconds mod 60;

  // Update the string
  szDuration := inttostr(Minutes) + 'm:' + inttostr(Seconds) + '.' + inttostr(MS) + 's';
end;

function CanFrameStep(pGB: IGraphBuilder): Boolean;
var
  pFS: IVideoFrameStep;
  hr: HRESULT;
begin
  // Get frame step interface
  hr := pGB.QueryInterface(IID_IVideoFrameStep, pFS);
  if FAILED(hr) then
  begin
    Result := False;
    Exit;
  end;

  // Check if this decoder can step
  hr := pFS.CanStep(0, nil);

  // Release frame step interface
  pFS := nil;

  Result := hr = S_OK;
end;

procedure UtilDeleteMediaType(pmt: PAMMediaType);
begin
  // Allow NULL pointers for coding simplicity
  if (pmt = nil) then Exit;

  // Free media type's format data
  if (pmt.cbFormat <> 0) then
  begin
    CoTaskMemFree(pmt.pbFormat);
    // Strictly unnecessary but tidier
    pmt.cbFormat := 0;
    pmt.pbFormat := nil;
  end;

  // Release interface
  if (pmt.pUnk <> nil) then pmt.pUnk := nil;

  // Free media type
  CoTaskMemFree(pmt);
end;

procedure UtilFreeMediaType(pmt: PAMMediaType);
begin
  if (pmt.cbFormat <> 0) then
  begin
    CoTaskMemFree(pmt.pbFormat);
    // Strictly unnecessary but tidier
    pmt.cbFormat := 0;
    pmt.pbFormat := nil;
  end;

  if (pmt.pUnk <> nil) then pmt.pUnk := nil;
end;

const
  wszStreamName: UnicodeString = 'ActiveMovieGraph';

function SaveGraphFile(pGraph: IGraphBuilder; wszPath: UnicodeString): HRESULT;
var
  Storage: IStorage;
  Stream: IStream;
  Persist: IPersistStream;
begin
  Result := StgCreateDocfile(
        PWideChar(wszPath),
        STGM_CREATE or STGM_TRANSACTED or STGM_READWRITE or STGM_SHARE_EXCLUSIVE,
        0, Storage);
  if FAILED(Result) then Exit;

  Result := Storage.CreateStream(
        PWideChar(wszStreamName),
        STGM_WRITE or STGM_CREATE or STGM_SHARE_EXCLUSIVE,
        0, 0, Stream);
  if FAILED(Result) then Exit;

  pGraph.QueryInterface(IID_IPersistStream, Persist);
  Result := Persist.Save(Stream, True);
  Stream := nil;
  Persist := nil;
  if SUCCEEDED(Result) then Result := Storage.Commit(STGC_DEFAULT);
  Storage := nil;
end;

function LoadGraphFile(pGraph: IGraphBuilder; const wszName: UnicodeString): HRESULT;
var
  Storage: IStorage;
  Stream: IStream;
  PersistStream: IPersistStream;
begin
  if (S_OK <> StgIsStorageFile(PWideChar(wszName))) then
  begin
    Result := E_FAIL;
    Exit;
  end;

  Result := StgOpenStorage(PWideChar(wszName), nil,
        STGM_TRANSACTED or STGM_READ or STGM_SHARE_DENY_WRITE,
        nil, 0, Storage);

  if FAILED(Result) then Exit;

  Result := pGraph.QueryInterface(IID_IPersistStream, PersistStream);

  if (SUCCEEDED(Result)) then
  begin
    Result := Storage.OpenStream(PWideChar(wszStreamName), nil,
            STGM_READ or STGM_SHARE_EXCLUSIVE, 0, Stream);
    if SUCCEEDED(Result) then
    begin
      Result := PersistStream.Load(Stream);
      Stream := nil;
    end;
    PersistStream := nil;
  end;

  Storage := nil;
end;
// milenko end


// Michael Start.
//-----------------------------------------------------------------------------
// Name: GetDXVersion()
// Desc: This function returns the DirectX version.
// Arguments:
//      pdwDirectXVersion - This can be NULL.  If non-NULL, the return value is:
//              0x00000000 = No DirectX installed
//              0x00010000 = DirectX 1.0 installed
//              0x00020000 = DirectX 2.0 installed
//              0x00030000 = DirectX 3.0 installed
//              0x00030001 = DirectX 3.0a installed
//              0x00050000 = DirectX 5.0 installed
//              0x00060000 = DirectX 6.0 installed
//              0x00060100 = DirectX 6.1 installed
//              0x00060101 = DirectX 6.1a installed
//              0x00070000 = DirectX 7.0 installed
//              0x00070001 = DirectX 7.0a installed
//              0x00080000 = DirectX 8.0 installed
//              0x00080100 = DirectX 8.1 installed
//              0x00080101 = DirectX 8.1a installed
//              0x00080102 = DirectX 8.1b installed
//              0x00080200 = DirectX 8.2 installed
//              0x00090000 = DirectX 9.0 installed
//              0x00090001 = DirectX 9.0a installed
//              0x00090002 = DirectX 9.0b installed
//      strDirectXVersion - Destination string to receive a string name of the DirectX Version.  Can be NULL.
//      cchDirectXVersion - Size of destination buffer in characters.  Length should be at least 10 chars.
// Returns: S_OK if the function succeeds.
//          E_FAIL if the DirectX version info couldn't be determined.
//
// Please note that this code is intended as a general guideline. Your
// app will probably be able to simply query for functionality (via
// QueryInterface) for one or two components.
//
// Also please ensure your app will run on future releases of DirectX.
// For example:
//     "if( dwDirectXVersion != 0x00080100 ) return false;" is VERY BAD.
//     "if( dwDirectXVersion < 0x00080100 ) return false;" is MUCH BETTER.
//-----------------------------------------------------------------------------
function GetDXVersion(var pdwDirectXVersion :  DWORD; out strDirectXVersion : String) : HResult;
function GetDirectXVersionViaDxDiag(var pdwDirectXVersionMajor : dword;
                                    var pdwDirectXVersionMinor : dword;
                                    var pcDirectXVersionLetter : char) : HResult;

{$IFDEF VER130}
function FindVarData(const V: Variant): PVarData;
begin
  Result := @TVarData(V);
  while Result.VType = varByRef or varVariant do
    Result := PVarData(Result.VPointer);
end;

function VarIsType(const V: Variant; AVarType: TVarType): Boolean;
begin
  Result := FindVarData(V)^.VType = AVarType;
end;
{$ENDIF}

var
  hr                    : HRESULT;
  bCleanupCOM           : Boolean;
  bSuccessGettingMajor  : Boolean;
  bSuccessGettingMinor  : Boolean;
  bSuccessGettingLetter : Boolean;
  bGotDirectXVersion    : Boolean;
  pDxDiagProvider       : IDxDiagProvider;
  dxDiagInitParam       : TDXDIAGINITPARAMS;
  pDxDiagRoot           : IDxDiagContainer;
  pDxDiagSystemInfo     : IDxDiagContainer;
  va                    : OleVariant;
  strDestination        : String;
Begin
  bSuccessGettingMajor := false;
  bSuccessGettingMinor := false;
  bSuccessGettingLetter := false;

  // Init COM.  COM may fail if its already been inited with a different
  // concurrency model.  And if it fails you shouldn't release it.
  hr := CoInitialize(nil);
  bCleanupCOM := SUCCEEDED(hr);

  // Get an IDxDiagProvider
  bGotDirectXVersion := false;

  pDxDiagProvider := Nil;

  hr := CoCreateInstance(CLSID_DxDiagProvider, Nil, CLSCTX_INPROC_SERVER, IID_IDxDiagProvider, pDxDiagProvider);
  if SUCCEEDED(hr) then
  Begin
    // Fill out a DXDIAG_INIT_PARAMS struct
    dxDiagInitParam.dwSize                 := sizeof(TDXDIAGINITPARAMS);
    dxDiagInitParam.dwDxDiagHeaderVersion  := DXDIAG_DX9_SDK_VERSION;
    dxDiagInitParam.bAllowWHQLChecks       := false;
    dxDiagInitParam.pReserved              := Nil;

    // Init the m_pDxDiagProvider
    hr := pDxDiagProvider.Initialize(@dxDiagInitParam);
    if SUCCEEDED(hr) then
    Begin
      pDxDiagRoot := Nil;
      pDxDiagSystemInfo := Nil;

      // Get the DxDiag root container
      hr := pDxDiagProvider.GetRootContainer(pDxDiagRoot);
      if SUCCEEDED(hr) then
      Begin
        // Get the object called DxDiag_SystemInfo
        hr := pDxDiagRoot.GetChildContainer('DxDiag_SystemInfo', pDxDiagSystemInfo);
        if SUCCEEDED(hr) then
        Begin
          // Get the "dwDirectXVersionMajor" property
          VariantInit(Va);
          hr := pDxDiagSystemInfo.GetProp('dwDirectXVersionMajor', va);
          if (SUCCEEDED(hr)) and (VarIsType(va, VT_UI4)) then
          Begin
            pdwDirectXVersionMajor := Va;
            bSuccessGettingMajor := true;
          End;
          VariantClear(va);

          // Get the "dwDirectXVersionMinor" property
          hr := pDxDiagSystemInfo.GetProp('dwDirectXVersionMinor', va);
          if (SUCCEEDED(hr)) and (VarIsType(va ,VT_UI4)) then
          Begin
            pdwDirectXVersionMinor := va;
            bSuccessGettingMinor := true;
          End;
          VariantClear(va);

          // Get the "szDirectXVersionLetter" property
          hr := pDxDiagSystemInfo.GetProp('szDirectXVersionLetter', va);
          If (SUCCEEDED(hr)) and (VarIsType(va , VT_BSTR)) then
          Begin
            strDestination := WideCharToString(TVarData(va).VOleStr);
            pcDirectXVersionLetter := StrDestination[1];
            bSuccessGettingLetter := true;
          End;
          VariantClear(va);

          // If it all worked right, then mark it down
          bGotDirectXVersion := bSuccessGettingMajor and bSuccessGettingMinor and bSuccessGettingLetter;
          pDxDiagSystemInfo := Nil;
        end;
        pDxDiagRoot := Nil;
      End;
    end;
    pDxDiagProvider := Nil;
  end;

  if bCleanupCOM then
    CoUninitialize;

  if bGotDirectXVersion then
    result := S_OK
  else
    result := E_FAIL;
end;

//-----------------------------------------------------------------------------
// Name: GetDirectXVerionViaFileVersions()
// Desc: Tries to get the DirectX version by looking at DirectX file versions
//-----------------------------------------------------------------------------
function GetDirectXVerionViaFileVersions(var pdwDirectXVersionMajor : DWORD;
                                         var pdwDirectXVersionMinor : DWORD;
                                         var pcDirectXVersionLetter : Char) : HResult;
type
  TFileVersion = record
    Major : integer;
    Minor : integer;
    Release : integer;
    Build : integer;
  End;

function CompareFileVersion(Version1, Version2 : TFileVersion) : Integer;
var
  TmpStr1,
  TmpStr2 : String;
Begin
  TmpStr1 := Format('%4.4d%4.4d%8.8d%4.4d', [Version1.Major, Version1.Minor, Version1.Release, Version1.Build]);
  TmpStr2 := Format('%4.4d%4.4d%8.8d%4.4d', [Version2.Major, Version2.Minor, Version2.Release, Version2.Build]);
  // milenko start (delph 5 compatibility)
  // Result := CompareValue(Strtoint64(TmpStr1),Strtoint64(TmpStr2));
  Result := Strtoint64(TmpStr1) - Strtoint64(TmpStr2);
  if Result > 0 then Result := 1
  else if Result < 0 then Result := -1;
  // milenko end
End;

function ReadVersionInfo(Filename: string) : TFileVersion;
var
  Info : PVSFixedFileInfo;
{$ifdef VER120}
  InfoSize : Cardinal;
{$else}
  InfoSize : UINT;
{$endif}
  nHwnd : DWORD;
  BufferSize : DWORD;
  Buffer : Pointer;
begin
  ZeroMemory(@Result, Sizeof(TFileVersion));
  If Not FileExists(Filename) then Exit;
  BufferSize := GetFileVersionInfoSize(pchar(filename),nHWnd); // Get buffer size
  if BufferSize <> 0 then // if zero, there is no version info
  begin
    GetMem( Buffer, BufferSize); // allocate buffer memory
    try
      if GetFileVersionInfo(PChar(filename),nHWnd,BufferSize,Buffer) then
      begin
        // got version info
        if VerQueryValue(Buffer, '\', Pointer(Info), InfoSize) then
        begin
          // got root block version information
          Result.Major := HiWord(Info^.dwFileVersionMS); // extract major version
          Result.Minor := LoWord(Info^.dwFileVersionMS); // extract minor version
          Result.Release := HiWord(Info^.dwFileVersionLS); // extract release version
          Result.Build := LoWord(Info^.dwFileVersionLS); // extract build version
        end;
      end;
    finally
      FreeMem(Buffer, BufferSize); // release buffer memory
    end;
  end;
end;

function FileVersion(Major, Minor, Release, Build : integer) : TFileVersion;
Begin
  Result.Major := Major;
  Result.Minor := Minor;
  Result.Release := Release;
  Result.Build := Build;
End;

var
  szPath : PChar;
  Path : String;

  ddraw_Version,
  d3drg8x_Version,
  dplayx_Version,
  dinput_Version,
  d3d8_Version,
  mpg2splt_Version,
  dpnet_Version,
  d3d9_Version : TFileVersion;
begin
  pdwDirectXVersionMajor := 0;
  pdwDirectXVersionMinor := 0;
  pcDirectXVersionLetter := ' ';

  Result := E_Fail;
  szPath := GetMemory(MAX_PATH);
  If GetSystemDirectory(szPath, MAX_PATH) = 0 then
  Begin
    FreeMemory(szPath);
    Exit;
  End;
  Path := StrPas(szPath);
  FreeMemory(szPath);
  If Path[length(Path)] <> '\' then
    Path := Path + '\';

  ddraw_Version := ReadVersionInfo(Path+'ddraw.dll');
  d3drg8x_Version := ReadVersionInfo(Path+'d3drg8x.dll');
  dplayx_Version := ReadVersionInfo(Path+'dplayx.dll');
  dinput_Version := ReadVersionInfo(Path+'dinput.dll');
  d3d8_Version := ReadVersionInfo(Path+'d3d8.dll');
  mpg2splt_Version := ReadVersionInfo(Path+'mpg2splt.ax');
  dpnet_Version := ReadVersionInfo(Path+'dpnet.dll');
  d3d9_Version := ReadVersionInfo(Path+'d3d9.dll');

  If CompareFileVersion(ddraw_Version, FileVersion(4,2,0,95)) >= 0 then // Win9x version
  Begin
    // ddraw.dll is >= DX1.0 version, so we must be at least DX1.0
    pdwDirectXVersionMajor := 1;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := ' ';
  End;

  If CompareFileVersion(ddraw_Version, FileVersion(4, 3, 0, 1096)) >= 0 then // Win9x version
  Begin
    // ddraw.dll is is >= DX2.0 version, so we must DX2.0 or DX2.0a (no redist change)
    pdwDirectXVersionMajor := 2;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := ' ';
  End;

  If CompareFileVersion(ddraw_Version, FileVersion(4, 4, 0, 68)) >= 0 then // Win9x version
  Begin
    // ddraw.dll is >= DX3.0 version, so we must be at least DX3.0
    pdwDirectXVersionMajor := 3;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := ' ';
  End;

  If CompareFileVersion(d3drg8x_Version, FileVersion(4, 4, 0, 70)) >= 0 then // Win9x version
  Begin
    // d3drg8x.dll is the DX3.0a version, so we must be DX3.0a or DX3.0b  (no redist change)
    pdwDirectXVersionMajor := 3;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := 'a';
  End;

  If CompareFileVersion(ddraw_Version, FileVersion(4, 5, 0, 155)) >= 0 then // Win9x version
  Begin
    // ddraw.dll is the DX5.0 version, so we must be DX5.0 or DX5.2 (no redist change)
    pdwDirectXVersionMajor := 5;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := ' ';
  End;

  If CompareFileVersion(ddraw_Version, FileVersion(4, 6, 0, 318)) >= 0 then // Win9x version
  Begin
    // ddraw.dll is the DX6.0 version, so we must be at least DX6.0
    pdwDirectXVersionMajor := 6;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := ' ';
  End;

  If CompareFileVersion(ddraw_Version, FileVersion(4, 6, 0, 436)) >= 0 then // Win9x version
  Begin
    // ddraw.dll is the DX6.1 version, so we must be at least DX6.1
    pdwDirectXVersionMajor := 6;
    pdwDirectXVersionMinor := 1;
    pcDirectXVersionLetter := ' ';
  End;

  If CompareFileVersion(dplayx_Version, FileVersion(4, 6, 3, 518)) >= 0 then // Win9x version
  Begin
    // dplayx.dll is the DX6.1a version, so we must be at least DX6.1a
    pdwDirectXVersionMajor := 6;
    pdwDirectXVersionMinor := 1;
    pcDirectXVersionLetter := 'a';
  End;

  If CompareFileVersion(ddraw_Version, FileVersion(4, 7, 0, 700)) >= 0 then // Win9x version
  Begin
    // TODO: find win2k version

    // ddraw.dll is the DX7.0 version, so we must be at least DX7.0
    pdwDirectXVersionMajor := 7;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := ' ';
  End;

  If CompareFileVersion(dinput_Version, FileVersion(4, 7, 0, 716)) >= 0 then // Win9x version
  Begin
    // TODO: find win2k version

    // dinput.dll is the DX7.0a version, so we must be at least DX7.0a
    pdwDirectXVersionMajor := 7;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := 'a';
  End;

  If ((ddraw_Version.Major = 4) and (CompareFileVersion(ddraw_Version, FileVersion(4, 8, 0, 400)) >= 0)) or // Win9x version
     ((ddraw_Version.Major = 5) and (CompareFileVersion(ddraw_Version, FileVersion(5, 1, 2258, 400)) >= 0)) then // Win2k/WinXP version
  Begin
    // ddraw.dll is the DX8.0 version, so we must be at least DX8.0 or DX8.0a (no redist change)
    //
    // DirectX 8.0a contains updates for issues with international installs on Windows 2000 and issues where
    // input devices could have buttons disabled that were enabled with previous DirectX releases.
    // There are no other changes.
    pdwDirectXVersionMajor := 8;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := ' ';
  End;

  If ((d3d8_Version.Major = 4) and (CompareFileVersion(d3d8_Version, FileVersion(4, 8, 1, 881)) >= 0)) or // Win9x version
     ((d3d8_Version.Major = 5) and (CompareFileVersion(d3d8_Version, FileVersion(5, 1, 2600, 881)) >= 0)) then // Win2k/WinXP version
  Begin
    // d3d8.dll is the DX8.1 version, so we must be at least DX8.1
    pdwDirectXVersionMajor := 8;
    pdwDirectXVersionMinor := 1;
    pcDirectXVersionLetter := ' ';
  End;

  If ((d3d8_Version.Major = 4) and (CompareFileVersion(d3d8_Version, FileVersion(4, 8, 1, 901)) >= 0)) or // Win9x version
     ((d3d8_Version.Major = 5) and (CompareFileVersion(d3d8_Version, FileVersion(5, 1, 2600, 901)) >= 0)) then // Win2k/WinXP version
  Begin
    // d3d8.dll is the DX8.1 version, so we must be at least DX8.1
    pdwDirectXVersionMajor := 8;
    pdwDirectXVersionMinor := 1;
    pcDirectXVersionLetter := 'a';
  End;

  If (CompareFileVersion(mpg2splt_Version, FileVersion(6, 3, 1, 885)) >= 0) then // Win9x/Win2k/WinXP version
  Begin
    // quartz.dll is the DX8.1b version, so we must be at least DX8.1b
    pdwDirectXVersionMajor := 8;
    pdwDirectXVersionMinor := 1;
    pcDirectXVersionLetter := 'b';
  End;

  If ((dpnet_Version.Major = 4) and (CompareFileVersion(dpnet_Version, FileVersion(4, 9, 0, 134)) >= 0)) or // Win9x version
     ((dpnet_Version.Major = 5) and (CompareFileVersion(dpnet_Version, FileVersion(5, 2, 3677, 134)) >= 0)) then // Win2k/WinXP version
  Begin
    // dpnet.dll is the DX8.2 version, so we must be at least DX8.2
    pdwDirectXVersionMajor := 8;
    pdwDirectXVersionMinor := 2;
    pcDirectXVersionLetter := ' ';
  End;

  If ((d3d9_Version.Major = 4) and (CompareFileVersion(d3d9_Version, FileVersion(4, 9, 0, 900)) >= 0)) or // Win9x version
     ((d3d9_Version.Major = 5) and (CompareFileVersion(d3d9_Version, FileVersion(5, 3, 0, 900)) >= 0)) then // Win2k/WinXP version
  Begin
    // d3d9.dll is the DX9.0 version, so we must be at least DX9.0
    pdwDirectXVersionMajor := 9;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := ' ';
  End;

  If ((d3d9_Version.Major = 4) and (CompareFileVersion(d3d9_Version, FileVersion(4, 9, 0, 901)) >= 0)) or // Win9x version
     ((d3d9_Version.Major = 5) and (CompareFileVersion(d3d9_Version, FileVersion(5, 3, 0, 901)) >= 0)) then // Win2k/WinXP version
  Begin
    // d3d9.dll is the DX9.0a version, so we must be at least DX9.0a
    pdwDirectXVersionMajor := 9;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := 'a';
  End;

  If ((d3d9_Version.Major = 4) and (CompareFileVersion(d3d9_Version, FileVersion(4, 9, 0, 902)) >= 0)) or // Win9x version
     ((d3d9_Version.Major = 5) and (CompareFileVersion(d3d9_Version, FileVersion(5, 3, 0, 902)) >= 0)) then // Win2k/WinXP version
  Begin
    // d3d9.dll is the DX9.0b version, so we must be at least DX9.0b
    pdwDirectXVersionMajor := 9;
    pdwDirectXVersionMinor := 0;
    pcDirectXVersionLetter := 'b';
  End;
  Result := s_OK;
end;

var
  dwDirectXVersionMajor : DWORD;
  dwDirectXVersionMinor : DWORD;
  cDirectXVersionLetter : CHAR;

  dwDirectXVersion : DWORD;
Begin
  // Init values to unknown
  pdwDirectXVersion := 0;
  strDirectXVersion := '';

  dwDirectXVersionMajor := 0;
  dwDirectXVersionMinor := 0;
  cDirectXVersionLetter := ' ';

  // First, try to use dxdiag's COM interface to get the DirectX version.
  // The only downside is this will only work on DX9 or later.
  Result := GetDirectXVersionViaDxDiag(dwDirectXVersionMajor, dwDirectXVersionMinor, cDirectXVersionLetter);

  If Result = E_Fail then
    // Getting the DirectX version info from DxDiag failed,
    // so most likely we are on DX8.x or earlier
    Result := GetDirectXVerionViaFileVersions(dwDirectXVersionMajor, dwDirectXVersionMinor, cDirectXVersionLetter);

  // If both techniques failed, then return E_FAIL
  If Result = E_Fail then
    Exit;

  // Set the output values to what we got and return
  // like 0x00080102 which would represent DX8.1b
  dwDirectXVersion := dwDirectXVersionMajor;
  dwDirectXVersion := dwDirectXVersion shl 8;
  dwDirectXVersion := dwDirectXVersion + dwDirectXVersionMinor;
  dwDirectXVersion := dwDirectXVersion shl 8;
  if (Ord(cDirectXVersionLetter) >= 97) and (Ord(cDirectXVersionLetter) <= 122) then
    dwDirectXVersion := dwDirectXVersion + int64(Ord(cDirectXVersionLetter) - 96);
  pdwDirectXVersion := dwDirectXVersion;

  If dwDirectXVersion > 0 then
  Begin
    if cDirectXVersionLetter = ' ' then
      strDirectXVersion := Format('%d.%d', [dwDirectXVersionMajor, dwDirectXVersionMinor])
    else
      strDirectXVersion := Format('%d.%d%s', [dwDirectXVersionMajor, dwDirectXVersionMinor, cDirectXVersionLetter]);
  End;

  Result := S_OK;
End;

// Michael End.

// sb, lee start 2014-08-15
// 최대공약수 greatest common divisor
function GetGCD(AX, AY: Integer): Integer;
begin
  if (Abs(AX) < Abs(AY)) then
    Result := GetGCD(AY, AX)
  else if ((Abs(AX) mod Abs(AY)) = 0) then
    Result := AY
  else
    Result := GetGCD(AY, Abs(AX) mod Abs(AY));
end;

// 최소공배수 Lowest common denominator
function GetLCD(AX, AY: Integer): Integer;
begin
  Result := (AX * AY) div GetGCD(AX, AY);
end;

// 종횡비
function GetAspectRatio(AWidth, AHeight: DWORD): Single;
var
  GCDValue: Integer;
  X, Y: Integer;
begin
  if (AWidth <> 0) and (AHeight <> 0) then
  begin
    GCDValue := GetGCD(AWidth, AHeight);
    X := AWidth div GCDValue;
    Y := AHeight div GCDValue;
  end
  else
  begin
    X := 1;
    Y := 1;
  end;

  Result := (X / Y);
end;

procedure CalcAspectRatio(AWidth, AHeight: DWORD; var AX, AY: DWORD; var ARatio: Single);
var
  GCDValue: Integer;
begin
  if (AWidth <> 0) and (AHeight <> 0) then
  begin
    GCDValue := GetGCD(AWidth, AHeight);
    AX := AWidth div GCDValue;
    AY := AHeight div GCDValue;
  end
  else
  begin
    AX := 1;
    AY := 1;
  end;

  ARatio := (AX / AY);
end;

// 픽셀 종횡비 (PAR)
function GetPixelAspectRatio(AFrameX, AFrameY, ADisplayX, ADisplayY: DWORD): Single;
var
  GCDValue: Integer;
  FrameX, FrameY: Integer;
  DisplayX, DisplayY: Integer;
begin
  if (AFrameX <> 0) and (AFrameY <> 0) then
  begin
    GCDValue := GetGCD(AFrameX, AFrameY);
    FrameX := AFrameX div GCDValue;
    FrameY := AFrameY div GCDValue;
  end
  else
  begin
    FrameX := 1;
    FrameY := 1;
  end;

  if (ADisplayX <> 0) and (ADisplayY <> 0) then
  begin
    GCDValue := GetGCD(ADisplayX, ADisplayY);
    DisplayX := ADisplayX div GCDValue;
    DisplayY := ADisplayY div GCDValue;
  end
  else
  begin
    DisplayX := 1;
    DisplayY := 1;
  end;

  Result := (FrameX / FrameY) / (DisplayX / DisplayY);
end;

// milenko start DMO TMediaBuffer implementation
constructor TMediaBuffer.Create(MaxLen: DWORD);
begin
  inherited Create;
  FRefCount := 0;
  FMaxLength := MaxLen;
  FLength := 0;
  FData := nil;
  FData := AllocMem(MaxLen);
  Assert(Assigned(FData));
end;

destructor TMediaBuffer.Destroy;
begin
  if Assigned(FData) then
  begin
    FreeMem(FData);
    FData := nil;
  end;
end;

class function TMediaBuffer.CreateBuffer(MaxLen: DWORD; const IID: TGUID; out Obj): HRESULT;
var
  pBuffer: TMediaBuffer;
begin
  try
    pBuffer := TMediaBuffer.Create(MaxLen);
    Result := pBuffer.QueryInterface(IID, Obj);
  except
    Result := E_OUTOFMEMORY;
  end;
end;

function TMediaBuffer.QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
begin
  if not Assigned(@Obj) then
  begin
    Result := E_POINTER;
    Exit;
  end else
  if IsEqualGUID(IID, IID_IMediaBuffer) or IsEqualGUID(IID, IUnknown) then
  begin
    if GetInterface(IID,Obj) then
    begin
      Result := S_OK;
      Exit;
    end
  end;
  Pointer(Obj) := nil;
  Result := E_NOINTERFACE;
end;

function TMediaBuffer._AddRef: Integer; stdcall;
begin
  Result := InterlockedIncrement(FRefCount);
end;

function TMediaBuffer._Release: Integer; stdcall;
begin
  Result := InterlockedDecrement(FRefCount);
  if (Result = 0) then Free;
end;

function TMediaBuffer.SetLength(cbLength: DWORD): HResult; stdcall;
begin
  if (cbLength > FMaxLength) then
  begin
    Result := E_INVALIDARG;
  end else
  begin
    FLength := cbLength;
    Result := S_OK;
  end;
end;

function TMediaBuffer.GetMaxLength(out pcbMaxLength: DWORD): HResult; stdcall;
begin
  if not Assigned(@pcbMaxLength) then
  begin
    Result := E_POINTER;
    Exit;
  end else
  begin
    pcbMaxLength := FMaxLength;
    Result := S_OK;
  end;
end;

function TMediaBuffer.GetBufferAndLength(out ppBuffer: PByte; // not filled if NULL
                                         out pcbLength: DWORD    // not filled if NULL
                                         ): HResult; stdcall;
begin
  if not Assigned(@ppBuffer) or not Assigned(@pcbLength) then
  begin
    Result := E_POINTER;
    Exit;
  end;
  ppBuffer := FData;
  pcbLength := FLength;
  Result := S_OK;
end;
// milenko end

{$IFDEF FPC}

// martin begin
function EnlargedUnsignedDivide(Dividend: UInt64; Divisor: ULONG; Remainder: PULONG): ULONG; stdcall;
begin
  if remainder <> nil then
    remainder^ := Dividend mod int64(Divisor);
  Result := Dividend div int64(Divisor);
end;
// martin end

{$ELSE}

// milenko start wxutil implementation
function EnlargedUnsignedDivide(Dividend: ULARGE_INTEGER; Divisor: ULONG; Remainder: PULONG): ULONG; stdcall;
asm
        mov      eax, Dividend.LowPart
        mov      edx, Dividend.HighPart
{$IFDEF WIN64}
        mov      rcx, Remainder
{$ELSE}
        mov      ecx, Remainder
{$ENDIF}
        div      Divisor
        or       ecx,ecx
        jz       @@End
        mov      [ecx],edx
@@End:
end;

{$ENDIF}


function Int32x32To64(a, b: integer): Int64;
asm
        imul     b
end;

function MILLISECONDS_TO_100NS_UNITS(Ms: LONGLONG): LONGLONG;
begin
  Result := Int32x32To64((Ms), (UNITS div MILLISECONDS))
end;

function UInt32x32To64(a, b: DWORD): ULONGLONG;
asm
        mul      b
end;

function llMulDiv(a, b, c, d: LONGLONG): LONGLONG;
var
  ua, ub : ULARGE_INTEGER;
  uc :   DWORDLONG;
  bSign : BOOL;
  p, ud : array[0..1] of ULARGE_INTEGER;
  x : ULARGE_INTEGER;
  uliTotal : ULARGE_INTEGER;
  ullResult : DWORDLONG;
  ulic : ULARGE_INTEGER;
  uliDividend : ULARGE_INTEGER;
  uliResult : ULARGE_INTEGER;
  dwDivisor : DWORD;
  i : integer;
begin
  if a >= 0 then ua.QuadPart := DWORDLONG(a)
            else ua.QuadPart := DWORDLONG(-a);
  if b >= 0 then ub.QuadPart := DWORDLONG(b)
            else ua.QuadPart := DWORDLONG(-b);
  if c >= 0 then uc := DWORDLONG(c)
            else uc := DWORDLONG(-c);
  bSign := (a < 0) xor (b < 0);

  p[0].QuadPart := UInt32x32To64(ua.LowPart, ub.LowPart);

  x.QuadPart := UInt32x32To64(ua.LowPart, ub.HighPart) +
                UInt32x32To64(ua.HighPart, ub.LowPart) +
                p[0].HighPart;

  p[0].HighPart := x.LowPart;
  p[1].QuadPart := UInt32x32To64(ua.HighPart, ub.HighPart) + x.HighPart;

  if (d <> 0) then
  begin
    if (bSign) then
    begin
      ud[0].QuadPart := DWORDLONG(-d);
      if (d > 0) then
      begin
        ud[1].LowPart := $FFFFFFFF;
        ud[1].HighPart := $FFFFFFFF;
      end else ud[1].QuadPart := 0;
    end else
    begin
      ud[0].QuadPart := DWORDLONG(d);
      if (d < 0) then
      begin
        ud[1].LowPart := $FFFFFFFF;
        ud[1].HighPart := $FFFFFFFF;
      end else ud[1].QuadPart := 0;
    end;

    uliTotal.QuadPart  := DWORDLONG(ud[0].LowPart) + p[0].LowPart;
    p[0].LowPart       := uliTotal.LowPart;

    uliTotal.LowPart   := uliTotal.HighPart;
    uliTotal.HighPart  := 0;

    uliTotal.QuadPart  := uliTotal.QuadPart + (DWORDLONG(ud[0].HighPart) + p[0].HighPart);
    p[0].HighPart      := uliTotal.LowPart;

    uliTotal.LowPart   := uliTotal.HighPart;
    uliTotal.HighPart  := 0;

    p[1].QuadPart      := p[1].QuadPart + ud[1].QuadPart + uliTotal.QuadPart;

    if (LongInt(p[1].HighPart) < 0) then
    begin
      bSign := not bSign;
      p[0].QuadPart := not p[0].QuadPart;
      p[1].QuadPart := not p[1].QuadPart;
      p[0].QuadPart := p[0].QuadPart + 1;
      p[1].QuadPart := p[1].QuadPart + LongInt(p[0].QuadPart = 0);
    end;
  end;

  if (c < 0) then bSign := not bSign;

  if (uc <= p[1].QuadPart) then
  begin
    if bSign then Result := LONGLONG($8000000000000000)
             else Result := LONGLONG($7FFFFFFFFFFFFFFF);
    Exit;
  end;

  if (p[1].QuadPart = 0) then
  begin
    ullResult := p[0].QuadPart div uc;
    if bSign then Result := -LONGLONG(ullResult)
             else Result :=  LONGLONG(ullResult);
    Exit;
  end;

  ulic.QuadPart := uc;
  if (ulic.HighPart = 0) then
  begin
    dwDivisor := DWORD(uc);
    uliDividend.HighPart := p[1].LowPart;
    uliDividend.LowPart := p[0].HighPart;

    if (uliDividend.QuadPart >= DWORDLONG(dwDivisor))
      then
        {$IFDEF FPC}
        // martin begin
        uliResult.HighPart := EnlargedUnsignedDivide(uliDividend.QuadPart,dwDivisor,@p[0].HighPart)
        // martin end
        {$ELSE}
        uliResult.HighPart := EnlargedUnsignedDivide(uliDividend,dwDivisor,@p[0].HighPart)
        {$ENDIF}
      else
        uliResult.HighPart := 0;

    {$IFDEF FPC}
    // martin begin
    uliResult.LowPart := EnlargedUnsignedDivide(p[0].QuadPart,dwDivisor,nil);
    // martin end
    {$ELSE}
    uliResult.LowPart := EnlargedUnsignedDivide(p[0],dwDivisor,nil);
    {$ENDIF}

    if bSign then Result := -LONGLONG(uliResult.QuadPart)
             else Result :=  LONGLONG(uliResult.QuadPart);
    Exit;
  end;

  ullResult := 0;

  for i := 0 to 63 do
  begin
    ullResult := ullResult shl 1;
    p[1].QuadPart := p[1].QuadPart shl 1;
    if ((p[0].HighPart and $80000000) <> 0) then p[1].LowPart := p[1].LowPart + 1;
    p[0].QuadPart := p[0].QuadPart shl 1;
    if (uc <= p[1].QuadPart) then
    begin
      p[1].QuadPart := p[1].QuadPart - uc;
      ullResult := ullResult + 1;
    end;
  end;

  if bSign then Result := -LONGLONG(ullResult)
           else Result :=  LONGLONG(ullResult);
end;

function Int64x32Div32(a: LONGLONG; b, c, d: LongInt): LONGLONG;
var
  ua : ULARGE_INTEGER;
  ub :  DWORD;
  uc :  DWORD;
  bSign : BOOL;
  p0 : ULARGE_INTEGER;
  p1 : DWORD;
  x : ULARGE_INTEGER;
  ud0 : ULARGE_INTEGER;
  ud1 : DWORD;
  uliTotal : ULARGE_INTEGER;
  uliDividend : ULARGE_INTEGER;
  uliResult : ULARGE_INTEGER;
  dwDivisor : DWORD;
begin
  if a >= 0 then ua.QuadPart := DWORDLONG(a)
            else ua.QuadPart := DWORDLONG(-a);
  if b >= 0 then ub := DWORD(b)
            else ub := DWORD(-b);
  if c >= 0 then uc := DWORD(c)
            else uc := DWORD(-c);
  bSign := (a < 0) xor (b < 0);

  p0.QuadPart := UInt32x32To64(ua.LowPart, ub);

  if (ua.HighPart <> 0) then
  begin
    x.QuadPart := UInt32x32To64(ua.HighPart, ub) + p0.HighPart;
    p0.HighPart := x.LowPart;
    p1 := x.HighPart;
  end else
  begin
    p1 := 0;
  end;

  if (d <> 0) then
  begin
    if bSign then
    begin
      ud0.QuadPart := DWORDLONG(-(LONGLONG(d)));
      if (d > 0) then ud1 := DWORD(-1)
                 else ud1 := DWORD(0);
    end else
    begin
      ud0.QuadPart := DWORDLONG(d);
      if (d < 0) then ud1 := DWORD(-1)
                 else ud1 := DWORD(0);
    end;
    uliTotal.QuadPart := DWORDLONG(ud0.LowPart) + p0.LowPart;
    p0.LowPart := uliTotal.LowPart;

    uliTotal.LowPart := uliTotal.HighPart;
    uliTotal.HighPart := 0;

    uliTotal.QuadPart := uliTotal.QuadPart + (DWORDLONG(ud0.HighPart) + p0.HighPart);
    p0.HighPart := uliTotal.LowPart;

    p1 := p1 + ud1 + uliTotal.HighPart;

    if (LongInt(p1) < 0) then
    begin
      bSign := not bSign;

      p0.QuadPart := not p0.QuadPart;
      p1 := not p1;
      p0.QuadPart := p0.QuadPart + 1;
      p1 := p1 + DWORD(p0.QuadPart = 0);
    end;
  end;

  dwDivisor := uc;

  if (c < 0) then bSign := not bSign;

  if (uc <= p1) then
  begin
    if bSign then Result := LONGLONG($8000000000000000)
             else Result := LONGLONG($7FFFFFFFFFFFFFFF);
    Exit;
  end;

  uliDividend.HighPart := p1;
  uliDividend.LowPart := p0.HighPart;
  if (uliDividend.QuadPart >= DWORDLONG(dwDivisor)) then
  begin
    {$IFDEF FPC}
    // martin begin
    uliResult.HighPart := EnlargedUnsignedDivide(uliDividend.QuadPart, dwDivisor, @p0.HighPart);
    // martin end
    {$ELSE}
    uliResult.HighPart := EnlargedUnsignedDivide(uliDividend, dwDivisor, @p0.HighPart);
    {$ENDIF}
  end else
  begin
    uliResult.HighPart := 0;
  end;

  {$IFDEF FPC}
  // martin begin
  uliResult.LowPart := EnlargedUnsignedDivide(p0.QuadPart, dwDivisor, nil);
  // martin end
  {$ELSE}
  uliResult.LowPart := EnlargedUnsignedDivide(p0, dwDivisor, nil);
  {$ENDIF}

  if bSign then Result := -LONGLONG(uliResult.QuadPart)
           else Result :=  LONGLONG(uliResult.QuadPart);
end;

function HRESULT_FROM_WIN32(x: DWORD): HRESULT;
begin
  if HRESULT(x) <= 0 then
    Result := HRESULT(x)
  else
    Result := HRESULT((x and $0000FFFF) or (FACILITY_WIN32 shl 16) or $80000000);
end;

function AmGetLastErrorToHResult: HRESULT;
var
  LastError: DWORD;
begin
  LastError := GetLastError;
  if(LastError <> 0) then Result := HRESULT_FROM_WIN32(LastError)
                     else Result := E_FAIL;
end;

function IsEqualObject(pFirst, pSecond: IUnknown): Boolean;
var
  pUnknown1,           // Retrieve the IUnknown interface
  pUnknown2: IUnknown; // Retrieve the other IUnknown interface
begin
  // Different objects can't have the same interface pointer for
  // any interface

  if (pFirst = pSecond) then
  begin
    Result := True;
    Exit;
  end;

  // OK - do it the hard way - check if they have the same
  // IUnknown pointers - a single object can only have one of these

  ASSERT(pFirst <> nil);
  ASSERT(pSecond <> nil);

  // See if the IUnknown pointers match

  Result := Succeeded(pFirst.QueryInterface(IUnknown,pUnknown1));
  if (Result) then
  begin
  end;
  ASSERT(Result);
  ASSERT(pUnknown1 <> nil);

  Result := Succeeded(pSecond.QueryInterface(IUnknown,pUnknown2));

  // get rid of Delphi compiler warnings ..
  if (Result) then
  begin
  end;

  ASSERT(Result);
  ASSERT(pUnknown2 <> nil);

  // Release the extra interfaces we hold

  Result := (pUnknown1 = pUnknown2);
  pUnknown1 := nil;
  pUnknown2 := nil;
end;
// milenko end

// milenko start namedguid implementation
function GetGUIDString(GUID: TGUID): String;
begin
  if IsEqualGUID(GUID,MEDIASUBTYPE_AIFF) then Result := 'MEDIASUBTYPE_AIFF'
  else if IsEqualGUID(GUID,MEDIASUBTYPE_AU) then Result := 'MEDIASUBTYPE_AU'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_NTSC_M) then Result := 'MEDIASUBTYPE_AnalogVideo_NTSC_M'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_PAL_B) then Result := 'MEDIASUBTYPE_AnalogVideo_PAL_B'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_PAL_D) then Result := 'MEDIASUBTYPE_AnalogVideo_PAL_D'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_PAL_G) then Result := 'MEDIASUBTYPE_AnalogVideo_PAL_G'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_PAL_H) then Result := 'MEDIASUBTYPE_AnalogVideo_PAL_H'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_PAL_I) then Result := 'MEDIASUBTYPE_AnalogVideo_PAL_I'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_PAL_M) then Result := 'MEDIASUBTYPE_AnalogVideo_PAL_M'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_PAL_N) then Result := 'MEDIASUBTYPE_AnalogVideo_PAL_N'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_SECAM_B) then Result := 'MEDIASUBTYPE_AnalogVideo_SECAM_B'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_SECAM_D) then Result := 'MEDIASUBTYPE_AnalogVideo_SECAM_D'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_SECAM_G) then Result := 'MEDIASUBTYPE_AnalogVideo_SECAM_G'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_SECAM_H) then Result := 'MEDIASUBTYPE_AnalogVideo_SECAM_H'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_SECAM_K) then Result := 'MEDIASUBTYPE_AnalogVideo_SECAM_K'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_SECAM_K1) then Result := 'MEDIASUBTYPE_AnalogVideo_SECAM_K1'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AnalogVideo_SECAM_L) then Result := 'MEDIASUBTYPE_AnalogVideo_SECAM_L'

  else if IsEqualGuid(GUID,MEDIASUBTYPE_ARGB1555) then Result := 'MEDIASUBTYPE_ARGB1555'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_ARGB4444) then Result := 'MEDIASUBTYPE_ARGB4444'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_ARGB32) then Result := 'MEDIASUBTYPE_ARGB32'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_A2R10G10B10) then Result := 'MEDIASUBTYPE_A2R10G10B10'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_A2B10G10R10) then Result := 'MEDIASUBTYPE_A2B10G10R10'

  else if IsEqualGuid(GUID,MEDIASUBTYPE_AYUV) then Result := 'MEDIASUBTYPE_AYUV'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AI44) then Result := 'MEDIASUBTYPE_AI44'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_IA44) then Result := 'MEDIASUBTYPE_IA44'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_NV12) then Result := 'MEDIASUBTYPE_NV12'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_IMC1) then Result := 'MEDIASUBTYPE_IMC1'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_IMC2) then Result := 'MEDIASUBTYPE_IMC2'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_IMC3) then Result := 'MEDIASUBTYPE_IMC3'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_IMC4) then Result := 'MEDIASUBTYPE_IMC4'

  else if IsEqualGuid(GUID,MEDIASUBTYPE_Asf) then Result := 'MEDIASUBTYPE_Asf'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_Avi) then Result := 'MEDIASUBTYPE_Avi'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_CFCC) then Result := 'MEDIASUBTYPE_CFCC'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_CLJR) then Result := 'MEDIASUBTYPE_CLJR'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_CPLA) then Result := 'MEDIASUBTYPE_CPLA'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_CLPL) then Result := 'MEDIASUBTYPE_CLPL'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DOLBY_AC3) then Result := 'MEDIASUBTYPE_DOLBY_AC3'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DOLBY_AC3_SPDIF) then Result := 'MEDIASUBTYPE_DOLBY_AC3_SPDIF'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DVCS) then Result := 'MEDIASUBTYPE_DVCS'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DVD_LPCM_AUDIO) then Result := 'MEDIASUBTYPE_DVD_LPCM_AUDIO'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DVD_NAVIGATION_DSI) then Result := 'MEDIASUBTYPE_DVD_NAVIGATION_DSI'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DVD_NAVIGATION_PCI) then Result := 'MEDIASUBTYPE_DVD_NAVIGATION_PCI'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DVD_NAVIGATION_PROVIDER) then Result := 'MEDIASUBTYPE_DVD_NAVIGATION_PROVIDER'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DVD_SUBPICTURE) then Result := 'MEDIASUBTYPE_DVD_SUBPICTURE'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DVSD) then Result := 'MEDIASUBTYPE_DVSD'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DRM_Audio) then Result := 'MEDIASUBTYPE_DRM_Audio'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DssAudio) then Result := 'MEDIASUBTYPE_DssAudio'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_DssVideo) then Result := 'MEDIASUBTYPE_DssVideo'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_IF09) then Result := 'MEDIASUBTYPE_IF09'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_IEEE_FLOAT) then Result := 'MEDIASUBTYPE_IEEE_FLOAT'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_IJPG) then Result := 'MEDIASUBTYPE_IJPG'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_IYUV) then Result := 'MEDIASUBTYPE_IYUV'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_Line21_BytePair) then Result := 'MEDIASUBTYPE_Line21_BytePair'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_Line21_GOPPacket) then Result := 'MEDIASUBTYPE_Line21_GOPPacket'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_Line21_VBIRawData) then Result := 'MEDIASUBTYPE_Line21_VBIRawData'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MDVF) then Result := 'MEDIASUBTYPE_MDVF'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MJPG) then Result := 'MEDIASUBTYPE_MJPG'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG1Audio) then Result := 'MEDIASUBTYPE_MPEG1Audio'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG1AudioPayload) then Result := 'MEDIASUBTYPE_MPEG1AudioPayload'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG1Packet) then Result := 'MEDIASUBTYPE_MPEG1Packet'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG1Payload) then Result := 'MEDIASUBTYPE_MPEG1Payload'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG1System) then Result := 'MEDIASUBTYPE_MPEG1System'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG1Video) then Result := 'MEDIASUBTYPE_MPEG1Video'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG1VideoCD) then Result := 'MEDIASUBTYPE_MPEG1VideoCD'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG2_AUDIO) then Result := 'MEDIASUBTYPE_MPEG2_AUDIO'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG2_PROGRAM) then Result := 'MEDIASUBTYPE_MPEG2_PROGRAM'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG2_TRANSPORT) then Result := 'MEDIASUBTYPE_MPEG2_TRANSPORT'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MPEG2_VIDEO) then Result := 'MEDIASUBTYPE_MPEG2_VIDEO'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_None) then Result := 'MEDIASUBTYPE_None'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_Overlay) then Result := 'MEDIASUBTYPE_Overlay'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_PCM) then Result := 'MEDIASUBTYPE_PCM'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_PCMAudio_Obsolete) then Result := 'MEDIASUBTYPE_PCMAudio_Obsolete'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_Plum) then Result := 'MEDIASUBTYPE_Plum'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_QTJpeg) then Result := 'MEDIASUBTYPE_QTJpeg'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_QTMovie) then Result := 'MEDIASUBTYPE_QTMovie'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_QTRle) then Result := 'MEDIASUBTYPE_QTRle'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_QTRpza) then Result := 'MEDIASUBTYPE_QTRpza'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_QTSmc) then Result := 'MEDIASUBTYPE_QTSmc'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_RAW_SPORT) then Result := 'MEDIASUBTYPE_RAW_SPORT'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_RGB1) then Result := 'MEDIASUBTYPE_RGB1'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_RGB24) then Result := 'MEDIASUBTYPE_RGB24'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_RGB32) then Result := 'MEDIASUBTYPE_RGB32'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_RGB4) then Result := 'MEDIASUBTYPE_RGB4'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_RGB555) then Result := 'MEDIASUBTYPE_RGB555'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_RGB565) then Result := 'MEDIASUBTYPE_RGB565'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_RGB8) then Result := 'MEDIASUBTYPE_RGB8'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_SPDIF_TAG_241h) then Result := 'MEDIASUBTYPE_SPDIF_TAG_241h'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_TELETEXT) then Result := 'MEDIASUBTYPE_TELETEXT'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_TVMJ) then Result := 'MEDIASUBTYPE_TVMJ'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_UYVY) then Result := 'MEDIASUBTYPE_UYVY'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_VPVBI) then Result := 'MEDIASUBTYPE_VPVBI'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_VPVideo) then Result := 'MEDIASUBTYPE_VPVideo'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_WAKE) then Result := 'MEDIASUBTYPE_WAKE'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_WAVE) then Result := 'MEDIASUBTYPE_WAVE'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_Y211) then Result := 'MEDIASUBTYPE_Y211'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_Y411) then Result := 'MEDIASUBTYPE_Y411'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_Y41P) then Result := 'MEDIASUBTYPE_Y41P'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_YUY2) then Result := 'MEDIASUBTYPE_YUY2'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_YV12) then Result := 'MEDIASUBTYPE_YV12'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_YVU9) then Result := 'MEDIASUBTYPE_YVU9'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_YVYU) then Result := 'MEDIASUBTYPE_YVYU'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_YUYV) then Result := 'MEDIASUBTYPE_YUYV'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_dvhd) then Result := 'MEDIASUBTYPE_dvhd'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_dvsd) then Result := 'MEDIASUBTYPE_dvsd'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_dvsl) then Result := 'MEDIASUBTYPE_dvsl'

// sb, lee start 2016-08-10
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AVC1) then Result := 'MEDIASUBTYPE_AVC1'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_dvc) then Result := 'MEDIASUBTYPE_dvc'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_FLV1) then Result := 'MEDIASUBTYPE_FLV1'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_FMP4) then Result := 'MEDIASUBTYPE_FMP4'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_H263) then Result := 'MEDIASUBTYPE_H263'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_H264) then Result := 'MEDIASUBTYPE_H264'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_H265) then Result := 'MEDIASUBTYPE_H265'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_HEVC) then Result := 'MEDIASUBTYPE_HEVC'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_HVC1) then Result := 'MEDIASUBTYPE_HVC1'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_XVID) then Result := 'MEDIASUBTYPE_XVID'

  else if IsEqualGuid(GUID,MEDIASUBTYPE_PCM) then Result := 'MEDIASUBTYPE_PCM'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_ADTS) then Result := 'MEDIASUBTYPE_ADTS'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_AMR) then Result := 'MEDIASUBTYPE_AMR'
  else if IsEqualGuid(GUID,MEDIASUBTYPE_MP2) then Result := 'MEDIASUBTYPE_MP2'
// sb, lee end

  else if IsEqualGuid(GUID,MEDIATYPE_AUXLine21Data) then Result := 'MEDIATYPE_AUXLine21Data'
  else if IsEqualGuid(GUID,MEDIATYPE_AnalogAudio) then Result := 'MEDIATYPE_AnalogAudio'
  else if IsEqualGuid(GUID,MEDIATYPE_AnalogVideo) then Result := 'MEDIATYPE_AnalogVideo'
  else if IsEqualGuid(GUID,MEDIATYPE_Audio) then Result := 'MEDIATYPE_Audio'
  else if IsEqualGuid(GUID,MEDIATYPE_DVD_ENCRYPTED_PACK) then Result := 'MEDIATYPE_DVD_ENCRYPTED_PACK'
  else if IsEqualGuid(GUID,MEDIATYPE_DVD_NAVIGATION) then Result := 'MEDIATYPE_DVD_NAVIGATION'
  else if IsEqualGuid(GUID,MEDIATYPE_File) then Result := 'MEDIATYPE_File'
  else if IsEqualGuid(GUID,MEDIATYPE_Interleaved) then Result := 'MEDIATYPE_Interleaved'
  else if IsEqualGuid(GUID,MEDIATYPE_LMRT) then Result := 'MEDIATYPE_LMRT'
  else if IsEqualGuid(GUID,MEDIATYPE_MPEG1SystemStream) then Result := 'MEDIATYPE_MPEG1SystemStream'
  else if IsEqualGuid(GUID,MEDIATYPE_MPEG2_PES) then Result := 'MEDIATYPE_MPEG2_PES'
  else if IsEqualGuid(GUID,MEDIATYPE_Midi) then Result := 'MEDIATYPE_Midi'
  else if IsEqualGuid(GUID,MEDIATYPE_ScriptCommand) then Result := 'MEDIATYPE_ScriptCommand'
  else if IsEqualGuid(GUID,MEDIATYPE_Stream) then Result := 'MEDIATYPE_Stream'
  else if IsEqualGuid(GUID,MEDIATYPE_Text) then Result := 'MEDIATYPE_Text'
  else if IsEqualGuid(GUID,MEDIATYPE_Timecode) then Result := 'MEDIATYPE_Timecode'
  else if IsEqualGuid(GUID,MEDIATYPE_URL_STREAM) then Result := 'MEDIATYPE_URL_STREAM'
  else if IsEqualGuid(GUID,MEDIATYPE_VBI) then Result := 'MEDIATYPE_VBI'
  else if IsEqualGuid(GUID,MEDIATYPE_Video) then Result := 'MEDIATYPE_Video'

  else if IsEqualGuid(GUID,WMMEDIATYPE_Audio) then Result := 'WMMEDIATYPE_Audio'
  else if IsEqualGuid(GUID,WMMEDIATYPE_Video) then Result := 'WMMEDIATYPE_Video'
  else if IsEqualGuid(GUID,WMMEDIATYPE_Script) then Result := 'WMMEDIATYPE_Script'
  else if IsEqualGuid(GUID,WMMEDIATYPE_Image) then Result := 'WMMEDIATYPE_Image'
  else if IsEqualGuid(GUID,WMMEDIATYPE_FileTransfer) then Result := 'WMMEDIATYPE_FileTransfer'
  else if IsEqualGuid(GUID,WMMEDIATYPE_Text) then Result := 'WMMEDIATYPE_Text'

  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_Base) then Result := 'WMMEDIASUBTYPE_Base'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_RGB1) then Result := 'WMMEDIASUBTYPE_RGB1'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_RGB4) then Result := 'WMMEDIASUBTYPE_RGB4'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_RGB8) then Result := 'WMMEDIASUBTYPE_RGB8'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_RGB565) then Result := 'WMMEDIASUBTYPE_RGB565'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_RGB555) then Result := 'WMMEDIASUBTYPE_RGB555'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_RGB24) then Result := 'WMMEDIASUBTYPE_RGB24'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_RGB32) then Result := 'WMMEDIASUBTYPE_RGB32'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_I420) then Result := 'WMMEDIASUBTYPE_I420'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_IYUV) then Result := 'WMMEDIASUBTYPE_IYUV'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_YV12) then Result := 'WMMEDIASUBTYPE_YV12'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_YUY2) then Result := 'WMMEDIASUBTYPE_YUY2'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_UYVY) then Result := 'WMMEDIASUBTYPE_UYVY'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_YVYU) then Result := 'WMMEDIASUBTYPE_YVYU'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_YVU9) then Result := 'WMMEDIASUBTYPE_YVU9'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_MP43) then Result := 'WMMEDIASUBTYPE_MP43'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_MP4S) then Result := 'WMMEDIASUBTYPE_MP4S'

  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_WMV1) then Result := 'WMMEDIASUBTYPE_WMV1'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_WMV2) then Result := 'WMMEDIASUBTYPE_WMV2'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_WMV3) then Result := 'WMMEDIASUBTYPE_WMV3'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_MSS1) then Result := 'WMMEDIASUBTYPE_MSS1'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_MSS2) then Result := 'WMMEDIASUBTYPE_MSS2'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_MPEG2_VIDEO) then Result := 'WMMEDIASUBTYPE_MPEG2_VIDEO'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_PCM) then Result := 'WMMEDIASUBTYPE_PCM'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_DRM) then Result := 'WMMEDIASUBTYPE_DRM'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_WMAudioV9) then Result := 'WMMEDIASUBTYPE_WMAudioV9'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_WMAudio_Lossless) then Result := 'WMMEDIASUBTYPE_WMAudio_Lossless'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_WMAudioV8) then Result := 'WMMEDIASUBTYPE_WMAudioV8'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_WMAudioV7) then Result := 'WMMEDIASUBTYPE_WMAudioV7'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_WMAudioV2) then Result := 'WMMEDIASUBTYPE_WMAudioV2'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_ACELPnet) then Result := 'WMMEDIASUBTYPE_ACELPnet'
  else if IsEqualGuid(GUID,WMMEDIASUBTYPE_WMSP1) then Result := 'WMMEDIASUBTYPE_WMSP1'

  else if IsEqualGuid(GUID,WMFORMAT_VideoInfo) then Result := 'WMFORMAT_VideoInfo'
  else if IsEqualGuid(GUID,WMFORMAT_WaveFormatEx) then Result := 'WMFORMAT_WaveFormatEx'
  else if IsEqualGuid(GUID,WMFORMAT_Script) then Result := 'WMFORMAT_Script'
  else if IsEqualGuid(GUID,WMFORMAT_MPEG2Video) then Result := 'WMFORMAT_MPEG2Video'

  else if IsEqualGuid(GUID,WMSCRIPTTYPE_TwoStrings) then Result := 'WMSCRIPTTYPE_TwoStrings'

  else if IsEqualGuid(GUID,PIN_CATEGORY_ANALOGVIDEOIN) then Result := 'PIN_CATEGORY_ANALOGVIDEOIN'
  else if IsEqualGuid(GUID,PIN_CATEGORY_CAPTURE) then Result := 'PIN_CATEGORY_CAPTURE'
  else if IsEqualGuid(GUID,PIN_CATEGORY_CC) then Result := 'PIN_CATEGORY_CC'
  else if IsEqualGuid(GUID,PIN_CATEGORY_EDS) then Result := 'PIN_CATEGORY_EDS'
  else if IsEqualGuid(GUID,PIN_CATEGORY_NABTS) then Result := 'PIN_CATEGORY_NABTS'
  else if IsEqualGuid(GUID,PIN_CATEGORY_PREVIEW) then Result := 'PIN_CATEGORY_PREVIEW'
  else if IsEqualGuid(GUID,PIN_CATEGORY_STILL) then Result := 'PIN_CATEGORY_STILL'
  else if IsEqualGuid(GUID,PIN_CATEGORY_TELETEXT) then Result := 'PIN_CATEGORY_TELETEXT'
  else if IsEqualGuid(GUID,PIN_CATEGORY_TIMECODE) then Result := 'PIN_CATEGORY_TIMECODE'
  else if IsEqualGuid(GUID,PIN_CATEGORY_VBI) then Result := 'PIN_CATEGORY_VBI'
  else if IsEqualGuid(GUID,PIN_CATEGORY_VIDEOPORT) then Result := 'PIN_CATEGORY_VIDEOPORT'
  else if IsEqualGuid(GUID,PIN_CATEGORY_VIDEOPORT_VBI) then Result := 'PIN_CATEGORY_VIDEOPORT_VBI'

  else if IsEqualGuid(GUID,CLSID_ACMWrapper) then Result := 'CLSID_ACMWrapper'
  else if IsEqualGuid(GUID,CLSID_AVICo) then Result := 'CLSID_AVICo'
  else if IsEqualGuid(GUID,CLSID_AVIDec) then Result := 'CLSID_AVIDec'
  else if IsEqualGuid(GUID,CLSID_AVIDoc) then Result := 'CLSID_AVIDoc'
  else if IsEqualGuid(GUID,CLSID_AVIDraw) then Result := 'CLSID_AVIDraw'
  else if IsEqualGuid(GUID,CLSID_AVIMIDIRender) then Result := 'CLSID_AVIMIDIRender'
  else if IsEqualGuid(GUID,CLSID_ActiveMovieCategories) then Result := 'CLSID_ActiveMovieCategories'
  else if IsEqualGuid(GUID,CLSID_AnalogVideoDecoderPropertyPage) then Result := 'CLSID_AnalogVideoDecoderPropertyPage'
  else if IsEqualGuid(GUID,CLSID_WMAsfReader) then Result := 'CLSID_WMAsfReader'
  else if IsEqualGuid(GUID,CLSID_WMAsfWriter) then Result := 'CLSID_WMAsfWriter'
  else if IsEqualGuid(GUID,CLSID_AsyncReader) then Result := 'CLSID_AsyncReader'
  else if IsEqualGuid(GUID,CLSID_AudioCompressorCategory) then Result := 'CLSID_AudioCompressorCategory'
  else if IsEqualGuid(GUID,CLSID_AudioInputDeviceCategory) then Result := 'CLSID_AudioInputDeviceCategory'
  else if IsEqualGuid(GUID,CLSID_AudioProperties) then Result := 'CLSID_AudioProperties'
  else if IsEqualGuid(GUID,CLSID_AudioRecord) then Result := 'CLSID_AudioRecord'
  else if IsEqualGuid(GUID,CLSID_AudioRender) then Result := 'CLSID_AudioRender'
  else if IsEqualGuid(GUID,CLSID_AudioRendererCategory) then Result := 'CLSID_AudioRendererCategory'
  else if IsEqualGuid(GUID,CLSID_AviDest) then Result := 'CLSID_AviDest'
  else if IsEqualGuid(GUID,CLSID_AviMuxProptyPage) then Result := 'CLSID_AviMuxProptyPage'
  else if IsEqualGuid(GUID,CLSID_AviMuxProptyPage1) then Result := 'CLSID_AviMuxProptyPage1'
  else if IsEqualGuid(GUID,CLSID_AviReader) then Result := 'CLSID_AviReader'
  else if IsEqualGuid(GUID,CLSID_AviSplitter) then Result := 'CLSID_AviSplitter'
  else if IsEqualGuid(GUID,CLSID_CAcmCoClassManager) then Result := 'CLSID_CAcmCoClassManager'
  else if IsEqualGuid(GUID,CLSID_CDeviceMoniker) then Result := 'CLSID_CDeviceMoniker'
  else if IsEqualGuid(GUID,CLSID_CIcmCoClassManager) then Result := 'CLSID_CIcmCoClassManager'
  else if IsEqualGuid(GUID,CLSID_CMidiOutClassManager) then Result := 'CLSID_CMidiOutClassManager'
  else if IsEqualGuid(GUID,CLSID_CMpegAudioCodec) then Result := 'CLSID_CMpegAudioCodec'
  else if IsEqualGuid(GUID,CLSID_CMpegVideoCodec) then Result := 'CLSID_CMpegVideoCodec'
  else if IsEqualGuid(GUID,CLSID_CQzFilterClassManager) then Result := 'CLSID_CQzFilterClassManager'
  else if IsEqualGuid(GUID,CLSID_CVidCapClassManager) then Result := 'CLSID_CVidCapClassManager'
  else if IsEqualGuid(GUID,CLSID_CWaveOutClassManager) then Result := 'CLSID_CWaveOutClassManager'
  else if IsEqualGuid(GUID,CLSID_CWaveinClassManager) then Result := 'CLSID_CWaveinClassManager'
  else if IsEqualGuid(GUID,CLSID_CameraControlPropertyPage) then Result := 'CLSID_CameraControlPropertyPage'
  else if IsEqualGuid(GUID,CLSID_CaptureGraphBuilder) then Result := 'CLSID_CaptureGraphBuilder'
  else if IsEqualGuid(GUID,CLSID_CaptureProperties) then Result := 'CLSID_CaptureProperties'
  else if IsEqualGuid(GUID,CLSID_Colour) then Result := 'CLSID_Colour'
  else if IsEqualGuid(GUID,CLSID_CrossbarFilterPropertyPage) then Result := 'CLSID_CrossbarFilterPropertyPage'
  else if IsEqualGuid(GUID,CLSID_DSoundRender) then Result := 'CLSID_DSoundRender'
  else if IsEqualGuid(GUID,CLSID_DVDHWDecodersCategory) then Result := 'CLSID_DVDHWDecodersCategory'
  else if IsEqualGuid(GUID,CLSID_DVDNavigator) then Result := 'CLSID_DVDNavigator'
  else if IsEqualGuid(GUID,CLSID_DVDecPropertiesPage) then Result := 'CLSID_DVDecPropertiesPage'
  else if IsEqualGuid(GUID,CLSID_DVEncPropertiesPage) then Result := 'CLSID_DVEncPropertiesPage'
  else if IsEqualGuid(GUID,CLSID_DVMux) then Result := 'CLSID_DVMux'
  else if IsEqualGuid(GUID,CLSID_DVMuxPropertyPage) then Result := 'CLSID_DVMuxPropertyPage'
  else if IsEqualGuid(GUID,CLSID_DVSplitter) then Result := 'CLSID_DVSplitter'
  else if IsEqualGuid(GUID,CLSID_DVVideoCodec) then Result := 'CLSID_DVVideoCodec'
  else if IsEqualGuid(GUID,CLSID_DVVideoEnc) then Result := 'CLSID_DVVideoEnc'
  else if IsEqualGuid(GUID,CLSID_DirectDraw) then Result := 'CLSID_DirectDraw'
  else if IsEqualGuid(GUID,CLSID_DirectDrawClipper) then Result := 'CLSID_DirectDrawClipper'
  else if IsEqualGuid(GUID,CLSID_DirectDrawProperties) then Result := 'CLSID_DirectDrawProperties'
  else if IsEqualGuid(GUID,CLSID_Dither) then Result := 'CLSID_Dither'
  else if IsEqualGuid(GUID,CLSID_DvdGraphBuilder) then Result := 'CLSID_DvdGraphBuilder'
  else if IsEqualGuid(GUID,CLSID_FGControl) then Result := 'CLSID_FGControl'
  else if IsEqualGuid(GUID,CLSID_FileSource) then Result := 'CLSID_FileSource'
  else if IsEqualGuid(GUID,CLSID_FileWriter) then Result := 'CLSID_FileWriter'
  else if IsEqualGuid(GUID,CLSID_FilterGraph) then Result := 'CLSID_FilterGraph'
  else if IsEqualGuid(GUID,CLSID_FilterGraphNoThread) then Result := 'CLSID_FilterGraphNoThread'
  else if IsEqualGuid(GUID,CLSID_FilterMapper) then Result := 'CLSID_FilterMapper'
  else if IsEqualGuid(GUID,CLSID_FilterMapper2) then Result := 'CLSID_FilterMapper2'
  else if IsEqualGuid(GUID,CLSID_InfTee) then Result := 'CLSID_InfTee'
  else if IsEqualGuid(GUID,CLSID_LegacyAmFilterCategory) then Result := 'CLSID_LegacyAmFilterCategory'
  else if IsEqualGuid(GUID,CLSID_Line21Decoder) then Result := 'CLSID_Line21Decoder'
  else if IsEqualGuid(GUID,CLSID_MOVReader) then Result := 'CLSID_MOVReader'
  else if IsEqualGuid(GUID,CLSID_MPEG1Doc) then Result := 'CLSID_MPEG1Doc'
  else if IsEqualGuid(GUID,CLSID_MPEG1PacketPlayer) then Result := 'CLSID_MPEG1PacketPlayer'
  else if IsEqualGuid(GUID,CLSID_MPEG1Splitter) then Result := 'CLSID_MPEG1Splitter'
  else if IsEqualGuid(GUID,CLSID_MediaPropertyBag) then Result := 'CLSID_MediaPropertyBag'
  else if IsEqualGuid(GUID,CLSID_MemoryAllocator) then Result := 'CLSID_MemoryAllocator'
  else if IsEqualGuid(GUID,CLSID_MidiRendererCategory) then Result := 'CLSID_MidiRendererCategory'
  else if IsEqualGuid(GUID,CLSID_ModexProperties) then Result := 'CLSID_ModexProperties'
  else if IsEqualGuid(GUID,CLSID_ModexRenderer) then Result := 'CLSID_ModexRenderer'
  else if IsEqualGuid(GUID,CLSID_OverlayMixer) then Result := 'CLSID_OverlayMixer'
  else if IsEqualGuid(GUID,CLSID_PerformanceProperties) then Result := 'CLSID_PerformanceProperties'
  else if IsEqualGuid(GUID,CLSID_PersistMonikerPID) then Result := 'CLSID_PersistMonikerPID'
  else if IsEqualGuid(GUID,CLSID_ProtoFilterGraph) then Result := 'CLSID_ProtoFilterGraph'
  else if IsEqualGuid(GUID,CLSID_QualityProperties) then Result := 'CLSID_QualityProperties'
  else if IsEqualGuid(GUID,CLSID_SeekingPassThru) then Result := 'CLSID_SeekingPassThru'
  else if IsEqualGuid(GUID,CLSID_SmartTee) then Result := 'CLSID_SmartTee'
  else if IsEqualGuid(GUID,CLSID_SystemClock) then Result := 'CLSID_SystemClock'
  else if IsEqualGuid(GUID,CLSID_SystemDeviceEnum) then Result := 'CLSID_SystemDeviceEnum'
  else if IsEqualGuid(GUID,CLSID_TVAudioFilterPropertyPage) then Result := 'CLSID_TVAudioFilterPropertyPage'
  else if IsEqualGuid(GUID,CLSID_TVTunerFilterPropertyPage) then Result := 'CLSID_TVTunerFilterPropertyPage'
  else if IsEqualGuid(GUID,CLSID_TextRender) then Result := 'CLSID_TextRender'
  else if IsEqualGuid(GUID,CLSID_URLReader) then Result := 'CLSID_URLReader'
  else if IsEqualGuid(GUID,CLSID_VBISurfaces) then Result := 'CLSID_VBISurfaces'
  else if IsEqualGuid(GUID,CLSID_VPObject) then Result := 'CLSID_VPObject'
  else if IsEqualGuid(GUID,CLSID_VPVBIObject) then Result := 'CLSID_VPVBIObject'
  else if IsEqualGuid(GUID,CLSID_VfwCapture) then Result := 'CLSID_VfwCapture'
  else if IsEqualGuid(GUID,CLSID_VideoCompressorCategory) then Result := 'CLSID_VideoCompressorCategory'
  else if IsEqualGuid(GUID,CLSID_VideoInputDeviceCategory) then Result := 'CLSID_VideoInputDeviceCategory'
  else if IsEqualGuid(GUID,CLSID_VideoProcAmpPropertyPage) then Result := 'CLSID_VideoProcAmpPropertyPage'
  else if IsEqualGuid(GUID,CLSID_VideoRenderer) then Result := 'CLSID_VideoRenderer'
  else if IsEqualGuid(GUID,CLSID_VideoStreamConfigPropertyPage) then Result := 'CLSID_VideoStreamConfigPropertyPage'

  else if IsEqualGuid(GUID,CLSID_WMMUTEX_Language) then Result := 'CLSID_WMMUTEX_Language'
  else if IsEqualGuid(GUID,CLSID_WMMUTEX_Bitrate) then Result := 'CLSID_WMMUTEX_Bitrate'
  else if IsEqualGuid(GUID,CLSID_WMMUTEX_Presentation) then Result := 'CLSID_WMMUTEX_Presentation'
  else if IsEqualGuid(GUID,CLSID_WMMUTEX_Unknown) then Result := 'CLSID_WMMUTEX_Unknown'

  else if IsEqualGuid(GUID,CLSID_WMBandwidthSharing_Exclusive) then Result := 'CLSID_WMBandwidthSharing_Exclusive'
  else if IsEqualGuid(GUID,CLSID_WMBandwidthSharing_Partial) then Result := 'CLSID_WMBandwidthSharing_Partial'

  else if IsEqualGuid(GUID,FORMAT_AnalogVideo) then Result := 'FORMAT_AnalogVideo'
  else if IsEqualGuid(GUID,FORMAT_DVD_LPCMAudio) then Result := 'FORMAT_DVD_LPCMAudio'
  else if IsEqualGuid(GUID,FORMAT_DolbyAC3) then Result := 'FORMAT_DolbyAC3'
  else if IsEqualGuid(GUID,FORMAT_DvInfo) then Result := 'FORMAT_DvInfo'
  else if IsEqualGuid(GUID,FORMAT_MPEG2Audio) then Result := 'FORMAT_MPEG2Audio'
  else if IsEqualGuid(GUID,FORMAT_MPEG2Video) then Result := 'FORMAT_MPEG2Video'
  else if IsEqualGuid(GUID,FORMAT_MPEG2_VIDEO) then Result := 'FORMAT_MPEG2_VIDEO'
  else if IsEqualGuid(GUID,FORMAT_MPEGStreams) then Result := 'FORMAT_MPEGStreams'
  else if IsEqualGuid(GUID,FORMAT_MPEGVideo) then Result := 'FORMAT_MPEGVideo'
  else if IsEqualGuid(GUID,FORMAT_None) then Result := 'FORMAT_None'
  else if IsEqualGuid(GUID,FORMAT_VIDEOINFO2) then Result := 'FORMAT_VIDEOINFO2'
  else if IsEqualGuid(GUID,FORMAT_VideoInfo) then Result := 'FORMAT_VideoInfo'
  else if IsEqualGuid(GUID,FORMAT_VideoInfo2) then Result := 'FORMAT_VideoInfo2'
  else if IsEqualGuid(GUID,FORMAT_WaveFormatEx) then Result := 'FORMAT_WaveFormatEx'

  else if IsEqualGuid(GUID,TIME_FORMAT_BYTE) then Result := 'TIME_FORMAT_BYTE'
  else if IsEqualGuid(GUID,TIME_FORMAT_FIELD) then Result := 'TIME_FORMAT_FIELD'
  else if IsEqualGuid(GUID,TIME_FORMAT_FRAME) then Result := 'TIME_FORMAT_FRAME'
  else if IsEqualGuid(GUID,TIME_FORMAT_MEDIA_TIME) then Result := 'TIME_FORMAT_MEDIA_TIME'
  else if IsEqualGuid(GUID,TIME_FORMAT_SAMPLE) then Result := 'TIME_FORMAT_SAMPLE'

  else if IsEqualGuid(GUID,AMPROPSETID_Pin) then Result := 'AMPROPSETID_Pin'
  else if IsEqualGuid(GUID,AM_INTERFACESETID_Standard) then Result := 'AM_INTERFACESETID_Standard'
  else if IsEqualGuid(GUID,AM_KSCATEGORY_AUDIO) then Result := 'AM_KSCATEGORY_AUDIO'
  else if IsEqualGuid(GUID,AM_KSCATEGORY_CAPTURE) then Result := 'AM_KSCATEGORY_CAPTURE'
  else if IsEqualGuid(GUID,AM_KSCATEGORY_CROSSBAR) then Result := 'AM_KSCATEGORY_CROSSBAR'
  else if IsEqualGuid(GUID,AM_KSCATEGORY_DATACOMPRESSOR) then Result := 'AM_KSCATEGORY_DATACOMPRESSOR'
  else if IsEqualGuid(GUID,AM_KSCATEGORY_RENDER) then Result := 'AM_KSCATEGORY_RENDER'
  else if IsEqualGuid(GUID,AM_KSCATEGORY_TVAUDIO) then Result := 'AM_KSCATEGORY_TVAUDIO'
  else if IsEqualGuid(GUID,AM_KSCATEGORY_TVTUNER) then Result := 'AM_KSCATEGORY_TVTUNER'
  else if IsEqualGuid(GUID,AM_KSCATEGORY_VIDEO) then Result := 'AM_KSCATEGORY_VIDEO'
  else if IsEqualGuid(GUID,AM_KSPROPSETID_AC3) then Result := 'AM_KSPROPSETID_AC3'
  else if IsEqualGuid(GUID,AM_KSPROPSETID_CopyProt) then Result := 'AM_KSPROPSETID_CopyProt'
  else if IsEqualGuid(GUID,AM_KSPROPSETID_DvdSubPic) then Result := 'AM_KSPROPSETID_DvdSubPic'
  else if IsEqualGuid(GUID,AM_KSPROPSETID_TSRateChange) then Result := 'AM_KSPROPSETID_TSRateChange'

  else if IsEqualGuid(GUID,IID_IAMDirectSound) then Result := 'IID_IAMDirectSound'
  else if IsEqualGuid(GUID,IID_IAMLine21Decoder) then Result := 'IID_IAMLine21Decoder'
  else if IsEqualGuid(GUID,IID_IBaseVideoMixer) then Result := 'IID_IBaseVideoMixer'
  else if IsEqualGuid(GUID,IID_IDDVideoPortContainer) then Result := 'IID_IDDVideoPortContainer'
  else if IsEqualGuid(GUID,IID_IDirectDraw) then Result := 'IID_IDirectDraw'
  else if IsEqualGuid(GUID,IID_IDirectDraw2) then Result := 'IID_IDirectDraw2'
  else if IsEqualGuid(GUID,IID_IDirectDrawClipper) then Result := 'IID_IDirectDrawClipper'
  else if IsEqualGuid(GUID,IID_IDirectDrawColorControl) then Result := 'IID_IDirectDrawColorControl'
  else if IsEqualGuid(GUID,IID_IDirectDrawKernel) then Result := 'IID_IDirectDrawKernel'
  else if IsEqualGuid(GUID,IID_IDirectDrawPalette) then Result := 'IID_IDirectDrawPalette'
  else if IsEqualGuid(GUID,IID_IDirectDrawSurface) then Result := 'IID_IDirectDrawSurface'
  else if IsEqualGuid(GUID,IID_IDirectDrawSurface2) then Result := 'IID_IDirectDrawSurface2'
  else if IsEqualGuid(GUID,IID_IDirectDrawSurface3) then Result := 'IID_IDirectDrawSurface3'
  else if IsEqualGuid(GUID,IID_IDirectDrawSurfaceKernel) then Result := 'IID_IDirectDrawSurfaceKernel'
  else if IsEqualGuid(GUID,IID_IDirectDrawVideo) then Result := 'IID_IDirectDrawVideo'
  else if IsEqualGuid(GUID,IID_IFullScreenVideo) then Result := 'IID_IFullScreenVideo'
  else if IsEqualGuid(GUID,IID_IFullScreenVideoEx) then Result := 'IID_IFullScreenVideoEx'
  else if IsEqualGuid(GUID,IID_IKsDataTypeHandler) then Result := 'IID_IKsDataTypeHandler'
  else if IsEqualGuid(GUID,IID_IKsInterfaceHandler) then Result := 'IID_IKsInterfaceHandler'
  else if IsEqualGuid(GUID,IID_IKsPin) then Result := 'IID_IKsPin'
  else if IsEqualGuid(GUID,IID_IMixerPinConfig) then Result := 'IID_IMixerPinConfig'
  else if IsEqualGuid(GUID,IID_IMixerPinConfig2) then Result := 'IID_IMixerPinConfig2'
  else if IsEqualGuid(GUID,IID_IMpegAudioDecoder) then Result := 'IID_IMpegAudioDecoder'
  else if IsEqualGuid(GUID,IID_IQualProp) then Result := 'IID_IQualProp'
  else if IsEqualGuid(GUID,IID_IVPConfig) then Result := 'IID_IVPConfig'
  else if IsEqualGuid(GUID,IID_IVPControl) then Result := 'IID_IVPControl'
  else if IsEqualGuid(GUID,IID_IVPNotify) then Result := 'IID_IVPNotify'
  else if IsEqualGuid(GUID,IID_IVPNotify2) then Result := 'IID_IVPNotify2'
  else if IsEqualGuid(GUID,IID_IVPObject) then Result := 'IID_IVPObject'
  else if IsEqualGuid(GUID,IID_IVPVBIConfig) then Result := 'IID_IVPVBIConfig'
  else if IsEqualGuid(GUID,IID_IVPVBINotify) then Result := 'IID_IVPVBINotify'
  else if IsEqualGuid(GUID,IID_IVPVBIObject) then Result := 'IID_IVPVBIObject'

  else if IsEqualGuid(GUID,LOOK_DOWNSTREAM_ONLY) then Result := 'LOOK_DOWNSTREAM_ONLY'
  else if IsEqualGuid(GUID,LOOK_UPSTREAM_ONLY) then Result := 'LOOK_UPSTREAM_ONLY'
  else Result := '';
end;
// milenko end

// sb, lee start 2016-08-10
function GetMediaSubTypeName(SubType: TGUID): String;
begin
	// Uncompressed RGB video subtypes
  if IsEqualGuid(SubType, MEDIASUBTYPE_ARGB1555) then Result := 'RGB 555 with alpha channel'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_ARGB4444) then Result := '16-bit RGB with alpha channel; 4 bits per channel'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_ARGB32) then Result := 'RGB 32 with alpha channel'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_A2R10G10B10) then Result := '32-bit RGB with alpha channel; 10 bits per RGB channel plus 2 bits for alpha'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_A2B10G10R10) then Result := '32-bit RGB with alpha channel; 10 bits per RGB channel plus 2 bits for alpha'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_RGB1) then Result := 'RGB, 1 bit per pixel (bpp), palettized'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_RGB4) then Result := 'RGB, 4 bpp, palettized'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_RGB8) then Result := 'RGB, 8 bpp'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_RGB555) then Result := 'RGB 555, 16 bp'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_RGB565) then Result := 'RGB 565, 16 bpp'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_RGB24) then Result := 'RGB, 24 bpp'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_RGB32) then Result := 'RGB, 32 bpp'

	// YUV video subtypes
  else if IsEqualGuid(SubType, MEDIASUBTYPE_AYUV) then Result := '4:4:4 YUV formats'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_UYVY) then Result := 'UYVY (packed 4:2:2)'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_Y411) then Result := 'Y411 (packed 4:1:1)'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_Y41P) then Result := 'Y41P (packed 4:1:1)'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_Y211) then Result := 'Y211'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_YUY2) then Result := 'YUYV (packed 4:2:2)'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_YVYU) then Result := 'YVYU (packed 4:2:2)'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_YUYV) then Result := 'YUYV (packed 4:2:2)(Used by Canopus; FOURCC ''YUYV'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_IF09) then Result := 'Indeo YVU9'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_IYUV) then Result := 'IYUV'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_I420) then Result := 'I420'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_YV12) then Result := 'YV12'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_YVU9) then Result := 'YVU9'

	// Miscellaneous video subtypes
  else if IsEqualGuid(SubType, MEDIASUBTYPE_CFCC) then Result := 'MJPG format produced by some cards. (FOURCC ''CFCC'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_CLJR) then Result := 'Cirrus Logic CLJR format. (FOURCC ''CLJR'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_CFCC) then Result := 'MJPG format produced by some cards. (FOURCC ''CFCC'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_CPLA) then Result := 'Cinepak UYVY format. (FOURCC ''CPLA'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_CLPL) then Result := 'A YUV format supported by some Cirrus Logic drivers. (FOURCC ''CLPL'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_IJPG) then Result := 'Intergraph JPEG format. (FOURCC ''IJPG'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_MDVF) then Result := 'A DV encoding format. (FOURCC ''MDVF'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_MJPG) then Result := 'Motion JPEG (MJPG) compressed video. (FOURCC ''MJPG'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_MPEG1Packet) then Result := 'MPEG1 Video Packet'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_MPEG1Payload) then Result := 'MPEG1 Video Payload'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_Overlay) then Result := 'Video delivered using hardware overlay'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_Plum) then Result := 'Plum MJPG format. (FOURCC ''Plum'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_QTJpeg) then Result := 'QuickTime JPEG compressed data'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_QTMovie) then Result := 'Apple QuickTime compression"'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_QTRle) then Result := 'QuickTime RLE compressed data'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_QTRpza) then Result := 'QuickTime RPZA compressed data'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_QTSmc) then Result := 'QuickTime SMC compressed data'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_TVMJ) then Result := 'TrueVision MJPG format. (FOURCC ''TVMJ'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_VPVBI) then Result := 'Video port vertical blanking interval (VBI) data'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_VPVideo) then Result := 'Video port video data'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_WAKE) then Result := 'MJPG format produced by some cards. (FOURCC ''WAKE'')'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_MPEG1Video) then Result := 'MPEG1 Video"'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_MPEG2_VIDEO) then Result := 'MPEG2 Video'

	// Encoded Video Types
  else if IsEqualGuid(SubType, MEDIASUBTYPE_dv25) then Result := 'DV, 25 Mbps DVCPRO 25 (525-60 or 625-50)'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_dv50) then Result := 'DV, 25 Mbps DVCPRO 50 (525-60 or 625-50)'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_dvc) then Result := 'DVC/DV Video'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_dvh1) then Result := 'DV, 100 Mbps DVCPRO 100 (1080/60i, 1080/50i, or 720/60P)'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_dvhd) then Result := 'DV, 50 Mbps HD-DVCR 1125-60 or HD-DVCR 1250-50'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_dvsd) then Result := 'DV, 25 Mbps SDL-DVCR 525-60 or SDL-DVCR 625-50'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_dvsl) then Result := 'DV, 12.5 Mbps SD-DVCR 525-60 or SD-DVCR 625-50'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_H263) then Result := 'H.263 Video'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_H264) then Result := 'H.264 bitstream with start codes'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_H265) then Result := 'H.265 video'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_HEVC) then Result := 'HEVC, H.265, Main/Main Still Picture profile'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_HVC1) then Result := 'HVC1, H.265'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_AVC1) then Result := 'Advanced Video Coding (AVC)'//'AVC1, H.264 bitstream without start codes'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_FLV1) then Result := 'FLV1, Sorenson Spark'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_FMP4) then Result := 'MPEG-4 Visual'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_MP42) then Result := 'MS Mepg4 DMO'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_XVID) then Result := 'XVID MPEG-4'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_WVC1) then Result := 'Windows Media Advanced VC-1'

  // Encoded Audio Types
  else if IsEqualGuid(SubType, MEDIASUBTYPE_PCM) then Result := 'PCM'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_WMAUDIO2) then Result := 'Windows Media Audio 2'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_ADTS) then Result := 'Advanced Audio Coding (AAC)'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_AMR) then Result := 'MONOGRAM AMR'
  else if IsEqualGuid(SubType, MEDIASUBTYPE_MP2) then Result := 'MPEG2 Audio'

  else Result := '';
end;
// sb, lee end

// milenko start (usefull functions to get linear amplification)
// improved by XXX
function GetBasicAudioVolume(Value : integer) : integer;
begin
 Inc(Value, 10000);
 Result := Round(Exp(Value / 1085.73) - 1);
end;

function SetBasicAudioVolume(Value : integer) : integer;
begin
 Inc(Value);
 Result := Round(1085.73*ln(Value)) - 10000;
end;

function GetBasicAudioPan(Value : integer) : integer;
begin
 Result := Round(Exp(abs(Value) / 1085.73) - 1);
 if Value <= 0 then Result := -Result;
end;

function SetBasicAudioPan(Value : integer) : integer;
begin
 Result := Round(1085.73*ln(abs(Value)+1));
 if Value >= 0 then Result := -Result;
end;
// milenko end

// milenok start (yet another delphi5 compatibility ...)
{$IFDEF VER130}
function StringToGUID(const S: string): TGUID;
begin
  if not Succeeded(CLSIDFromString(PWideChar(UnicodeString(S)), Result))
    then raise Exception.Create('StringToGUID: Error converting String');
end;

function GUIDToString(const GUID: TGUID): string;
var
  P: PWideChar;
begin
  if not Succeeded(StringFromCLSID(GUID, P))
    then raise Exception.Create('GUIDToString: Error converting GUID');
  Result := P;
  CoTaskMemFree(P);
end;

function EnsureRange(const AValue, AMin, AMax: Integer): Integer;
begin
  Result := AValue;
  assert(AMin <= AMax);
  if Result < AMin then
    Result := AMin;
  if Result > AMax then
    Result := AMax;
end;
{$ENDIF}
// milenko end

const
  SectionLengthMask           = $FFF;   // 0000111111111111
  ReservedMask                = $3000;  // 0011000000000000
  PrivateIndicatorMask        = $4000;  // 0100000000000000
  SectionSyntaxIndicatorMask  = $8000;  // 1000000000000000

function MPEGHeaderBitsGetSectionLength(Header: PMPEGHeaderBits): WORD;
begin
  Result := Header.Bits and SectionLengthMask;
end;

function MPEGHeaderBitsGetReserved(Header: PMPEGHeaderBits): WORD;
begin
  Result := (Header.Bits and ReservedMask) shr 12;
end;

function MPEGHeaderBitsGetPrivateIndicator(Header: PMPEGHeaderBits): WORD;
begin
  Result := (Header.Bits and PrivateIndicatorMask) shr 14;
end;

function MPEGHeaderBitsGetSectionSyntaxIndicator(Header: PMPEGHeaderBits): WORD;
begin
  Result := (Header.Bits and SectionSyntaxIndicatorMask) shr 15;
end;

procedure MPEGHeaderBitsSetSectionLength(Header: PMPEGHeaderBits; AValue: WORD);
begin
  Header.Bits := Header.Bits or (AValue and SectionLengthMask);
end;

procedure MPEGHeaderBitsSetReserved(Header: PMPEGHeaderBits; AValue: WORD);
begin
  Header.Bits := Header.Bits or ((AValue shl 12) and ReservedMask);
end;

procedure MPEGHeaderBitsSetPrivateIndicator(Header: PMPEGHeaderBits; AValue: WORD);
begin
  Header.Bits := Header.Bits or ((AValue shl 14) and PrivateIndicatorMask);
end;

procedure MPEGHeaderBitsSetSectionSyntaxIndicator(Header: PMPEGHeaderBits; AValue: WORD);
begin
  Header.Bits := Header.Bits or ((AValue shl 15) and SectionSyntaxIndicatorMask);
end;

const
  PIDBitsReservedMask         = $7;     // 0000000000000111
  PIDBitsProgramId            = $FFF8;  // 1111111111111000

function PIDBitsGetReserved(PIDBits: PPIDBits): WORD;
begin
  Result := PIDBits.Bits and PIDBitsReservedMask;
end;

function PIDBitsGetProgramId(PIDBits: PPIDBits): WORD;
begin
  Result := (PIDBits.Bits and PIDBitsProgramId) shr 3;
end;

procedure PIDBitsSetReserved(PIDBits: PPIDBits; AValue: WORD);
begin
  PIDBits.Bits := PIDBits.Bits or (AValue and PIDBitsReservedMask);
end;

procedure PIDBitsSetProgramId(PIDBits: PPIDBits; AValue: WORD);
begin
  PIDBits.Bits := PIDBits.Bits or ((AValue shl 3) and PIDBitsProgramId);
end;

const
  MHBCurrentNextIndicator     = $1;     // 00000001
  MHBVersionNumber            = $3E;    // 00111110
  MHBReserved                 = $C0;    // 11000000

function MPEGHeaderVersionBitsGetCurrentNextIndicator(MPEGHeaderVersionBits: PMPEGHeaderVersionBits): Byte;
begin
  Result := MPEGHeaderVersionBits.Bits and MHBCurrentNextIndicator;
end;

function MPEGHeaderVersionBitsGetVersionNumber(MPEGHeaderVersionBits: PMPEGHeaderVersionBits): Byte;
begin
  Result := (MPEGHeaderVersionBits.Bits and MHBVersionNumber) shr 1;
end;

function MPEGHeaderVersionBitsGetReserved(MPEGHeaderVersionBits: PMPEGHeaderVersionBits): Byte;
begin
  Result := (MPEGHeaderVersionBits.Bits and MHBReserved) shr 6;
end;

procedure MPEGHeaderVersionBitsSetCurrentNextIndicator(MPEGHeaderVersionBits: PMPEGHeaderVersionBits; AValue: Byte);
begin
  MPEGHeaderVersionBits.Bits := MPEGHeaderVersionBits.Bits or (AValue and MHBCurrentNextIndicator);
end;

procedure MPEGHeaderVersionBitsSetVersionNumber(MPEGHeaderVersionBits: PMPEGHeaderVersionBits; AValue: Byte);
begin
  MPEGHeaderVersionBits.Bits := MPEGHeaderVersionBits.Bits or ((AValue shl 1) and MHBVersionNumber);
end;

procedure MPEGHeaderVersionBitsSetReserved(MPEGHeaderVersionBits: PMPEGHeaderVersionBits; AValue: Byte);
begin
  MPEGHeaderVersionBits.Bits := MPEGHeaderVersionBits.Bits or ((AValue shl 6) and MHBReserved);
end;

function GetSonyXDCAMStartMediaTime(AFileName: WideString; var AStartPos, ADuration: TReferenceTime; var AFrameRate: Double): HResult;
var
  HR: HResult;
  Found: Boolean;
  FilterGraph: TWMFilterGraph;
  MediaSeeking: IMediaSeeking;
  SourceFilter: IBaseFilter;
  Splitter: IBaseFilter;
  VideoNullRenderer: IBaseFilter;
  AudioNullRenderer: IBaseFilter;

  BasicTimecode: ISonyBasicTimecode;

  SourceOutPin: IPin;
  SplitterInPin, SplitterOutPin: IPin;

  FilterGraph2: IFilterGraph2;
  EnumPins: IEnumPins;
  EnumMT: IEnumMediaTypes;
  pmt: PAMMediaType;
  TimecodeRenderer: IBaseFilter;
  TimecodeInPin, TimecodeOutPin: IPin;

  TCS: TTimeCodeSample;
  Timecode: String;
  FrameRate: Double;
  Frames: Cardinal;
  H, M, S, F: Integer;

  StopPos, CurrentPos: Int64;
begin
  Result := E_FAIL;

  AStartPos := 0;
  ADuration := 0;
  AFrameRate := 0;
  try
    Found := False;
    CurrentPos := 0;

    FilterGraph := TWMFilterGraph.Create(nil);
    FilterGraph.Mode := fgmCapture;
    FilterGraph.Active := True;
    FilterGraph.GraphEdit := True;

{    HR := FilterGraph.FilterGraph.AddSourceFilter(StringToOleStr(AFileName), nil, SourceFilter);
    if Failed(HR) then exit;

    // Video NullRenderer
    HR := CoCreateInstance(CLSID_NullRenderer, nil, CLSCTX_INPROC, IID_IBaseFilter, VideoNullRenderer);
    if Failed(HR) then exit;

    HR := FilterGraph.FilterGraph.AddFilter(VideoNullRenderer, 'VideoNullRenderer');
    if Failed(HR) then exit;

    // Audio NullRenderer
    HR := CoCreateInstance(CLSID_NullRenderer, nil, CLSCTX_INPROC, IID_IBaseFilter, AudioNullRenderer);
    if Failed(HR) then exit;

    HR := FilterGraph.FilterGraph.AddFilter(AudioNullRenderer, 'AudioNullRenderer');
    if Failed(HR) then exit;

    // Timecode Renderer
    HR := CoCreateInstance(CLSID_SonyTimecodeRenderer, nil, CLSCTX_INPROC, IID_IBaseFilter, TimecodeRenderer);
    if Failed(HR) then exit;

    HR := FilterGraph.FilterGraph.AddFilter(TimecodeRenderer, 'TimecodeRenderer');
    if Failed(HR) then exit;

    // Get FilterGraph2 interface.
    HR := FilterGraph.QueryInterface(IID_IFilterGraph2, FilterGraph2);
    if Failed(HR) then exit;

    // Enumerate the pins on the source filter.
    HR := SourceFilter.EnumPins(EnumPins);
    if Failed(HR) then exit;

    // Loop through all the pins
    while (EnumPins.Next(1, SourceOutPin, nil) = S_OK) do
    begin
      // Try to render this pin.
      // It's OK if we fail some pins, if at least one pin renders.
//      HR := FilterGraph2.RenderEx(SourceOutPin, AM_RENDEREX_RENDERTOEXISTINGRENDERERS, nil);
//      HR := FilterGraph2.RenderEx(SourceOutPin, 0, nil);
      FilterGraph.FilterGraph.Render(SourceOutPin);
      SourceOutPin := nil;
    end;  }

    HR := FilterGraph.FilterGraph.AddSourceFilter(StringToOleStr(AFileName), nil, SourceFilter);
    if Failed(HR) then exit;

    HR := FindPinOnFilter(SourceFilter, PINDIR_OUTPUT, MEDIATYPE_Timecode, TimecodeOutPin);
    if Failed(HR) then
    begin
      HR := FindPinOnFilter(SourceFilter, PINDIR_OUTPUT, SourceOutPin);
      if Failed(HR) then exit;

      SourceOutPin.EnumMediaTypes(EnumMT);
      while (S_OK = EnumMT.Next(1, pmt, nil)) do
      begin
        // Sony XDCAM MXF
        if IsEqualGUID(pmt^.subtype, MEDIASUBTYPE_SonyMXF) then
        begin
          HR := CoCreateInstance(CLSID_SonyMXFSplitter, nil, CLSCTX_INPROC, IID_IBaseFilter, Splitter);
          if Failed(HR) then exit;

          Found := True;

          break;
        end;
      end;
    end;

    if (not Found) then
    begin
      HR := E_FAIL;
      exit;
    end;

    if Assigned(Splitter) then
    begin
      HR := FilterGraph.FilterGraph.AddFilter(Splitter, 'Splitter');
      if Failed(HR) then exit;

      HR := FindPinOnFilter(Splitter, PINDIR_INPUT, SplitterInPin);
      if Failed(HR) then exit;

      HR := FilterGraph.FilterGraph.Connect(SourceOutPin, SplitterInPin);
      if Failed(HR) then exit;

      HR := FindPinOnFilter(Splitter, PINDIR_OUTPUT, MEDIATYPE_Timecode, TimecodeOutPin);
      if Failed(HR) then exit;
    end;

    if Assigned(TimecodeOutPin) then
    begin
      // Timecode Renderer
      HR := CoCreateInstance(CLSID_SonyTimecodeRenderer, nil, CLSCTX_INPROC, IID_IBaseFilter, TimecodeRenderer);
      if Failed(HR) then exit;

      HR := FilterGraph.FilterGraph.AddFilter(TimecodeRenderer, 'TimecodeRenderer');
      if Failed(HR) then exit;

      HR := FindPinOnFilter(TimecodeRenderer, PINDIR_INPUT, TimecodeInPin);
      if Failed(HR) then exit;

      HR := FilterGraph.FilterGraph.Connect(TimecodeOutPin, TimecodeInPin);
      if Failed(HR) then exit;

//      SaveGraphFile(FilterGraph.FilterGraph, 'C:\A5.grf');
    end
    else exit;

    FilterGraph.Pause;
    while FilterGraph.State <> gsPaused do ;

    HR := FilterGraph.QueryInterface(IMediaSeeking, MediaSeeking);
    if Failed(HR) then exit;

    HR := TimecodeRenderer.QueryInterface(IID_ISonyBasicTimecode, BasicTimecode);
    if Failed(HR) then exit;

    Timecode := '00:00:00:00';
    while True do
    begin
      HR := BasicTimecode.GetCurrentTimecode(TCS);
      if Failed(HR) then
        if (HR <> VFW_E_WRONG_STATE) then break;

      if Succeeded(HR) then
      begin

      case TCS.timecode.wFrameRate of
        ED_FORMAT_SMPTE_30: FrameRate := 30;
        ED_FORMAT_SMPTE_30DROP: FrameRate := 29.97;
        ED_FORMAT_SMPTE_25: FrameRate := 25;
        ED_FORMAT_SMPTE_24: FrameRate := 24;
        else FrameRate := 1;
      end;

      Frames := TCS.timecode.dwFrames;

      H  := ((Frames and $0F000000) shr 24) +
             (10 * ((Frames and $F0000000) shr 28));
      M  := ((Frames and $0F0000) shr 16) +
             (10 * ((Frames and $F00000) shr 20));
      S  := ((Frames and $0F00) shr 8) +
             (10 * ((Frames and $F000) shr 12));
      F  := (Frames and $0F) +
            (10 * ((Frames and $F0) shr 4));

      Timecode := Format('%.2d:%.2d:%.2d:%.2d', [H, M, S, F]);

      HR := MediaSeeking.GetDuration(StopPos);
      if Failed(HR) then break;

      HR := MediaSeeking.GetCurrentPosition(CurrentPos);
      if Failed(HR) then break;

      if CurrentPos >= StopPos then break;

      if (Timecode < '23:59:59:00') then break;

      CurrentPos := CurrentPos + Trunc(1 / FrameRate * 10000000);

      HR := MediaSeeking.SetPositions(CurrentPos, AM_SEEKING_AbsolutePositioning, StopPos, AM_SEEKING_AbsolutePositioning);
      if Failed(HR) then break;
      end;
//        Sleep(30); // 최소한의 sleep이 없으면 BasicTimecode.GetCurrentTimecode(TCS) 에러가 발생함
    end;
  finally
    FilterGraph.Stop;
    FilterGraph.ClearGraph;
    FilterGraph.Active := False;

    MediaSeeking := nil;
    SourceFilter := nil;
    TimecodeRenderer := nil;
    FilterGraph2 := nil;

    BasicTimecode := nil;

    SourceOutPin := nil;

    AStartPos := CurrentPos;
    ADuration := StopPos;
    AFrameRate := FrameRate;

    Result := HR;
  end;
end;

procedure YUY2ToRGB24(const AWidth, AHeight: Integer; AYUY2Buf, ARGB24Buf: Pointer);
var
  YUY2Size: Cardinal;
  I, Line, Stride: Integer;
  YUY2Pos, RGB24Pos: Cardinal;
  Y1, U, Y2, V: Byte;
  R, G, B: Integer;

  function Clip(AValue: Integer): Byte;
  begin
    if AValue > 255 then Result := 255
    else if AValue < 0 then Result := 0
    else Result := AValue;
  end;
begin
  if (AYUY2Buf = nil) or (ARGB24Buf = nil) or (AWidth <= 0) or (AHeight <= 0) then exit;


    YUY2Size := (AHeight * AWidth) div 2; //yuy2 크기
    Line := 1;
    YUY2Pos  := 0;
    RGB24Pos := 0;

    //이미지의 한 행(row)의 길이가 nWidth*3이 아닌 경우 이 소스는 정상동작 하지 않을 수 있다
    Stride := ((((AWidth * 24) + 31) and (not 31)) shr 3);

    for I := 0 to YUY2Size - 1 do
    begin
        /////////////////////////////////////////////////////////////////////////////////////
        //Bottom-Up(상하반전을 위하여...) 이 연산때문에 이미지의 상하가 바뀐다면 if블록 제거
        // yuv는 bottom-up, top-down 구분이 없기 때문에 이 구문은 필요할 수도 필요없을 수도 있다
        if ((RGB24Pos mod Stride) = 0) then
        begin
            RGB24Pos := Stride * (AHeight - Line);
            Inc(Line);
        end;
        /////////////////////////////////////////////////////////////////////////////////////

        Y1 := PByteArray(AYUY2Buf)[YUY2Pos];
        U  := PByteArray(AYUY2Buf)[YUY2Pos + 1];
        Y2 := PByteArray(AYUY2Buf)[YUY2Pos + 2];
        V  := PByteArray(AYUY2Buf)[YUY2Pos + 3];

        //floating 연산이 제거된 공식
        //참고 : http://minnimok.egloos.com/5161623

{R := Trunc(1.164 * (Y1-16) + 1.596 * (V-128));
G := Trunc(1.164 * (Y1-16) - 0.813 * (V-128) - 0.392 * (U-128));
B := Trunc(1.164 * (Y1-16) + 2.017 * (U-128)); }


R := clip(( 298 * (Y1-16) + 409 * (V-128) + 128) div 256);
G := clip(( 298 * (Y1-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
B := clip(( 298 * (Y1-16) + 516 * (U-128) + 128) div 256);

{        B := Clip(( 76284 * (Y1 - 16) + 132252 * (U - 128) ) div 65536);
        G := Clip(( 76284 * (Y1 - 16) -  53281 * (V - 128) -  25625 * (U - 128) ) div 65536);
        R := Clip(( 76284 * (Y1 - 16) + 104595 * (V - 128) ) div 65536); }

{        if(g > 255) then g := 255;
        if(b > 255) then b := 255;
        if(R > 255) then R := 255;
        if(r < 0) then r := 0;
        if(g < 0) then g := 0;
        if(b < 0) then b := 0; }

        PByteArray(ARGB24Buf)[RGB24Pos] := B;
        PByteArray(ARGB24Buf)[RGB24Pos + 1] := G;
        PByteArray(ARGB24Buf)[RGB24Pos + 2] := R;

        Inc(RGB24Pos, 3);

        //floating 연산이 제거된 공식

{R := Trunc(1.164 * (Y2-16) + 1.596 * (V-128));
G := Trunc(1.164 * (Y2-16) - 0.813 * (V-128) - 0.392 * (U-128));
B := Trunc(1.164 * (Y2-16) + 2.017 * (U-128)); }

R := clip(( 298 * (Y2-16) + 409 * (V-128) + 128) div 256);
G := clip(( 298 * (Y2-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
B := clip(( 298 * (Y2-16) + 516 * (U-128) + 128) div 256);

{        B := Clip(( 76284 * (Y2 - 16) + 132252 * (U - 128) ) div 65536);
        G := Clip(( 76284 * (Y2 - 16) -  53281 * (V - 128) -  25625 * (U - 128) ) div 65536);
        R := Clip(( 76284 * (Y2 - 16) + 104595 * (V - 128) ) div 65536); }

{        if(g > 255) then g := 255;
        if(b > 255) then b := 255;
        if(R > 255) then R := 255;
        if(r < 0) then r := 0;
        if(g < 0) then g := 0;
        if(b < 0) then b := 0; }

        PByteArray(ARGB24Buf)[RGB24Pos] := B;
        PByteArray(ARGB24Buf)[RGB24Pos + 1] := G;
        PByteArray(ARGB24Buf)[RGB24Pos + 2] := R;

        Inc(RGB24Pos, 3);
        Inc(YUY2Pos, 4);
    end;
end;

procedure NV12ToRGB24(const AWidth, AHeight: Integer; ANV12Buf, ARGB24Buf: Pointer);
var
  UVSize: Cardinal;
  I, J, K, Line, Stride: Integer;
  YPos, VPos, UPos, SVPos, SUPos, UVPos, UVStart, SUVPos, RGB24Pos: Cardinal;
  Y, Y1, Y2, Y3, Y4, U, V: Byte;
  R, G, B: Integer;

  function Clip(AValue: Integer): Byte;
  begin
    if AValue > 255 then Result := 255
    else if AValue < 0 then Result := 0
    else Result := AValue;
  end;
begin
  if (ANV12Buf = nil) or (ARGB24Buf = nil) or (AWidth <= 0) or (AHeight <= 0) then exit;

  Line := 1;

  YPos     := 0;
  RGB24Pos := 0;//AWidth * AHeight * 3;

  Stride := ((AWidth + 31) and (not 31));
  UVSize := ((AWidth * AHeight) div 2) div 2; // NV12 크기
  UVPos  := Stride * AHeight;
  SUVPos := 0;

  VPos   := Stride * AHeight;
  UPos   := VPos + (Stride * AHeight) div 4;

  UVStart := Stride * AHeight;

  for I := 0 to AHeight - 1 do
  begin
    /////////////////////////////////////////////////////////////////////////////////////
    //Bottom-Up(상하반전을 위하여...) 이 연산때문에 이미지의 상하가 바뀐다면 if블록 제거
    // yuv는 bottom-up, top-down 구분이 없기 때문에 이 구문은 필요할 수도 필요없을 수도 있다
    RGB24Pos := AWidth * (AHeight - Line) * 3;
    Inc(Line);

    for J := 0 to AWidth - 1 do
    begin
      Y := PByteArray(ANV12Buf)[YPos];

      UVPos := UVStart + (AWidth * (I div 2)) + (J div 2) * 2 + ((Stride - AWidth) * (I div 2));
//      UVPos := UVStart + (AWidth * (I div 2)) + (J div 2) * 2 + ((Stride - AWidth) * (I div 2));
//      UVPos := UVStart + (AWidth * (I div 2)) + (J div 2) * 2;
      U := PByteArray(ANV12Buf)[UVPos];
      V := PByteArray(ANV12Buf)[UVPos + 1];


//R := Trunc(1.164 * (Y-16) + 1.596 * (V-128));
//G := Trunc(1.164 * (Y-16) - 0.813 * (V-128) - 0.392 * (U-128));
//B := Trunc(1.164 * (Y-16) + 2.017 * (U-128));
      R := Clip((298 * (Y-16) + 409 * (V-128) + 128) div 256);
      G := Clip((298 * (Y-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
      B := Clip((298 * (Y-16) + 516 * (U-128) + 128) div 256);

      PByteArray(ARGB24Buf)[RGB24Pos]     := B;
      PByteArray(ARGB24Buf)[RGB24Pos + 1] := G;
      PByteArray(ARGB24Buf)[RGB24Pos + 2] := R;

      Inc(YPos, 1);
      Inc(RGB24Pos, 3);
    end;
    Inc(YPos, Stride - AWidth);
  end;

  exit;

  // YV12
  for I := 0 to AHeight - 1 do
  begin
    for J := 0 to (AWidth div 4)  - 1 do
    begin
      V := PByteArray(ANV12Buf)[VPos];
      U := PByteArray(ANV12Buf)[UPos];
      Inc(VPos, 1);
      Inc(UPos, 1);

      Inc(SVPos, 1);
      Inc(SUPos, 1);

      if (SVPos mod AWidth) = 0 then
      begin
        Inc(VPos, Stride - AWidth);
      end;

      if (SUPos mod AWidth) = 0 then
      begin
        Inc(UPos, Stride - AWidth);
      end;

      for K := 0 to 3 do
      begin
        Y := PByteArray(ANV12Buf)[YPos];

        R := Clip((298 * (Y-16) + 409 * (V-128) + 128) div 256);
        G := Clip((298 * (Y-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
        B := Clip((298 * (Y-16) + 516 * (U-128) + 128) div 256);

        PByteArray(ARGB24Buf)[RGB24Pos - 2]     := B;
        PByteArray(ARGB24Buf)[RGB24Pos - 1] := G;
        PByteArray(ARGB24Buf)[RGB24Pos] := R;

        Inc(YPos, 1);
        Dec(RGB24Pos, 3);
      end;

    end;
    Inc(YPos, Stride - AWidth);
  end;

  exit;

  for I := 0 to AHeight - 1 do
  begin
    for J := 0 to (AWidth div 4)  - 1 do
    begin
      U := PByteArray(ANV12Buf)[UVPos];
      V := PByteArray(ANV12Buf)[UVPos + 1];
      Inc(UVPos, 2);
      Inc(SUVPos, 2);

      if (SUVPos mod AWidth) = 0 then
      begin
        Inc(UVPos, Stride - AWidth);
      end;

      for K := 0 to 3 do
      begin
        Y := PByteArray(ANV12Buf)[YPos];

        R := Clip((298 * (Y-16) + 409 * (V-128) + 128) div 256);
        G := Clip((298 * (Y-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
        B := Clip((298 * (Y-16) + 516 * (U-128) + 128) div 256);

        PByteArray(ARGB24Buf)[RGB24Pos - 2]     := B;
        PByteArray(ARGB24Buf)[RGB24Pos - 1] := G;
        PByteArray(ARGB24Buf)[RGB24Pos] := R;

        Inc(YPos, 1);
        Dec(RGB24Pos, 3);
      end;

    end;
    Inc(YPos, Stride - AWidth);
  end;

  exit;


  for I := 0 to UVSize - 1 do
  begin

    for J := 0 to 3 do
    begin
      Y := PByteArray(ANV12Buf)[YPos];

{R := Trunc(1.164 * (Y-16) + 1.596 * (V-128));
G := Trunc(1.164 * (Y-16) - 0.813 * (V-128) - 0.392 * (U-128));
B := Trunc(1.164 * (Y1-16) + 2.017 * (U-128)); }
      R := Clip((298 * (Y-16) + 409 * (V-128) + 128) div 256);
      G := Clip((298 * (Y-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
      B := Clip((298 * (Y-16) + 516 * (U-128) + 128) div 256);

      PByteArray(ARGB24Buf)[RGB24Pos - 2]     := B;
      PByteArray(ARGB24Buf)[RGB24Pos - 1] := G;
      PByteArray(ARGB24Buf)[RGB24Pos] := R;

      Inc(YPos, 1);
      Dec(RGB24Pos, 3);
    end;

    Inc(UVPos, 2);

    if ((YPos mod Stride) < AWidth) then
      Inc(YPos, Stride - AWidth);

//    if ((UVPos mod Stride) < AWidth) then
//      Inc(UVPos, Stride - AWidth);
  end;

  exit;


{  for I := 0 to AHeight - 1 do
  begin
    YPos := I * Stride;

    for J := 0 to AWidth - 1 do
    begin
      Y := PByteArray(ANV12Buf)[YPos];

      PByteArray(ARGB24Buf)[RGB24Pos - 2]     := Y;
      PByteArray(ARGB24Buf)[RGB24Pos - 1] := Y;
      PByteArray(ARGB24Buf)[RGB24Pos] := Y;

      Dec(RGB24Pos, 3);

      Inc(YPos);
    end;
  end;


  exit; }


  for I := 0 to Stride * AHeight - 1 do
  begin
    Y := PByteArray(ANV12Buf)[YPos];

    if ((I mod 4) = 0) then
    begin
      U := PByteArray(ANV12Buf)[UVPos];
      V := PByteArray(ANV12Buf)[UVPos + 1];
      Inc(UVPos, 2);
      Inc(SUVPos, 2);

    if ((SUVPos mod Stride) = 0) then
    begin
      Inc(UVPos, Stride - AWidth);
      SUVPos := 0;
    end;
    end;

    if ((I mod Stride) < AWidth) then
    begin
      R := Clip((298 * (Y-16) + 409 * (V-128) + 128) div 256);
      G := Clip((298 * (Y-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
      B := Clip((298 * (Y-16) + 516 * (U-128) + 128) div 256);

      PByteArray(ARGB24Buf)[RGB24Pos - 2]     := B;
      PByteArray(ARGB24Buf)[RGB24Pos - 1] := G;
      PByteArray(ARGB24Buf)[RGB24Pos] := R;

      Dec(RGB24Pos, 3);

    end;

    Inc(YPos);

{    if ((I mod 4) = 0) then
    begin
      U := PByteArray(ANV12Buf)[UVPos];
      V := PByteArray(ANV12Buf)[UVPos + 1];
      Inc(UVPos, 2);
      Inc(SUVPos, 2);
    end;

    R := Clip((298 * (Y-16) + 409 * (V-128) + 128) div 256);
    G := Clip((298 * (Y-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
    B := Clip((298 * (Y-16) + 516 * (U-128) + 128) div 256);

    PByteArray(ARGB24Buf)[RGB24Pos - 2]     := B;
    PByteArray(ARGB24Buf)[RGB24Pos - 1] := G;
    PByteArray(ARGB24Buf)[RGB24Pos] := R;

    Dec(RGB24Pos, 3);

    Inc(YPos);

    if ((I mod Stride) = 0) then
      Inc(YPos, Stride - AWidth);

    if ((SUVPos mod Stride) = 0) then
    begin
      Inc(UVPos, Stride - AWidth);
      SUVPos := 0;
    end;  }

  end;


  exit;

  for I := 0 to AWidth * AHeight - 1 do
  begin
{    if ((I mod AWidth) = 0) then
    begin
      RGB24Pos := AWidth * (AHeight - Line);
//      OutputDebugString(PWideChar(Format('RGB24Pos : %d, Line : %d, I : %d', [RGB24Pos, Line, I])));
      Inc(Line);
    end; }

    if (I > 0) and ((I mod AWidth) = 0) then
    begin
      Inc(YPos, Stride - AWidth);
    end;

    Y := PByteArray(ANV12Buf)[YPos];

    if ((YPos mod 4) = 0) then
    begin
      U := PByteArray(ANV12Buf)[UVPos];
      V := PByteArray(ANV12Buf)[UVPos + 1];
      Inc(UVPos, 2);
    end;

    R := Clip((298 * (Y-16) + 409 * (V-128) + 128) div 256);
    G := Clip((298 * (Y-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
    B := Clip((298 * (Y-16) + 516 * (U-128) + 128) div 256);


//    if ((I mod Stride) < AWidth) then
    begin
    PByteArray(ARGB24Buf)[RGB24Pos - 2]     := B;
    PByteArray(ARGB24Buf)[RGB24Pos - 1] := G;
    PByteArray(ARGB24Buf)[RGB24Pos] := R;

    Dec(RGB24Pos, 3);
    end;

    Inc(YPos);
  end;




exit;

  for I := 0 to Stride * AHeight - 1 do
  begin
    if ((I mod AWidth) = 0) then
    begin
      RGB24Pos := AWidth * (AHeight - Line);
//      OutputDebugString(PWideChar(Format('RGB24Pos : %d, Line : %d, I : %d', [RGB24Pos, Line, I])));
      Inc(Line);
    end;

    Y := PByteArray(ANV12Buf)[I];
    if ((I mod Stride) < AWidth) then
    begin
    PByteArray(ARGB24Buf)[RGB24Pos]     := Y;
    PByteArray(ARGB24Buf)[RGB24Pos + 1] := Y;
    PByteArray(ARGB24Buf)[RGB24Pos + 2] := Y;

    Inc(RGB24Pos, 3);
    end;
  end;


  exit;

  for I := 0 to UVSize - 1 do
  begin
    /////////////////////////////////////////////////////////////////////////////////////
    //Bottom-Up(상하반전을 위하여...) 이 연산때문에 이미지의 상하가 바뀐다면 if블록 제거
    // yuv는 bottom-up, top-down 구분이 없기 때문에 이 구문은 필요할 수도 필요없을 수도 있다
{    if ((RGB24Pos mod Stride) = 0) then
    begin
      RGB24Pos := Stride * (AHeight - Line);
      Inc(Line);
    end; }
    /////////////////////////////////////////////////////////////////////////////////////

    Y1 := PByteArray(ANV12Buf)[YPos];
    Y2 := PByteArray(ANV12Buf)[YPos + 1];
    Y3 := PByteArray(ANV12Buf)[YPos + 2];
    Y4 := PByteArray(ANV12Buf)[YPos + 3];
    U  := PByteArray(ANV12Buf)[UVPos];
    V  := PByteArray(ANV12Buf)[UVPos + 1];

    //floating 연산이 제거된 공식
    //참고 : http://minnimok.egloos.com/5161623

R := Trunc(1.164 * (Y1-16) + 1.596 * (V-128));
G := Trunc(1.164 * (Y1-16) - 0.813 * (V-128) - 0.392 * (U-128));
B := Trunc(1.164 * (Y1-16) + 2.017 * (U-128));


    // Y1
{    R := Clip((298 * (Y1-16) + 409 * (V-128) + 128) div 256);
    G := Clip((298 * (Y1-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
    B := Clip((298 * (Y1-16) + 516 * (U-128) + 128) div 256); }

    PByteArray(ARGB24Buf)[RGB24Pos]     := Y1;
    PByteArray(ARGB24Buf)[RGB24Pos + 1] := Y1;
    PByteArray(ARGB24Buf)[RGB24Pos + 2] := Y1;

    Inc(RGB24Pos, 3);

    // Y2
R := Trunc(1.164 * (Y2-16) + 1.596 * (V-128));
G := Trunc(1.164 * (Y2-16) - 0.813 * (V-128) - 0.392 * (U-128));
B := Trunc(1.164 * (Y2-16) + 2.017 * (U-128));
{    R := Clip((298 * (Y2-16) + 409 * (V-128) + 128) div 256);
    G := Clip((298 * (Y2-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
    B := Clip((298 * (Y2-16) + 516 * (U-128) + 128) div 256); }

    PByteArray(ARGB24Buf)[RGB24Pos]     := Y2;
    PByteArray(ARGB24Buf)[RGB24Pos + 1] := Y2;
    PByteArray(ARGB24Buf)[RGB24Pos + 2] := Y2;

    Inc(RGB24Pos, 3);

    // Y3
R := Trunc(1.164 * (Y3-16) + 1.596 * (V-128));
G := Trunc(1.164 * (Y3-16) - 0.813 * (V-128) - 0.392 * (U-128));
B := Trunc(1.164 * (Y3-16) + 2.017 * (U-128));
{    R := Clip((298 * (Y3-16) + 409 * (V-128) + 128) div 256);
    G := Clip((298 * (Y3-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
    B := Clip((298 * (Y3-16) + 516 * (U-128) + 128) div 256); }

    PByteArray(ARGB24Buf)[RGB24Pos]     := Y3;
    PByteArray(ARGB24Buf)[RGB24Pos + 1] := Y3;
    PByteArray(ARGB24Buf)[RGB24Pos + 2] := Y3;

    Inc(RGB24Pos, 3);

    // Y4
R := Trunc(1.164 * (Y4-16) + 1.596 * (V-128));
G := Trunc(1.164 * (Y4-16) - 0.813 * (V-128) - 0.392 * (U-128));
B := Trunc(1.164 * (Y4-16) + 2.017 * (U-128));
{    R := Clip((298 * (Y4-16) + 409 * (V-128) + 128) div 256);
    G := Clip((298 * (Y4-16) - 100 * (U-128) - 208 * (V-128) + 128) div 256);
    B := Clip((298 * (Y4-16) + 516 * (U-128) + 128) div 256); }

    PByteArray(ARGB24Buf)[RGB24Pos]     := Y4;
    PByteArray(ARGB24Buf)[RGB24Pos + 1] := Y4;
    PByteArray(ARGB24Buf)[RGB24Pos + 2] := Y4;

    Inc(RGB24Pos, 3);

    Inc(YPos, 4);
    Inc(UVPos, 2);
  end;
end;

function BitmapToRegion(ABitmap: TBitmap; ATransparentColor: TColor = clBlack;
                        ARedTol: Byte = 1; AGreenTol: Byte = 1; ABlueTol: Byte = 1): HRGN;
const
  AllocUnit = 100;
type
  PRectArray = ^TRectArray;
  TRectArray = array[0..(MaxInt div SizeOf(TRect)) - 1] of TRect;
var
  pr: PRectArray; // used to access the rects array of RgnData by index
  h: HRGN; // Handles to regions
  RgnData: PRgnData; // Pointer to structure RGNDATA used to create regions
  lr, lg, lb, hr, hg, hb: Byte; // values for lowest and hightest trans. colors
  x, y, x0: Integer; // coordinates of current rect of visible pixels
  b: PByteArray; // used to easy the task of testing the byte pixels (R,G,B)
  ScanLinePtr: Pointer; // Pointer to current ScanLine being scanned
  ScanLineInc: Integer; // Offset to next bitmap scanline (can be negative)
  maxRects: Cardinal; // Number of rects to realloc memory by chunks of AllocUnit
begin
  Result := 0;
  if (ABitmap = nil) then exit;
  if (ABitmap.Width <= 0) or (ABitmap.Height <= 0) then exit;

  { Keep on hand lowest and highest values for the "transparent" pixels }
  lr := GetRValue(ATransparentColor);
  lg := GetGValue(ATransparentColor);
  lb := GetBValue(ATransparentColor);
  hr := Min($FF, lr + ARedTol);
  hg := Min($FF, lg + AGreenTol);
  hb := Min($FF, lb + ABlueTol);
  { ensures that the pixel format is 32-bits per pixel }
  ABitmap.PixelFormat := pf32bit;
  { alloc initial region data }
  maxRects := AllocUnit;
  GetMem(RgnData, SizeOf(RGNDATAHEADER) + (SizeOf(TRect) * maxRects));
  try
    with RgnData^.rdh do
    begin
      dwSize := SizeOf(RGNDATAHEADER);
      iType := RDH_RECTANGLES;
      nCount := 0;
      nRgnSize := 0;
      SetRect(rcBound, MAXLONG, MAXLONG, 0, 0);
    end;
    { scan each bitmap row - the orientation doesn't matter (Bottom-up or not) }
    ScanLinePtr := ABitmap.ScanLine[0];
    ScanLineInc := Integer(ABitmap.ScanLine[1]) - Integer(ScanLinePtr);
    for y := 0 to ABitmap.Height - 1 do
    begin
      x := 0;
      while x < ABitmap.Width do
      begin
        x0 := x;
        while x < ABitmap.Width do
        begin
          b := @PByteArray(ScanLinePtr)[x * SizeOf(TRGBQuad)];
          // BGR-RGB: Windows 32bpp ABitmaps are made of BGRa quads (not RGBa)
          if (b[2] >= lr) and (b[2] <= hr) and
            (b[1] >= lg) and (b[1] <= hg) and
            (b[0] >= lb) and (b[0] <= hb) then
            Break; // pixel is transparent
          Inc(x);
        end;
        { test to see if we have a non-transparent area in the image }
        if x > x0 then
        begin
          { increase RgnData by AllocUnit rects if we exceeds maxRects }
          if RgnData^.rdh.nCount >= maxRects then
          begin
            Inc(maxRects, AllocUnit);
            ReallocMem(RgnData, SizeOf(RGNDATAHEADER) + (SizeOf(TRect) * MaxRects));
          end;
          { Add the rect (x0, y)-(x, y+1) as a new visible area in the region }
          pr := @RgnData^.Buffer; // Buffer is an array of rects
          with RgnData^.rdh do
          begin
            SetRect(pr[nCount], x0, y, x, y + 1);
            { adjust the bound rectangle of the region if we are "out-of-bounds" }
            if x0 < rcBound.Left then
              rcBound.Left := x0;
            if y < rcBound.Top then
              rcBound.Top := y;
            if x > rcBound.Right then
              rcBound.Right := x;
            if y + 1 > rcBound.Bottom then
              rcBound.Bottom := y + 1;
            Inc(nCount);
          end;
        end; // if x > x0
        { Need to create the region by muliple calls to ExtCreateRegion, 'cause }
        { it will fail on Windows 98 if the number of rectangles is too large   }
        if RgnData^.rdh.nCount = 32 then
        begin
          h := ExtCreateRegion(nil, SizeOf(RGNDATAHEADER) + (SizeOf(TRect) *
            maxRects), RgnData^);
          if Result > 0 then
          begin // Expand the current region
            CombineRgn(Result, Result, h, RGN_OR);
            DeleteObject(h);
          end
          else // First region, assign it to Result
            Result := h;
          RgnData^.rdh.nCount := 0;
          SetRect(RgnData^.rdh.rcBound, MAXLONG, MAXLONG, 0, 0);
        end;
        Inc(x);
      end; // scan every sample byte of the image
{$IFDEF WIN64}
      Inc(NativeInt(ScanLinePtr), ScanLineInc);
{$ELSE}
      Inc(Integer(ScanLinePtr), ScanLineInc);
{$ENDIF}
    end;
    { need to call ExCreateRegion one more time because we could have left    }
    { a RgnData with less than 2000 rects, so it wasn't yet created/combined  }
    h := ExtCreateRegion(nil, SizeOf(RGNDATAHEADER) + (SizeOf(TRect) * MaxRects),
      RgnData^);
    if Result > 0 then
    begin
      CombineRgn(Result, Result, h, RGN_OR);
      DeleteObject(h);
    end
    else
      Result := h;
  finally
    FreeMem(RgnData, SizeOf(RGNDATAHEADER) + (SizeOf(TRect) * MaxRects));
  end;
end;

procedure FillWord(var X; Count: Integer; Value: Word); register;
asm
{$IFDEF WIN64}
  {On Entry:
   rcx = X
   rdx = Count
   r8 = Value}
  add rcx, rdx
  neg rdx
  jns @Done
@FillLoop:
  mov [rcx + rdx], r8
  add rdx, 2
  js @FillLoop
@Done:
{$ELSE}
  {On Entry:
   eax = X
   edx = Count
   ecx = Value}
  add eax, edx
  neg edx
  jns @Done
@FillLoop:
  mov [eax + edx], ecx
  add edx, 2
  js @FillLoop
@Done:
{$ENDIF}
end;

procedure FillDWORD(var X; Count: Integer; Value: DWORD); register;
asm
{$IFDEF WIN64}
  {On Entry:
   rcx = X
   rdx = Count
   r8 = Value}
  add rcx, rdx
  neg rdx
  jns @Done
@FillLoop:
  mov [rcx + rdx], r8
  add rdx, 4
  js @FillLoop
@Done:
{$ELSE}
  {On Entry:
   eax = X
   edx = Count
   ecx = Value}
  add eax, edx
  neg edx
  jns @Done
@FillLoop:
  mov [eax + edx], ecx
  add edx, 4
  js @FillLoop
@Done:
{$ENDIF}
end;

// 64bit는 추가 구현 필요
procedure FillDouble(var X; Count: Integer; Value: Double);
asm
{$IFDEF WIN64}
{$ELSE}
  neg edx
  jge @Done
  shl edx, 3
  sub eax, edx
  mov ecx, [ebp+8]
  mov ebp, [ebp+12]
@FillLoop:
  mov [eax+edx], ecx
  mov [eax+edx+4], ebp
  add edx, 8
  jl @FillLoop
@Done:
{$ENDIF}
end;

// sb, lee end

end.
