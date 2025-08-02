
    (*********************************************************************
     *  WMTools - Base of DSPack.pas - DSPack 2.3.3                                                     *
     *                                                                   *
     *  home page : http://www.progdigy.com                              *
     *  email     : hgourvest@progdigy.com                               *
     *   Thanks to Michael Andersen. (DSVideoWindowEx)                   *
     *                                                                   *
     *  date      : 2003-09-08                                           *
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

{$I WMTools.inc}
{$IFDEF COMPILER6_UP}
  {$WARN SYMBOL_DEPRECATED OFF}
{$ENDIF}
{$IFDEF COMPILER7_UP}
  {$WARN SYMBOL_DEPRECATED OFF}
  {$WARN UNSAFE_CODE OFF}
  {$WARN UNSAFE_TYPE OFF}
  {$WARN UNSAFE_CAST OFF}
{$ENDIF}
{$ALIGN ON}
{$MINENUMSIZE 4}

unit WMTools;

interface

uses
	Windows, Classes, SysUtils, Messages, Vcl.Graphics, Vcl.Forms, Vcl.Controls, ActiveX, DirectShow9,
  DirectDraw, WMUtils, Vcl.ComCtrls, MMSystem, Math, Vcl.Consts, Vcl.ExtCtrls, Contnrs,
  MultiMon, Vcl.Dialogs, Vcl.ActnList, Registry, SyncObjs, Generics.Collections,
  Direct3D9, WMF9;

const
  { Filter Graph message identifier. }
	WM_FILTERGRAPHNOTIFY   = WM_APP + 1001;
	WM_FILTERGRAPHINSTANCE = WM_USER + 1002;

	MEDIASTATE_NONE 	= 0;
	MEDIASTATE_INIT 	= 1;
	MEDIASTATE_RUN 		= 2;
	MEDIASTATE_STOP 	= 3;
	MEDIASTATE_PAUSE 	= 4;

  AUDIO_IO_MAXBUFFERS = 4;

  MIXER_LONG_NAME_CHARS = 64;

//	IID_IPropertyBag : TGUID = '{55272A00-42CB-11CE-8135-00AA004BB851}';
//	IID_ISpecifyPropertyPages : TGUID = '{B196B28B-BAB4-101A-B69C-00AA00341D07}';

type
  { Video mode to use with @link(TVideoWindow). }
  TVideoMode = (vmNormal, vmVMR7, vmVMR9);

  { Graph Mode to use with @link(TFilterGraph).}
  TFilterGraphMode = (
    fgmNormal,
    fgmCapture,
    fgmDVD,
    fgmRenderEngine);

  { Render device returned by then OnGraphVMRRenderDevice event. }
  TVMRRenderDevice = Integer;
  const
    rdOverlay = 1;
    rdVidMem  = 2;
    rdSysMem  = 4;

type
  TGraphState = (
    gsUninitialized,
    gsStopped,
    gsPaused,
    gsPlaying
  );

  { Specifies the seeking capabilities of a media stream. }
  TSeekingCap = (
    CanSeekAbsolute,   // The stream can seek to an absolute position.
    CanSeekForwards,   // The stream can seek forward.
    CanSeekBackwards,  // The stream can seek backward.
    CanGetCurrentPos,  // The stream can report its current position.
    CanGetStopPos,     // The stream can report its stop position.
    CanGetDuration,    // The stream can report its duration.
    CanPlayBackwards,  // The stream can play backward.
    CanDoSegments,     // The stream can do seamless looping (see IMediaSeeking.SetPositions).
    Source             // Reserved.
  );
  { Specifies the seeking capabilities of a media stream. }
  TSeekingCaps = set of TSeekingCap;

  { Video Mixer Render Preferences: <br>
    <b>vpForceOffscreen:</b> Indicates that the VMR should use only offscreen surfaces for rendering.<br>
    <b>vpForceOverlays:</b> Indicates that the VMR should fail if no overlay surfaces are available.<br>
    <b>vpForceMixer:</b> Indicates that the VMR must use Mixer when the number of streams is 1.<br>
    <b>vpDoNotRenderColorKeyAndBorder:</b> Indicates that the application is responsible for painting the color keys.<br>
    <b>vpRestrictToInitialMonitor:</b> Indicates that the VMR should output only to the initial monitor.<br>
    <b>vpPreferAGPMemWhenMixing:</b> Indicates that the VMR should attempt to use AGP memory when allocating texture surfaces.}
  TVMRPreference = (
    vpForceOffscreen,
    vpForceOverlays,
    vpForceMixer,
    vpDoNotRenderColorKeyAndBorder,
    vpRestrictToInitialMonitor,
    vpPreferAGPMemWhenMixing
  );

  { Pointer to @link(TVMRPreferences).}
  PVMRPreferences = ^TVMRPreferences;
  { Set of @link(TVMRPreference).}
  TVMRPreferences = set of TVMRPreference;

  TOnWMEvent                   = procedure(sender: TComponent; Event: Integer; Param1, Param2: NativeInt) of object;
                                                                                                                                   {@exclude}
  TOnGraphBufferingData        = procedure(sender: TObject; Buffering: boolean) of object ;                                        {@exclude}
  TOnGraphComplete             = procedure(sender: TObject; Result: HRESULT; Renderer: IBaseFilter) of object ;                    {@exclude}
  TOnGraphDeviceLost           = procedure(sender: TObject; Device: IUnknown; Removed: Boolean) of object ;                        {@exclude}
  TOnGraphEndOfSegment         = procedure(sender: TObject; StreamTime: TReferenceTime; NumSegment: Cardinal) of object ;         {@exclude}
  TOnDSResult                  = procedure(sender: TObject; Result: HRESULT) of object ;                                           {@exclude}
  TOnGraphFullscreenLost       = procedure(sender: TObject; Renderer: IBaseFilter) of object ;                                     {@exclude}
  TOnGraphOleEvent             = procedure(sender: TObject; String1, String2: WideString) of object ;                              {@exclude}
  TOnGraphOpeningFile          = procedure(sender: TObject; opening: boolean) of object ;                                          {@exclude}
  TOnGraphSNDDevError          = procedure(sender: TObject; OccurWhen: TSndDevErr; ErrorCode: LongWord) of object ;               {@exclude}
  TOnGraphStreamControl        = procedure(sender: TObject; PinSender: IPin; Cookie: LongWord) of object ;                         {@exclude}
  TOnGraphStreamError          = procedure(sender: TObject; Operation: HRESULT; Value: LongWord) of object ;                       {@exclude}
  TOnGraphVideoSizeChanged     = procedure(sender: TObject; Width, height: word) of object ;                                       {@exclude}
  TOnGraphTimeCodeAvailable    = procedure(sender: TObject; From: IBaseFilter; DeviceID: LongWord) of object ;                     {@exclude}
  TOnGraphEXTDeviceModeChange  = procedure(sender: TObject; NewMode, DeviceID: LongWord) of object ;                               {@exclude}
  TOnGraphVMRRenderDevice      = procedure(sender: TObject; RenderDevice: TVMRRenderDevice) of object;
                                                                                                                                   {@exclude}
  TOnDVDAudioStreamChange      = procedure(sender: TObject; stream, lcid: Integer; Lang: string) of object;                        {@exclude}
  TOnDVDCurrentTime            = procedure(sender: TObject; Hours, minutes,seconds,frames,frate : Integer) of object;              {@exclude}
  TOnDVDTitleChange            = procedure(sender: TObject; title: Integer) of object;                                             {@exclude}
  TOnDVDChapterStart           = procedure(sender: TObject; chapter: Integer) of object;                                           {@exclude}
  TOnDVDValidUOPSChange        = procedure(sender: TObject; UOPS: Integer) of object;                                              {@exclude}
  TOnDVDChange                 = procedure(sender: TObject; total,current: Integer) of object;                                     {@exclude}
  TOnDVDStillOn                = procedure(sender: TObject; NoButtonAvailable: boolean; seconds: Integer) of object;               {@exclude}
  TOnDVDSubpictureStreamChange = procedure(sender: TObject; SubNum, lcid: Integer; Lang: string) of object;                        {@exclude}
  TOnDVDPlaybackRateChange     = procedure(sender: TObject; rate:  single) of object;                                              {@exclude}
  TOnDVDParentalLevelChange    = procedure(sender: TObject; level: Integer) of object;                                             {@exclude}
  TOnDVDAnglesAvailable        = procedure(sender: TObject; available: boolean) of object;                                         {@exclude}
  TOnDVDButtonAutoActivated    = procedure(sender: TObject; Button: Cardinal) of object;                                           {@exclude}
  TOnDVDCMD                    = procedure(sender: TObject; CmdID: Cardinal) of object;                                            {@exclude}
  TOnDVDCurrentHMSFTime        = procedure(sender: TObject; HMSFTimeCode: TDVDHMSFTimeCode; TimeCode: TWMDVDTimeCode) of object;  {@exclude}
  TOnDVDKaraokeMode            = procedure(sender: TObject; Played: boolean) of object;
  {@exclude}
  TOnBuffer = procedure(sender: TObject; SampleTime: Double; pBuffer: Pointer; BufferLen: longint) of object ;

  TOnSelectedFilter = function (Moniker: IMoniker; FilterName: WideString; ClassID: TGuid): Boolean of Object;
  TOnCreatedFilter  = function (Filter: IBaseFilter; ClassID: TGuid): Boolean of Object;
  TOnUnableToRender = function (Pin: IPin): Boolean of Object;

// *****************************************************************************
//  IWMFilter
// *****************************************************************************

  {@exclude}
  TFilterOperation = (
    foAdding,    // Before the filter is added to graph.
    foAdded,     // After the filter is added to graph.
    foRemoving,  // Before the filter is removed from graph.
    foRemoved,   // After the filter is removed from graph.
    foRefresh    // Designer notification to Refresh the filter .
  );

  {@exclude}
  IWMFilter = interface
  ['{887F94DA-29E9-44C6-B48E-1FBF0FB59878}']
    { Return the IBaseFilter Interface (All DirectShow filters expose this interface). }
    function GetFilter: IBaseFilter;
    { Return the filter name (generally the component name). }
    function GetName: string;
    { Called by the @link(TFilterGraph) component, this method receive notifications
      on what the TFilterGraph is doing. if Operation = foGraphEvent then Param is the
      event code received by the FilterGraph.}
    procedure NotifyFilter(Operation: TFilterOperation; Param: Integer = 0);
  end;

  {@exclude}
  TMediaControlEvent = (
    mcePlay,
    mcePause,
    mceStop,
    mceStopWhenReady,
    mceFileRendering,
    mceFileRendered,
    mceDVDRendering,
    mceDVDRendered,
//    mceStreamRendering,
//    mceStreamRendered,
    mceActive
  );

  {@exclude}
  IWMEvent = interface
  ['{6C0DCD7B-1A98-44EF-A6D5-E23CBC24E620}']
    { FilterGraph events. }
    procedure GraphControlEvent(Event: Longint; Param1, Param2: LONG_PTR);
    { Control Events. }
    procedure MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
  end;

//  TOnMediaEvent = procedure(Sender: TComponent; Event, Param1, Param2: Integer) of object;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
	TWMFilterGraph = class(TComponent, IAMGraphBuilderCallback, IAMFilterGraphCallback,
                         IServiceProvider)
  private
    FActive: Boolean;
    FAutoCreate: Boolean;
    FHandle: THandle; // Event handle
    FMode: TFilterGraphMode;

    FVolume: Integer;
    FBalance: Integer;
    FRate: Double;
    FLinearVolume: Boolean;

    FFilters: TInterfaceList;
    FGraphControlEvents: TInterfaceList;

    // Builders
		FFilterGraph: IGraphBuilder;
		FCaptureGraph: ICaptureGraphBuilder2;
    FDVDGraph: IDvdGraphBuilder;

//		FMediaControl: IMediaControl; // Play, Stop, Pause
//		FMediaSeeking: IMediaSeeking; // Set position
    // Events Interface
		FMediaEventEx: IMediaEventEx; // Event handling
//		FVideoWindow: IVideoWindow; // Window positioning
//    FBasicVideo: IBasicVideo2; // Video source size
//    FBasicAudio: IBasicAudio; // Volume/Balance control

//    FVideoInputFilter: IBaseFilter;
//		FAudioInputFilter: IBaseFilter;

    // Graphedit
    FGraphEdit: Boolean;
    FGraphEditID: Integer;

    // Log File
    FLogFileName: String;
    FLogFile: TFileStream;

    FOnActivate: TNotifyEvent;

    // Event Code
//    FOnMediaEvent: TOnMediaEvent;
    // All Events Code
    FOnWMEvent : TOnWMEvent;
    // Generic Graph Events
    FOnGraphBufferingData           : TOnGraphBufferingData;
    FOnGraphClockChanged            : TNotifyEvent;
    FOnGraphComplete                : TOnGraphComplete;
    FOnGraphDeviceLost              : TOnGraphDeviceLost;
    FOnGraphEndOfSegment            : TOnGraphEndOfSegment;
    FOnGraphErrorStillPlaying       : TOnDSResult;
    FOnGraphErrorAbort              : TOnDSResult;
    FOnGraphFullscreenLost          : TOnGraphFullscreenLost;
    FOnGraphChanged                 : TNotifyEvent;
    FOnGraphOleEvent                : TOnGraphOleEvent;
    FOnGraphOpeningFile             : TOnGraphOpeningFile;
    FOnGraphPaletteChanged          : TNotifyEvent;
    FOnGraphPaused                  : TOnDSResult;
    FOnGraphQualityChange           : TNotifyEvent;
    FOnGraphSNDDevInError           : TOnGraphSNDDevError;
    FOnGraphSNDDevOutError          : TOnGraphSNDDevError;
    FOnGraphStepComplete            : TNotifyEvent;
    FOnGraphStreamControlStarted    : TOnGraphStreamControl;
    FOnGraphStreamControlStopped    : TOnGraphStreamControl;
    FOnGraphStreamErrorStillPlaying : TOnGraphStreamError;
    FOnGraphStreamErrorStopped      : TOnGraphStreamError;
    FOnGraphUserAbort               : TNotifyEvent;
    FOnGraphVideoSizeChanged        : TOnGraphVideoSizeChanged;
    FOnGraphTimeCodeAvailable       : TOnGraphTimeCodeAvailable;
    FOnGraphEXTDeviceModeChange     : TOnGraphEXTDeviceModeChange;
    FOnGraphClockUnset              : TNotifyEvent;
    FOnGraphVMRRenderDevice         : TOnGraphVMRRenderDevice;

    FOnDVDAudioStreamChange       : TOnDVDAudioStreamChange;
    FOnDVDCurrentTime             : TOnDVDCurrentTime;
    FOnDVDTitleChange             : TOnDVDTitleChange;
    FOnDVDChapterStart            : TOnDVDChapterStart;
    FOnDVDAngleChange             : TOnDVDChange;
    FOnDVDValidUOPSChange         : TOnDVDValidUOPSChange;
    FOnDVDButtonChange            : TOnDVDChange;
    FOnDVDChapterAutoStop         : TNotifyEvent;
    FOnDVDStillOn                 : TOnDVDStillOn;
    FOnDVDStillOff                : TNotifyEvent;
    FOnDVDSubpictureStreamChange  : TOnDVDSubpictureStreamChange;
    FOnDVDNoFP_PGC                : TNotifyEvent;
    FOnDVDPlaybackRateChange      : TOnDVDPlaybackRateChange;
    FOnDVDParentalLevelChange     : TOnDVDParentalLevelChange;
    FOnDVDPlaybackStopped         : TNotifyEvent;
    FOnDVDAnglesAvailable         : TOnDVDAnglesAvailable;
    FOnDVDPlayPeriodAutoStop      : TNotifyEvent;
    FOnDVDButtonAutoActivated     : TOnDVDButtonAutoActivated;
    FOnDVDCMDStart                : TOnDVDCMD;
    FOnDVDCMDEnd                  : TOnDVDCMD;
    FOnDVDDiscEjected             : TNotifyEvent;
    FOnDVDDiscInserted            : TNotifyEvent;
    FOnDVDCurrentHMSFTime         : TOnDVDCurrentHMSFTime;
    FOnDVDKaraokeMode             : TOnDVDKaraokeMode;
    // DVD Warning
    FOnDVDWarningInvalidDVD1_0Disc  : TNotifyEvent;//=1,
    FOnDVDWarningFormatNotSupported : TNotifyEvent;//=2,
    FOnDVDWarningIllegalNavCommand  : TNotifyEvent;//=3
    FOnDVDWarningOpen               : TNotifyEvent;//=4
    FOnDVDWarningSeek               : TNotifyEvent;//=5
    FOnDVDWarningRead               : TNotifyEvent;//=6
    // DVDDomain
    FOnDVDDomainFirstPlay         : TNotifyEvent;
    FOnDVDDomainVideoManagerMenu  : TNotifyEvent;
    FOnDVDDomainVideoTitleSetMenu : TNotifyEvent;
    FOnDVDDomainTitle             : TNotifyEvent;
    FOnDVDDomainStop              : TNotifyEvent;
    // DVDError
    FOnDVDErrorUnexpected                          : TNotifyEvent;
    FOnDVDErrorCopyProtectFail                     : TNotifyEvent;
    FOnDVDErrorInvalidDVD1_0Disc                   : TNotifyEvent;
    FOnDVDErrorInvalidDiscRegion                   : TNotifyEvent;
    FOnDVDErrorLowParentalLevel                    : TNotifyEvent;
    FOnDVDErrorMacrovisionFail                     : TNotifyEvent;
    FOnDVDErrorIncompatibleSystemAndDecoderRegions : TNotifyEvent;
    FOnDVDErrorIncompatibleDiscAndDecoderRegions   : TNotifyEvent;

    FOnSelectedFilter: TOnSelectedFilter;
    FOnCreatedFilter: TOnCreatedFilter;
    FOnUnableToRender: TOnUnableToRender;

    procedure HandleEvents;
    procedure WndProc(var Msg: TMessage);
    procedure SetActive(Value: Boolean);
    procedure SetFilterGraph(Value: IGraphBuilder);
    procedure SetFilterGraphMode(Value: TFilterGraphMode);
    procedure SetFilterGraphEdit(AEnabled: Boolean);

    procedure RemoveAllFilters;
    procedure AddAllFilters;
    procedure GraphControlEvents(Event: Longint; Param1, Param2: LONG_PTR);
    procedure MediaControlEvents(Event: TMediaControlEvent; Param: Integer = 0);

    procedure SetLogFile(FileName: String);
    function GetState: TGraphState;
    procedure SetState(Value: TGraphState);
    procedure SetVolume(Volume: Integer);
    procedure SetBalance(Balance: Integer);
    function GetSeekCaps: TSeekingCaps;
    procedure SetRate(Rate: Double);
    function GetDuration: integer;
    procedure SetLinearVolume(AEnabled: Boolean);
    procedure UpdateGraph;

//    procedure WMFGNotify(var message: TMessage); message WM_FGNOTIFY;

    // IAMGraphBuilderCallback
    function SelectedFilter(pMon: IMoniker): HResult; stdcall;
    function CreatedFilter(pFil: IBaseFilter): HResult; stdcall;

    // IAMFilterGraphCallback
    function UnableToRender(ph1, ph2: Integer; pPin: IPin): HResult; // thiscall
	protected
    procedure DoEvent(Event: Longint; Param1, Param2: LONG_PTR); virtual;
		procedure RemoveFilter(WMFilter: IWMFilter);
		procedure AddFilter(WMFilter: IWMFilter);
    procedure RemoveControlEvent(Event: IWMEvent);
    procedure AddControlEvent(Event: IWMEvent);
    function QueryService(const rsid, iid: TGuid; out Obj): HResult; stdcall;
	public
		constructor Create(AOwner: TComponent); override;
		destructor Destroy; override;
    procedure Loaded; override;

		procedure Initialize;
		procedure Uninitialize;

    function QueryInterface(const IID: TGUID; out Obj): HResult; override; stdcall;
    function FindInterface(pCategory, pType: PGUID; pf: IBaseFilter; const riid: TGUID; out ppint): HResult; stdcall;
    function RenderStream(pCategory, pType: PGUID; pSource: IUnknown; pfCompressor, pfRenderer: IBaseFilter): HResult; stdcall;
    function ControlStream(pCategory, pType: PGUID; pFilter: IBaseFilter; pstart, pstop: PReferenceTime; wStartCookie, wStopCookie: WORD ): HResult; stdcall;

//    function SetVideoInput(PItem: PDeviceInfo): Boolean;
//    function SetAudioInput(PItem: PDeviceInfo): Boolean;

    function Play: Boolean;
		function Pause: Boolean;
		function Stop: Boolean;
		function StopWhenReady: Boolean;
    procedure DisconnectFilters;
    { Disconnect and remove all filters from the filter graph excepting the custom components. }
    procedure ClearGraph;

    function RenderFile(FileName: WideString): HResult;
    function RenderFileEx(FileName: WideString): HResult;
    function RenderDVD(out Status: TAMDVDRenderStatus;
                       FileName: WideString = '';
                       Mode: Integer = AM_DVD_HWDEC_PREFER): HResult;

    { Save the current state and position of a DVD movie to a file.<br>
      See also: @link(DVDRestoreBookmark).}
    procedure DVDSaveBookmark(BookMarkFile: WideString);
    { Restore the State and position of a DVD movie saved by @link(DVDSaveBookmark).}
    procedure DVDRestoreBookmark(BookMarkFile: WideString);

//		procedure FindVideoWindow;

    { Retrieve the total duration of a stream. }
    property Duration: Integer read GetDuration;
    { Retrieve/Set the rate. }
    property Rate: Double read FRate write SetRate;
    { Retrieve the seeking capabilities. }
    property SeekCapabilities: TSeekingCaps read GetSeekCaps;
    { The volume balance. }
    property Balance: Integer read FBalance write SetBalance;
    { The volume. }
    property Volume: Integer read FVolume write SetVolume;
    { Current state of the filter graph. }
    property State: TGraphState read GetState write SetState;
    { TFilterGraph constructor. }

//		property GraphBuilder: IGraphBuilder read FFilterGraph;
//		property MediaControl: IMediaControl read FMediaControl;
//		property MediaSeeking: IMediaSeeking read FMediaSeeking;
//		property MediaEventEx: IMediaEventEx read FMediaEventEx;
//		property VideoWindow: IVideoWindow read FVideoWindow;
//		property BasicVideo: IBasicVideo2 read FBasicVideo;
//		property BasicAudio: IBasicAudio read FBasicAudio;
//    property VideoInputFilter: IBaseFilter read FVideoInputFilter;
//    property AudioInputFilter: IBaseFilter read FAudioInputFilter;
//		property VideoScreen: TWMVideoScreen read FVideoScreen write FVideoScreen;
    property FilterGraph: IGraphBuilder read FFilterGraph write SetFilterGraph;
  published
    property Active: Boolean read FActive write SetActive default False;
    property AutoCreate: Boolean read FAutoCreate write FAutoCreate default False;
    property GraphEdit: Boolean read FGraphEdit write SetFilterGraphEdit;
    property LinearVolume: Boolean read FLinearVolume write SetLinearVolume;
    property LogFile: String read FLogFileName write SetLogFile;
    property Mode: TFilterGraphMode read FMode write SetFilterGraphMode default fgmNormal;

//    property OnMediaEvent: TOnMediaEvent read FOnMediaEvent write FOnMediaEvent;

    // -------------------------------------------------------------------------
    // Events
    // -------------------------------------------------------------------------

    property OnActivate: TNotifyEvent read FOnActivate write FOnActivate;

    { Generic Filter Graph event.<br>
        <b>Event:</b> message sent.<br>
        <b>Param1:</b> first message parameter.<br>
        <b>Param2:</b> second message parameter.}
    property OnWMEvent: TOnWMEvent read FOnWMEvent write FOnWMEvent;

    { The graph is buffering data, or has stopped buffering data.
      A filter can send this event if it needs to buffer data from an external
      source. (for example, it might be loading data from a network.)
      The application can use this event to adjust its user interface.<br>
      <b>buffering:</b> TRUE if the graph is starting to buffer, or FALSE if
      the graph has stopped buffering. }
    property OnGraphBufferingData: TOnGraphBufferingData read FOnGraphBufferingData write FOnGraphBufferingData;

    { The reference clock has changed. The filter graph manager sends this event
      when its IMediaFilter.SetSyncSource method is called.}
    property OnGraphClockChanged: TNotifyEvent read FOnGraphClockChanged write FOnGraphClockChanged;

    { All data from a particular stream has been rendered.
      By default, the filter graph manager does not forward this event to the
      application. However, after all the streams in the graph report EC_COMPLETE,
      the filter graph manager posts a separate EC_COMPLETE event to the application.<br>
        <b>Result:</b> HRESULT value; can be S_OK.<br>
        <b>Renderer:</b> nil, or a reference to the renderer's IBaseFilter interface.}
    property OnGraphComplete: TOnGraphComplete read FOnGraphComplete write FOnGraphComplete;

    { A Plug and Play device was removed or became available again. When the
      device becomes available again, the previous state of the device filter is
      no longer valid. The application must rebuild the graph in order to use the device.<br>
        <b>Device:</b> IUnknown interface of the filter that represents the device.<br>
        <b>Removed:</b> True if the device was removed, or False if the device is available again.}
    property OnGraphDeviceLost: TOnGraphDeviceLost read FOnGraphDeviceLost write FOnGraphDeviceLost;

    { The end of a segment was reached.
      This event code supports seamless looping. When a call to the IMediaSeeking.SetPositions
      method includes the AM_SEEKING_Segment flag, the source filter sends this
      event code instead of calling IPin.EndOfStream.<br>
        <b>StreamTime:</b> TREFERENCE_TIME value that specifies the accumulated stream time since the start of the segment.<br>
        <b>NumSegment:</b> Cardinal value indicating the segment number (zero-based).}
    property OnGraphEndOfSegment: TOnGraphEndOfSegment read FOnGraphEndOfSegment write FOnGraphEndOfSegment;

    { An asynchronous command to run the graph has failed.
      if the filter graph manager issues an asynchronous run command that fails,
      it sends this event to the application. The graph remains in a running state.
      The state of the underlying filters is indeterminate. Some filters might be
      running, others might not.<br>
        <b>Result:</b> value of the operation that failed.}
    property OnGraphErrorStillPlaying: TOnDSResult read FOnGraphErrorStillPlaying write FOnGraphErrorStillPlaying;

    { An operation was aborted because of an error.<br>
        <b>Result:</b> value of the operation that failed.}
    property OnGraphErrorAbort: TOnDSResult read FOnGraphErrorAbort write FOnGraphErrorAbort;

    { The video renderer is switching out of full-screen mode.
      When the Full Screen Renderer loses activation, it sends this event. When
      another video renderer switches out of full-screen mode, the filter graph
      manager sends this event, in response to an EC_ACTIVATE event from the renderer.<br>
        <b>Renderer:</b> the video renderer's IBaseFilter interface, or nil.}
    property OnGraphFullscreenLost: TOnGraphFullscreenLost read FOnGraphFullscreenLost write FOnGraphFullscreenLost;

    { The filter graph has changed.
      This event code is intended for debugging. It is not sent for all graph changes.}
    property OnGraphChanged: TNotifyEvent read FOnGraphChanged write FOnGraphChanged;

    { A filter is passing a text string to the application.
      By convention, the first parameter contains type information (for example, Text)
      and the second parameter contains the text string.<br>
        <b>String1, String2:</b> Wide Strings}
    property OnGraphOleEvent: TOnGraphOleEvent read FOnGraphOleEvent write FOnGraphOleEvent;

    { The graph is opening a file, or has finished opening a file.
      A filter can send this event if it spends significant time opening a file.
      (for example, the file might be located on a network.) The application can use
      this event to adjust its user interface.<br>
        <b>opening:</b> TRUE if the graph is starting to open a file, or FALSE
                        if the graph is no longer opening the file.}
    property OnGraphOpeningFile: TOnGraphOpeningFile read FOnGraphOpeningFile write FOnGraphOpeningFile;

    {  The video palette has changed.
       Video renderers send this event if they detect a palette change in the stream.}
    property OnGraphPaletteChanged: TNotifyEvent read FOnGraphPaletteChanged write FOnGraphPaletteChanged;

    { A pause request has completed.
      The filter graph manager sends this event when it completes an asynchronous pause command.<br>
        <b>Result:</b> value that indicates the result of the transition. if the
                       value is S_OK, the filter graph is now in a paused state.}
    property OnGraphPaused: TOnDSResult read FOnGraphPaused write FOnGraphPaused;

    { The graph is dropping samples, for quality control.
      A filter sends this event if it drops samples in response to a quality control
      message. It sends the event only when it adjusts the quality level, not for each
      sample that it drops. }
    property OnGraphQualityChange: TNotifyEvent read FOnGraphQualityChange write FOnGraphQualityChange;

    { An audio device error occurred on an input pin.<br>
        <b>OccurWhen:</b> value from the TSNDDEV_ERR enumerated type, indicating how the device was being accessed when the failure occurred.<br>
        <b>ErrorCode:</b> value indicating the error returned from the sound device call.}
    property OnGraphSNDDevInError: TOnGraphSNDDevError read FOnGraphSNDDevInError write FOnGraphSNDDevInError;

    { An audio device error occurred on an output pin.<br>
        <b>OccurWhen:</b> value from the TSNDDEV_ERR enumerated type, indicating how the device was being accessed when the failure occurred.<br>
        <b>ErrorCode:</b> value indicating the error returned from the sound device call.}
    property OnGraphSNDDevOutError: TOnGraphSNDDevError read FOnGraphSNDDevOutError write FOnGraphSNDDevOutError;

    { A filter has completed frame stepping.
      The filter graph manager pauses the graph and passes the event to the application.}
    property OnGraphStepComplete: TNotifyEvent read FOnGraphStepComplete write FOnGraphStepComplete;

    { A stream-control start command has taken effect.
      Filters send this event in response to the IAMStreamControl.StartAt method.
      This method specifies a reference time for a pin to begin streaming.
      When streaming does begin, the filter sends this event.<br>
        <b>PinSender</b> parameter specifies the pin that executes the start command.
                         Depending on the implementation, it might not be the pin that
                         received the StartAt call.<br>
        <b>Cookie</b> parameter is specified by the application in the StartAt method.
                      This parameter enables the application to track multiple calls to the method.}
    property OnGraphStreamControlStarted: TOnGraphStreamControl read FOnGraphStreamControlStarted  write FOnGraphStreamControlStarted;

    { A stream-control start command has taken effect.
      Filters send this event in response to the IAMStreamControl.StopAt method.
      This method specifies a reference time for a pin to stop streaming.
      When streaming does halt, the filter sends this event.<br>
        <b>PinSender</b> parameter specifies the pin that executes the stop command.
                         Depending on the implementation, it might not be the pin
                         that received the StopAt call.<br>
        <b>Cookie</b> parameter is specified by the application in the StopAt method.
                      This parameter enables the application to track multiple calls to the method.}
    property OnGraphStreamControlStopped: TOnGraphStreamControl read FOnGraphStreamControlStopped write FOnGraphStreamControlStopped;

    { An error occurred in a stream, but the stream is still playing.<br>
        <b>Operation:</b> HRESULT of the operation that failed.<br>
        <b>Value:</b> LongWord value, generally zero. }
    property OnGraphStreamErrorStillPlaying : TOnGraphStreamError read FOnGraphStreamErrorStillPlaying write FOnGraphStreamErrorStillPlaying;

    { A stream has stopped because of an error.<br>
        <b>Operation:</b> HRESULT of the operation that failed.<br>
        <b>Value:</b> LongWord value, generally zero. }
    property OnGraphStreamErrorStopped: TOnGraphStreamError read FOnGraphStreamErrorStopped write FOnGraphStreamErrorStopped;

    { The user has terminated playback.<br>
      This event code signals that the user has terminated normal graph playback.
      for example, video renderers send this event if the user closes the video window.<br>
      After sending this event, the filter should reject all samples and not send
      any EC_REPAINT events, until the filter stops and is reset.}
    property OnGraphUserAbort: TNotifyEvent read FOnGraphUserAbort write FOnGraphUserAbort;

    { The native video size has changed.<br>
        <b>width:</b> new width, in pixels.<br>
        <b>height:</b> new height, in pixels. }
    property OnGraphVideoSizeChanged: TOnGraphVideoSizeChanged read FOnGraphVideoSizeChanged write FOnGraphVideoSizeChanged;

    { Sent by filter supporting timecode.<br>
        <b>From:</b> sending object.<br>
        <b>DeviceID:</b> device ID of the sending object}
    property OnGraphTimeCodeAvailable: TOnGraphTimeCodeAvailable read FOnGraphTimeCodeAvailable write FOnGraphTimeCodeAvailable;

    { Sent by filter supporting IAMExtDevice.<br>
        <b>NewMode:</b> the new mode<br>
        <b>DeviceID:</b> the device ID of the sending object}
    property OnGraphEXTDeviceModeChange: TOnGraphEXTDeviceModeChange read FOnGraphEXTDeviceModeChange write FOnGraphEXTDeviceModeChange;

    { The clock provider was disconnected.<br>
      KSProxy signals this event when the pin of a clock-providing filter is disconnected.}
    property OnGraphClockUnset: TNotifyEvent read FOnGraphClockUnset write FOnGraphClockUnset;

    { Identifies the type of rendering mechanism the VMR is using to display video.}
    property OnGraphVMRRenderDevice: TOnGraphVMRRenderDevice read FOnGraphVMRRenderDevice write FOnGraphVMRRenderDevice;

    { Signals that the current audio stream number changed for the main title.<br>
      The current audio stream can change automatically with a navigation command
      authored on the disc as well as through application control by using the IDvdControl2 interface.<br>
      <b>stream:</b> value indicating the new user audio stream number. Audio stream numbers
        range from 0 to 7. Stream $FFFFFFFF indicates that no stream is selected.<br>
      <b>lcid:</b> Language identifier.<br>
      <b>Lang:</b> Language string. }
    property OnDVDAudioStreamChange: TOnDVDAudioStreamChange read FOnDVDAudioStreamChange write FOnDVDAudioStreamChange;

    { Deprecated, use @link(OnDVDCurrentHMSFTime) instead.<br>
      Signals the beginning of every video object unit (VOBU), a video segment
      which is 0.4 to 1.0 seconds in length.<br> }
    property OnDVDCurrentTime: TOnDVDCurrentTime read FOnDVDCurrentTime write FOnDVDCurrentTime;

    { Indicates when the current title number changes.<br>
      Title numbers range from 1 to 99. This number indicates the TTN, which is
      the title number with respect to the whole disc, not the VTS_TTN which is
      the title number with respect to just a current VTS.<br>
      <b>Title:</b> value indicating the new title number.}
    property OnDVDTitleChange: TOnDVDTitleChange read FOnDVDTitleChange write FOnDVDTitleChange;

    { Signals that the DVD player started playback of a new program in the
      DVD_DOMAIN_Title domain.<br>
      Only simple linear movies signal this event.<br>
      <b>chapter:</b> value indicating the new chapter (program) number.}
    property OnDVDChapterStart: TOnDVDChapterStart read FOnDVDChapterStart write FOnDVDChapterStart;

    { Signals that either the number of available angles changed or that the
      current angle number changed.<br>
      Angle numbers range from 1 to 9. The current angle number can change
      automatically with a navigation command authored on the disc as well as
      through application control by using the IDvdControl2 interface.<br>
      <b>total:</b> value indicating the number of available angles. When the
         number of available angles is 1, the current video is not multiangle.<br>
      <b>current:</b> value indicating the current angle number.}
    property OnDVDAngleChange: TOnDVDChange read FOnDVDAngleChange write FOnDVDAngleChange;

    { Signals that the available set of IDvdControl2 interface methods has changed.<br>
      <b>UOPS:</b> value representing a ULONG whose bits indicate which IDvdControl2
      commands the DVD disc explicitly disabled. }
    property OnDVDValidUOPSChange: TOnDVDValidUOPSChange read FOnDVDValidUOPSChange write FOnDVDValidUOPSChange;

    { Signals that either the number of available buttons changed or that the
      currently selected button number changed.<br>
      This event can signal any of the available button numbers. These numbers
      do not always correspond to button numbers used for
      IDvdControl2.SelectAndActivateButton because that method can activate only
      a subset of buttons.<br>
      <b>total:</b> value indicating the number of available buttons.<br>
      <b>current:</b> value indicating the currently selected button number.
        Selected button number zero implies that no button is selected.}
    property OnDVDButtonChange: TOnDVDChange read FOnDVDButtonChange write FOnDVDButtonChange;

    { Indicates that playback stopped as the result of a call to the
      IDvdControl2.PlayChaptersAutoStop method.}
    property OnDVDChapterAutoStop: TNotifyEvent read FOnDVDChapterAutoStop write FOnDVDChapterAutoStop;

    { Signals the beginning of any still (PGC, Cell, or VOBU).
      All combinations of buttons and still are possible (buttons on with still
      on, buttons on with still off, button off with still on, button off with still off).<br>
      <b>NoButtonAvailable</b>: Boolean value indicating whether buttons are
      available. False indicates buttons are available so the IDvdControl2.StillOff
      method won't work. True indicates no buttons are available, so IDvdControl2.StillOff will work.<br>
      <b>seconds</b>: value indicating the number of seconds the still will last.
      $FFFFFFFF indicates an infinite still, meaning wait until the user presses
      a button or until the application calls IDvdControl2.StillOff.}
    property OnDVDStillOn: TOnDVDStillOn read FOnDVDStillOn write FOnDVDStillOn;

    { Signals the end of any still (PGC, Cell, or VOBU).<br>
      This event indicates that any currently active still has been released.}
    property OnDVDStillOff: TNotifyEvent read FOnDVDStillOff write FOnDVDStillOff;

    { Signals that the current subpicture stream number changed for the main title.<br>
      The subpicture can change automatically with a navigation command authored
      on disc as well as through application control using IDvdControl2.<br>
      <b>SubNum:</b> value indicating the new user subpicture stream number.
        Subpicture stream numbers range from 0 to 31. Stream $FFFFFFFF indicates
        that no stream is selected.<br>
      <b>lcid:</b> Language identifier.<br>
      <b>Lang:</b> Language string.}
    property OnDVDSubpictureStreamChange: TOnDVDSubpictureStreamChange read FOnDVDSubpictureStreamChange write FOnDVDSubpictureStreamChange;

    { Signals that the DVD disc does not have a FP_PGC (First Play Program Chain)
      and that the DVD Navigator will not automatically load any PGC and start playback.}
    property OnDVDNoFP_PGC: TNotifyEvent read FOnDVDNoFP_PGC write FOnDVDNoFP_PGC;

    { Signals that a rate change in the playback has been initiated.
      <b>rate:</b> indicate the new playback rate. rate < 0 indicates reverse playback
      mode. rate > 0 indicates forward playback mode.}
    property OnDVDPlaybackRateChange: TOnDVDPlaybackRateChange read FOnDVDPlaybackRateChange write FOnDVDPlaybackRateChange;

    { Signals that the parental level of the authored content is about to change.<br>
      The DVD Navigator source filter does not currently support "on the fly"
      parental level changes in response to SetTmpPML commands on a DVD disc.<br>
      <b>level:</b> value representing the new parental level set in the player.}
    property OnDVDParentalLevelChange: TOnDVDParentalLevelChange read FOnDVDParentalLevelChange write FOnDVDParentalLevelChange;

    { Indicates that playback has been stopped. The DVD Navigator has completed
      playback of the title or chapter and did not find any other branching
      instruction for subsequent playback. }
    property OnDVDPlaybackStopped: TNotifyEvent read FOnDVDPlaybackStopped write FOnDVDPlaybackStopped;

    { Indicates whether an angle block is being played and angle changes can be performed.<br>
      Angle changes are not restricted to angle blocks and the manifestation of
      the angle change can be seen only in an angle block.<br>
      <b>available:</b> Boolean value that indicates if an angle block is being
      played back. False indicates that playback is not in an angle block and
      angles are not available, True indicates that an angle block is being played
      back and angle changes can be performed.}
    property OnDVDAnglesAvailable: TOnDVDAnglesAvailable read FOnDVDAnglesAvailable write FOnDVDAnglesAvailable;

    { Indicates that the Navigator has finished playing the segment specified
      in a call to PlayPeriodInTitleAutoStop.}
    property OnDVDPlayPeriodAutoStop: TNotifyEvent read FOnDVDPlayPeriodAutoStop write FOnDVDPlayPeriodAutoStop;

    { Signals that a menu button has been automatically activated per instructions
      on the disc. This occurs when a menu times out and the disc has specified a
      button to be automatically activated.<br>
      <b>Button</b>: value indicating the button that was activated.}
    property OnDVDButtonAutoActivated: TOnDVDButtonAutoActivated read FOnDVDButtonAutoActivated write FOnDVDButtonAutoActivated;

    { Signals that a particular command has begun.<br>
      <b>CmdID:</b> The Command ID and the HRESULT return value.}
    property OnDVDCMDStart: TOnDVDCMD read FOnDVDCMDStart Write FOnDVDCMDStart;

    { Signals that a particular command has completed.<br>
      <b>CmdID</b> The Command ID and the completion result.}
    property OnDVDCMDEnd: TOnDVDCMD read FOnDVDCMDEnd Write FOnDVDCMDEnd;

    { Signals that a disc was ejected.<br>
      Playback automatically stops when a disc is ejected. The application does
      not have to take any special action in response to this event.}
    property OnDVDDiscEjected: TNotifyEvent read FOnDVDDiscEjected Write FOnDVDDiscEjected;

    { Signals that a disc was inserted into the drive.<br>
      Playback automatically begins when a disc is inserted. The application does
      not have to take any special action in response to this event.}
    property OnDVDDiscInserted: TNotifyEvent read FOnDVDDiscInserted write FOnDVDDiscInserted;

    { Signals the current time, in DVD_HMSF_TIMECODE format, relative to the start
      of the title. This event is triggered at the beginning of every VOBU, which
      occurs every 0.4 to 1.0 seconds.<br>
      The TDVD_HMSF_TIMECODE format is intended to replace the old BCD format that
      is returned in OnDVDCurrentTime events. The HMSF timecodes are easier to
      work with. To have the Navigator send EC_DVD_CURRENT_HMSF_TIME events instead
      of EC_DVD_CURRENT_TIME events, an application must call
      IDvdControl2.SetOption(DVD_HMSF_TimeCodeEvents, TRUE). When this flag is set,
      the Navigator will also expect all time parameters in the IDvdControl2 and
      IDvdInfo2 methods to be passed as TDVD_HMSF_TIMECODEs.<br>
      <b>HMSFTimeCode:</b> HMS Time code structure.<br>
      <b>TimeCode:</b> old time format, do not use. }
    property OnDVDCurrentHMSFTime: TOnDVDCurrentHMSFTime read FOnDVDCurrentHMSFTime write FOnDVDCurrentHMSFTime;

    { Indicates that the Navigator has either begun playing or finished playing karaoke data.<br>
      The DVD player signals this event whenever it changes domains.<br>
      <b>Played:</b> TRUE means that a karaoke track is being played and FALSE means
        that no karaoke data is being played. }
    property OnDVDKaraokeMode: TOnDVDKaraokeMode read FOnDVDKaraokeMode write FOnDVDKaraokeMode;

    { Performing default initialization of a DVD disc.}
    property OnDVDDomainFirstPlay: TNotifyEvent read FOnDVDDomainFirstPlay write FOnDVDDomainFirstPlay;

    { Displaying menus for whole disc. }
    property OnDVDDomainVideoManagerMenu: TNotifyEvent read FOnDVDDomainVideoManagerMenu write FOnDVDDomainVideoManagerMenu;

    { Displaying menus for current title set. }
    property OnDVDDomainVideoTitleSetMenu: TNotifyEvent read FOnDVDDomainVideoTitleSetMenu write FOnDVDDomainVideoTitleSetMenu;

    { Displaying the current title. }
    property OnDVDDomainTitle: TNotifyEvent read FOnDVDDomainTitle write FOnDVDDomainTitle;

    { The DVD Navigator is in the DVD Stop domain.}
    property OnDVDDomainStop: TNotifyEvent read FOnDVDDomainStop write FOnDVDDomainStop;

    { Something unexpected happened; perhaps content is authored incorrectly.
      Playback is stopped.}
    property OnDVDErrorUnexpected: TNotifyEvent read FOnDVDErrorUnexpected write FOnDVDErrorUnexpected;

    { Key exchange for DVD copy protection failed. Playback is stopped. }
    property OnDVDErrorCopyProtectFail: TNotifyEvent read FOnDVDErrorCopyProtectFail write FOnDVDErrorCopyProtectFail;

    { DVD-Video disc is authored incorrectly for specification version 1.x.
      Playback is stopped.}
    property OnDVDErrorInvalidDVD1_0Disc: TNotifyEvent read FOnDVDErrorInvalidDVD1_0Disc write FOnDVDErrorInvalidDVD1_0Disc;

    { DVD-Video disc cannot be played because the disc is not authored to play in
      the system region. }
    property OnDVDErrorInvalidDiscRegion: TNotifyEvent read FOnDVDErrorInvalidDiscRegion write FOnDVDErrorInvalidDiscRegion;

    { Player parental level is lower than the lowest parental level available in
      the DVD content. Playback is stopped. }
    property OnDVDErrorLowParentalLevel: TNotifyEvent read FOnDVDErrorLowParentalLevel write FOnDVDErrorLowParentalLevel;

    { Macrovision?distribution failed. Playback stopped. }
    property OnDVDErrorMacrovisionFail: TNotifyEvent read FOnDVDErrorMacrovisionFail write FOnDVDErrorMacrovisionFail;

    { No discs can be played because the system region does not match the decoder region. }
    property OnDVDErrorIncompatibleSystemAndDecoderRegions: TNotifyEvent read FOnDVDErrorIncompatibleSystemAndDecoderRegions write FOnDVDErrorIncompatibleSystemAndDecoderRegions;

    { The disc cannot be played because the disc is not authored to be played in
      the decoder's region. }
    property OnDVDErrorIncompatibleDiscAndDecoderRegions: TNotifyEvent read FOnDVDErrorIncompatibleDiscAndDecoderRegions  write FOnDVDErrorIncompatibleDiscAndDecoderRegions;

    { DVD-Video disc is authored incorrectly. Playback can continue, but unexpected
      behavior might occur. }
    property OnDVDWarningInvalidDVD1_0Disc: TNotifyEvent read FOnDVDWarningInvalidDVD1_0Disc write FOnDVDWarningInvalidDVD1_0Disc;

    { A decoder would not support the current format. Playback of a stream
     (audio, video or subpicture) might not function. }
    property OnDVDWarningFormatNotSupported : TNotifyEvent read FOnDVDWarningFormatNotSupported write FOnDVDWarningFormatNotSupported;

    { The internal DVD navigation command processor attempted to process an illegal command.}
    property OnDVDWarningIllegalNavCommand  : TNotifyEvent read FOnDVDWarningIllegalNavCommand  write FOnDVDWarningIllegalNavCommand;

    { File Open failed. }
    property OnDVDWarningOpen: TNotifyEvent read FOnDVDWarningOpen write FOnDVDWarningOpen;

    { File Seek failed. }
    property OnDVDWarningSeek: TNotifyEvent read FOnDVDWarningSeek write FOnDVDWarningSeek;

    { File Read failed. }
    property OnDVDWarningRead: TNotifyEvent read FOnDVDWarningRead write FOnDVDWarningRead;

    { Notifys when a Moniker has been found for a MediaType of a Pin in the Graph.
      Return True to allow this Filter to be added, otherwise return False.
      Note: The Guid might not be the real Filter Class ID, but a Group ID.
      eg: Renderer Filters. }
    property OnSelectedFilter: TOnSelectedFilter read FOnSelectedFilter write FOnSelectedFilter;

    { Notifys when a Filter has been created and is about to enter the Graph.
      Return True to allow this Filter to be added, otherwise return False. }
    property OnCreatedFilter: TOnCreatedFilter read FOnCreatedFilter write FOnCreatedFilter;

    { Notifys about a Pin that couldn't be Rendered. Return True to try it again,
      otherwise return False. }
    property OnUnableToRender: TOnUnableToRender read FOnUnableToRender write FOnUnableToRender;
	end;

// *****************************************************************************
//  TWMFilter
// *****************************************************************************

  { This component is an easy way to add a specific filter to a filter graph.
    You can retrieve an interface using the <b>as</b> operator whith D6 :)}
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMFilter = class(TComponent, IWMFilter)
  private
    FFilterGraph : TWMFilterGraph;
    FBaseFilter: TBaseFilter;
    FFilter: IBaseFilter;
    function GetFilter: IBaseFilter;
    function GetName: string;
    procedure NotifyFilter(Operation: TFilterOperation; Param: Integer = 0);
    procedure SetFilterGraph(AFilterGraph: TWMFilterGraph);
  protected
    {@exclude}
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    { Constructor method. }
    constructor Create(AOwner: TComponent); override;
    { Destructor method. }
    destructor Destroy; override;
    { Retrieve a filter interface. }
    function QueryInterface(const IID: TGUID; out Obj): HResult; override; stdcall;
    property Filter: IBaseFilter read GetFilter;
  published
    { This is the Filter Editor .}
    property BaseFilter: TBaseFilter read FBaseFilter write FBaseFilter;
    { The filter must be connected to a TFilterGraph component.}
    property FilterGraph: TWMFilterGraph read FFilterGraph write SetFilterGraph;
  end;

  TWMASFWriter = class;
//  TWMASFTrimmer = class;

  TWMProfileMode = (pmSystem, pmCustom, pmProfile);

  TWMProfile = class(TPersistent)
  private
//    FWMASFWriter: TWMASFWriter;
    FWMASFComponent: TComponent;
    FMode: TWMProfileMode;
    FProfileSystem: TWMProfiles8;
    FProfileCustom: WideString;
    FProfile: IWMProfile;
    procedure SetMode(Value: TWMProfileMode);
    procedure SetProfileSystem(Value: TWMProfiles8);
    procedure SetProfileCustom(Value: WideString);
    procedure SetProfile(Value: IWMProfile);
  public
    constructor Create;
    destructor Destroy; override;
  published
    property Mode: TWMProfileMode read FMode write SetMode;
    property ProfileSystem: TWMProfiles8 read FProfileSystem write SetProfileSystem;
    property ProfileCustom: WideString read FProfileCustom write SetProfileCustom;
    property Profile: IWMProfile read FProfile write SetProfile;
  end;

  TBufferPassCallback = class(TInterfacedObject, IAMWMBufferPassCallback)
    AOwner: TObject;
    constructor Create(Owner : TObject); virtual;
    function Notify(pNSSBuffer3: INSSBuffer3; pPin: IPin;
                    prtStart, prtEnd: PReferenceTime): HRESULT; stdcall;
  end;

  TOnBufferPassCallback = procedure(Sender: TObject; pNSSBuffer3: INSSBuffer3; pPin: IPin;
                                    prtStart, prtEnd: PReferenceTime) of object;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMASFWriter = class(TComponent, IWMFilter)
  private
    FFilterGraph: TWMFilterGraph;
    FFilter: IBaseFilter;
    FProfile: TWMProfile;
    FFileName: WideString;
    FAutoIndex: Boolean;
    FMultiPass: Boolean;
    FDontCompress: Boolean;
    FPort: Cardinal;
    FMaxUsers: Cardinal;

    FBufferPassCallback: TBufferPassCallback;
    FOnBufferPassCallback: TOnBufferPassCallback;

    function  GetProfile: TWMProfile;
    function  GetFileName: WideString;
    function  GetFilter: IBaseFilter;
    function  GetName: String;

    procedure SetProfile(Value: TWMProfile);
    procedure SetFileName(Value: WideString);

    procedure SetAutoIndex(Value: Boolean);
    procedure SetMultiPass(Value: Boolean);
    procedure SetDontCompress(Value: Boolean);
    procedure SetPort(Value: Cardinal);
    procedure SetMaxUsers(Value: Cardinal);
    procedure NotifyFilter(Operation: TFilterOperation; Param: Integer = 0);
    procedure SetFilterGraph(AFilterGraph: TWMFilterGraph);
  protected
    {@exclude}
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    { Sink configuration. }
    WriterAdvanced2      : IWMWriterAdvanced2;
    { NetWork streaming configuration. }
    WriterNetworkSink    : IWMWriterNetworkSink;
    { The Audio Input Pin. }
    AudioInput           : IPin;
    { The Video Input Pin. }
    VideoInput           : IPin;
    { Audio Input configuration. }
    AudioStreamConfig    : IAMStreamConfig;
    { VideoInput configuration}
    VideoStreamConfig    : IAMStreamConfig;
    { Destructor method. }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Loaded; override;

    {@exclude}
    function QueryInterface(const IID: TGUID; out Obj): HResult; override; stdcall;

//		procedure Initialize;
//		procedure Uninitialize;

//    procedure SetProperties;

    property Filter: IBaseFilter read GetFilter;
  published
    { The filter must be connected to a TWMFilterGraph component.}
    property FilterGraph: TWMFilterGraph read FFilterGraph write SetFilterGraph;
    { Windows media profile to use. }
    property Profile: TWMProfile read GetProfile write SetProfile;
    { Destination file name to write the compressed file. }
    property FileName: WideString read GetFileName write SetFileName;
    { Port number to stream.}
    property Port: DWORD read FPort write SetPort;
    { The max number of connections. }
    property MaxUsers: DWORD read FMaxUsers write SetMaxUsers;
    property AutoIndex: Boolean read FAutoIndex write SetAutoIndex;// default True;
    property MultiPass: Boolean read FMultiPass write SetMultiPass default False;
    property DontCompress: Boolean read FDontCompress write SetDontCompress default False;

    property OnBufferPassCallback: TOnBufferPassCallback read FOnBufferPassCallback write FOnBufferPassCallback;
  end;

type
  TOnTrimProgressEvent = procedure(Sender: TComponent; Percent: Integer) of object;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMASFTrimmer = class(TComponent)
  private
    FFilter: IBaseFilter;
    FProfile: TWMProfile;
    FFileName: WideString;
    FAutoIndex: Boolean;
    FMultiPass: Boolean;
    FDontCompress: Boolean;
    FPort: Cardinal;
    FMaxUsers: Cardinal;

    FMediaDet: IMediaDet;
    FTimeStart: Double;
    FTimeStop: Double;

    FTrimming: Boolean;
    FOnProgress: TOnTrimProgressEvent;
    FOnEndTrim: TNotifyEvent;

    function  GetProfile: TWMProfile;
    function  GetFileName: WideString;
    function  GetFilter: IBaseFilter;
    function  GetName: String;

    procedure SetProfile(Value: TWMProfile);
    procedure SetFileName(Value: WideString);

    procedure SetAutoIndex(Value: Boolean);
    procedure SetMultiPass(Value: Boolean);
    procedure SetDontCompress(Value: Boolean);
    procedure SetPort(Value: Cardinal);
    procedure SetMaxUsers(Value: Cardinal);

    procedure SetTimeStart(Value: Double);
    procedure SetTimeStop(Value: Double);
  protected
  public
    { Sink configuration. }
    WriterAdvanced2      : IWMWriterAdvanced2;
    { NetWork streaming configuration. }
    WriterNetworkSink    : IWMWriterNetworkSink;
    { The Audio Input Pin. }
    AudioInput           : IPin;
    { The Video Input Pin. }
    VideoInput           : IPin;
    { Audio Input configuration. }
    AudioStreamConfig    : IAMStreamConfig;
    { VideoInput configuration}
    VideoStreamConfig    : IAMStreamConfig;
    { Destructor method. }

    VideoStream: Integer;
    AudioStream: Integer;

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Loaded; override;

    function TrimStart: Boolean;
    function TrimCancel: Boolean;

    property Filter: IBaseFilter read GetFilter;
  published
    { Windows media profile to use. }
    property Profile: TWMProfile read GetProfile write SetProfile;
    { Destination file name to write the compressed file. }
    property FileName: WideString read GetFileName write SetFileName;
    { Port number to stream.}
    property Port: DWORD read FPort write SetPort;
    { The max number of connections. }
    property MaxUsers: DWORD read FMaxUsers write SetMaxUsers;
    property AutoIndex: Boolean read FAutoIndex write SetAutoIndex;// default True;
    property MultiPass: Boolean read FMultiPass write SetMultiPass default False;
    property DontCompress: Boolean read FDontCompress write SetDontCompress default False;

    property TimeStart: Double read FTimeStart write SetTimeStart;
    property TimeStop: Double read FTimeStop write SetTimeStop;

    property OnProgress: TOnTrimProgressEvent read FOnProgress write FOnProgress;
    property OnEndTrim: TNotifyEvent read FOnEndTrim write FOnEndTrim;
  end;

type
  TOnCutProgressEvent = procedure(Sender: TObject; Percent: Integer) of object;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMASFCutter = class(TComponent)
  private
    FStreamCount: DWORD;
    FStreamTypeGUIDs: array of TGUID;
    FStreamNumbers: array of WORD;
    FProfile: IWMProfile;
    FReaderHeaderInfo: IWMHeaderInfo;
    FSyncReader: IWMSyncReader;
    FWriter: IWMWriter;
    FWriterAdvanced: IWMWriterAdvanced;
    FWriterHeaderInfo: IWMHeaderInfo;
    FAudioStreamNumber: Word;
    FVideoStreamNumber: Word;
    FStart: Int64;
    FEnd: Int64;
    FIsCompressed: Boolean;
    FIsAudioStream: Boolean;
    FIsVideoStream: Boolean;
    FRangeInFrames: Boolean;
    FOnProgressEvent: TOnCutProgressEvent;
  protected
    function CopyAttribute(): HRESULT;
    function CopyCodecInfo(): HRESULT;
    function CopyScriptInHeader(): HRESULT;
    function GetProfileInfo(): HResult;
  public
    m_qwTempTime, m_qwFirstTime, m_qwStartTime : Int64;
    pos : Int64;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function GetStreamNumbers(var AProfile : IWMProfile) : HRESULT;
    function ReadWriteSamples(): HRESULT;
    function Open(const AInputFile, AOutputFile: PWideChar) : HRESULT;
    function CreateWriter(const AOutputFile, AOutputFile1: PWideChar; var AProfile: IWMProfile): HRESULT;
//    function SetProfile(pWriter: IWMWriter; lWidth, lHeight, bitRate :Integer): HRESULT;
    function SetParams(AStart, AEnd: DWORD; AIsCompressed, AAudioPresent, AVideoPresent, ARangeInFrames: Boolean): HRESULT;
    function Close() : HRESULT;
  published
    property OnProgressEvent: TOnCutProgressEvent read FOnProgressEvent write FOnProgressEvent;
  end;

type
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMASFProp = class(TComponent, IWMReaderCallback)
  private
    FHeaderInfo : IWMHeaderInfo;
    FHeaderInfo3 : IWMHeaderInfo3;
    FMetaEditor : IWMMetadataEditor;
    FOpenEvent : THandle;
    FCloseEvent : THandle;

    FFileName: WideString;
    FTitle: WideString;
    FAuthor: WideString;
    FCopyright: WideString;
    FDescription: WideString;
    FRating: WideString;

    function GetTitle: WideString;
    function GetAuthor: WideString;
    function GetCopyright: WideString;
    function GetDescription: WideString;
    function GetRating: WideString;

    procedure SetFileName(Value: WideString);
    procedure SetTitle(Value: WideString);
    procedure SetAuthor(Value: WideString);
    procedure SetCopyright(Value: WideString);
    procedure SetDescription(Value: WideString);
    procedure SetRating(Value: WideString);

    function Open(AFileName: PWideChar): HResult;
    function OpenFileWithEditor(AFileName: PWideChar): HResult;
    function Close: HResult;

    function GetAttribute(AAttrName: WideString): WideString;
    function SetAttribute(AAttrName, AAttrValue: WideString): HResult;

    function OnSample(dwOutputNum: Cardinal; cnsSampleTime: Int64;
      cnsSampleDuration: Int64; dwFlags: Cardinal; pSample: INSSBuffer;
      pvContext: Pointer): HResult; stdcall;
    function OnStatus(Status: WMT_STATUS; hr: HResult;
      dwType: WMT_ATTR_DATATYPE; pValue: PByte;
      pvContext: Pointer): HResult; stdcall;
    function QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property FileName: WideString read FFileName write SetFileName;
    property Title: WideString read GetTitle write SetTitle;
    property Author: WideString read GetAuthor write SetAuthor;
    property Copyright: WideString read GetCopyright write SetCopyright;
    property Description: WideString read GetDescription write SetDescription;
    property Rating: WideString read GetRating write SetRating;
  end;

type
  TWMVideoScreen = class;

  { See VRMOptions.<br>}
  TVMRVideoMode = (
    vmrWindowed,
    vmrWindowless,
    vmrRenderless
  );

  { Video Mixer Renderer property editor. }
  TVMROptions = class(TPersistent)
  private
    FOwner: TWMVideoScreen;
    FStreams: cardinal;
    FPreferences: TVMRPreferences;
    FMode: TVMRVideoMode;
    FKeepAspectRatio: Boolean;
    procedure SetStreams(Streams: cardinal);
    procedure SetPreferences(Preferences: TVMRPreferences);
    procedure SetMode(AMode: TVMRVideoMode);
    procedure SetKeepAspectRatio(Keep: Boolean);
  public
    { Constructor method. }
    constructor Create(AOwner: TWMVideoScreen);
  published
    { Windowed or WindowLess}
    property Mode: TVMRVideoMode read FMode write SetMode;
    { Sets the number of streams to be mixed. }
    property Streams: Cardinal read FStreams write SetStreams default 4;
    { Sets various application preferences related to video rendering. }
    property Preferences: TVMRPreferences read FPreferences write SetPreferences default [vpForceMixer];
    { Keep Aspect Ration on the video window. }
    property KeepAspectRatio: Boolean read FKeepAspectRatio write SetKeepAspectRatio default True;
  end;

  TAbstractAllocator = class(TInterfacedObject)
    constructor Create(out hr: HResult; wnd: THandle; d3d: IDirect3D9 = nil; d3dd: IDirect3DDevice9 = nil); virtual; abstract;
  end;
  TAbstractAllocatorClass = class of TAbstractAllocator;

  { Manage a Video Renderer or a Video Mixer Renderer (VMR) Filter to display
    a video in your application. }
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMVideoScreen = class(TCustomControl, IWMFilter, IWMEvent)
  private
    FMode          : TVideoMode;
    FVMROptions    : TVMROptions;
    FFilter    : IBaseFilter;
    FVideoWindow   : IVideoWindow; // VMR Windowed & Normal
    FWindowLess7    : IVMRWindowlessControl; // VMR Windowsless
    FWindowLess9    : IVMRWindowlessControl9; // VMR Windowsless

    FFullScreen    : Boolean;
    FFilterGraph   : TWMFilterGraph;
    FWindowStyle   : LongWord;
    FWindowStyleEx : LongWord;
    FTopMost       : Boolean;
    FIsFullScreen  : Boolean;
    FOnPaint       : TNotifyEvent;
    FKeepAspectRatio: Boolean;
    FAllocatorClass: TAbstractAllocatorClass;
    FCurrentAllocator: TAbstractAllocator;
    FRenderLessUserID: Cardinal;

    FIsVideoWindow: Boolean;
    procedure SetVideoMode(AMode: TVideoMode);
    procedure SetFilterGraph(AFilterGraph: TWMFilterGraph);
    procedure SetFullScreen(Value: Boolean);
    procedure NotifyFilter(Operation: TFilterOperation; Param: Integer = 0);
    procedure GraphControlEvent(Event: Longint; Param1, Param2: LONG_PTR);
    function GetName: string;
    function GetVideoHandle: THandle;
    procedure MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
    procedure SetTopMost(TopMost: Boolean);
    function GetVisible: Boolean;
    procedure SetVisible(Vis: Boolean);
  protected
    FIsVideoWindowOwner: Boolean;
    {@exclude}
    procedure Loaded; override;
    {@exclude}
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    {@exclude}
    procedure Resize; override;
    {@exclude}
    procedure ConstrainedResize(var MinWidth, MinHeight, MaxWidth, MaxHeight: Integer); override;
    {@exclude}
    function GetFilter: IBaseFilter;
    {@exclude}
    procedure WndProc(var Message: TMessage); override;
    {@exclude}
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    {@exclude}
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    {@exclude}
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    {@exclude}
    procedure Paint; override;
  public
    {@exclude}
    function QueryInterface(const IID: TGUID; out Obj): HResult; override; stdcall;
    { Constructor. }
    constructor Create(AOwner: TComponent);override;
    { Destructor. }
    destructor Destroy; override;

//		procedure Initialize;
//		procedure Uninitialize;

    { Check if the Video Mixer Renderer is available (Windows XP). }
    class function CheckVMR(AMode: TVideoMode): Boolean;
    { Retrieve the current bitmap, only in WindowLess VMR Mode. }
    function VMRGetBitmap(Stream: TStream): Boolean;
    function CheckInputPinsConnected: Boolean;
    procedure SetAllocator(Allocator: TAbstractAllocatorClass; UserID: Cardinal);

    property Filter: IBaseFilter read GetFilter;
    property IsVideoWindowOwner: Boolean read FIsVideoWindowOwner write FIsVideoWindowOwner;
  published
    { VMR/WindowsLess Mode only.}
    property OnPaint: TNotifyEvent read FOnPaint write FOnPaint;
    { The video Window stay on Top in FullScreen Mode. }
    property FullScreenTopMost: Boolean read FTopMost write SetTopMost default False;
    { Video Mode, you can use Normal mode or VMR mode (VMR is only available on WindowsXP). }
    property Mode: TVideoMode read FMode write SetVideoMode default vmNormal;
    { The @link(TFilterGraph) component }
    property FilterGraph: TWMFilterGraph read FFilterGraph write SetFilterGraph;
    { Return the Handle where the video is displayed. }
    property VideoHandle: THandle read GetVideoHandle;
    { Video Mixer Renderer property editor. }
    property VMROptions: TVMROptions read FVMROptions write FVMROptions;
    { Set the full screen mode. }
    property FullScreen: Boolean read FFullScreen write SetFullScreen default False;
    { Common properties & Events }
                                   {@exclude}
    property Color;                {@exclude}
    property Visible: Boolean read GetVisible write SetVisible default True; {@exclude}
    property ShowHint;             {@exclude}
    property Anchors;              {@exclude}
    property Canvas;               {@exclude}
    property PopupMenu;            {@exclude}
    property Align;                {@exclude}
    property TabStop default True; {@exclude}

    property OnDragDrop;           {@exclude}
    property OnDragOver;           {@exclude}

    property OnEnter;              {@exclude}
    property OnExit;               {@exclude}
    property OnKeyDown;            {@exclude}
    property OnKeyPress;           {@exclude}
    property OnKeyUp;              {@exclude}
    property OnCanResize;          {@exclude}
    property OnClick;              {@exclude}
    property OnConstrainedResize;  {@exclude}
    property OnDblClick;           {@exclude}
    property OnMouseDown;          {@exclude}
    property OnMouseMove;          {@exclude}
    property OnMouseUp;            {@exclude}
    property OnMouseWheel;         {@exclude}
    property OnMouseWheelDown;     {@exclude}
    property OnMouseWheelUp;       {@exclude}
    property OnResize;
  end;

// TWMFilterSampleGrabber declaration

//  TOnBuffer = procedure(Sender: TObject; SampleTime: Double; pBuffer: Pointer; BufferLen: Longint) of object;

  {@exclude}
  TWMSampleGrabber = class;

  { This class is designed make a snapshoot of Video or Audio Datas.
    WARNING: There is know problems with some DIVX movies, so use RGB32 Media Type
    instead of RBG24.}
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMSampleGrabber = class(TComponent, IWMFilter, ISampleGrabberCB)
  private
    FOnBuffer: TOnBuffer;
    FBaseFilter: IBaseFilter;
    FFilterGraph : TWMFilterGraph;
    FMediaType: TMediaType;
//    BMPInfo : PBitmapInfo;
    FCriticalSection: TCriticalSection;
    function GetFilter: IBaseFilter;
    function GetName: string;
    procedure NotifyFilter(operation: TFilterOperation; Param: integer = 0);
    procedure SetFilterGraph(AFilterGraph: TWMFilterGraph);
    function SampleCB(SampleTime: Double; pSample: IMediaSample): HResult; stdcall;
    function BufferCB(SampleTime: Double; pBuffer: PByte; BufferLen: longint): HResult; stdcall;
  protected
    {@exclude}
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    { ISampleGrabber Interface to control the SampleGrabber Filter.
      The FilterGraph must be active.}
    SampleGrabber: ISampleGrabber;
    { The Input Pin.
      The FilterGraph must be active.}
    InPutPin  : IPin;
    { The Output Pin.
      The FilterGraph must be active.}
    OutPutPin : IPin;
    { Constructor method. }
    constructor Create(AOwner: TComponent); override;
    { Destructor method. }
    destructor Destroy; override;
    { Configure the filter to cature the specified MediaType.
      This method disconnect the Input pin if connected.
      The FilterGraph must be active. }
    procedure UpdateMediaType;
    {@exclude}
    function QueryInterface(const IID: TGUID; out Obj): HResult; override; stdcall;
    { Configure the MediaType according to the Source MediaType to be compatible with the BMP format.
      if Source = nil then this method use the default value to set the resolution: 1..32.
      The MediaType is auto configured to RGB24.}
    procedure SetBMPCompatible(Source: PAMMediaType; SetDefault: cardinal);
    { This method read the buffer received in the OnBuffer event and paint the bitmap.}
    function GetBitmap(Bitmap: TBitmap; Buffer: Pointer; BufferLen: Integer): boolean; overload;
    function GetBitmap(Bitmap: TBitmap; Buffer: Pointer; BufferLen: Integer; Width, Height: Integer): boolean; overload;
    { This method read the current buffer from the Sample Grabber Filter and paint the bitmap.}
    function GetBitmap(Bitmap: TBitmap): boolean; overload;
    function GetBitmap(Bitmap: TBitmap; Width, Height: Integer): boolean; overload;
    { This method check if the Sample Grabber Filter is correctly registered on the system. }
    class function CheckFilter: boolean;
    property Filter: IBaseFilter read GetFilter;
  published
    { Receive the Buffer from the Sample Grabber Filter. }
    property OnBuffer: TOnBuffer read FOnBuffer write FOnBuffer;
    { The filter must connected to a TFilterGraph component.}
    property FilterGraph: TWMFilterGraph read FFilterGraph write SetFilterGraph;
    { The media type to capture. You can capture audio or video data. }
    property MediaType: TMediaType read FMediaType write FMediaType;
  end;

// TWMTrackBar
  TTrackBarDirection = (bdLeftToRight, bdRightToLeft, bdTopToBottom, bdBottomToTop);
  TMediaTimerEvent = procedure(Sender: TObject; CurrentPos, StopPos: Cardinal) of object;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMTrackBar = class(TGraphicControl, IWMEvent)
  private
    FFilterGraph: TWMFilterGraph;
    FMediaSeeking: IMediaSeeking;
    FWindowHandle: HWND;
    FInterval: Cardinal;
    FOnTimer: TMediaTimerEvent;
    FEnabled: Boolean;
    FMouseDown: Boolean;
    FMouseClickEnabled: Boolean;

    FMin: Integer;
    FMax: Integer;
    FPosition: Integer;
    FOnChange: TNotifyEvent;
    FBarBorderEnableColor: TColor;
    FBarBorderDisableColor: TColor;
    FBarBorderWidth: Integer;
    FBarEnable: TPicture;
    FBarDisable: TPicture;
    FBarProgress: TPicture;
    FRail: TPicture;
    FRailEndCenter: Boolean;
    FRailEndVisible: Boolean;
    FRailEndEnableColor: TColor;
    FRailEndDisableColor: TColor;
    FTransParent: Boolean;
    FDirection: TTrackBarDirection;
    FRailMousePos: Integer;
    FRailMouseGap: Integer;
    FRailXPos: Integer;
    FRailYPos: Integer;

    procedure UpdateTimer;
    procedure SetTimerEnabled(Value: Boolean);
    procedure SetInterval(Value: Cardinal);
    procedure SetOnTimer(Value: TMediaTimerEvent);
    procedure SetFilterGraph(AFilterGraph: TWMFilterGraph);
    procedure GraphControlEvent(Event: Longint; Param1, Param2: LONG_PTR);
    procedure MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
    procedure TimerWndProc(var Msg: TMessage);
    property TimerEnabled: Boolean read FEnabled write SetTimerEnabled;

    procedure PictureChanged(Sender: TObject);
    function AutoWidth: Integer;
    function AutoHeight: Integer;
    procedure AdjustAutoSize;

    procedure SetAutoSize(Value: Boolean); override;
    procedure SetMin(Value: Integer);
    procedure SetMax(Value: Integer);
    procedure SetPosition(Value: Integer);
    procedure SetTransParent(Value: Boolean);
    procedure SetDirection(Value: TTrackBarDirection);

    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
 protected
    { Protected declarations }
    function CanAutoSize(var NewWidth, NewHeight: Integer): Boolean; override;
    function GetPositionByPos(X, Y: Integer): Integer;

    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y:Integer); override;
    procedure Timer; dynamic;

    procedure DrawTick; virtual;
    procedure Paint; override;

    procedure SetBarBorderEnableColor(Value: TColor);
    procedure SetBarBorderDisableColor(Value: TColor);
    procedure SetBarBorderWidth(Value: Integer);
    procedure SetBarEnable(Value: TPicture);
    procedure SetBarDisable(Value: TPicture);
    procedure SetBarProgress(Value: TPicture);
    procedure SetRail(Value: TPicture);
    procedure SetRailEndCenter(Value: Boolean);
    procedure SetRailEndVisible(Value: Boolean);
    procedure SetRailEndEnableColor(Value: TColor);
    procedure SetRailEndDisableColor(Value: TColor);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Anchors;

    property FilterGraph: TWMFilterGraph read FFilterGraph Write SetFilterGraph;
    property TimerInterval: Cardinal read FInterval write SetInterval default 1000;
    property OnTimer: TMediaTimerEvent read FOnTimer write SetOnTimer;
    property Color;
    property TransParent: Boolean read FTransParent write SetTransParent;

    property AutoSize;
    property Min: Integer read FMin  write SetMin default 0;
    property Max: Integer read FMax  write SetMax default 10;
    property Position:Integer  read FPosition write SetPosition default 1;
    property OnChange:TNotifyEvent read FOnChange write FOnChange;
    property BarBorderEnableColor: TColor read FBarBorderEnableColor write SetBarBorderEnableColor;
    property BarBorderDisableColor: TColor read FBarBorderDisableColor write SetBarBorderDisableColor;
    property BarBorderWidth: Integer read FBarBorderWidth write SetBarBorderWidth;
    property BarEnable: TPicture read FBarEnable write SetBarEnable;
    property BarDisable: TPicture read FBarDisable write SetBarDisable;
    property BarProgress: TPicture read FBarProgress write SetBarProgress;
    property Rail: TPicture read FRail write SetRail;
    property RailEndCenter: Boolean read FRailEndCenter write SetRailEndCenter;
    property RailEndVisible: Boolean read FRailEndVisible write SetRailEndVisible;
    property RailEndEnableCeolor: TColor read FRailEndEnableColor write SetRailEndEnableColor;
    property RailEndDisableCeolor: TColor read FRailEndDisableColor write SetRailEndDisableColor;
    property Direction: TTrackBarDirection read FDirection write SetDirection;
    property MouseClickEnabled: Boolean read FMouseClickEnabled write FMouseClickEnabled;
    property Enabled;
    property Hint;
    property ParentShowHint;
    property ShowHint;
    property Visible;
    property DragCursor;
    property DragMode;
    property PopupMenu;
    property OnClick;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
  end;

  { @exclude }
  TWMVideoScreenEx2 = class;

// *****************************************************************************
//  TColorControl
// *****************************************************************************

  { Set and Get ColorControls from WMVideoScreenEx's OverlayMixer.
    This is Hardware based so your graphic card has to support it.
    Check WMVideoScreenEx's Capabilities if your card support a given
    colorcontrol.}
  TColorControl = class(TPersistent)
  private
    FBrightness : Integer;
    FContrast   : Integer;
    FHue        : Integer;
    FSaturation : Integer;
    FSharpness  : Integer;
    FGamma      : Integer;
    FUtilColor  : Boolean;
    FDefault    : TDDColorControl;
  protected
    { Protected declarations }
    { @exclude }
    FOwner : TWMVideoScreenEx2;
    { @exclude }
    Procedure SetBrightness(Value : Integer);
    { @exclude }
    Procedure SetContrast(Value : Integer);
    { @exclude }
    procedure SetHue(Value : Integer);
    { @exclude }
    procedure SetSaturation(Value : Integer);
    { @exclude }
    procedure SetSharpness(Value : Integer);
    { @exclude }
    procedure SetGamma(Value : Integer);
    { @exclude }
    procedure SetUtilColor(Value : Boolean);

    { @exclude }
    function GetBrightness : Integer;
    { @exclude }
    function GetContrast : Integer;
    { @exclude }
    function GetHue : Integer;
    { @exclude }
    function GetSaturation : Integer;
    { @exclude }
    function GetSharpness : Integer;
    { @exclude }
    function GetGamma : Integer;
    { @exclude }
    function GetUtilColor : Boolean;
    { @exclude }
    Procedure ReadDefault;
    { @exclude }
    procedure UpdateColorControls;
    { @exclude }
    procedure GetColorControls;
  public
    { Public declarations }
    { @exclude }
    constructor Create(AOwner: TWMVideoScreenEx2);  virtual;
    { Restore the colorcontrols to there (Default) values.
      Default is the value the colorcontrol hat, just after we initilized the overlay Mixer. }
    procedure RestoreDefault;
  published
    { The Brightness property defines the luminance intensity, in IRE units, multiplied by 100.
      The possible range is from 0 to 10,000 with a default of 750.}
    property Brightness : Integer read GetBrightness write SetBrightness;

    { The Contrast property defines the relative difference between higher and lower luminance values, in IRE units, multiplied by 100.
      The possible range is from 0 to 20,000 with a default value of 10,000. }
    property Contrast : Integer read GetContrast write SetContrast;

    { The Hue property defines the phase relationship, in degrees, of the chrominance components.
      The possible range is from -180 to 180, with a default of 0.}
    property Hue : Integer read GetHue write SetHue;

    { The Saturation property defines the color intensity, in IRE units, multiplied by 100.
      The possible range is 0 to 20,000, with a default value of 10,000.}
    property Saturation : Integer read GetSaturation write SetSaturation;

    { The Sharpness property defines the sharpness, in arbitrary units, of an image.
      The possible range is 0 to 10, with a default value of 5.}
    property Sharpness : Integer read GetSharpness write SetSharpness;

    { The Gamma property defines the amount, in gamma units, of gamma correction applied to the luminance values.
      The possible range is from 1 to 500, with a default of 1.}
    property Gamma : Integer read GetGamma write SetGamma;

    { The ColorEnable property defines whether color is utilized or not.
      Color is used if this property is 1. Color is not used if this property is 0. The default value is 1.}
    property ColorEnable : Boolean read GetUtilColor write SetUtilColor;
  end;

// *****************************************************************************
//  TWMVideoScreenEx2Caps
// *****************************************************************************

  { Check capability of WMVideoScreenEx. }
  TWMVideoScreenEx2Caps = class(TPersistent)
  protected
    { Protected declarations }
    Owner : TWMVideoScreenEx2;
    function GetCanOverlay : Boolean;
    function GetCanControlBrigtness : Boolean;
    function GetCanControlContrast : Boolean;
    function GetCanControlHue : Boolean;
    function GetCanControlSaturation : Boolean;
    function GetCanControlSharpness : Boolean;
    function GetCanControlGamma : Boolean;
    function GetCanControlUtilizedColor : Boolean;
  public
    { Public declarations }
    { @exclude }
    constructor Create(AOwner: TWMVideoScreenEx2);  virtual;
  published
    { if CanOverlayGraphics return true, you draw on WMVideoScreenEx's canvas and the
      graphic will bee ontop of the Video.}
    property CanOverlayGraphic : Boolean read GetCanOverlay;

    { Repport if you can control Brightness on the video overlay }
    property CanControlBrigtness : Boolean read GetCanControlBrigtness;
    { Repport if you can control Contrast on the video overlay }
    property CanControlContrast : Boolean read GetCanControlContrast;
    { Repport if you can control Hue on the video overlay }
    property CanControlHue : Boolean read GetCanControlHue;
    { Repport if you can control Saturation on the video overlay }
    property CanControlSaturation : Boolean read GetCanControlSaturation;
    { Repport if you can control Sharpness on the video overlay }
    property CanControlSharpness : Boolean read GetCanControlSharpness;
    { Repport if you can control Gamma on the video overlay }
    property CanControlGamma : Boolean read GetCanControlGamma;
    { Repport if you can control ColorEnabled on the video overlay }
    property CanControlColorEnabled : Boolean read GetCanControlUtilizedColor;
  end;

// *****************************************************************************
//  TOverlayCallback
// *****************************************************************************

  { @exclude }
  TOverlayCallback = class(TInterfacedObject, IDDrawExclModeVideoCallBack)
    AOwner : TObject;
    constructor Create(Owner : TObject); virtual;
    function OnUpdateOverlay(bBefore: BOOL; dwFlags: DWORD; bOldVisible: BOOL;
             var prcOldSrc, prcOldDest: TRECT; bNewVisible: BOOL; var prcNewSrc, prcNewDest: TRECT): HRESULT; stdcall;
    function OnUpdateColorKey(var pKey: TCOLORKEY; dwColor: DWORD): HRESULT; stdcall;
    function OnUpdateSize(dwWidth, dwHeight, dwARWidth, dwARHeight: DWORD): HRESULT; stdcall;
  end;

// *****************************************************************************
//  TWMVideoScreenEx2
// *****************************************************************************

  { @exclude }
  TRatioModes  = (rmStretched, rmLetterBox, rmCrop);

  { @exclude }
  TOverlayVisibleEvent = procedure (Sender: TObject; Visible : Boolean) of object;

  { @exclude }
  TCursorVisibleEvent = procedure (Sender: TObject; Visible : Boolean) of object;

  { A alternative to the regular Video Renderer (TVideoWindow), that give a easy way to overlay graphics
    onto your video in your application. }
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMVideoScreenEx2 = class(TCustomControl, IWMFilter, IWMEvent)
  private
    FVideoWindow       : IVideoWindow;
    FFilterGraph       : TWMFilterGraph;
    FBaseFilter        : IBaseFilter;
    FOverlayMixer      : IBaseFilter;
    FVideoRenderer     : IBaseFilter;
    FDDXM              : IDDrawExclModeVideo;
    FFullScreen        : Boolean;
    FTopMost           : Boolean;
    FColorKey          : TColor;
    FWindowStyle       : LongWord;
    FWindowStyleEx     : LongWord;
    FVideoRect         : TRect;
    FOnPaint           : TNotifyEvent;
    FOnColorKey        : TNotifyEvent;
    FOnCursorVisible   : TCursorVisibleEvent;
    FOnOverlay         : TOverlayVisibleEvent;
    FColorControl      : TColorControl;
    FCaps              : TWMVideoScreenEx2Caps;
    FZoom              : Integer;
    FAspectMode        : TRatioModes;
    FNoScreenSaver     : Boolean;
    FIdleCursor        : Integer;
    FMonitor           : TMonitor;
    FFullscreenControl : TForm;
    GraphWasUpdatet    : Boolean;
    FOldParent         : TWinControl;
    OverlayCallback    : TOverlayCallback;
    GraphBuildOK       : Boolean;
    FVideoWindowHandle : HWND;
    LMousePos          : TPoint;
    LCursorMov         : DWord;
    RememberCursor     : TCursor;
    IsHidden           : Bool;
    FOverlayVisible    : Boolean;
    OldDesktopColor    : Longint;
    OldDesktopPic      : String;
    FDesktopPlay       : Boolean;
    procedure NotifyFilter(Operation: TFilterOperation; Param: Integer = 0);
    procedure GraphControlEvent(Event: Longint; Param1, Param2: LONG_PTR);
    function GetName: string;
    procedure MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
    procedure SetFilterGraph(AFilterGraph: TWMFilterGraph);
    procedure SetTopMost(TopMost: boolean);
    procedure SetZoom(Value : Integer);
    function UpdateGraph : HResult;
    function GetVideoInfo : HResult;
    procedure SetAspectMode(Value : TRatioModes);
    procedure FullScreenCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure SetVideoZOrder;
  protected
    FIsVideoWindowOwner: Boolean;
    {@exclude}
    function GetFilter: IBaseFilter;
    {@exclude}
    procedure resize; override;
    {@exclude}
    procedure Loaded; override;
    {@exclude}
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    {@exclude}
    procedure WndProc(var Message: TMessage); override;
    {@exclude}
    procedure Paint; override;
    {@exclude}
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    {@exclude}
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    {@exclude}
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    {@exclude}
    procedure MyIdleHandler(Sender: TObject; var Done: Boolean);
    {@exclude}
    procedure RefreshVideoWindow;
  public
    { constructor method. }
    constructor Create(AOwner: TComponent); override;
    { destructor method. }
    destructor Destroy; override;

    {@exclude}
    function QueryInterface(const IID: TGUID; out Obj): HResult; override; stdcall;

    { Clear the graphic ontop of WMVideoScreenEx. }
    procedure ClearBack;

    { Use your Desktop as the Video renderer.
      The video will display as a "wallpaper" on your Desktop }
    procedure StartDesktopPlayback; overload;

    { Use your Desktop as the Video renderer.
      The video will display as a "wallpaper" on your Desktop on the
      specifyed monitor}
    procedure StartDesktopPlayBack(OnMonitor : TMonitor); overload;

    { Return to normal window playback from Fullscreen or Desktop mode. }
    procedure NormalPlayback;

    { Start playback in fullscreen }
    procedure StartFullScreen; overload;

    { Start playback in fullscreen on specifyed Monitor}
    procedure StartFullScreen(OnMonitor : TMonitor); overload;

    { repporting if you are currently playing in fullscreen. }
    property FullScreen: boolean read FFullScreen;

    { repporting if you are currently playing on the Desktop. }
    property DesktopPlayback : Boolean Read FDesktopPlay;
    { @inherited }
    property Canvas;

    { The Colorkey is the color that the Overlay Mixer Filter used by WMVideoScreenEx sees
      as transparent, when you draw ontop of the movie always set the canvas뭩 brush
      color to this color or set the style to bsclear.
      Note: The colors returned through this method vary depending on the current display mode.
      if the colors are 8-bit palettized, they will be bright system colors (such as magenta).
      if the display is in a true-color mode, they will be shades of black. }
    property ColorKey : TColor read FColorKey;

    { @link(TWMVideoScreenEx2Caps) }
    property Capabilities : TWMVideoScreenEx2Caps read FCaps;

    { Check this property to see if the overlay is visible when you draw on WMVideoScreenEx's
      canvas, if it is visible you should set your brush color to the same as the VideoColor and
      if not set your brush to the same color as WMVideoScreenEx color. }
    property OverlayVisible : Boolean read FOverlayVisible;
    property Filter: IBaseFilter read GetFilter;
    property IsVideoWindowOwner: Boolean read FIsVideoWindowOwner write FIsVideoWindowOwner;
  published
    { The AspectRatio property sets the aspect ratio correction mode for window resizing.
        rmSTRETCHED : No aspect ratio correction.
        rmLETTERBOX : Put the video in letterbox format. Paint background color in the
                      excess region  so the video is not distorted.
        rmCROP      : Crop the video to the correct aspect ratio. }
    property AspectRatio : TRatioModes read FAspectMode write SetAspectMode;

    { Set the amounts of milliseconds befor the cursor is hidden, if it is not moved.
      Setting the value to 0 will disable this feature. }
    property AutoHideCursor : Integer read FIdleCursor write FIdleCursor;

    { Specify a Zoom factor from 0 to 99 procent. }
    property DigitalZoom : Integer read FZoom write SetZoom;

    { The @link(TFilterGraph) component }
    property FilterGraph: TWMFilterGraph read FFilterGraph write SetFilterGraph;

    { Select if the VideoWindow it topmost or not. }
    property FullScreenTopMost: boolean read FTopMost write SetTopMost default false;

    { Event to tell the main application that the Colorkey has changed.
      Note: if you have controls placed ontop of your VideoWindow that need to act as
            transparent, set there color to the same as the Colorkey.}
    property OnColorKeyChanged: TNotifyEvent read FOnColorKey write FOnColorKey;

    { @link(TColorControl) }
    property ColorControl : TColorControl read FColorControl write FColorControl;

    { Setting this to true will prevent the screen to go into screensaver or powerdown. }
    property NoScreenSaver : Boolean read FNoScreenSaver write FNoScreenSaver;

    { This event accure when the Visible state of the overlay changes
      Note: Most used to hide the video in the player window when going to
            DesktopPlayback. }
    property OnOverlayVisible : TOverlayVisibleEvent read FOnOverlay write FOnOverlay;

    property OnPaint : TNotifyevent read FOnPaint Write FOnPaint;

    { This event accure when the cursor change from showing to hiding or from hiding to showing. }
    property OnCursorShowHide : TCursorVisibleEvent read FOnCursorVisible write FOnCursorVisible;

    property Color;                {@exclude}
    property Visible;              {@exclude}
    property ShowHint;             {@exclude}
    property Anchors;              {@exclude}
    property PopupMenu;            {@exclude}
    property Align;                {@exclude}
    property TabStop default True; {@exclude}
    property OnEnter;              {@exclude}
    property OnExit;               {@exclude}
    property OnKeyDown;            {@exclude}
    property OnKeyPress;           {@exclude}
    property OnKeyUp;              {@exclude}
    property OnCanResize;          {@exclude}
    property OnClick;              {@exclude}
    property OnConstrainedResize;  {@exclude}
    property OnDblClick;           {@exclude}
    property OnMouseDown;          {@exclude}
    property OnMouseMove;          {@exclude}
    property OnMouseUp;            {@exclude}
    property OnMouseWheel;         {@exclude}
    property OnMouseWheelDown;     {@exclude}
    property OnMouseWheelUp;       {@exclude}
    property OnResize;
  end;

// TVMRBitmap Class
type

  { vmrbDisable: Disable the alpha bitmap.
    vmrbSrcColorKey: Enable ColorKey.
    vmrbSrcRect: Indicates that the Dest property is valid and specifies
    a sub-rectangle of the original image to be blended. }

  TVMRBitmapOption = (
    vmrbDisable,
    vmrbSrcColorKey,
    vmrbSrcRect
  );
  TVMRBitmapOptions = set of TVMRBitmapOption;

  TVMRBitmap = class
  private
    FVideoScreen: TWMVideoScreen;
    FCanvas: TCanvas;
    FVMRALPHABITMAP: TVMR9ALPHABITMAP;
    FOptions: TVMRBitmapOptions;
    FBMPOld: HBITMAP;
    procedure SetOptions(Options: TVMRBitmapOptions);
    procedure ResetBitmap;
    procedure SetAlpha(const Value: Single);
    procedure SetColorKey(const Value: COLORREF);
    procedure SetDest(const Value: TVMR9NormalizedRect);
    procedure SetDestBottom(const Value: Single);
    procedure SetDestLeft(const Value: Single);
    procedure SetDestRight(const Value: Single);
    procedure SetDestTop(const Value: Single);
    procedure SetSource(const Value: TRect);
    function GetAlpha: Single;
    function GetColorKey: COLORREF;
    function GetDest: TVMR9NormalizedRect;
    function GetDestBottom: Single;
    function GetDestLeft: Single;
    function GetDestRight: Single;
    function GetDestTop: Single;
    function GetSource: TRect;
  public
    // Contructor, set the video Window where the bitmat must be paint.
    constructor Create(VideoScreen: TWMVideoScreen);
    // Cleanup
    destructor Destroy; override;
    // Load a Bitmap from a TBitmap class.
    procedure LoadBitmap(Bitmap: TBitmap);
    // Initialize with an empty bitmap.
    procedure LoadEmptyBitmap(Width, Height: Integer; PixelFormat: TPixelFormat; Color: TColor);
    // Draw the bitmap to the Video Window.
    procedure Draw;
    // Draw the bitmap on a particular position.
    procedure DrawTo(Left, Top, Right, Bottom, Alpha: Single; doUpdate: boolean = false);
    // update the video window with the current bitmap
    procedure Update;
    // Uses this property to draw on the internal bitmap.
    property Canvas: TCanvas read FCanvas write FCanvas;
    // Change Alpha Blending
    property Alpha: Single read GetAlpha write SetAlpha;
    // set the source rectangle
    property Source: TRect read GetSource write SetSource;
    // Destination Left
    property DestLeft   : Single read GetDestLeft write SetDestLeft;
    // Destination Top
    property DestTop    : Single read GetDestTop write SetDestTop;
    // Destination Right
    property DestRight  : Single read GetDestRight write SetDestRight;
    // Destination Bottom
    property DestBottom : Single read GetDestBottom write SetDestBottom;
    // Destination
    property Dest: TVMR9NormalizedRect read GetDest write SetDest;
    // Set the color key for transparency.
    property ColorKey: COLORREF read GetColorKey write SetColorKey;
    // VMR Bitmap Options.
    property Options: TVMRBitmapOptions read FOptions write SetOptions;
  end;

// TWMMixer
type
  MIXERCONTROLDETAILS_LISTTEXT = record
    dwParam1: DWORD;
    dwParam2: DWORD;
    szName: array [0..MIXER_LONG_NAME_CHARS - 1] of Char;
  end;

  MixerListTextArray = array [0..1000] of MIXERCONTROLDETAILS_LISTTEXT;

type
  TMixerTimerEvent = procedure(Sender: TObject) of object;
  TWMMixer = class;

  TMixerChange = procedure(Sender: TObject; MixerHandle: HMixer; ID: Integer) of object;
    {MixerHandle is handle of mixer, which sent this message.
     ID is ID of changed item (line or control).}

  TMixerControls = class(TObject)
  private
    FHeap: Pointer;
    FControls: TPointerList;
  protected
    function GetControl(Index: Integer): PMixerControl;
    function GetCount: Integer;
  public
    constructor Create(AMixer: TWMMixer; AMixerLine: TMixerLine);
    destructor Destroy; override;
    property Control[Index: Integer]: PMixerControl read GetControl; default;
    property Count: Integer read GetCount;
  end;

  TMixerConnection = class(TObject)
  private
    FMixer: TWMMixer;
    FMixerLine: TMixerLine;
    FControls: TMixerControls;
  public
    constructor Create(AMixer: TWMMixer; AMixerLine: TMixerLine);
    destructor Destroy; override;
    property Controls: TMixerControls read FControls;
    property MixerLine: TMixerLine read FMixerLine;
  end;

  TMixerConnections = class(TObject)
  private
    FMixer: TWMMixer;
    FConnections: TPointerList;
  protected
    procedure DoFreeItem(Value: Pointer);
    function GetConnection(Index: Integer): TMixerConnection;
    function GetCount: Integer;
  public
    constructor Create(AMixer: TWMMixer; AMixerLine: TMixerLine);
    destructor Destroy; override;
    property Connection[Index: Integer]: TMixerConnection read GetConnection; default;
    property Count: Integer read GetCount;
  end;

  TMixerDestination = class(TObject)
  private
    FMixer: TWMMixer;
    FMixerLine: TMixerLine;
    FControls: TMixerControls;
    FConnections: TMixerConnections;
  public
    constructor Create(AMixer: TWMMixer; AMixerLine: TMixerLine);
    destructor Destroy; override;
    property Connections: TMixerConnections read FConnections;
    property Controls: TMixerControls read FControls;
    property MixerLine: TMixerLine read FMixerLine;
  end;

  TMixerDestinations = class(TObject)
  private
    FDestinations: TPointerList;
  protected
    function GetDestination(Index: Integer): TMixerDestination;
    procedure DoFreeItem(Value: Pointer);
    function GetCount: Integer;
  public
    constructor Create(AMixer: TWMMixer);
    destructor Destroy; override;
    property Count: Integer read GetCount;
    property Destination[Index: Integer]: TMixerDestination read GetDestination; default;
  end;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMMixer = class(TComponent)
  private
    FWindowHandle: HWnd;

    FTimerHandle: HWND;
    FEnabled: Boolean;
    FInterval: Cardinal;
    FOnTimer: TMixerTimerEvent;

    FDestinations: TMixerDestinations;
    FMixersCount: Integer;
    FMixerHandle: HMixer;
    FMixerId: Integer;
    FMixerCaps: TMixerCaps;
    FDriverVersion: MMVERSION;
    FManufacturer: String;
    FProductId: Word;
    FNumberOfLine: Integer;
    FProductName: String;
    FOnLineChange: TMixerChange;
    FOnControlChange: TMixerChange;

    procedure UpdateTimer;
    procedure SetEnabled(Value: Boolean);
    procedure SetInterval(Value: Cardinal);
    procedure SetOnTimer(Value: TMixerTimerEvent);
    procedure TimerWndProc(var Msg: TMessage);
  protected
    procedure SetMixerId(Value: Integer);
    procedure MixerCallBack(var Msg: TMessage);
    procedure CloseMixer;
    procedure Timer; dynamic;
  published
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property TimerInterval: Cardinal read FInterval write SetInterval default 25;
    property OnTimer: TMixerTimerEvent read FOnTimer write SetOnTimer;
    property Enabled: Boolean read FEnabled write SetEnabled default True;

    property DriverVersion: MMVERSION read FDriverVersion;
    property ProductId: WORD read FProductId;
    property NumberOfLine: Integer read FNumberOfLine;
    property Manufacturer: String read FManufacturer;
    property ProductName: String read FProductName;
    property MixerId: Integer read FMixerId write SetMixerId;
      {Opened mixer - value must be in range 0..MixersCount-1
       If no mixer is opened this value is  -1}
    property OnLineChange:TMixerChange read FOnLineChange write FOnLineChange;
    property OnControlChange:TMixerChange read FOnControlChange write FOnControlChange;
  public
    function GetVolume(ADestination, AConnection: Integer;
                       var LeftVol, RightVol, Mute: Integer;
                       var Stereo, VolDisabled, MuteDisabled, MuteIsSelect: Boolean): Boolean;
      {This function return volume of selected Destination and Connection.
       ADestination must be from range 0..Destinations.Count-1
       AConnection must be in range 0..Destinations[ADestination].Connections.Count-1
       If you want to read master volume of some Destination, you have to
         set AConnection to -1.
       If LeftVol, RightVol or Mute is not supported by queried connection,
         it's return value will be -1.

       LeftVol and RightVol are in range 0..65536

       If Mute is non-zero then the connection is silent (or vice-versa - see MuteIsSelect parameter)
       If specified line is recording source then Mute specifies if programs will
         record from this connection (it is copy of "Select" Checkbox in
         standard Windows Volume Control program)
       Stereo is true, then this control is stereo.
       VolDisabled or MuteDisabled is True when you cannot apply settings to this
         control (but can read it).
       MuteIsSelect returns True is "mute" work here as select - opposite of mute.

       Return value of the function is True if no error has occured,
         otherwise it returns False.}
    function SetVolume(ADestination, AConnection: Integer;
                       LeftVol, RightVol, Mute: Integer): Boolean;
      {This function sets volume.
       If you set RightVol to -1 and connection is stereo then LeftVol will be
         copied to RightVol.
       If LeftVol or Mute is -1 then this value will not be set.
       Note that "Mute" can be "select" (which is reversed mute) - see function
         GetVolume, parameter MuteIsSelect.

       Return value is True if ADestination and AConnection are correct, otherwise False.}

    function GetPeak(ADestination, AConnection: Integer; var LeftPeak, RightPeak: Integer): Boolean;
    function GetMute(ADestination, AConnection: Integer; var Mute: Boolean): Boolean;
    function SetMute(ADestination, AConnection: Integer; Mute: Boolean): Boolean;

    property Destinations: TMixerDestinations read FDestinations;
      {Index must be in range 0..DestinationsCount-1}
    property MixerCaps: TMixerCaps read FMixerCaps;
    property MixerCount: Integer read FMixersCount;
      {Number of mixers present in system; mostly 1}
    property MixerHandle: HMixer read FMixerHandle;
      {Handle of opened mixer}
  end;

// TWMAudioIO
type
  TAudioCallbackType = (acWindow, acCallback);
  TFillBufferEvent = function (Buffer: PAnsiChar; var Size: Integer): Boolean of object;

  TAudioBuffer = class
  private
    FWaveHdr: PWaveHdr;
    FSize: Integer;
  public
    constructor Create(AWaveHdr: PWaveHdr; ASize: Integer);
    destructor Destroy; override;

    property WaveHdr: PWaveHdr read FWaveHdr;
    property Size: Integer read FSize;
  end;
  TAudioBufferQueue = TList<TAudioBuffer>;

  TWMAudioIO = class;

  TWMAudioInThread = class;
  TWMAudioIn = class;

  TWMAudioOutThread = class;
  TWMAudioOut = class;

  TCallBackAudioIn = class(TWinControl)
  private
    { Private declarations }
    FAudioIn: TWMAudioIn;

    procedure MMWimData(var Msg: TMessage); message MM_WIM_DATA;
    procedure MMWimOpen(var Msg: TMessage); message MM_WIM_OPEN;
    procedure MMWimClose(var Msg: TMessage); message MM_WIM_CLOSE;
  public
    constructor Create(AOwner: TComponent); override;

    property AudioIn: TWMAudioIn read FAudioIn write FAudioIn;
  end;

  TCallBackAudioOut = class(TWinControl)
  private
    { Private declarations }
    FAudioOut: TWMAudioOut;

    procedure MMWomDone(var Msg: TMessage); message MM_WOM_DONE;
    procedure MMWomOpen(var Msg: TMessage); message MM_WOM_OPEN;
    procedure MMWomClose(var Msg: TMessage); message MM_WOM_CLOSE;
  public
    constructor Create(AOwner: TComponent); override;

    property AudioOut: TWMAudioOut read FAudioOut write FAudioOut;
  end;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMAudioIO = class(TComponent)
  private
    FActive: Boolean;

    FBufferSize: Integer;
    FRequestedBufferSize: Integer;
    FNumBuffers: Integer;
    FPaused: Boolean;

    FWaveFmtEx: TWaveFormatExtensible;
    FOnOpen: TNotifyEvent;
    FOnClose: TNotifyEvent;
    FWaveDevice: DWord;
    FHandleWaveHeader	: array[0..AUDIO_IO_MAXBUFFERS - 1] of THANDLE;
    FWaveHdr: array[0..AUDIO_IO_MAXBUFFERS - 1] of PWAVEHDR;
    FWaveBuffer: array[0..AUDIO_IO_MAXBUFFERS - 1] of lpstr;
    FHandleWaveBuffer: array[0..AUDIO_IO_MAXBUFFERS - 1] of THANDLE;
    FBufferIndex: Integer;
    FContinueProcessing: Boolean; { Set to True to start False to abort
                                         after filled buffers are done }

    FErrorString: String;

    function GetSamplesPerSec: Integer;
    function GetChannels: Integer;

    procedure SetActive(Value: Boolean);
    procedure SetNumBuffers(Value: Integer);
    procedure SetBufferSize(Value: Integer);
    procedure SetSamplesPerSec(Value: Integer);
    procedure SetChannels(Value: Integer);
    procedure SetBits(Value: Word);
    procedure SetCallbackType(Value: TAudioCallbackType);

    procedure MakeWaveFmtConsistent;
  protected
    { Protected declarations }
    FCallbackType: TAudioCallbackType;
    FFilledBuffers: Integer;
    FQueuedBuffers: integer;
    FProcessedBuffers: Integer;

    function InitWaveHeaders: Boolean;
    function AllocPCMBuffers: Boolean;
    function FreePCMBuffers: Boolean;
    function AllocWaveHeaders: Boolean;
    procedure FreeWaveHeaders;

    function Setup: Boolean; virtual;
    function StartIt: Boolean; virtual;

    function QueueBuffer(AWaveHdr: PWaveHdr; ASize: Integer): Boolean; virtual;

    procedure CloseWaveDevice; virtual;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function Start: Boolean; virtual;
    function StopAtOnce: Boolean; virtual;
    function StopGracefully: Boolean; virtual;

    property WaveFmtEx: TWaveFormatExtensible read FWaveFmtEx;
    property ValidBitsPerSample: Word read FWaveFmtEx.Samples.wValidBitsPerSample;
    property ErrorString: String read FErrorString;
  published
    { Published declarations }
    property Active: Boolean read FActive write SetActive;
    property BufferSize: Integer read FBufferSize write SetBufferSize default 8192;
    property NumBuffers: Integer read FNumBuffers write SetNumBuffers default 4;
    property SamplesPerSec: Integer read GetSamplesPerSec write SetSamplesPerSec default 22055;
    property Channels: Integer read GetChannels write SetChannels default 2;
    property BitsPerSample: Word read FWaveFmtEx.Format.wBitsPerSample write SetBits default 16;
    property WaveDevice: Cardinal read FWaveDevice write FWaveDevice default WAVE_MAPPER;
    property CallbackType: TAudioCallbackType read FCallbackType write SetCallbackType default acWindow;
    property OnStart: TNotifyEvent read FOnOpen write FOnOpen;
    property OnStop: TNotifyEvent read FOnClose write FOnClose;
  end;

  TWMAudioInThread = class(TThread)
  private
    FAudioIn: TWMAudioIn;
    FAudioBufferLock: TCriticalSection;
    FAudioBufferQueue: TAudioBufferQueue;

    procedure DoProcess;
  protected
    procedure Execute; override;
  public
    constructor Create(AAudioIn: TWMAudioIn); virtual;
    destructor Destroy; override;

    procedure Add(AWaveHdr: PWaveHdr);
    procedure Clear;
  end;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMAudioIn = class(TWMAudioIO)
  private
    { Private declarations }
    FWaveHandle: HWAVEIN; { Waveform output handle }

    FCallBackAudioIn: TCallBackAudioIn;
    FBufferThread: TWMAudioInThread;
    FOnBufferFilled: TFillBufferEvent;

    function ProcessBuffer(AWaveHdr: PWaveHdr; ASize: Integer): Boolean;
  protected
    function Setup: Boolean; override;
    function StartIt: Boolean; override;
    function QueueBuffer(AWaveHdr: PWaveHdr; ASize: Integer): Boolean; override;

    procedure CloseWaveDevice; override;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function StopAtOnce: Boolean; override;

    function ElapsedTime: Real;
  published
    { Published declarations }
    property BufferThread: TWMAudioInThread read FBufferThread;
    property OnBufferFilled: TFillBufferEvent read FOnBufferFilled write FOnBufferFilled;
  end;

  TWMAudioOutThread = class(TThread)
  private
    FAudioOut: TWMAudioOut;
    FAudioBufferLock: TCriticalSection;
    FAudioBufferQueue: TAudioBufferQueue;

    procedure DoProcess;
  protected
    procedure Execute; override;
  public
    constructor Create(AAudioOut: TWMAudioOut); virtual;
    destructor Destroy; override;

    procedure Add(AWaveHdr: PWaveHdr);
    procedure Clear;
  end;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMAudioOut = class(TWMAudioIO)
  private
    { Private declarations }
    FWaveHandle: HWAVEOUT; { Waveform output handle }

    FPaused: Boolean;
    FCallBackAudioOut: TCallBackAudioOut;
    FBufferThread: TWMAudioOutThread;
    FOnFillBuffer: TFillBufferEvent;

//    function ReadBuffer(Index, Size: Integer): Boolean; virtual;
    function ReadBuffer(AWaveHdr: PWaveHdr; ASize: Integer): Boolean; virtual;
    procedure SetPaused(Value: Boolean);
    procedure CloseWaveDevice; virtual;
  protected
    function Setup: Boolean; override;
    function StartIt: Boolean; override;
    function QueueBuffer(AWaveHdr: PWaveHdr; ASize: Integer): Boolean; override;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function StopAtOnce: Boolean; override;

    function ElapsedTime: Real;
  published
    { Published declarations }
    property BufferThread: TWMAudioOutThread read FBufferThread;
    property Paused: Boolean read FPaused write SetPaused default False;
    property OnFillBuffer: TFillBufferEvent read FOnFillBuffer write FOnFillBuffer;
  end;

type
  TVUMeterStyle = (vusVertical, vusHorizontal);
  TVUMeterDirection = (vudRightDown, vudLeftUp);

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMVUMeter = class(TCustomControl)
  private
    { Private-Deklarationen }
    FBevelStyle: TPanelBevel;
    FBevelWidth: Byte;

    FGreens: Integer;
    FYellows: Integer;
    FReds: Integer;
    FOvers: Integer;
    FGreensMax: Integer;
    FYellowMax: Integer;
    FRedMax: Integer;
    FOverMax: Integer;
    FMaxPosition: Integer;

    FColor: array [1..4, False..True] of TColor;

    FShowJustOne: Boolean;
    FSepEqual: Boolean;
    FSepMode: Boolean;
    FSepWidth: Integer;
    FSepColor: TColor;
    FStyle: TVUMeterStyle;
    FDirection: TVUMeterDirection;
    FPosition: Integer;

    FMaxDelayDisplay: Boolean;
    FMaxDelayInterval: Word;
    FMaxDelayPosition: Integer;
    FMaxDelayPreTick: Integer;
    FMaxDelaySumTick: Integer;
    FMaxDelayPaintOn: Boolean;

    FBmp: TBitmap;

    FLevels: Variant;
    FCurrent: Integer;

    FValue: Single;

    function GetMaxPosition: Integer;

    procedure SetBevelStyle(Value: TPanelBevel);
    procedure SetBevelWidth(Value: Byte);

    procedure SetGreenColor(Value: TColor);
    procedure SetGreenMax(Value: Integer);
    procedure SetGreens(Value: Integer);
    procedure SetGreenBack(Value: TColor);

    procedure SetYellowColor(Value: TColor);
    procedure SetYellowMax(Value: Integer);
    procedure SetYellows(Value: Integer);
    procedure SetYellowBack(Value: TColor);

    procedure SetRedColor(Value: TColor);
    procedure SetRedMax(Value: Integer);
    procedure SetReds(Value: Integer);
    procedure SetRedBack(Value: TColor);

    procedure SetOverColor(Value: TColor);
    procedure SetOverMax(Value: Integer);
    procedure SetOvers(Value: Integer);
    procedure SetOverBack(Value: TColor);

    procedure SetShowJustOne(Value: Boolean);
    procedure SetSepEqual(Value: Boolean);
    procedure SetSepMode(Value: Boolean);
    procedure SetSepWidth(Value: Integer);
    procedure SetSepColor(Value: TColor);
    procedure SetStyle(Value: TVUMeterStyle);
    procedure SetDirection(Value: TVUMeterDirection);
    procedure SetPosition(Value: Integer);

    procedure SetMaxDelayDisplay(Value: Boolean);
    procedure SetMaxDelayInterval(Value: Word);

    procedure SetLevels;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected-Deklarationen }
    procedure Paint; override;
    function KompX(X: Integer): Integer;
    function KompY(Y: Integer): Integer;
    function GetLPos(Value: Integer): Integer;
    function GetMaxLPos(Value: Integer): Integer;
  public
    { Public-Deklarationen }
    constructor Create(AOwner : Tcomponent); override;
    destructor Destroy; override;

    procedure SetValue(Value: Single; MaxToo: Boolean = False);

    property Value: Single read FValue;
    property MaxPosition: Integer read GetMaxPosition;
    property MaxDelayPosition: Integer read FMaxDelayPosition;
  published
    { Published-Deklarationen }
    property Anchors;
    property DragCursor;
    property DragMode;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property Visible;

    property BevelStyle: TPanelBevel read FBevelStyle write SetBevelStyle;
    property BevelWidth: Byte read FBevelWidth write SetBevelWidth;

    property GreenColor: TColor read FColor[1,true] write SetGreenColor;
    property Greens: Integer read FGreens write SetGreens;
    property GreenMax: Integer read FGreensMax write SetGreenMax;
    property GreenBack: TColor read FColor[1,false] write SetGreenBack;

    property YellowColor: TColor read FColor[2,true] write SetYellowColor;
    property Yellows: Integer read FYellows write SetYellows;
    property YellowMax: Integer read FYellowMax write SetYellowMax;
    property YellowBack: TColor read FColor[2,false] write SetYellowBack;

    property RedColor : TColor read FColor[3,true] write SetRedColor;
    property Reds: Integer read FReds write SetReds;
    property RedMax: Integer read FRedMax write SetRedMax;
    property RedBack: TColor read FColor[3,false] write SetRedBack;

    property OverColor : TColor read FColor[4,true] write SetOverColor;
    property Overs: Integer read FOvers write SetOvers;
    property OverMax: Integer read FOverMax write SetOverMax;
    property OverBack: TColor read FColor[4,false] write SetOverBack;

    property ShowJustOne: Boolean read FShowJustOne write SetShowJustOne;
    property SepEqual: Boolean read FSepEqual write SetSepEqual;
    property SepMode: Boolean read FSepMode write SetSepMode;
    property SepWidth: Integer read FSepWidth write SetSepWidth;
    property SepColor: TColor read FSepColor write SetSepColor;
    property Style: TVUMeterStyle read FStyle write SetStyle;
    property Direction: TVUMeterDirection read FDirection write SetDirection;
    property Position: Integer read FPosition write SetPosition;

    property MaxDelayDisplay: Boolean read FMaxDelayDisplay write SetMaxDelayDisplay;
    property MaxDelayInterval: Word read FMaxDelayInterval write SetMaxDelayInterval;
  end;

// TWMImageButton
const
  CM_IMAGEBUTTONPRESSED = CM_BASE + 2001;

type
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}

  TWMImageButton = class;

  TWMImageButtonActionLink = class(TControlActionLink)
  protected
    FClient: TWMImageButton;
    procedure AssignClient(AClient: TObject); override;
    function IsCaptionLinked: Boolean; override;
    function IsCheckedLinked: Boolean; override;
    function IsGroupIndexLinked: Boolean; override;
    procedure SetCaption(const Value: string); override;
    procedure SetGroupIndex(Value: Integer); override;
    procedure SetChecked(Value: Boolean); override;
  public
    constructor Create(AClient: TObject); override;
  end;

  TWMImageButton = class(TCustomControl)
  private
    FPicture: TPicture;
    FEnableBitmap, FDisableBitmap, FDownBitmap, FOverBitmap: TPicture;
    FEnableTextColor, FDisableTextColor, FDownTextColor, FOverTextColor: TColor;
    FStretch: Boolean;
    FCenter: Boolean;
    FTransparent: Boolean;
    FProportional: Boolean;
    FDrawing: Boolean;
    FAllowAllUp: Boolean;
    FDown: Boolean;
    FGroupIndex:integer;
    FPushed: Boolean;
    FOvered: Boolean;
    FMouseInControl: Boolean;
    FDragging: Boolean;

    FShowCaption: Boolean;

    FWndProcInstance: Pointer;
    FDefProc: Pointer;
    FParentForm: TCustomForm;

    FActive: Boolean;
    FCancel: Boolean;
    FDefault: Boolean;
    FModalResult: TModalResult;

    FFocusedRectColor: TColor;
    FFocusedRectVisible: Boolean;

    FClicksDisabled: Boolean;
    FClicked: Boolean;
    FClickAllowed: Boolean;

    procedure PictureChanged(Sender: TObject);
    procedure EnableBitmapChanged(Sender: TObject);
    procedure DownBitmapChanged(Sender: TObject);
    procedure OverBitmapChanged(Sender: TObject);
    procedure DisableBitmapChanged(Sender: TObject);
    procedure UpdateExclusive;
    procedure SetCenter(Value: Boolean);
    procedure SetPicture(Value: TPicture);

    procedure SetEnableBitmap(Value: TPicture);
    procedure SetDisableBitmap(Value: TPicture);
    procedure SetOverBitmap(Value: TPicture);
    procedure SetDownBitmap(Value: TPicture);

    procedure SetEnableTextColor(Value: TColor);
    procedure SetDisableTextColor(Value: TColor);
    procedure SetOverTextColor(Value: TColor);
    procedure SetDownTextColor(Value: TColor);

    procedure SetStretch(Value: Boolean);
    procedure SetTransparent(Value: Boolean);
    procedure SetProportional(Value: Boolean);
    procedure SetAllowAllUp(Value: Boolean);
    procedure SetDown(Value: Boolean);
    procedure SetPushed(Value: Boolean);
    procedure SetOvered(Value: Boolean);
    procedure SetGroupIndex(Value: Integer);

    procedure SetShowCaption(Value: Boolean);
    procedure SetFocusedRectColor(Value: TColor);
    procedure SetFocusedRectVisible(Value: Boolean);
    procedure SetDefault(Value: Boolean);

    procedure ParentFormWndProc(var Message: TMessage);
    procedure UpdateTracking;
    procedure WMLButtonDblClk(var Message: TWMLButtonDblClk); message WM_LBUTTONDBLCLK;
    procedure CMMouseEnter(var Msg: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
    procedure CMButtonPressed(var Message: TMessage); message CM_IMAGEBUTTONPRESSED;
    procedure CMDialogKey(var Message: TCMDialogKey); message CM_DIALOGKEY;
    procedure CMDialogChar(var Message: TCMDialogChar); message CM_DIALOGCHAR;
    procedure CMFocusChanged(var Message: TCMFocusChanged); message CM_FOCUSCHANGED;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMTextChanged(var Message: TMessage); message CM_TEXTCHANGED;
    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;

    procedure CMExit(var Message: TCMExit); message CM_EXIT;
  protected
    procedure Loaded; override;
    function CanAutoSize(var NewWidth, NewHeight: Integer): Boolean; override;
    function DestRect: TRect;
    function DoPaletteChange: Boolean;
    function GetPalette: HPALETTE; override;
    procedure Paint; override;

    procedure ActionChange(Sender: TObject; CheckDefaults: Boolean); override;
    function GetActionLinkClass: TControlActionLinkClass; override;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure SetAutoSize(Value: Boolean); override;

    procedure WndProc(var Message: TMessage); override;

    property ClicksDisabled: Boolean read FClicksDisabled write FClicksDisabled;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure CreateWnd; override;
    procedure Click; override;

    property Canvas;
    property Overed: Boolean read FOvered write SetOvered;
    property Pushed: Boolean read FPushed write SetPushed;
  published
    property Picture: TPicture read FPicture write SetPicture;
    property Action;
    property Align;
    property Anchors;
    property AutoSize;
    property Center: Boolean read FCenter write SetCenter default False;
    property DragCursor;
    property DragMode;
    property Enabled;
    property ParentShowHint;
    property EnableBitmap: TPicture read FEnableBitmap write SetEnableBitmap;
    property DisableBitmap: TPicture read FDisableBitmap write SetDisableBitmap;
    property DownBitmap: TPicture read FDownBitmap write SetDownBitmap;
    property OverBitmap: TPicture read FOverBitmap write SetOverBitmap;

    property EnableTextColor: TColor read FEnableTextColor write SetEnableTextColor;
    property DisableTextColor: TColor read FDisableTextColor write SetDisableTextColor;
    property DownTextColor: TColor read FDownTextColor write SetDownTextColor;
    property OverTextColor: TColor read FOverTextColor write SetOverTextColor;

    property PopupMenu;
    property Proportional: Boolean read FProportional write SetProportional default false;
    property ShowHint;
    property Stretch: Boolean read FStretch write SetStretch default False;
    property Transparent: Boolean read FTransparent write SetTransparent default False;

    property GroupIndex: Integer read FGroupIndex write SetGroupIndex default 0;
    property AllowAllUp: Boolean read FAllowAllUp write SetAllowAllUp default False;
    property Down: Boolean read FDown write SetDown default False;
    property ParentFont;
    property Font;
    property Caption;
    property ShowCaption: Boolean read FShowCaption write SetShowCaption default False;

    property FocusedRectColor: TColor read FFocusedRectColor write SetFocusedRectColor;
    property FocusedVisible: Boolean read FFocusedRectVisible write SetFocusedRectVisible;

    property Cancel: Boolean read FCancel write FCancel default False;
    property Default: Boolean read FDefault write SetDefault default False;
    property ModalResult: TModalResult read FModalResult write FModalResult default 0;

    property TabOrder;
    property TabStop;
    property Visible;

    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnStartDrag;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
  end;

// TWMImageSpeedButton
const
  CM_IMAGESPEEDBUTTONPRESSED = CM_BASE + 2002;

type
  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}

  TWMImageSpeedButton = class;

  TWMImageSpeedButtonActionLink = class(TControlActionLink)
  protected
    FClient: TWMImageSpeedButton;
    procedure AssignClient(AClient: TObject); override;
    function IsCaptionLinked: Boolean; override;
    function IsCheckedLinked: Boolean; override;
    function IsGroupIndexLinked: Boolean; override;
    procedure SetCaption(const Value: string); override;
    procedure SetGroupIndex(Value: Integer); override;
    procedure SetChecked(Value: Boolean); override;
  public
    constructor Create(AClient: TObject); override;
  end;

  TWMImageSpeedButton = class(TGraphicControl)
  private
    FPicture: TPicture;
    FEnableBitmap, FDisableBitmap, FDownBitmap, FOverBitmap: TPicture;
    FEnableTextColor, FDisableTextColor, FDownTextColor, FOverTextColor: TColor;
    FStretch: Boolean;
    FCenter: Boolean;
    FTransparent: Boolean;
    FProportional: Boolean;
    FDrawing: Boolean;
    FAllowAllUp: Boolean;
    FDown: Boolean;
    FGroupIndex:integer;
    FPushed: Boolean;
    FOvered: Boolean;
    FMouseInControl: Boolean;
    FDragging: Boolean;

    FShowCaption: Boolean;

//    FKeyboardHook: HHook; {this intercepts keyboard input}
//--- 2014.04.01
//    FOnClick: TNotifyEvent;
//---

    FClicked: Boolean;

    function GetCanvas: TCanvas;

    procedure PictureChanged(Sender: TObject);

    procedure EnableBitmapChanged(Sender: TObject);
    procedure DownBitmapChanged(Sender: TObject);
    procedure OverBitmapChanged(Sender: TObject);
    procedure DisableBitmapChanged(Sender: TObject);

    procedure SetEnableTextColor(Value: TColor);
    procedure SetDisableTextColor(Value: TColor);
    procedure SetOverTextColor(Value: TColor);
    procedure SetDownTextColor(Value: TColor);

    procedure UpdateExclusive;
    procedure SetCenter(Value: Boolean);
    procedure SetPicture(Value: TPicture);
    procedure SetEnableBitmap(Value: TPicture);
    procedure SetDisableBitmap(Value: TPicture);
    procedure SetOverBitmap(Value: TPicture);
    procedure SetDownBitmap(Value: TPicture);
    procedure SetStretch(Value: Boolean);
    procedure SetTransparent(Value: Boolean);
    procedure SetProportional(Value: Boolean);
    procedure SetAllowAllUp(Value: Boolean);
    procedure SetDown(Value: Boolean);
    procedure SetPushed(Value: Boolean);
    procedure SetOvered(Value: Boolean);
    procedure SetGroupIndex(Value: Integer);

    procedure SetShowCaption(Value: Boolean);

//    procedure AllocBitmap;
    procedure UpdateTracking;
    procedure WMLButtonDblClk(var Message: TWMLButtonDblClk); message WM_LBUTTONDBLCLK;
    procedure CMMouseEnter(var Msg: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
    procedure CMButtonPressed(var Message: TMessage); message CM_IMAGESPEEDBUTTONPRESSED;
    procedure CMDialogChar(var Message: TCMDialogChar); message CM_DIALOGCHAR;
    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMTextChanged(var Message: TMessage); message CM_TEXTCHANGED;
    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;
  protected
    procedure Loaded; override;
    function CanAutoSize(var NewWidth, NewHeight: Integer): Boolean; override;
    function DestRect: TRect;
    function DoPaletteChange: Boolean;
    function GetPalette: HPALETTE; override;
    procedure Paint; override;

    procedure ActionChange(Sender: TObject; CheckDefaults: Boolean); override;
    function GetActionLinkClass: TControlActionLinkClass; override;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure SetAutoSize(Value: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
//---2014.04.01
    procedure Click; override;
//    procedure Click;
//---
    property Canvas: TCanvas read GetCanvas;
    property Overed: Boolean read FOvered write SetOvered;
    property Pushed: Boolean read FPushed write SetPushed;
  published
    property Action;
    property Align;
    property Anchors;
    property AutoSize;
    property Center: Boolean read FCenter write SetCenter default False;
    property DragCursor;
    property DragMode;
    property Enabled;
    property ParentShowHint;

    property EnableBitmap: TPicture read FEnableBitmap write SetEnableBitmap;
    property DisableBitmap: TPicture read FDisableBitmap write SetDisableBitmap;
    property DownBitmap: TPicture read FDownBitmap write SetDownBitmap;
    property OverBitmap: TPicture read FOverBitmap write SetOverBitmap;

    property EnableTextColor: TColor read FEnableTextColor write SetEnableTextColor;
    property DisableTextColor: TColor read FDisableTextColor write SetDisableTextColor;
    property DownTextColor: TColor read FDownTextColor write SetDownTextColor;
    property OverTextColor: TColor read FOverTextColor write SetOverTextColor;

    property Picture: TPicture read FPicture write SetPicture;
    property PopupMenu;
    property Proportional: Boolean read FProportional write SetProportional default false;
    property ShowHint;
    property Stretch: Boolean read FStretch write SetStretch default False;
    property Transparent: Boolean read FTransparent write SetTransparent default False;

    property GroupIndex: Integer read FGroupIndex write SetGroupIndex default 0;
    property AllowAllUp: Boolean read FAllowAllUp write SetAllowAllUp default False;
    property Down: Boolean read FDown write SetDown default False;
    property ParentFont;
    property Font;
    property Caption;
    property ShowCaption: Boolean read FShowCaption write SetShowCaption default False;

    property Visible;

    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnStartDrag;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
  end;

type
  TColorScheme = (csCustom, csDesert, csGrass, csSilver, csSky, csRose, csSun);
  TVolumeProgressBarOrientation = (vpbHrizontal, vpbVertical);
  TVolumeProgressBarTimerEvent = procedure(Sender: TObject; Volume: Cardinal) of object;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMVolumeProgressBar = class(TGraphicControl, IWMEvent)
  private
    FColorBorder: TColor;
    FBackColorFace: TColor;
    FBackColorGrad: TColor;
    FForeColorFace: TColor;
    FForeColorGrad: TColor;
    FColorcheme: TColorScheme;
    FPosition: Integer;
    FMin: Integer;
    FMax: Integer;
    FStep: Integer;
    FOrientation: TVolumeProgressBarOrientation;

    FFilterGraph: TWMFilterGraph;
    FBasicAudio: IBasicAudio;
    FWindowHandle: HWND;
    FHandle: HWND;
    FInterval: Cardinal;
    FOnTimer: TVolumeProgressBarTimerEvent;
    FTimerEnabled: Boolean;

    procedure SeTColors(Index: Integer; Value: TColor);
    procedure SetPosition(Value: Integer);
    procedure SetMin(Value: Integer);
    procedure SetMax(Value: Integer);
    procedure SetStep(Value: Integer);
    procedure SeTColorScheme(Value: TColorScheme);
    procedure SetOrientation(Value: TVolumeProgressBarOrientation);
    procedure GradientFillRect(Canvas: TCanvas; Rect: TRect;
                StarTColor, EndColor: TColor);

    procedure UpdateTimer;
    procedure SetTimerEnabled(Value: Boolean);
    procedure SetInterval(Value: Cardinal);
    procedure SetOnTimer(Value: TVolumeProgressBarTimerEvent);
    procedure SetFilterGraph(AFilterGraph: TWMFilterGraph);
    procedure GraphControlEvent(Event: Longint; Param1, Param2: LONG_PTR);
    procedure MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
    procedure TimerWndProc(var Message: TMessage);
    procedure AudioCallBack(var Message: TMessage);export;
  protected
    procedure Paint; override;

    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure Timer; dynamic;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure StepIt;
    property TimerEnabled: Boolean read FTimerEnabled write SetTimerEnabled;
  published
    property ColorBorder: TColor index 0 read FColorBorder write SeTColors;
    property BackColorFace: TColor index 10 read FBackColorFace write SeTColors;
    property BackColorGrad: TColor index 11 read FBackColorGrad write SeTColors;
    property ForeColorFace: TColor index 20 read FForeColorFace write SeTColors;
    property ForeColorGrad: TColor index 21 read FForeColorGrad write SeTColors;
    property ColorScheme: TColorScheme read FColorcheme write SeTColorScheme;
    property Max: Integer read FMax write SetMax;
    property Min: Integer read FMin write SetMin;
    property Position: Integer read FPosition write SetPosition;
    property Step: Integer read FStep write SetStep;
    property Orientation: TVolumeProgressBarOrientation read FOrientation write SetOrientation;

    property FilterGraph: TWMFilterGraph read FFilterGraph Write SetFilterGraph;
    property TimerInterval: Cardinal read FInterval write SetInterval default 1000;
    property OnTimer: TVolumeProgressBarTimerEvent read FOnTimer write SetOnTimer;

    property Align;
    property Anchors;
    property Constraints;
    property Cursor;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property HelpContext;
    property HelpKeyword;
    property Hint;
    property ShowHint;
    property OnContextPopup;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDock;
    property OnEndDrag;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnStartDock;
    property OnStartDrag;
    property PopupMenu;
    property OnClick;
  end;

implementation

uses Variants, ComObj, Types;

const
  CLSID_FilterGraphCallback: TGUID = '{C7CAA944-C191-4AB1-ABA7-D8B40EF4D5B2}';

// Global function
function EqualGUID(G1, G2: TGUID): Boolean;
var
	I: Integer;
begin
	Result := False;
	I := 0;
	while I < 8 do
  begin
		if G1.D4[I] <> G2.D4[I] then exit;
		Inc(I);
	end;
	if G1.D1 <> G2.D1 then exit;
	if G1.D2 <> G2.D2 then exit;
	if G1.D3 <> G2.D3 then exit;
	Result := True;
end;

{function CreateClassList(IID: TGuid; ObjList: TObjectList; NameList: TStrings = nil): Integer;
var
	DevEnum: ICreateDevEnum;

	ClassEnum: IEnumMoniker;
	Moniker: IMoniker;
	Fetched: Longint;

	PropBag: IPropertyBag;
	FriendlyName: OleVariant;
begin
  Result := 0;
  if Failed(CoCreateInstance(CLSID_SystemDeviceEnum, nil, CLSCTX_INPROC_SERVER,
                             IID_ICreateDevEnum, DevEnum)) then
  begin
		DevEnum := nil;
		raise EAbort.Create('CreateClassList: Failed to create system device enum!');
	end;

  if DevEnum.CreateClassEnumerator(IID, ClassEnum, 0) = S_OK then
  begin
    while ClassEnum.Next(1, Moniker, @Fetched) = S_OK do
    begin
  		Moniker.BindToStorage( nil, nil, IID_IPropertyBag, PropBag);
		  PropBag.Read('FriendlyName', FriendlyName, nil);
		  if NameList <> nil then	NameList.Add(FriendlyName);
		  if ObjList <> nil then ObjList.Add(TDeviceInfo.Create(FriendlyName, Moniker));
		  Inc(Result);
 		  PropBag := nil;
		  Moniker := nil;
	  end;
  end;

	ClassEnum := nil;
	DevEnum := nil;
end; }

// TWMFilterGraph
constructor TWMFilterGraph.Create(AOwner: TComponent);
begin
	inherited Create(AOwner);
  FHandle := AllocateHWnd(WndProc);
  FVolume := 10000;
  FBalance := 0;
  FRate := 1.0;
  FLinearVolume := True;
end;

destructor TWMFilterGraph.Destroy;
begin
  SetActive(False);
  DeallocateHWnd(FHandle);
	inherited Destroy;
end;

procedure TWMFilterGraph.Initialize;
var
  obj: IObjectWithSite;
  fgcb: IAMFilterGraphCallback;
  gbcb: IAMGraphBuilderCallback;
const
  IID_IObjectWithSite: TGuid = '{FC4801A3-2BA9-11CF-A229-00AA003D7352}';
begin
//  CoInitializeEx(nil, COINIT_APARTMENTTHREADED);
  case FMode of
    fgmNormal:
      begin
        if Failed(CoCreateInstance(CLSID_FilterGraph, nil, CLSCTX_INPROC_SERVER,
                                   IID_IFilterGraph2, FFilterGraph)) then
        begin
          FFilterGraph := nil;
          raise EAbort.Create('Initialize: Failed to create filter graph!');
        end;
      end;
    fgmCapture:
      begin
        if Failed(CoCreateInstance(CLSID_CaptureGraphBuilder2, nil, CLSCTX_INPROC_SERVER,
                                   IID_ICaptureGraphBuilder2, FCaptureGraph)) then
        begin
          FCaptureGraph := nil;
          raise EAbort.Create('Initialize: Failed to create capture graph!');
        end;
        if Failed(CoCreateInstance(CLSID_FilterGraph, nil, CLSCTX_INPROC_SERVER,
                                   IID_IFilterGraph2, FFilterGraph)) then
        begin
          FFilterGraph := nil;
          raise EAbort.Create('Initialize: Failed to create filter graph!');
        end;
        FCaptureGraph.SetFilterGraph(FFilterGraph);
      end;
    fgmDVD:
      begin
        if Failed(CoCreateInstance(CLSID_DvdGraphBuilder, nil, CLSCTX_INPROC_SERVER,
                                   IID_IDvdGraphBuilder, FDVDGraph)) then
        begin
          FDVDGraph := nil;
          raise EAbort.Create('Initialize: Failed to create dvd filter graph!');
        end;
        FDVDGraph.GetFilterGraph(IGraphBuilder(FFilterGraph));
      end;
    fgmRenderEngine: ;//FFilterGraph := nil;
  end;
  FActive := True;

  // Events
  if Succeeded(QueryInterface(IMediaEventEx, FMediaEventEx)) then
  begin
    FMediaEventEx.SetNotifyFlags(0);
  	FMediaEventEx.SetNotifyWindow(FHandle, WM_FILTERGRAPHNOTIFY, NativeInt(FMediaEventEx)); //ULONG(FMediaEventEx));//WM_FILTERGRAPHINSTANCE);
  end;

  // Callbacks
  if Succeeded(QueryInterface(IID_IObjectWithSite, obj)) then
  begin
    QueryInterface(IID_IAMGraphBuilderCallback,gbcb);
    if Assigned(gbcb) then
    begin
      obj.SetSite(gbcb);
      gbcb := nil;
    end;
    QueryInterface(IID_IAMFilterGraphCallback,fgcb);
    if Assigned(fgcb) then
    begin
      obj.SetSite(fgcb);
      fgcb := nil;
    end;
    obj := nil;
  end;

  // Remote Object Table
  GraphEdit := FGraphEdit; // Add the Filter Graph to the ROT if needed.
  // Log File
  SetLogFile(FLogFileName);
  // Load Filters
  AddAllFilters;
  // Notify Controlers
  if Assigned(FOnActivate) then FOnActivate(self);
  MediaControlEvents(mceActive, 1);
end;

procedure TWMFilterGraph.Uninitialize;
begin
  MediaControlEvents(mceActive, 0);
  RemoveAllFilters;

  if FMediaEventEx <> nil then
  begin
    FMediaEventEx.SetNotifyFlags(AM_MEDIAEVENT_NONOTIFY); // disable events notification
    FMediaEventEx := nil;
  end;

  if FGraphEditID <> 0 then
  begin
    RemoveGraphFromRot(FGraphEditID);
    FGraphEditID := 0;
  end;
  FFilterGraph.SetLogFile(0);
  if Assigned(FLogFile) then FreeAndNil(FLogFile);

  FFilterGraph := nil;
  FCaptureGraph := nil;
  FDVDGraph := nil;

  FActive := False;

//	CoUninitialize();
end;

procedure TWMFilterGraph.Loaded;
begin
  if AutoCreate and (not (csDesigning in ComponentState)) then SetActive(True);
  inherited Loaded;
end;

procedure TWMFilterGraph.SetActive(Value: Boolean);
begin
  if FActive = Value then exit;
//  FActive := Value;

  case Value of
    True: Initialize;
    False: UnInitialize;
  end;
end;

procedure TWMFilterGraph.WndProc(var Msg: TMessage);
begin
  with Msg do
    if Msg = WM_FILTERGRAPHNOTIFY then
      try
        HandleEvents;
      except
        Application.HandleException(Self);
      end
    else
      Result := DefWindowProc(FHandle, Msg, wParam, lParam);
end;

procedure TWMFilterGraph.HandleEvents;
var
  HR: HRESULT;
  Event: Longint;
  Param1, Param2: LONG_PTR;
begin
  if Assigned(FMediaEventEx) then
  begin
    HR := FMediaEventEx.GetEvent(Event, Param1, Param2, 0);
    while HR = S_OK do
    begin
//      GraphControlEvents(Event, Param1, Param2);
//      if Assigned(FOnMediaEvent) then FOnMediaEvent(Self,8 Event, Param1, Param2);
      DoEvent(Event, Param1, Param2);
  		FMediaEventEx.FreeEventParams(Event, Param1, Param2);
      HR := FMediaEventEx.GetEvent(Event, Param1, Param2, 0);
    end;
  end;
end;

procedure TWMFilterGraph.DoEvent(Event: Longint; Param1, Param2: LONG_PTR);
type
  TVideoSize = record
    Width : WORD;
    Height: WORD;
  end;
var
  lcid    : cardinal;
  achLang : array[0..MAX_PATH] of Char;
  tc      : TWMDVDTimeCode;
  frate   : integer;
  hmsftc  : TDVDHMSFTimeCode;
  DVDInfo2: IDVDInfo2;

  B: IBaseFilter;
begin
  GraphControlEvents(Event, Param1, Param2);
  if assigned(FOnWMEvent) then FOnWMEvent(self, Event, Param1, Param2);
  case Event of
    EC_BUFFERING_DATA            : if assigned(FOnGraphBufferingData)           then FOnGraphBufferingData(self,(Param1 = 1));
    EC_CLOCK_CHANGED             : if assigned(FOnGraphClockChanged)            then FOnGraphClockChanged(self);
    EC_COMPLETE                  : if assigned(FOnGraphComplete)                then FOnGraphComplete(self, Param1, IBaseFilter(Param2));
    EC_DEVICE_LOST               : if assigned(FOnGraphDeviceLost)              then FOnGraphDeviceLost(self, IUnKnown(Param1), (Param2 = 1));
    EC_END_OF_SEGMENT            : if assigned(FOnGraphEndOfSegment)            then FOnGraphEndOfSegment(self, PReferenceTime(Param1)^, Param2);
    EC_ERROR_STILLPLAYING        : if assigned(FOnGraphErrorStillPlaying)       then FOnGraphErrorStillPlaying(self, Param1);
    EC_ERRORABORT                : if assigned(FOnGraphErrorAbort)              then FOnGraphErrorAbort(self, Param1);
    EC_FULLSCREEN_LOST           : if assigned(FOnGraphFullscreenLost)          then FOnGraphFullscreenLost(self, IBaseFilter(Param2));
    EC_GRAPH_CHANGED             : if assigned(FOnGraphChanged)                 then FOnGraphChanged(self);
    EC_OLE_EVENT                 : if assigned(FOnGraphOleEvent)                then FOnGraphOleEvent(self, WideString(Param1), WideString(Param2));
    EC_OPENING_FILE              : if assigned(FOnGraphOpeningFile)             then FOnGraphOpeningFile(self, (Param1 = 1));
    EC_PALETTE_CHANGED           : if assigned(FOnGraphPaletteChanged)          then FOnGraphPaletteChanged(self);
    EC_PAUSED                    : if assigned(FOnGraphPaused)                  then FOnGraphPaused(self, Param1);
    EC_QUALITY_CHANGE            : if assigned(FOnGraphQualityChange)           then FOnGraphQualityChange(self);
    EC_SNDDEV_IN_ERROR           : if assigned(FOnGraphSNDDevInError)           then FOnGraphSNDDevInError(self, TSndDevErr(Param1), Param2);
    EC_SNDDEV_OUT_ERROR          : if assigned(FOnGraphSNDDevOutError)          then FOnGraphSNDDevOutError(self, TSndDevErr(Param1), Param2);
    EC_STEP_COMPLETE             : if assigned(FOnGraphStepComplete)            then FOnGraphStepComplete(self);
    EC_STREAM_CONTROL_STARTED    : if assigned(FOnGraphStreamControlStarted)    then FOnGraphStreamControlStarted(self, IPin(Param1), Param2);
    EC_STREAM_CONTROL_STOPPED    : if assigned(FOnGraphStreamControlStopped)    then FOnGraphStreamControlStopped(self, IPin(Param1), Param2);
    EC_STREAM_ERROR_STILLPLAYING : if assigned(FOnGraphStreamErrorStillPlaying) then FOnGraphStreamErrorStillPlaying(self, Param1, Param2);
    EC_STREAM_ERROR_STOPPED      : if assigned(FOnGraphStreamErrorStopped)      then FOnGraphStreamErrorStopped(self, Param1, Param2);
    EC_USERABORT                 : if assigned(FOnGraphUserAbort)               then FOnGraphUserAbort(self);
    EC_VIDEO_SIZE_CHANGED        : if assigned(FOnGraphVideoSizeChanged)        then FOnGraphVideoSizeChanged(self, TVideoSize(Integer(Param1)).Width, TVideoSize(Integer(Param1)).Height);
    EC_TIMECODE_AVAILABLE        : if assigned(FOnGraphTimeCodeAvailable)       then FOnGraphTimeCodeAvailable(self, IBaseFilter(Param1), Param2);
    EC_EXTDEVICE_MODE_CHANGE     : if assigned(FOnGraphEXTDeviceModeChange)     then FOnGraphEXTDeviceModeChange(self, Param1, Param2);
    EC_CLOCK_UNSET               : if assigned(FOnGraphClockUnset)              then FOnGraphClockUnset(self);
    EC_VMR_RENDERDEVICE_SET      : if assigned(FOnGraphVMRRenderDevice)         then FOnGraphVMRRenderDevice(self, TVMRRenderDevice(Param1)) ;

    EC_DVD_ANGLE_CHANGE            : if Assigned(FOnDVDAngleChange) then FOnDVDAngleChange(self,Param1,Param2);
    EC_DVD_AUDIO_STREAM_CHANGE     :
      begin
        if Assigned(FOnDVDAudioStreamChange) then
        if Succeeded(QueryInterFace(IDVDInfo2,DVDInfo2)) then
        begin
          CheckDSError(DvdInfo2.GetAudioLanguage(Param1, lcid));
          GetLocaleInfo(lcid, LOCALE_SENGLANGUAGE, achLang, MAX_PATH);
          FOnDVDAudioStreamChange(self, Param1, lcid, string(achLang));
          DVDInfo2 := nil;
        end;
      end;
    EC_DVD_BUTTON_CHANGE           : if Assigned(FOnDVDButtonChange) then FOnDVDButtonChange(self, Param1, Param2);
    EC_DVD_CHAPTER_AUTOSTOP        : if Assigned(FOnDVDChapterAutoStop) then FOnDVDChapterAutoStop(self);
    EC_DVD_CHAPTER_START           : if Assigned(FOnDVDChapterStart) then FOnDVDChapterStart(self, Param1);
    EC_DVD_CURRENT_TIME            :
      begin
        if Assigned(FOnDVDCurrentTime) then
        begin
          tc := IntToTimeCode(Param1);
{          case tc.SamplesPerSecCode of
            1 : frate := 25;
            3 : frate := 30;
          else
            frate := 0;
          end; }
          if Param2 = 0 then frate := 25
          else if Param2 = 1 then frate := 30
          else frate := 0;
          FOnDVDCurrentTime(self,tc.Hours1+tc.Hours10*10,tc.Minutes1+tc.Minutes10*10,tc.Seconds1+tc.Seconds10*10,tc.Frames1+tc.Frames10*10,frate);
        end;
      end;
    EC_DVD_DOMAIN_CHANGE           :
      begin
        case Param1 of
          1 : if Assigned(FOnDVDDomainFirstPlay) then FOnDVDDomainFirstPlay(self);
          2 : if Assigned(FOnDVDDomainVideoManagerMenu) then FOnDVDDomainVideoManagerMenu(self);
          3 : if Assigned(FOnDVDDomainVideoTitleSetMenu) then FOnDVDDomainVideoTitleSetMenu(self);
          4 : if Assigned(FOnDVDDomainTitle) then FOnDVDDomainTitle(self);
          5 : if Assigned(FOnDVDDomainStop) then FOnDVDDomainStop(self);
        end;
      end;
    EC_DVD_ERROR                   :
      begin
        case Param1 of
          1 : if Assigned(FOnDVDErrorUnexpected) then FOnDVDErrorUnexpected(self);
          2 : if Assigned(FOnDVDErrorCopyProtectFail) then FOnDVDErrorCopyProtectFail(self);
          3 : if Assigned(FOnDVDErrorInvalidDVD1_0Disc) then FOnDVDErrorInvalidDVD1_0Disc(self);
          4 : if Assigned(FOnDVDErrorInvalidDiscRegion) then FOnDVDErrorInvalidDiscRegion(self);
          5 : if Assigned(FOnDVDErrorLowParentalLevel) then FOnDVDErrorLowParentalLevel(self);
          6 : if Assigned(FOnDVDErrorMacrovisionFail) then FOnDVDErrorMacrovisionFail(self);
          7 : if Assigned(FOnDVDErrorIncompatibleSystemAndDecoderRegions) then FOnDVDErrorIncompatibleSystemAndDecoderRegions(self);
          8 : if Assigned(FOnDVDErrorIncompatibleDiscAndDecoderRegions) then FOnDVDErrorIncompatibleDiscAndDecoderRegions(self);
        end;
      end;
    EC_DVD_NO_FP_PGC               : if Assigned(FOnDVDNoFP_PGC) then FOnDVDNoFP_PGC(self);
    EC_DVD_STILL_OFF               : if Assigned(FOnDVDStillOff) then FOnDVDStillOff(self);
    EC_DVD_STILL_ON                : if Assigned(FOnDVDStillOn) then FOnDVDStillOn(self,(Param1 = 1), Param2);
    EC_DVD_SUBPICTURE_STREAM_CHANGE:
      begin
        if Assigned(FOnDVDSubpictureStreamChange) and Succeeded(QueryInterFace(IDVDInfo2,DVDInfo2)) then
        begin
          DvdInfo2.GetSubpictureLanguage(Param1,lcid);
          GetLocaleInfo(lcid,LOCALE_SENGLANGUAGE,achLang,MAX_PATH);
          FOnDVDSubpictureStreamChange(self,Param1,lcid,string(achLang));
          DVDInfo2 := nil;
        end;
      end;
    EC_DVD_TITLE_CHANGE            : if Assigned(FOnDVDTitleChange) then FOnDVDTitleChange(self,Param1);
    EC_DVD_VALID_UOPS_CHANGE       : if Assigned(FOnDVDValidUOPSChange) then FOnDVDValidUOPSChange(self, Param1);
    EC_DVD_WARNING                 :
      begin
        case Param1 of
          1 : if Assigned(FOnDVDWarningInvalidDVD1_0Disc)  then FOnDVDWarningInvalidDVD1_0Disc(self);
          2 : if Assigned(FOnDVDWarningFormatNotSupported) then FOnDVDWarningFormatNotSupported(self);
          3 : if Assigned(FOnDVDWarningIllegalNavCommand)  then FOnDVDWarningIllegalNavCommand(self);
          4 : if Assigned(FOnDVDWarningOpen)  then FOnDVDWarningOpen(self);
          5 : if Assigned(FOnDVDWarningSeek)  then FOnDVDWarningSeek(self);
          6 : if Assigned(FOnDVDWarningRead)  then FOnDVDWarningRead(self);
        end;
      end;
    EC_DVD_PLAYBACK_RATE_CHANGE    : if Assigned(FOnDVDPlaybackRateChange) then FOnDVDPlaybackRateChange(self, Param1/10000);
    EC_DVD_PARENTAL_LEVEL_CHANGE   : if Assigned(FOnDVDParentalLevelChange) then FOnDVDParentalLevelChange(self,Param1);
    EC_DVD_PLAYBACK_STOPPED        : if Assigned(FOnDVDPlaybackStopped) then FOnDVDPlaybackStopped(self);
    EC_DVD_ANGLES_AVAILABLE        : if Assigned(FOnDVDAnglesAvailable) then FOnDVDAnglesAvailable(self,(Param1 = 1));
    EC_DVD_PLAYPERIOD_AUTOSTOP     : if Assigned(FOnDVDPlayPeriodAutoStop) then FOnDVDPlayPeriodAutoStop(self);
    EC_DVD_BUTTON_AUTO_ACTIVATED   : if Assigned(FOnDVDButtonAutoActivated) then FOnDVDButtonAutoActivated(self,Param1);
    EC_DVD_CMD_START               : if Assigned(FOnDVDCMDStart) then FOnDVDCMDStart(self,Param1);
    EC_DVD_CMD_END                 : if Assigned(FOnDVDCMDEnd) then FOnDVDCMDEnd(self,Param1);
    EC_DVD_DISC_EJECTED            : if Assigned(FOnDVDDiscEjected) then FOnDVDDiscEjected(self);
    EC_DVD_DISC_INSERTED           : if Assigned(FOnDVDDiscInserted) then FOnDVDDiscInserted(self);
    EC_DVD_CURRENT_HMSF_TIME       :
      begin
        if assigned(FOnDVDCurrentHMSFTime) then
          begin
            hmsftc := TDVDHMSFTimeCode(Integer(param1));
            tc := IntToTimeCode(Integer(Param2));
            FOnDVDCurrentHMSFTime(self,hmsftc,tc);
          end;
      end;
    EC_DVD_KARAOKE_MODE            : if assigned(FOnDVDKaraokeMode) then FOnDVDKaraokeMode(self,BOOL(Param1));
  end;
end;

procedure TWMFilterGraph.SetFilterGraph(Value: IGraphBuilder);
begin
  if FMode <> fgmRenderEngine then exit;
  if FFilterGraph <> Value then
    FFilterGraph := Value;
end;

procedure TWMFilterGraph.SetFilterGraphMode(Value: TFilterGraphMode);
var
  WasActive: Boolean;
begin
  if FMode = Value then exit;

  WasActive := Active;
  Active := False;
  FMode := Value;
  Active := WasActive;
end;

procedure TWMFilterGraph.RemoveFilter(WMFilter: IWMFilter);
begin
  FFilters.Remove(WMFilter);
  if Active then
  begin
    WMFilter.NotifyFilter(foRemoving);
    FFilterGraph.RemoveFilter(WMFilter.GetFilter);
    WMFilter.NotifyFilter(foRemoved);
  end;
  if FFilters.Count = 0 then FreeAndNil(FFilters);

{	if Assigned(Filter) then
  begin
    if FFilters = nil then FFilters := TInterfaceList.Create;
    FFilters.Remove(Filter);

		if Assigned(FFilterGraph) then FFilterGraph.RemoveFilter(Filter);
		Filter._Release;
		Filter := nil;
	end;

//  if FFilters.Count = 0 then FreeAndNil(FFilters); }
end;

procedure TWMFilterGraph.AddFilter(WMFilter: IWMFilter);
var
  FilterName: WideString;
begin
  if FFilters = nil then FFilters := TInterfaceList.Create;
  FFilters.Add(WMFilter);
  if Active then
  begin
    WMFilter.NotifyFilter(foAdding);
    FilterName := WMFilter.GetName;
    FFilterGraph.AddFilter(WMFilter.GetFilter, PWideChar(FilterName));
    WMFilter.NotifyFilter(foAdded);
  end;
{
	if Assigned(Filter) then
  begin
    if FFilters = nil then FFilters := TInterfaceList.Create;
    FFilters.Add(Filter);

		if Assigned(FFilterGraph) then FFilterGraph.AddFilter(Filter, PWideChar(FilterName));
		Filter._AddRef;
	end; }
end;

procedure TWMFilterGraph.RemoveControlEvent(Event: IWMEvent);
begin
  if FGraphControlEvents <> nil then
  begin
    FGraphControlEvents.Remove(Event);
    if FGraphControlEvents.Count = 0 then FreeAndNil(FGraphControlEvents);
  end;
end;

procedure TWMFilterGraph.AddControlEvent(Event: IWMEvent);
begin
  if FGraphControlEvents = nil then FGraphControlEvents := TInterFaceList.Create;
  FGraphControlEvents.Add(Event);
end;

procedure TWMFilterGraph.RemoveAllFilters;
var
  I: Integer;
begin
  if Active and (FFilters <> nil) then
    for I := 0 to FFilters.Count - 1 do
      begin
        IWMFilter(FFilters.Items[I]).NotifyFilter(foRemoving);
        FFilterGraph.RemoveFilter(IWMFilter(FFilters.Items[I]).GetFilter);
        IWMFilter(FFilters.Items[I]).NotifyFilter(foRemoved);
      end;

{  if Active and (FFilters <> nil) then
    for I := 0 to FFilters.Count - 1 do
      begin
        FFilterGraph.RemoveFilter(IBaseFilter(FFilters.Items[i]));
      end; }
end;

procedure TWMFilterGraph.AddAllFilters;
var
  I: Integer;
  FilterName: WideString;
begin
{  for I := 0 to FFilters.Count - 1 do
    ShowMessage(IWMFilter(FFilters[I]).GetName); }

  if Active and (FFilters <> nil) then
    for I := 0 to FFilters.Count - 1 do
      begin
        IWMFilter(FFilters.Items[I]).NotifyFilter(foAdding);
        FilterName := IWMFilter(FFilters.Items[I]).GetName;
        FFilterGraph.AddFilter(IWMFilter(FFilters.Items[I]).GetFilter, PWideChar(FilterName));
        IWMFilter(FFilters.Items[I]).NotifyFilter(foAdded);
      end;

{  if Active and (FFilters <> nil) then
    for I := 0 to FFilters.Count - 1 do
      begin
        FFilterGraph.AddFilter(IBaseFilter(FFilters.Items[i]), nil);
      end; }
end;

{procedure TWMFilterGraph.WMFGNotify(var message: TMessage);
var
  Event: Integer;
  Param1: Integer;
  Param2: Integer;
begin
  if message.lParam <> WM_FILTERGRAPHINSTANCE then exit;
	if Assigned(FMediaEvent) then
  begin
  	if FMediaEvent.GetEvent(Event, Param1, Param2, 0) = S_OK then
    begin
      GraphControlEvents(Event, Param1, Param2);
      if Assigned(FOnMediaEvent) then FOnMediaEvent(Self, Event, Param1, Param2);
  		FMediaEvent.FreeEventParams(Event, Param1, Param2);
		end;
	end;
end; }

{procedure TWMFilterGraph.FindVideoScreen;
var
  R: TRect;
begin
  if VideoScreen <> nil then
    case VideoScreen.Mode of
      vmNormal:
        if VideoScreen.FVideoWindow <> nil then
          begin
            VideoScreen.SetFullScreen(VideoScreen.FullScreen);
            VideoScreen.FVideoWindow.put_Caption(VideoScreen.Name);
            VideoScreen.FVideoWindow.put_MessageDrain(VideoScreen.Handle);
          end;
      vmVMR: VideoScreen.SetFullScreen(VideoScreen.FullScreen);
    end;

{	if Assigned(FVideoWindow) then
  begin
    if Assigned(FVideoScreen) then
    begin
      R := FVideoScreen.ClientRect;

  	  FVideoWindow.put_Owner(FVideoScreen.Handle);
	    FVideoWindow.put_WindowStyle(WS_CHILD or WS_CLIPSIBLINGS);
	    FVideoWindow.SetWindowPosition(R.Left, R.Top, R.Right, R.Bottom);
  	  FVideoWindow.put_Visible(True);
    end;
  end;
end; }

function TWMFilterGraph.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  Result := inherited QueryInterface(IID, Obj);

  if Failed(Result) and Active then
    case FMode of
      fgmNormal: Result := FFilterGraph.QueryInterface(IID, Obj);
      fgmCapture:
        begin
          Result := FCaptureGraph.QueryInterface(IID, Obj);
          if Failed(Result) then Result := FFilterGraph.QueryInterface(IID, Obj);
        end;
      fgmDVD:
        begin
          Result := FDVDGraph.QueryInterface(IID, Obj);
          if Failed(Result) then Result := FDVDGraph.GetDvdInterface(IID, Obj);
          if Failed(Result) then Result := FFilterGraph.QueryInterface(IID, Obj);
        end;
      fgmRenderEngine: Result := FFilterGraph.QueryInterface(IID, Obj);
    end;
end;

function TWMFilterGraph.FindInterface(pCategory, pType: PGUID; pf: IBaseFilter; const riid: TGUID; out ppint): HResult;
begin
  if FMode = fgmCapture then
    Result := FCaptureGraph.FindInterface(pCategory, pType, pf, riid, ppint)
  else Result := E_POINTER;
end;

function TWMFilterGraph.RenderStream(pCategory, pType: PGUID; pSource: IUnknown; pfCompressor, pfRenderer: IBaseFilter): HResult;
begin
  if FMode = fgmCapture then
    Result := FCaptureGraph.RenderStream(pCategory, pType, pSource, pfCompressor, pfRenderer)
  else Result := E_POINTER;

{  if FMode = fgmCapture then
  begin
    if Assigned(FCaptureGraph) then
    begin
      MediaControlEvents(mceStreamRendering);
      Result := FCaptureGraph.RenderStream(pCategory, pType, pSource, pfCompressor, pfRenderer);
      if Result = S_OK then MediaControlEvents(mceStreamRendered);
    end
    else Result := S_FALSE;
  end
  else Result := E_POINTER; }
end;

function TWMFilterGraph.ControlStream(pCategory, pType: PGUID; pFilter: IBaseFilter; pstart, pstop: PReferenceTime; wStartCookie, wStopCookie: WORD ): HResult;
begin
  if FMode = fgmCapture then
    Result := FCaptureGraph.ControlStream(pCategory, pType, pFilter, @pstart, @pstop, wStartCookie, wStopCookie)
  else Result := E_POINTER;

{  if FMode = fgmCapture then
  begin
    if Assigned(FCaptureGraph) then
    begin
      MediaControlEvents(mceStreamRendering);
      Result := FCaptureGraph.ControlStream(pCategory, pType, pFilter, @pstart, @pstop, wStartCookie, wStopCookie);
      if Result = S_OK then MediaControlEvents(mceStreamRendered);
    end
    else Result := S_FALSE;
  end
  else Result := E_POINTER; }
end;

{function TWMFilterGraph.SetVideoInput(PItem: PDeviceInfo): Boolean;
var
	MediaType: PAMMediaType;
  VideoStreamConfig: IAMStreamConfig;
  VideoFormat: TVIDEOINFOHEADER;
begin
	Result := False;

	Stop;
	RemoveFilter(FVideoInputFilter);

  if PItem = nil then exit;
  if not Assigned(PItem) then exit;

	PItem^.Moniker.BindToObject(nil, nil, IID_IBaseFilter, FVideoInputFilter);
	AddFilter(FVideoInputFilter);

	if Failed(FindInterface(@PIN_CATEGORY_CAPTURE, @MEDIATYPE_Interleaved,
											    FVideoInputFilter, IID_IAMStreamConfig,
                          VideoStreamConfig)) then
  begin
	  if Failed(FindInterface(@PIN_CATEGORY_CAPTURE, @MEDIATYPE_Video,
								            FVideoInputFilter, IID_IAMStreamConfig,
                            VideoStreamConfig)) then
    begin
		  VideoStreamConfig := nil;
	  end;
  end;

	if VideoStreamConfig <> nil then
  begin
		VideoStreamConfig.GetFormat(MediaType);
		if EqualGUID(MediaType.formattype, FORMAT_VideoInfo) then
    begin
			MediaType.pbFormat := @VideoFormat;
			MediaType.cbFormat := SizeOf(TVideoInfoHeader);
			VideoStreamConfig.SetFormat(MediaType^);
		end;
	end;

//  GetVideoDeviceOptions;

	Result := True;
end;

function TWMFilterGraph.SetWMAudioInput(PItem: PDeviceInfo): Boolean;
var
	MediaType: PAMMediaType;
  AudioStreamConfig: IAMStreamConfig;
  AudioFormat: TWaveFormatEx;
begin
	Result := False;

	Stop;
	RemoveFilter(FAudioInputFilter);

  if PItem = nil then exit;
  if not Assigned(PItem^.Moniker) then exit;

	PItem^.Moniker.BindToObject(nil, nil, IID_IBaseFilter, FAudioInputFilter);
	AddFilter(FAudioInputFilter);
	if Failed(FindInterface(@PIN_CATEGORY_CAPTURE, @MEDIATYPE_Audio,
						  			      FAudioInputFilter, IID_IAMStreamConfig,
                          AudioStreamConfig)) then
  begin
    AudioStreamConfig := nil;
  end;

	if AudioStreamConfig <> nil then
  begin
		AudioStreamConfig.GetFormat(MediaType);
		if EqualGUID(MediaType.formattype, FORMAT_WaveFormatEx) then
    begin
			MediaType.pbFormat := @AudioFormat;
			MediaType.cbFormat := SizeOf(TWaveFormatEx);
			AudioStreamConfig.SetFormat(MediaType^);
		end;
	end;

//  GetAudioDeviceOptions;

	Result := True;
end; }

procedure TWMFilterGraph.GraphControlEvents(Event: Longint; Param1, Param2: LONG_PTR);
var
  I: Integer;
begin
  if FGraphControlEvents <> nil then
    for I := 0 to FGraphControlEvents.Count - 1 do
       IWMEvent(FGraphControlEvents.Items[I]).GraphControlEvent(Event, Param1, Param2);
end;

procedure TWMFilterGraph.MediaControlEvents(Event: TMediaControlEvent; Param: Integer = 0);
var
  I: Integer;
begin
  if FGraphControlEvents <> nil then
    for I := 0 to FGraphControlEvents.Count - 1 do
       IWMEvent(FGraphControlEvents.Items[I]).MediaControlEvent(Event, param);
end;

function TWMFilterGraph.Play: Boolean;
var
  MediaControl: IMediaControl;
begin
	Result := False;

  if Succeeded(QueryInterface(IMediaControl, MediaControl)) then
  begin
    MediaControlEvents(mcePlay);
//    FindVideoWindow;
	  Result := Succeeded(CheckDSError(MediaControl.Run));
    MediaControl := nil;
  end;
end;

function TWMFilterGraph.Pause: Boolean;
var
  MediaControl: IMediaControl;
begin
	Result := False;

  if Succeeded(QueryInterface(IMediaControl, MediaControl)) then
  begin
    MediaControlEvents(mcePause);
	  Result := Succeeded(CheckDSError(MediaControl.Pause));
    MediaControl := nil;
  end;
end;

function TWMFilterGraph.Stop: Boolean;
var
  MediaControl: IMediaControl;
begin
	Result := False;

  if Succeeded(QueryInterface(IMediaControl, MediaControl)) then
  begin
    MediaControlEvents(mceStop);
	  Result := Succeeded(CheckDSError(MediaControl.Stop));
    MediaControl := nil;
  end;
end;

function TWMFilterGraph.StopWhenReady: Boolean;
var
  MediaControl: IMediaControl;
begin
	Result := False;

  if Succeeded(QueryInterface(IMediaControl, MediaControl)) then
  begin
    MediaControlEvents(mceStopWhenReady);
	  Result := Succeeded(CheckDSError(MediaControl.StopWhenReady));
    MediaControl := nil;
  end;
end;

procedure TWMFilterGraph.SetLogFile(FileName: String);
begin
  if Active then
  begin
    FFilterGraph.SetLogFile(0);
    if Assigned(FLogFile) then FreeAndNil(FLogFile);
    if FileName <> '' then
    try

      FLogFile := TFileStream.Create(FileName, fmCreate{$IFDEF VER140}, fmShareDenyNone{$ENDIF});

      FFilterGraph.SetLogFile(FLogFile.Handle);
    except
      FFilterGraph.SetLogFile(0);
      if Assigned(FLogFile) then FreeAndNil(FLogFile);
      exit;
    end;
  end;
  FLogFileName := FileName;
end;

procedure TWMFilterGraph.DisconnectFilters;
var
  FilterList: TFilterList;
  PinList: TPinList;
  BaseFilter: IBaseFilter;
  i, j: Integer;
begin
  if Assigned(FFilterGraph) then
  begin
    FilterList:= TFilterList.Create(FFilterGraph);
    if FilterList.Count > 0 then
      for i := 0 to FilterList.Count - 1 do
        begin
          BaseFilter := FilterList.Items[i] as IBaseFilter;
          PinList := TPinList.Create(BaseFilter);
          if PinList.Count > 0 then
          for j := 0 to PinList.Count - 1 do
            IPin(PinList.Items[j]).Disconnect;
          PinList.Free;
          BaseFilter := nil;
        end;
    FilterList.Free;
  end;
end;

procedure TWMFilterGraph.ClearGraph;
var
  I: Integer;
  FilterList: TFilterList;
begin
  if Assigned(FFilterGraph) then
  begin
    Stop;
    DisconnectFilters;

    FilterList:= TFilterList.Create(FFilterGraph);
    if Assigned(FFilters) then
      if FFilters.Count > 0 then
        for I := 0 to FFilters.count - 1 do
          FilterList.Remove(IWMFilter(FFilters.Items[I]).GetFilter);
    if FilterList.count > 0 then
    for I := 0 to FilterList.Count - 1 do
      CheckDSError(FFilterGraph.RemoveFilter(FilterList.Items[I]));
    FilterList.Free;
  end;
end;

function TWMFilterGraph.GetState: TGraphState;
var
  AState: TFilterState;
  MediaControl: IMediaControl;
begin
  Result := gsUninitialized;
  if Succeeded(QueryInterface(IMediaControl, MediaControl)) then
  begin
    MediaControl.GetState(0, AState);
    case AState of
      State_Stopped: result := gsStopped;
      State_Paused : result := gsPaused;
      State_Running: result := gsPlaying;
    end;
    MediaControl := nil;
  end;
end;

procedure TWMFilterGraph.SetState(Value: TGraphState);
var
  MediaControl: IMediaControl;
  hr: HResult;
begin
  if Succeeded(QueryInterface(IMediaControl, MediaControl)) then
  begin
    case Value of
      gsStopped: hr := MediaControl.Stop;
      gsPaused : hr := MediaControl.Pause;
      gsPlaying: hr := MediaControl.Run;
    else
      hr := S_OK;
    end;
    MediaControl := nil;
    CheckDSError(hr);
  end;
end;

procedure TWMFilterGraph.SetVolume(Volume: Integer);
var
  BasicAudio: IBasicAudio;
begin
  FVolume := EnsureRange(Volume, 0, 10000);
  if Succeeded(QueryInterface(IBasicAudio, BasicAudio)) then
  begin
    if FLinearVolume then BasicAudio.put_Volume(SetBasicAudioVolume(FVolume))
    else BasicAudio.put_Volume(FVolume - 10000);
    BasicAudio := nil;
  end;
end;

procedure TWMFilterGraph.SetBalance(Balance: integer);
var
  BasicAudio: IBasicAudio;
begin
  FBalance := EnsureRange(Balance, -10000, 10000);
  if Succeeded(QueryInterface(IBasicAudio, BasicAudio)) then
  begin
    if FLinearVolume then BasicAudio.put_Balance(SetBasicAudioPan(FBalance))
    else BasicAudio.put_Balance(FBalance);
    BasicAudio := nil;
  end;
end;

function TWMFilterGraph.GetSeekCaps: TSeekingCaps;
var
  MediaSeeking: IMediaSeeking;
  Flags: Cardinal;
begin
  Result := [];
  if Succeeded(QueryInterface(IMediaSeeking, MediaSeeking)) then
  begin
    MediaSeeking.GetCapabilities(Flags);
    PByte(@Result)^ := Flags;
    MediaSeeking := nil;
  end;
end;

function TWMFilterGraph.RenderFile(FileName: WideString): HResult;
begin
  Result := S_FALSE;
  if Assigned(FFilterGraph) then
  begin
    MediaControlEvents(mceFileRendering);
    Result := CheckDSError(FFilterGraph.RenderFile(PWideChar(FileName), nil));
    if Succeeded(Result) then
    begin
      UpdateGraph;
      MediaControlEvents(mceFileRendered);
    end;
  end
end;

function TWMFilterGraph.RenderFileEx(FileName: WideString): HResult;
var
  SourceFilter: IBaseFilter;
  PinList: TPinList;
  I: Integer;
begin
  Result := S_False;
  if Assigned(FFilterGraph) then
  begin
    MediaControlEvents(mceFileRendering);
    CheckDSError(FFilterGraph.AddSourceFilter(PWideChar(FileName), PWideChar(FileName), SourceFilter));
    PinList := TPinList.Create(SourceFilter);
    try
      for I := 0 to PinList.Count - 1 do
      begin
        CheckDSError(IFilterGraph2(FFilterGraph).RenderEx(PinList.Items[i],
                     AM_RENDEREX_RENDERTOEXISTINGRENDERERS, nil));
      end;
    finally
      PinList.Free;
    end;
    if Succeeded(Result) then
    begin
      MediaControlEvents(mceFileRendered);
      UpdateGraph;
    end;
  end;
end;

function TWMFilterGraph.RenderDVD(out Status: TAMDVDRenderStatus;
                                  FileName: WideString = '';
                                  Mode: Integer = AM_DVD_HWDEC_PREFER): HResult;
begin
  Result := HResult(VFW_E_DVD_RENDERFAIL);
  if Assigned(FDVDGraph) then
  begin
    MediaControlEvents(mceDVDRendering, Mode);
    if FileName <> '' then
      Result := CheckDSError(FDVDGraph.RenderDvdVideoVolume(PWideChar(FileName), Mode, Status))
    else
      Result := CheckDSError(FDVDGraph.RenderDvdVideoVolume(nil, Mode, Status));
    if Result in [S_OK..S_FALSE] then
    begin
      MediaControlEvents(mceDVDRendered, Mode);
      UpdateGraph;
    end;
  end;
end;

procedure TWMFilterGraph.SetRate(Rate: double);
var
  MediaSeeking: IMediaSeeking;
begin
  FRate := Rate;
  if Succeeded(QueryInterface(IMediaSeeking, MediaSeeking)) then
  begin
    MediaSeeking.SetRate(Rate);
    MediaSeeking := nil;
  end;
end;

function TWMFilterGraph.GetDuration: integer;
var
  MediaSeeking: IMediaSeeking;
  RefTime: int64;
begin
  if Succeeded(QueryInterface(IMediaSeeking, MediaSeeking)) then
  begin
    MediaSeeking.GetDuration(RefTime);
    Result := RefTimeToMiliSec(RefTime);
    MediaSeeking := nil;
  end
  else Result := 0;
end;

procedure TWMFilterGraph.DVDSaveBookmark(BookMarkFile: WideString);
var
  DVDInfo2: IDVDInfo2;
  Bookmark: IDvdState;
  pStorage: IStorage;
  pStream : IStream;
  PersistStream : IPersistStream;
begin
  if Active and (Mode = fgmDVD) then
  if Succeeded(QueryInterface(IDVDInfo2, DVDInfo2)) then
  begin
    DVDInfo2.GetState(Bookmark);
    StgCreateDocfile(PWideChar(BookMarkFile), STGM_CREATE or STGM_WRITE or STGM_SHARE_EXCLUSIVE, 0, pStorage);
    pStorage.CreateStream('BookMark', STGM_CREATE or STGM_WRITE or STGM_SHARE_EXCLUSIVE, 0, 0, pStream);
    if Succeeded(Bookmark.QueryInterface(IID_IPersistStream,PersistStream)) then
      begin
        OleSaveToStream(PersistStream,pStream);
        PersistStream := nil;
     end
     else
     begin
       PersistStream := nil;
       DVDInfo2      := nil;
       exit;
     end;
   DVDInfo2 := nil;
  end;
end;

procedure TWMFilterGraph.DVDRestoreBookmark(BookMarkFile: WideString);
var
  DVDControl2: IDvdControl2;
  pStorage : IStorage;
  pStream  : IStream;
  pBookmark: IDvdState;
  hr       : HRESULT;
  obj      : IDVDCmd;
begin
  if Succeeded(QueryInterface(IDvdControl2, DvdControl2)) then
  begin
    StgOpenStorage(PWideChar(BookMarkFile), nil, STGM_READ or STGM_SHARE_EXCLUSIVE, nil , 0, pStorage);
    pStorage.OpenStream('BookMark', nil, STGM_READ or STGM_SHARE_EXCLUSIVE, 0, pStream);
    OleLoadFromStream(pStream, IID_IDvdState, pBookmark);
    hr := CheckDSError(DVDControl2.SetState(pBookmark, DVD_CMD_FLAG_None, obj));
    if not (failed(hr)) then
      begin
        obj.WaitForEnd;
        obj := nil;
      end;
    DvdControl2 := nil;
  end;
end;

procedure TWMFilterGraph.SetLinearVolume(aEnabled: Boolean);
begin
  if FLinearVolume = aEnabled then Exit;
  FLinearVolume := aEnabled;
  SetVolume(FVolume);
  SetBalance(FBalance);
end;

procedure TWMFilterGraph.UpdateGraph;
begin
  SetVolume(FVolume);
  SetBalance(FBalance);
  SetRate(FRate);
end;

function TWMFilterGraph.SelectedFilter(pMon: IMoniker): HResult; stdcall;
var
  PropBag: IPropertyBag;
  Name: OleVariant;
  vGuid: OleVariant;
  Guid: TGUID;
begin
  if Assigned(FOnSelectedFilter) then
  begin
    pMon.BindToStorage(nil, nil, IID_IPropertyBag, PropBag);
    if PropBag.Read('CLSID',vGuid,nil) = S_OK then Guid := StringToGUID(vGuid)
                                              else Guid := GUID_NULL;
    if PropBag.Read('FriendlyName', Name, nil) <> S_OK then Name := '';

    PropBag := nil;

    if FOnSelectedFilter(pMon,Name,Guid)
      then Result := S_OK
      else Result := E_FAIL;
  end else
    Result := S_OK;
end;

function TWMFilterGraph.CreatedFilter(pFil: IBaseFilter): HResult; stdcall;
var
  guid: TGuid;
begin
  if Assigned(FOnCreatedFilter) then
  begin
    pfil.GetClassID(guid);
    if FOnCreatedFilter(pFil,guid)
      then Result := S_OK
      else Result := E_FAIL;
  end else
    Result := S_OK;
end;

function TWMFilterGraph.UnableToRender(ph1, ph2: integer; pPin: IPin): HResult;
var
  graph: TWMFilterGraph;
  PinInfo: TPinInfo;
  FilterInfo: TFilterInfo;
  serviceProvider: IServiceProvider;
begin
  Result := S_FALSE;

  if (pPin.QueryPinInfo(PinInfo) = S_OK) and
     (Assigned(PinInfo.pFilter)) and
     (PinInfo.pFilter.QueryFilterInfo(FilterInfo) = S_OK) and
     (Assigned(FilterInfo.pGraph)) and
     (FilterInfo.pGraph.QueryInterface(IServiceProvider, serviceProvider) = S_OK) and
     (serviceProvider.QueryService(CLSID_FilterGraphCallback, CLSID_FilterGraphCallback, graph) = S_OK) and
     (Assigned(graph) and Assigned(graph.FOnUnableToRender)) and
     (graph.FOnUnableToRender(pPin))
     then Result := S_OK;

  PinInfo.pFilter := nil;
  FilterInfo.pGraph := nil;
  serviceProvider := nil;
end;

procedure TWMFilterGraph.SetFilterGraphEdit(AEnabled: Boolean);
begin
  case AEnabled of
    True:
      begin
        if FGraphEditID = 0 then
          if Active then
            AddGraphToRot(IFilterGraph2(FFilterGraph), FGraphEditID);
      end;
    False:
      begin
        if FGraphEditID <> 0 then
        begin
          RemoveGraphFromRot(FGraphEditID);
          FGraphEditID := 0;
        end;
      end;
  end;
  FGraphEdit := AEnabled;
end;

function TWMFilterGraph.QueryService(const rsid, iid: TGuid; out Obj): HResult;
begin
  if IsEqualGUID(CLSID_FilterGraphCallback, rsid) and
     IsEqualGUID(CLSID_FilterGraphCallback, iid) then
  begin
    Pointer(Obj) := Pointer(Self);
    Result := S_OK;
  end else
    Result := E_NOINTERFACE;
end;

// TWMFilter
function TWMFilter.GetFilter: IBaseFilter;
begin
  Result := FFilter;
end;

function TWMFilter.GetName: string;
begin
  Result := name;
end;

procedure TWMFilter.NotifyFilter(Operation: TFilterOperation; Param: Integer = 0);
var
  State: TFilterState;
begin
  case Operation of
    foAdding: FFilter := BaseFilter.CreateFilter;
    foRemoving: if (FFilter <> nil) and (FFilter.GetState(0, State) = S_OK) then
                 case State of
                   State_Paused,
                   State_Running: FFilter.Stop;
                 end;
    foRemoved: FFilter := nil;
    foRefresh: if Assigned(FFilterGraph) then
                 begin
                   FFilterGraph.RemoveFilter(self);
                   FFilterGraph.AddFilter(self);
                 end;
  end;
end;

constructor TWMFilter.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FBaseFilter := TBaseFilter.Create;
end;

destructor TWMFilter.Destroy;
begin
  FBaseFilter.Free;
  FilterGraph := nil;
  inherited Destroy;
end;

procedure TWMFilter.SetFilterGraph(AFilterGraph: TWMFilterGraph);
begin
  if AFilterGraph = FFilterGraph then exit;
  if FFilterGraph <> nil then FFilterGraph.RemoveFilter(self);
  if AFilterGraph <> nil then AFilterGraph.AddFilter(self);
  FFilterGraph := AFilterGraph;
end;

procedure TWMFilter.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if ((AComponent = FFilterGraph) and (Operation = opRemove)) then
      FFilterGraph := nil;
end;

function TWMFilter.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  Result := inherited QueryInterface(IID, Obj);
  if not Succeeded(Result) then
    if Assigned(FFilter) then
      Result := FFilter.QueryInterface(IID, Obj);
end;

// TWMProfile
constructor TWMProfile.Create;
begin
  inherited Create;
  FMode := pmSystem;
end;

destructor TWMProfile.Destroy;
begin
  inherited Destroy;
end;

procedure TWMProfile.SetMode(Value: TWMProfileMode);
begin
{  if Value = FMode then exit;

  case Value of
    pmSystem:
      begin
        SetProfileCustom('');
        SetProfileSystem(wmp_V80_700NTSCVideo);
      end;
    pmCustom: SetProfileSystem(TWMProfiles8(nil));
  end; }

  if Value = FMode then exit;

  FMode := Value;
//  FWMASFWriter.SetProfile(Self);
  if FWMASFComponent is TWMASFWriter then
    (FWMASFComponent as TWMASFWriter).SetProfile(Self)
  else if FWMASFComponent is TWMASFTrimmer then
         (FWMASFComponent as TWMASFTrimmer).SetProfile(Self);
end;

procedure TWMProfile.SetProfileSystem(Value: TWMProfiles8);
begin
  if Value = FProfileSystem then exit;

  FProfileSystem := Value;
//  FWMASFWriter.SetProfile(Self);
  if FMode = pmSystem then
    if FWMASFComponent is TWMASFWriter then
      (FWMASFComponent as TWMASFWriter).SetProfile(Self);
end;

procedure TWMProfile.SetProfileCustom(Value: WideString);
begin
  if Value = FProfileCustom then exit;

  FProfileCustom := Value;
//  FWMASFWriter.SetProfile(Self);
  if FMode = pmCustom then
    if FWMASFComponent is TWMASFWriter then
      (FWMASFComponent as TWMASFWriter).SetProfile(Self);
end;

procedure TWMProfile.SetProfile(Value: IWMProfile);
begin
  if Value = FProfile then exit;

  FProfile := Value;
//  FWMASFWriter.SetProfile(Self);
  if FMode = pmProfile then
    if FWMASFComponent is TWMASFWriter then
      (FWMASFComponent as TWMASFWriter).SetProfile(Self);
end;

// Buffer Pass Callback
constructor TBufferPassCallback.Create(Owner : TObject);
begin
  AOwner := Owner;
end;

function TBufferPassCallback.Notify(pNSSBuffer3: INSSBuffer3; pPin: IPin;
                                    prtStart, prtEnd: PReferenceTime): HRESULT; stdcall;
begin
  with TWMASFWriter(AOwner) do
    if Assigned(FOnBufferPassCallback) then
      FOnBufferPassCallback(AOwner, pNSSBuffer3, pPin, prtStart, prtEnd);

  Result := S_OK;
end;

// TWMASFWriter
constructor TWMASFWriter.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FProfile := TWMProfile.Create;
//  FProfile.FWMASFWriter := Self;
  FProfile.FWMASFComponent := Self;

  FAutoIndex := False;
  FMultiPass := False;
  FDontCompress := False;

//  Initialize;
end;

destructor TWMASFWriter.Destroy;
begin
//  if Assigned(FBufferPassCallback) then FreeAndNil(FBufferPassCallback);
  if Assigned(FProfile) then FreeAndNil(FProfile);

//  UnInitialize;
  FFilterGraph := nil;
  inherited Destroy;
end;

{procedure TWMASFWriter.Initialize;
begin
  if Failed(CoCreateInstance(CLSID_WMAsfWriter, nil, CLSCTX_INPROC_SERVER,
                             IBaseFilter, FFilter)) then
  begin
    FFilter := nil;
    raise EAbort.Create('Initialize: Failed to create WMAsfWriter filter!');
  end;
end;

procedure TWMASFWriter.UnInitialize;
begin
  if Assigned(FFilter) then FFilter.Stop;
  if Assigned(WriterNetworkSink) then
  begin
    WriterNetworkSink.Disconnect;
    WriterNetworkSink.Close;
  end;

//  if Assigned(AudioInput) then AudioInput.Disconnect;
//  if Assigned(VideoInput) then VideoInput.Disconnect;

  WriterAdvanced2      := nil;
  WriterNetworkSink    := nil;
//  AudioInput           := nil;
//  VideoInput           := nil;
//  AudioStreamConfig    := nil;
//  VideoStreamConfig    := nil;
  FFilter              := nil;
end; }

procedure TWMASFWriter.Loaded;
begin
//  if (not (csDesigning in ComponentState)) and (csLoading in ComponentState) then SetProperties;
  inherited Loaded;
end;

{procedure TWMASFWriter.SetProperties;
var
  FileStream: TFileStream;
  Head: Integer;

  WMProfileManager: IWMProfileManager;
  ProfileData: WideString;
  Profile: IWMProfile;
  ConfigAsfWriter: IConfigAsfWriter;
  ConfigAsfWriter2: IConfigAsfWriter2;
  FileSinkFilter2: IFileSinkFilter2;
  ServiceProvider: IServiceProvider;
begin
  if Assigned(FFilterGraph) and Assigned(FFilter) then
  begin
    // Set Profile
    SetProfile(FProfile);
    // Set FileName
    SetFileName(FFileName);

    // Set AutoIndex, MultiPass, DontCompress
    SetAutoIndex(FAutoIndex);
    SetMultiPass(FMultiPass);
    SetDontCompress(FDontCompress);

    // Set Port, MaxUsers
//    SetMaxUsers(FMaxUsers);
//    SetPort(FMaxUsers);
    if Succeeded(QueryInterface(IServiceProvider, ServiceProvider)) then
    begin
      ServiceProvider.QueryService(IID_IWMWriterAdvanced2, IID_IWMWriterAdvanced2, WriterAdvanced2);
      ServiceProvider := nil;
    end;

    if ((FPort> 0) and (FMaxUsers > 0)) then
      if Succeeded(WMCreateWriterNetworkSink(WriterNetworkSink)) then
      begin
        WriterNetworkSink.SetNetworkProtocol(WMT_PROTOCOL_HTTP);
        WriterNetworkSink.SetMaximumClients(FMaxUsers);
        WriterNetworkSink.Open(FPort);
        WriterAdvanced2.AddSink(WriterNetworkSink);
      end;
  end;
end; }

procedure TWMASFWriter.SetFilterGraph(AFilterGraph: TWMFilterGraph);
begin
  if AFilterGraph = FFilterGraph then exit;
  if FFilterGraph <> nil then FFilterGraph.RemoveFilter(Self);
  if AFilterGraph <> nil then AFilterGraph.AddFilter(Self);
  FFilterGraph := AFilterGraph;
end;

function TWMASFWriter.GetFilter: IBaseFilter;
begin
  Result := FFilter;
end;

function TWMASFWriter.GetName: String;
begin
  Result := Name;
end;

procedure TWMASFWriter.NotifyFilter(Operation: TFilterOperation; Param: Integer);
var
  I: Integer;
  PinList: TPinList;
  EnumMT: IEnumMediaTypes;
  pmt: PAMMediaType;
  MediaType: TAMMediaType;
  ServiceProvider: IServiceProvider;
  BufferPass: IAMWMBufferPass;
begin
  case Operation of
    foAdding: CoCreateInstance(CLSID_WMAsfWriter, nil, CLSCTX_INPROC, IBaseFilter, FFilter);
    foAdded:
      begin
        if Assigned(FFilter) then
        begin
          // Set Profile
          SetProfile(FProfile);
          // Set FileName
          SetFileName(FFileName);

          // Set AutoIndex, MultiPass, DontCompress
          SetAutoIndex(FAutoIndex);
          SetMultiPass(FMultiPass);
          SetDontCompress(FDontCompress);

          PinList := TPinList.Create(FFilter);
          try
            if PinList.Count >= 1 then
            begin
              for I := 0 to PinList.Count - 1 do
              begin
                PinList.Items[I].EnumMediaTypes(EnumMT);
                while (EnumMT.Next(1,pmt,nil)= S_OK) do
                begin
                  PinList.Items[I].ConnectionMediaType(MediaType);
                  if IsEqualGUID(pmt^.majortype, MEDIATYPE_Audio) then
                  begin
                    AudioInput := PinList.Items[I];
                    AudioInput.QueryInterface(IID_IAMStreamConfig, AudioStreamConfig);
                    break;
                  end
                  else if IsEqualGUID(pmt^.majortype, MEDIATYPE_Video) then
                  begin
                    VideoInput := PinList.Items[I];
                    VideoInput.QueryInterface(IID_IAMStreamConfig, VideoStreamConfig);
                    break;
                  end;
                end;
              end;

{              AudioInput := PinList.Items[0];
              if PinList.Count = 2 then
              begin
                VideoInput := PinList.Items[1];
                VideoInput.QueryInterface(IID_IAMStreamConfig, VideoStreamConfig);
              end;
              AudioInput.QueryInterface(IID_IAMStreamConfig, AudioStreamConfig); }
              if Succeeded(QueryInterface(IServiceProvider, ServiceProvider)) then
              begin
                ServiceProvider.QueryService(IID_IWMWriterAdvanced2, IID_IWMWriterAdvanced2, WriterAdvanced2);
                ServiceProvider := nil;
              end;
              if ((FPort > 0) and (FMaxUsers > 0)) then
              if Succeeded(WMCreateWriterNetworkSink(WriterNetworkSink)) then
              begin
                WriterNetworkSink.SetNetworkProtocol(WMT_PROTOCOL_HTTP);
                WriterNetworkSink.SetMaximumClients(FMaxUsers);
                WriterNetworkSink.Open(FPort);
                WriterAdvanced2.AddSink(WriterNetworkSink);
              end;
            end;
            if Assigned(VideoInput) then
            begin
              FBufferPassCallback := TBufferPassCallback.Create(Self);
              VideoInput.QueryInterface(IID_IAMWMBufferPass, BufferPass);
              if Assigned(BufferPass) then
              begin
                BufferPass.SetNotify(FBufferPassCallback);
                BufferPass := nil;
              end;
            end;
          finally
            PinList.Free;
          end;
        end;
      end;
    foRemoving:
      begin
        if Assigned(FFilter) then FFilter.Stop;
        if Assigned(WriterNetworkSink) then
        begin
          WriterNetworkSink.Disconnect;
          WriterNetworkSink.Close;
        end;
        if Assigned(VideoInput) then VideoInput.QueryInterface(IID_IAMWMBufferPass, BufferPass);
        if Assigned(BufferPass) then
        begin
          BufferPass.SetNotify(nil);
          BufferPass := nil;
        end;
        if Assigned(AudioInput) then AudioInput.Disconnect;
        if Assigned(VideoInput) then VideoInput.Disconnect;
      end;
    foRemoved:
      begin
        if Assigned(FBufferPassCallback) then FBufferPassCallback := nil;
        WriterNetworkSink := nil;
        AudioInput        := nil;
        VideoInput        := nil;
        AudioStreamConfig := nil;
        VideoStreamConfig := nil;
        FFilter       := nil;
      end;
  end;
end;

procedure TWMASFWriter.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if ((AComponent = FFilterGraph) and (Operation = opRemove)) then
      FFilterGraph := nil;
end;

procedure TWMASFWriter.SetAutoIndex(Value: Boolean);
var
  ConfigAsfWriter2: IConfigAsfWriter2;
begin
  if Assigned(FFilter) then
  begin
    ConfigAsfWriter2 := (FFilter as IConfigAsfWriter2);
    ConfigAsfWriter2.SetParam(AM_CONFIGASFWRITER_PARAM_AUTOINDEX, Cardinal(Value), 0);
  end;

  FAutoIndex := Value;
end;

procedure TWMASFWriter.SetMultiPass(Value: Boolean);
var
  ConfigAsfWriter2: IConfigAsfWriter2;
begin
  if Assigned(FFilter) then
  begin
    ConfigAsfWriter2 := (FFilter as IConfigAsfWriter2);
    ConfigAsfWriter2.SetParam(AM_CONFIGASFWRITER_PARAM_MULTIPASS, Cardinal(Value), 0);
  end;

  FMultiPass := Value;
end;

procedure TWMASFWriter.SetDontCompress(Value: Boolean);
var
  ConfigAsfWriter2: IConfigAsfWriter2;
begin
  if Assigned(FFilter) then
  begin
    ConfigAsfWriter2 := (FFilter as IConfigAsfWriter2);
    ConfigAsfWriter2.SetParam(AM_CONFIGASFWRITER_PARAM_DONTCOMPRESS, Cardinal(Value), 0);
  end;

  FDontCompress := Value;
end;

procedure TWMASFWriter.SetPort(Value: Cardinal);
var
  ServiceProvider: IServiceProvider;
begin
  if Value = FPort then exit;

  FPort := Value;
{  if Assigned(FFilterGraph) and Succeeded(QueryInterface(IServiceProvider, ServiceProvider)) then
  begin
    ServiceProvider.QueryService(IID_IWMWriterAdvanced2, IID_IWMWriterAdvanced2, WriterAdvanced2);
    ServiceProvider := nil;
  end;

  if ((FPort> 0) and (FMaxUsers > 0)) then
    if Assigned(FFilterGraph) and Succeeded(WMCreateWriterNetworkSink(WriterNetworkSink)) then
    begin
      WriterNetworkSink.SetNetworkProtocol(WMT_PROTOCOL_HTTP);
      WriterNetworkSink.SetMaximumClients(FMaxUsers);
      WriterNetworkSink.Open(FPort);
      WriterAdvanced2.AddSink(WriterNetworkSink);
    end; }
end;

procedure TWMASFWriter.SetMaxUsers(Value: Cardinal);
var
  ServiceProvider: IServiceProvider;
begin
  if Value = FMaxUsers then exit;

  FMaxUsers := Value;
{  if Assigned(FFilterGraph) and Succeeded(QueryInterface(IServiceProvider, ServiceProvider)) then
  begin
    ServiceProvider.QueryService(IID_IWMWriterAdvanced2, IID_IWMWriterAdvanced2, WriterAdvanced2);
    ServiceProvider := nil;
  end;

  if ((FPort> 0) and (FMaxUsers > 0)) then
    if Assigned(FFilterGraph) and Succeeded(WMCreateWriterNetworkSink(WriterNetworkSink)) then
    begin
      WriterNetworkSink.SetNetworkProtocol(WMT_PROTOCOL_HTTP);
      WriterNetworkSink.SetMaximumClients(FMaxUsers);
      WriterNetworkSink.Open(FPort);
      WriterAdvanced2.AddSink(WriterNetworkSink);
    end; }
end;

function TWMASFWriter.GetProfile: TWMProfile;
var
  GUIDProf: TGUID;
  ConfigAsfWriter: IConfigAsfWriter;
begin
  Result := FProfile;
{  if Assigned(FFilterGraph) and Succeeded(QueryInterface(IID_IConfigAsfWriter, ConfigAsfWriter)) then
  begin
    ConfigAsfWriter.GetCurrentProfileGuid(GUIDProf);
    Result := ProfileFromGUID(GUIDProf);
    ConfigAsfWriter := nil;
  end
  else
    Result := FProfile; }
end;

procedure TWMASFWriter.SetProfile(Value: TWMProfile);
var
  FileStream: TFileStream;
  Head: Integer;

  WMProfileManager: IWMProfileManager;
  ProfileData: WideString;
  Profile: IWMProfile;
  ConfigAsfWriter: IConfigAsfWriter;
  H: HResult;
begin
  FProfile := Value;

  if Assigned(FFilterGraph) and Succeeded(QueryInterface(IID_IConfigAsfWriter, ConfigAsfWriter)) then
  begin
    // Set Profile
    case Value.Mode of
      pmSystem:
        begin
          ConfigAsfWriter.ConfigureFilterUsingProfileGuid(WMProfiles8[Value.ProfileSystem]);
        end;
      pmCustom:
        begin
          FileStream := TFileStream.Create(Value.ProfileCustom, fmOpenRead);
          try
            Head := 0;
            SetLength(ProfileData, FileStream.Size div 2);
            FileStream.ReadBuffer(Head, 2);
            if Head = $FEFF then
            begin
              FileStream.Seek(2, soFromBeginning);
              FileStream.ReadBuffer(ProfileData[1], FileStream.Size - 2);
            end;
          finally
            FileStream.Free;
          end;

          WMCreateProfileManager(WMProfileManager);
          WMProfileManager.LoadProfileByData(PWideChar(ProfileData), Profile);

          ConfigAsfWriter.ConfigureFilterUsingProfile(Profile);
          ConfigAsfWriter := nil;
        end;
      pmProfile:
        begin
          H := ConfigAsfWriter.ConfigureFilterUsingProfile(Value.Profile);
          if Failed(H) then exit;
          ConfigAsfWriter := nil;
        end;
    end;
    ConfigAsfWriter := nil;
  end;
end;

{var
  ProfileCount: LongWord;
  ConfigAsfWriter: IConfigAsfWriter;
  WMProfileManager: IWMProfileManager;
  WMProfileManager2: IWMProfileManager2;
  Profile: IWMProfile;

  CProfile: IWMProfile;
  WMStreamConfig: IWMStreamConfig;
  WMMediaProps: IWMMediaProps;
  WMT: TWMMediaType;
  ProfileString: PWideChar;

  H: HResult;
  S: LongWord;
begin
{  if Assigned(FFilterGraph) and Succeeded(QueryInterface(IID_IConfigAsfWriter, ConfigAsfWriter)) then
  begin
    WMCreateProfileManager(WMProfileManager);
    WMProfileManager2 := (WMProfileManager as IWMProfileManager2);
    WMProfileManager2.SetSystemProfileVersion(WMT_VER_8_0);
//    WMProfileManager.GetSystemProfileCount(ProfileCount);
//    ShowMessage(IntToStr(ProfileCount));
    WMProfileManager.LoadSystemProfile(Cardinal(Value), Profile);
//    WMProfileManager.CreateEmptyProfile(WMT_VER_9_0, Profile);
//    ProfileCount := Length('C:\a1.aaa') + 1;
//    WMProfileManager.SaveProfile(Profile, 'C:\a1.aaa', ProfileCount);


{    WMProfileManager.CreateEmptyProfile(WMT_VER_9_0, CProfile);
    CProfile.SetName('WMT_VER_9_1');
    CProfile.SetDescription('WMT_VER_9_1 Description');
    H := CProfile.CreateNewStream(WMMEDIATYPE_Video, WMStreamConfig);
    WMStreamConfig.SetStreamNumber(1);
    WMStreamConfig.SetStreamName('WMT_VER_9_1 Video Stream');
    WMStreamConfig.SetConnectionName('WMT_VER_9_1 Video Connection');
    WMStreamConfig.SetBitrate(700000);
    H := WMStreamConfig.SetBufferWindow(3000);
    WMMediaProps := (WMStreamConfig as IWMMediaProps);
    WMMediaProps.GetMediaType(nil, S);
    ShowMessage(IntToStr(S));
    H := WMMediaProps.GetMediaType(@WMT, S);
    if H = ASF_E_BUFFERTOOSMALL then ShowMessage('ASF_E_BUFFERTOOSMALL');
    ShowMessage(IntToStr(H));

    ShowMessage(IntToStr(WMT.cbFormat));

    WMT.majortype := WMMEDIATYPE_Video;
    ShowMessage(Format('%X', [WMT.subtype.D1]));
    WMT.subtype := WMMEDIASUBTYPE_WMV3;
    ShowMessage(Format('%X', [WMT.subtype.D1]));
    WMT.bFixedSizeSamples := False;
    WMT.bTemporalCompression := False;
    WMT.lSampleSize := 0;
    ShowMessage(Format('%X', [WMT.formattype.D1]));
    WMT.formattype := GUID_NULL;
    WMT.pUnk := nil;
    WMT.cbFormat := 0;
    WMT.pbFormat := 0;

    H := WMMediaProps.SetMediaType(@WMT);

//    if H = E_INVALIDTYPE then ShowMessage('E_INVALIDTYPE');
//    if H = E_OUTOFMEORY then ShowMessage('E_OUTOFMEORY');
    if H = NS_E_INVALID_STREAM then ShowMessage('NS_E_INVALID_STREAM');

    ShowMessage(IntToStr(H));

    H := WMProfileManager.SaveProfile(CProfile, nil, ProfileCount);
//    ProfileCount := Length('C:\a1.aaa') + 1;
    ShowMessage(IntToStr(H));
    ProfileString := AllocMem(ProfileCount);
    H := WMProfileManager.SaveProfile(CProfile, ProfileString, ProfileCount);
//    ShowMessage(IntToStr(H));
}

//    H := WMProfileManager.LoadProfileByData('        <profile version="589824"' +
//'             storageformat="1"' +
//'             name="Bong"' +
//'             description="Streams: 1 audio 1 video">' +
//'                   <streamconfig majortype="{73647561-0000-0010-8000-00AA00389B71}"' +
//'                   streamnumber="1"' +
//'                   streamname="Audio Stream"' +
//'                   inputname="Audio412"' +
//'                   bitrate="320032"' +
//'                   bufferwindow="3000"' +
//'                   reliabletransport="0"' +
//'                   decodercomplexity=""' +
//'                   rfc1766langid="ko"' +
//' >' +
//'             <wmmediatype subtype="{00000161-0000-0010-8000-00AA00389B71}"' +
//'                   bfixedsizesamples="1"' +
//'                   btemporalcompression="0"' +
//'                   lsamplesize="7431">' +
//'           <waveformatex wFormatTag="353"' +
//'                         nChannels="2"' +
//'                         nSamplesPerSec="44100"' +
//'                         nAvgBytesPerSec="40004"' +
//'                         nBlockAlign="7431"' +
//'                         wBitsPerSample="16"' +
//'                         codecdata="008800000F0039E80000"/>' +
//'            </wmmediatype>' +
//'            </streamconfig>' +
//'                   <streamconfig majortype="{73646976-0000-0010-8000-00AA00389B71}"' +
//'                   streamnumber="2"' +
//'                   streamname="Video Stream"' +
//'                   inputname="Video412"' +
//'                   bitrate="700000"' +
//'                   bufferwindow="3000"' +
//'                   reliabletransport="0"' +
//'                   decodercomplexity="AU"' +
//'                   rfc1766langid="ko"' +
//' >' +
//'                     <videomediaprops Maxkeyframespacing="80000000"' +
//'                                     quality="100"/>' +
//'             <wmmediatype subtype="{33564D57-0000-0010-8000-00AA00389B71}"' +
//'                   bfixedsizesamples="0"' +
//'                  btemporalcompression="1"' +
//'                  lsamplesize="0">' +
//'       <videoinfoheader dwbitrate="700000"' +
//'                        dwbiterrorrate="0"' +
//'                        avgtimeperframe="333667">' +
//'        <rcsource left="0"' +
//'                  top="0"' +
//'                  right="320"' +
//'                  bottom="240"/>' +
//'        <rctarget left="0"' +
//'                  top="0"' +
//'                  right="320"' +
//'                  bottom="240"/>' +
//'            <bitmapinfoheader biwidth="320"' +
//'                              biheight="240"' +
//'                              biplanes="1"' +
//'                              bibitcount="24"' +
//'                              bicompression="WMV3"' +
//'                              bisizeimage="0"' +
//'                              bixpelspermeter="0"' +
//'                              biypelspermeter="0"' +
//'                              biclrused="0"' +
//'                              biclrimportant="0"/>' +
//'       </videoinfoheader>' +
//'            </wmmediatype>' +
//'            </streamconfig>' +
//'    </profile>'
//, Profile);
//    if H = E_OUTOFMEMORY then ShowMessage('E_OUTOFMEMORY');
//    if H = E_INVALIDARG then ShowMessage('E_INVALIDARG');
//    ShowMessage(Format('%x', [H]));

{    ConfigAsfWriter.ConfigureFilterUsingProfile(Profile);
    ConfigAsfWriter := nil;
//    Freemem(ProfileString);
  end
  else
    FProfile := Value;
end; }

function TWMASFWriter.GetFileName: WideString;
var
  F: PWideChar;
  FileSinkFilter2: IFileSinkFilter2;
begin
  Result := FFileName;
{  if Assigned(FFilterGraph) and Succeeded(QueryInterface(IID_IFileSinkFilter2, FileSinkFilter2)) then
  begin
    FileSinkFilter2.GetCurFile(F, nil);
    FileSinkFilter2 := nil;
    Result := F;
  end
  else
    Result := FFileName; }
end;

procedure TWMASFWriter.SetFileName(Value: WideString);
var
  FileSinkFilter2: IFileSinkFilter2;
begin
  FFileName := Value;
  if Assigned(FFilterGraph) and Succeeded(QueryInterface(IID_IFileSinkFilter2, FileSinkFilter2)) then
  begin
    FileSinkFilter2.SetFileName(PWideChar(FFileName), nil);
    FileSinkFilter2 := nil;
  end;
end;

function TWMASFWriter.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  Result := inherited QueryInterface(IID, Obj);
  if failed(Result) and Assigned(FFilter) then
    Result := FFilter.QueryInterface(IID, Obj);
end;

// TWMASFTrimmer
constructor TWMASFTrimmer.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FTrimming := False;

  VideoStream := -1;
  AudioStream := -1;

  FProfile := TWMProfile.Create;
  FProfile.FWMASFComponent := Self;

  FAutoIndex := False;
  FMultiPass := False;
  FDontCompress := False;

  CoCreateInstance(CLSID_MediaDet, nil, CLSCTX_INPROC_SERVER, IID_IMediaDet, FMediaDet);
end;

destructor TWMASFTrimmer.Destroy;
begin
  FProfile.Free;

  if Assigned(FMediaDet) then FMediaDet := nil;

  inherited Destroy;
end;

{procedure TWMASFTrimmer.Initialize;
begin
  if Failed(CoCreateInstance(CLSID_WMAsfWriter, nil, CLSCTX_INPROC_SERVER,
                             IBaseFilter, FFilter)) then
  begin
    FFilter := nil;
    raise EAbort.Create('Initialize: Failed to create WMAsfWriter filter!');
  end;
end;

procedure TWMASFTrimmer.UnInitialize;
begin
  if Assigned(FFilter) then FFilter.Stop;
  if Assigned(WriterNetworkSink) then
  begin
    WriterNetworkSink.Disconnect;
    WriterNetworkSink.Close;
  end;

//  if Assigned(AudioInput) then AudioInput.Disconnect;
//  if Assigned(VideoInput) then VideoInput.Disconnect;

  WriterAdvanced2      := nil;
  WriterNetworkSink    := nil;
//  AudioInput           := nil;
//  VideoInput           := nil;
//  AudioStreamConfig    := nil;
//  VideoStreamConfig    := nil;
  FFilter              := nil;
end; }

procedure TWMASFTrimmer.Loaded;
begin
//  if (not (csDesigning in ComponentState)) and (csLoading in ComponentState) then SetProperties;
  inherited Loaded;
end;

function TWMASFTrimmer.GetFilter: IBaseFilter;
begin
  Result := FFilter;
end;

function TWMASFTrimmer.GetName: String;
begin
  Result := Name;
end;

function MapProfileIdToProfile(iProfile: Cardinal; var ppProfile: IWMProfile): HRESULT;
var
  cProfiles: Longword;
  pIWMProfileManager: IWMProfileManager;
  pIPM2: IWMProfileManager2;
  g_WMTVersion: WMT_VERSION;
begin
  g_WMTVersion := WMT_VER_8_0;

  if (@ppProfile = nil) then
  begin
    Result := E_POINTER;
    exit;
  end;

  ppProfile := nil;

  Result := WMCreateProfileManager(pIWMProfileManager);
  if (Failed(Result)) then
  begin
    ShowMessage('MapProfile: Failed to create profile manager!');
    exit;
  end;

  pIPM2 := (pIWMProfileManager as IWMProfileManager2);
  if (pIPM2 = nil) then
  begin
    ShowMessage('MapProfile: Failed to QI IWMProfileManager2!');
    exit;
  end;

  // Set the system profile version (4, 7, 8)
//  ShowMessage(IntToStr(g_WMTVersion));
//  Result := pIPM2.SetSystemProfileVersion(WMT_VER_8_0);
  Result := pIPM2.SetSystemProfileVersion(g_WMTVersion);
  if (Failed(Result)) then
  begin
    ShowMessage('MapProfile: Failed to set system profile version!');
    exit;
  end;

  // Read back the current version to verify
  Result := pIPM2.GetSystemProfileVersion(g_WMTVersion);
  if (Failed(Result)) then
  begin
    ShowMessage('MapProfile: Failed to read system profile version!');
    exit;
  end;

  // How many profile exist for this version
  Result := pIWMProfileManager.GetSystemProfileCount(cProfiles);
  if (Failed(Result)) then
  begin
    ShowMessage('MapProfile: Failed to get system profile count!');
    exit;
  end;

  // Invalid profile requested?
  if (iProfile >= cProfiles) then
  begin
    ShowMessage('MapProfile: Invalid profile!');
    Result := E_INVALIDARG;
    exit;
  end;

  // Load the requested system profile and return its interface
  // in the ppProfile Manager
  Result := pIWMProfileManager.LoadSystemProfile(iProfile, ppProfile);
end;

function TWMASFTrimmer.TrimStart: Boolean;
var
  TargetFileName: WideString;
  TempFileName: WideString;

  Timeline: IAMTimeline;
  SourceObj: IAMTimelineObj;
  TrackObject: IAMTimelineObj;
  AudioGroupObj: IAMTimelineObj;
  VideoGroupObject: IAMTimelineObj;

  Source: IAMTimelineSrc;
  Track: IAMTimelineTrack;
  AudioGroup: IAMTimelineGroup;
  VideoGroup: IAMTimelineGroup;
  AudioComposition: IAMTimelineComp;
  VideoComposition: IAMTimelineComp;
  Renderengine: IRenderEngine;

  Duration: Double;

  Filtergraph: IGraphBuilder;
  GraphBuilder: ICaptureGraphBuilder2;
  FileSinkFilter: IFileSinkFilter;
  MediaControl: IMediaControl;
  MediaEvent: IMediaEvent;
  MediaSeeking: IMediaSeeking;

  PinList: TPinList;
  ServiceProvider: IServiceProvider;

  EventHandle: THandle;
  MSG: TMsg;
  EventCode: LongInt;
  LParam1, LParam2: LONG_PTR;
  StopPos: Int64;
  CurrentPos: Int64;
  TrimPercent: Integer;

  ConfigAsfWriter: IConfigAsfWriter;
  WMProfile: IWMProfile;

  function GetTargetFileName: WideString;
  var
    I: Integer;
    FilePath: WideString;
    FileName: WideString;
  begin
    I := 0;
    FilePath := ExtractFilePath(FFileName);
    repeat
      FileName := ExtractFileName(FFileName) + IntToStr(I);
      Inc(I);
    until FileSearch(FileName, FilePath) = '';
    Result := FilePath + FileName;
  end;

  procedure RenderGroupPins;
  var
    I: Integer;
    Pin: IPin;
    GroupCount: Integer;
  begin
    if Assigned(Timeline) then
    begin
      if Assigned(Renderengine) then
      begin
        // obtain the group count
        Timeline.GetGroupCount(GroupCount);
        // exit the procedure if there are no group(s)
        if GroupCount = 0 then exit;
        // enumerate through the groups & render the pins
        for I := 0 to GroupCount - 1 do
        begin
          if Renderengine.GetGroupOutputPin(I, Pin) = S_OK then
            GraphBuilder.RenderStream(nil, nil, Pin, nil, FFilter);
        end;
      end;
    end;
  end;

begin
  Result := False;
  FTrimming := True;

  if not FileExists(FFileName) then exit;
  if FTimeStart < 0 then exit;
  if FTimeStart >= FTimeStop then exit;

  // instantiate a timeline
  CoCreateInstance(CLSID_AMTimeline, nil, CLSCTX_INPROC_SERVER, IID_IAMTimeline, Timeline);
  if Assigned(TimeLine) then
  begin
    TargetFileName := GetTargetFileName;

    SetFileName(FFileName);

    // create an empty node on the timeline for the video
    Timeline.CreateEmptyNode(VideoGroupObject, TIMELINE_MAJOR_TYPE_GROUP);
    // derive the video group object from the timeline object
    VideoGroup := (VideoGroupObject as IAMTimelineGroup);
    // set the media typez of the video group
    VideoGroup.SetMediaTypeForVB(0);
    // append the video group to the timeline
    Timeline.AddGroup(VideoGroup as IAMTimelineObj);

    // create an empty node on the timeline for the track
    Timeline.CreateEmptyNode(TrackObject, TIMELINE_MAJOR_TYPE_TRACK);
    // obtain a composition from the video group
    VideoComposition := (VideoGroup as IAMTimelineComp);
    // inset the track into the composition
    VideoComposition.VTrackInsBefore(TrackObject, -1);
    // derive the track object
    Track := (TrackObject as IAMTimelineTrack);

    // create an empty node on the timeline for the source clip
    Timeline.CreateEmptyNode(SourceObj, TIMELINE_MAJOR_TYPE_SOURCE);
    // derive the source clip from the timeline object
    Source := (SourceObj as IAMTimelineSrc);
    // query the ui for duration times
    Duration := FTimeStop - FTimeStart;

    // verify start/stop times
    // set the start/stop times to the source clip
    SourceObj.SetStartStop2(0, Duration);
    Source.SetMediaTimes2(FTimeStart, FTimeStop);
    Source.SetMediaName(FFileName);
    // append the source clip to the track
    Track.SrcAdd(SourceObj);

    if AudioStream >= 0 then
    begin
      // create an empty node on the timeline for the audio group
      Timeline.CreateEmptyNode(AudioGroupObj, TIMELINE_MAJOR_TYPE_GROUP);
      // derive the audio group form the timeline object
      AudioGroup := (AudioGroupObj as IAMTimelineGroup);
      // set the media type of the audio group
      AudioGroup.SetMediaTypeForVB(1);
      // append the group to the timeline
      Timeline.AddGroup((AudioGroup as IAMTimelineObj));

      // create an empty node on the timeline for the track
      Timeline.CreateEmptyNode(TrackObject, TIMELINE_MAJOR_TYPE_TRACK);
      // derive a composition from the audio group
      AudioComposition := (AudioGroup as IAMTimelineComp);
      // insetr the track into the composition
      AudioComposition.VTrackInsBefore(TrackObject, -1);
      // derive a track object from the timeline object
      Track := (TrackObject as IAMTimelineTrack);

      // create an empty node for the source clip
      Timeline.CreateEmptyNode(SourceObj, TIMELINE_MAJOR_TYPE_SOURCE);
      // derive a source object from the timeline object
      Source := (SourceObj as IAMTimelineSrc);
      // set the start/stop times from the ui
      SourceObj.SetStartStop2(0, Duration);
      Source.SetMediaTimes2(FTimeStart, FTimeStop);
      Source.SetMediaName(FFileName);
      // add the source to the track
      Track.SrcAdd(SourceObj);
    end;

    // set the recompression format of the video group
    VideoGroup.SetRecompFormatFromSource(Source);

    CoCreateInstance(CLSID_Renderengine, nil, CLSCTX_INPROC_SERVER, IID_IRenderEngine, Renderengine);

    // set the timeline to the render engine
    Renderengine.SetTimelineObject(Timeline);
    // connect-up the render engine
    Renderengine.ConnectFrontEnd;

    // obtain a reference to the filter graph for the timeline
    Renderengine.GetFilterGraph(Filtergraph);

    CoCreateInstance(CLSID_CaptureGraphBuilder2, nil, CLSCTX_INPROC_SERVER, IID_ICaptureGraphBuilder2, GraphBuilder);
    GraphBuilder.SetFiltergraph(Filtergraph);

    // add a file writer and mux filter to the GraphRender
    FileSinkFilter := nil;
    GraphBuilder.SetOutputFileName(CLSID_WMAsfWriter, PWideChar(TargetFileName), FFilter, FileSinkFilter);

    if Assigned(FFilter) then
    begin
      // Set Profile
      SetProfile(FProfile);
      // Set FileName
//      SetFileName(TargetFileName);

      // Set AutoIndex, MultiPass, DontCompress
      SetAutoIndex(FAutoIndex);
      SetMultiPass(FMultiPass);
      SetDontCompress(FDontCompress);

      PinList := TPinList.Create(FFilter);
      try
        if PinList.Count >= 1 then
        begin
          AudioInput := PinList.Items[0];
          if PinList.Count = 2 then
          begin
            VideoInput := PinList.Items[1];
            VideoInput.QueryInterface(IID_IAMStreamConfig, VideoStreamConfig);
          end;
          AudioInput.QueryInterface(IID_IAMStreamConfig, AudioStreamConfig);
          if Succeeded(QueryInterface(IServiceProvider, ServiceProvider)) then
          begin
            ServiceProvider.QueryService(IID_IWMWriterAdvanced2, IID_IWMWriterAdvanced2, WriterAdvanced2);
            ServiceProvider := nil;
          end;
          if ((FPort > 0) and (FMaxUsers > 0)) then
          if Succeeded(WMCreateWriterNetworkSink(WriterNetworkSink)) then
          begin
            WriterNetworkSink.SetNetworkProtocol(WMT_PROTOCOL_HTTP);
            WriterNetworkSink.SetMaximumClients(FMaxUsers);
            WriterNetworkSink.Open(FPort);
            WriterAdvanced2.AddSink(WriterNetworkSink);
          end;
        end;
      finally
        PinList.Free;
      end;

{      ConfigAsfWriter := (FFilter as IConfigAsfWriter);

      MapProfileIdToProfile(11, WMProfile);
      ConfigAsfWriter.ConfigureFilterUsingProfile(WMProfile); }

      // render the output pins & prepare to proceed with smart render }
      RenderGroupPins;

      FFilter.QueryInterface(IID_IMediaSeeking, MediaSeeking);
      FilterGraph.QueryInterface(IID_IMediaControl, MediaControl);
      FilterGraph.QueryInterface(IID_IMediaEvent, MediaEvent);

      if Assigned(FOnProgress) then
      begin
          MediaSeeking.GetDuration(StopPos);
      end;
      MediaControl.Run;

//      MediaEvent.WaitForCompletion(INFINITE, EventCode);
//      MediaEvent.GetEventHandle(OAEVENT(EventHandle));

      while (True) do
      begin
        if not FTrimming then break;
        if Assigned(FOnProgress) then
        begin
          MediaSeeking.GetDuration(StopPos);
          MediaSeeking.GetCurrentPosition(CurrentPos);
          if CurrentPos <> 0 then TrimPercent := Round(CurrentPos / StopPos * 100)
          else TrimPercent := 0;
          FOnProgress(Self, TrimPercent);
        end;
        Application.ProcessMessages;
{        while(MsgWaitForMultipleObjects(
            1,
            EventHandle,
            FALSE,
            INFINITE,
            QS_ALLINPUT) <> WAIT_OBJECT_0) do
        begin

          while (PeekMessage(MSG, 0, 0, 0, Cardinal(TRUE))) do
          begin
            TranslateMessage(MSG);
            DispatchMessage(MSG);
          end;
        end;
        if not FTrimming then break; }

        // Event signaled. See if we're done.
        if Succeeded(MediaEvent.GetEvent(EventCode, LParam1, LParam2, 0)) then
        begin
          MediaEvent.FreeEventParams(EventCode, LParam1, LParam2);
          case EventCode of
            EC_COMPLETE,
            EC_ERRORABORT,
            EC_USERABORT: break
        end;
      end;


{      if Assigned(FOnTrimProgress) then
      begin
        MediaSeeking.GetDuration(TrimDuration);
        CurrentPos := 0;
        TrimPercent := 0;
//        while CurrentPos < TrimDuration do
        while TrimPercent < 100 do
        begin
          MediaSeeking.GetCurrentPosition(CurrentPos);
          if CurrentPos <> 0 then TrimPercent := Round(CurrentPos / TrimDuration * 100)
          else TrimPercent := 0;
          FOnTrimProgress(Self, TrimPercent);
        end;
      end; }
      end;
      MediaControl.Stop;
      if not FTrimming then DeleteFile(TargetFileName);
      if FTrimming and Assigned(FOnProgress) then FOnProgress(Self, 100);

    end;
  end;

  // scrap the render engine
  if Assigned(Renderengine) then Renderengine := nil;
  // clean-up & dereference quartz object(s)
  if Assigned(MediaControl) then MediaControl := nil;
  if Assigned(MediaEvent) then MediaEvent := nil;
  if Assigned(MediaSeeking) then MediaSeeking := nil;
  if Assigned(FilterGraph) then FilterGraph := nil;
  if Assigned(FFilter) then FFilter := nil;
  if Assigned(FileSinkFilter) then FileSinkFilter := nil;
  // clean-up & dereference dexter timeline object(s)
  if Assigned(Timeline) then Timeline := nil;
  if Assigned(SourceObj) then SourceObj := nil;
  if Assigned(TrackObject) then TrackObject := nil;
  if Assigned(AudioGroupObj) then AudioGroupObj := nil;
  if Assigned(VideoGroupObject) then VideoGroupObject := nil;
  // clean-up & dereference dexter timeline object(s)
  if Assigned(Track) then Track := nil;
  if Assigned(Source) then Source := nil;
  if Assigned(AudioGroup) then AudioGroup := nil;
  if Assigned(VideoGroup) then VideoGroup := nil;
  if Assigned(AudioComposition) then AudioComposition := nil;
  if Assigned(VideoComposition) then VideoComposition := nil;

  if FTrimming then
  begin
    TempFileName := GetTargetFileName;
    RenameFile(FFileName, TempFileName);
    RenameFile(TargetFileName, FFileName);
    DeleteFile(TempFileName);
    if Assigned(FOnEndTrim) then FOnEndTrim(Self);
  end;
end;

function TWMASFTrimmer.TrimCancel: Boolean;
begin
  Result := False;
  if FTrimming then
  begin
    FTrimming := False;
    Result := True;
  end;
end;

procedure TWMASFTrimmer.SetAutoIndex(Value: Boolean);
var
  ConfigAsfWriter2: IConfigAsfWriter2;
begin
  if Assigned(FFilter) then
  begin
    ConfigAsfWriter2 := (FFilter as IConfigAsfWriter2);
    ConfigAsfWriter2.SetParam(AM_CONFIGASFWRITER_PARAM_AUTOINDEX, Cardinal(Value), 0);
  end;

  FAutoIndex := Value;
end;

procedure TWMASFTrimmer.SetMultiPass(Value: Boolean);
var
  ConfigAsfWriter2: IConfigAsfWriter2;
begin
  if Assigned(FFilter) then
  begin
    ConfigAsfWriter2 := (FFilter as IConfigAsfWriter2);
    ConfigAsfWriter2.SetParam(AM_CONFIGASFWRITER_PARAM_MULTIPASS, Cardinal(Value), 0);
  end;

  FMultiPass := Value;
end;

procedure TWMASFTrimmer.SetDontCompress(Value: Boolean);
var
  ConfigAsfWriter2: IConfigAsfWriter2;
begin
  if Assigned(FFilter) then
  begin
    ConfigAsfWriter2 := (FFilter as IConfigAsfWriter2);
    ConfigAsfWriter2.SetParam(AM_CONFIGASFWRITER_PARAM_DONTCOMPRESS, Cardinal(Value), 0);
  end;

  FDontCompress := Value;
end;

procedure TWMASFTrimmer.SetPort(Value: Cardinal);
var
  ServiceProvider: IServiceProvider;
begin
  if Value = FPort then exit;

  FPort := Value;
end;

procedure TWMASFTrimmer.SetMaxUsers(Value: Cardinal);
var
  ServiceProvider: IServiceProvider;
begin
  if Value = FMaxUsers then exit;

  FMaxUsers := Value;
end;

function TWMASFTrimmer.GetProfile: TWMProfile;
begin
  Result := FProfile;
end;

procedure TWMASFTrimmer.SetProfile(Value: TWMProfile);
var
  FileStream: TFileStream;
  Head: Integer;

  WMProfileManager: IWMProfileManager;
  ProfileData: WideString;
  Profile: IWMProfile;
  ConfigAsfWriter: IConfigAsfWriter;
begin
  FProfile := Value;

  if Assigned(FFilter) then
  begin
    ConfigAsfWriter := (FFilter as IConfigAsfWriter);
    // Set Profile
    case Value.Mode of
      pmSystem:
      begin
        ConfigAsfWriter.ConfigureFilterUsingProfileGuid(WMProfiles8[Value.ProfileSystem]);
      end;
      pmCustom:
        begin
          FileStream := TFileStream.Create(Value.ProfileCustom, fmOpenRead);
          try
            Head := 0;
            SetLength(ProfileData, FileStream.Size div 2);
            FileStream.ReadBuffer(Head, 2);
            if Head = $FEFF then
            begin
              FileStream.Seek(2, soFromBeginning);
              FileStream.ReadBuffer(ProfileData[1], FileStream.Size - 2);
            end;
          finally
            FileStream.Free;
          end;

          WMCreateProfileManager(WMProfileManager);
          WMProfileManager.LoadProfileByData(PWideChar(ProfileData), Profile);

          ConfigAsfWriter.ConfigureFilterUsingProfile(Profile);
          ConfigAsfWriter := nil;
        end;
    end;
    ConfigAsfWriter := nil;
  end;
end;

function TWMASFTrimmer.GetFileName: WideString;
begin
  Result := FFileName;
end;

procedure TWMASFTrimmer.SetFileName(Value: WideString);
var
  I: Integer;
  OutputStreams: Integer;
  StrStreamType: TGUID;
begin
  FFileName := Value;

  if Assigned(FMediaDet) then
  begin
    if Succeeded(FMediaDet.put_Filename(FileName)) and Succeeded(FMediaDet.get_OutputStreams(OutputStreams)) then
    begin
      VideoStream := -1;
      AudioStream := -1;
      for I := 0 to OutputStreams - 1 do
      begin
        // get the current stream
        FMediaDet.put_CurrentStream(I);
        // obtain the type of stream (audio/video)
        FMediaDet.get_StreamType(StrStreamType);
        // select an action based on the stream type
        if IsEqualGUID(StrStreamType, MEDIATYPE_Video) then VideoStream := I
        else if IsEqualGUID(StrStreamType, MEDIATYPE_Audio) then AudioStream := I;
      end;
    end;
  end;
end;

procedure TWMASFTrimmer.SetTimeStart(Value: Double);
begin
  if Value = FTimeStart then exit;
  if Value < 0 then exit;
//  if Value >= FTimeStop then exit;

  FTimeStart := Value;
end;

procedure TWMASFTrimmer.SetTimeStop(Value: Double);
var
  StreamLength: Double;
begin
  if Value = FTimeStop then exit;
  if Value <= FTimeStart then exit;

{  if Assigned(FMediaDet) then
  begin
    if Succeeded(FMediaDet.put_CurrentStream(VideoStream)) then
      if Succeeded(FMediaDet.get_StreamLength(StreamLength)) then
      begin
        if Value > StreamLength then exit;
      end;
  end; }

  FTimeStop := Value;
end;

{ TWMASFCutter }

{ TWMASFCutter }

function TWMASFCutter.CopyAttribute: HRESULT;
var
  hr : HRESULT;
  wStreamNumber : Word;
  wAttributeCount : Word;
  enumType : WMT_ATTR_DATATYPE;
  cbNameLength : Word;
  cbValueLength : Word;
  pwszName : PWideChar;
  pbValue : PByte;
  i, j : Integer;
begin
  hr := S_OK;
  cbNameLength := 0;
  cbValueLength := 0;
  pwszName := nil;
  pbValue := nil;

  for i := 0 to FStreamCount do
  begin
//    pwszName := nil;
//    pbValue := nil;
    if (i = FStreamCount) then
    begin
      wStreamNumber := 0;
    end
    else
    begin
      wStreamNumber := FStreamNumbers[i];
    end;

    hr := FReaderHeaderInfo.GetAttributeCount(wStreamNumber, wAttributeCount);

    if (Failed(hr)) then Break;

    for j:= 0 to wAttributeCount - 1 do
    begin
      hr := FReaderHeaderInfo.GetAttributeByIndex(  j,
                                                      wStreamNumber,
                                                      nil,
                                                      cbNameLength,
                                                      enumType,
                                                      nil,
                                                      cbValueLength
                                                      );
      if(Failed(hr)) then Break;
{
      pwszName := GetMemory(cbNameLength * 2);
      FillChar(pwszName^, cbNameLength, #0);
      pbValue := GetMemory(cbValueLength);
      FillChar(pbValue^, cbValueLength, #0);
}
      getmem(pwszName, cbNameLength * sizeof(WORD));
//      FillChar(pwszName^, cbNameLength * 2, #0);
      getmem(pbValue, cbValueLength);
//      FillChar(pwszName^, cbNameLength, #0);
{
      SetLength(pwszName, cbNameLength);
      FillChar(pwszName, cbNameLength, #0);
      setLength(pbValue, cbValueLength);
      FillChar(pbValue, cbValueLength, #0);
}
      if ((nil = pwszName) or (nil = pbValue)) then
      begin
        hr := E_OUTOFMEMORY;
        break;
      end;

      hr := FReaderHeaderInfo.GetAttributeByIndex(  j,
                                                      wStreamNumber,
                                                      pwszName,
                                                      cbNameLength,
                                                      enumType,
                                                      pbValue,
                                                      cbValueLength
                                                      );

      if(Failed(hr)) then
      begin
        break;
      end;

      hr := FWriterHeaderInfo.SetAttribute( wStreamNumber,
                                              pwszName,
                                              enumType,
                                              pbValue,
                                              cbValueLength);


      if(E_INVALIDARG = hr) then
        hr := S_OK;

      if(Failed(hr)) then break;

      if(Failed(hr)) then break;

      If pwszName <> nil then freemem(pwszName);
      If pbValue <> nil then freemem(pbValue);
      pwszName := nil;
      pbValue := nil;
{
      FreeMemory(pwszName);
      FreeMemory(pbValue);
}
//      SetLength(pwszName, 0);
//      Finalize(pwszName);
//      pwszName := nil;
//    pbValue := nil;

    end;
    if(Failed(hr)) then break;
  end;
  If pwszName <> nil then freemem(pwszName);
  If pbValue <> nil then freemem(pbValue);
  pwszName := nil;
  pbValue := nil;
  Result := hr;
end;

function TWMASFCutter.CopyCodecInfo: HRESULT;
var
  hr : HRESULT;
  cCodecInfo : DWORD;
  pwszName : PWideChar;
  pwszDescription : PWideChar;
  pbCodecInfo : PByte;
  pReaderHeaderInfo3 : IWMHeaderInfo3;
  pWriterHeaderInfo3 : IWMHeaderInfo3;
  i : integer;
  enumCodecType : WMT_CODEC_INFO_TYPE;
  cchName : Word;
  cchDescription : Word;
  cbCodecInfo : Word;
begin
  hr := S_OK;
  pwszName := nil;
  pwszDescription := nil;
  pbCodecInfo := nil;
  pReaderHeaderInfo3 := nil;
  pWriterHeaderInfo3 := nil;

//  repeat
    hr := FReaderHeaderInfo.QueryInterface( IID_IWMHeaderInfo3,
                                              pReaderHeaderInfo3);
    if(Failed(hr)) then
    begin
//      break;
      result := hr;
    end;

    hr := FWriterHeaderInfo.QueryInterface( IID_IWMHeaderInfo3,
                                              pWriterHeaderInfo3);

    if(Failed(hr)) then
    begin
//      break;
      result := hr;
    end;

    hr := pReaderHeaderInfo3.GetCodecInfoCount(cCodecInfo);

    if(Failed(hr)) then
    begin
//      break;
      result := hr;
    end;

    for i:=0 to cCodecInfo - 1 do
    begin
//      pwszName := nil;
//      pwszDescription := nil;
//      pbCodecInfo := nil;
      cchName := 0;
      cchDescription := 0;
      cbCodecInfo := 0;


      hr := pReaderHeaderInfo3.GetCodecInfo(i, cchName, nil,
                                            cchDescription, nil, enumCodecType,
                                            cbCodecInfo, nil);

      if(Failed(hr)) then
      begin
        break;
      end;

      getmem(pwszName, cchName * sizeof(WORD));
      getmem(pwszDescription, cchDescription * sizeof(WORD));
      getmem(pbCodecInfo, cbCodecInfo);

      if( (nil = pwszName) or (nil = pwszDescription) or (nil = pbCodecInfo)) then
      begin
        hr := E_OUTOFMEMORY;
        Break;
      end;

      hr := pReaderHeaderInfo3.GetCodecInfo(i, cchName, pwszName,
                                            cchDescription, pwszDescription, enumCodecType,
                                            cbCodecInfo, pbCodecInfo);

      if(Failed(hr)) then
      begin
        break;
      end;

      hr := pWriterHeaderInfo3.AddCodecInfo(pwszName, pwszDescription, enumCodecType,
                                            cbCodecInfo, pbCodecInfo);

      if(Failed(hr)) then
      begin
        break;
      end;

      If pwszName <> nil then freemem(pwszName);
      If pwszDescription <> nil then freemem(pwszDescription);
      if pbCodecInfo <> nil then freemem(pbCodecInfo);
      pwszName := nil;
      pwszDescription := nil;
      pbCodecInfo := nil;
    end;
//  until (False);

  If pwszName <> nil then freemem(pwszName);
  If pwszDescription <> nil then freemem(pwszDescription);
  if pbCodecInfo <> nil then freemem(pbCodecInfo);
  pwszName := nil;
  pwszDescription := nil;
  pbCodecInfo := nil;
  pReaderHeaderInfo3 := nil;
  pWriterHeaderInfo3 := nil;

  Result := hr;
end;

function TWMASFCutter.CopyScriptInHeader: HRESULT;
var
  hr : HRESULT;
  cScript : Word;
  pwszType : PWideChar;
  pwszCommand : PWideChar;
  cnsScriptTime : Int64;
  i : integer;
  cchTypeLen : Word;
  cchCommandLen : Word;
begin
  hr := S_OK;
  cScript := 0;
  pwszType := nil;
  pwszCommand := nil;
  cnsScriptTime := 0;

  hr := FReaderHeaderInfo.GetScriptCount(cScript);

  if(Failed(hr)) then result := hr;

{
  if(cScript = 0) then
  begin
    result := S_FALSE;
    exit;
  end;
}

  for i := 0 to cScript -1 do
  begin
    cchTypeLen := 0;
    cchCommandLen := 0;

    hr := FReaderHeaderInfo.GetScript( i,
                                         nil,
                                         cchTypeLen,
                                         nil,
                                         cchCommandLen,
                                         cnsScriptTime
                                         );

    if(Failed(hr)) then break;

    getmem(pwszType, cchTypeLen * sizeof(WORD));
//    FillChar(pwszType^, cchTypeLen * , #0);

    getmem(pwszCommand, cchCommandLen * sizeof(WORD));

//    pwszType := GetMemory(cchTypeLen * 2);
//    FillChar(pwszType^, cchTypeLen, #0);
//    pwszCommand := GetMemory(cchCommandLen * 2);
//    FillChar(pwszCommand^, cchCommandLen, #0);


{
    SetLength(pwszType, cchTypeLen);
    SetLength(pwszCommand, cchCommandLen);
}
    if ((pwszType = nil) or (pwszCommand = nil)) then
    begin
      hr := E_OUTOFMEMORY;
      break;
    end;

    hr := FReaderHeaderInfo.GetScript(i,
                                        pwszType,
                                        cchTypeLen,
                                        pwszCommand,
                                        cchCommandLen,
                                        cnsScriptTime);
    if(Failed(hr)) then break;

    hr := FWriterHeaderInfo.AddScript(pwszType,
                                        pwszCommand,
                                        cnsScriptTime);


    if(Failed(hr)) then break;

    if pwszType <> nil then freemem(pwszType);
    if pwszCommand <> nil then freemem(pwszCommand);
    pwszType    := nil;
    pwszCommand := nil;
    cchTypeLen    := 0 ;
    cchCommandLen := 0 ;

    FreeMemory(pwszType);
    FreeMemory(pwszCommand);
  end;
  if pwszType <> nil then freemem(pwszType);
  if pwszCommand <> nil then freemem(pwszCommand);
  pwszType    := nil;
  pwszCommand := nil;
  result := hr;
end;

constructor TWMASFCutter.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSyncReader := nil;
  FAudioStreamNumber := 0;
  FVideoStreamNumber := 0;
  FStart := 0;
  FEnd := 0;
  FIsCompressed := False;
  FIsAudioStream := True;
  FIsVideoStream := True;
  FRangeInFrames := False;
  FProfile := nil;
end;

function TWMASFCutter.CreateWriter(const AOutputFile, AOutputFile1: PWideChar; var AProfile: IWMProfile): HRESULT;
var
  i : integer;
  wOutputFile : WideChar;
  hr : hresult;
  dwInputCount : DWORD;
begin
  dwInputCount := 0;
  hr := S_OK;

  hr := WMCreateWriter(nil, FWriter);
  if (Failed(hr)) then
  begin
    result := hr;
    exit
  end;

  hr := FWriter.QueryInterface(IID_IWMWriterAdvanced, FWriterAdvanced);
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  hr := FWriter.QueryInterface(IID_IWMHeaderInfo, FWriterHeaderInfo);
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  hr := FWriter.SetProfile(AProfile);
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  hr := FWriter.GetInputCount(dwInputCount);
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  for i := 0 to dwInputCount-1 do
  begin
    hr := FWriter.SetInputProps(i, nil);
    if (Failed(hr)) then
    begin
      result := hr;
      exit;
    end;
  end;

//  @wOutputFile := @OutputFile;
  hr := FWriter.SetOutputFilename(AOutputFile);
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;
end;


destructor TWMASFCutter.Destroy;
var
  HR : HRESULT;
begin
  HR := S_OK;
  if FWriter <> nil then
    HR := FWriter.EndWriting();
//  If (Failed(hr)) then
//    result := hr;

  if (FSyncReader <> nil) then
  begin
    HR := FSyncReader.Close;
  end;

  inherited Destroy;
end;

function TWMASFCutter.GetProfileInfo: HResult;
var
  pStreamConfig : IWMStreamConfig;
  pMediaProperty : IWMMediaProps;
  hr : HRESULT;
  i : integer;
begin
  hr := S_OK;
  pStreamConfig := nil;
  pMediaProperty := nil;

  hr := FSyncReader.QueryInterface(IID_IWMProfile, FProfile);
  if Failed(hr) then result := hr;

  hr := FProfile.GetStreamCount(FStreamCount);
  if Failed(hr) then result := hr;

  SetLength(FStreamTypeGUIDs, FStreamCount);

  SetLength(FStreamNumbers, FStreamCount);

  if((nil = FStreamNumbers) or (nil = FStreamTypeGUIDs)) then
  begin
    hr := E_OUTOFMEMORY;
    result := hr;
  end;

  for i := 0 to FStreamCount-1 do
  begin
    hr := FProfile.GetStream(i, pStreamConfig);
    if(Failed(hr)) then
      break;

// i 번째
    hr := pStreamConfig.GetStreamNumber(FStreamNumbers[i]);
    if(Failed(hr)) then
      break;

// True?
    hr := FSyncReader.SetReadStreamSamples(FStreamNumbers[i], False);
    if(Failed(hr)) then
      break;

    hr := pStreamConfig.QueryInterface(IID_IWMMediaProps, pMediaProperty);
    if(Failed(hr)) then
      break;

    hr := pMediaProperty.GetType(FStreamTypeGUIDs[i]);
    if(Failed(hr)) then
      break;

    pMediaProperty := nil;
    pStreamConfig := nil;
  end;
  pMediaProperty := nil;
  pStreamConfig := nil;

  result := hr;

end;

function TWMASFCutter.GetStreamNumbers(var AProfile: IWMProfile): HRESULT;
var
  hr : HRESULT;
  pStream : IWMStreamConfig;
  dwStreams : DWORD;
  pguidStreamType : TGUID;
  i : integer;
  wStreamNumber : Word;
begin
  hr := S_OK;
  pStream := nil;
  dwStreams := 0;

  if (nil = AProfile) then
    result := E_INVALIDARG;

  hr := AProfile.GetStreamCount(dwStreams);
  if (Failed(hr)) then result := hr;

  FAudioStreamNumber := 0;
  FVideoStreamNumber := 0;

  for i := 0 to dwStreams -1 do
  begin
    hr := AProfile.GetStream(i, pStream);
    if (Failed(hr)) then
    begin
      ShowMessage('Could not get Stream');
      Break;
    end;

    wStreamNumber := 0;

    hr := pStream.GetStreamNumber(wStreamNumber);
    if (Failed(hr)) then
    begin
      ShowMessage('Could not get Stream');
      Break;
    end;


    hr := pStream.GetStreamType(pguidStreamType);
    if (Failed(hr)) then
    begin
      ShowMessage('Could not get Stream');
      Break;
    end;

    if IsEqualGUID(WMMEDIATYPE_Audio, pguidStreamType) then
    begin
      FAudioStreamNumber := wStreamNumber;
    end
    else if IsEqualGUID(WMMEDIATYPE_Video, pguidStreamType) then
    begin
      FVideoStreamNumber := wStreamNumber;
    end;
    pStream := nil;
  end;
  result := hr;
end;

function TWMASFCutter.Open(const AInputFile, AOutputFile: PWideChar): HRESULT;
var
  hr : HRESULT;
  Profile : IWMProfile;
begin
  hr := S_OK;

  if( FSyncReader = nil) then
    hr := WMCreateSyncReader(nil, WMT_RIGHT_PLAYBACK, FSyncReader);

  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

//  CreateFile()
//  m_pStream := nil;
{
  m_pStream := TCROStream.Create;

  if (nil = m_pStream) then
  begin
    result := hr;
    exit;
  end;

  hr := m_pStream.Open(InputFile);

  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;
}
  hr := FSyncReader.QueryInterface(IID_IWMHeaderInfo, FReaderHeaderInfo);

  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  hr := FSyncReader.Open(AInputFile);

  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

//  FSyncReader.Open('C:\anycallminiskirt.wmv');

//  hr := FSyncReader.OpenStream(m_pStream);
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  Profile := nil;

  hr := FSyncReader.QueryInterface(IID_IWMProfile, Profile);
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

 	hr := GetProfileInfo();

  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  hr := CreateWriter(AOutputFile, AOutputFile, Profile);
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

// 모든 속성을 복사
  hr := CopyAttribute();
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

// 카피 코덱의 정보
  hr := CopyCodecInfo();
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

// 스크립트 헤더 복사
  hr := CopyScriptInHeader();
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  hr :=  FWriter.BeginWriting();
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  hr := GetStreamNumbers(Profile);
  Profile := nil;
  if (Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  result := hr;
end;

function TWMASFCutter.SetParams(AStart, AEnd: DWORD; AIsCompressed, AAudioPresent, AVideoPresent, ARangeInFrames: Boolean): HRESULT;
var
  hr : HRESULT;
begin
  hr := S_OK;
{
  Start := 0;
  End := 0;
  FIsCompressed := False;
  fAudioPresent := True;
  fVideoPresent := True;
  fRangeInFrames := False;
}
  if ((0 <> AEnd) and (AEnd <= AStart)) then
  begin
    result := E_INVALIDARG;
  end;

  FStart := AStart;
  FEnd := AEnd;
  FIsCompressed := AIsCompressed;
  FIsAudioStream := AAudioPresent;
  FIsVideoStream := AVideoPresent;
  FRangeInFrames := ARangeInFrames;

  Result := hr;
end;

function TWMASFCutter.ReadWriteSamples(): HRESULT;
var
  hr : HRESULT;
  pSample : INSSBuffer;
  wStream: WORD;
  wmtSS : WMT_STREAM_SELECTION;
  cnsSampleTime, cnsPrevSampleTime, cnsDuration : Int64;
  dwFlags, dwOutputNum, dwVideoSamplesCnt, dwAudioSamplesCnt : DWORD;
  qwDuration : Int64;
  wStreamNum : WORD;

  Percent: Integer;
begin
  hr := S_OK;
  pSample := nil;
  wStream := 1;
  wmtSS := WMT_ON;
  cnsSampleTime := 0;
  cnsPrevSampleTime := 0;
  cnsDuration := 0;
  dwFlags := 0;
  dwOutputNum := 0;
  wStreamNum := 0;
  dwVideoSamplesCnt := 0;
  dwAudioSamplesCnt := 0;


  if ( 0 <> FAudioStreamNumber) then
  begin
    if(FIsAudioStream) then
    begin
      wmtSS := WMT_ON;
    end
    else begin
      wmtSS := WMT_OFF;
    end;

    hr := FSyncReader.SetStreamsSelected(1, @FAudioStreamNumber, @wmtSS);
    if Failed(hr) then result := hr;

    hr := FSyncReader.SetReadStreamSamples(FAudioStreamNumber, True);
    if Failed(hr) then result := hr;
  end;

  if ( 0 <> FVideoStreamNumber) then
  begin
    if (FIsVideoStream) then
    begin
      wmtSS := WMT_ON;
    end
    else begin
      wmtSS := WMT_OFF;
    end;

    hr:= FSyncReader.SetStreamsSelected(1, @FVideoStreamNumber, @wmtSS);
    if Failed(hr) then result := hr;

    hr := FSyncReader.SetReadStreamSamples(FVideoStreamNumber, TRUE);
    if Failed(hr) then result := hr;

    if (FRangeInFrames) then
    begin
      qwDuration := 0;

      if( 0 <> FEnd) then
        qwDuration := FEnd - FStart;

      hr := FSyncReader.SetRangeByFrame(FVideoStreamNumber, FStart, qwDuration);
      if Failed(hr) then result := hr;
    end;
  end;

  if ((0 = FVideoStreamNumber) or (not FRangeInFrames) and (0 <> FVideoStreamNumber)) then
  begin
    qwDuration := 0;
    if (0 <> FEnd) then
    begin
      qwDuration := ( FEnd - FStart) * 10000;
    end;
    // 시작 하는 타임 설정
    hr := FSyncReader.SetRange(FStart * 10000, qwDuration);
    if Failed(hr) then result := hr;
  end;

    hr := FSyncReader.GetNextSample(0, pSample, cnsSampleTime, cnsDuration,
                            dwFlags, dwOutputNum, wStreamNum);

  FStart := cnsSampleTime div 10000;

  if ((0 = FVideoStreamNumber) or (not FRangeInFrames) and (0 <> FVideoStreamNumber)) then
  begin
    qwDuration := 0;
    if (0 <> FEnd) then
    begin
      qwDuration := ( FEnd - FStart) * 10000;
    end;
    // 시작 하는 타임 설정
    hr := FSyncReader.SetRange(FStart * 10000, qwDuration);
    if Failed(hr) then result := hr;
  end;

  while (Succeeded(hr)) do
  begin
    hr := FSyncReader.GetNextSample(0, pSample, cnsSampleTime, cnsDuration,
                            dwFlags, dwOutputNum, wStreamNum);

    if(Failed(hr)) then
    begin
      if(NS_E_NO_MORE_SAMPLES = hr) then
      begin
        Percent := 100;
        if Assigned(FOnProgressEvent) then FOnProgressEvent(Self, Percent);
        hr := S_OK;
        m_qwFirstTime := cnsPrevSampleTime;
        break;
      end
      else begin
        result := hr;
      end;
    end;

    cnsPrevSampleTime := cnsSampleTime;

    if( 0 = dwVideoSamplesCnt) and ( 0 = dwAudioSamplesCnt) then
    begin
      if(cnsPrevSampleTime <> 0) then
      begin
        m_qwTempTime := cnsSampleTime - m_qwFirstTime;
        m_qwStartTime := m_qwStartTime + m_qwTempTime;
      end;
    end;

    if(FVideoStreamNumber = wStreamNum) then
    begin
      inc(dwVideoSamplesCnt, 1);
    end
    else if(FAudioStreamNumber = wStreamNum) then
    begin
      inc(dwAudioSamplesCnt, 1);
    end;

//    if(FAudioStreamNumber = wStreamNum) then
//    begin
//      FWriter.WriteSample()


// --- 2009-10-30 기무사에서 발견된 오류 - 처음 몇 초간 영상이 정지됨
// --- 실제 시작하는 SampleTime이 더 적을 수 있다.
    if (cnsSampleTime >= FStart* 10000) and (cnsSampleTime <= FEnd * 10000) then
// ---
    begin
      hr := FWriterAdvanced.WriteStreamSample(wStreamNum,
                                             cnsSampleTime - m_qwStartTime,
                                             0,
                                             cnsDuration,
                                             dwFlags,
                                             pSample);
    end;

    Percent := Round((cnsSampleTime / 10000 - FStart) / (FEnd - FStart) * 100);
//    Form1.Caption := IntToStr(Percent);
    if Assigned(FOnProgressEvent) then FOnProgressEvent(Self, Percent);
//    pSample._Release;
//    end;
//    pSample._Release;
  end;
end;

function TWMASFCutter.Close: HRESULT;
var
  hr : hresult;
begin
  hr := FWriter.EndWriting();

  if(Failed(hr)) then
  begin
    result := hr;
    exit;
  end;

  if(nil <> FSyncReader) then
    hr := FSyncReader.Close;

  if(FAILED(hr)) then
  begin
    result := hr;
    exit;
  end;

  FProfile := nil;
  FReaderHeaderInfo := nil;
  FSyncReader := nil;
  FWriterHeaderInfo := nil;
  FWriterAdvanced := nil;
  FWriter := nil;
  FStreamTypeGUIDs := nil;
  FStreamNumbers := nil;

  result := hr;
end;

// TWMASFProp
constructor TWMASFProp.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FMetaEditor := nil;
  FHeaderInfo := nil;
  FHeaderInfo3 := nil;

  FOpenEvent := CreateEvent(nil, True, False, nil);
  FCloseEvent := CreateEvent(nil, True, False, nil);
end;

destructor TWMASFProp.Destroy;
begin
  if FFileName <> '' then Close;

  FMetaEditor := nil;
  FHeaderInfo := nil;
  FHeaderInfo3 := nil;
  CloseHandle(FOpenEvent);
  CloseHandle(FCloseEvent);

  inherited Destroy;
end;

function TWMASFProp.GetTitle: WideString;
begin
  Result := GetAttribute('Title');
end;

function TWMASFProp.GetAuthor: WideString;
begin
  Result := GetAttribute('Author');
end;

function TWMASFProp.GetCopyright: WideString;
begin
  Result := GetAttribute('Copyright');
end;

function TWMASFProp.GetDescription: WideString;
begin
  Result := GetAttribute('Description');
end;

function TWMASFProp.GetRating: WideString;
begin
  Result := GetAttribute('Rating');
end;

procedure TWMASFProp.SetFileName(Value: WideString);
var
  HR: HResult;
begin
  if FFileName <> Value then
  begin
    if FFileName <> '' then HR := Close;
    if Failed(HR) then exit;

    HR := Open(PWideChar(Value));
    if Failed(HR) then exit;

    FFileName := Value;
  end;
end;

procedure TWMASFProp.SetTitle(Value: WideString);
begin
  if FTitle <> Value then
    if Succeeded(SetAttribute('Title', Value)) then FTitle := Value;
end;

procedure TWMASFProp.SetAuthor(Value: WideString);
begin
  if FAuthor <> Value then
    if Succeeded(SetAttribute('Author', Value)) then FAuthor := Value;
end;

procedure TWMASFProp.SetCopyright(Value: WideString);
begin
  if FCopyright <> Value then
    if Succeeded(SetAttribute('Copyright', Value)) then FCopyright := Value;
end;

procedure TWMASFProp.SetDescription(Value: WideString);
begin
  if FDescription <> Value then
    if Succeeded(SetAttribute('Description', Value)) then FDescription := Value;
end;

procedure TWMASFProp.SetRating(Value: WideString);
begin
  if FRating <> Value then
    if Succeeded(SetAttribute('Rating', Value)) then FRating := Value;
end;

function TWMASFProp.Open(AFileName: PWideChar): HResult;
begin
  Result := OpenFileWithEditor(AFileName);
end;

function TWMASFProp.OpenFileWithEditor(AFileName: PWideChar): HResult;
begin
  Result := WMCreateEditor(FMetaEditor);
  if Failed(Result) then exit;

  Result := FMetaEditor.Open(AFileName);
  if Failed(Result) then exit;

  Result := FMetaEditor.QueryInterface(IID_IWMHeaderInfo, FHeaderInfo);
  if Failed(Result) then exit;

  Result := FMetaEditor.QueryInterface(IID_IWMHeaderInfo3, FHeaderInfo3);
  if Failed(Result) then exit;
end;

function TWMASFProp.Close: HResult;
begin
  Result := FMetaEditor.Flush;
  if Failed(Result) then exit;

  Result := FMetaEditor.Close;
end;

function TWMASFProp.GetAttribute(AAttrName: WideString): WideString;
var
  HR: HResult;
  StreamNum : Word;
  AttrDataType: TWMTAttrDataType;
  Attr: PWideChar;
  AttrLen: Word;
begin
  if not Assigned(FHeaderInfo) then exit;

  StreamNum := 0;
  HR := FHeaderInfo.GetAttributeByName(StreamNum, PWideChar(AAttrName), AttrDataType, nil, AttrLen);
  if Failed(HR) then exit;

  GetMem(Attr, AttrLen);
  try
    HR := FHeaderInfo.GetAttributeByName(StreamNum, PWideChar(AAttrName), AttrDataType, PByte(Attr), AttrLen);
    if Failed(HR) then exit;
    Result := WideString(Attr);
  finally
    FreeMem(Attr);
  end;
end;

function TWMASFProp.SetAttribute(AAttrName, AAttrValue: WideString): HResult;
var
  StreamNum : Word;
  Attr: PWideChar;
  AttrLen: Word;
begin
  Result := E_FAIL;
  if not Assigned(FHeaderInfo) then exit;

  StreamNum := 0;
//  GetMem(Attr, Length(AAttrValue) + 1);
  try
    Attr := StringToOleStr(AAttrValue);
    AttrLen := (Length(Attr) + 1) * SizeOf(WChar);
    Result := FHeaderInfo.SetAttribute(StreamNum, PWideChar(AAttrName), WMT_TYPE_STRING, PByte(Attr), AttrLen);
  finally
//    FreeMem(Attr);
  end;
end;

function TWMASFProp.OnSample(dwOutputNum: Cardinal; cnsSampleTime,
  cnsSampleDuration: Int64; dwFlags: Cardinal; pSample: INSSBuffer;
  pvContext: Pointer): HResult;
begin
  Result := S_OK;
end;

function TWMASFProp.OnStatus(Status: WMT_STATUS; hr: HResult;
  dwType: WMT_ATTR_DATATYPE; pValue: PByte; pvContext: Pointer): HResult;
begin
  case Status of
    WMT_OPENED: SetEvent(FOpenEvent);
    WMT_CLOSED: SetEvent(FCloseEvent);
  end;
  Result := S_OK;
end;

function TWMASFProp.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  Result := E_NOINTERFACE;
end;

// TVMROptions
constructor TVMROptions.Create(AOwner: TWMVideoScreen);
begin
  FPreferences := [vpForceMixer];
  FStreams := 4;
  FOwner   := AOwner;
  FMode    := vmrWindowed;
  FKeepAspectRatio := True;
end;

procedure TVMROptions.SetStreams(Streams: cardinal);
begin
  if Streams in [1..16] then FStreams := Streams else FStreams := 1;
  with FOwner do
  begin
    if (mode <> vmVMR7) or (mode <> vmVMR9) or (FilterGraph = nil) then exit;
    if not FilterGraph.Active then exit;
    // need to reconnect
    FilterGraph.RemoveFilter(FOwner);
    FilterGraph.AddFilter(FOwner);
  end;
end;

procedure TVMROptions.SetPreferences(Preferences: TVMRPreferences);
begin
  FPreferences := Preferences;
  with FOwner do
  begin
    if (mode <> vmVMR7) or (mode <> vmVMR9) or (FilterGraph = nil) then exit;
    if not FilterGraph.Active then exit;
    // need to reconnect
    FilterGraph.RemoveFilter(FOwner);
    FilterGraph.AddFilter(FOwner);
  end;
end;

procedure TVMROptions.SetMode(AMode: TVMRVideoMode);
begin
  FMode := AMode;
  with FOwner do
  begin
    if (mode <> vmVMR7) or (mode <> vmVMR9) or (FilterGraph = nil) then exit;
    if not FilterGraph.Active then exit;
    // need to reconnect
    FilterGraph.RemoveFilter(FOwner);
    FilterGraph.AddFilter(FOwner);
  end;
end;

procedure TVMROptions.SetKeepAspectRatio(Keep: Boolean);
var AspectRatioControl: IVMRAspectRatioControl9;
begin
  FKeepAspectRatio := Keep;
  case Mode of
    vmrWindowed, vmrWindowless:
      begin
        if (FOwner.FMode = vmVMR7) then
        begin
          if Succeeded(FOwner.QueryInterface(IVMRAspectRatioControl, AspectRatioControl)) then
          case Keep of
            True: AspectRatioControl.SetAspectRatioMode(VMR_ARMODE_LETTER_BOX);
            False: AspectRatioControl.SetAspectRatioMode(VMR_ARMODE_NONE);
          end;
        end
        else if (FOwner.FMode = vmVMR9) then
        begin
          if Succeeded(FOwner.QueryInterface(IVMRAspectRatioControl9, AspectRatioControl)) then
          case Keep of
            True: AspectRatioControl.SetAspectRatioMode(VMR_ARMODE_LETTER_BOX);
            False: AspectRatioControl.SetAspectRatioMode(VMR_ARMODE_NONE);
          end;
        end;
      end;
    vmrRenderless: {TODO};
  end;
end;

// TWMVideoScreen
constructor TWMVideoScreen.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FVMROptions:= TVMROptions.Create(self);
  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents,
  csDoubleClicks, csReflector];
  TabStop   := True;
  Height    := 120;
  Width     := 160;
  Color     := $000000;
  FIsFullScreen := False;
  FKeepAspectRatio := True;

  FIsVideoWindow := True;

//  Initialize;
end;

destructor TWMVideoScreen.Destroy;
begin
  FVMROptions.Free;

//  UnInitialize;
  FilterGraph := nil;
  inherited destroy;
end;

{procedure TWMVideoScreen.Initialize;
var
//  EnumPins: TPinList;
  VMRFilterConfig: IVMRFilterConfig9;
  VMRSurfaceAllocatorNotify: IVMRSurfaceAllocatorNotify9;
  VMRSurfaceAllocator: IVMRSurfaceAllocator9;
  MyPrefs: TVMRPreferences;
  APrefs: cardinal;
  i: Integer;
  CW: Word;
  hr: HResult;

  procedure UpdatePreferences;
  begin
    // VMR9 preferences
    MyPrefs := FVMROptions.FPreferences - [vpForceMixer];
    VMRFilterConfig.SetRenderingPrefs(PByte(@MyPrefs)^);
    APrefs := 0;
    VMRFilterConfig.GetRenderingPrefs(APrefs);
    if (vpForceMixer in FVMROptions.FPreferences) then
      FVMROptions.FPreferences := PVMRPreferences(@APrefs)^ + [vpForceMixer]
    else
      FVMROptions.FPreferences := PVMRPreferences(@APrefs)^;
  end;
begin
  case mode of
    vmVMR:
      begin
        CW := Get8087CW;
        try
          CoCreateInstance(CLSID_VideoMixingRenderer9, nil, CLSCTX_INPROC, IID_IBaseFilter, FFilter);
          FFilter.QueryInterface(IVMRFilterConfig9, VMRFilterConfig);
          case FVMROptions.Mode of
          vmrWindowed: VMRFilterConfig.SetRenderingMode(VMR9Mode_Windowed);
          vmrWindowless: VMRFilterConfig.SetRenderingMode(VMR9Mode_Windowless);
          vmrRenderless:
            begin
              if (FAllocatorClass = nil) then
                ShowMessage('Allocator class not Set.');

              FCurrentAllocator := FAllocatorClass.Create(hr, Handle);
              if failed(hr) then
              begin
                ShowMessage('Error Creating Allocator');
              end;

              VMRFilterConfig.SetRenderingMode(VMR9Mode_Renderless);
              FFilter.QueryInterface(IID_IVMRSurfaceAllocatorNotify9, VMRSurfaceAllocatorNotify);
              FCurrentAllocator.QueryInterface(IID_IVMRSurfaceAllocator9, VMRSurfaceAllocator);

              VMRSurfaceAllocatorNotify.AdviseSurfaceAllocator(FRenderLessUserID, VMRSurfaceAllocator);
              VMRSurfaceAllocator._AddRef; // manual increment;
              VMRSurfaceAllocator.AdviseNotify(VMRSurfaceAllocatorNotify);
            end;
          end;
          VMRFilterConfig := nil;
        finally
          Set8087CW(CW);
        end;

        if (FFilter <> nil) then
          if FFilter.QueryInterface(IVMRFilterConfig9, VMRFilterConfig) = S_OK then
          begin
            if (FVMROptions.FStreams <> 4)
              or (vpForceMixer in FVMROptions.FPreferences) then
            begin
              VMRFilterConfig.SetNumberOfStreams(FVMROptions.FStreams);
              VMRFilterConfig.GetNumberOfStreams(FVMROptions.FStreams);
            end;


            case FVMROptions.Mode of
              vmrWindowed   :
                begin
                  FFilter.QueryInterface(IVideoWindow, FVideoWindow);
                  UpdatePreferences;
                end;
              vmrWindowless :
                begin
                  FFilter.QueryInterface(IVMRWindowlessControl9, FWindowLess);
                  FWindowLess.SetVideoClippingWindow(Handle);
                  UpdatePreferences;
                  Resize;
                end;
              vmrRenderless :
                begin
                  //Assert(False, 'not yet imlemented.');
                  //CheckDSError(FFilter.QueryInterface(IVMRWindowlessControl9, FWindowLess));
                  //CheckDSError(FWindowLess.SetVideoClippingWindow(Handle));
                end;

            end;
            VMRFilterConfig := nil;
            VMROptions.SetKeepAspectRatio(VMROptions.FKeepAspectRatio);
          end;
      end;
    vmNormal:
      begin
        CoCreateInstance(CLSID_VideoRenderer, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter, FFilter);
        FFilter.QueryInterface(IVideoWindow, FVideoWindow);
      end;
  end;
end;

procedure TWMVideoScreen.UnInitialize;
var
  I: Integer;
  EnumPins: TPinList;
begin
  if FFilter <> nil then
  begin
    // it's important to stop and disconnect the filter before removing the VMR filter.
    FFilter.Stop;
      EnumPins := TPinList.Create(FFilter);
    if EnumPins.Count > 0 then
      for i := 0 to EnumPins.Count - 1 do
        EnumPins.Items[i].Disconnect;
    EnumPins.Free;
    if (FCurrentAllocator <> nil) and (mode = vmVMR) and (VMROptions.Mode = vmrRenderless) then
    begin
      IUnKnown(FCurrentAllocator)._Release;
      FCurrentAllocator := nil;
    end;
  end;

  FVideoWindow := nil;
  FWindowLess := nil;
  FFilter := nil;
end; }

procedure TWMVideoScreen.SetVideoMode(AMode: TVideoMode);
begin
  if (AMode in [vmVMR7, vmVMR9]) and (not CheckVMR(AMode))
    then FMode := vmNormal
    else FMode := AMode;
  if FilterGraph = nil then exit;
  if not FilterGraph.Active then exit;
  // need to reconnect
  FilterGraph.RemoveFilter(Self);
//  UnInitialize;
//  Initialize;
  FilterGraph.AddFilter(Self);
end;

procedure TWMVideoScreen.Loaded;
begin
  inherited Loaded;
  FWindowStyle   := GetWindowLong(Handle, GWL_Style);
  FWindowStyleEx := GetWindowLong(Handle, GWL_EXStyle);
end;

procedure TWMVideoScreen.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if ((AComponent = FFilterGraph) and (Operation = opRemove)) then
      FFilterGraph := nil;
end;

procedure TWMVideoScreen.SetFilterGraph(AFilterGraph: TWMFilterGraph);
begin
  if AFilterGraph = FFilterGraph then exit;
  if FFilterGraph <> nil then
  begin
    FFilterGraph.RemoveFilter(Self);
    FFilterGraph.RemoveControlEvent(Self);
  end;
  if AFilterGraph <> nil then
  begin
    AFilterGraph.AddFilter(Self);
    AFilterGraph.AddControlEvent(Self);
  end;
  FFilterGraph := AFilterGraph;
end;

function TWMVideoScreen.GetFilter: IBaseFilter;
begin
  Result := FFilter;
end;

function TWMVideoScreen.GetName: string;
begin
  Result := Name;
end;

procedure TWMVideoScreen.NotifyFilter(Operation: TFilterOperation; Param: Integer);
var
  EnumPins: TPinList;
  VMRFilterConfig7: IVMRFilterConfig;
  VMRFilterConfig9: IVMRFilterConfig9;
  VMRSurfaceAllocatorNotify7: IVMRSurfaceAllocatorNotify;
  VMRSurfaceAllocatorNotify9: IVMRSurfaceAllocatorNotify9;
  VMRSurfaceAllocator7: IVMRSurfaceAllocator;
  VMRSurfaceAllocator9: IVMRSurfaceAllocator9;
  MyPrefs: TVMRPreferences;
  APrefs: cardinal;
  i: Integer;
  CW: Word;
  hr: HResult;
  WMToolException: EWMToolException;

  procedure UpdatePreferences7;
  begin
    // VMR7 preferences
    MyPrefs := FVMROptions.FPreferences - [vpForceMixer];
    CheckDSError(VMRFilterConfig7.SetRenderingPrefs(PByte(@MyPrefs)^));
    APrefs := 0;
    CheckDSError(VMRFilterConfig7.GetRenderingPrefs(APrefs));
    if (vpForceMixer in FVMROptions.FPreferences) then
      FVMROptions.FPreferences := PVMRPreferences(@APrefs)^ + [vpForceMixer]
    else
      FVMROptions.FPreferences := PVMRPreferences(@APrefs)^;
  end;

  procedure UpdatePreferences9;
  begin
    // VMR9 preferences
    MyPrefs := FVMROptions.FPreferences - [vpForceMixer];
    CheckDSError(VMRFilterConfig9.SetRenderingPrefs(PByte(@MyPrefs)^));
    APrefs := 0;
    CheckDSError(VMRFilterConfig9.GetRenderingPrefs(APrefs));
    if (vpForceMixer in FVMROptions.FPreferences) then
      FVMROptions.FPreferences := PVMRPreferences(@APrefs)^ + [vpForceMixer]
    else
      FVMROptions.FPreferences := PVMRPreferences(@APrefs)^;
  end;
begin
  case Operation of
    foAdding:
      begin
        case mode of
          vmVMR7:
            begin
              CW := Get8087CW;
              try
                CoCreateInstance(CLSID_VideoMixingRenderer, nil, CLSCTX_INPROC, IID_IBaseFilter, FFilter);
                FFilter.QueryInterface(IVMRFilterConfig, VMRFilterConfig7);
                case FVMROptions.Mode of
                vmrWindowed: CheckDSError(VMRFilterConfig7.SetRenderingMode(VMRMode_Windowed));
                vmrWindowless: CheckDSError(VMRFilterConfig7.SetRenderingMode(VMRMode_Windowless));
                vmrRenderless:
                  begin
                    if (FAllocatorClass = nil) then
                      raise EWMToolException.Create('Allocator class not Set.');

                    FCurrentAllocator := FAllocatorClass.Create(hr, Handle);
                    if failed(hr) then
                    begin
                      WMToolException := EWMToolException.Create('Error Creating Allocator');
                      WMToolException.ErrorCode := hr;
                      raise WMToolException;
                    end;

                    CheckDSError(VMRFilterConfig7.SetRenderingMode(VMRMode_Renderless));
                    CheckDSError(FFilter.QueryInterface(IID_IVMRSurfaceAllocatorNotify, VMRSurfaceAllocatorNotify7));
                    CheckDSError(FCurrentAllocator.QueryInterface(IID_IVMRSurfaceAllocator, VMRSurfaceAllocator7));

                    VMRSurfaceAllocatorNotify7.AdviseSurfaceAllocator(FRenderLessUserID, VMRSurfaceAllocator7);
                    VMRSurfaceAllocator7._AddRef; // manual increment;
                    VMRSurfaceAllocator7.AdviseNotify(VMRSurfaceAllocatorNotify7);
                  end;
                end;
                VMRFilterConfig7 := nil;
              finally
                Set8087CW(CW);
              end;
            end;
          vmVMR9:
            begin
              CW := Get8087CW;
              try
                CoCreateInstance(CLSID_VideoMixingRenderer9, nil, CLSCTX_INPROC, IID_IBaseFilter ,FFilter);
                FFilter.QueryInterface(IVMRFilterConfig9, VMRFilterConfig9);
                case FVMROptions.Mode of
                vmrWindowed: CheckDSError(VMRFilterConfig9.SetRenderingMode(VMR9Mode_Windowed));
                vmrWindowless: CheckDSError(VMRFilterConfig9.SetRenderingMode(VMR9Mode_Windowless));
                vmrRenderless:
                  begin
                    if (FAllocatorClass = nil) then
                      raise EWMToolException.Create('Allocator class not Set.');

                    FCurrentAllocator := FAllocatorClass.Create(hr, Handle);
                    if failed(hr) then
                    begin
                      WMToolException := EWMToolException.Create('Error Creating Allocator');
                      WMToolException.ErrorCode := hr;
                      raise WMToolException;
                    end;

                    CheckDSError(VMRFilterConfig9.SetRenderingMode(VMR9Mode_Renderless));
                    CheckDSError(FFilter.QueryInterface(IID_IVMRSurfaceAllocatorNotify9, VMRSurfaceAllocatorNotify9));
                    CheckDSError(FCurrentAllocator.QueryInterface(IID_IVMRSurfaceAllocator9, VMRSurfaceAllocator9));

                    VMRSurfaceAllocatorNotify9.AdviseSurfaceAllocator(FRenderLessUserID, VMRSurfaceAllocator9);
                    VMRSurfaceAllocator9._AddRef; // manual increment;
                    VMRSurfaceAllocator9.AdviseNotify(VMRSurfaceAllocatorNotify9);
                  end;
                end;
                VMRFilterConfig9 := nil;
              finally
                Set8087CW(CW);
              end;
            end;
//          vmNormal: CoCreateInstance(CLSID_VideoRenderer, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter ,FFilter);
          vmNormal: CoCreateInstance(CLSID_VideoRendererDefault, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter ,FFilter);
        end;
      end;
    foAdded:
      begin
        case mode of
          vmVMR7:
            begin
              if (FFilter <> nil) then
                if CheckDSError(FFilter.QueryInterface(IVMRFilterConfig, VMRFilterConfig7)) = S_OK then
                begin
                  if (FVMROptions.FStreams <> 4)
                    or (vpForceMixer in FVMROptions.FPreferences) then
                  begin
                    CheckDSError(VMRFilterConfig7.SetNumberOfStreams(FVMROptions.FStreams));
                    CheckDSError(VMRFilterConfig7.GetNumberOfStreams(FVMROptions.FStreams));
                  end;


                  case FVMROptions.Mode of
                    vmrWindowed   :
                      begin

                        CheckDSError(FFilter.QueryInterface(IVideoWindow, FVideoWindow));
                        UpdatePreferences7;
                      end;
                    vmrWindowless :
                      begin

                        CheckDSError(FFilter.QueryInterface(IVMRWindowlessControl, FWindowLess7));
                        CheckDSError(FWindowLess7.SetVideoClippingWindow(Handle));
                        UpdatePreferences7;
                        Resize;
                      end;
                    vmrRenderless :
                      begin
                        //Assert(False, 'not yet imlemented.');
                        //CheckDSError(FFilter.QueryInterface(IVMRWindowlessControl, FWindowLess7));
                        //CheckDSError(FWindowLess7.SetVideoClippingWindow(Handle));
                      end;

                  end;
                  VMRFilterConfig7 := nil;
                  VMROptions.SetKeepAspectRatio(VMROptions.FKeepAspectRatio);
                end;
            end;
          vmVMR9:
            begin
              if (FFilter <> nil) then
                if CheckDSError(FFilter.QueryInterface(IVMRFilterConfig9, VMRFilterConfig9)) = S_OK then
                begin
                  if (FVMROptions.FStreams <> 4)
                    or (vpForceMixer in FVMROptions.FPreferences) then
                  begin
                    CheckDSError(VMRFilterConfig9.SetNumberOfStreams(FVMROptions.FStreams));
                    CheckDSError(VMRFilterConfig9.GetNumberOfStreams(FVMROptions.FStreams));
                  end;


                  case FVMROptions.Mode of
                    vmrWindowed   :
                      begin

                        CheckDSError(FFilter.QueryInterface(IVideoWindow, FVideoWindow));
                        UpdatePreferences9;
                      end;
                    vmrWindowless :
                      begin

                        CheckDSError(FFilter.QueryInterface(IVMRWindowlessControl9, FWindowLess9));
                        CheckDSError(FWindowLess9.SetVideoClippingWindow(Handle));
                        UpdatePreferences9;
                        Resize;
                      end;
                    vmrRenderless :
                      begin
                        //Assert(False, 'not yet imlemented.');
                        //CheckDSError(FFilter.QueryInterface(IVMRWindowlessControl9, FWindowLess9));
                        //CheckDSError(FWindowLess9.SetVideoClippingWindow(Handle));
                      end;

                  end;
                  VMRFilterConfig9 := nil;
                  VMROptions.SetKeepAspectRatio(VMROptions.FKeepAspectRatio);
                end;
            end;
          vmNormal: CheckDSError(FFilter.QueryInterface(IVideoWindow, FVideoWindow));
        end;
        FIsVideoWindow := True;
      end;
    foRemoving:
      if FFilter <> nil then
        begin
          // it's important to stop and disconnect the filter before removing the VMR filter.
          CheckDSError(FFilter.Stop);
          EnumPins := TPinList.Create(FFilter);
          if EnumPins.Count > 0 then
            for i := 0 to EnumPins.Count - 1 do
              CheckDSError(EnumPins.Items[i].Disconnect);
          EnumPins.Free;
          if (FCurrentAllocator <> nil) and (mode in [vmVMR7, vmVMR9]) and (VMROptions.Mode = vmrRenderless) then
          begin
            IUnKnown(FCurrentAllocator)._Release;
            FCurrentAllocator := nil;
          end;
        end;
    foRemoved :
      begin
        FVideoWindow  := nil;
        FWindowLess7  := nil;
        FWindowLess9  := nil;
        FFilter       := nil;
      end;
  end;
end;

procedure TWMVideoScreen.Paint;
begin
  inherited Paint;
  if Assigned(FOnPaint) then FOnPaint(self);
end;

procedure TWMVideoScreen.Resize;
var ARect: TRect;
begin
  inherited Resize;
  case FMode of
    vmNormal:
      begin
        if (FVideoWindow <> nil) and (not FullScreen) then
          if FIsVideoWindowOwner then
            FVideoWindow.SetWindowPosition(0, 0, Width, Height)
          else
            FVideoWindow.SetWindowPosition(Left, Top, Width, Height);
      end;
    vmVMR7, vmVMR9:
      case FVMROptions.Mode of
        vmrWindowed:
          begin
            if (FVideoWindow <> nil) and (not FullScreen) then
              if FIsVideoWindowOwner then
                FVideoWindow.SetWindowPosition(0, 0, Width, Height)
              else
                FVideoWindow.SetWindowPosition(Left, Top, Width, Height);
          end;
        vmrWindowless:
          begin
            if FWindowLess7 <> nil then
            begin
              ARect := Rect(0,0, width, height);
              FWindowLess7.SetVideoPosition(nil, @ARect);
            end;
            if FWindowLess9 <> nil then
            begin
              ARect := Rect(0,0, width, height);
              FWindowLess9.SetVideoPosition(nil, @ARect);
            end;
          end;
      end;
  end;

end;

procedure TWMVideoScreen.ConstrainedResize(var MinWidth, MinHeight, MaxWidth, MaxHeight: Integer);
begin
  inherited ConstrainedResize(MinWidth, MinHeight, MaxWidth, MaxHeight);
  Resize;
end;

function TWMVideoScreen.GetVideoHandle: THandle;
begin
  if FVideoWindow <> nil then
    Result := FindWindowEx(Parent.Handle, 0, PChar('VideoRenderer'), PChar(Name))
  else
    Result := Canvas.Handle;
end;

class function TWMVideoScreen.CheckVMR(AMode: TVideoMode): Boolean;
var
  AFilter: IBaseFilter;
  CW: Word;
begin
  CW := Get8087CW;
  try
    case AMode of
      vmVMR7:
        Result := (CoCreateInstance(CLSID_VideoMixingRenderer, nil, CLSCTX_INPROC, IID_IBaseFilter ,AFilter) = S_OK);
      vmVMR9:
        Result := (CoCreateInstance(CLSID_VideoMixingRenderer9, nil, CLSCTX_INPROC, IID_IBaseFilter ,AFilter) = S_OK);
    end;
  finally
    Set8087CW(CW);
    AFilter := nil;
  end;
end;

procedure TWMVideoScreen.SetFullScreen(Value: Boolean);
var
  StyleEX: LongWord;
  Own: OAHWND;
begin
  if (FVideoWindow <> nil) and CheckInputPinsConnected then
    case Value of
      True:
        begin
          CheckDSError(FVideoWindow.put_Owner(0));
          CheckDSError(FVideoWindow.put_WindowStyle(FWindowStyle and not(WS_BORDER or WS_CAPTION or WS_THICKFRAME)));
          StyleEX := FWindowStyleEx and not(WS_EX_CLIENTEDGE or WS_EX_STATICEDGE
            or WS_EX_WINDOWEDGE or WS_EX_DLGMODALFRAME);
          if FTopMost then StyleEX := StyleEX or WS_EX_TOPMOST;
          CheckDSError(FVideoWindow.put_WindowStyleEx(StyleEX));
          CheckDSError(FVideoWindow.SetWindowPosition(0, 0, Screen.Width, Screen.Height));
          FIsFullScreen := True;
        end;
      False:
        begin
          CheckDSError(FVideoWindow.get_Owner(Own));
          if FIsVideoWindowOwner then
          begin
            if (Own <> Handle) then CheckDSError(FVideoWindow.put_Owner(Handle))
          end
          else
          begin
            if (Own <> Parent.Handle) then CheckDSError(FVideoWindow.put_Owner(Parent.Handle));
          end;
          CheckDSError(FVideoWindow.put_WindowStyle(FWindowStyle or WS_CHILD or WS_CLIPSIBLINGS));
          CheckDSError(FVideoWindow.put_WindowStyleEx(FWindowStyleEx));
          FVideoWindow.SetWindowForeground(0);
          if FIsVideoWindowOwner then
            CheckDSError(FVideoWindow.SetWindowPosition(0, 0, Self.Width, Self.Height))
          else
            CheckDSError(FVideoWindow.SetWindowPosition(Self.Left, Self.Top, Self.Width, Self.Height));
          FIsFullScreen := False;
        end;
    end;

  if FWindowLess7 <> nil then FIsFullScreen := False;
  if FWindowLess9 <> nil then FIsFullScreen := False;

  FFullScreen := Value;
end;

function TWMVideoScreen.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  if IsEqualGUID(IID_IVMRWindowlessControl, IID) and (FWindowLess7 <> nil) then
  begin
    Result := S_OK;
    IunKnown(Obj) := FWindowLess7;
    exit;
  end
  else if IsEqualGUID(IID_IVMRWindowlessControl9, IID) and (FWindowLess9 <> nil) then
  begin
    Result := S_OK;
    IunKnown(Obj) := FWindowLess9;
    exit;
  end;
  Result := inherited QueryInterface(IID, Obj);
  if Failed(Result) and Assigned(FFilter) then
    Result := FFilter.QueryInterface(IID, Obj);
end;

procedure TWMVideoScreen.GraphControlEvent(Event: Longint; Param1, Param2: LONG_PTR);
begin
  case Event of
    EC_PALETTE_CHANGED:
      begin
        if FVideoWindow <> nil then
        begin
          SetFullScreen(FFullScreen);
          if Name <> '' then CheckDSError(FVideoWindow.put_Caption(Name));
          CheckDSError(FVideoWindow.put_MessageDrain(Handle));
        end;
      end;
    EC_VMR_RENDERDEVICE_SET:
      begin
        if (FVMROptions.FMode = vmrWindowed) and (FVideoWindow <> nil) then
        begin
          if Name <> '' then CheckDSError(FVideoWindow.put_Caption(Name));
          CheckDSError(FVideoWindow.put_MessageDrain(Handle));
        end;
      end;
  end;
end;

function TWMVideoScreen.CheckInputPinsConnected: Boolean;
var
  PinList: TPinList;
  I: Integer;
begin
  Result := False;
  if (FFilter = nil) then Exit;
  PinList := TPinList.Create(FFilter);
  try
    for i := 0 to PinList.Count - 1 do
      if PinList.Connected[i] then
      begin
        Result := True;
        Break;
      end;
  finally
    PinList.Free;
  end;
end;

procedure TWMVideoScreen.MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
var
  FilterInfo: TFilterInfo;
  FilterList: TFilterList;
  I: Integer;
  GUID: TGUID;
begin
  case Event of
    mceDVDRendeRed: // mean our Video Filter have been removed
      begin
        ZeroMemory(@FilterInfo, SizeOf(TFilterInfo));
        CheckDSError(FFilter.QueryFilterInfo(FilterInfo));
        if not Assigned(FilterInfo.pGraph) then
        begin
          FilterList:= TFilterList.Create(FilterGraph.FFilterGraph);
          if FilterList.Count > 0 then
            for i := 0 to FilterList.Count - 1 do
            begin
              FilterList.Items[i].GetClassID(GUID);
              if ISEqualGUID(GUID, CLSID_VideoRenderer) and (Mode = vmNormal) then
                begin
                  FFilter  := nil;
                  FVideoWindow := nil;
                  FWindowLess7 := nil;
                  FWindowLess9 := nil;
                  FFilter := FilterList.Items[i];
                  FFilter.QueryInterface(IVideoWindow, FVideoWindow);
                  Break;
                end;
            end;
        end;
      end;
{    mcePlay:
      begin
        if CheckInputPinsConnected then
        begin
          case FMode of
            vmNormal:
              if FVideoWindow <> nil then
                begin
                  SetFullScreen(FFullScreen);
                  if Name <> '' then
                    CheckDSError(FVideoWindow.put_Caption(Name));
                  CheckDSError(FVideoWindow.put_MessageDrain(Handle));
                end;
            vmVMR: SetFullScreen(FFullScreen);
          end;
        end;
      end; }
    mceStop:
      if FMode in [vmVMR7, vmVMR9] then Refresh;
    mcePlay:
//      if FIsVideoWindow then
      if CheckInputPinsConnected then
      begin
        case FMode of
          vmNormal:
            if FVideoWindow <> nil then
            begin
              SetFullScreen(FFullScreen);
              CheckDSError(FVideoWindow.put_Caption(Name));
              CheckDSError(FVideoWindow.put_MessageDrain(Handle));
            end;
          vmVMR7, vmVMR9: SetFullScreen(FFullScreen);
        end;
//        FIsVideoWindow := False;
      end;
    mcePause:
//      if FIsVideoWindow then
      if FilterGraph.State = gsStopped then
        if CheckInputPinsConnected then
        begin
          case FMode of
            vmNormal:
              if FVideoWindow <> nil then
              begin
                SetFullScreen(FFullScreen);
                CheckDSError(FVideoWindow.put_Caption(Name));
                CheckDSError(FVideoWindow.put_MessageDrain(Handle));
              end;
            vmVMR7, vmVMR9: SetFullScreen(FFullScreen);
          end;
//          FIsVideoWindow := False;
        end;
{    mceFileRendered, mceStreamRendered:
      case FMode of
        vmNormal:
          if FVideoWindow <> nil then
          begin
            SetFullScreen(FFullScreen);
            CheckDSError(FVideoWindow.put_Caption(Name));
            CheckDSError(FVideoWindow.put_MessageDrain(Handle));
          end;
        vmVMR: SetFullScreen(FFullScreen);
      end; }
  end;
end;

procedure TWMVideoScreen.WndProc(var Message: TMessage);
begin
  if ((Message.Msg = WM_CONTEXTMENU) and FullScreen) then
  begin
    if Assigned(PopupMenu) then
      if PopupMenu.AutoPopup then
      begin
        PopupMenu.Popup(Mouse.CursorPos.X, Mouse.CursorPos.Y);
        Message.Result := 1;
      end;
  end
  else
    inherited WndProc(Message);
end;

procedure TWMVideoScreen.SetTopMost(TopMost: Boolean);
begin
  FTopMost := TopMost;
  if FFullScreen then SetFullScreen(True);
end;

procedure TWMVideoScreen.MouseDown(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if FIsFullScreen then
    inherited MouseDown(Button, Shift, mouse.CursorPos.X, mouse.CursorPos.Y)
  else
    inherited MouseDown(Button, Shift, X, Y)
end;

procedure TWMVideoScreen.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  if Fisfullscreen then
    inherited MouseMove(Shift, mouse.CursorPos.X, mouse.CursorPos.Y)
  else
    inherited MouseMove(Shift, X, Y);
end;

procedure TWMVideoScreen.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Fisfullscreen then
    inherited MouseUp(Button, Shift, mouse.CursorPos.X, mouse.CursorPos.Y)
  else
    inherited MouseUp(Button, Shift, X, Y)
end;

function TWMVideoScreen.VMRGeTBitmap(Stream: TStream): Boolean;
var
  Image: PBitmapInfoHeader;
  BFH: TBitmapFILEHEADER;
  function DibSize: cardinal; begin Result := (Image.biSize + Image.biSizeImage + Image.biClrUsed * sizeof(TRGBQUAD)); end;
  function DibNumColors: cardinal;
  begin if (image.biClrUsed = 0) and (image.biBitCount <= 8) then
        Result := 1 shl Integer(image.biBitCount) else
        Result := image.biClrUsed; end;
  function DibPaletteSize: cardinal; begin Result := (DibNumColors * sizeof(TRGBQUAD)) end;
begin
  assert(Assigned(Stream));
  Result := False;
  if FWindowLess7 <> nil then
  if Succeeded(FWindowLess7.GetCurrentImage(PByte(image))) then
  begin
    BFH.bfType      := $4d42; // BM
    BFH.bfSize      := DibSize + sizeof(TBitmapFILEHEADER);
    BFH.bfReserved1 := 0;
    BFH.bfReserved2 := 0;
    BFH.bfOffBits   := sizeof(TBitmapFILEHEADER) + image.biSize + DibPaletteSize;
    Stream.Write(BFH, SizeOf(TBitmapFILEHEADER));
    Stream.Write(image^, BFH.bfSize);
    Stream.Position :=0;
    CoTaskMemFree(image);
    Result := True;
  end;

  if FWindowLess9 <> nil then
  if Succeeded(FWindowLess9.GetCurrentImage(PByte(image))) then
  begin
    BFH.bfType      := $4d42; // BM
    BFH.bfSize      := DibSize + sizeof(TBitmapFILEHEADER);
    BFH.bfReserved1 := 0;
    BFH.bfReserved2 := 0;
    BFH.bfOffBits   := sizeof(TBitmapFILEHEADER) + image.biSize + DibPaletteSize;
    Stream.Write(BFH, SizeOf(TBitmapFILEHEADER));
    Stream.Write(image^, BFH.bfSize);
    Stream.Position :=0;
    CoTaskMemFree(image);
    Result := True;
  end;
end;

function TWMVideoScreen.GetVisible: Boolean;
begin
  Result := inherited visible;
end;

procedure TWMVideoScreen.SetVisible(Vis: Boolean);
begin
  inherited Visible := Vis;
  if Assigned(FVideoWindow) then FVideoWindow.put_Visible(vis);
end;

procedure TWMVideoScreen.SetAllocator(Allocator: TAbstractAllocatorClass; UserID: Cardinal);
begin
  FAllocatorClass := Allocator;
  FRenderLessUserID := UserID;
end;

// TWMSampleGrabber
procedure TWMSampleGrabber.SetFilterGraph(AFilterGraph: TWMFilterGraph);
begin
  if AFilterGraph = FFilterGraph then exit;
  if FFilterGraph <> nil then FFilterGraph.RemoveFilter(self);
  if AFilterGraph <> nil then AFilterGraph.AddFilter(self);
  FFilterGraph := AFilterGraph;
end;

function TWMSampleGrabber.GetFilter: IBaseFilter;
begin
  result := FBaseFilter;
end;

function TWMSampleGrabber.GetName: string;
begin
  result := name;
end;

procedure TWMSampleGrabber.NotifyFilter(operation: TFilterOperation; Param: integer = 0);
var
  EnumPins: IEnumPins;
begin
  case operation of
    foAdding: Cocreateinstance(CLSID_SampleGrabber, nil, CLSCTX_INPROC, IID_IBASEFilter, FBaseFilter);
    foAdded:
       begin
         FBaseFilter.QueryInterface(IID_ISampleGrabber, SampleGrabber);
         FBaseFilter.EnumPins(EnumPins);
         EnumPins.Next(1, InPutPin, nil);
         EnumPins.Next(1, OutPutPin, nil);
         EnumPins := nil;
         UpdateMediaType;
         SampleGrabber.SetBufferSamples(true);
         SampleGrabber.SetCallback(Self, 1);
       end;
    foRemoving:
      begin
        FBaseFilter.Stop;
        InPutPin.Disconnect;
        OutPutPin.Disconnect;
      end;
    foRemoved:
      begin
        SampleGrabber.SetCallback(nil, 1);
        SampleGrabber.SetBufferSamples(false);
        FBaseFilter := nil;
        SampleGrabber := nil;
        InPutPin := nil;
        OutPutPin := nil;
      end;
    foRefresh: UpdateMediaType;
  end;
end;

constructor TWMSampleGrabber.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FCriticalSection := TCriticalSection.Create;
  assert(CheckFilter, 'The SampleGrabber Filter is not available on this system.');
  FMediaType := TMediaType.Create(MEDIATYPE_Video);
  FMediaType.SubType := MEDIASUBTYPE_RGB24;
  FMediaType.FormatType := FORMAT_VideoInfo;
//  new(BMPInfo);
end;

destructor TWMSampleGrabber.Destroy;
begin
  FilterGraph := nil;
  FMediaType.Free;
//  Dispose(BMPInfo);
  FCriticalSection.Free;
  inherited destroy;
end;

class function TWMSampleGrabber.CheckFilter: boolean;
var
  AFilter: IBaseFilter;
begin
  result := Cocreateinstance(CLSID_SampleGrabber, nil, CLSCTX_INPROC ,IID_IBASEFilter, AFilter) = S_OK;
  AFilter := nil;
end;

procedure TWMSampleGrabber.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if ((AComponent = FFilterGraph) and (Operation = opRemove)) then
      FFilterGraph := nil;
end;

procedure TWMSampleGrabber.UpdateMediaType;
begin
  if assigned(SampleGrabber) then
  begin
    FBaseFilter.Stop;
    InPutPin.Disconnect;
    SampleGrabber.SetMediaType(MediaType.AMMediaType^);
  end;
end;

procedure TWMSampleGrabber.SetBMPCompatible(Source: PAMMediaType; SetDefault: cardinal);
var
  SubType : TGUID;
  BitCount: LongWord;
begin
  BitCount := SetDefault;
    MediaType.ResetFormatBuffer;
    ZeroMemory(MediaType.AMMediaType, sizeof(TAMMediaType));
    MediaType.majortype := MEDIATYPE_Video;
    MediaType.formattype := FORMAT_VideoInfo;
    if Source = nil then
    begin
      case SetDefault of
        0      : MediaType.subtype := MEDIASUBTYPE_RGB24;
        1      : MediaType.subtype := MEDIASUBTYPE_RGB1;
        2 ..4  : MediaType.subtype := MEDIASUBTYPE_RGB4;
        5 ..8  : MediaType.subtype := MEDIASUBTYPE_RGB8;
        9 ..16 : MediaType.subtype := MEDIASUBTYPE_RGB555;
        17..24 : MediaType.subtype := MEDIASUBTYPE_RGB24;
        25..32 : MediaType.subtype := MEDIASUBTYPE_RGB32
      else
        MediaType.subtype := MEDIASUBTYPE_RGB32;
      end;
      UpdateMediaType;
      exit;
    end;

    SubType := Source.subtype;
    if (IsEqualGUID(SubType, MEDIASUBTYPE_RGB1)   or
        IsEqualGUID(SubType, MEDIASUBTYPE_RGB4)   or
        IsEqualGUID(SubType, MEDIASUBTYPE_RGB8)   or
        IsEqualGUID(SubType, MEDIASUBTYPE_RGB555) or
        IsEqualGUID(SubType, MEDIASUBTYPE_RGB24)  or
        IsEqualGUID(SubType, MEDIASUBTYPE_RGB32)) then
          MediaType.subtype := SubType // no change
    else
    begin
      // get bitcount
      if assigned(Source.pbFormat) then
      if IsEqualGUID(Source.formattype, FORMAT_VideoInfo) then
        BitCount := PVideoInfoHeader(Source.pbFormat)^.bmiHeader.biBitCount    else
      if IsEqualGUID(Source.formattype, FORMAT_VideoInfo2) then
        BitCount := PVideoInfoHeader2(Source.pbFormat)^.bmiHeader.biBitCount   else
      if IsEqualGUID(Source.formattype, FORMAT_MPEGVideo) then
        BitCount := PMPEG1VideoInfo(Source.pbFormat)^.hdr.bmiHeader.biBitCount else
      if IsEqualGUID(Source.formattype, FORMAT_MPEG2Video) then
        BitCount := PMPEG2VideoInfo(Source.pbFormat)^.hdr.bmiHeader.biBitCount;
      case BitCount of
        0      : MediaType.subtype := MEDIASUBTYPE_RGB24;
        1      : MediaType.subtype := MEDIASUBTYPE_RGB1;
        2 ..4  : MediaType.subtype := MEDIASUBTYPE_RGB4;
        5 ..8  : MediaType.subtype := MEDIASUBTYPE_RGB8;
        9 ..16 : MediaType.subtype := MEDIASUBTYPE_RGB555;
        17..24 : MediaType.subtype := MEDIASUBTYPE_RGB24;
        25..32 : MediaType.subtype := MEDIASUBTYPE_RGB32
      else
        MediaType.subtype := MEDIASUBTYPE_RGB32;
      end;
    end;
    UpdateMediaType;
end;

function GetDIBLineSize(BitCount, Width: Integer): Integer;
begin
  if BitCount = 15 then
    BitCount := 16;
  Result := ((BitCount * Width + 31) div 32) * 4;
end;

function TWMSampleGrabber.GetBitmap(Bitmap: TBitmap; Buffer: Pointer; BufferLen: Integer): boolean;
var
  hr: HRESULT;
  BIHeaderPtr: PBitmapInfoHeader;
  MediaType: TAMMediaType;
  BitmapHandle: HBitmap;
  DIBPtr: Pointer;
  DIBSize: LongInt;

  RGB24Buf: Pointer;
  RGB24BufLen: Integer;
begin
  Result := False;
  if not Assigned(Bitmap) then
    Exit;
  if Assigned(Buffer) and (BufferLen = 0) then
    Exit;
  hr := SampleGrabber.GetConnectedMediaType(MediaType);
  if hr <> S_OK then
    Exit;
  try
    if IsEqualGUID(MediaType.majortype, MEDIATYPE_Video) then
    begin
      BIHeaderPtr := Nil;
      if IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo) then
      begin
// CbFormmat의 사이즈가 맞지 않을때가 있음 - 무시
        if MediaType.cbFormat = SizeOf(TVideoInfoHeader) then  // check size
          BIHeaderPtr := @(PVideoInfoHeader(MediaType.pbFormat)^.bmiHeader);
      end
      else if IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo2) then
      begin
// CbFormmat의 사이즈가 맞지 않을때가 있음 - 무시
        if MediaType.cbFormat = SizeOf(TVideoInfoHeader2) then  // check size
          BIHeaderPtr := @(PVideoInfoHeader2(MediaType.pbFormat)^.bmiHeader);
      end;
      // check, whether format is supported by TSampleGrabber
      if not Assigned(BIHeaderPtr) then
        Exit;

      // YUY2 check
      if BIHeaderPtr^.biCompression = FOURCC_YUY2 then
      begin
        RGB24BufLen := BIHeaderPtr^.biWidth * BIHeaderPtr^.biHeight * 3;
        GetMem(RGB24Buf, RGB24BufLen);
        try
          ZeroMemory(RGB24Buf, RGB24BufLen);
          YUY2ToRGB24(BIHeaderPtr^.biWidth, BIHeaderPtr^.biHeight, Buffer, RGB24Buf);

          BIHeaderPtr^.biSize        := 40;
          BIHeaderPtr^.biBitCount    := 24;
          BIHeaderPtr^.biCompression := BI_RGB;
          BIHeaderPtr^.biSizeImage   := RGB24BufLen;//BIHeaderPtr^.biWidth * BIHeaderPtr^.biHeight * 3;

          BitmapHandle := CreateDIBSection(0, PBitmapInfo(BIHeaderPtr)^,
                                          DIB_RGB_COLORS, DIBPtr, 0, 0);

          if BitmapHandle <> 0 then
          begin
            try
              if DIBPtr = Nil then
                Exit;
              // get DIB size
              DIBSize := BIHeaderPtr^.biSizeImage;
              if DIBSize = 0 then
              begin
                with BIHeaderPtr^ do
                  DIBSize := GetDIBLineSize(biBitCount, biWidth) * biHeight * biPlanes;
              end;

                if RGB24BufLen > DIBSize then  // copy Min(BufferLen, DIBSize)
                  RGB24BufLen := DIBSize;
                Move(RGB24Buf^, DIBPtr^, RGB24BufLen);

              Bitmap.Handle := BitmapHandle;
              Result := True;
            finally
              if Bitmap.Handle <> BitmapHandle then  // preserve for any changes in Graphics.pas
                DeleteObject(BitmapHandle);
            end;
          end;
        finally
          FreeMem(RGB24Buf);
        end;
        exit;
      end;

      BitmapHandle := CreateDIBSection(0, PBitmapInfo(BIHeaderPtr)^,
                                       DIB_RGB_COLORS, DIBPtr, 0, 0);
      if BitmapHandle <> 0 then
      begin
        try
          if DIBPtr = Nil then
            Exit;
          // get DIB size
          DIBSize := BIHeaderPtr^.biSizeImage;
          if DIBSize = 0 then
          begin
            with BIHeaderPtr^ do
              DIBSize := GetDIBLineSize(biBitCount, biWidth) * biHeight * biPlanes;
          end;
          // copy DIB
          if not Assigned(Buffer) then
          begin
            // get buffer size
            BufferLen := 0;
            hr := SampleGrabber.GetCurrentBuffer(BufferLen, Nil);
            if (hr <> S_OK) or (BufferLen <= 0) then
              Exit;
            // copy buffer to DIB
            if BufferLen > DIBSize then  // copy Min(BufferLen, DIBSize)
              BufferLen := DIBSize;
            hr := SampleGrabber.GetCurrentBuffer(BufferLen, DIBPtr);
            if hr <> S_OK then
              Exit;
          end
          else
          begin
            if BufferLen > DIBSize then  // copy Min(BufferLen, DIBSize)
              BufferLen := DIBSize;
            Move(Buffer^, DIBPtr^, BufferLen);
          end;
          Bitmap.Handle := BitmapHandle;
          Result := True;
        finally
          if Bitmap.Handle <> BitmapHandle then  // preserve for any changes in Graphics.pas
            DeleteObject(BitmapHandle);
        end;
      end;
    end;
  finally
    FreeMediaType(@MediaType);
  end;
end;

function TWMSampleGrabber.GetBitmap(Bitmap: TBitmap; Buffer: Pointer; BufferLen: Integer; Width, Height: Integer): boolean;
var
  OrgBitmap: TBitmap;
begin
  OrgBitmap := TBitmap.Create;
  try
    Result := GetBitmap(OrgBitmap, Buffer, BufferLen);
    Bitmap.Width := Width;
    Bitmap.Height := Height;
//    StretchBlt(Bitmap.Canvas.Handle, 0, 0, Width - 1, Height - 1, OrgBitmap.Canvas.Handle, 0, 0, OrgBitmap.Width - 1, OrgBitmap.Height - 1, SRCCOPY);
    Bitmap.Canvas.StretchDraw(Rect(0, 0, Width, Height), OrgBitmap);
  finally
    FreeAndNil(OrgBitmap);
  end;
end;

function TWMSampleGrabber.GetBitmap(Bitmap: TBitmap): boolean;
begin
  Result := GetBitmap(Bitmap, Nil, 0);
end;

function TWMSampleGrabber.GetBitmap(Bitmap: TBitmap; Width, Height: Integer): boolean;
var
  OrgBitmap: TBitmap;
begin
  OrgBitmap := TBitmap.Create;
  try
    Result := GetBitmap(OrgBitmap, Nil, 0);
    Bitmap.Width := Width;
    Bitmap.Height := Height;
    Bitmap.Canvas.StretchDraw(Rect(0, 0, Width, Height), OrgBitmap);
//    StretchBlt(Bitmap.Canvas.Handle, 0, 0, Width - 1, Height - 1, OrgBitmap.Canvas.Handle, 0, 0, OrgBitmap.Width - 1, OrgBitmap.Height - 1, SRCCOPY);
  finally
    FreeAndNil(OrgBitmap);
  end;
end;

function TWMSampleGrabber.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  result := inherited QueryInterface(IID, Obj);
  if failed(result) and assigned(FBaseFilter) then
    result := FBaseFilter.QueryInterface(IID, Obj);
end;

function TWMSampleGrabber.BufferCB(SampleTime: Double; pBuffer: PByte;
  BufferLen: Integer): HResult;
begin
  if assigned(FOnBuffer) then
  begin
    FCriticalSection.Enter;
    try
      FOnBuffer(self, SampleTime, pBuffer, BufferLen);
    finally
      FCriticalSection.Leave;
    end;
  end;
  result := S_OK;
end;

function TWMSampleGrabber.SampleCB(SampleTime: Double;
  pSample: IMediaSample): HResult;
begin
  result := S_OK;
end;

//TWMTrackBar
constructor TWMTrackBar.Create(AOwner:TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csReplicatable, csOpaque];
  FMouseDown    := False;
  FEnabled      := False;
  FInterval     := 1000;
  FWindowHandle := AllocateHWnd(TimerWndProc);

  Width := 320;
  Height := 10;

  FMin := 0;
  FMax := 10;

  FPosition := 0;
  FBarBorderEnableColor := clSilver;
  FBarBorderDisableColor := clGray;
  FBarBorderWidth := 1;

  FBarEnable := TPicture.Create;
  FBarEnable.OnChange := PictureChanged;

  FBarDisable := TPicture.Create;
  FBarDisable.OnChange := PictureChanged;

  FBarProgress := TPicture.Create;
  FBarProgress.OnChange := PictureChanged;

  FRail := TPicture.CReate;
  FRail.OnChange := PictureChanged;

  FRailEndCenter := False;
  FRailEndVisible := False;
  FRailEndEnableColor := clSilver;
  FRailEndDisableColor := clGray;
  FTransParent := False;
  FDirection := bdLeftToRight;
  FRailMousePos := 0;
  FRailMouseGap := 0;
  FRailXPos := 0;
  FRailYPos := 0;
  FMouseClickEnabled := True;
end;

destructor TWMTrackBar.Destroy;
begin
  FEnabled := False;
  UpdateTimer;
  FilterGraph := nil;
  DeallocateHWnd(FWindowHandle);
  FMediaSeeking := nil;

  FreeAndNil(FBarEnable);
  FreeAndNil(FBarDisable);
  FreeAndNil(FBarProgress);
  FreeAndNil(FRail);
  inherited Destroy;
end;

procedure TWMTrackBar.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if ((AComponent = FFilterGraph) and (Operation = opRemove)) then
    begin
      FMediaSeeking := nil;
      FFilterGraph  := nil;
    end;
end;

procedure TWMTrackBar.GraphControlEvent(Event: Longint; Param1, Param2: LONG_PTR);
var
  Duration: Int64;
  Zero: Int64;
begin
  case Event of
    EC_CLOCK_CHANGED:
      if Assigned(FMediaSeeking) then
      begin
//---2010.05.24
{        Zero := 0;
        FMediaSeeking.GetDuration(Duration);
        FMediaSeeking.SetPositions(Zero, AM_SEEKING_AbsolutePositioning,
                                   Duration, AM_SEEKING_NoPositioning);}
//---2010.05.24
      end;
   end;
end;

procedure TWMTrackBar.MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
var
  StopPos: Int64;
  MlsStopPos: Cardinal;
begin
  case event of
    mcePlay..mcePause: TimerEnabled := True;//Enabled;
    mceStop: TimerEnabled := False;
    mceActive: case Param of
                 0: FMediaSeeking := nil;
                 1: FFilterGraph.QueryInterface(IMediaSeeking, FMediaSeeking);
               end;
  end;
end;

procedure TWMTrackBar.SetFilterGraph(AFilterGraph: TWMFilterGraph);
begin
  if AFilterGraph = FFilterGraph then exit;
  if FFilterGraph <> nil then FFilterGraph.RemoveControlEvent(Self);
  if AFilterGraph <> nil then AFilterGraph.AddControlEvent(Self);
  FFilterGraph := AFilterGraph;
end;

procedure TWMTrackBar.SetTimerEnabled(Value: Boolean);
begin
  if Value <> FEnabled then
  begin
    FEnabled := Value;
    UpdateTimer;
  end;
end;

procedure TWMTrackBar.SetInterval(Value: Cardinal);
begin
  if Value <> FInterval then
  begin
    FInterval := Value;
    UpdateTimer;
  end;
end;

procedure TWMTrackBar.SetOnTimer(Value: TMediaTimerEvent);
begin
  FOnTimer := Value;
  UpdateTimer;
end;

procedure TWMTrackBar.UpdateTimer;
begin
  KillTimer(FWindowHandle, 1);
  if (FInterval <> 0) and FEnabled then
    if SetTimer(FWindowHandle, 1, FInterval, nil) = 0 then
      raise EOutOfResources.Create(SNoTimers);
end;

procedure TWMTrackBar.Timer;
var
  Rate: Double;
  SavePos: Integer;
  CurrentPos, StopPos: Int64;
  MlsCurrentPos, MlsStopPos: Cardinal;
  BasicVideo2: IBasicVideo2;
  AvgTimePerFrame: Double;
begin
//---2010.05.25
//  if Assigned(FMediaSeeking) and (not FMouseDown) then
  if Assigned(FMediaSeeking) {and (not FMouseDown)} then
  begin
//---2010.05.25
    if Succeeded(FMediaSeeking.GetStopPosition(StopPos)) then
      if Succeeded(FMediaSeeking.GetCurrentPosition(CurrentPos)) then
      begin
        if Failed(FMediaSeeking.GetRate(Rate)) then
          Rate := 1.0;

        SavePos := FPosition;
        MlsCurrentPos := RefTimeToMiliSec(CurrentPos);
//---2010.05.26
        MlsStopPos := RefTimeToMiliSec(StopPos);
{  try
    if (FilterGraph.QueryInterface(IID_IBasicVideo2, BasicVideo2) = S_OK) then
    begin
      BasicVideo2.get_AvgTimePerFrame(AvgTimePerFrame);
      MlsStopPos := RefTimeToMiliSec(StopPos) - Round(AvgTimePerFrame * 1000);
    end
    else MlsStopPos := RefTimeToMiliSec(StopPos);
  finally
    BasicVideo2 := nil;
  end; }
//---2010.05.26
        FMin := 0;
        FMax := Trunc(MlsStopPos / Rate);// div TimerInterval;
        FPosition := Trunc(MlsCurrentPos / Rate);// div TimerInterval;
        if Assigned(FOnTimer) then FOnTimer(Self, MlsCurrentPos, MlsStopPos);
        Repaint;
        if (FPosition <> SavePos) and Assigned(FOnChange) then FOnChange(Self);
      end;
  end;
end;

procedure TWMTrackBar.TimerWndProc(var Msg: TMessage);
begin
  with Msg do
    if Msg = WM_TIMER then
      try
        Timer;
      except
        Application.HandleException(Self);
      end
    else Result := DefWindowProc(FWindowHandle, Msg, wParam, lParam);
end;

function TWMTrackBar.CanAutoSize(var NewWidth, NewHeight: Integer): Boolean;
begin
  Result := True;
  if not (csDesigning in ComponentState) or (AutoWidth > 0) and
    (AutoHeight > 0) then
  begin
    if Align in [alNone, alLeft, alRight] then
      NewWidth := AutoWidth;
    if Align in [alNone, alTop, alBottom] then
      NewHeight := AutoHeight;
  end;
end;

function TWMTrackBar.GetPositionByPos(X, Y: Integer): Integer;
begin
  Result := 0;
  case Direction of
    bdLeftToRight:
      Result := Round(((X - (FBarBorderWidth * 2)) / (Width - (FBarBorderWidth * 2))) * (FMax - FMin));
    bdRightToLeft:
      Result := Round(((Width - (FBarBorderWidth * 2) - X) / (Width - (FBarBorderWidth * 2))) * (FMax - FMin));
    bdTopToBottom:
      Result := Round(((Y - (FBarBorderWidth * 2)) / (Height - (FBarBorderWidth * 2))) * (FMax - FMin));
    bdBottomToTop:
      Result := Round(((Height - (FBarBorderWidth * 2) - Y) / (Height - (FBarBorderWidth * 2))) * (FMax - FMin));
  end;

exit;

  case Direction of
    bdLeftToRight:
      Result := Round(((X - FRailMouseGap - (FRail.Width div 2) - (BarBorderWidth * 2)) / (Width - (FRail.Width div 2) - (BarBorderWidth* 2))) * (FMax - FMin)) + FMin;
    bdRightToLeft:
      Result := FMax - Round(((X - FRailMouseGap - (FRail.Width div 2) - (BarBorderWidth * 2)) / (Width - (FRail.Width div 2) - (BarBorderWidth* 2))) * (FMax - FMin));
    bdTopToBottom:
      Result := Round(((Y - FRailMouseGap - (FRail.Height div 2) - (BarBorderWidth * 2)) / (Height - (FRail.Height div 2) - (BarBorderWidth* 2))) * (FMax - FMin)) + FMin;
    bdBottomToTop:
      Result := FMax - Round(((Y - FRailMouseGap - (FRail.Height div 2) - (BarBorderWidth * 2)) / (Height - (FRail.Height div 2) - (BarBorderWidth* 2))) * (FMax - FMin));
  end;
end;

procedure TWMTrackBar.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SavePos: Integer;
  StopPosition, CurrentPosition: int64;
begin
  if (Button = mbLeft) and (FMouseClickEnabled) {and (X <> FRailMouseXPos)} then
  begin
    if (FRail.Graphic <> nil) and (Direction in [bdLeftToRight, bdRightToLeft]) and
       (not InRange(X, FRailXPos, FRailXPos + FRail.Width)) then
    begin
      exit;
    end
    else if (FRail.Graphic <> nil) and (Direction in [bdTopToBottom, bdBottomToTop]) and
            (not InRange(Y, FRailYPos, FRailYPos + FRail.Height)) then
    begin
      exit;
    end
    else
    begin
      SavePos := FPosition;
      FPosition := GetPositionByPos(X, Y);

      if FPosition < FMin then FPosition := FMin
      else if FPosition > FMax then FPosition := FMax;

      if Assigned(FMediaSeeking) then
      begin
        FMediaSeeking.GetStopPosition(StopPosition);
        if (FMax > 0) then
          CurrentPosition := (StopPosition * FPosition) div FMax
        else
          CurrentPosition := 0;

        FMediaSeeking.SetPositions(CurrentPosition, AM_SEEKING_AbsolutePositioning,
                                   StopPosition, AM_SEEKING_NoPositioning);
    end;

    Repaint;
    if (FPosition <> SavePos) and Assigned(FOnChange) then FOnChange(Self);
    end;
  end;

  TimerEnabled := Enabled;
  FRailMouseGap := 0;
  FMouseDown := False;
  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TWMTrackBar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  SavePos: Integer;
  StopPosition, CurrentPosition: int64;
begin
  if (Button = mbLeft) and (FMouseClickEnabled) then
  begin
    TimerEnabled := False;
    FMouseDown := True;

    if (FRail.Graphic <> nil) and (Direction in [bdLeftToRight, bdRightToLeft]) and
       (InRange(X, FRailXPos, FRailXPos + FRail.Width)) then
    begin
      FRailMousePos := X;
      FRailMouseGap := X - (FRailXPos + (FRail.Width div 2));
    end
    else if (FRail.Graphic <> nil) and (Direction in [bdTopToBottom, bdBottomToTop]) and
            (InRange(Y, FRailYPos, FRailYPos + FRail.Height)) then
    begin
      FRailMousePos := Y;
      FRailMouseGap := Y - (FRailYPos + (FRail.Height div 2));
    end
    else
    begin
      SavePos := FPosition;
      FPosition := GetPositionByPos(X, Y);

      if FPosition < FMin then FPosition := FMin
      else if FPosition > FMax then FPosition := FMax;

      Repaint;
      if (FPosition <> SavePos) and Assigned(FOnChange) then FOnChange(Self);
    end;
  end;
  inherited MouseDown(Button, Shift, X, Y);
end;

procedure TWMTrackBar.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  SavePos: Integer;
  StopPosition, CurrentPosition: int64;
begin
  if (ssLeft in Shift) and (FMouseDown) then
  begin
    if ((Direction in [bdLeftToRight, bdRightToLeft]) and (X <> FRailMousePos)) or
       ((Direction in [bdTopToBottom, bdBottomToTop]) and (Y <> FRailMousePos)) then
    begin
      SavePos := FPosition;
      FPosition := GetPositionByPos(X, Y);

      if FPosition < FMin then FPosition := FMin
      else if FPosition > FMax then FPosition := FMax;

      Repaint;
      if (FPosition <> SavePos) and Assigned(FOnChange) then FOnChange(Self);
    end;
  end;
  inherited MouseMove(Shift, X, Y);
end;

procedure TWMTrackBar.DrawTick;
begin
// Not Implemented
end;

type
  TParentControl = class(TControl);

procedure TWMTrackBar.Paint;
var
  BackColor: TColor;
  Margin: Integer;
  BRWidth, BRHeight, PRWidth, PRHeight: Integer;
  BR, RR, PR: TRect;
  P: TPoint;
  EnableBitmap, DisableBitmap, ProgressBitmap: TBitmap;
  DrawBitmap, TempBitmap: TBitmap;
  W, H: Integer;
begin
  inherited Paint;
  if (Width < 0) or (Height < 0) then exit;

  Margin := 0;
  if (FRail.Graphic <> nil) and (FRailEndCenter) then
  begin
    case FDirection of
      bdLeftToRight,
      bdRightToLeft: Margin := FRail.Width div 2;
      bdTopToBottom,
      bdBottomToTop: Margin := FRail.Height div 2;
    end;
  end;

  if (FTransParent) then
    BackColor := TParentControl(Parent).Color
  else
    BackColor := Color;

  DrawBitmap := TBitmap.Create;
  try
    DrawBitmap.Width := Width;
    DrawBitmap.Height := Height;
//    DrawBitmap.Transparent := FTransParent;

    with DrawBitmap.Canvas do
    begin
//      Pen.Style := psSolid;
//      Pen.Color := Color;
      Brush.Style := bsSolid;
      Brush.Color := BackColor;
//      Rectangle(0, 0, DrawBitmap.Width , DrawBitmap.Height);
      FillRect(Rect(0, 0, DrawBitmap.Width , DrawBitmap.Height));
    end;

    EnableBitmap := TBitmap.Create;
    EnableBitmap.Width := FBarEnable.Width;
    EnableBitmap.Height := FBarEnable.Height;
//    EnableBitmap.Transparent := FTransParent;
    EnableBitmap.Canvas.Brush.Color := BackColor;
    EnableBitmap.Canvas.FillRect(Rect(0, 0, FBarEnable.Width, FBarEnable.Height));
    EnableBitmap.Canvas.Draw(0, 0, FBarEnable.Graphic);

    DisableBitmap := TBitmap.Create;
    DisableBitmap.Width := FBarDisable.Width;
    DisableBitmap.Height := FBarDisable.Height;
//    DisableBitmap.Transparent := FTransParent;
    DisableBitmap.Canvas.Brush.Color := BackColor;
    DisableBitmap.Canvas.FillRect(Rect(0, 0, FBarDisable.Width, FBarDisable.Height));
    DisableBitmap.Canvas.Draw(0, 0, FBarDisable.Graphic);

    if Enabled then
    begin
      BRWidth  := FBarEnable.Width;
      BRHeight := FBarEnable.Height;
    end
    else
    begin
      BRWidth  := FBarDisable.Width;
      BRHeight := FBarDisable.Height;
    end;

    ProgressBitmap := TBitmap.Create;
    ProgressBitmap.Width := FBarProgress.Width;
    ProgressBitmap.Height := FBarProgress.Height;
//    ProgressBitmap.Transparent := FTransParent;
    ProgressBitmap.Canvas.Brush.Color := BackColor;
    ProgressBitmap.Canvas.FillRect(Rect(0, 0, FBarProgress.Width, FBarProgress.Height));
    ProgressBitmap.Canvas.Draw(0, 0, FBarProgress.Graphic);

    TempBitmap := TBitmap.Create;
    try
      case FDirection of
        bdLeftToRight,
        bdRightToLeft:
        begin
          W := BRWidth + (FBarBorderWidth * 2) - (Margin * 2);
          H := BRHeight + (FBarBorderWidth * 2);
          if (W <= 0) or (W > Width) then W := Width;
          if (H <= 0) or (H > Height) then H := Height;

          TempBitmap.Width  := W;
          TempBitmap.Height := H;

          TempBitmap.Canvas.Brush.Style := bsSolid;
          TempBitmap.Canvas.Brush.Color := Color;
          TempBitmap.Canvas.FillRect(Rect(0, 0, W, H));

          TempBitmap.Canvas.Pen.Style := psSolid;
          if Enabled then
            TempBitmap.Canvas.Pen.Color := FBarBorderEnableColor
          else
            TempBitmap.Canvas.Pen.Color := FBarBorderDisableColor;
          TempBitmap.Canvas.Brush.Style := bsClear;
          TempBitmap.Canvas.Rectangle(Margin, 0, W - Margin, H);

          BR.Left   := FBarBorderWidth + Margin;
          BR.Top    := FBarBorderWidth;
          BR.Right  := W - FBarBorderWidth - Margin;
          BR.Bottom := H - FBarBorderWidth;

          if (Direction = bdLeftToRight) then
          begin
            if (FMax - FMin) <= 0 then FRailXPos := Width - FRail.Width - FBarBorderWidth
//            else FRailXPos := Round((Width - (FRail.Width div 2) - (FBarBorderWidth * 2)) / (FMax - FMin) * (FPosition - FMin)) + FBarBorderWidth;
            else FRailXPos := Round((Width - (FBarBorderWidth * 2)) / (FMax - FMin) * (FPosition - FMin))  - (FRail.Width div 2) + FBarBorderWidth;
          end
          else
          begin
            if (FMax - FMin) <= 0 then FRailXPos := FBarBorderWidth
//            else FRailXPos := Round((Width - (FRail.Width div 2) - (FBarBorderWidth * 2)) / (FMax - FMin) * (FMax - FPosition)) + FBarBorderWidth;
            else FRailXPos := Round((Width - (FBarBorderWidth * 2)) / (FMax - FMin) * (FMax - FPosition))  - (FRail.Width div 2) + FBarBorderWidth;
          end;
          if FRailXPos > (Width - FRail.Width - FBarBorderWidth) then FRailXPos := Width - FRail.Width - FBarBorderWidth
          else if FRailXPos < FBarBorderWidth then FRailXPos := FBarBorderWidth;

          FRailYPos := FBarBorderWidth + (Height - (FBarBorderWidth * 2) - FRail.Height) div 2;
          if FRailYPos > (Height - FRail.Height + FBarBorderWidth) then FRailYPos := Height - FRail.Height + FBarBorderWidth
          else if FRailYPos < 0 then FRailYPos := 0;

          RR.Left   := FRailXPos;
          RR.Top    := FRailYPos;
          RR.Right  := RR.Left + FRail.Width;
          RR.Bottom := RR.Top + FRail.Height;

          if (RR.Left >= BR.Left) then
          begin
            if (FRail.Graphic <> nil) then
            begin
{              if (Margin > 0) then
                PRWidth := RR.Left - BR.Left - 2// + (FRail.Width) div 2// + FBarBorderWidth
              else }
                PRWidth := RR.Left - BR.Left + (FRail.Width) div 2 + FBarBorderWidth - Margin
            end
            else
              PRWidth := RR.Left - BR.Left + FBarBorderWidth;
          end
          else PRWidth := 0;

          if Enabled then
          begin
//            if (PRWidth < BR.Left) then PRWidth := BR.Left;

            if (Direction = bdLeftToRight) then
            begin
//              BitBlt(TempBitmap.Canvas.Handle, PRWidth, FBarBorderWidth, BR.Right - BR.Left - PRWidth + Margin + 1, BR.Bottom - BR.Top, EnableBitmap.Canvas.Handle, 0, 0, SRCCOPY);
              BitBlt(TempBitmap.Canvas.Handle, BR.Left, Br.Top, BR.Right - BR.Left, BR.Bottom - BR.Top, EnableBitmap.Canvas.Handle, 0, 0, SRCCOPY);
              BitBlt(TempBitmap.Canvas.Handle, BR.Left, BR.Top, PRWidth, BR.Bottom - BR.Top, ProgressBitmap.Canvas.Handle, 0, 0, SRCCOPY);
            end
            else
            begin
//              BitBlt(TempBitmap.Canvas.Handle, BR.Left, BR.Top, PRWidth, BR.Bottom - BR.Top, EnableBitmap.Canvas.Handle, 0, 0, SRCCOPY);
              BitBlt(TempBitmap.Canvas.Handle, BR.Left, BR.Top, BR.Right - Br.Left, BR.Bottom - BR.Top, EnableBitmap.Canvas.Handle, 0, 0, SRCCOPY);
              BitBlt(TempBitmap.Canvas.Handle, PRWidth + Margin, FBarBorderWidth, BR.Right - BR.Left - PRWidth + {Margin + }1, BR.Bottom - BR.Top, ProgressBitmap.Canvas.Handle, 0, 0, SRCCOPY);
            end;
            DrawBitmap.Canvas.Draw((Width - W) div 2, (Height - H) div 2, TempBitmap);
          end
          else
          begin
            BitBlt(TempBitmap.Canvas.Handle, BR.Left, BR.Top, BR.Right - BR.Left, BR.Bottom - BR.Top, DisableBitmap.Canvas.Handle, 0, 0, SRCCOPY);
            DrawBitmap.Canvas.Draw((Width - W) div 2, (Height - H) div 2, TempBitmap);
          end;

          if (FRailEndVisible) and (Margin > 0) then
          begin
            DrawBitmap.Canvas.Pen.Style := psSolid;
            if Enabled then
            begin
              DrawBitmap.Canvas.Pen.Color := FBarBorderEnableColor;
              DrawBitmap.Canvas.Brush.Color := FRailEndEnableColor;
            end
            else
            begin
              DrawBitmap.Canvas.Pen.Color := FBarBorderDisableColor;
              DrawBitmap.Canvas.Brush.Color := FRailEndDisableColor;
            end;
            DrawBitmap.Canvas.Rectangle(0, (Height - H) div 2, Margin + 1, (Height - H) div 2 + H);
            DrawBitmap.Canvas.Rectangle(Width - Margin - 1, (Height - H) div 2, Width, (Height - H) div 2 + H);
          end;

          if (FRail.Graphic <> nil) and (Enabled) then
          begin
            FRail.Graphic.Transparent := True;
            DrawBitmap.Canvas.Draw(RR.Left, RR.Top, FRail.Graphic);
          end;
        end;
        bdTopToBottom,
        bdBottomToTop:
        begin
          W := BRWidth + (FBarBorderWidth * 2);
          H := BRHeight + (FBarBorderWidth * 2) - (Margin * 2);
          if (W <= 0) or (W > Width) then W := Width;
          if (H <= 0) or (H > Height) then H := Height;

          TempBitmap.Width  := W;
          TempBitmap.Height := H;

          TempBitmap.Canvas.Brush.Style := bsSolid;
          TempBitmap.Canvas.Brush.Color := Color;
          TempBitmap.Canvas.FillRect(Rect(0, 0, W, H));

          TempBitmap.Canvas.Pen.Style := psSolid;
          if Enabled then
            TempBitmap.Canvas.Pen.Color := FBarBorderEnableColor
          else
            TempBitmap.Canvas.Pen.Color := FBarBorderDisableColor;
          TempBitmap.Canvas.Brush.Style := bsClear;
          TempBitmap.Canvas.Rectangle(0, Margin, W, H - Margin);

          BR.Left   := FBarBorderWidth;
          BR.Top    := FBarBorderWidth + Margin;
          BR.Right  := W - FBarBorderWidth;
          BR.Bottom := H - FBarBorderWidth - Margin;

          if (Direction = bdTopToBottom) then
          begin
            if (FMax - FMin) <= 0 then FRailYPos := Height - FRail.Height - FBarBorderWidth
//            else FRailYPos := Round((Height - FRail.Height - (FBarBorderWidth * 2)) / (FMax - FMin) * (FPosition - FMin)) + FBarBorderWidth;
            else FRailYPos := Round((Height - (FBarBorderWidth * 2)) / (FMax - FMin) * (FPosition - FMin))  - (FRail.Height div 2) + FBarBorderWidth;
          end
          else
          begin
            if (FMax - FMin) <= 0 then FRailYPos := FBarBorderWidth
//            else FRailYPos := Round((Height - FRail.Height - (FBarBorderWidth * 2)) / (FMax - FMin) * (FMax - FPosition)) + FBarBorderWidth;
            else FRailYPos := Round((Height - (FBarBorderWidth * 2)) / (FMax - FMin) * (FMax - FPosition))  - (FRail.Height div 2) + FBarBorderWidth;
          end;
          if FRailYPos > (Height - FRail.Height - FBarBorderWidth) then FRailYPos := Height - FRail.Height - FBarBorderWidth
          else if FRailYPos < FBarBorderWidth then FRailYPos := FBarBorderWidth;

          FRailXPos := FBarBorderWidth + (Width - (FBarBorderWidth * 2) - FRail.Width) div 2;
          if FRailXPos > (Width - FRail.Width + FBarBorderWidth) then FRailXPos := Width - FRail.Width + FBarBorderWidth
          else if FRailXPos < 0 then FRailXPos := 0;

          RR.Left   := FRailXPos;
          RR.Top    := FRailYPos;
          RR.Right  := RR.Left + FRail.Width;
          RR.Bottom := RR.Top + FRail.Height;

{          if (FMax - FMin) <= 0 then RR.Top := 0//FBarBorderWidth
          else RR.Top := Height - Round((Height - (FBarBorderWidth * 2)) / (FMax - FMin) * (FPosition - FMin)) - (FRail.Height div 2);
          if RR.Top > (Height - FRail.Height) then RR.Top := Height - FRail.Height
          else if RR.Top < 0 then RR.Top := 0;//FBarBorderWidth;

          RR.Left := FBarBorderWidth + (Width - (FBarBorderWidth * 2) - FRail.Width) div 2;
          if (RR.Left < 0) or (RR.Left > Width) then RR.Left := 0;//FBarBorderWidth;

          RR.Bottom := RR.Top + FRail.Height;
          RR.Right  := RR.Left + FRail.Width; }

          if (RR.Top >= BR.Top) then
          begin
            if (FRail.Graphic <> nil) then
            begin
{              if (Margin > 0) then
                PRHeight := RR.Top - BR.Top - 2// + (FRail.Height) div 2// + FBarBorderWidth
              else }
                PRHeight  := RR.Top - BR.Top + (FRail.Height) div 2 + FBarBorderWidth - Margin
            end
            else
              PRHeight := RR.Top - BR.Top + FBarBorderWidth;
          end
          else PRHeight := 0;

          if Enabled then
          begin
//            if (PRHeight < BR.Top) then PRHeight := BR.Top;

            if (Direction = bdTopToBottom) then
            begin
//              BitBlt(TempBitmap.Canvas.Handle, FBarBorderWidth, PRHeight, BR.Right - BR.Left, BR.Bottom - BR.Top - PRHeight + Margin + 1, EnableBitmap.Canvas.Handle, 0, 0, SRCCOPY);
              BitBlt(TempBitmap.Canvas.Handle, BR.Left, BR.Top, BR.Right - BR.Left, BR.Bottom - BR.Top, EnableBitmap.Canvas.Handle, 0, 0, SRCCOPY);
              BitBlt(TempBitmap.Canvas.Handle, BR.Left, BR.Top, BR.Right - BR.Left, PRHeight, ProgressBitmap.Canvas.Handle, 0, 0, SRCCOPY);
            end
            else
            begin
//              BitBlt(TempBitmap.Canvas.Handle, BR.Left, BR.Top, BR.Right - BR.Left, PRHeight, EnableBitmap.Canvas.Handle, 0, 0, SRCCOPY);
              BitBlt(TempBitmap.Canvas.Handle, BR.Left, BR.Top, BR.Right - BR.Left, BR.Bottom - BR.Top, EnableBitmap.Canvas.Handle, 0, 0, SRCCOPY);
              BitBlt(TempBitmap.Canvas.Handle, FBarBorderWidth, PRHeight + Margin, BR.Right - BR.Left, BR.Bottom - BR.Top - PRHeight + {Margin + }1, ProgressBitmap.Canvas.Handle, 0, 0, SRCCOPY);
            end;
            DrawBitmap.Canvas.Draw((Width - W) div 2, (Height - H) div 2, TempBitmap);
          end
          else
          begin
            BitBlt(TempBitmap.Canvas.Handle, BR.Left, BR.Top, BR.Right - BR.Left, BR.Bottom - BR.Top, DisableBitmap.Canvas.Handle, 0, 0, SRCCOPY);
            DrawBitmap.Canvas.Draw((Width - W) div 2, (Height - H) div 2, TempBitmap);
          end;

          if (FRailEndVisible) and (Margin > 0) then
          begin
            DrawBitmap.Canvas.Pen.Style := psSolid;
            if Enabled then
            begin
              DrawBitmap.Canvas.Pen.Color := FBarBorderEnableColor;
              DrawBitmap.Canvas.Brush.Color := FRailEndEnableColor;
            end
            else
            begin
              DrawBitmap.Canvas.Pen.Color := FBarBorderDisableColor;
              DrawBitmap.Canvas.Brush.Color := FRailEndDisableColor;
            end;
            DrawBitmap.Canvas.Rectangle((Width - W) div 2, 0, (Width - W) div 2 + W, Margin + 1);
            DrawBitmap.Canvas.Rectangle((Width - W) div 2, Height - Margin - 1, (Width - W) div 2 + W, Height);
          end;

          if (FRail.Graphic <> nil) and (Enabled) then
          begin
            FRail.Graphic.Transparent := True;
            DrawBitmap.Canvas.Draw(RR.Left, RR.Top, FRail.Graphic);
          end;
        end;
      end;
    finally
      FreeAndNil(EnableBitmap);
      FreeAndNil(DisableBitmap);
      FreeAndNil(ProgressBitmap);
      FreeAndNil(TempBitmap);
    end;

//        BitBlt(Canvas.Handle, 0, 0, DrawBitmap.Width, DrawBitmap.Height, DrawBitmap.Canvas.Handle, 0, 0, SRCCOPY);
    {inherited }Canvas.Draw(0, 0, DrawBitmap);
  finally
    FreeAndNil(DrawBitmap);
  end;
end;

procedure TWMTrackBar.SetPosition(Value: Integer);
var
  StopPosition, CurrentPosition: int64;
begin
  if Value < FMin then Value := FMin
  else if Value > FMax Then Value := FMax;

  if Value <> FPosition then
  begin
    FPosition := Value;

//---2010.05.26
//    Paint;

    if Assigned(FMediaSeeking) then
    begin
      FMediaSeeking.GetStopPosition(StopPosition);
      CurrentPosition := (StopPosition * FPosition) div Max ;
      FMediaSeeking.SetPositions(CurrentPosition, AM_SEEKING_AbsolutePositioning,
                                 StopPosition, AM_SEEKING_NoPositioning);
    end;

    Repaint;
    if Assigned(FOnChange) then FOnChange(Self);
//---2010.05.26
  end;
end;

procedure TWMTrackBar.SetTransParent(Value: Boolean);
begin
  if FTransParent <> Value then
  begin
    FTransParent := Value;

    if (not FTransParent) then
      ControlStyle := ControlStyle + [csOpaque]
    else  // picture might not cover entire clientrect
      ControlStyle := ControlStyle - [csOpaque];

    Repaint;
  end;
end;

procedure TWMTrackBar.SetDirection(Value: TTrackBarDirection);
var
  AWidth: Integer;
  AHeight: Integer;
begin
  if FDirection <> Value then
  begin
    FDirection := Value;
    if (AutoSize) then
    begin
      AdjustAutoSize;
    end;
    Repaint;
  end;
end;

procedure TWMTrackBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 0;
end;

procedure TWMTrackBar.PictureChanged(Sender: TObject);
var
  P: TPicture;
  G: TGraphic;
begin
{  P := (Sender as TPicture);
  if AutoSize and (P.Width > 0) and (P.Height > 0) then
	  AdjustAutoSize;

  G := P.Graphic;
  if (G <> nil) then
  begin
    if not ((G is TMetaFile) or (G is TIcon)) then
      G.Transparent := FTransparent;
  end;
  Repaint;

  exit; }


  if (AutoSize) then AdjustAutoSize;
  Repaint;
end;

function TWMTrackBar.AutoWidth: Integer;
begin
  Result := 0;
  if (FBarEnable.Graphic <> nil) then
  begin
    Result := FBarEnable.Width;

    if (FRail.Graphic <> nil) and (FRailEndCenter) then
    begin
      case FDirection of
        bdLeftToRight,
        bdRightToLeft: Result := Result + (FRail.Width div 2);
      end;
    end;

    Result := Result + FBarBorderWidth * 2;
  end;
end;

function TWMTrackBar.AutoHeight: Integer;
begin
  Result := 0;
  if (FBarEnable.Graphic <> nil) then
  begin
    Result := FBarEnable.Height;

    if (FRail.Graphic <> nil) and (FRailEndCenter) then
    begin
      case FDirection of
        bdTopToBottom,
        bdBottomToTop: Result := Result + (FRail.Height div 2);
      end;
    end;

    Result := Result + FBarBorderWidth * 2;
  end;
end;

procedure TWMTrackBar.AdjustAutoSize;
var
  W, H: Integer;
begin
  SetBounds(Left, Top, AutoWidth, AutoHeight);

  exit;



  W := 0;
  H := 0;

  if (FBarEnable.Graphic <> nil) then
  begin
    W := Math.Max(W, FBarEnable.Width);
    H := Math.Max(H, FBarEnable.Height);
  end;

  if (FBarProgress.Graphic <> nil) then
  begin
    W := Math.Max(W, FBarProgress.Width);
    H := Math.Max(H, FBarProgress.Height);
  end;

  if (FBarDisable.Graphic <> nil) then
  begin
    W := Math.Max(W, FBarDisable.Width);
    H := Math.Max(H, FBarDisable.Height);
  end;

{  if (FRail.Graphic <> nil) then
  begin
    W := Math.Max(W, FRail.Width);
    H := Math.Max(H, FRail.Height);
    case FDirection of
      bdLeftToRight,
      bdRightToLeft: W := W + FRail.Width;
      bdTopToBottom,
      bdBottomToTop: H := H + FRail.Height;
    end;
  end; }

  if (FRail.Graphic <> nil) and (FRailEndCenter) then
  begin
    case FDirection of
      bdLeftToRight,
      bdRightToLeft: W := W + (FRail.Width div 2);
      bdTopToBottom,
      bdBottomToTop: H := H + (FRail.Height div 2);
    end;
  end;

  if (W > 0) or (H > 0) then
  begin
    W := W + FBarBorderWidth * 2;
    H := H + FBarBorderWidth * 2;

    SetBounds(Left, Top, W, H);
  end;
end;

procedure TWMTrackBar.SetAutoSize(Value: Boolean);
begin
  inherited;
  PictureChanged(Self);
end;

procedure TWMTrackBar.SetMin(Value:Integer);
begin
  if Value <> FMin then
  begin
    if Value < 0 then Value := 0
    else if Value > FMax then Value := FMax;
    FMin := Value;

    if FPosition < FMin then FPosition := FMin;
    Repaint;
  end;
end;

procedure TWMTrackBar.SetMax(Value:Integer);
begin
  if Value <> FMax then
  begin
    if Value < FMin then Value := FMin;
    FMax := Value;

    if FPosition > FMax Then FPosition := FMax;
    Repaint;
  end;
end;

procedure TWMTrackBar.SetBarBorderEnableColor(Value: TColor);
begin
  if FBarBorderEnableColor <> Value then
  begin
    FBarBorderEnableColor := Value;
    Repaint;
  end;
end;

procedure TWMTrackBar.SetBarBorderDisableColor(Value: TColor);
begin
  if FBarBorderDisableColor <> Value then
  begin
    FBarBorderDisableColor := Value;
    Repaint;
  end;
end;

procedure TWMTrackBar.SetBarBorderWidth(Value: Integer);
begin
  if FBarBorderWidth <> Value then
  begin
    FBarBorderWidth := Value;
    if (AutoSize) then
    begin
      AdjustAutoSize;
    end;
    Repaint;
  end;
end;

procedure TWMTrackBar.SetBarEnable(Value: TPicture);
begin
	FBarEnable.Assign(Value);
  if (FBarEnable.Graphic <> nil) then
  begin
//    FBarEnable.Dormant;
    if (AutoSize) then
    begin
      AdjustAutoSize;
    end;
  end;
  Repaint;
end;

procedure TWMTrackBar.SetBarDisable(Value: TPicture);
begin
	FBarDisable.Assign(Value);
  if (FBarDisable.Graphic <> nil) then
  begin
//    FBarDisable.Dormant;
    if (AutoSize) then
    begin
      AdjustAutoSize;
    end;
  end;
  Repaint;
end;

procedure TWMTrackBar.SetBarProgress(Value: TPicture);
begin
	FBarProgress.Assign(Value);
  if (FBarProgress.Graphic <> nil) then
  begin
//    FBarProgress.Dormant;
  end;
  Repaint;
end;

procedure TWMTrackBar.SetRail(value: TPicture);
begin
	FRail.Assign(Value);
  if (FRail.Graphic <> nil) then
  begin
//    FRail.Dormant;
  end;
  Repaint;
end;

procedure TWMTrackBar.SetRailEndCenter(Value: Boolean);
begin
  if FRailEndCenter <> Value then
  begin
    FRailEndCenter := Value;
    if (AutoSize) then
    begin
      AdjustAutoSize;
    end;
    Repaint;
  end;
end;

procedure TWMTrackBar.SetRailEndVisible(Value: Boolean);
begin
  if FRailEndVisible <> Value then
  begin
    FRailEndVisible := Value;
    Repaint;
  end;
end;

procedure TWMTrackBar.SetRailEndEnableColor(Value: TColor);
begin
  if FRailEndEnableColor <> Value then
  begin
    FRailEndEnableColor := Value;
    Repaint;
  end;
end;

procedure TWMTrackBar.SetRailEndDisableColor(Value: TColor);
begin
  if FRailEndDisableColor <> Value then
  begin
    FRailEndDisableColor := Value;
    Repaint;
  end;
end;

// Color Control
constructor TColorControl.Create(AOwner: TWMVideoScreenEx2);
begin
  inherited Create;
  FOwner := AOwner;
  ZeroMemory(@FDefault,SizeOf(TDDColorControl));
  with FDefault do
  begin
    dwSize := SizeOf(TDDCOLORCONTROL);
    dwFlags := DDCOLOR_BRIGHTNESS or DDCOLOR_CONTRAST or DDCOLOR_HUE
               or DDCOLOR_SATURATION or DDCOLOR_GAMMA or DDCOLOR_SHARPNESS
               or DDCOLOR_COLORENABLE;
    lBrightness := 750;
    lContrast := 10000;
    lGamma := 1;
    lHue := 0;
    lSaturation := 10000;
    lSharpness := 5;
    lColorEnable := integer(True);
    dwReserved1 := 0;
  end;
  FBrightness := FDefault.lBrightness;
  FContrast := FDefault.lContrast;
  FGamma := FDefault.lGamma;
  FHue := FDefault.lHue;
  FSaturation := FDefault.lSaturation;
  FSharpness := FDefault.lSharpness;
  FUtilColor := Bool(FDefault.lColorEnable);
end;

procedure TColorControl.ReadDefault;
var
  EnumPins   : IEnumPins;
  Pin        : IPin;
  ul         : cardinal;
  pd         : TPinDirection;
  MPC        : IMixerPinConfig2;
  Tel        : Integer;
  FG         : IFilterGraph;
  FilterList : TFilterList;
  Hr         : HResult;
  OVM        : IBaseFilter;
  FClass     : TGuid;
  Tmp        : TDDColorControl;
begin
  if (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState) or
     (TWMVideoScreenEx2(FOwner).FFilterGraph = nil) or
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = False) then Exit;

  MPC := nil;
  OVM := nil;
  FG  := nil;
  FG := TWMVideoScreenEx2(FOwner).FFilterGraph.FFilterGraph;
  FilterList := TFilterList.Create(FG);
  try
    for Tel := 0 to FilterList.Count -1 do
    begin
      FilterList[Tel].GetClassID(FClass);
      if IsEqualGuid(FClass, CLSID_OverlayMixer) then
        OVM := FilterList[Tel];
      if IsEqualGuid(FClass, CLSID_OverlayMixer2) then
        OVM := FilterList[Tel];
    end;

    if OVM = nil then Exit;
    Hr := OVM.EnumPins(EnumPins);
    if Failed(Hr) then Exit;

    Tel := 0;
    while (EnumPins.Next(1, Pin, @ul) = S_OK) and (ul = 1) and (Tel = 0) do
    begin
      Hr := Pin.QueryDirection(pd);
      if Failed(Hr) then Exit;

      if pd = PINDIR_INPUT then
      begin
        Hr := Pin.QueryInterface(IID_IMixerPinConfig2, MPC);
        if Failed(Hr) then Exit;
        Inc(Tel);
      end;
      Pin := nil;
    end;
    EnumPins := nil;

    ZeroMemory(@Tmp,SizeOf(TDDColorControl));
    Tmp.dwSize:=SizeOf(TDDCOLORCONTROL);

    Hr := MPC.GetOverlaySurfaceColorControls(Tmp);
    if Failed(Hr) then Exit;

    FDefault := Tmp;
  finally
    FilterList.Free;
    FG         := nil;
    OVM        := nil;
    EnumPins  := nil;
    Pin       := nil;
    MPC       := nil;
  end;
end;

procedure TColorControl.UpdateColorControls;
var
  EnumPins   : IEnumPins;
  Pin        : IPin;
  ul         : cardinal;
  pd         : TPinDirection;
  MPC        : IMixerPinConfig2;
  Tel        : Integer;
  FG         : IFilterGraph;
  FilterList : TFilterList;
  Hr         : HResult;
  OVM        : IBaseFilter;
  FClass     : TGuid;
  Tmp        : TDDColorControl;
begin
  if (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState) or
     (TWMVideoScreenEx2(FOwner).FFilterGraph = nil) or
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = False) then Exit;

  MPC := nil;
  OVM  := nil;
  FG   := nil;
  FG := TWMVideoScreenEx2(FOwner).FFilterGraph.FFilterGraph;
  FilterList := TFilterList.Create(FG);
  try
    for Tel := 0 to FilterList.Count -1 do
    begin
      FilterList[Tel].GetClassID(FClass);
      if IsEqualGuid(FClass, CLSID_OverlayMixer) then
        OVM := FilterList[Tel];
      if IsEqualGuid(FClass, CLSID_OverlayMixer2) then
        OVM := FilterList[Tel];
    end;

    if OVM = nil then Exit;
    Hr := OVM.EnumPins(EnumPins);
    if Failed(Hr) then Exit;

    Tel := 0;
    while (EnumPins.Next(1, Pin, @ul) = S_OK) and (ul = 1) and (Tel = 0) do
    begin
      Hr := Pin.QueryDirection(pd);
      if Failed(Hr) then Exit;

      if pd = PINDIR_INPUT then
      begin
        Hr := Pin.QueryInterface(IID_IMixerPinConfig2, MPC);
        if Failed(Hr) then Exit;
        Inc(Tel);
      end;
      Pin := nil;
    end;
    EnumPins := nil;

    Tmp.dwSize := SizeOf(TDDCOLORCONTROL);
    Tmp.dwFlags := DDCOLOR_BRIGHTNESS or DDCOLOR_CONTRAST or DDCOLOR_HUE or DDCOLOR_SATURATION or DDCOLOR_GAMMA or DDCOLOR_SHARPNESS or DDCOLOR_COLORENABLE;
    Tmp.lBrightness := FBrightness;
    Tmp.lContrast := FContrast;
    Tmp.lHue := FHue;
    Tmp.lSaturation := FSaturation;
    Tmp.lSharpness := FSharpness;
    Tmp.lGamma := FGamma;
    Tmp.lColorEnable := integer(FUtilColor);
    Tmp.dwReserved1 := 0;

    Hr := MPC.setOverlaySurfaceColorControls(Pointer(@Tmp));
    if Failed(Hr) then Exit;
  finally
    FilterList.Free;
    FG         := nil;
    OVM        := nil;
    EnumPins  := nil;
    Pin       := nil;
    MPC       := nil;
  end;
end;

procedure TColorControl.GetColorControls;
var
  EnumPins   : IEnumPins;
  Pin        : IPin;
  ul         : cardinal;
  pd         : TPinDirection;
  MPC        : IMixerPinConfig2;
  Tel        : Integer;
  FG         : IFilterGraph;
  FilterList : TFilterList;
  Hr         : HResult;
  OVM        : IBaseFilter;
  FClass     : TGuid;
  Tmp        : TDDColorControl;
begin
  if (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState) or
     (TWMVideoScreenEx2(FOwner).FFilterGraph = nil) or
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = False) then Exit;

  MPC := nil;
  OVM := nil;
  FG  := nil;
  FG := TWMVideoScreenEx2(FOwner).FFilterGraph.FFilterGraph;
  FilterList := TFilterList.Create(FG);
  try
    for Tel := 0 to FilterList.Count -1 do
    begin
      FilterList[Tel].GetClassID(FClass);
      if IsEqualGuid(FClass, CLSID_OverlayMixer) then
        OVM := FilterList[Tel];
      if IsEqualGuid(FClass, CLSID_OverlayMixer2) then
        OVM := FilterList[Tel];
    end;

    if OVM = nil then Exit;
    Hr := OVM.EnumPins(EnumPins);
    if Failed(Hr) then Exit;

    Tel := 0;
    while (EnumPins.Next(1, Pin, @ul) = S_OK) and (ul = 1) and (Tel = 0) do
    begin
      Hr := Pin.QueryDirection(pd);
      if Failed(Hr) then Exit;

      if pd = PINDIR_INPUT then
      begin
        Hr := Pin.QueryInterface(IID_IMixerPinConfig2, MPC);
        if Failed(Hr) then Exit;
        Inc(Tel);
      end;
      Pin := nil;
    end;
    EnumPins := nil;

    ZeroMemory(@Tmp,SizeOf(TDDColorControl));
    Tmp.dwSize := SizeOf(TDDCOLORCONTROL);

    Hr := MPC.GetOverlaySurfaceColorControls(Tmp);
    if Failed(Hr) then
    begin
      FBrightness := 750;
      FContrast := 10000;
      FHue := 0;
      FSaturation := 10000;
      FSharpness := 5;
      FGamma := 1;
      FUtilColor := True;
      Exit;
    end
    else
    begin
      FBrightness := Tmp.lBrightness;
      FContrast := Tmp.lContrast;
      FHue := Tmp.lHue;
      FSaturation := Tmp.lSaturation;
      FSharpness := Tmp.lSharpness;
      FGamma := Tmp.lGamma;
      FUtilColor := Bool(Tmp.lColorEnable);
    end;
  finally
    FilterList.Free;
    FG        := nil;
    OVM       := nil;
    EnumPins  := nil;
    Pin       := nil;
    MPC       := nil;
  end;
end;

procedure TColorControl.RestoreDefault;
begin
  FBrightness := FDefault.lBrightness;
  FContrast := FDefault.lContrast;
  FHue := FDefault.lHue;
  FSaturation := FDefault.lSaturation;
  FSharpness := FDefault.lSharpness;
  FGamma := FDefault.lGamma;
  FUtilColor := Bool(FDefault.lColorEnable);
  if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
       UpdateColorControls;
end;

Procedure TColorControl.SetBrightness(Value : Integer);
begin
  if (Value > -1) and (Value < 10001) then
  begin
    if Value <> FBrightness then
      FBrightness := Value;
    if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
         UpdateColorControls;
  end
  else
    raise Exception.CreateFmt('Value %d out of range. Value must bee between 0 -> 10.000', [Value]);
end;

Procedure TColorControl.SetContrast(Value : Integer);
begin
  if (Value > -1) and (Value < 20001) then
  begin
    if Value <> FContrast then
      FContrast := Value;
    if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
         UpdateColorControls;
  end
  else
    raise Exception.CreateFmt('Value %d out of range. Value must bee between 0 -> 20.000', [Value]);
end;

procedure TColorControl.SetHue(Value : Integer);
begin
  if (Value > -181) and (Value < 182) then
  begin
    if Value <> FHue then
      FHue := Value;
    if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
         UpdateColorControls;
  end
  else
    raise Exception.CreateFmt('Value %d out of range. Value must bee between -180 -> 180', [Value]);
end;

procedure TColorControl.SetSaturation(Value : Integer);
begin
  if (Value > -1) and (Value < 20001) then
  begin
    if Value <> FSaturation then
      FSaturation := Value;
    if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
         UpdateColorControls;
  end
  else
    raise Exception.CreateFmt('Value %d out of range. Value must bee between 0 -> 20.000', [Value]);
end;

procedure TColorControl.SetSharpness(Value : Integer);
begin
  if (Value > -1) and (Value < 11) then
  begin
    if Value <> FSharpness then
      FSharpness := Value;
    if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
         UpdateColorControls;
  end
  else
    raise Exception.CreateFmt('Value %d out of range. Value must bee between 0 -> 10', [Value]);
end;

procedure TColorControl.SetGamma(Value : Integer);
begin
  if (Value > 0) and (Value < 501) then
  begin
    if Value <> FGamma then
      FGamma := Value;
    if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
       (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
         UpdateColorControls;
  end
  else
    raise Exception.CreateFmt('Value %d out of range. Value must bee between 1 -> 500', [Value]);
end;

procedure TColorControl.SetUtilColor(Value : Boolean);
begin
  FUtilColor := Value;
  if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
       UpdateColorControls;
end;

function TColorControl.GetBrightness : Integer;
begin
  if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
       GetColorControls;
  Result := fBrightness;
end;

function TColorControl.GetContrast : Integer;
begin
  if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
       GetColorControls;
  Result := fContrast;
end;

function TColorControl.GetHue : Integer;
begin
  if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
       GetColorControls;
  Result := fHue;
end;

function TColorControl.GetSaturation : Integer;
begin
  if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
       GetColorControls;
  Result := fSaturation;
end;

function TColorControl.GetSharpness : Integer;
begin
  if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
       GetColorControls;
  Result := fSharpness;
end;

function TColorControl.GetGamma : Integer;
begin
  if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
       GetColorControls;
  Result := fGamma;
end;

function TColorControl.GetUtilColor : Boolean;
begin
  if (not (csDesigning in TWMVideoScreenEx2(FOwner).ComponentState)) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph <> nil) and
     (TWMVideoScreenEx2(FOwner).FFilterGraph.Active = True) then
       GetColorControls;
  Result := fUtilColor;
end;

// ---------------------- WMVideoScreenEx2Capabilities -------------------

constructor TWMVideoScreenEx2Caps.create(AOwner: TWMVideoScreenEx2);
begin
  inherited Create;
  Owner := AOwner;
end;

function TWMVideoScreenEx2Caps.GetCanOverlay : Boolean;
begin
  Result := TWMVideoScreenEx2(Owner).FOverlayMixer <> nil;
end;

function TWMVideoScreenEx2Caps.GetCanControlBrigtness : Boolean;
begin
  if TWMVideoScreenEx2(Owner).FColorControl <> nil then
    Result := TWMVideoScreenEx2(Owner).FColorControl.FDefault.dwFlags and DDCOLOR_BRIGHTNESS = DDCOLOR_BRIGHTNESS
  else
    Result := False;
end;

function TWMVideoScreenEx2Caps.GetCanControlContrast : Boolean;
begin
  if TWMVideoScreenEx2(Owner).FColorControl <> nil then
    Result := TWMVideoScreenEx2(Owner).FColorControl.FDefault.dwFlags and DDCOLOR_CONTRAST = DDCOLOR_CONTRAST
  else
    Result := False;
end;

function TWMVideoScreenEx2Caps.GetCanControlHue : Boolean;
begin
  if TWMVideoScreenEx2(Owner).FColorControl <> nil then
    Result := TWMVideoScreenEx2(Owner).FColorControl.FDefault.dwFlags and DDCOLOR_HUE = DDCOLOR_HUE
  else
    Result := False;
end;

function TWMVideoScreenEx2Caps.GetCanControlSaturation : Boolean;
begin
  if TWMVideoScreenEx2(Owner).FColorControl <> nil then
    Result := TWMVideoScreenEx2(Owner).FColorControl.FDefault.dwFlags and DDCOLOR_SATURATION = DDCOLOR_SATURATION
  else
    Result := False;
end;

function TWMVideoScreenEx2Caps.GetCanControlSharpness : Boolean;
begin
  if TWMVideoScreenEx2(Owner).FColorControl <> nil then
    Result := TWMVideoScreenEx2(Owner).FColorControl.FDefault.dwFlags and DDCOLOR_SHARPNESS = DDCOLOR_SHARPNESS
  else
    Result := False;
end;

function TWMVideoScreenEx2Caps.GetCanControlGamma : Boolean;
begin
  if TWMVideoScreenEx2(Owner).FColorControl <> nil then
    Result := TWMVideoScreenEx2(Owner).FColorControl.FDefault.dwFlags and DDCOLOR_GAMMA = DDCOLOR_GAMMA
  else
    Result := False;
end;

function TWMVideoScreenEx2Caps.GetCanControlUtilizedColor : Boolean;
begin
  if TWMVideoScreenEx2(Owner).FColorControl <> nil then
    Result := TWMVideoScreenEx2(Owner).FColorControl.FDefault.dwFlags and DDCOLOR_COLORENABLE = DDCOLOR_COLORENABLE
  else
    Result := False;
end;

// Overlay Callback

constructor TOverlayCallBack.Create(Owner : TObject);
begin
  AOwner := Owner;
end;

function TOverlayCallback.OnUpdateOverlay(bBefore: BOOL; dwFlags: DWORD; bOldVisible: BOOL;
             var prcOldSrc, prcOldDest: TRECT; bNewVisible: BOOL; var prcNewSrc, prcNewDest: TRECT): HRESULT; stdcall;
begin
  Result := S_OK;
end;

function TOverlayCallback.OnUpdateColorKey(var pKey: TCOLORKEY; dwColor: DWORD): HRESULT; stdcall;
begin
  TWMVideoScreenEx2(AOwner).FColorKey := pKey.HighColorValue;
  if Assigned(TWMVideoScreenEx2(AOwner).FOnColorKey) then
    TWMVideoScreenEx2(AOwner).FOnColorKey(Self);
  Result := S_OK;
end;

function TOverlayCallback.OnUpdateSize(dwWidth, dwHeight, dwARWidth, dwARHeight: DWORD): HRESULT; stdcall;
begin
  if (AOwner = nil) then
  begin
    Result := S_OK;
    Exit;
  end;
  TWMVideoScreenEx2(AOwner).GetVideoInfo;
  TWMVideoScreenEx2(AOwner).Clearback;
  Result := S_OK;
end;

// WMVideoScreenEx

procedure TWMVideoScreenEx2.NotifyFilter(operation: TFilterOperation; Param: integer);
var
  i: integer;
  EnumPins: TPinList;
  pGB : IGraphBuilder;
begin
  EnumPins := nil;
  pGB := nil;
  try
    case operation of
      foAdding:   begin
                    GraphWasUpdatet  := False;
                    CoCreateInstance(CLSID_VideoRenderer, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter ,FBaseFilter);
                  end;
      foAdded:    begin
                    FBaseFilter.QueryInterface(IVideoWindow, FVideoWindow);
                  end;
      foRemoving: begin
                    if FOverlayMixer <> nil then
                    begin
                      FColorControl.RestoreDefault;
                      FBaseFilter.Stop;
                      EnumPins := TPinList.Create(FOverlayMixer);
                      if EnumPins.Count > 0 then
                        for i := 0 to EnumPins.Count - 1 do
                          EnumPins.Items[i].Disconnect;
                    end;
                    if FBaseFilter <> nil then
                    begin
                      FBaseFilter.Stop;
                      EnumPins := TPinList.Create(FBaseFilter);
                      if EnumPins.Count > 0 then
                        for i := 0 to EnumPins.Count - 1 do
                          EnumPins.Items[i].Disconnect;
                    end;
                    if FDDXM <> nil then
                      FDDXM.SetCallbackInterface(nil, 0);
                    if OverlayCallback <> nil then
                      OverlayCallback := nil;
                  end;
      foRemoved : begin
                    GraphWasUpdatet  := False;
                    FDDXM          := nil;
                    FOverlayMixer    := nil;
                    FVideoRenderer   := nil;
                    FVideoWindow     := nil;
                    FBaseFilter      := nil;
                  end;
    end;
  finally
    if EnumPins <> nil then
      EnumPins.Free;
    pGB := nil;
  end;
end;

procedure TWMVideoScreenEx2.GraphControlEvent(Event: Longint; Param1, Param2: LONG_PTR);
begin
  case Event of
    EC_PALETTE_CHANGED : RefreshVideoWindow;
    EC_CLOCK_CHANGED   : begin
                           if GraphBuildOk then SetVideoZOrder;
                           SetZoom(FZoom);
                           SetAspectMode(FAspectMode);
                           if GraphBuildOk then ClearBack;
                         end;

    end;
end;

function TWMVideoScreenEx2.GetName: string;
begin
  result := name;
end;

procedure TWMVideoScreenEx2.MediaControlEvent(Event: TMediaControlEvent; Param: integer = 0);
var
  FilterInfo: TFilterInfo;
  FilterList: TFilterList;
  i: integer;
  GUID: TGUID;
  TmpName : WideString;
begin
  FilterList := nil;
  try
    case Event of
       mceDVDRendered: begin // mean our Video Filter have been removed
                        ZeroMemory(@FilterInfo, SizeOf(TFilterInfo));
                        FBaseFilter.QueryFilterInfo(FilterInfo);
                        if not assigned(FilterInfo.pGraph) then
                        begin
                          FilterList:= TFilterList.Create(FilterGraph.FFilterGraph);
                          if FilterList.Count > 0 then
                            for i := 0 to FilterList.Count - 1 do
                            begin
                              FilterList.Items[i].GetClassID(GUID);
                              if ISEqualGUID(GUID, CLSID_VideoRenderer) then
                              begin
                                FOverlayMixer  := nil;
                                FBaseFilter    := nil;
                                FVideoWindow   := nil;
                                FVideoRenderer := nil;
                                FBaseFilter := FilterList.Items[i];
                                FBaseFilter.QueryInterface(IVideoWindow, FVideoWindow);
                                GraphBuildOk := Succeeded(UpdateGraph);
                                if GraphBuildOk then
                                begin
                                  FColorControl.ReadDefault; // Read the Colorcontrols settings of the OverlayMixer.
                                  FColorControl.UpdateColorControls; // Apply our settings to the ColorControls.
                                end;
                                RefreshVideoWindow;
                                break;
                              end
                              else
                              if ISEqualGUID(GUID, CLSID_VideoMixingRenderer) then
                              begin
                                FOverlayMixer  := nil;
                                FBaseFilter    := nil;
                                FVideoRenderer := nil;
                                TmpName := Name;
                                if FVideoWindow <> nil then
                                  FilterGraph.FFilterGraph.AddFilter(FVideoWindow as IBaseFilter, PWideChar(TmpName));
                                FBaseFilter := FVideoWindow as IBaseFilter;
                                GraphBuildOk := Succeeded(UpdateGraph);
                                if GraphBuildOk then
                                begin
                                  FColorControl.ReadDefault; // Read the Colorcontrols settings of the OverlayMixer.
                                  FColorControl.UpdateColorControls; // Apply our settings to the ColorControls.
                                end;
                                RefreshVideoWindow;
                                break;
                              end;
                            end;
                        end;
                      end;
       mcePlay:       begin
                        if not GraphWasUpdatet then
                        begin
                          GraphBuildOk := Succeeded(UpdateGraph);
                          if GraphBuildOk then
                          begin
                            FColorControl.ReadDefault; // Read the Colorcontrols settings of the OverlayMixer.
                            FColorControl.UpdateColorControls; // Apply our settings to the ColorControls.
                          end;
                          RefreshVideoWindow;
                        end;
                        if GraphBuildOk then
                        begin
                          if (not FOverlayVisible) and (not FDesktopPlay) then
                          begin
                            FOverlayVisible := True;
                            if Assigned(FOnOverlay) then
                              FOnOverlay(Self, True);
                            Clearback;
                          end;
                        end;
                      end;
       mcePause:      begin
                        if not GraphWasUpdatet then
                        begin
                          GraphBuildOk := Succeeded(UpdateGraph);
                          if GraphBuildOk then
                          begin
                            FColorControl.ReadDefault; // Read the Colorcontrols settings of the OverlayMixer.
                            FColorControl.UpdateColorControls; // Apply our settings to the ColorControls.
                          end;
                          RefreshVideoWindow;
                        end;
                        if GraphBuildOk then
                          if (not FOverlayVisible) and (not FDesktopPlay) then
                          begin
                            FOverlayVisible := True;
                            if Assigned(FOnOverlay) then
                              FOnOverlay(Self, True);
                            Clearback;
                          end;
                      end;
       mceStop:       begin
                        if not GraphWasUpdatet then
                        begin
                          GraphBuildOk := Succeeded(UpdateGraph);
                          if GraphBuildOk then
                          begin
                            FColorControl.ReadDefault; // Read the Colorcontrols settings of the OverlayMixer.
                            FColorControl.UpdateColorControls; // Apply our settings to the ColorControls.
                          end;
                          RefreshVideoWindow;
                        end;
                        if GraphBuildOk then
                          if FOverlayVisible then
                          begin
                            FOverlayVisible := False;
                            Clearback;
                            if Assigned(FOnOverlay) then
                              FOnOverlay(Self, False);
                          end;
                      end;
      mceFileRendered:begin
                        GraphBuildOk := Succeeded(UpdateGraph);
                        if GraphBuildOk then
                        begin
                          FColorControl.ReadDefault; // Read the Colorcontrols settings of the OverlayMixer.
                          FColorControl.UpdateColorControls; // Apply our settings to the ColorControls.
                        end;
                        RefreshVideoWindow;
                      end;
    end;
  finally
    if FilterList <> nil then
      FilterList.Free;
  end;
end;

procedure TWMVideoScreenEx2.RefreshVideoWindow;
begin
  if FVideoWindow <> nil then
    with FVideoWindow do
    begin
      if FIsVideoWindowOwner then
        put_Owner(Handle)
      else
        put_Owner(Parent.Handle);
      put_WindowStyle(FWindowStyle or WS_CHILD or WS_CLIPSIBLINGS);
      put_WindowStyleEx(FWindowStyleEx);
      if FIsVideoWindowOwner then
        FVideoWindow.SetWindowPosition(0, 0, Width, Height)
      else
        FVideoWindow.SetWindowPosition(Left, Top, Width, Height);
      if Name <> '' then
        put_Caption(Name);
      put_MessageDrain(Handle);
      Application.ProcessMessages;
      put_AutoShow(not FDesktopPlay);
    end;
end;

function TWMVideoScreenEx2.GetFilter: IBaseFilter;
begin
  result := FBaseFilter;
end;

constructor TWMVideoScreenEx2.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents,
  csDoubleClicks, csReflector];
  TabStop   := True;
  Height    := 240;
  Width     := 320;
  color     := $000000;
  FColorKey := $100010; //clNone;
  FFullScreen := False;
  FColorControl := TColorControl.create(Self);
  FCaps := TWMVideoScreenEx2Caps.Create(Self);
  AspectRatio := rmLetterBox;
  DigitalZoom := 0;
  GraphBuildOK := False;
  FNoScreenSaver := False;
  FIdleCursor := 0;
  if (csDesigning in componentstate) then Exit;
  FFullScreenControl := TForm.Create(nil);
  FFullScreenControl.Color := Color;
  FFullScreenControl.DefaultMonitor := dmDesktop;
  FFullScreenControl.BorderStyle := bsNone;
  FFullScreenControl.OnCloseQuery := FullScreenCloseQuery;
  FOldParent := nil;
  FMonitor := nil;
  FVideoWindowHandle := 0;
  GraphWasUpdatet := False;
  Application.OnIdle := MyIdleHandler;
end;

destructor TWMVideoScreenEx2.Destroy;
begin
  if DesktopPlayback then
    NormalPlayback;

  if FDDXM <> nil then
    FDDXM.SetCallbackInterface(nil, 0);
  OverlayCallback := nil;
  FOverlayMixer   := nil;
  FilterGraph     := nil;
  FVideoWindow    := nil;
  FVideoRenderer  := nil;
  FCaps.Free;
  FColorControl.Free;
  Application.OnIdle := nil;
  inherited Destroy;
end;

procedure TWMVideoScreenEx2.resize;
begin
  if (FVideoWindow <> nil) and (not FFullScreen) and (not DesktopPlayback) then
    if FIsVideoWindowOwner then
      FVideoWindow.SetWindowPosition(0, 0, Width, Height)
    else
      FVideoWindow.SetWindowPosition(Left, Top, Width, Height);
end;

procedure TWMVideoScreenEx2.Loaded;
begin
  inherited Loaded;
  FWindowStyle   := GetWindowLong(Handle, GWL_STYLE);
  FWindowStyleEx := GetWindowLong(Handle, GWL_EXSTYLE);
end;

procedure TWMVideoScreenEx2.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if ((AComponent = FFilterGraph) and (Operation = opRemove)) then
      FFilterGraph := nil;
end;

procedure TWMVideoScreenEx2.SetFilterGraph(AFilterGraph: TWMFilterGraph);
begin
  if AFilterGraph = FFilterGraph then exit;
  if FFilterGraph <> nil then
  begin
    FFilterGraph.RemoveFilter(Self);
    FFilterGraph.RemoveControlEvent(Self);
  end;
  if AFilterGraph <> nil then
  begin
    AFilterGraph.AddFilter(Self);
    AFilterGraph.AddControlEvent(Self);
  end;
  FFilterGraph := AFilterGraph;
end;

procedure TWMVideoScreenEx2.SetTopMost(TopMost: boolean);
begin
  FTopMost := TopMost;
end;

procedure TWMVideoScreenEx2.SetVideoZOrder;
var
  input      : IPin;
  enum       : IEnumPins;
  ColorKey   : TColorKey;
  dwColorKey : DWord;
  MPC       : IMixerPinConfig;
begin
  if not GraphBuildOK then Exit;
  try
    ColorKey.KeyType := CK_INDEX or CK_RGB;
    ColorKey.PaletteIndex := 0;
    ColorKey.LowColorValue := $000F000F;
    ColorKey.HighColorValue := $000F000F;

    FVideoWindowHandle := findWindowEx(Parent.handle, 0, 'VideoRenderer', pchar(name));
    if FVideoWindowHandle = 0 then
      FVideoWindowHandle := findWindowEx(0, 0, 'VideoRenderer', pchar(name));
    if FVideoWindowHandle = 0 then Exit;
    SetWindowPos(FVideoWindowHandle, Handle, 0, 0, 0, 0, SWP_SHOWWINDOW or SWP_NOSIZE or SWP_NOMOVE or SWP_NOCOPYBITS or SWP_NOACTIVATE);
    if (FVideoWindowHandle <> 0) then
    begin
      FOverlayMixer.EnumPins(Enum);
      Enum.Next(1, Input, nil);

      if Succeeded(Input.QueryInterface(IID_IMixerPinConfig2, MPC)) then
      begin
        MPC.GetColorKey(ColorKey, dwColorKey);
        FColorKey := ColorKey.HighColorValue;
        if Assigned(FOnColorKey) then
          FOnColorKey(Self);
      end;
    end;
  finally
    Input := nil;
    Enum  := nil;
    MPC   := nil;
  end;
end;

function TWMVideoScreenEx2.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  result := inherited QueryInterface(IID, Obj);
  if failed(result) and assigned(FBaseFilter) then
    result := FBaseFilter.QueryInterface(IID, Obj);
end;

function TWMVideoScreenEx2.UpdateGraph : HResult;
Type
  TConnectAction = (caConnect, caDisConnect);

  PConnection = ^TConnection;
  TConnection = record
    FromPin : IPin;
    ToPin   : IPin;
    Action  : TConnectAction;
  end;

var
  FilterList    : TFilterList;
  VMRPinList    : TPinList;
  OVMPinList    : TPinList;
  TmpPinList    : TPinList;
  OrigConnections : TList;
  TmpVMRPinList : TPinList;
  Connection : pConnection;

  i, a: integer;
  GUID: TGUID;
  pGB : IGraphBuilder;
  VRInputPin,
  VRConnectedToPin : IPin;
  OVMInputPin      : IPin;
  OVMOutputPin     : IPIN;
  Pin              : IPin;
  pEnumPins        : IEnumPins;
  ul               : cardinal;
  pd               : TPinDirection;
  PinInfo          : TPinInfo;
  Hr               : HResult;
  VMR              : IBaseFilter;
  Line21Dec,
  Line21Dec2       : IBaseFilter;
  OVMInConected    : Boolean;
  OVMOutConected   : Boolean;
  Found            : Boolean;
label
  FailedSoReconnect, Cleanup, SetDrawExclMode;
begin
  // Check if we are using Overlay.
  FOverlayMixer := nil;
  FVideoRenderer := nil;
  VMR            := nil;
  Line21Dec      := nil;
  Line21Dec2     := nil;

  GraphWasUpdatet := True;
  OrigConnections := TList.Create;
  FilterList:= TFilterList.Create(FilterGraph.FFilterGraph);
  if FilterList.Count > 0 then
  for i := 0 to FilterList.Count - 1 do
  begin
    FilterList.Items[i].GetClassID(GUID);
    if ISEqualGUID(GUID, CLSID_OverlayMixer) then
      FOverlayMixer := FilterList.Items[i];
    if ISEqualGUID(GUID, CLSID_VideoMixingRenderer) then
      VMR := FilterList.Items[i];
    if ISEqualGUID(GUID, CLSID_VideoRenderer) then
      FVideoRenderer := FilterList.Items[i];
  end;

  // The Graph holds no overlay mixer filter, Let's add one.
  Result := FFilterGraph.QueryInterface(IID_IGraphBuilder, pGB);
  if Failed(Result) then
  begin
    Goto Cleanup;
  end;

  if FOverlayMixer <> nil then
  begin
    // Check if The Overlay Mixer that already exists is connected
    // correct to out VideoWindow
    OVMInConected  := False;
    OVMOutConected := False;
    OVMPinList := TPinList.Create(FOverlayMixer);
    for i := 0 To OVMPinList.Count -1 do
    begin
      OVMPinList.Items[i].QueryDirection(pd);
      if pd = PINDIR_OUTPUT then
      begin
        if Succeeded(OVMPinlist.Items[i].ConnectedTo(Pin)) then
        begin
          Pin.QueryPinInfo(PinInfo);
          if PinInfo.pFilter = FVideoRenderer then
            OVMOutConected := True;
        end;
      end
      else
      begin
        if Succeeded(OVMPinlist.Items[i].ConnectedTo(Pin)) then
          OVMInConected := True;
      end;
    end;
    if (not OVMOutConected) or (not OVMInConected) then
    begin
      Result := E_FAIL;
      Goto Cleanup;
    end
    else
    begin
      // Everything looks okay stop here.
      OVMPinList.Free;
      Goto SetDrawExclMode;
    end;
  end;

  Result := CoCreateInstance(CLSID_OverlayMixer, nil, CLSCTX_INPROC, IID_IBaseFilter, FOverlayMixer);
  if Failed(Result) then goto Cleanup;

  Result := pGB.AddFilter(fOverlayMixer, 'Overlay Mixer');
  if Failed(Result) then goto Cleanup;

  if FVideoRenderer = nil then
  begin
    Result := E_Fail;
    Goto Cleanup;
  end;

  Result := FVideoRenderer.EnumPins(pEnumPins);
  if Failed(Result) then goto Cleanup;

  Result := pEnumPins.Next(1, VRInputPin, @ul);
  if Failed(Result) then goto Cleanup;

  Result := VRInputPin.QueryDirection(pd);
  if (Failed(Result)) or (PD <> PINDIR_INPUT) then goto Cleanup;

  if VMR <> nil then
  begin
    // The Graph Uses the new VideoMixerRenderer let's try to connect
    // all filter connected to the VideoMixerRenderer to the Overlay
    // Mixer filter instead.
    VMRPinList := TPinList.Create(VMR);
    OVMPinList := TPinList.Create(FOverlayMixer);
    TmpVMRPinList := TPinList.Create;

    I := 0;
    while (i < VMRPinList.Count) and (Succeeded(VMRPinList.Items[i].ConnectedTo(Pin))) do
    begin
      // Let's find the first Input Pin on the overlay mixer not
      // connected to anything.

      Result := Pin.Disconnect;
      if Failed(Result) then goto FailedSoReconnect;

      Result := VMRPinList.Items[i].Disconnect;
      if Failed(Result) then goto FailedSoReconnect;

      New(Connection);
      Connection^.FromPin := VMRPinList.Items[i];
      Connection^.ToPin := Pin;
      Connection^.Action := caDisconnect;
      OrigConnections.Add(Connection);

      TmpVMRPinList.Add(Pin);
      VMRPinList.Update;
      Inc(i);
    end;

    i := 0;
    Repeat
      Pin := TmpVMRPinList[i];
      a := 0;
      Found := False;
      Repeat
        OVMPinList.Items[a].QueryDirection(pd);
        if pd = PINDIR_INPUT then
        begin
          OVMInputPin := OVMPinList.Items[a];
          if Failed(OVMPinList.Items[a].ConnectedTo(OVMOutputPin)) then
          begin
            Found := True;
          end;
        end;
        OVMPinList.Update;
        inc(a);
      until (a >= OVMPinList.count) or (Found);
      if not Found then
      begin
        VMRPinList.Free;
        OVMPinList.Free;
        Result := E_Fail;
        goto FailedSoReconnect;
      end;

      // Before connecting we need to check if the filter we ar working on is a Line21 Decoder2
      // And the exchange it with a Line21 Decoder because The Overlay Mixer Filter cannot connect
      // with a Line21 Decoder2
      Pin.QueryPinInfo(PinInfo);
      PinInfo.pFilter.GetClassID(GUID);

      if ISEqualGUID(GUID, CLSID_Line21Decoder2) then
      begin
        Line21Dec2 := PinInfo.pFilter;

        TmpPinList := TPinList.Create(Line21Dec2);
        Result := TmpPinList.Items[0].ConnectedTo(Pin);
        if Failed(Result) then goto FailedSoReconnect;

        Result := TmpPinList.Items[0].Disconnect;
        if Failed(Result) then goto FailedSoReconnect;

        Result := Pin.Disconnect;
        if Failed(Result) then goto FailedSoReconnect;

        New(Connection);
        Connection^.FromPin := Pin;
        Connection^.ToPin := TmpPinList.Items[0];
        Connection^.Action := caDisconnect;
        OrigConnections.Add(Connection);
        TmpPinList.Free;

        Result := CoCreateInstance(CLSID_Line21Decoder, nil, CLSCTX_INPROC, IID_IBaseFilter, Line21Dec);
        if Failed(Result) then goto Cleanup;

        Result := FilterGraph.FFilterGraph.AddFilter(Line21Dec, 'Line21 Decoder');
        if Failed(Result) then goto Cleanup;

        TmpPinList := TPinList.Create(Line21Dec);

        Result := FilterGraph.FFilterGraph.Connect(Pin, TmpPinList.Items[0]);
        if Failed(Result) then goto Cleanup;

        New(Connection);
        Connection^.FromPin := Pin;
        Connection^.ToPin := TmpPinList.Items[0];
        Connection^.Action := caConnect;
        OrigConnections.Add(Connection);

        Pin := TmpPinList.Items[1];
        TmpPinList.Free;

        Result := pGB.Connect(Pin, OVMInputPin);
        if Failed(Result) then
        begin
          VMRPinList.Free;
          OVMPinList.Free;
          Goto Failedsoreconnect;
        end;

        New(Connection);
        Connection^.FromPin := Pin;
        Connection^.ToPin := OVMInputPin;
        Connection^.Action := caConnect;
        OrigConnections.Add(Connection);
      end
      else
      begin
        Result := pGB.Connect(Pin, OVMInputPin);

//SaveGraphFile(FFilterGraph.FilterGraph, Format('C:\F%d.grf', [1]));

        if Failed(Result) then
        begin
          VMRPinList.Free;
          OVMPinList.Free;
          Goto Failedsoreconnect;
        end;

        New(Connection);
        Connection^.FromPin := Pin;
        Connection^.ToPin := OVMInputPin;
        Connection^.Action := caConnect;
        OrigConnections.Add(Connection);
      end;

      OVMPinList.Update;
      inc(i);
    until I >= TmpVMRPinList.Count;

    VMRPinList.Free;
    OVMPinList.Free;
    TmpVMRPinList.Free;
  end
  else
  begin
    Result := VRInputPin.ConnectedTo(VRConnectedToPin);
    if Failed(Result) then goto FailedSoReconnect;

    Result := VRInputPin.Disconnect;
    if Failed(Result) then goto FailedSoReconnect;

    Result := VRConnectedToPin.Disconnect;
    if Failed(Result) then goto FailedSoReconnect;

    New(Connection);
    Connection^.FromPin := VRInputPin;
    Connection^.ToPin := VRConnectedToPin;
    Connection^.Action := caDisconnect;
    OrigConnections.Add(Connection);

    OVMPinList := TPinList.Create(FOverlayMixer);
    a := 0;
    Found := False;
    Repeat
      OVMPinList.Items[a].QueryDirection(pd);
      if pd = PINDIR_INPUT then
      begin
        OVMInputPin := OVMPinList.Items[a];
        if Failed(OVMPinList.Items[a].ConnectedTo(Pin)) then
          Found := True;
      end;
      inc(a);
    until (a >= OVMPinList.count) or (Found);
    if not Found then
    begin
      OVMPinList.Free;
      Result := E_Fail;
      Goto Cleanup;
    end;

    result := pGB.Connect(VRConnectedToPin, OVMInputPin);
    if Failed(Result) then
    begin
      OVMPinList.Free;
      Goto FailedSoReconnect;
    end;

    New(Connection);
    Connection^.FromPin := VRConnectedToPin;
    Connection^.ToPin := OVMInputPin;
    Connection^.Action := caConnect;
    OrigConnections.Add(Connection);

    OVMPinList.Free;
  end;

  Result := FOverlayMixer.FindPin('Output', OVMOutputPin);
  if Failed(Result) then goto FailedSoReconnect;

  Result := pGB.Connect(OVMOutputPin, VRInputPin);
  if Failed(Result) then goto FailedSoReconnect;

  New(Connection);
  Connection^.FromPin := OVMOutputPin;
  Connection^.ToPin := VRInputPin;
  Connection^.Action := caConnect;
  OrigConnections.Add(Connection);

SetDrawExclMode:

  Result := FOverlayMixer.QueryInterface(IID_IDDrawExclModeVideo, FDDXM);
  if Failed(Result) then goto FailedSoReconnect;

  OverlayCallback := TOverlayCallback.Create(Self);

  Result := FDDXM.SetCallbackInterface(OverlayCallBack, 0);
  if Failed(Result) then goto FailedSoReconnect;

  if Line21Dec2 <> nil then
    Filtergraph.FFilterGraph.RemoveFilter(Line21Dec2);

  if VMR <> nil then
    Filtergraph.FFilterGraph.RemoveFilter(VMR);

  Goto Cleanup;

  FailedSoReconnect:
    for i := OrigConnections.Count -1 downto 0 do
    begin
      Connection := OrigConnections[i];
      Case Connection^.Action of
        caConnect    : begin
                         Connection^.FromPin.Disconnect;
                         Connection^.ToPin.Disconnect;
                       end;
        caDisconnect : begin
                         pGB.Connect(Connection^.FromPin, Connection^.ToPin);
                       end;
      end;
    end;

    if Line21Dec <> nil then
      FilterGraph.FFilterGraph.RemoveFilter(Line21Dec);

    Hr := pGB.RemoveFilter(FOverlayMixer);
    if Failed(Hr) then
    begin
      Result := Hr;
      Goto CleanUp;
    end;

    FOverlayMixer := nil;

    if VMR <> nil then
    begin
      pGB.RemoveFilter((FVideoWindow as IBaseFilter));
      FVideoWindow := nil;
      FVideoRenderer := VMR;
      FVideoWindow := (VMR as IVIdeoWindow);
    end;

  Cleanup:
    for i := 0 to OrigConnections.Count -1 do
    begin
      Connection := OrigConnections[i];
      Connection^.FromPin := nil;
      Connection^.ToPin := nil;
    end;

    VMR := nil;
    pEnumPins := nil;
    OVMInputpin := nil;
    OVMOutputPin := nil;
    VRInputPin := nil;
    VRConnectedToPin := nil;
    Line21Dec := nil;
    Line21Dec2 := nil;
    OrigConnections.Free;
    FilterList.Free;
end;

procedure TWMVideoScreenEx2.WndProc(var Message: TMessage);
begin
  if (csDesigning in ComponentState) then
  begin
    inherited WndProc(Message);
    Exit;
  end;

  if ((Message.Msg = WM_CONTEXTMENU) and FullScreen) then
    begin
      if assigned(PopupMenu) then
        if PopupMenu.AutoPopup then
        begin
          PopupMenu.Popup(mouse.CursorPos.X, mouse.CursorPos.Y);
          Message.Result := 1;
        end;

      inherited WndProc(Message);
      Exit;
    end;

  if (Message.Msg = WM_ERASEBKGND) and (GraphBuildOk) then
  begin
    Message.Result := -1;
    Exit;
  end;

  if FNoScreenSaver then
    if (Message.Msg = SC_SCREENSAVE) or (Message.Msg = SC_MONITORPOWER) then
    begin
      Message.Result := 0;
      Exit;
    end;

  inherited WndProc(Message);
end;

procedure TWMVideoScreenEx2.ClearBack;
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  BackBrush, OverlayBrush : HBrush;
begin
  BackBrush := 0;
  OverlayBrush := 0;
  if (csDestroying in componentstate) then exit;
  DC := GetDC(0);
  MemBitmap := CreateCompatibleBitmap(DC, ClientRect.Right, ClientRect.Bottom);
  ReleaseDC(0, DC);
  MemDC := CreateCompatibleDC(0);
  OldBitmap := SelectObject(MemDC, MemBitmap);
  try
    DC := GetDC(Handle);
    BackBrush := CreateSolidBrush(Color);
    FillRect(MemDC, Rect(0,0, ClientRect.Right, ClientRect.Bottom), BackBrush);
    if not (csDesigning in ComponentState) then
    begin
      if Succeeded(GetVideoInfo) and (FOverlayVisible) then
      begin
        OverlayBrush := CreateSolidBrush(FColorKey);
        FillRect(MemDC, FVideoRect, OverlayBrush);
      end;
    end;
    BitBlt(DC, 0, 0, Self.ClientRect.Right, Self.ClientRect.Bottom, MemDC, 0, 0, SRCCOPY);
  finally
    SelectObject(MemDC, OldBitmap);
    DeleteDC(MemDC);
    DeleteObject(MemBitmap);
    DeleteObject(BackBrush);
    DeleteObject(OverlayBrush);
    ReleaseDC(Handle, DC);
  end;
  if Assigned(FOnPaint) then FOnPaint(self);
end;

procedure TWMVideoScreenEx2.Paint;
begin
  inherited Paint;
  clearback;
end;

function TWMVideoScreenEx2.GetVideoInfo : HResult;
Var
  BasicVideo : IBasicVideo2;
  AspX, AspY : DWord;
  VideoWidth, VideoHeight : DWord;
begin
  Result := E_Fail;
  if (FVideoWindow = nil) or (FBaseFilter = nil) or (FDDXM = nil) or
     (FVideoRenderer = nil) or (FOverlayMixer = nil) then Exit;

  try
    if FAspectMode = rmLetterbox then
    begin
      FDDXM.GetNativeVideoProps(VideoWidth, VideoHeight, AspX, AspY);
      FVideoRect := StretchRect(ClientRect, Rect(0,0, AspX, AspY));
    end
    else
      FVideoRect := ClientRect;
    Result := S_OK;
  finally
    BasicVideo := nil;
  end;
end;

Procedure TWMVideoScreenEx2.StartDesktopPlayback;
type
 TMonitorDefaultTo = (mdNearest, mdNull, mdPrimary);
const
  MonitorDefaultFlags: array[TMonitorDefaultTo] of DWORD = (MONITOR_DEFAULTTONEAREST,
                                                            MONITOR_DEFAULTTONULL,
                                                            MONITOR_DEFAULTTOPRIMARY);
  function FindMonitor(Handle: HMONITOR): TMonitor;
  var
    I: Integer;
  begin
    Result := nil;
    for I := 0 to Screen.MonitorCount - 1 do
    if HMonitor(Screen.Monitors[I].Handle) = HMonitor(Handle) then
    begin
      Result := Screen.Monitors[I];
      break;
    end;
  end;

  function MonitorFromWindow(const Handle: THandle;
    MonitorDefault: TMonitorDefaultTo = mdNearest): TMonitor;
  begin
    Result := FindMonitor(MultiMon.MonitorFromWindow(Handle,
      MonitorDefaultFlags[MonitorDefault]));
  end;
begin
  StartDesktopPlayback(MonitorfromWindow(Self.Handle));
end;

procedure TWMVideoScreenEx2.StartDesktopPlayBack(OnMonitor : TMonitor);

  procedure SetWallpaper(sWallpaperBMPPath : String);
  var
    reg : TRegistry;
  begin
    reg := TRegistry.Create;
    with reg do
    begin
      RootKey := HKEY_CURRENT_USER;
      if KeyExists('\Control Panel\Desktop') then
        if OpenKey('\Control Panel\Desktop', False) then
        begin
          if ValueExists('WallPaper') then
            WriteString('WallPaper', sWallpaperBMPPath);
        end;
    end;
    reg.Free;
    SystemParametersInfo(SPI_SETDESKWALLPAPER, 0, nil, SPIF_SENDWININICHANGE );
  end;

  function GetWallpaper : String;
  var
    reg : TRegistry;
  begin
    Result := '';
    reg := TRegistry.Create;
    with reg do
    begin
      RootKey := HKEY_CURRENT_USER;
      if KeyExists('\Control Panel\Desktop') then
        if OpenKey('\Control Panel\Desktop', False) then
        begin
          if ValueExists('WallPaper') then
            Result := ReadString('Wallpaper');
        end;
    end;
    reg.Free;
  end;
var
  ColorIndex : Integer;
  Color : Longint;
begin
  if DesktopPlayback then Exit;

  FMonitor := OnMonitor;
  OldDesktopPic := GetWallpaper;
  ColorIndex:=COLOR_DESKTOP;
  OldDesktopColor := GetSysColor(ColorIndex);

  SetWallPaper('');
  Color := ColorTorgb(FColorKey);
  SetSysColors(1, ColorIndex, Color);

  if FullScreen then
    NormalPlayback;

  FOldParent := Parent;

  Parent := FFullScreenControl;

  FFullScreenControl.BoundsRect := rect(OnMonitor.Left,
                                        OnMonitor.Top,
                                        OnMonitor.Left + OnMonitor.Width,
                                        OnMonitor.Top + OnMonitor.Height);

  FFullScreenControl.Show;

  FDesktopPlay := True;

  RefreshVideoWindow;
  if GraphBuildOk then SetVideoZOrder;

  FFullScreenControl.Hide;
  FOverlayVisible := False;
  ClearBack;
  if Assigned(FOnOverlay) then
    FOnOverlay(Self, False);
end;

procedure TWMVideoScreenEx2.NormalPlayback;

  procedure SetWallpaper(sWallpaperBMPPath : String);
  var
    reg : TRegistry;
  begin
    reg := TRegistry.Create;
    with reg do
    begin
      RootKey := HKEY_CURRENT_USER;
      if KeyExists('\Control Panel\Desktop') then
        if OpenKey('\Control Panel\Desktop', False) then
        begin
          if ValueExists('WallPaper') then
            WriteString('WallPaper', sWallpaperBMPPath);
        end;
    end;
    reg.Free;
    SystemParametersInfo(SPI_SETDESKWALLPAPER, 0, nil, SPIF_SENDWININICHANGE );
  end;

var
  ColorIndex : Integer;
begin
  if DesktopPlayback then
  begin
    ColorIndex := COLOR_DESKTOP;

    SetWallPaper(OldDesktopPic);
    SetSysColors(1, ColorIndex, OldDesktopColor);

    FDesktopPlay := False;
    if (csDestroying in componentstate) then exit;
  end;

  if FoldParent <> nil then
    Parent := FOldParent;

  if FullScreen then
  begin
    FFullScreenControl.Hide;
    FFullScreenControl.Invalidate;
    FFullScreen := False;
  end;
  RefreshVideoWindow;
  if GraphBuildOk then SetVideoZOrder;
  FOverlayVisible := True;
  ClearBack;
  if Assigned(FOnOverlay) then
    FOnOverlay(Self, True);
  FMonitor := nil;
end;

procedure TWMVideoScreenEx2.StartFullScreen;
type
 TMonitorDefaultTo = (mdNearest, mdNull, mdPrimary);
const
  MonitorDefaultFlags: array[TMonitorDefaultTo] of DWORD = (MONITOR_DEFAULTTONEAREST,
                                                            MONITOR_DEFAULTTONULL,
                                                            MONITOR_DEFAULTTOPRIMARY);
  function FindMonitor(Handle: HMONITOR): TMonitor;
  var
    I: Integer;
  begin
    Result := nil;
    for I := 0 to Screen.MonitorCount - 1 do
    if HMonitor(Screen.Monitors[I].Handle) = HMonitor(Handle) then
    begin
      Result := Screen.Monitors[I];
      break;
    end;
  end;

  function MonitorFromWindow(const Handle: THandle;
    MonitorDefault: TMonitorDefaultTo = mdNearest): TMonitor;
  begin
    Result := FindMonitor(MultiMon.MonitorFromWindow(Handle,
      MonitorDefaultFlags[MonitorDefault]));
  end;
begin
  StartFullScreen(MonitorfromWindow(Self.Handle));
end;

procedure TWMVideoScreenEx2.StartFullScreen(OnMonitor : TMonitor);
begin
  if FFullscreen then Exit;

  if DesktopPlayback then
    NormalPlayback;

  FMonitor := OnMonitor;
  FOldParent := Parent;

  Parent := FFullScreenControl;

  FFullScreenControl.BoundsRect := rect(OnMonitor.Left,
                                        OnMonitor.Top,
                                        OnMonitor.Left + OnMonitor.Width,
                                        OnMonitor.Top + OnMonitor.Height);

  if FTopMost then
    FFullScreenControl.FormStyle := fsStayOnTop
  Else
    FFullScreenControl.FormStyle := fsNormal;

  FFullScreenControl.Show;

  FFullScreen := True;

  RefreshVideoWindow;
  if GraphBuildOk then SetVideoZOrder;
end;

procedure TWMVideoScreenEx2.FullScreenCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if csDestroying in componentstate then
  begin
    NormalPlayback;
    CanClose := True;
  end
  else
    CanClose := False;
end;

procedure TWMVideoScreenEx2.SetZoom(Value : Integer);
var
  Ratio : Real;
  TmpX, TmpY : Real;
  TmpLeft, TmpTop : Real;
  BasicVideo2 : IBasicVideo2;
  SLeft, STop, SWidth, SHeight : Integer;
begin
  // Set DigitalZoom
  if (Value < 0) or (Value > 99) then
  begin
    raise Exception.CreateFmt('Value %d out of range. Value must bee between 0 -> 99', [Value]);
    Exit;
  end;

  if (csDesigning in ComponentState) or (FVideoRenderer = nil) then
  begin
    FZoom := Value;
    Exit;
  end;

  BasicVideo2 := nil;
  try
    if (FVideoRenderer.QueryInterface(IID_IBasicVideo2, BasicVideo2) = S_OK) then
    begin
      BasicVideo2.SetDefaultSourcePosition;
      BasicVideo2.get_SourceLeft(SLeft);
      BasicVideo2.get_SourceTop(STop);
      BasicVideo2.get_SourceWidth(SWidth);
      BasicVideo2.get_SourceHeight(SHeight);

      Ratio := SHeight / SWidth;

      TmpX := SWidth - ((Value * Swidth) / 100);
      TmpY := TmpX * Ratio;

      TmpLeft := (SWidth - TmpX) / 2;
      TmpTop := (SHeight - TmpY) / 2;

      BasicVideo2.put_SourceWidth(Trunc(TmpX));
      BasicVideo2.put_SourceHeight(Trunc(TmpY));
      BasicVideo2.put_SourceLeft(Trunc(TmpLeft));
      BasicVideo2.put_SourceTop(Trunc(TmpTop));
    end;
    FZoom := Value;
  finally
    BasicVideo2 := nil;
  end;
end;

procedure TWMVideoScreenEx2.SetAspectMode(Value : TRatioModes);
var
  input      : IPin;
  enum       : IEnumPins;
  pMPC       : IMixerPinConfig2;
begin
  if (csDesigning in ComponentState) or (FVideoRenderer = nil) or (FOverlayMixer = nil) then
  begin
    FAspectMode := Value;
    Exit;
  end;

  try
    FOverlayMixer.EnumPins(Enum);
    Enum.Next(1, Input, nil);

    if Succeeded(Input.QueryInterface(IID_IMixerPinConfig2, pMPC)) then
      if Succeeded(pMPC.SetAspectRatioMode(TAMAspectRatioMode(integer(Value)))) then
        FAspectMode := Value;
  finally
    input := nil;
    enum  := nil;
    pMPC  := nil;
  end;
  if (GraphBuildOk) and (not FDesktopPlay) then Clearback;
end;

procedure TWMVideoScreenEx2.MouseDown(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
Var
  MPos : TPoint;
begin
  if Ffullscreen then
    MPos := Point(mouse.CursorPos.X, mouse.CursorPos.Y)
  else
    MPos := Point(X, Y);

  if FVideoWindow <> nil then
  begin
    if GraphBuildOK then
    begin
      if Self.Cursor = crnone then
      begin
        Self.Cursor := RememberCursor;
        LMousePos.X := MPos.X;
        LMousePos.Y := MPos.Y;
        LCursorMov := GetTickCount;
        if Assigned(FOnCursorVisible) then
          FOnCursorVisible(Self, True);
      end;
    end
    else
    begin
      FVideoWindow.IsCursorHidden(IsHidden);
      if IsHidden then
      begin
        FVideoWindow.HideCursor(False);
        LMousePos.X := MPos.X;
        LMousePos.Y := MPos.Y;
        LCursorMov := GetTickCount;
        IsHidden := False;
        if Assigned(FOnCursorVisible) then
          FOnCursorVisible(Self, True);
      end;
    end;
  end;

  inherited MouseDown(Button, Shift, MPos.X, MPos.Y);
end;

procedure TWMVideoScreenEx2.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  MPos : TPoint;
begin
  if Ffullscreen then
    MPos := Point(mouse.CursorPos.X, mouse.CursorPos.Y)
  else
    MPos := Point(X, Y);

  if (LMousePos.X <> MPos.X) or (LMousePos.Y <> MPos.Y) then
  begin
    LMousePos.X := MPos.X;
    LMousePos.Y := MPos.Y;
    LCursorMov := GetTickCount;
    if FVideoWindow <> nil then
    begin
      if GraphBuildOk then
      begin
        if Self.Cursor = crnone then
        begin
          Self.Cursor := RememberCursor;
          if Assigned(FOnCursorVisible) then
            FOnCursorVisible(Self, True);
        end;
      end
      else
      begin
        FVideoWindow.IsCursorHidden(IsHidden);
        if IsHidden then
        begin
          FVideoWindow.HideCursor(False);
          IsHidden := False;
          if Assigned(FOnCursorVisible) then
            FOnCursorVisible(Self, True);
        end;
      end;
    end;
  end;

  inherited MouseMove(Shift, MPos.X, MPos.Y);
end;

procedure TWMVideoScreenEx2.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  MPos : TPoint;
begin
  if Ffullscreen then
    MPos := Point(mouse.CursorPos.X, mouse.CursorPos.Y)
  else
    MPos := Point(X, Y);

  if FVideoWindow <> nil then
  begin
    if GraphBuildOK then
    begin
      if Self.Cursor = crnone then
      begin
        Self.Cursor := RememberCursor;
        LMousePos.X := MPos.X;
        LMousePos.Y := MPos.Y;
        LCursorMov := GetTickCount;
        if Assigned(FOnCursorVisible) then
          FOnCursorVisible(Self, True);
      end;
    end
    else
    begin
      FVideoWindow.IsCursorHidden(IsHidden);
      if IsHidden then
      begin
        FVideoWindow.HideCursor(False);
        LMousePos.X := MPos.X;
        LMousePos.Y := MPos.Y;
        LCursorMov := GetTickCount;
        IsHidden := False;
        if Assigned(FOnCursorVisible) then
          FOnCursorVisible(Self, True);
      end;
    end;
  end;
  inherited MouseUp(Button, Shift, MPos.X, MPos.Y);
end;

procedure TWMVideoScreenEx2.MyIdleHandler(Sender: TObject; var Done: Boolean);
var
  pt : TPoint;
begin
  Done := True;
  if (FIdleCursor = 0) or (csDesigning in ComponentState) then exit;
  if (GetTickCount - LCursorMov >= Cardinal(FIdleCursor)) and (FVideoWindow <> nil) then
  begin
    if GraphBuildOK then
    begin
      if Self.Cursor <> crNone then
      begin
        RememberCursor := Self.Cursor;
        Self.Cursor := crNone;
        GetCursorPos(pt);
        SetCursorPos(pt.x, pt.y);
        if Assigned(FOnCursorVisible) then
          FOnCursorVisible(Self, False);
      end;
    end
    else
    begin
      FVideoWindow.IsCursorHidden(IsHidden);
      if not IsHidden then
      begin
        FVideoWindow.HideCursor(True);
        IsHidden := True;
        GetCursorPos(pt);
        SetCursorPos(pt.x, pt.y);
        if Assigned(FOnCursorVisible) then
          FOnCursorVisible(Self, False);
      end;
    end;
  end;
end;

{ TVMRBitmap }

constructor TVMRBitmap.Create(VideoScreen: TWMVideoScreen);
begin
  Assert(Assigned(VideoScreen),'No valid video Window.');
  FCanvas := TCanvas.Create;
  FVideoScreen := VideoScreen;
  FillChar(FVMRALPHABITMAP, SizeOf(FVMRALPHABITMAP), 0);
  Options := [];
  FVMRALPHABITMAP.hdc := 0;
  FVMRALPHABITMAP.fAlpha := 1;
end;

destructor TVMRBitmap.Destroy;
begin
  ResetBitmap;
  FCanvas.Free;
end;

procedure TVMRBitmap.Draw;
var VMRMixerBitmap: IVMRMixerBitmap9;
begin
  if Succeeded(FVideoScreen.QueryInterface(IVMRMixerBitmap9, VMRMixerBitmap)) then
    VMRMixerBitmap.SetAlphaBitmap(@FVMRALPHABITMAP);
end;

procedure TVMRBitmap.DrawTo(Left, Top, Right, Bottom, Alpha: Single; doUpdate: boolean = false);
begin
  with FVMRALPHABITMAP do
  begin
    rDest.left := Left;
    rDest.top := Top;
    rDest.right := Right;
    rDest.bottom := Bottom;
    fAlpha := Alpha;
  end;
  if doUpdate then Update else Draw;
end;

function TVMRBitmap.GetAlpha: Single;
begin
  result := FVMRALPHABITMAP.fAlpha;
end;

function TVMRBitmap.GetColorKey: COLORREF;
begin
  Result := FVMRALPHABITMAP.clrSrcKey;
end;

function TVMRBitmap.GetDest: TVMR9NormalizedRect;
begin
  Result := FVMRALPHABITMAP.rDest;
end;

function TVMRBitmap.GetDestBottom: Single;
begin
  Result := FVMRALPHABITMAP.rDest.bottom;
end;

function TVMRBitmap.GetDestLeft: Single;
begin
  Result := FVMRALPHABITMAP.rDest.Left;
end;

function TVMRBitmap.GetDestRight: Single;
begin
 Result := FVMRALPHABITMAP.rDest.right
end;

function TVMRBitmap.GetDestTop: Single;
begin
  Result := FVMRALPHABITMAP.rDest.top;
end;

function TVMRBitmap.GetSource: TRect;
begin
  result := FVMRALPHABITMAP.rSrc;
end;

procedure TVMRBitmap.LoadBitmap(Bitmap: TBitmap);
var
  TmpHDC, HdcBMP: HDC;
  BMP: Windows.TBITMAP;
begin
  Assert(Assigned(Bitmap),'Invalid Bitmap.');
  ResetBitmap;
  TmpHDC := GetDC(FVideoScreen.Handle);
  if (TmpHDC = 0) then Exit;
  HdcBMP := CreateCompatibleDC(TmpHDC);
  ReleaseDC(FVideoScreen.Handle, TmpHDC);
  if (HdcBMP = 0) then Exit;
  if (0 = GetObject(Bitmap.Handle, sizeof(BMP), @BMP)) then exit;
  FBMPOld := SelectObject(HdcBMP, Bitmap.Handle);
  if (FBMPOld = 0) then Exit;
  FVMRALPHABITMAP.hdc := HdcBMP;
  FCanvas.Handle := HdcBMP;
end;

procedure TVMRBitmap.LoadEmptyBitmap(Width, Height: Integer;
  PixelFormat: TPixelFormat; Color: TColor);
var Bitmap: TBitmap;
begin
  Bitmap := TBitmap.Create;
  try
    Bitmap.Width := Width;
    Bitmap.Height := Height;
    Bitmap.PixelFormat := PixelFormat;
    Bitmap.Canvas.Brush.Color := Color;
    Bitmap.Canvas.FillRect(Bitmap.Canvas.ClipRect);
    LoadBitmap(Bitmap);
  finally
    Bitmap.Free;
  end;
end;

procedure TVMRBitmap.ResetBitmap;
begin
  FCanvas.Handle := 0;
  if FVMRALPHABITMAP.hdc <> 0 then
  begin
    DeleteObject(SelectObject(FVMRALPHABITMAP.hdc, FBMPOld));
    DeleteDC(FVMRALPHABITMAP.hdc);
    FVMRALPHABITMAP.hdc := 0;
  end;
end;

procedure TVMRBitmap.SetAlpha(const Value: Single);
begin
  FVMRALPHABITMAP.fAlpha := Value;
end;

procedure TVMRBitmap.SetColorKey(const Value: COLORREF);
begin
  FVMRALPHABITMAP.clrSrcKey := Value;
end;

procedure TVMRBitmap.SetDest(const Value: TVMR9NormalizedRect);
begin
  FVMRALPHABITMAP.rDest := Value;
end;

procedure TVMRBitmap.SetDestBottom(const Value: Single);
begin
  FVMRALPHABITMAP.rDest.bottom := Value;
end;

procedure TVMRBitmap.SetDestLeft(const Value: Single);
begin
  FVMRALPHABITMAP.rDest.Left := Value;
end;

procedure TVMRBitmap.SetDestRight(const Value: Single);
begin
  FVMRALPHABITMAP.rDest.right := Value;
end;

procedure TVMRBitmap.SetDestTop(const Value: Single);
begin
  FVMRALPHABITMAP.rDest.top := Value;
end;

procedure TVMRBitmap.SetOptions(Options: TVMRBitmapOptions);
begin
  FOptions := Options;
  FVMRALPHABITMAP.dwFlags := VMR9AlphaBitmap_hDC;
  if vmrbDisable in Options then FVMRALPHABITMAP.dwFlags := FVMRALPHABITMAP.dwFlags or VMR9AlphaBitmap_Disable;
  if vmrbSrcColorKey in Options then FVMRALPHABITMAP.dwFlags := FVMRALPHABITMAP.dwFlags or VMR9AlphaBitmap_SrcColorKey;
  if vmrbSrcRect in Options then FVMRALPHABITMAP.dwFlags := FVMRALPHABITMAP.dwFlags or VMR9AlphaBitmap_SrcRect;
end;

procedure TVMRBitmap.SetSource(const Value: TRect);
begin
  FVMRALPHABITMAP.rSrc := Value;
end;

procedure TVMRBitmap.Update;
var VMRMixerBitmap: IVMRMixerBitmap9;
begin
  if Succeeded(FVideoScreen.QueryInterface(IVMRMixerBitmap9, VMRMixerBitmap)) then
    VMRMixerBitmap.UpdateAlphaBitmapParameters(@FVMRALPHABITMAP);
end;

// TMixerControls
constructor TMixerControls.Create (AMixer:TWMMixer; AMixerLine: TMixerLine);
var
  MLC: TMixerLineControls;
  MMResult: Integer;
  I: Integer;
  P: PMixerControl;
begin
  FControls := TPointerList.Create;
  GetMem(P, SizeOf(TMixerControl) * AMixerLine.cControls);
  FHeap := P;
  MLC.cbStruct := SizeOf(MLC);
  MLC.dwLineID := AMixerLine.dwLineID;
  MLC.cbmxctrl := SizeOf(TMixerControl);
  MLC.cControls := AMixerLine.cControls;
  MLC.pamxctrl := P;
  MMResult := MixerGetLineControls(AMixer.MixerHandle, @MLC, MIXER_GETLINECONTROLSF_ALL);
  if MMResult = MMSYSERR_NOERROR then
  begin
    for I := 0 to AMixerLine.cControls - 1 do
    begin
      FControls.Add(P);
      P := PMixerControl(DWORD(P) + SizeOf(TMixerControl));
    end;
  end;
end;

destructor TMixerControls.Destroy;
begin
  FControls.Free;
  Freemem(FHeap);
  inherited Destroy;
end;

function TMixerControls.GetControl(Index: Integer): PMixerControl;
begin
  Result := FControls.Pointer[Index];
end;

function TMixerControls.GetCount: Integer;
begin
  Result := FControls.Count;
end;

// TMixerConnection
constructor TMixerConnection.Create(AMixer: TWMMixer; AMixerLine: TMixerLine);
begin
  FMixerLine := AMixerLine;
  FMixer := AMixer;
  FControls := TMixerControls.Create (AMixer, AMixerLine);
end;

destructor TMixerConnection.Destroy;
begin
  FControls.Free;
  inherited Destroy;
end;

// TMixerConnections
constructor TMixerConnections.Create(AMixer: TWMMixer; AMixerLine: TMixerLine);
var
  I: Integer;
  MMResult:Integer;
  ML:TMixerLine;
begin
  FMixer := AMixer;
  FConnections := TPointerList.Create;
  FConnections.OnFreeItem := Dofreeitem;
  ML.cbStruct := SizeOf(TMixerLine);
  ML.dwDestination := AMixerLine.dwDestination;
  for I := 0 to AMixerLine.cConnections-1 do
  begin
    ML.dwSource := I;
    MMResult := MixerGetLineInfo(AMixer.MixerHandle, @ML, MIXER_GETLINEINFOF_SOURCE);
    If MMResult = MMSYSERR_NOERROR then
      FConnections.Add (Pointer(TMixerConnection.Create(FMixer, ML)));
  end;
end;

destructor TMixerConnections.Destroy;
begin
  FConnections.Free;
  inherited Destroy;
end;

procedure TMixerConnections.DoFreeItem(Value: Pointer);
begin
  TMixerConnection(Value).Free;
end;

function TMixerConnections.GetConnection(Index: Integer): TMixerConnection;
begin
  Result := FConnections.Pointer[Index];
end;

function TMixerConnections.GetCount: Integer;
begin
  Result := FConnections.Count;
end;

// TMixerDestination
constructor TMixerDestination.Create(AMixer: TWMMixer; AMixerLine: TMixerLine);
begin
  FMixerLine := AMixerLine;
  FMixer := AMixer;
  FConnections := TMixerConnections.Create(FMixer, FMixerLine);
  FControls := TMixerControls.Create(FMixer, AMixerLine);
end;

destructor TMixerDestination.Destroy;
begin
  Fcontrols.Free;
  FConnections.Free;
  inherited Destroy;
end;

// TMixerDestinations
constructor TMixerDestinations.Create(AMixer: TWMMixer);
var
  I: Integer;
  MMResult:Integer;
  ML:TMixerLine;
begin
  FDestinations := TPointerList.Create;
  FDestinations.OnFreeItem := DoFreeItem;
  if (AMixer = nil) then
    exit;
  for I := 0 to AMixer.MixerCaps.cDestinations - 1 do
  begin
    ML.cbStruct := SizeOf(TMixerLine);
    ML.dwDestination := I;
    MMResult := MixerGetLineInfo (AMixer.MixerHandle, @ML, MIXER_GETLINEINFOF_DESTINATION);
    If MMResult = MMSYSERR_NOERROR then
      FDestinations.Add (Pointer(TMixerDestination.Create (AMixer, ML)));
  end;
end;

procedure TMixerDestinations.DoFreeItem(Value: Pointer);
begin
  TMixerDestination(Value).Free;
end;

destructor TMixerDestinations.Destroy;
begin
  FDestinations.Free;
  inherited Destroy;
end;

function TMixerDestinations.GetDestination(Index: Integer): TMixerDestination;
begin
  Result := nil;
  If (Assigned(FDestinations)) then
    Result := FDestinations.Pointer[Index];
end;

function TMixerDestinations.GetCount: Integer;
begin
  Result := FDestinations.Count;
end;

// TWMMixer}
constructor TWMMixer.Create (AOwner:TComponent);
begin
  inherited Create(AOwner);
  FWindowHandle := AllocateHWnd(MixerCallBack);
  FTimerHandle := AllocateHWnd(TimerWndProc);
  FEnabled := True;
  FInterval := 25;
  FMixersCount := mixerGetNumDevs;
  FMixerId := -1;
  if (FMixersCount = 0) then
    FDestinations := TMixerDestinations.Create(nil)
  else
  begin
    FDestinations := nil;
    SetMixerId(0);
  end;
end;

destructor TWMMixer.Destroy;
begin
  FEnabled := False;
  UpdateTimer;

  CloseMixer;
  if FTimerHandle <> 0 then DeallocateHWnd(FTimerHandle);
  if FWindowHandle <> 0 then DeAllocateHwnd(FWindowHandle);
  inherited Destroy;
end;

procedure TWMMixer.CloseMixer;
begin
  if FMixerId >= 0 then
  begin
    mixerClose(FMixerHandle);
    FMixerId := -1;
  end;
  FDestinations.Free;
  FDestinations := nil;
end;

procedure TWMMixer.SetInterval(Value: Cardinal);
begin
  if Value <> FInterval then
  begin
    FInterval := Value;
    UpdateTimer;
  end;
end;

procedure TWMMixer.SetOnTimer(Value: TMixerTimerEvent);
begin
  FOnTimer := Value;
  UpdateTimer;
end;

procedure TWMMixer.SetEnabled(Value: Boolean);
begin
  FEnabled := Value;
  UpdateTimer;
end;

procedure TWMMixer.UpdateTimer;
begin
  KillTimer(FTimerHandle, 1);
  if (FInterval <> 0) and FEnabled then
    if SetTimer(FTimerHandle, 1, FInterval, nil) = 0 then
      raise EOutOfResources.Create(SNoTimers);
end;

procedure TWMMixer.Timer;
{var
  CurrentPos, StopPos: Int64;
  MlsCurrentPos, MlsStopPos: Cardinal; }
begin
{  if Assigned(FMediaSeeking) and (not FMouseDown) then
    if Succeeded(FMediaSeeking.GetDuration(StopPos)) then
      if Succeeded(FMediaSeeking.GetCurrentPosition(CurrentPos)) then
      begin
        MlsCurrentPos := RefTimeToMiliSec(CurrentPos);
        MlsStopPos := RefTimeToMiliSec(StopPos);
        FMin := 0;
        FMax := MlsStopPos;// div TimerInterval;
        FPosition := MlsCurrentPos;// div TimerInterval;
        if Assigned(FOnTimer) then FOnTimer(Self, MlsCurrentPos, MlsStopPos);
        Repaint;
      end; }
  if Assigned(FOnTimer) then FOnTimer(Self);
end;

procedure TWMMixer.TimerWndProc(var Msg: TMessage);
begin
  with Msg do
    if Msg = WM_TIMER then
      try
        Timer;
      except
        Application.HandleException(Self);
      end
    else Result := DefWindowProc(FTimerHandle, Msg, wParam, lParam);
end;

procedure TWMMixer.SetMixerId(Value: Integer);
label
  AllOK;
begin
  if (Value < 0) or (Value >= FMixersCount) then exit;
  CloseMixer;

  if mixerOpen(@FMixerHandle, Value, FWindowHandle, 0,
               CALLBACK_WINDOW or MIXER_OBJECTF_MIXER) = MMSYSERR_NOERROR then
    goto AllOK;

  // we will go here very rarely, but sometimes it could help
  if mixerOpen(@FMixerHandle, Value, FWindowHandle, 0,
               CALLBACK_WINDOW) = MMSYSERR_NOERROR then
    goto AllOK;
  if mixerOpen(@FMixerHandle, Value, 0, 0, 0) = MMSYSERR_NOERROR then
    goto AllOK;

  // an error has occured
  FMixerId := -1;
  FDestinations := TMixerDestinations.Create (nil);

  exit;

AllOK:
  FMixerId := Value;
  mixerGetDevCaps (MixerId, @FMixerCaps, SizeOf(TMixerCaps));

  if FMixerCaps.wMid = MM_MICROSOFT then
    FManufacturer := 'Microsoft'
  else
    FManufacturer := IntToStr(FMixerCaps.wMid) + ' = Unknown';
  FDriverVersion := FMixerCaps.vDriverVersion;
  FProductId := FMixerCaps.wPid;
  FProductName := String(FMixerCaps.szPName);
  FNumberOfLine := FMixerCaps.cDestinations;

  FDestinations := TMixerDestinations.Create(Self);
end;

procedure TWMMixer.MixerCallBack(var Msg: TMessage);
begin
  case Msg.Msg of
    MM_MIXM_LINE_CHANGE:
      if Assigned (OnLineChange) then
        OnLineChange (Self, Msg.wParam, Msg.lParam);
    MM_MIXM_CONTROL_CHANGE:
      if Assigned (OnControlChange) then
        OnControlChange (Self, Msg.wParam, Msg.lParam);
    else
      Msg.Result := DefWindowProc(FWindowHandle, Msg.Msg, Msg.WParam, Msg.LParam);
  end;
end;

function TWMMixer.GetVolume(ADestination, AConnection: Integer;
                               var LeftVol, RightVol, Mute: Integer;
                               var Stereo, VolDisabled, MuteDisabled, MuteIsSelect: Boolean): Boolean;
var
  MD: TMixerDestination;
  MC: TMixerConnection;
  Cntrls: TMixerControls;
  MCD: TMixerControlDetails;
  Cntrl: PMixerControl;
  I, C: Integer;
  MMResult: Integer;
  ML: TMixerLine;
  Details: array [0..100] of Integer;
  ltext: ^MixerListTextArray;
  MCDText: TMixerControlDetails;
begin
  Result := False;
  if (not Assigned(FDestinations)) then exit;

  Stereo := False;
  MuteDisabled := True;
  VolDisabled := True;
  LeftVol := -1;
  RightVol := -1;
  Mute := -1;
  MuteIsSelect := False;
  MD := Destinations[ADestination];
  MC := nil;
  if MD <> nil then
  begin
    if AConnection = -1 then
    begin
      Cntrls := MD.Controls;
      ML := MD.MixerLine;
    end
    else
    begin
      MC := MD.Connections[AConnection];
      if MC <> nil then
      begin
        Cntrls := MC.Controls;
        ML := MC.MixerLine;
      end
      else Cntrls := nil;
    end;
    if Cntrls <> nil then
    begin
      I := 0;
      Result := True;
      while ((LeftVol = -1) OR (Mute = -1)) AND (I < Cntrls.Count) do
      begin
        Cntrl := Cntrls[I];
        if Cntrl <> nil then
        begin
          if ((Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_VOLUME) or
              (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MUTE)) and
             (Cntrl.fdwControl and MIXERCONTROL_CONTROLF_MULTIPLE <> MIXERCONTROL_CONTROLF_MULTIPLE) then
          begin
            if (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MUTE) then
              MCD.cbStruct := SizeOf(TMixerControlDetails)
            else
              MCD.cbStruct := SizeOf(TMixerControlDetails);
            MCD.dwControlID := Cntrl.dwControlID;
            If Cntrl.fdwControl and MIXERCONTROL_CONTROLF_UNIFORM > 0 then
              MCD.cChannels := 1
            else
              MCD.cChannels := ML.cChannels;
            MCD.cMultipleItems := 0;
            MCD.cbDetails := SizeOf(Integer);
            MCD.paDetails := @details;
            MMResult := mixerGetControlDetails (FMixerHandle, @MCD, MIXER_GETCONTROLDETAILSF_VALUE);
            if MMResult = MMSYSERR_NOERROR then
            begin
              if (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_VOLUME) and (LeftVol = -1) then
              begin
                VolDisabled := Cntrl.fdwControl and MIXERCONTROL_CONTROLF_DISABLED > 0;
                LeftVol := Details[0];
                if MCD.cChannels > 1 then
                begin
                  RightVol := Details[1];
                  Stereo := True;
                end
                else
                  RightVol := LeftVol;
              end
              else
                if (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MUTE) and (Mute = -1) then
                begin
                  MuteDisabled := Cntrl.fdwControl and MIXERCONTROL_CONTROLF_DISABLED > 0;
                  if Details[0] <> 0 then Mute := 1
                  else Mute := 0;
                end;
            end;
          end;
        end;
        Inc(I);
      end;
      if Mute = -1 then
      begin
        if AConnection <> -1 then
        begin
          Cntrls := MD.Controls;
          ML := MD.MixerLine;
          if (MC <> nil) and (Cntrls <> nil) then
          begin
            I := 0;
            while (Mute = -1) and (I < Cntrls.Count) do
            begin
              Cntrl := Cntrls[I];
//              If (Cntrl.dwControlType AND MIXERCONTROL_CONTROLTYPE_MIXER = MIXERCONTROL_CONTROLTYPE_MIXER) OR
//                 (Cntrl.dwControlType AND MIXERCONTROL_CONTROLTYPE_MUX = MIXERCONTROL_CONTROLTYPE_MUX) then
              if (Cntrl.dwControlType and MIXERCONTROL_CT_CLASS_MASK = MIXERCONTROL_CT_CLASS_LIST) then
                 // Mux is similar to mixer, but only one line can be selected at a time
              begin
                MCD.cbStruct := SizeOf(TMixerControlDetails);
                MCD.dwControlID := Cntrl.dwControlID;
                if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_UNIFORM > 0 then
                  MCD.cChannels := 1
                else
                  MCD.cChannels := ML.cChannels;
                if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_MULTIPLE = MIXERCONTROL_CONTROLF_MULTIPLE then
                  MCD.cMultipleItems := Cntrl.cMultipleItems
                else
                  MCD.cMultipleItems := 0;
                MCD.cbDetails := 4;
                MCD.paDetails := @Details;
                MMResult := mixerGetControlDetails (FMixerHandle,@MCD,MIXER_GETCONTROLDETAILSF_VALUE);
                if MMResult <> MMSYSERR_NOERROR then
                begin
                  Inc(I);
                  Continue;
                end;

                MCDText.cbStruct := SizeOf(MCDText);
                MCDText.dwControlID := Cntrl.dwControlID;
                if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_UNIFORM > 0 then
                  MCDText.cChannels := 1
                else
                  MCDText.cChannels := ML.cChannels;
                if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_MULTIPLE = MIXERCONTROL_CONTROLF_MULTIPLE then
                  MCDText.cMultipleItems := Cntrl.cMultipleItems
                else
                  MCDText.cMultipleItems := 0;
                GetMem(ltext, MCDText.cChannels * MCDText.cMultipleItems * SizeOf(MIXERCONTROLDETAILS_LISTTEXT));
                MCDText.cbDetails := sizeof (MIXERCONTROLDETAILS_LISTTEXT);
                MCDText.paDetails := ltext;
                MMResult := mixerGetControlDetails(FMixerHandle, @MCDText, MIXER_GETCONTROLDETAILSF_LISTTEXT);
                if MMResult <> MMSYSERR_NOERROR then
                begin
                  FreeMem(ltext);
                  Inc(I);
                  Continue;
                end;
                C := MCD.cChannels - 1;
                while (C < MCD.cMultipleItems) do
                begin
                  if (ltext[C].dwParam1 = MC.MixerLine.dwLineID) then
                    break;
                  Inc(C, MCD.cChannels);
                end;
                FreeMem (ltext);

                if (C < MCD.cMultipleItems) then
                begin
                  Mute := Details[C];
                  MuteDisabled := Cntrl.fdwControl and MIXERCONTROL_CONTROLF_DISABLED > 0;
                  MuteIsSelect := True;
                  break;
                end;
              end;
              Inc (I);
            end;
          end;
        end;
      end;
{      If LeftVol = -1 then
        VolDisabled := True;
      If Mute = -1 then
        MuteDisabled := True;}
    end;
  end;
end;

function TWMMixer.SetVolume (ADestination, AConnection:Integer; LeftVol, RightVol, Mute:Integer):Boolean;
var
  MD: TMixerDestination;
  MC: TMixerConnection;
  Cntrls: TMixerControls;
  MCD: TMixerControlDetails;
  Cntrl: PMixerControl;
  I, C: Integer;
  MMResult: Integer;
  ML: TMixerLine;
  Details: array [0..100] of Integer;
  VolSet, MuteSet: Boolean;
  ltext: ^MixerListTextArray;
  MCDText: TMixerControlDetails;
begin
  Result := False;
  if (not Assigned(FDestinations)) then Exit;
  MC := nil;
  MD := Destinations[ADestination];
  if MD <> nil then
  begin
    if AConnection = -1 then
    begin
      Cntrls := MD.Controls;
      ML := MD.MixerLine;
    end
    else
    begin
      MC := MD.Connections[AConnection];
      if MC <> nil then
      begin
        Cntrls := MC.Controls;
        ML := MC.MixerLine;
      end
      else
        Cntrls := nil;
    end;
    if Cntrls <> nil then
    begin
      I := 0;
      VolSet := LeftVol = -1;
      MuteSet := Mute = -1;
      Result := True;
      while (not VolSet or not MuteSet) and (I < Cntrls.Count) do
      begin
        Cntrl := Cntrls[I];
        if Cntrl <> nil then
        begin
          if (((Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_VOLUME) and not VolSet) or
              ((Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MUTE) AND not MuteSet)) and
             (Cntrl.fdwControl and MIXERCONTROL_CONTROLF_MULTIPLE <> MIXERCONTROL_CONTROLF_MULTIPLE) then
          begin
            MCD.cbStruct := SizeOf(TMixerControlDetails);
            MCD.dwControlID := Cntrl.dwControlID;
            if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_UNIFORM > 0 then
              MCD.cChannels := 1
            else
              MCD.cChannels := ML.cChannels;
            MCD.cMultipleItems := 0;
            MCD.cbDetails := SizeOf(Integer);
            MCD.paDetails := @Details;
            if (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_VOLUME) then
            begin
              Details[0] := LeftVol;
              if RightVol = -1 then
                Details[1] := LeftVol
              else
                Details[1] := RightVol;
              VolSet := True;
            end
            else
              // => Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MUTE then
            begin
              for C := 0 to MCD.cChannels - 1 do
                Details[C] := Mute;
              MuteSet := True;
            end;
            mixerSetControlDetails(FMixerHandle, @MCD, MIXER_GETCONTROLDETAILSF_VALUE);
          end;
        end;
        Inc(I);
      end;
      if not MuteSet then
      begin
        if AConnection <> -1 then
        begin
          Cntrls := MD.Controls;
          ML := MD.MixerLine;
          if (MC <> nil) and (Cntrls <> nil) then
          begin
            I := 0;
            while not MuteSet and (I < Cntrls.Count) do
            begin
              Cntrl := Cntrls[I];
              if (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MIXER) or
                 (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MUX) then
              begin
                MCD.cbStruct := SizeOf(TMixerControlDetails);
                MCD.dwControlID := Cntrl.dwControlID;
                if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_UNIFORM > 0 then
                  MCD.cChannels := 1
                else
                  MCD.cChannels := ML.cChannels;
                if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_MULTIPLE = MIXERCONTROL_CONTROLF_MULTIPLE then
                  MCD.cMultipleItems := Cntrl.cMultipleItems
                else
                  MCD.cMultipleItems := 0;
                MCD.cbDetails := 4;
                MCD.paDetails := @Details;
                MuteSet := True;
                mixerGetControlDetails(FMixerHandle, @MCD, MIXER_GETCONTROLDETAILSF_VALUE);
                if (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MUX) then
                  for C := 0 to Cntrl.cMultipleItems-1 do
                    Details[C] := 0;

                GetMem(ltext, MCD.cChannels * MCD.cMultipleItems * SizeOf(MIXERCONTROLDETAILS_LISTTEXT));
                MCDText.cbStruct := SizeOf(MCDText);
                MCDText.dwControlID := Cntrl.dwControlID;
                MCDText.cChannels := MCD.cChannels;
                MCDText.cMultipleItems := MCD.cMultipleItems;
                MCDText.cbDetails := SizeOf(MIXERCONTROLDETAILS_LISTTEXT);
                MCDText.paDetails := ltext;
                mixerGetControlDetails(FMixerHandle, @MCDText, MIXER_GETCONTROLDETAILSF_LISTTEXT);
                C := MCD.cChannels - 1;
                while (C < MCD.cMultipleItems) do
                begin
                  if (ltext[C].dwParam1 = MC.MixerLine.dwLineID) then break;
                  Inc(C, MCD.cChannels);
                end;
                FreeMem (ltext);

                if (C < MCD.cMultipleItems) then
                begin
                  Details[C] := Mute;
                  mixerSetControlDetails (FMixerHandle, @MCD, MIXER_GETCONTROLDETAILSF_VALUE);
                  break;
                end;
              end;
              Inc(I);
            end;
          end;
        end;
      end;
    end;
  end;
end;

function TWMMixer.GetMute(ADestination, AConnection: Integer; var Mute: Boolean): Boolean;
var
  MD: TMixerDestination;
  MC: TMixerConnection;
  mlcMixerLineControlsMute: TMIXERLINECONTROLS;
  mcdMixerDataMute: TMIXERCONTROLDETAILS;
  pmcMixerControlMute: PMIXERCONTROL;
  pmcdsMixerDataUnsignedMute: PMIXERCONTROLDETAILSBOOLEAN;
  mlMixerLine: TMixerLine;
  Cntrl: PMixerControl;
  Cntrls: TMixerControls;
  ML: TMixerLine;
  I, C: Integer;
  Details:array [0..100] of Integer;
  ltext: ^MixerListTextArray;
  MCDText: TMixerControlDetails;
begin
  Result := False;
  if (not Assigned(FDestinations)) then exit;

  MC := nil;
  Mute := False;
  MD := Destinations[ADestination];
  if MD <> nil then
  begin
    if AConnection = -1 then
      mlMixerLine := MD.MixerLine
    else
    begin
      MC := MD.Connections[AConnection];
      if MC <> nil then
        mlMixerLine := MC.MixerLine
      else
        exit;
    end;

    GetMem(pmcMixerControlMute, SizeOf(TMIXERCONTROL));
    GetMem(pmcdsMixerDataUnsignedMute, SizeOf(TMIXERCONTROLDETAILSBOOLEAN));

    with mlcMixerLineControlsMute do
    begin
      cbStruct := SizeOf(TMIXERLINECONTROLS);
      dwLineID := mlMixerLine.dwLineID;
      dwControlType := MIXERCONTROL_CONTROLTYPE_MUTE;
      cControls := 1;
      cbmxctrl := SizeOf(TMIXERCONTROL);
      pamxctrl := pmcMixerControlMute;
    end;

    if (mixerGetLineControls(FMixerHandle, @mlcMixerLineControlsMute, MIXER_GETLINECONTROLSF_ONEBYTYPE) = MMSYSERR_NOERROR) then
    begin
      with mcdMixerDataMute do
      begin
        cbStruct := SizeOf(TMIXERCONTROLDETAILS);
        dwControlID := pmcMixerControlMute^.dwControlID;
        cChannels := 1;
        cMultipleItems := 0;
        cbDetails := SizeOf(TMIXERCONTROLDETAILSBOOLEAN);
        paDetails := pmcdsMixerDataUnsignedMute;
      end;

      if mixerGetControlDetails(FMixerHandle, @mcdMixerDataMute, MIXER_GETCONTROLDETAILSF_VALUE) = MMSYSERR_NOERROR then
      begin
        Mute := pmcdsMixerDataUnsignedMute^.fValue = 1;
        Result := True;
      end;
    end
    else
    begin
      if (AConnection <> -1) then
      begin
        Cntrls := MD.Controls;
        ML := MD.MixerLine;
        if (MC <> nil) and (Cntrls <> nil) then
        begin
          I := 0;
          while (Result = False) and (I < Cntrls.Count) do
          begin
            Cntrl := Cntrls[I];
            if (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MIXER) or
               (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MUX) then
            begin
              mcdMixerDataMute.cbStruct := SizeOf(TMixerControlDetails);
              mcdMixerDataMute.dwControlID := Cntrl.dwControlID;
              if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_UNIFORM > 0 then
                mcdMixerDataMute.cChannels := 1
              else
                mcdMixerDataMute.cChannels := ML.cChannels;
              if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_MULTIPLE = MIXERCONTROL_CONTROLF_MULTIPLE then
                mcdMixerDataMute.cMultipleItems := Cntrl.cMultipleItems
              else
                mcdMixerDataMute.cMultipleItems := 0;
              mcdMixerDataMute.cbDetails := 4;
              mcdMixerDataMute.paDetails := @Details;
              mixerGetControlDetails (FMixerHandle, @mcdMixerDataMute, MIXER_GETCONTROLDETAILSF_VALUE);

              GetMem (ltext, mcdMixerDataMute.cChannels * mcdMixerDataMute.cMultipleItems * sizeof (MIXERCONTROLDETAILS_LISTTEXT));
              MCDText.cbStruct := sizeof (MCDText);
              MCDText.dwControlID := Cntrl.dwControlID;
              MCDText.cChannels := mcdMixerDataMute.cChannels;
              MCDText.cMultipleItems := mcdMixerDataMute.cMultipleItems;
              MCDText.cbDetails := sizeof (MIXERCONTROLDETAILS_LISTTEXT);
              MCDText.paDetails := ltext;
              mixerGetControlDetails (FMixerHandle, @MCDText, MIXER_GETCONTROLDETAILSF_LISTTEXT);
              C := mcdMixerDataMute.cChannels - 1;
              while (C < mcdMixerDataMute.cMultipleItems) do
              begin
                if (ltext[C].dwParam1 = MC.MixerLine.dwLineID) then
                  break;
                Inc(C, mcdMixerDataMute.cChannels);
              end;
              FreeMem (ltext);

              if (C < mcdMixerDataMute.cMultipleItems) then
              begin
                Result := True;
                Mute := Details[C] <> 0;
                break;
              end;
            end;
            Inc(I);
          end;
        end;
      end;
    end;

    FreeMem(pmcdsMixerDataUnsignedMute);
    FreeMem(pmcMixerControlMute);
  end;
end;

function TWMMixer.SetMute(ADestination, AConnection: Integer; Mute: Boolean): Boolean;
var
  MD: TMixerDestination;
  MC: TMixerConnection;
  mlcMixerLineControlsMute: TMIXERLINECONTROLS;
  mcdMixerDataMute: TMIXERCONTROLDETAILS;
  pmcMixerControlMute: PMIXERCONTROL;
  pmcdsMixerDataUnsignedMute: PMIXERCONTROLDETAILSBOOLEAN;
  mlMixerLine: TMixerLine;
  Cntrl: PMixerControl;
  Cntrls: TMixerControls;
  ML: TMixerLine;
  I, C: Integer;
  Details: array [0..100] of Integer;
  ltext: ^MixerListTextArray;
  MCDText: TMixerControlDetails;
begin
  Result := False;
  If (not Assigned(FDestinations)) then exit;

  MC := nil;
  MD := Destinations[ADestination];
  if MD <> nil then
  begin
    if AConnection = -1 then
      mlMixerLine := MD.MixerLine
    else
    begin
      MC := MD.Connections[AConnection];
      if MC <> nil then
        mlMixerLine := MC.MixerLine
      else
        Exit;
    end;

    GetMem(pmcMixerControlMute, SizeOf(TMIXERCONTROL));
    GetMem(pmcdsMixerDataUnsignedMute, SizeOf(TMIXERCONTROLDETAILSBOOLEAN));

    with mlcMixerLineControlsMute do
    begin
      cbStruct := SizeOf(TMIXERLINECONTROLS);
      dwLineID := mlMixerLine.dwLineID;
      dwControlType := MIXERCONTROL_CONTROLTYPE_MUTE;
      cControls := 0;
      cbmxctrl := SizeOf(TMIXERCONTROL);
      pamxctrl := pmcMixerControlMute;
    end;

    if (mixerGetLineControls(FMixerHandle, @mlcMixerLineControlsMute, MIXER_GETLINECONTROLSF_ONEBYTYPE) = MMSYSERR_NOERROR) then
    begin
      with mcdMixerDataMute do
      begin
        cbStruct := SizeOf(TMixerControlDetails);
        dwControlID := pmcMixerControlMute^.dwControlID;
        cChannels := 1;
        cMultipleItems := 0;
        cbDetails := SizeOf(TMIXERCONTROLDETAILSBOOLEAN);
        paDetails := pmcdsMixerDataUnsignedMute;
      end;

      if Mute then
        pmcdsMixerDataUnsignedMute^.fValue := 1
      else
        pmcdsMixerDataUnsignedMute^.fValue := 0;

      if (mixerSetControlDetails(FMixerHandle,@mcdMixerDataMute,MIXER_SETCONTROLDETAILSF_VALUE) = MMSYSERR_NOERROR) then
        Result := True;
    end
    else
    begin
      if (AConnection <> -1) then
      begin
        Cntrls := MD.Controls;
        ML := MD.MixerLine;
        if (MC <> nil) and (Cntrls <> nil) then
        begin
          I := 0;
          while (Result = False) and (I < Cntrls.Count) do
          begin
            Cntrl := Cntrls[I];
            if (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MIXER) or
               (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MUX) then
            begin
              mcdMixerDataMute.cbStruct := SizeOf(TMixerControlDetails);
              mcdMixerDataMute.dwControlID := Cntrl.dwControlID;
              if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_UNIFORM > 0 then
                mcdMixerDataMute.cChannels := 1
              else
                mcdMixerDataMute.cChannels := ML.cChannels;
              if Cntrl.fdwControl and MIXERCONTROL_CONTROLF_MULTIPLE = MIXERCONTROL_CONTROLF_MULTIPLE then
                mcdMixerDataMute.cMultipleItems := Cntrl.cMultipleItems
              else
                mcdMixerDataMute.cMultipleItems := 0;
              mcdMixerDataMute.cbDetails := 4;
              mcdMixerDataMute.paDetails := @Details;
              if (mixerGetControlDetails (FMixerHandle, @mcdMixerDataMute, MIXER_GETCONTROLDETAILSF_VALUE) <> MMSYSERR_NOERROR) then
              begin
                Inc(I);
                Continue;
              end;
              if (Cntrl.dwControlType = MIXERCONTROL_CONTROLTYPE_MUX) then
                for C := 0 to Cntrl.cMultipleItems - 1 do
                  Details[C] := 0;
              if Mute then
              begin
                GetMem(ltext, mcdMixerDataMute.cChannels * mcdMixerDataMute.cMultipleItems * SizeOf(MIXERCONTROLDETAILS_LISTTEXT));
                MCDText.cbStruct := SizeOf(MCDText);
                MCDText.dwControlID := Cntrl.dwControlID;
                MCDText.cChannels := mcdMixerDataMute.cChannels;
                MCDText.cMultipleItems := mcdMixerDataMute.cMultipleItems;
                MCDText.cbDetails := SizeOf(MIXERCONTROLDETAILS_LISTTEXT);
                MCDText.paDetails := ltext;
                mixerGetControlDetails(FMixerHandle, @MCDText, MIXER_GETCONTROLDETAILSF_LISTTEXT);
                C := mcdMixerDataMute.cChannels - 1;
                while (C < mcdMixerDataMute.cMultipleItems) do
                begin
                  if (ltext[C].dwParam1 = MC.MixerLine.dwLineID) then
                    break;
                  Inc(C, mcdMixerDataMute.cChannels);
                end;
                FreeMem(ltext);

                if (C < mcdMixerDataMute.cMultipleItems) then
                  Details[C] := 1;
              end;
              if (mixerSetControlDetails(FMixerHandle, @mcdMixerDataMute, MIXER_GETCONTROLDETAILSF_VALUE) = MMSYSERR_NOERROR) then
              begin
                Result := True;
                break;
              end;
            end;
            Inc(I);
          end;
        end;
      end;
    end;

    FreeMem(pmcdsMixerDataUnsignedMute);
    FreeMem(pmcMixerControlMute);
  end;
end;


function TWMMixer.GetPeak(ADestination, AConnection: Integer; var LeftPeak, RightPeak: Integer): Boolean;
var
  MD: TMixerDestination;
  MC: TMixerConnection;
  mcdMixerDataPeak: TMIXERCONTROLDETAILS;
  pmcMixerControlPeak: PMIXERCONTROL;
//  pmcdsMixerDataSignedPeak: PMIXERCONTROLDETAILSSIGNED;
  mlMixerLine: TMixerLine;
  I: Integer;
  Cntrls: TMixerControls;
  Details: Array [1..100] of Integer;
begin
  Result := False;
  if (not Assigned(FDestinations)) then exit;

  LeftPeak := 0;
  RightPeak := 0;
  MD := Destinations[ADestination];
  if MD <> nil then
  begin
    if AConnection = -1 then
    begin
      mlMixerLine := MD.MixerLine;
      Cntrls := MD.Controls;
    end
    else
    begin
      MC := MD.Connections[AConnection];
      if MC <> nil then
      begin
        mlMixerLine := MC.MixerLine;
        Cntrls := MC.Controls;
      end
      else
        exit;
    end;

//    GetMem(pmcMixerControlPeak, SizeOf(TMIXERCONTROL));

    I := 0;
    while (I < Cntrls.Count) do
    begin
      if (Cntrls[I].dwControlType and MIXERCONTROL_CT_CLASS_MASK) = MIXERCONTROL_CT_CLASS_METER then
        break;
      Inc(I);
    end;
    if I = Cntrls.Count then exit;

    with mcdMixerDataPeak do
    begin
      cbStruct := SizeOf(TMIXERCONTROLDETAILS);
      dwControlID := Cntrls[I].dwControlID;
      cChannels := mlMixerLine.cChannels;
      if (Cntrls[I].fdwControl and MIXERCONTROL_CONTROLF_MULTIPLE) = MIXERCONTROL_CONTROLF_MULTIPLE then
        cMultipleItems := Cntrls[I].cMultipleItems
      else
        cMultipleItems := 0;
      cbDetails := SizeOf(TMIXERCONTROLDETAILSSIGNED);
      paDetails := @Details;
    end;

    if (mixerGetControlDetails(FMixerHandle, @mcdMixerDataPeak, MIXER_GETCONTROLDETAILSF_VALUE) = MMSYSERR_NOERROR) then
    begin
      LeftPeak := Details[1];
      if mlMixerLine.cChannels = 2 then
        RightPeak := Details[2]
      else
        RightPeak := LeftPeak;
      Result := True;
    end;

//    FreeMem(pmcMixerControlPeak);
   end;
end;

// TAudioBuffer
constructor TAudioBuffer.Create(AWaveHdr: PWaveHdr; ASize: Integer);
begin
  inherited Create;

  FWaveHdr := AWaveHdr;
  FSize := ASize;
end;

destructor TAudioBuffer.Destroy;
begin
//  Buffer := nil;
//  Size := 0;

  inherited  Destroy;
end;

// TWMAudioIO
constructor TWMAudioIO.Create(AOwner: TComponent);
var
  I: Integer;
begin
  inherited Create(AOwner);

  FErrorString := '';
  FNumBuffers := 4;
  FRequestedBufferSize := 8192;
  FActive := False;
  FPaused := False;
  FWaveDevice := WAVE_MAPPER;

  { Set the indendent sampling rates }
  FWaveFmtEx.Format.wFormatTag := WAVE_FORMAT_PCM;
  FWaveFmtEx.Format.wBitsPerSample := 16;
  FWaveFmtEx.Format.nchannels := 2;
  FWaveFmtEx.Format.nSamplesPerSec := 22050;
  FWaveFmtEx.Format.cbSize := 22;
  FWaveFmtEx.Samples.wValidBitsPerSample:= 16;
//  FWaveFmtEx.dwChannelMask := SPEAKER_FRONT_LEFT or
//                              SPEAKER_FRONT_RIGHT;
  FWaveFmtEx.SubFormat := KSDATAFORMAT_SUBTYPE_PCM;  // Specify PCM
  MakeWaveFmtConsistent;

  { Now make sure we know buffers are not allocated }
  for I := 0 to AUDIO_IO_MaxBUFFERS - 1 do FWaveBuffer[I] := nil;

  AllocWaveHeaders;
  AllocPCMBuffers;
end;

destructor TWMAudioIO.Destroy;
begin
  FreePCMBuffers;
  FreeWaveHeaders;
  inherited Destroy;
end;

// This function just Sets up the board for output.
function TWMAudioIO.Setup: Boolean;
var
  ErrorCode: Integer;
  I: Integer;
begin
  Result := False;

  { if the device is still open, return error }
  if (FActive) then
  begin
//    raise EWMToolException.Create('Wave Input device is already open.');
    FErrorString := 'Wave device is already open.';
    Exit;
  end;

  FBufferIndex := 0;

  Result := True;
end;

function TWMAudioIO.StartIt: Boolean;
begin
  //
  Result := True;
end;

procedure TWMAudioIO.CloseWaveDevice;
begin
  //
end;

// Write the buffer to the wave device and toggel buffer index.
function TWMAudioIO.QueueBuffer(AWaveHdr: PWaveHdr; ASize: Integer): Boolean;
begin
  { reSet flags field (remove WHDR_DONE attribute) }
  AWaveHdr.dwFlags := WHDR_PREPARED;
end;

// This just Set the buffersize, making sure it is too small.
procedure TWMAudioIO.SetBufferSize(Value: Integer);
begin
  if (Value < 512) then Value := 512;

  { make the wave buffer size a multiple of the block align... }
  FRequestedBufferSize := Value;
  MakeWaveFmtConsistent;

  FreePCMBuffers;
  AllocPCMBuffers;
end;

// This just Set the numbers of buffers making sure it is between
// and MaxNumberBuffers
procedure TWMAudioIO.SetActive(Value: Boolean);
begin
  if (FActive = Value) then exit;

  if (Value) then
    FActive := Setup
  else
  begin
    CloseWaveDevice;
    FActive := Value;
  end;
end;

procedure TWMAudioIO.SetNumBuffers(Value: Integer);
begin
  if (Value < 2) then Value := 2;
  if (Value > AUDIO_IO_MAXBUFFERS) then Value := AUDIO_IO_MAXBUFFERS;

  FNumBuffers := Value;
end;

// This just Set the numbers of channels.
procedure TWMAudioIO.SetChannels(Value: Integer);
begin
  if (Value < 1) then Value := 1;
  if (Value > 8) then Value := 8;

  FWaveFmtEx.Format.nChannels := Value;
  MakeWaveFmtConsistent;
end;

// This just Set the numbers of buffers making sure it is between
// and MaxNumberBuffers
procedure TWMAudioIO.SetBits(Value: Word);
begin
  if (Value < 8) then Value := 8;
  if (Value > 32) then Value := 32;

  FWaveFmtEx.Format.wBitsPerSample := Value;
  if ((Value mod 8) = 0) then
    FWaveFmtEx.Samples.wValidBitsPerSample := Value
  else
    FWaveFmtEx.Samples.wValidBitsPerSample := ((Value div 8) + 1) * 8;

  MakeWaveFmtConsistent;
end;

// Callback type
procedure TWMAudioIO.SetCallbackType(Value: TAudioCallbackType);
begin
  FCallbackType := Value;
  if (FActive) then
  begin
    StopAtOnce;
    Start;
  end;
end;

// This just Set the frame rate for sampling.
procedure TWMAudioIO.SetSamplesPerSec(Value: Integer);
begin
  FWaveFmtEx.Format.nSamplesPerSec := Value;
  MakeWaveFmtConsistent;
end;

// This just returns the SamplesPerSec for the current header.
function TWMAudioIO.GetSamplesPerSec: Integer;
begin
  Result := FWaveFmtEx.Format.nSamplesPerSec;
end;

// This just returns the channels
function TWMAudioIO.GetChannels: Integer;
begin
  Result := FWaveFmtEx.Format.nChannels;
end;

// This just trys to find the correct avgBytes and blockalign that
// one needs to use for the format.  I DO NOT UNDERSTAND WHY MICROSOFT
// did this.
procedure TWMAudioIO.MakeWaveFmtConsistent;
begin
  with FWaveFmtEx.Format do
  begin
    if (wBitsPerSample <= 16) and (nChannels <= 2) then
      FWaveFmtEx.Format.wFormatTag := WAVE_FORMAT_PCM
    else
      FWaveFmtEx.Format.wFormatTag := WAVE_FORMAT_EXTENSIBLE;

    nBlockAlign := (wBitsPerSample div 8) * nchannels;
    nAvgBytesPerSec := nSamplesPerSec * nBlockAlign;
  end;
  FBufferSize := FRequestedBufferSize - (FRequestedBufferSize mod FWaveFmtEx.Format.nBlockAlign);
end;

// This just initalizes the waveform headers, no memory allocated
function TWMAudioIO.InitWaveHeaders: Boolean;
var
  I: Integer;
begin
  Result := False;

  { This should not be necessary, but to be safe... }
  MakeWaveFmtConsistent;

  { Set the wave headers }
  for I := 0 to FNumBuffers - 1 do
    with FWaveHdr[I]^ do
    begin
      lpData          := FWaveBuffer[I];  // address of the waveform buffer
      dwBufferLength  := FBufferSize;     // length, in Bytes, of the buffer
      dwBytesRecorded := 0;               // see below
      dwUser          := 0;               // 32 bits of user data
      dwFlags         := 0;               // see below
      dwLoops         := 0;               // see below
      lpNext          := nil;             // reserved; must be zero
      reserved        := 0;               // reserved; must be zero
    end;

  Result := True;
end;

// Allocate and lock the waveform memory.
function TWMAudioIO.AllocPCMBuffers: Boolean;
var
  I: Integer;
begin
  for I := 0 to FNumBuffers - 1 do
  begin
    FHandleWaveBuffer[I] := GlobalAlloc(GMEM_MOVEABLE or GMEM_SHARE, fBufferSize);
    if (FHandleWaveBuffer[I] = 0) then
    begin
      FreePCMBuffers;
//      raise EWMToolException.Create('Error allocating wave buffer memory.');
      FErrorString := 'Error allocating wave buffer memory.';
      Result := False;
      exit;
    end;
    FWaveBuffer[I] := GlobalLock(FHandleWaveBuffer[I]);
    if (FWaveBuffer[I] = nil) then
    begin
      FreePCMBuffers;
//      raise EWMToolException.Create('Error Locking wave buffer memory.');
      FErrorString := 'Error Locking wave buffer memory.';
      Result := False;
      exit;
    end;
    FWaveHdr[I].lpData := FWaveBuffer[I];
  end;

  Result := True;
end;

// Free up the meomry AllocPCMBuffers used.
function TWMAudioIO.FreePCMBuffers: Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to AUDIO_IO_MaxBUFFERS - 1 do
  begin
    if (FHandleWaveBuffer[I] <> 0) then
    begin
      GlobalUnlock(FHandleWaveBuffer[I]);
      GlobalFree(FHandleWaveBuffer[I]);
      FHandleWaveBuffer[I] := 0;
      FWaveBuffer[I] := nil;
      Result := True;
    end;
  end;
end;

// Allocate and lock header memory
function TWMAudioIO.AllocWaveHeaders: Boolean;
var
  I: Integer;
begin
  for I := 0 to AUDIO_IO_MaxBUFFERS - 1 do
  begin
    FHandleWaveHeader[I] := GlobalAlloc(GMEM_MOVEABLE or GMEM_SHARE or GMEM_ZEROINIT,
                                        SizeOf(TWaveHdr));
    if (FHandleWaveHeader[I] = 0) then
    begin
      FreeWaveHeaders;
//      raise EWMToolException.Create('Error allocating wave header memory.');
      FErrorString := 'Error allocating wave header memory.';
      Result := False;
      exit;
    end;

    FWaveHdr[I] := GlobalLock(FHandleWaveHeader[I]);
    if (FWaveHdr[I] = nil) then
    begin
      FreeWaveHeaders;
//      raise EWMToolException.Create('Could not lock header memory for recording.');
      FErrorString := 'Could not lock header memory for recording.';
      Result := False;
      exit;
    end;
  end;

  Result := True;
end;

// Just free up the memory AllocWaveHeaders allocated.
procedure TWMAudioIO.FreeWaveHeaders;
var
  I: Integer;
begin
  for I := 0 to AUDIO_IO_MaxBUFFERS - 1 do
  begin
    if (FHandleWaveHeader[I] <> 0) then
    begin
      GlobalUnlock(FHandleWaveHeader[I]);
      GlobalFree(FHandleWaveHeader[I]);
      FHandleWaveHeader[I] := 0;
      FWaveHdr[I] := nil;
    end
  end;
end;

// This function first Sets up the output and then starts it.
function TWMAudioIO.Start: Boolean;
begin
  FContinueProcessing := True;

//  Result := Setup;
//  if not Result then Exit;

  Result := StartIt;
  if not Result then Exit;

end;

// Write the buffer to the wave device and toggel buffer index.
function TWMAudioIO.StopAtOnce: Boolean;
begin
  Result := False;

  { if the device isn't open, just return }
  if (not FActive) then Exit;

  FContinueProcessing := False;

  Result := True;
end;

// Write the buffer to the wave device and toggel buffer index.
function TWMAudioIO.StopGracefully: Boolean;
begin
  Result := False;

  { if the device isn't open, just return }
  if (not FActive) then Exit;

  FContinueProcessing := False;

  Result := True;
end;

// TWMAudioInThread
constructor TWMAudioInThread.Create(AAudioIn: TWMAudioIn);
begin
  inherited Create(True);

  FAudioIn := AAudioIn;

  FAudioBufferLock := TCriticalSection.Create;
  FAudioBufferQueue := TAudioBufferQueue.Create;

  FreeOnTerminate := False;
end;

destructor TWMAudioInThread.Destroy;
begin
  Clear;
  FreeAndNil(FAudioBufferQueue);

  FreeAndNil(FAudioBufferLock);
  FAudioIn := nil;

  inherited Destroy;
end;

procedure TWMAudioInThread.Add(AWaveHdr: PWaveHdr);
var
  AudioBuffer: TAudioBuffer;
begin
//  FAudioBufferLock.Enter;
  try
    AudioBuffer := TAudioBuffer.Create(AWaveHdr, AWaveHdr^.dwBufferLength);

    FAudioBufferQueue.Add(AudioBuffer);
  finally
//    FAudioBufferLock.Leave;
  end;
end;

procedure TWMAudioInThread.Clear;
var
  I: Integer;
  AudioBuffer: TAudioBuffer;
begin
//  FAudioBufferLock.Enter;
  try
    for I := FAudioBufferQueue.Count - 1 downto 0 do
    begin
      AudioBuffer := FAudioBufferQueue[I];
      FreeAndNil(AudioBuffer);
    end;

    FAudioBufferQueue.Clear;
  finally
//    FAudioBufferLock.Leave;
  end;
end;

procedure TWMAudioInThread.Execute;
begin
  { Place thread code here }
  while not Terminated do
  begin
    DoProcess;
  end;
end;

procedure TWMAudioInThread.DoProcess;
var
  AudioBuffer: TAudioBuffer;
begin
  if (FAudioBufferQueue.Count <= 0) then
  begin
    Sleep(1);
    exit;
  end;

//  FAudioBufferLock.Enter;
  try
    AudioBuffer := FAudioBufferQueue.First;

    try
      with FAudioIn do
      begin
        FProcessedBuffers := FProcessedBuffers + 1;
        FQueuedBuffers := FQueuedBuffers - 1;
//        Active := (QueuedBuffers > 0);
        if (ProcessBuffer(AudioBuffer.WaveHdr, AudioBuffer.Size)) then QueueBuffer(AudioBuffer.WaveHdr, AudioBuffer.Size);
        if (FQueuedBuffers <= 0) then
          FContinueProcessing := False;
      end;

    finally
      FAudioBufferQueue.Remove(AudioBuffer);
      FreeAndNil(AudioBuffer);
    end;
  finally
//    FAudioBufferLock.Leave;
  end;
end;

// TWMAudioIn
constructor TWMAudioIn.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  { Now create the window component to handle the processing }
  FCallBackAudioIn := TCallBackAudioIn.CreateParented(TWinControl(Owner).Handle);
  FCallBackAudioIn.AudioIn := Self;

  FBufferThread := TWMAudioInThread.Create(Self);
  FBufferThread.Start;
end;

destructor TWMAudioIn.Destroy;
begin
  FreeAndNil(FCallBackAudioIn);

  FBufferThread.Terminate;
  FBufferThread.WaitFor;
  FreeAndNil(FBufferThread);

  inherited Destroy;
end;

// This function returns the time since start of playout.
function TWMAudioIn.ElapsedTime: Real;
var
  PMMT: TMMTime;
begin
  if (FActive) then
  begin
    PMMT.wType := TIME_SAMPLES;
    if (waveInGetPosition(FWaveHandle, @PMMT, Sizeof(TMMTime)) <> 0) then
      Result := 0
    else Result := PMMT.sample / SamplesPerSec;
  end
  else Result := 0;
end;

// Closes the wave output device.
procedure TWMAudioIn.CloseWaveDevice;
var
  I: Integer;
begin
  inherited;

  if (not FActive) then exit;

  { unprepare the headers }
  for I := 0 to FNumBuffers - 1 do
    waveInUnprepareHeader(FWaveHandle, FWaveHdr[I], sizeof(TWaveHdr));

  { close the device }
  waveInReSet(FWaveHandle);
  waveInClose(FWaveHandle);
end;

procedure AudioInCallbackProc(AWaveHandle: HWAVEIN; AMsg: DWORD; AInstance, AParam1, AParam2: DWORD); stdcall;
var
  AudioIn: TWMAudioIn;
begin
  AudioIn := TWMAudioIn(AInstance);
//  PostMessage(AudioIn.FCallBackAudioIn.Handle, AMsg, AParam1, AParam2);
//  exit;
  case AMsg of
    WIM_DATA: // playback finished
    begin
      with AudioIn do
      begin
        FBufferThread.Add(PWaveHdr(AParam1));
      end;
      exit;

//      OutputDebugString('In 1');
      with AudioIn do
      begin
        FProcessedBuffers := FProcessedBuffers + 1;
        FQueuedBuffers := FQueuedBuffers - 1;
//        Active := (QueuedBuffers > 0);
        if (ProcessBuffer(FWaveHdr[FBufferIndex], FBufferSize)) then QueueBuffer(FWaveHdr[FBufferIndex], FBufferSize);

        if (not FActive) then
        begin
          FContinueProcessing := False;
//          CloseWaveDevice;
        end;
      end;
    end;
    WIM_OPEN:
      if Assigned(AudioIn.FOnOpen) then AudioIn.FOnOpen(AudioIn);
    WIM_CLOSE:
      if Assigned(AudioIn.FOnClose) then AudioIn.FOnClose(AudioIn);
  end;
end;

// This function just Sets up the board for output.
function TWMAudioIn.Setup: Boolean;
var
  ErrorCode: Integer;
  I: Integer;
begin
  Result := inherited;
  if (not Result) then exit;

  // Window callback의 경우에는 쓰레드에서 수행 시 Start에다 Syncronize 하지 않으면 동작이 멈춤
  case FCallbackType of
    acWindow:
    begin
      { Open the device for playout }
      { Either go via interrupt or window }
      ErrorCode := WaveInOpen(@FWaveHandle, FWaveDevice, @FWaveFmtEx, Integer(FCallBackAudioIn.Handle),
        0, CALLBACK_WINDOW or WAVE_ALLOWSYNC);
    end;
    acCallback:
    begin
      { Open the device for playout }
      { Either go via interrupt or callback func }
      ErrorCode := WaveInOpen(@FWaveHandle, FWaveDevice, @FWaveFmtEx, DWORD(@AudioInCallbackProc),
        Integer(Self), CALLBACK_FUNCTION or WAVE_ALLOWSYNC);
    end;
  end;

  if (ErrorCode <> 0) then
  begin
//    raise EWMToolException.Create('WaveInOpen error : ' +
//                                  WMWaveInGetErrorText(ErrorCode));
    FErrorString := 'WaveInOpen error : ' + WMWaveInGetErrorText(ErrorCode);
    Result := False;
    Exit;
  end;

  { Setup the buffers and headers }
  if (not InitWaveHeaders) then
  begin
    Result := False;
    Exit;
  end;

  { Now Prepare the buffers for output }
  for I := 0 to FNumBuffers - 1 do
  begin
    ErrorCode := WaveInPrepareHeader(FWaveHandle, FWaveHdr[I], sizeof(TWaveHdr));
    if (ErrorCode <> 0) then
    begin
//      raise EWMToolException.Create('WaveInPrepareHeader error : ' +
//                                    WMWaveInGetErrorText(ErrorCode));
      FErrorString := 'WaveInPrepareHeader error : ' + WMWaveInGetErrorText(ErrorCode);
//      CloseWaveDevice;
      Result := False;
      Exit;
    end;
  end;

  { Read in the buffers }
  FQueuedBuffers := 0;
  FProcessedBuffers := 0;
  FFilledBuffers := 0;

  Result := True;
end;

// Write the buffer to the wave device and toggel buffer index.
function TWMAudioIn.QueueBuffer(AWaveHdr: PWaveHdr; ASize: Integer): Boolean;
var
  ErrorCode: Integer;
begin
  { reSet flags field (remove WHDR_DONE attribute) }
  AWaveHdr^.dwFlags := WHDR_PREPARED;
  AWaveHdr^.dwBufferLength := ASize;

  { now queue the buffer for output }
  ErrorCode := waveInAddBuffer(FWaveHandle, AWaveHdr, SizeOf(TWaveHdr));
  if (ErrorCode <> 0) then
  begin
//    raise EWMToolException.Create('WaveInAddBuffer error : ' +
//                                  WMWaveInGetErrorText(ErrorCode));
    FErrorString := 'WaveInAddBuffer error : ' + WMWaveInGetErrorText(ErrorCode);
    StopGracefully;
    Result := False;
    Exit;
  end;

  { Advance index }
  FBufferIndex := (FBufferIndex + 1) mod FNumBuffers;
  FQueuedBuffers := FQueuedBuffers + 1;

  Result := True;
end;

// This function just starts the waveform playing
function TWMAudioIn.StartIt: Boolean;
var
  ErrorCode, I: Integer;
begin
  Result := inherited;
  if (not Result) then exit;

  { start recording to first buffer }
  ErrorCode := WaveInStart(FWaveHandle);
  if (ErrorCode <> 0) then
  begin
//    CloseWaveDevice;
//    raise EWMToolException.Create('Error starting wave record : ' +
//                                  WMWaveInGetErrorText(ErrorCode));
    FErrorString := 'Error starting wave record : ' + WMWaveInGetErrorText(ErrorCode);
    Result := False;
    Exit;
  end;

  { Now we are ready to start the output }
  for I := 0 to FNumBuffers - 1 do
    if not QueueBuffer(FWaveHdr[I], FBufferSize) then
    begin
//      CloseWaveDevice;
      Result := False;
      Exit;
    end;

  Result := True;
end;

// This is called whenver move buffer data is needed.
function TWMAudioIn.ProcessBuffer(AWaveHdr: PWaveHdr; ASize: Integer): Boolean;
begin
  { Do not call the read buffer routine if we want to stop }
  if (not FContinueProcessing) then
  begin
    Result := False;
    Exit;
  end;

  { N can change, but we dont' care }
  if Assigned(FOnBufferFilled) then
  begin
    Result := FOnBufferFilled(AWaveHdr^.lpData, ASize);
  end
  else Result := True;

  { On a filled buffer, increment it }
  if (Result) then FFilledBuffers := FFilledBuffers + 1;
end;

// Write the buffer to the wave device and toggel buffer index.
function TWMAudioIn.StopAtOnce: Boolean;
begin
  Result := inherited;
  if (not Result) then exit;

  { stop playing }
  waveInStop(FWaveHandle);
  waveInReSet(FWaveHandle);

  { close the device and unprepare the headers }
//  CloseWaveDevice;
end;

// TCallBackAudioIn
constructor TCallBackAudioIn.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  Visible := False;
end;

// This is called when each buffer is filled.
procedure TCallBackAudioIn.MMWimData(var Msg: TMessage);
begin
  with FAudioIn do
  begin
    FBufferThread.Add(PWaveHDR(Msg.LParam));
    exit;


    FProcessedBuffers := FProcessedBuffers + 1;
    FQueuedBuffers := FQueuedBuffers - 1;
//    Active := (QueuedBuffers > 0);
    if (ProcessBuffer(FWaveHdr[FBufferIndex], FBufferSize)) then QueueBuffer(FWaveHdr[FBufferIndex], FBufferSize);

    if (FQueuedBuffers <= 0) then
    begin
      FContinueProcessing := False;
//      CloseWaveDevice;
    end;
  end;
end;

// This is called at the termination of each buffer.
procedure TCallBackAudioIn.MMWimOpen(var Msg: TMessage);
begin
  if Assigned(FAudioIn.FOnOpen) then FAudioIn.FOnOpen(Self);
end;

// This is called at the termination of each buffer.
procedure TCallBackAudioIn.MMWimClose(var Msg: TMessage);
begin
  if Assigned(FAudioIn.FOnClose) then FAudioIn.FOnClose(Self);
end;

// TWMAudioOutThread
constructor TWMAudioOutThread.Create(AAudioOut: TWMAudioOut);
begin
  inherited Create(True);

  FAudioOut := AAudioOut;

  FAudioBufferLock := TCriticalSection.Create;
  FAudioBufferQueue := TAudioBufferQueue.Create;

  FreeOnTerminate := False;
end;

destructor TWMAudioOutThread.Destroy;
begin
  Clear;
  FreeAndNil(FAudioBufferQueue);

  FreeAndNil(FAudioBufferLock);
  FAudioOut := nil;

  inherited Destroy;
end;

procedure TWMAudioOutThread.Add(AWaveHdr: PWaveHdr);
var
  AudioBuffer: TAudioBuffer;
begin
//  FAudioBufferLock.Enter;
  try
    AudioBuffer := TAudioBuffer.Create(AWaveHdr, AWaveHdr^.dwBufferLength);

    FAudioBufferQueue.Add(AudioBuffer);
  finally
//    FAudioBufferLock.Leave;
  end;
end;

procedure TWMAudioOutThread.Clear;
var
  I: Integer;
  AudioBuffer: TAudioBuffer;
begin
//  FAudioBufferLock.Enter;
  try
    for I := FAudioBufferQueue.Count - 1 downto 0 do
    begin
      AudioBuffer := FAudioBufferQueue[I];
      FreeAndNil(AudioBuffer);
    end;

    FAudioBufferQueue.Clear;
  finally
//    FAudioBufferLock.Leave;
  end;
end;

procedure TWMAudioOutThread.Execute;
begin
  { Place thread code here }
  while not Terminated do
  begin
    DoProcess;
  end;
end;

procedure TWMAudioOutThread.DoProcess;
var
  AudioBuffer: TAudioBuffer;
begin
  if (FAudioBufferQueue.Count <= 0) then
  begin
    Sleep(1);
    exit;
  end;

//  FAudioBufferLock.Enter;
  try
    AudioBuffer := FAudioBufferQueue.First;

    try
      with FAudioOut do
      begin
        FProcessedBuffers := FProcessedBuffers + 1;
        FQueuedBuffers := FFilledBuffers - FProcessedBuffers;
//        Active := (QueuedBuffers > 0);
        if (ReadBuffer(AudioBuffer.WaveHdr, AudioBuffer.Size)) then QueueBuffer(AudioBuffer.WaveHdr, AudioBuffer.Size);
        if (FQueuedBuffers <= 0) then
          FContinueProcessing := False;
      end;

    finally
      FAudioBufferQueue.Remove(AudioBuffer);
      FreeAndNil(AudioBuffer);
    end;
  finally
//    FAudioBufferLock.Leave;
  end;
end;

// TWMAudioOut
// This function returns the time since start of playout.
constructor TWMAudioOut.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  { Now create the window component to handle the processing }
  FCallBackAudioOut := TCallBackAudioOut.CreateParented(TWinControl(Owner).Handle);
  FCallBackAudioOut.AudioOut := Self;

  FBufferThread := TWMAudioOutThread.Create(Self);
  FBufferThread.Start;
end;

destructor TWMAudioOut.Destroy;
begin
  FreeAndNil(FCallBackAudioOut);

  FBufferThread.Terminate;
  FBufferThread.WaitFor;
  FreeAndNil(FBufferThread);

  inherited Destroy;
end;

function TWMAudioOut.ElapsedTime: Real;
var
  PMMT: TMMTime;
begin
  if (FActive) then
  begin
    PMMT.wType := TIME_SAMPLES;
    if (waveOutGetPosition(FWaveHandle, @PMMT, Sizeof(TMMTime)) <> 0) then
      Result := 0
    else Result := PMMT.Sample / SamplesPerSec;
  end
  else Result := 0;
end;

// This pauses or restarts the output.
procedure TWMAudioOut.SetPaused(Value: Boolean);
begin
  FPaused := Value;
  if (not FActive) then Exit;
  if FPaused then WaveOutPause(FWaveHandle)
  else WaveOutReStart(FWaveHandle);
end;

// Closes the wave output device.
procedure TWMAudioOut.CloseWaveDevice;
var
  I: Integer;
begin
  { unprepare the headers }
//  Active := False;
  Paused := False;
  for I := 0 to FNumBuffers - 1 do
    waveOutUnprepareHeader(FWaveHandle, FWaveHdr[I], sizeof(TWaveHdr));

  { close the device }
  waveOutClose(FWaveHandle);
end;

procedure AudioOutCallbackProc(AWaveHandle: HWAVEOUT; AMsg: DWORD; AInstance, AParam1, AParam2: DWORD); stdcall;
var
  AudioOut: TWMAudioOut;
begin
  AudioOut := TWMAudioOut(AInstance);
//  PostMessage(AudioOut.FCallBackAudioOut.Handle, AMsg, AParam1, AParam2);
//  exit;
  case AMsg of
    WOM_DONE: // playback finished
    begin
      with AudioOut do
      begin
        FBufferThread.Add(PWaveHdr(AParam1));
      end;
      exit;

//      OutputDebugString('1');
      with AudioOut do
      begin
        FProcessedBuffers := FProcessedBuffers + 1;
        FQueuedBuffers := FFilledBuffers - FProcessedBuffers;
//        Active := (QueuedBuffers > 0);
//        if (ReadBuffer(FBufferIndex, FBufferSize)) then QueueBuffer;
        if (ReadBuffer(FWaveHdr[FBufferIndex], FBufferSize)) then QueueBuffer(FWaveHdr[FBufferIndex], FBufferSize);
        if (not FActive) then
        begin
          FContinueProcessing := False;
//          CloseWaveDevice;
        end;
      end;
    end;
    WOM_OPEN:
      if Assigned(AudioOut.FOnOpen) then AudioOut.FOnOpen(AudioOut);
    WOM_CLOSE:
      if Assigned(AudioOut.FOnClose) then AudioOut.FOnClose(AudioOut);
  end;
end;

// This function just Sets up the board for output.
function TWMAudioOut.Setup: Boolean;
var
  ErrorCode: Integer;
  I: Integer;
begin
  Result := inherited;
  if (not Result) then exit;

  { Now create the window component to handle the processing }
{  FCallBackAudioOut := TCallBackAudioOut.CreateParented(TWinControl(Owner).Handle);
  FCallBackAudioOut.Visible := False;
  FCallBackAudioOut.FAudioOut := self; }

  // Window callback의 경우에는 쓰레드에서 수행 시 Start에다 Syncronize 하지 않으면 동작이 멈춤
  case FCallbackType of
    acWindow:
    begin
      { Open the device for playout }
      { Either go via interrupt or window }
      ErrorCode := WaveOutOpen(@FWaveHandle, FWaveDevice, @FWaveFmtEx, Integer(FCallBackAudioOut.Handle),
        0, CALLBACK_WINDOW or WAVE_ALLOWSYNC);
    end;
    acCallback:
    begin
      { Open the device for playout }
      { Either go via interrupt or callback func }
      ErrorCode := WaveOutOpen(@FWaveHandle, FWaveDevice, @FWaveFmtEx, DWORD(@AudioOutCallbackProc),
        Integer(Self), CALLBACK_FUNCTION or WAVE_ALLOWSYNC);
    end;
  end;

  if (ErrorCode <> 0) then
  begin
//    raise EWMToolException.Create('WaveOutOpen error : ' +
//                                  WMWaveOutGetErrorText(ErrorCode));
    FErrorString := 'WaveOutOpen error : ' + WMWaveOutGetErrorText(ErrorCode);
    Result := False;
    exit;
  end;

  { Setup the buffers and headers }
  if not InitWaveHeaders then
  begin
    Result := False;
    exit;
  end;

  { Now Prepare the buffers for output }
  for I := 0 to FNumBuffers - 1 do
  begin
    ErrorCode := WaveOutPrepareHeader(FWaveHandle, FWaveHdr[I], sizeof(TWaveHdr));
    if (ErrorCode <> 0) then
    begin
//      raise EWMToolException.Create('WaveOutPrepareHeader error : ' +
//                                    WMWaveOutGetErrorText(ErrorCode));
      FErrorString := 'WaveOutPrepareHeader error : ' + WMWaveOutGetErrorText(ErrorCode);
//      CloseWaveDevice;
      Result := False;
      Exit;
    end;
  end;

  { Read in the buffers }
  FQueuedBuffers := 0;
  FProcessedBuffers := 0;
  FFilledBuffers := 0;
  FContinueProcessing := True;

  Result := True;
end;

// Write the buffer to the wave device and toggel buffer index.
function TWMAudioOut.QueueBuffer(AWaveHdr: PWaveHdr; ASize: Integer): Boolean;
var
  ErrorCode: Integer;
begin
  Result := inherited;

  AWaveHdr^.dwBufferLength := ASize;

  { now queue the buffer for output }
  ErrorCode := waveOutWrite(FWaveHandle, AWaveHdr, SizeOf(TWaveHdr));
  if (ErrorCode <> 0) then
  begin
//    raise EWMToolException.Create('WaveOutWrite error : ' +
//                                  WMWaveOutGetErrorText(ErrorCode));
    FErrorString := 'WaveOutWrite error : ' + WMWaveOutGetErrorText(ErrorCode);
    StopGracefully;
    Result := False;
    Exit;
  end;

  { Advance index }
  FBufferIndex := (FBufferIndex + 1) mod FNumBuffers;

  Result := True;
end;

// This function just starts the waveform playing
function TWMAudioOut.StartIt: Boolean;
var
  I: Integer;
begin
  Result := inherited;
  if (not Result) then exit;

  if (FPaused) then WaveOutPause(FWaveHandle);

  if (not ReadBuffer(FWaveHdr[0], FBufferSize)) then
  begin
//    CloseWaveDevice;
//    raise EWMToolException.Create('There must be at least one filled buffer.');
    FErrorString := 'There must be at least one filled buffer.';
    Result := False;
    Exit;
  end;

//  for I := 1 to FNumBuffers - 1 do ReadBuffer(I, FBufferSize);
  for I := 1 to FNumBuffers - 1 do ReadBuffer(FWaveHdr[I], FBufferSize);

  { Now we are ready to start the output }
  if (not QueueBuffer(FWaveHdr[0], FBufferSize)) then
  begin
//    CloseWaveDevice;
    Result := False;
    Exit;
  end;

  for I := 1 to FNumBuffers - 1 do QueueBuffer(FWaveHdr[I], FBufferSize);

  Result := True;
end;

// This is called whenver move buffer data is needed.
//function TWMAudioOut.ReadBuffer(Index, Size: Integer): Boolean;
//var
//  NSize: Integer;
//begin
//  { Do not call the read buffer routine if we want to stop }
//  if (not FContinueProcessing) then
//  begin
//    Result := False;
//    Exit;
//  end;
//
//  { If assigned, process the buffer, Notice that the Size returned may not
//    be the size sent,  so reSet the output size }
//  if Assigned(FOnFillBuffer) then
//  begin
//    NSize := Size;
//    Result := FOnFillBuffer(FWaveBuffer[Index], NSize);
//    FWaveHdr[Index].dwBufferLength := NSize;
//  end
//  else Result := False;
//
//  { On a filled buffer, increment it }
//  if (Result) then FFilledBuffers := FFilledBuffers + 1;
//  FQueuedBuffers := FFilledBuffers - FProcessedBuffers;
//end;

function TWMAudioOut.ReadBuffer(AWaveHdr: PWaveHdr; ASize: Integer): Boolean;
var
  NSize: Integer;
begin
  { Do not call the read buffer routine if we want to stop }
  if (not FContinueProcessing) then
  begin
    Result := False;
    Exit;
  end;

  { If assigned, process the buffer, Notice that the Size returned may not
    be the size sent,  so reSet the output size }
  if Assigned(FOnFillBuffer) then
  begin
    NSize := ASize;
    Result := FOnFillBuffer(AWaveHdr^.lpData, NSize);
    AWaveHdr^.dwBufferLength := NSize;
  end
  else Result := False;

  { On a filled buffer, increment it }
  if (Result) then FFilledBuffers := FFilledBuffers + 1;
  FQueuedBuffers := FFilledBuffers - FProcessedBuffers;
end;

// Write the buffer to the wave device and toggel buffer index.
function TWMAudioOut.StopAtOnce: Boolean;
begin
  Result := inherited;
  if (not Result) then exit;

  { stop playing }
  waveOutReSet(FWaveHandle);
//  CloseWaveDevice;
end;

// Write the buffer to the wave device and toggel buffer index.
// TCallBackAudioOut
constructor TCallBackAudioOut.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  Visible := False;
end;

// This is called when a buffer si done playing
procedure TCallBackAudioOut.MMWomDone(var Msg: TMessage);
begin
  with FAudioOut do
  begin
    FBufferThread.Add(PWaveHdr(Msg.LParam));
    exit;

//    OutputDebugString('2');
    FProcessedBuffers := FProcessedBuffers + 1;
    FQueuedBuffers := FFilledBuffers - FProcessedBuffers;
//    Active := (QueuedBuffers > 0);
//    if (ReadBuffer(FBufferIndex, FBufferSize)) then QueueBuffer;
    if (ReadBuffer(FWaveHdr[FBufferIndex], FBufferSize)) then QueueBuffer(FWaveHdr[FBufferIndex], FBufferSize);
    if (not FActive) then
    begin
      FContinueProcessing := False;
//      CloseWaveDevice;
    end;
  end;
end;

// This is called at the termination of each buffer.
procedure TCallBackAudioOut.MMWomOpen(var Msg: TMessage);
begin
  if Assigned(FAudioOut.FOnOpen) then FAudioOut.FOnOpen(Self);
end;

// This is called at the termination of each buffer.
procedure TCallBackAudioOut.MMWomClose(var Msg: TMessage);
begin
  if Assigned(FAudioOut.FOnClose) then FAudioOut.FOnClose(Self);
end;

// TWMVUMeter
constructor TWMVUMeter.Create;
begin
  inherited;
  Width := 8;
  Height := 240;

  FBevelStyle := bvloweRed;
  FBevelWidth := 1;
  FShowJustOne := False;
  FColor[1, True] := clLime;
  FColor[2, True] := clYellow;
  FColor[3, True] := clRed;
  FColor[4, True] := clRed;
  FColor[1, False] := clGray;
  FColor[2, False] := clGray;
  FColor[3, False] := clGray;
  FColor[4, False] := clGray;

  FGreensMax := 38;
  FYellowMax := 6;
  FRedMax := 6;
  FOverMax := 0;

  FGreens := 44;
  FYellows := 8;
  FReds := 8;
  FOvers := 0;

  FSepEqual := True;
  FSepMode  := True;
  FSepWidth := 1;
  FSepColor := clSilver;
  FStyle := vusVertical;
  FDirection := vudLeftUp;
  FPosition := 0;

  FMaxDelayDisplay  := False;
  FMaxDelayInterval := 500;
  FMaxDelayPosition := 0;
  FMaxDelayPreTick  := 0;
  FMaxDelaySumTick  := 0;
  FMaxDelayPaintOn  := False;

  FBmp := TBitmap.Create;

  FCurrent := 0;

  FValue := 0;
  SetLevels;
end;

destructor TWMVUMeter.Destroy;
begin
  FBmp.Free;
  inherited;
end;

function TWMVUMeter.KompX(X: Integer): Integer;
begin
  Result := (Width - X) - 1;
end;
function TWMVUMeter.KompY(Y: Integer): Integer;
begin
  Result := (Height - Y) - 1;
end;

procedure TWMVUMeter.SetBevelWidth(Value: Byte);
begin
  if Value <> FBevelWidth then
  begin
    if Value = 0 then Value := 1;
    if (Value > (Height div 3)) or (Value > (Width div 3)) then Value := 1;
    FBevelWidth := Value;
    RePaint;
  end;
end;

function TWMVUMeter.GetMaxPosition: Integer;
begin
  Result := Greens + Yellows + Reds + Overs;
end;

procedure TWMVUMeter.SetBevelStyle(Value: TPanelBevel);
begin
  if Value <> FBevelStyle then
  begin
    FBevelStyle := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetGreenColor(Value: TColor);
begin
  if Value <> FColor[1, True] then
  begin
    FColor[1, True] := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetGreenMax(Value: Integer);
begin
  if Value <> FGreensMax then
  begin
    FGreensMax := Value;
    SetLevels;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetGreens(Value: Integer);
begin
  if Value <> FGreens then
  begin
    FGreens := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetGreenBack(Value: TColor);
begin
  if Value <> FColor[1, False] then
  begin
    FColor[1, False] := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetYellowColor(Value: TColor);
begin
  if Value <> FColor[2, True] then
  begin
    FColor[2,True] := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetYellowMax(Value: Integer);
begin
  if Value <> FYellowMax then
  begin
    FYellowMax := Value;
    SetLevels;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetYellows(Value: Integer);
begin
  if Value <> FYellows then
  begin
    FYellows := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetYellowBack(Value: TColor);
begin
  if Value <> FColor[2, False] then
  begin
    FColor[2, False] := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetRedColor(Value: TColor);
begin
  if Value <> FColor[3, True] then
  begin
    FColor[3, True] := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetRedMax(Value: Integer);
begin
  if Value <> FRedMax then
  begin
    FRedMax := Value;
    SetLevels;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetReds(Value: Integer);
begin
  if Value <> FReds then
  begin
    FReds := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetRedBack(Value: TColor);
begin
  if Value <> FColor[3, False] then
  begin
    FColor[3, False] := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetOverColor(Value: TColor);
begin
  if Value <> FColor[4, True] then
  begin
    FColor[4, True] := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetOverMax(Value: Integer);
begin
  if Value <> FOverMax then
  begin
    FOverMax := Value;
    SetLevels;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetOvers(Value: Integer);
begin
  if Value <> FOvers then
  begin
    FOvers := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetOverBack(Value: TColor);
begin
  if Value <> FColor[4, False] then
  begin
    FColor[4, False] := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetShowJustOne(Value: Boolean);
begin
  if Value <> FShowJustOne then
  begin
    FShowJustOne := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetSepEqual(Value: Boolean);
begin
  if Value <> FSepEqual then
  begin
    FSepEqual := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetSepMode(Value: Boolean);
begin
  if Value <> FSepMode then
  begin
    FSepMode := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetSepWidth(Value: Integer);
begin
  if Value <> FSepWidth then
  begin
    FSepWidth := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetSepColor(Value: TColor);
begin
  if Value <> FSepColor then
  begin
    FSepColor := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetStyle(Value: TVUMeterStyle);
begin
  if Value <> FStyle then
  begin
    FStyle := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetDirection(Value: TVUMeterDirection);
begin
  if Value <> FDirection then
  begin
    FDirection := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetPosition(Value: Integer);
begin
  if Value <> FPosition then
  begin
    FPosition := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetMaxDelayDisplay(Value: Boolean);
begin
  if Value <> FMaxDelayDisplay then
  begin
    FMaxDelayDisplay := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetMaxDelayInterval(Value: Word);
begin
  if Value <> FMaxDelayInterval then
  begin
    FMaxDelayInterval := Value;
    RePaint;
  end;
end;

procedure TWMVUMeter.SetValue(Value: Single; MaxToo: Boolean);
var
  I: Integer;
  CurTick: Integer;
begin
  I := FCurrent;
  if VarIsEmpty(FLevels) then exit;

  if Value > FLevels[I] then
  begin
    while ((I < FGreensMax + FYellowMax + FRedMax + FOverMax) and (Value > FLevels[I])) do
    begin
      Inc(I);
      FPosition := I;
    end;
  end
  else
  begin
    while ((I > 0) and (Value <= FLevels[I])) do
    begin
      Dec(I);
      FPosition := I;
    end;
  end;
  FCurrent := I;

  if (MaxToo) then
    FMaxDelayPosition := FCurrent
  else
    FMaxDelayPosition := Max(FMaxDelayPosition, FCurrent);

  if FMaxDelayDisplay then
  begin
    FMaxDelayPaintOn := True;
    if (FMaxDelayPreTick = 0) then
    begin
      FMaxDelayPreTick := GetTickCount;
      FMaxDelaySumTick := 0;
      FMaxDelayPaintOn := False;
    end
    else
    begin
      CurTick := GetTickCount;
      Inc(FMaxDelaySumTick, CurTick - FMaxDelayPreTick);
      if (FMaxDelaySumTick >= FMaxDelayInterval) then
      begin
        FMaxDelayPosition := 0;
        FMaxDelaySumTick := 0;
        FMaxDelayPaintOn := False;
      end;
      FMaxDelayPreTick := CurTick;
    end;
  end;

  Repaint;

  FValue := Value;

{  for I := VarArrayHighBound(FLevels, 1) downto VarArrayLowBound(FLevels, 1) do
    if Value >= FLevels[I] then
    begin
      FPosition := I + 1;
      FCurrent := I;
      Repaint;
      Break;
    end; }
end;

procedure TWMVUMeter.SetLevels;
var
  I: Integer;
  Range: Integer;
begin
  VarClear(FLevels);

  Range := FGreensMax + FYellowMax + FRedMax;

  FLevels := VarArrayCreate([0, Range + FOverMax], varSingle);
  for I := VarArrayHighBound(FLevels, 1) downto VarArrayLowBound(FLevels, 1) do
  begin
//    FLevels[I] := (I / Range);
    FLevels[I] := Power(10, -1.0 * (Range - I) / (Range) * (Range / 20.0));
  end;
//    ShowMessage(FloatToStr(FLevels[0]));

//  for I := 49 downto 0 do
//    levels[i] := power(10, -1.0 * (49 - i) / 49 * (50 / 20.0));
end;

function TWMVUMeter.GetLPos(Value: Integer): Integer;
var
  Num: Integer;
  Re, Ye, Gr: Integer;
begin
  Re := FRedMax;
  if Reds = 0 then Re := 0;
  Ye := FYellowMax;
  if Yellows = 0 then Ye := 0;
  Gr := FGreensMax;
  if Greens = 0 then Gr := 0;
  Result := 0;

  if FPosition >= (FOverMax + Re + Gr + Ye) then
  begin
    Result := Value;
    exit;
  end;

  if FPosition > (Re + Ye + Gr) then
  begin
    // rote Position berechnen
    if Overs = 0 then
    begin
      Result := Value;
      exit;
    end;
    Num := FPosition - Re - Ye - Gr;
    Result := Round((FOvers / FOverMax) * Num) + FReds + FGreens + FYellows;
    if Result = FReds + FGreens + FYellows then Result := Result + 1;
    exit;
  end;

  if FPosition > (Ye + Gr) then
  begin
    // rote Position berechnen
    if Reds = 0 then
    begin
      Result := Value;
      exit;
    end;
    Num := FPosition - Ye - Gr;
    Result := Round((FReds / Re) * Num) + FGreens + FYellows;
    if Result = FGreens + FYellows then Result := Result + 1;
    exit;
  end;

  if FPosition > (Gr) then
  begin
    // gelbe Position berechnen
    if Yellows = 0 then
    begin
      Result := Value;
      exit;
    end;
    Num := FPosition-Gr;
    Result := Round((FYellows / Ye) * Num) + FGreens;
    if Result = FGreens then Result := Result + 1;
    exit;
  end;

  // Gr?e Position berechnen
  if Gr = 0 then
  begin
    Result := 0;
    exit;
  end;
  Result := Round((FGreens / Gr) * FPosition);
end;

function TWMVUMeter.GetMaxLPos(Value: Integer): Integer;
var
  Num: Integer;
  Re, Ye, Gr: Integer;
begin
  Re := FRedMax;
  if Reds = 0 then Re := 0;
  Ye := FYellowMax;
  if Yellows = 0 then Ye := 0;
  Gr := FGreensMax;
  if Greens = 0 then Gr := 0;
  Result := 0;

  if FMaxDelayPosition >= (FOverMax + Re + Gr + Ye) then
  begin
    Result := Value;
    exit;
  end;

  if FMaxDelayPosition > (Re + Ye + Gr) then
  begin
    // rote Position berechnen
    if Overs = 0 then
    begin
      Result := Value;
      exit;
    end;
    Num := FMaxDelayPosition - Re - Ye - Gr;
    Result := Round((FOvers / FOverMax) * Num) + FReds + FGreens + FYellows;
    if Result = FReds + FGreens + FYellows then Result := Result + 1;
    exit;
  end;

  if FMaxDelayPosition > (Ye + Gr) then
  begin
    // rote Position berechnen
    if Reds = 0 then
    begin
      Result := Value;
      exit;
    end;
    Num := FMaxDelayPosition - Ye - Gr;
    Result := Round((FReds / Re) * Num) + FGreens + FYellows;
    if Result = FGreens + FYellows then Result := Result + 1;
    exit;
  end;

  if FMaxDelayPosition > (Gr) then
  begin
    // gelbe Position berechnen
    if Yellows = 0 then
    begin
      Result := Value;
      exit;
    end;
    Num := FMaxDelayPosition-Gr;
    Result := Round((FYellows / Ye) * Num) + FGreens;
    if Result = FGreens then Result := Result + 1;
    exit;
  end;

  // Gr?e Position berechnen
  if Gr = 0 then
  begin
    Result := 0;
    exit;
  end;
  Result := Round((FGreens / Gr) * FMaxDelayPosition);
end;

procedure TWMVUMeter.Paint;
var
  BW: Byte;
  TCBottom, TCTop: TColor;
  LP: Integer;
  Anz: Integer;
  Breite, Hoehe: Integer;
  Num: Integer;
  Akt: Boolean;
  Farbe: Byte;
  X0, Y0, X1, Y1: Integer;
  X2, Y2, X3, Y3: Integer;
  Gap: Single;

  procedure DrawSep(AAnz: Integer);
  begin
        // Positionen berechnen
        case FStyle of
          vusHorizontal:
            begin
              X0 := (AAnz - 1) * Breite + Round(Gap * (AAnz - 1));
              X1 := (AAnz * Breite) + Round(Gap * AAnz);
              Y0 := 0;
              Y1 := Hoehe - 1;
              // Strich
              X2 := (AAnz * Breite) - FSepWidth + Round(Gap * AAnz);
              X3 := X2 + FSepWidth + 1;
              Y2 := 0;
              Y3 := Hoehe - 1;
              if FDirection = vudLeftUp then
              begin
                X0 := KompX(X0);
                X1 := KompX(X1);
                X2 := KompX(X2);
                X3 := KompX(X3);
              end;
            end;
          vusVertical:
            begin
              Y0 := (AAnz - 1) * Breite + Round(Gap * (AAnz - 1));
              Y1 := (AAnz * Breite) + Round(Gap * AAnz);
              X0 := 0;
              X1 := Hoehe - 1;
              // Strich
              Y2 := (AAnz * Breite) - FSepWidth + Round(Gap * AAnz);
              Y3 := Y2 + FSepWidth + 1;
              X2 := 0;
              X3 := Hoehe - 1;
              if FDirection = vudLeftUp then
              begin
                Y0 := KompY(Y0);
                Y1 := KompY(Y1);
                Y2 := KompY(Y2);
                Y3 := KompY(Y3);
              end;
            end;
        end;
        // Rechteck ausgeben
        FBmp.Canvas.Rectangle(X0, Y0, X1, Y1);
  end;

begin
  inherited;
  FBmp.Width := Width;
  FBmp.Height := Height;
  with FBmp.Canvas do
  begin
    Pen.Color := FSepColor;
    Pen.Width := 0;
    Pen.Style := psSolid;
    Brush.Color := FSepColor;
    Brush.Style := bsSolid;
    Rectangle(0,0,Width,Height);
  end;

  //Anzahl der K?tchen berechnen
  Anz := FOvers + FReds + FGreens + FYellows;
  if Anz > 0 then
  begin
    // Breite berechnen
    Gap := 0;
    if ((SepMode) and not (SepEqual)) then
      Breite := Width div Anz
    else
    begin
      Breite := Round(Width / Anz);
      Gap := (Width - (Breite * Anz)) / Anz;
    end;
    Hoehe  := Height;

    if FStyle = vusVertical then
    begin
      if ((SepMode) and not (SepEqual)) then
        Breite := Height div Anz
      else
      begin
        Breite := Round(Height / Anz);
        Gap := (Height - (Breite * Anz)) / Anz;
      end;
      Hoehe  := Width;
    end;

    if ((SepMode) and (Breite > FSepWidth)) or
       (not SepMode) then
    begin
      // berechnen, welches element das letzte ist
      Num := GetLPos(Anz);
      if Num = 0 then if FPosition <> 0 then Num := 1;

      // Farbe berechnen
      FBmp.Canvas.Pen.Width := 0;
      FBmp.Canvas.Pen.Style := psSolid;
      FBmp.Canvas.Brush.Style := bsSolid;

      for Anz := 1 to Anz do
      begin
        Akt := True;
        if (not FMaxDelayPaintOn) or (FMaxDelayPosition <> Anz) then
        begin
          if Anz < Num then if FShowJustOne then Akt := False;
          if Anz > Num then Akt := False;
        end;

        Farbe := 1;

        if Anz > Reds + Greens + Yellows then Farbe := 4
        else if Anz > Greens + Yellows then Farbe := 3
        else if Anz > Greens then Farbe := 2;

        FBmp.Canvas.Brush.Color := FColor[Farbe, Akt];
        FBmp.Canvas.Pen.Color   := FColor[Farbe, Akt];

        DrawSep(Anz);
        if (SepMode) and (FSepWidth > 0) then
        begin
          FBmp.Canvas.Brush.Color := FSepColor;
          FBmp.Canvas.Pen.Color := FSepColor;
          FBmp.Canvas.Rectangle(X2, Y2, X3, Y3);
        end;
      end;
    end;
  end;

{  if FMaxDelayPaintOn then
  begin
        Farbe := 1;

        if FMaxDelayPosition > Greens + Yellows then Farbe := 3
        else if FMaxDelayPosition > Greens then Farbe := 2;

        FBmp.Canvas.Brush.Color := FColor[Farbe, True];
        FBmp.Canvas.Pen.Color   := FColor[Farbe, True];

Anz := FGreens + FReds + FYellows;
      Anz := GetMaxLPos(Anz);
    Draw(Anz);
  end; }

  TCBottom := clwhite;
  TCTop := clGray;
  BW := FBevelWidth;
  if FBevelStyle = bvNone then BW := 0;
  if (BW > (Height div 3)) or (BW > (Width div 3)) then BW := 1;
  if BW > 0 then
  begin
    if FBevelStyle = bvRaised then
    begin
      TCBottom := clGray;
      TCTop := clwhite;
    end;
    with FBmp.Canvas do
    begin
      Pen.Color := TCBottom;
      // unten rechts;
      for LP := 0 to BW - 1 do
      begin
        MoveTo(KompX(Width), KompY(LP));
        LineTo(KompX(LP), KompY(LP));
        LineTo(KompX(LP), KompY(Height));
      end;

      Pen.Color := TCTop;
      // obenlinks;
      for LP := 0 to BW - 1 do
      begin
        MoveTo(Width, LP);
        LineTo(LP, LP);
        LineTo(LP, Height - BW);
      end;
    end;
  end;

//  Canvas.CopyMode := cmMergeCopy	;
//  Canvas.CopyRect(Rect(0, 0, Width, Height), FBmp.Canvas, Rect(0, 0, FBmp.Width, FBmp.Height));
//  Canvas.BrushCopy(Rect(0, 0, Width, Height), FBmp, Rect(0, 0, FBmp.Width, FBmp.Height), Color);
  Canvas.Draw(0, 0, FBmp);
end;

procedure TWMVUMeter.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 0;
end;

var
  ButtonCount: Integer = 0;

{ TWMImageButtonActionLink }

procedure TWMImageButtonActionLink.AssignClient(AClient: TObject);
begin
//  ShowMessage('AssignClient');
  inherited AssignClient(AClient);
  FClient := AClient as TWMImageButton;
end;

constructor TWMImageButtonActionLink.Create(AClient: TObject);
begin
  inherited Create(AClient);
end;

function TWMImageButtonActionLink.IsCaptionLinked: Boolean;
begin
  Result := inherited IsCaptionLinked and
    (FClient.Caption = TCustomAction(Action).Caption);
end;

function TWMImageButtonActionLink.IsCheckedLinked: Boolean;
begin
  Result := inherited IsCheckedLinked and (FClient.GroupIndex <> 0) and
    FClient.AllowAllUp and (FClient.Down = TCustomAction(Action).Checked);
end;

function TWMImageButtonActionLink.IsGroupIndexLinked: Boolean;
begin
  Result := inherited IsGroupIndexLinked and (FClient is TWMImageButton) and
    (TWMImageButton(FClient).GroupIndex = TCustomAction(Action).GroupIndex);
end;

procedure TWMImageButtonActionLink.SetCaption(const Value: string);
begin
  if IsCaptionLinked then FClient.Caption := Value;
end;

procedure TWMImageButtonActionLink.SetChecked(Value: Boolean);
begin
  if IsCheckedLinked then TWMImageButton(FClient).Down := Value;
end;

procedure TWMImageButtonActionLink.SetGroupIndex(Value: Integer);
begin
  if IsGroupIndexLinked then TWMImageButton(FClient).GroupIndex := Value;
end;

{ TWMImageButton }

constructor TWMImageButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

//  ControlStyle := ControlStyle + [csMenuEvents, csReplicatable, csOpaque];
  ControlStyle := [csCaptureMouse, csDoubleClicks, csReplicatable, csOpaque];
  DoubleBuffered := True;

  FPicture := TPicture.Create;
  FPicture.OnChange := PictureChanged;
  FEnableBitmap := TPicture.Create;
  FEnableBitmap.OnChange := EnableBitmapChanged;
  FDisableBitmap := TPicture.Create;
  FDisableBitmap.OnChange := DisableBitmapChanged;
  FDownBitmap := TPicture.Create;
  FDownBitmap.OnChange := DownBitmapChanged;
  FOverBitmap := TPicture.Create;
  FOverBitmap.OnChange := OverBitmapChanged;
  FOvered := False;
  FDown := False;
  FPushed := False;
  FAllowAllUp := False;

  FEnableTextColor := clWhite;
  FDisableTextColor := clGray;
  FDownTextColor := clWhite;
  FOverTextColor := clSkyBlue;

  FFocusedRectColor := $00ffd239;
  FFocusedRectVisible := True;

  FClicked := False;
  FClickAllowed := True;

  Width := 50;
  Height := 40;

  Inc(ButtonCount);
end;

destructor TWMImageButton.Destroy;
begin
  Dec(ButtonCount);

  FOverBitmap.Free;
  FDownBitmap.Free;
  FDisableBitmap.Free;
  FEnableBitmap.Free;
  FPicture.Free;
  FreeObjectInstance(FWndProcInstance);

  inherited Destroy;
end;

procedure TWMImageButton.CreateWnd;
begin
  inherited CreateWnd;
  FActive := FDefault;
end;

procedure TWMImageButton.Click;
var
  Form: TCustomForm;
begin
//  if not Pushed then exit;
  if not FDragging and not FClickAllowed then
  begin
    FClickAllowed := True;
    exit;
  end;

  FClicked := True;
  try
{    if (GroupIndex <> 0) then
    begin
      Down := not Down;
    end; }

    Form := GetParentForm(Self);
    if Form <> nil then Form.ModalResult := ModalResult;
    inherited Click;
  finally
    FClicked := False;
  end;
end;

function TWMImageButton.GetPalette: HPALETTE;
begin
  Result := 0;
  if FPicture.Graphic <> nil then Result := FPicture.Graphic.Palette;
end;

procedure TWMImageButton.Paint;
var
  Save: Boolean;
  R: TRect;
begin
  inherited;
  if not Enabled then
  begin
    FDragging := False;
  end;

  Save := FDrawing;
  FDrawing := True;
  try
    if not Enabled then Picture.Assign(DisableBitmap)
    else if Pushed then Picture.Assign(DownBitmap)
    else if Overed then Picture.Assign(OverBitmap)
    else Picture.Assign(EnableBitmap);

    with Canvas do
    begin
      try
        Lock;
        StretchDraw(DestRect, Picture.Graphic);
        if ((not FActive) and (csDesigning in ComponentState)) then
        begin
          Pen.Style := psDash;
          Pen.Color := clBlack;
          Brush.Style := bsClear;
          Rectangle(0, 0, Width, Height);
        end
        else if (FFocusedRectVisible) and ((Focused) or (FActive) or (FClicked)) then
        begin
          Pen.Style := psSolid;
          Pen.Color := FFocusedRectColor;
          Brush.Style := bsClear;
          R := ClientRect;
//          InflateRect(R, -3, -3);
//      Brush.Color := FFocusedRectColor;
//      FrameRect(R);
          Rectangle(R.Left, R.Top, R.Right, R.Bottom);
        end;

        if (ShowCaption) and (Caption <> '') then
        begin
          Font.Assign(Self.Font);
//          if not Enabled then Font.Color := clGray;

          if not Enabled then Font.Color := DisableTextColor
          else if Pushed then Font.Color := DownTextColor
          else if Overed then Font.Color := OverTextColor
          else Font.Color := EnableTextColor;

          R := ClientRect;
          InflateRect(R, -2, -2);
          if Pushed then
            OffsetRect(R, 1, 1);

          SetBkMode(Handle, Windows.TRANSPARENT);
          DrawTextEx(Handle, PChar(Caption), Length(Caption), R, DT_CENTER or DT_SINGLELINE or DT_VCENTER, nil);
        end;
      finally
        Unlock;
      end;
    end
  finally
	  FDrawing := Save;
  end;
end;

function TWMImageButton.DestRect: TRect;
var
  w, h, cw, ch: Integer;
  xyaspect: Double;
begin
  w := Picture.Width;
  h := Picture.Height;
  cw := ClientWidth;
  ch := ClientHeight;
  if Stretch or (Proportional and ((w > cw) or (h > ch))) then
  begin
	if Proportional and (w > 0) and (h > 0) then
	begin
      xyaspect := w / h;
      if w > h then
      begin
        w := cw;
        h := Trunc(cw / xyaspect);
        if h > ch then  // woops, too big
        begin
          h := ch;
          w := Trunc(ch * xyaspect);
        end;
      end
      else
      begin
        h := ch;
        w := Trunc(ch * xyaspect);
        if w > cw then  // woops, too big
        begin
          w := cw;
          h := Trunc(cw / xyaspect);
        end;
      end;
    end
    else
    begin
      w := cw;
      h := ch;
    end;
  end;

  with Result do
  begin
    Left := 0;
    Top := 0;
    Right := w;
    Bottom := h;
  end;

  if Center then
	OffsetRect(Result, (cw - w) div 2, (ch - h) div 2);
end;

procedure TWMImageButton.CMDialogKey(var Message: TCMDialogKey);
begin
  with Message do
    if (((CharCode = VK_RETURN) and FActive) or
       ((CharCode = VK_ESCAPE) and FCancel)) and
       (KeyDataToShiftState(Message.KeyData) = []) and CanFocus then
    begin
      Click;
      Result := 1;
    end else
      inherited;
end;

procedure TWMImageButton.CMDialogChar(var Message: TCMDialogChar);
begin
  with Message do
    if (IsAccel(CharCode, Caption) or
      ((CharCode = VK_SPACE) and FActive {and (KeyDataToShiftState(Message.KeyData) = [])})) and CanFocus then
    begin
      Click;
      Result := 1;
    end else
      inherited;
end;

procedure TWMImageButton.CMFocusChanged(var Message: TCMFocusChanged);
begin
  with Message do
    if Sender is TWMImageButton then
      FActive := Sender = Self
    else
      FActive := FDefault;
  Invalidate;
  inherited;
end;

procedure TWMImageButton.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  if not Enabled then
  begin
    FOvered := False;
    if (GroupIndex = 0) then FPushed := False;
  end;
  Invalidate;
end;

procedure TWMImageButton.CMTextChanged(var Message: TMessage);
begin
  inherited;
  if ShowCaption then Invalidate;
end;

procedure TWMImageButton.CMFontChanged(var Message: TMessage);
begin
  inherited;
  if ShowCaption then Invalidate;
end;

procedure TWMImageButton.CMExit(var Message: TCMExit);
begin
  inherited;
  if FDragging then
  begin
    Down := False;
    Pushed := False;
    FDragging := False;
  end;
end;

function TWMImageButton.DoPaletteChange: Boolean;
var
  ParentForm: TCustomForm;
  G: TGraphic;
begin
  Result := False;
  G := Picture.Graphic;
  if Visible and (not (csLoading in ComponentState)) and (G <> nil) and (G.PaletteModified) then
  begin
    if (G.Palette = 0) then G.PaletteModified := False
    else
    begin
      ParentForm := GetParentForm(Self);
      if Assigned(ParentForm) and ParentForm.Active and Parentform.HandleAllocated then
      begin
        if FDrawing then ParentForm.Perform(WM_QUERYNEWPALETTE, 0, 0)
        else PostMessage(ParentForm.Handle, WM_QUERYNEWPALETTE, 0, 0);
        Result := True;
        G.PaletteModified := False;
      end;
    end;
  end;
end;

procedure TWMImageButton.SetAutoSize(Value: Boolean);
begin
  inherited;
  PictureChanged(Self);
end;

procedure TWMImageButton.WndProc(var Message: TMessage);
begin
  case Message.Msg of
    WM_LBUTTONDOWN, WM_LBUTTONDBLCLK:
      if not (csDesigning in ComponentState) and not Focused then
      begin
        FClicksDisabled := True;
        Windows.SetFocus(Handle);
        FClicksDisabled := False;
        if not Focused then Exit;
      end;
    CN_COMMAND:
      if FClicksDisabled then Exit;
  end;
  inherited WndProc(Message);
end;

procedure TWMImageButton.ParentFormWndProc(var Message: TMessage);
var
  P: TPoint;
  InControl: Boolean;
begin
  case Message.Msg of
    {WM_KEYDOWN, }WM_ACTIVATE:
    begin
      if TWMActivate(Message).Active <> 0 then
      begin
        if (FDragging) and (not FClicked) then
        begin
          FDragging := False;
          FClickAllowed := False;

          if (GroupIndex <> 0) and (Down) then exit;

          Pushed := False;
        end;
      end;
    end;
  end;
  Message.Result := CallWindowProc(Pointer(FDefProc), FParentForm.Handle, Message.Msg, Message.WParam, Message.LParam);
end;

procedure TWMImageButton.Loaded;
var
  Wnd: HWND;
begin
  inherited Loaded;
  FParentForm := GetParentForm(Self);
  if not (csDesigning in ComponentState) and (FParentForm <> nil) then
  begin
    if FParentForm <> nil then
    begin
      Wnd := FParentForm.Handle;
      FWndProcInstance := MakeObjectInstance(ParentFormWndProc);
      FDefProc := Pointer(GetWindowLong(Wnd, GWL_WNDPROC));
      SetWindowLong(Wnd, GWL_WNDPROC, LONG_PTR(FWndProcInstance));
    end;
  end;
end;

procedure TWMImageButton.UpdateExclusive;
var
  Msg: TMessage;
begin
  if (FGroupIndex <> 0) and (Parent <> nil) then
  begin
    Msg.Msg := CM_IMAGEBUTTONPRESSED;
    Msg.WParam := FGroupIndex;
    Msg.LParam := LPARAM(Self);
    Msg.Result := 0;
    Parent.Broadcast(Msg);
  end;
end;

procedure TWMImageButton.SetCenter(Value: Boolean);
begin
  if FCenter <> Value then
  begin
    FCenter := Value;
    PictureChanged(Self);
  end;
end;

procedure TWMImageButton.SetPicture(Value: TPicture);
begin
  FPicture.Assign(Value);
end;

procedure TWMImageButton.SetStretch(Value: Boolean);
begin
  if Value <> FStretch then
  begin
    FStretch := Value;
    PictureChanged(Self);
  end;
end;

procedure TWMImageButton.SetTransparent(Value: Boolean);
begin
  if Value <> FTransparent then
  begin
    FTransparent := Value;
    PictureChanged(Self);
  end;
end;

procedure TWMImageButton.SetProportional(Value: Boolean);
begin
  if FProportional <> Value then
  begin
    FProportional := Value;
    PictureChanged(Self);
  end;
end;

procedure TWMImageButton.PictureChanged(Sender: TObject);
var
  G: TGraphic;
  D: TRect;
begin
  if AutoSize and (Picture.Width > 0) and (Picture.Height > 0) then
	  SetBounds(Left, Top, Picture.Width, Picture.Height);
  G := Picture.Graphic;
  if G <> nil then
  begin
    if not ((G is TMetaFile) or (G is TIcon)) then
      G.Transparent := FTransparent;
    D := DestRect;
    if (not G.Transparent) and (D.Left <= 0) and (D.Top <= 0) and
       (D.Right >= Width) and (D.Bottom >= Height) then
      ControlStyle := ControlStyle + [csOpaque]
    else  // picture might not cover entire clientrect
      ControlStyle := ControlStyle - [csOpaque];
    if DoPaletteChange and FDrawing then Update;
  end
  else ControlStyle := ControlStyle - [csOpaque];
  if not FDrawing then Invalidate;
end;

procedure TWMImageButton.EnableBitmapChanged(Sender: TObject);
begin
//  if not FEnableBitmap.Empty then FEnableBitmap.Dormant;
  Paint;
end;

procedure TWMImageButton.DisableBitmapChanged(Sender: TObject);
begin
//  if not FDisableBitmap.Empty then FDisableBitmap.Dormant;
  Paint;
end;

procedure TWMImageButton.DownBitmapChanged(Sender: TObject);
begin
//  if not FDownBitmap.Empty then DownBitmap.Dormant;
  Paint;
end;

procedure TWMImageButton.OverBitmapChanged(Sender: TObject);
begin
//  if not FOverBitmap.Empty then OverBitmap.Dormant;
  Paint;
end;

procedure TWMImageButton.SetEnableBitmap(value: TPicture);
begin
	FEnableBitmap.Assign(value);
//  if not FEnableBitmap.Empty then FEnableBitmap.Dormant;
end;

procedure TWMImageButton.SetDisableBitmap(value: TPicture);
begin
	FDisableBitmap.Assign(value);
//  if not FDisableBitmap.Empty then FDisableBitmap.Dormant;
end;

procedure TWMImageButton.SetDownBitmap(value: TPicture);
begin
  FDownBitmap.Assign(value);
//  if not FDownBitmap.Empty then  FDownBitmap.Dormant;
end;

procedure TWMImageButton.SetOverBitmap(value: TPicture);
begin
  FOverBitmap.Assign(value);
//  if not FOverBitmap.Empty then FOverBitmap.Dormant;
end;

procedure TWMImageButton.SetEnableTextColor(Value: TColor);
begin
  if (FEnableTextColor <> Value) then
  begin
    FEnableTextColor := Value;
    if (ShowCaption) then
      Invalidate;
  end;
end;

procedure TWMImageButton.SetDisableTextColor(Value: TColor);
begin
  if (FDisableTextColor <> Value) then
  begin
    FDisableTextColor := Value;
    if (ShowCaption) then
      Invalidate;
  end;
end;

procedure TWMImageButton.SetOverTextColor(Value: TColor);
begin
  if (FOverTextColor <> Value) then
  begin
    FOverTextColor := Value;
    if (ShowCaption) then
      Invalidate;
  end;
end;

procedure TWMImageButton.SetDownTextColor(Value: TColor);
begin
  if (FDownTextColor <> Value) then
  begin
    FDownTextColor := Value;
    if (ShowCaption) then
      Invalidate;
  end;
end;

procedure TWMImageButton.SetAllowAllUp(Value: Boolean);
begin
  if (FAllowAllUp <> Value) then
  begin
    FAllowAllUp := Value;
    UpdateExclusive;
  end;
end;

procedure TWMImageButton.SetDown(Value: Boolean);
begin
  if (FGroupIndex = 0) then Value := False;
  if (Value <> FDown) then
  begin
    if ((FDown) and (not FAllowAllUp)) then Exit;
    FDown := Value;
    Pushed := Value;
{    if Value then
    begin
      Overed := True;
    end
    else
    begin
      Pushed := False;
    end; }
    if (Value) then UpdateExclusive;
  end;
end;

procedure TWMImageButton.SetPushed(Value: Boolean);
begin
  if (FPushed <> Value) then
  begin
    FPushed := Value;
    Invalidate;
  end;
end;

procedure TWMImageButton.SetOvered(Value: Boolean);
begin
  if (FOvered <> Value) then
  begin
    FOvered := Value;
    Invalidate;
  end;
end;

procedure TWMImageButton.SetGroupIndex(Value: Integer);
begin
  if (FGroupIndex <> Value) then
  begin
    FGroupIndex := Value;
    UpdateExclusive;
  end;
end;

procedure TWMImageButton.SetShowCaption(Value: Boolean);
begin
  if (FShowCaption <> Value) then
  begin
    FShowCaption := Value;
    Invalidate;
  end;
end;

procedure TWMImageButton.SetFocusedRectColor(Value: TColor);
begin
  if (FFocusedRectColor <> Value) then
  begin
    FFocusedRectColor := Value;
    Invalidate;
  end;
end;

procedure TWMImageButton.SetFocusedRectVisible(Value: Boolean);
begin
  if (FFocusedRectVisible <> Value) then
  begin
    FFocusedRectVisible := Value;
    Invalidate;
  end;
end;

procedure TWMImageButton.SetDefault(Value: Boolean);
var
  Form: TCustomForm;
begin
  FDefault := Value;
  if (HandleAllocated) then
  begin
    Form := GetParentForm(Self);
    if (Form <> nil) then
      Form.Perform(CM_FOCUSCHANGED, 0, LPARAM(Form.ActiveControl));
  end;
end;

procedure TWMImageButton.UpdateTracking;
var
  P: TPoint;
begin
  if (Enabled) then
  begin
    GetCursorPos(P);
    FMouseInControl := not (FindDragTarget(P, True) = Self);
    if (FMouseInControl) then
      Perform(CM_MOUSELEAVE, 0, 0)
    else
      Perform(CM_MOUSEENTER, 0, 0);
  end;
end;

procedure TWMImageButton.WMLButtonDblClk(var Message: TWMLButtonDblClk);
begin
  inherited;
  if (FDown) then DblClick;
end;

procedure TWMImageButton.CMMouseEnter(var Msg: TMessage);
begin
  if (csDesigning in ComponentState) then exit;

//  if FDragging then exit;
  if (FClicked) then exit;

  FMouseInControl := True;
  Overed := True;
end;

procedure TWMImageButton.CMMouseLeave(var Msg: TMessage);
begin
  inherited;
  if (csDesigning in ComponentState) then exit;

//  if FDragging then exit;
  if (FClicked) then exit;

  FMouseInControl := False;
  Overed := False;
end;

procedure TWMImageButton.CMButtonPressed(var Message: TMessage);
var
  Sender: TWMImageButton;
begin
  if (Message.WParam = WPARAM(FGroupIndex)) then
  begin
    if (TControl(Message.LParam) <> Self) then
    begin
      Sender := TWMImageButton(Message.LParam);
      if (Sender.Down and FDown) then
      begin
        FDown := False;
        FPushed := False;
        if (Action is TCustomAction) then
          TCustomAction(Action).Checked := False;
        Invalidate;
      end;
      FAllowAllUp := Sender.AllowAllUp;
    end;
  end;
end;

procedure TWMImageButton.ActionChange(Sender: TObject; CheckDefaults: Boolean);
var
  Link: TWMImageButtonActionLink;
begin
  inherited ActionChange(Sender, CheckDefaults);
  if (Sender is TCustomAction) then
    with TCustomAction(Sender) do
    begin
      Link := TWMImageButtonActionLink(ActionLink);
      if (CheckDefaults) or (Self.GroupIndex = 0) then
        Self.GroupIndex := GroupIndex;
    end;
end;

function TWMImageButton.GetActionLinkClass: TControlActionLinkClass;
begin
  Result := TWMImageButtonActionLink;
end;

procedure TWMImageButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);

  if (Button = mbLeft) {and not (ssDouble in Shift) }and (Enabled) then
  begin
    if not FDown then
    begin
      Pushed := True;
    end;
    FDragging := True;
  end;
end;

procedure TWMImageButton.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);

  if (FDragging) then
  begin
//    if (GroupIndex <> 0) and (Down) then exit;

    if (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y <= ClientHeight) then
    begin
      if (FDown) then Overed := True else Pushed := True;
//      Pushed := True;
//      Overed := True;
    end
    else
    begin
      if (FDown) then Overed := True else Pushed := False;
//      Overed := False;
//      Pushed := False;
    end;
  end
  else if (not FMouseInControl) then
    UpdateTracking;
//  else if (ssLeft in Shift) and Pushed and not Down then
//    Pushed := False;
end;

procedure TWMImageButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  DoClick: Boolean;
begin
  inherited MouseUp(Button, Shift, X, Y);

  if (FDragging) then
  begin
    FDragging := False;
    DoClick := (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y <= ClientHeight);
    if (FGroupIndex = 0) then
    begin
      { Redraw face in-case mouse is captured }
      Pushed := False;
      FMouseInControl := False;
    end
    else
      if (DoClick) then
      begin
        SetDown(not FDown);
        if (FDown) then Invalidate;
      end
      else
      begin
        if (FDown) then Overed := True;
        Invalidate;
      end;
    if (DoClick) then Click;
    UpdateTracking;
  end;
end;

function TWMImageButton.CanAutoSize(var NewWidth, NewHeight: Integer): Boolean;
begin
  Result := True;
  if (not (csDesigning in ComponentState) or (Picture.Width > 0)) and
    (Picture.Height > 0) then
  begin
    if (Align in [alNone, alLeft, alRight]) then
      NewWidth := Picture.Width;
    if (Align in [alNone, alTop, alBottom]) then
      NewHeight := Picture.Height;
  end;
end;

{ TWMImageSpeedButtonActionLink }

procedure TWMImageSpeedButtonActionLink.AssignClient(AClient: TObject);
begin
//  ShowMessage('AssignClient');
  inherited AssignClient(AClient);
  FClient := AClient as TWMImageSpeedButton;
end;

constructor TWMImageSpeedButtonActionLink.Create(AClient: TObject);
begin
  inherited Create(AClient);
end;

function TWMImageSpeedButtonActionLink.IsCaptionLinked: Boolean;
begin
  Result := inherited IsCaptionLinked and
    (FClient.Caption = TCustomAction(Action).Caption);
end;

function TWMImageSpeedButtonActionLink.IsCheckedLinked: Boolean;
begin
  Result := inherited IsCheckedLinked and (FClient.GroupIndex <> 0) and
    FClient.AllowAllUp and (FClient.Down = TCustomAction(Action).Checked);
end;

function TWMImageSpeedButtonActionLink.IsGroupIndexLinked: Boolean;
begin
  Result := inherited IsGroupIndexLinked and (FClient is TWMImageSpeedButton) and
    (TWMImageSpeedButton(FClient).GroupIndex = TCustomAction(Action).GroupIndex);
end;

procedure TWMImageSpeedButtonActionLink.SetCaption(const Value: string);
begin
  if IsCaptionLinked then FClient.Caption := Value;
end;

procedure TWMImageSpeedButtonActionLink.SetChecked(Value: Boolean);
begin
  if IsCheckedLinked then TWMImageSpeedButton(FClient).Down := Value;
end;

procedure TWMImageSpeedButtonActionLink.SetGroupIndex(Value: Integer);
begin
  if IsGroupIndexLinked then TWMImageSpeedButton(FClient).GroupIndex := Value;
end;

{ TWMImageSpeedButton }

//var
//  This: TWMImageSpeedButton;
//  function KeyboardHookProc(Code: Integer; WordParam: Word; LongParam: LongInt): LongInt; stdcall;

//function KeyboardHookProc(Code: Integer; WordParam: Word; LongParam: LongInt): LongInt;
//begin
//  if (GetCaptureControl = This) then
//    SetCaptureControl(nil);
//{  case WordParam of
//    VK_SPACE: ShowMessage('1');
//  end; }
//  Result := 0;
//end;

constructor TWMImageSpeedButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
//  This := Self;

  {Set the keyboard hook so we can intercept keyboard input}
//  FKeyboardHook := SetWindowsHookEx(WH_KEYBOARD,
//                      {callback —>} @KeyboardHookProc,
//                                    HInstance,
//                                    GetCurrentThreadId());

//  ControlStyle :=  ControlStyle + [csMenuEvents, csReplicatable, csOpaque];
  ControlStyle := [csCaptureMouse, csDoubleClicks, csReplicatable, csOpaque];

  FPicture := TPicture.Create;
  FPicture.OnChange := PictureChanged;
  FEnableBitmap := TPicture.Create;
  FEnableBitmap.OnChange := EnableBitmapChanged;
  FDisableBitmap := TPicture.Create;
  FDisableBitmap.OnChange := DisableBitmapChanged;
  FDownBitmap := TPicture.Create;
  FDownBitmap.OnChange := DownBitmapChanged;
  FOverBitmap := TPicture.Create;
  FOverBitmap.OnChange := OverBitmapChanged;
  FOvered := False;
  FDown := False;
  FPushed := False;
//  FAllowAllUp := False;
//  FPicture.Assign(FEnableBitmap);

  FEnableTextColor := clWhite;
  FDisableTextColor := clGray;
  FDownTextColor := clWhite;
  FOverTextColor := clSkyBlue;

  FClicked := False;

  Width := 50;
  Height := 40;

  Inc(ButtonCount);
end;

destructor TWMImageSpeedButton.Destroy;
begin
  Dec(ButtonCount);

  FOverBitmap.Free;
  FDownBitmap.Free;
  FDisableBitmap.Free;
  FEnableBitmap.Free;
  FPicture.Free;
  inherited Destroy;
end;

procedure TWMImageSpeedButton.Click;
begin
  FClicked := True;
  try
{    if (GroupIndex <> 0) then
    begin
      Down := not Down;
    end; }

    try
      inherited Click;
    except
{      if (GroupIndex = 0) then
      begin
        Pushed := False;
        FDragging := False;
      end
      else if FDragging then
      begin
        FDragging := False;
        UpdateTracking;
      end;
      raise; }
    end;
  finally
    FClicked := False;
  end;
end;

function TWMImageSpeedButton.GetPalette: HPALETTE;
begin
  Result := 0;
  if FPicture.Graphic <> nil then Result := FPicture.Graphic.Palette;
end;

function TWMImageSpeedButton.DestRect: TRect;
var
  w, h, cw, ch: Integer;
  xyaspect: Double;
begin
  w := Picture.Width;
  h := Picture.Height;
  cw := ClientWidth;
  ch := ClientHeight;
  if Stretch or (Proportional and ((w > cw) or (h > ch))) then
  begin
	if Proportional and (w > 0) and (h > 0) then
	begin
      xyaspect := w / h;
      if w > h then
      begin
        w := cw;
        h := Trunc(cw / xyaspect);
        if h > ch then  // woops, too big
        begin
          h := ch;
          w := Trunc(ch * xyaspect);
        end;
      end
      else
      begin
        h := ch;
        w := Trunc(ch * xyaspect);
        if w > cw then  // woops, too big
        begin
          w := cw;
          h := Trunc(cw / xyaspect);
        end;
      end;
    end
    else
    begin
      w := cw;
      h := ch;
    end;
  end;

  with Result do
  begin
    Left := 0;
    Top := 0;
    Right := w;
    Bottom := h;
  end;

  if Center then
	OffsetRect(Result, (cw - w) div 2, (ch - h) div 2);
end;

procedure TWMImageSpeedButton.Paint;
var
  Save: Boolean;
  R: TRect;
begin
  if not Enabled then
  begin
    FDragging := False;
  end;

  Save := FDrawing;
  FDrawing := True;
  try
    if not Enabled then Picture.Assign(DisableBitmap)
    else if Pushed then Picture.Assign(DownBitmap)
    else if Overed then Picture.Assign(OverBitmap)
    else Picture.Assign(EnableBitmap);

    with inherited Canvas do
    begin
      try
        Lock;
        StretchDraw(DestRect, Picture.Graphic);
        if csDesigning in ComponentState then
        begin
          Pen.Style := psDash;
          Brush.Style := bsClear;
          Rectangle(0, 0, Width, Height);
        end;

        if (ShowCaption) and (Caption <> '') then
        begin
          Font.Assign(Self.Font);
//          if not Enabled then Font.Color := clGray;

          if not Enabled then Font.Color := DisableTextColor
          else if Pushed then Font.Color := DownTextColor
          else if Overed then Font.Color := OverTextColor
          else Font.Color := EnableTextColor;

          R := ClientRect;
          InflateRect(R, -2, -2);
          if Pushed then
            OffsetRect(R, 1, 1);

          SetBkMode(Handle, Windows.TRANSPARENT);
          DrawTextEx(Handle, PChar(Caption), Length(Caption), R, DT_CENTER or DT_SINGLELINE or DT_VCENTER, nil);
        end;
      finally
        Unlock;
      end;
    end
  finally
	  FDrawing := Save;
  end;
end;

function TWMImageSpeedButton.DoPaletteChange: Boolean;
var
  ParentForm: TCustomForm;
  G: TGraphic;
begin
  Result := False;
  G := Picture.Graphic;
  if Visible and (not (csLoading in ComponentState)) and (G <> nil) and (G.PaletteModified) then
  begin
    if (G.Palette = 0) then G.PaletteModified := False
    else
    begin
      ParentForm := GetParentForm(Self);
      if Assigned(ParentForm) and ParentForm.Active and Parentform.HandleAllocated then
      begin
        if FDrawing then ParentForm.Perform(WM_QUERYNEWPALETTE, 0, 0)
        else PostMessage(ParentForm.Handle, WM_QUERYNEWPALETTE, 0, 0);
        Result := True;
        G.PaletteModified := False;
      end;
    end;
  end;
end;

function TWMImageSpeedButton.GetCanvas: TCanvas;
var
  Bitmap: TBitmap;
begin
  if Picture.Graphic = nil then
  begin
	Bitmap := TBitmap.Create;
	try
	  Bitmap.Width := Width;
	  Bitmap.Height := Height;
	  Picture.Graphic := Bitmap;
	finally
	  Bitmap.Free;
	end;
  end;
  if Picture.Graphic is TBitmap then
	Result := TBitmap(Picture.Graphic).Canvas
  else
	raise EInvalidOperation.Create(SImageCanvasNeedsBitmap);
end;

procedure TWMImageSpeedButton.SetAutoSize(Value: Boolean);
begin
  inherited;
  PictureChanged(Self);
end;

{procedure TWMImageSpeedButton.AllocBitmap;
begin
  if not Enabled then Picture.Assign(DisableBitmap)
  else if Pushed then Picture.Assign(DownBitmap)
  else if Overed then Picture.Assign(OverBitmap)
  else Picture.Assign(EnableBitmap);
end; }

procedure TWMImageSpeedButton.Loaded;
var
  Wnd: HWND;
begin
  inherited Loaded;
//  if not (csDesigning in ComponentState) and (FParentForm <> nil) then
//  begin
//    if FParentForm <> nil then
//    begin
//      Wnd := FParentForm.Handle;
//      FWndProcInstance := MakeObjectInstance(FormWndProc);
//      FDefProc := SetWindowLong(Wnd, GWL_WNDPROC, LongInt(FWndProcInstance));
//    end;
//  end;
end;

{procedure TWMImageSpeedButton.OwnerWndProc(var Message: TMessage);
begin
  with Message do
  begin
    if Msg = WM_SYSKEYDOWN then
    begin
      SetCaptureControl(nil);
      Overed := False;
//      FOldOwnerWndProc(Message);
//      exit;
    end;
//
//     Result := DefWindowProc(GetParentForm(Self).Handle, Msg, wParam, lParam);
    end;
  Message.Result := CallWindowProc(Pointer(FOldOwnerWndProc), GetParentForm(Self).Handle, Message.Msg, Message.WParam, Message.LParam);
end;  }

procedure TWMImageSpeedButton.UpdateExclusive;
var
  Msg: TMessage;
begin
  if (FGroupIndex <> 0) and (Parent <> nil) then
  begin
    Msg.Msg := CM_IMAGESPEEDBUTTONPRESSED;
    Msg.WParam := FGroupIndex;
    Msg.LParam := LPARAM(Self);
    Msg.Result := 0;
    Parent.Broadcast(Msg);
  end;
end;

procedure TWMImageSpeedButton.SetCenter(Value: Boolean);
begin
  if FCenter <> Value then
  begin
    FCenter := Value;
    PictureChanged(Self);
  end;
end;

procedure TWMImageSpeedButton.SetPicture(Value: TPicture);
begin
  FPicture.Assign(Value);
end;

procedure TWMImageSpeedButton.SetStretch(Value: Boolean);
begin
  if Value <> FStretch then
  begin
    FStretch := Value;
    PictureChanged(Self);
  end;
end;

procedure TWMImageSpeedButton.SetTransparent(Value: Boolean);
begin
  if Value <> FTransparent then
  begin
    FTransparent := Value;
    PictureChanged(Self);
  end;
end;

procedure TWMImageSpeedButton.SetProportional(Value: Boolean);
begin
  if FProportional <> Value then
  begin
    FProportional := Value;
    PictureChanged(Self);
  end;
end;

procedure TWMImageSpeedButton.PictureChanged(Sender: TObject);
var
  G: TGraphic;
  D: TRect;
begin
  if AutoSize and (Picture.Width > 0) and (Picture.Height > 0) then
	  SetBounds(Left, Top, Picture.Width, Picture.Height);
  G := Picture.Graphic;
  if G <> nil then
  begin
    if not ((G is TMetaFile) or (G is TIcon)) then
      G.Transparent := FTransparent;
    D := DestRect;
    if (not G.Transparent) and (D.Left <= 0) and (D.Top <= 0) and
       (D.Right >= Width) and (D.Bottom >= Height) then
      ControlStyle := ControlStyle + [csOpaque]
    else  // picture might not cover entire clientrect
      ControlStyle := ControlStyle - [csOpaque];
    if DoPaletteChange and FDrawing then Update;
  end
  else ControlStyle := ControlStyle - [csOpaque];
  if not FDrawing then Invalidate;
end;

procedure TWMImageSpeedButton.EnableBitmapChanged(Sender: TObject);
begin
//  AllocBitmap;
//  if not FEnableBitmap.Empty then FEnableBitmap.Dormant;
  Repaint;
end;

procedure TWMImageSpeedButton.DisableBitmapChanged(Sender: TObject);
begin
//  AllocBitmap;
//  if not FDisableBitmap.Empty then FDisableBitmap.Dormant;
  Repaint;
end;

procedure TWMImageSpeedButton.DownBitmapChanged(Sender: TObject);
begin
//  AllocBitmap;
//  if not FDownBitmap.Empty then DownBitmap.Dormant;
  Repaint;
end;

procedure TWMImageSpeedButton.OverBitmapChanged(Sender: TObject);
begin
//  AllocBitmap;
//  if not FOverBitmap.Empty then OverBitmap.Dormant;
  Repaint;
end;

procedure TWMImageSpeedButton.SetEnableBitmap(value: TPicture);
begin
	FEnableBitmap.Assign(value);
//  if not FEnableBitmap.Empty then FEnableBitmap.Dormant;
end;

procedure TWMImageSpeedButton.SetDisableBitmap(value: TPicture);
begin
	FDisableBitmap.Assign(value);
//  if not FDisableBitmap.Empty then FDisableBitmap.Dormant;
end;

procedure TWMImageSpeedButton.SetDownBitmap(value: TPicture);
begin
  FDownBitmap.Assign(value);
//  if not FDownBitmap.Empty then  FDownBitmap.Dormant;
end;

procedure TWMImageSpeedButton.SetOverBitmap(value: TPicture);
begin
  FOverBitmap.Assign(value);
//  if not FOverBitmap.Empty then FOverBitmap.Dormant;
end;

procedure TWMImageSpeedButton.SetEnableTextColor(Value: TColor);
begin
  if (FEnableTextColor <> Value) then
  begin
    FEnableTextColor := Value;
    if (ShowCaption) then
      RePaint;
  end;
end;

procedure TWMImageSpeedButton.SetDisableTextColor(Value: TColor);
begin
  if (FDisableTextColor <> Value) then
  begin
    FDisableTextColor := Value;
    if (ShowCaption) then
      RePaint;
  end;
end;

procedure TWMImageSpeedButton.SetOverTextColor(Value: TColor);
begin
  if (FOverTextColor <> Value) then
  begin
    FOverTextColor := Value;
    if (ShowCaption) then
      RePaint;
  end;
end;

procedure TWMImageSpeedButton.SetDownTextColor(Value: TColor);
begin
  if (FDownTextColor <> Value) then
  begin
    FDownTextColor := Value;
    if (ShowCaption) then
      RePaint;
  end;
end;

procedure TWMImageSpeedButton.SetAllowAllUp(Value: Boolean);
begin
  if FAllowAllUp <> Value then
  begin
    FAllowAllUp := Value;
    UpdateExclusive;
  end;
end;

procedure TWMImageSpeedButton.SetDown(Value: Boolean);
begin
  if FGroupIndex = 0 then Value := False;
  if Value <> FDown then
  begin
    if FDown and (not FAllowAllUp) then Exit;
    FDown := Value;
    Pushed := Value;
{    if Value then
    begin
      Overed := True;
    end
    else
    begin
      Pushed := False;
    end; }
    if Value then UpdateExclusive;
  end;
end;

procedure TWMImageSpeedButton.SetPushed(Value: Boolean);
begin
  if FPushed <> Value then
  begin
    FPushed := Value;
//    AllocBitmap;
    RePaint;
  end;
end;

procedure TWMImageSpeedButton.SetOvered(Value: Boolean);
begin
  if FOvered <> Value then
  begin
    FOvered := Value;
//    AllocBitmap;
    RePaint;
  end;
end;

procedure TWMImageSpeedButton.SetGroupIndex(Value: Integer);
begin
  if FGroupIndex <> Value then
  begin
    FGroupIndex := Value;
    UpdateExclusive;
  end;
end;

procedure TWMImageSpeedButton.SetShowCaption(Value: Boolean);
begin
  if FShowCaption <> Value then
  begin
    FShowCaption := Value;
    RePaint;
  end;
end;

procedure TWMImageSpeedButton.UpdateTracking;
var
  P: TPoint;
begin
  if Enabled then
  begin
    GetCursorPos(P);
    FMouseInControl := not (FindDragTarget(P, True) = Self);
    if FMouseInControl then
      Perform(CM_MOUSELEAVE, 0, 0)
    else
      Perform(CM_MOUSEENTER, 0, 0);
  end;
end;

procedure TWMImageSpeedButton.WMLButtonDblClk(var Message: TWMLButtonDblClk);
begin
  inherited;
  if FDown then DblClick;
end;

procedure TWMImageSpeedButton.CMMouseEnter(var Msg: TMessage);
begin
  inherited;
  if csDesigning in ComponentState then exit;

  if FClicked then exit;

  FMouseInControl := True;
  Overed := True;
end;

procedure TWMImageSpeedButton.CMMouseLeave(var Msg: TMessage);
begin
  inherited;
  if csDesigning in ComponentState then exit;

  if FClicked then exit;

  FMouseInControl := False;
  Overed := False;
end;

procedure TWMImageSpeedButton.CMButtonPressed(var Message: TMessage);
var
  Sender: TWMImageSpeedButton;
begin
  if Message.WParam = WPARAM(FGroupIndex) then
  begin
    if TControl(Message.LParam) <> Self then
    begin
      Sender := TWMImageSpeedButton(Message.LParam);
      if Sender.Down and FDown then
      begin
        FDown := False;
        FPushed := False;
        if (Action is TCustomAction) then
          TCustomAction(Action).Checked := False;
        Repaint;
      end;
      FAllowAllUp := Sender.AllowAllUp;
    end;
  end;
end;

procedure TWMImageSpeedButton.CMDialogChar(var Message: TCMDialogChar);
begin
  with Message do
    if IsAccel(CharCode, Caption) and Enabled and Visible and
      (Parent <> nil) and Parent.Showing then
    begin
      Click;
      Result := 1;
    end else
      inherited;
end;

procedure TWMImageSpeedButton.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  if not Enabled then
  begin
    FOvered := False;
    if (GroupIndex = 0) then FPushed := False;
  end;
  RePaint;
end;

procedure TWMImageSpeedButton.CMTextChanged(var Message: TMessage);
begin
  inherited;
  if ShowCaption then RePaint;
end;

procedure TWMImageSpeedButton.CMFontChanged(var Message: TMessage);
begin
  inherited;
  if ShowCaption then RePaint;
end;

procedure TWMImageSpeedButton.ActionChange(Sender: TObject; CheckDefaults: Boolean);
var
  Link: TWMImageSpeedButtonActionLink;
begin
//  ShowMessage('ActionChange');
  inherited ActionChange(Sender, CheckDefaults);
  if Sender is TCustomAction then
    with TCustomAction(Sender) do
    begin
      Link := TWMImageSpeedButtonActionLink(ActionLink);
      if CheckDefaults or (Self.GroupIndex = 0) then
        Self.GroupIndex := GroupIndex;
    end;
end;

function TWMImageSpeedButton.GetActionLinkClass: TControlActionLinkClass;
begin
//  ShowMessage('GetActionLinkClass');
  Result := TWMImageSpeedButtonActionLink;
end;

procedure TWMImageSpeedButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);

  if (Button = mbLeft) and Enabled then
  begin
    if not FDown then
    begin
      Pushed := True;
    end;
    FDragging := True;
  end;

//  if (Button = mbLeft) and Enabled and not Pushed then
//  begin
//    if not GetParentForm(Self).Active then GetParentForm(Self).BringToFront;
//
//    Pushed := True;
////    FCaptureControl := Self;
//  end;
end;

procedure TWMImageSpeedButton.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);

  if FDragging then
  begin
//    if (GroupIndex <> 0) and (Down) then exit;

    if (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y <= ClientHeight) then
    begin
      if FDown then Overed := True else Pushed := True;
//      Pushed := True;
//      Overed := True;
    end
    else
    begin
      if FDown then Overed := True else Pushed := False;
//      Overed := False;
//      Pushed := False;
    end;
//      if FDown then Overed := True else Pushed := True;
//    if NewState <> FState then
//    begin
//      FState := NewState;
//      Invalidate;
//    end;
  end
  else if not FMouseInControl then
    UpdateTracking;

//  if FPushed and (FPushStyle = psCheck) then exit;
{  if GetCaptureControl = nil then
  begin
    SetCaptureControl(Self);
    if not (ssLeft in Shift) then
      if (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y < ClientHeight) then
        Overed := True;
  end
  else if (GetCaptureControl = Self) and MouseCapture then
  begin
    if (ssLeft in Shift) and (FCaptureControl = Self) then
    begin
      if (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y < ClientHeight) then
      begin
        Pushed := True;
        Overed := True;
      end
      else
      begin
        SetCaptureControl(nil);
        Overed := False;
        Pushed := False;
      end;
    end
    else if (X < 0) or (X >= ClientWidth) or (Y < 0) or (Y >= ClientHeight) then
    begin
      SetCaptureControl(nil);
      Overed := False;
    end;
  end; }
end;

procedure TWMImageSpeedButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  DoClick: Boolean;
begin
  inherited MouseUp(Button, Shift, X, Y);

  if FDragging then
  begin
    FDragging := False;
    DoClick := (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y <= ClientHeight);
    if FGroupIndex = 0 then
    begin
      { Redraw face in-case mouse is captured }
      Pushed := False;
      FMouseInControl := False;
    end
    else
      if DoClick then
      begin
        SetDown(not FDown);
        if FDown then Repaint;
      end
      else
      begin
        if FDown then Overed := True;
        Repaint;
      end;
    if DoClick then Click;
    UpdateTracking;

    exit;

    FDragging := False;
    DoClick := (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y <= ClientHeight);
    if FGroupIndex = 0 then
    begin
      { Redraw face in-case mouse is captured }
      FMouseInControl := False;
      Pushed := False;
    end{
    else  if DoClick then
      begin
        Pushed := not Pushed;
//        SetDown(not FDown);
//        if FDown then Repaint;
      end};
{    if DoClick then
    begin
      Overed := False;
      Click;
    end; }
    UpdateTracking;
  end;
end;

function TWMImageSpeedButton.CanAutoSize(var NewWidth, NewHeight: Integer): Boolean;
begin
  Result := True;
  if not (csDesigning in ComponentState) or (Picture.Width > 0) and
    (Picture.Height > 0) then
  begin
    if Align in [alNone, alLeft, alRight] then
      NewWidth := Picture.Width;
    if Align in [alNone, alTop, alBottom] then
      NewHeight := Picture.Height;
  end;
end;

// TWMVolumeProgressBar
constructor TWMVolumeProgressBar.Create(AOwner: TComponent);
begin
  inherited;
  Width:= 8;
  Height:= 240;
  FMin:= 0;
  FMax:= 100;
  FStep:= 10;
  FPosition:= 0;
  ColorScheme:= csDesert;

  FOrientation := vpbVertical;

  FTimerEnabled := False;
  FInterval := 1000;
  FWindowHandle := AllocateHWnd(TimerWndProc);
  FHandle := AllocateHWnd(AudioCallBack);
end;

destructor TWMVolumeProgressBar.Destroy;
begin
  FTimerEnabled := False;
  UpdateTimer;
  FFilterGraph := nil;
  DeallocateHWnd(FWindowHandle);
  DeallocateHWnd(FHandle);
  FBasicAudio := nil;
  inherited Destroy;
end;

procedure TWMVolumeProgressBar.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if ((AComponent = FFilterGraph) and (Operation = opRemove)) then
    begin
      FBasicAudio := nil;
      FFilterGraph  := nil;
    end;
end;

procedure TWMVolumeProgressBar.Paint;
var
  ScrBmp: TBitmap;
begin
  ScrBmp := TBitmap.Create;
  ScrBmp.Width := ClientWidth;
  ScrBmp.Height := ClientHeight;

  GradientFillRect(ScrBmp.Canvas,
                   Rect(1, 1, ScrBmp.Width - 1, ScrBmp.Height - 1),
                   FBackColorFace, FBackColorGrad);
  case FOrientation of
    vpbHrizontal:
      begin
        GradientFillRect(ScrBmp.Canvas,
                         Rect(0, 0, Round((ScrBmp.Width - 2) * FPosition / abs(FMax - FMin)), ScrBmp.Height),
                         FForeColorFace, FForeColorGrad);

{        ScrBmp.Canvas.Pen.Color:= ScrBmp.Canvas.Pixels[1, 1];
        ScrBmp.Canvas.MoveTo(1, 1);
        ScrBmp.Canvas.LineTo(1, Height);
        ScrBmp.Canvas.Pen.Color:= ScrBmp.Canvas.Pixels[2, Height-2];
        ScrBmp.Canvas.MoveTo(Round((ScrBmp.Width-2) * FPosition / abs(FMax-FMin)), 1);
        ScrBmp.Canvas.LineTo(Round((ScrBmp.Width-2) * FPosition / abs(FMax-FMin)), Height); }
      end;
    vpbVertical:
      begin
        GradientFillRect(ScrBmp.Canvas,
                         Rect(0, ScrBmp.Height - (Round((ScrBmp.Height) * FPosition / abs(FMax - FMin))), ScrBmp.Width, ScrBmp.Height),
                         FForeColorFace, FForeColorGrad);

{        ScrBmp.Canvas.Pen.Color:= ScrBmp.Canvas.Pixels[1, 1];
        ScrBmp.Canvas.MoveTo(1, 1);
        ScrBmp.Canvas.LineTo(1, Height);
        ScrBmp.Canvas.Pen.Color:= ScrBmp.Canvas.Pixels[2, Height-2];
        ScrBmp.Canvas.MoveTo(Round((ScrBmp.Width-2) * FPosition / abs(FMax-FMin)), 1);
        ScrBmp.Canvas.LineTo(Round((ScrBmp.Width-2) * FPosition / abs(FMax-FMin)), Height); }
      end;
  end;

  ScrBmp.Canvas.Pen.Color:= FColorBorder;
  ScrBmp.Canvas.Brush.Style:= bsClear;
  ScrBmp.Canvas.Rectangle(0, 0, ScrBmp.Width, ScrBmp.Height);
  Canvas.Draw(0, 0, ScrBmp);
  ScrBmp.Free;
end;

procedure TWMVolumeProgressBar.SeTColors(Index: Integer; Value: TColor);
begin
  case Index of
    0: FColorBorder:= Value;
    10: FBackColorFace:= Value;
    11: FBackColorGrad:= Value;
    20: FForeColorFace:= Value;
    21: FForeColorGrad:= Value;
  end;
  FColorcheme:= csCustom;
  Invalidate;
end;

procedure TWMVolumeProgressBar.StepIt;
begin
  Inc(FPosition, FStep);
  Repaint;
end;

procedure TWMVolumeProgressBar.SetPosition(Value: Integer);
begin
  if Value < 0 then Exit;
  FPosition:= Value;
  Repaint;
end;

procedure TWMVolumeProgressBar.SetMin(Value: Integer);
begin
  if Value > FMax then Exit;
  FMin:= Value;
  Repaint;
end;

procedure TWMVolumeProgressBar.SetMax(Value: Integer);
begin
  if Value < FMin then Exit;
  FMax:= Value;
  Repaint;
end;

procedure TWMVolumeProgressBar.SetStep(Value: Integer);
begin
  FStep:= Value;
  Repaint;
end;

procedure TWMVolumeProgressBar.SeTColorScheme(Value: TColorScheme);
begin
  FColorcheme:= Value;
  case FColorcheme of
    csDesert: begin
                FColorBorder:= $00005680;
                FBackColorFace:= $00C6ECFF;
                FBackColorGrad:= clWhite;
                FForeColorFace:= $009BDEFF;
                FForeColorGrad:= $00007BB7;
              end;
    csGrass:  begin
                FColorBorder:= $00156F37;
                FBackColorFace:= $00CBF5DC;
                FBackColorGrad:= clWhite;
                FForeColorFace:= $00C9F5DB;
                FForeColorGrad:= $0028C162;
              end;
    csRose:   begin
                FColorBorder:= $0000009D;
                FBackColorFace:= $00D7D7FF;
                FBackColorGrad:= clWhite;
                FForeColorFace:= $00E8E8FF;
                FForeColorGrad:= $008080FF;
              end;
    csSilver: begin
                FColorBorder:= $006B6B6B;
                FBackColorFace:= $00E0E0E0;
                FBackColorGrad:= clWhite;
                FForeColorFace:= $00F0F0F0;
                FForeColorGrad:= $00ADADAD;
              end;
    csSky:    begin
                FColorBorder:= $00B35900;
                FBackColorFace:= $00FFEAD5;
                FBackColorGrad:= clWhite;
                FForeColorFace:= $00FFEEDD;
                FForeColorGrad:= $00FFAE5E;
              end;
    csSun:    begin
                FColorBorder:= $00006464;
                FBackColorFace:= $00CEFFFF;
                FBackColorGrad:= clWhite;
                FForeColorFace:= $00DFFFFF;
                FForeColorGrad:= $0005BCDC;
              end;
  end;
  Invalidate;
end;

procedure TWMVolumeProgressBar.SetOrientation(Value: TVolumeProgressBarOrientation);
var
  AWidth: Integer;
  AHeight: Integer;
begin
  if Value = FOrientation then exit;
  FOrientation := Value;

  AWidth := Width;
  AHeight := Height;
  Width := AHeight;
  Height := AWidth;

  Invalidate;
end;

procedure TWMVolumeProgressBar.SetTimerEnabled(Value: Boolean);
begin
  if Value <> FTimerEnabled then
  begin
    FTimerEnabled := Value;
    UpdateTimer;
  end;
end;

procedure TWMVolumeProgressBar.SetInterval(Value: Cardinal);
begin
  if Value <> FInterval then
  begin
    FInterval := Value;
    UpdateTimer;
  end;
end;

procedure TWMVolumeProgressBar.SetOnTimer(Value: TVolumeProgressBarTimerEvent);
begin
  FOnTimer := Value;
  UpdateTimer;
end;

procedure TWMVolumeProgressBar.SetFilterGraph(AFilterGraph: TWMFilterGraph);
begin
  if AFilterGraph = FFilterGraph then exit;
  if FFilterGraph <> nil then FFilterGraph.RemoveControlEvent(Self);
  if AFilterGraph <> nil then AFilterGraph.AddControlEvent(Self);
  FFilterGraph := AFilterGraph;
end;

procedure TWMVolumeProgressBar.UpdateTimer;
begin
  KillTimer(FWindowHandle, 1);
  if (FInterval <> 0) and FTimerEnabled then
    if SetTimer(FWindowHandle, 1, FInterval, nil) = 0 then
      raise EOutOfResources.Create(SNoTimers);
end;

procedure TWMVolumeProgressBar.Timer;
var
  Volume: Integer;
begin
  if Assigned(FBasicAudio) then
  begin
    if Succeeded(FBasicAudio.get_Volume(Volume)) then
    begin
//      ShowMessage(IntToStr(Volume));
      FPosition := Round((Volume + 10000) / 10000 * (FMax - FMin));
      if Assigned(FOnTimer) then FOnTimer(Self, Volume + 10000);
    end;
  end;
end;

procedure TWMVolumeProgressBar.TimerWndProc(var Message: TMessage);
begin
  with Message do
    if Msg = WM_TIMER then
      try
        Timer;
      except
        Application.HandleException(Self);
      end
    else Result := DefWindowProc(FWindowHandle, Msg, wParam, lParam);
end;

procedure TWMVolumeProgressBar.GradientFillRect(Canvas: TCanvas; Rect: TRect;
                StarTColor, EndColor: TColor);
var
  Steps: Integer;
  StartR, StartG, StartB, EndR, EndG, EndB: Byte;
  CrrR, CrrG, CrrB: Double;
  IncR, IncG, incB: Double;
  I: Integer;
begin
  case FOrientation of
    vpbHrizontal: Steps := Rect.Right - Rect.Left;
    vpbVertical: Steps := Rect.Bottom - Rect.Top;
  end;

  StartR := GetRValue(StarTColor);  EndR := GetRValue(EndColor);
  StartG := GetGValue(StarTColor);  EndG := GetGValue(EndColor);
  StartB := GetBValue(StarTColor);  EndB := GetBValue(EndColor);

  try
    IncR := (EndR - StartR) / Steps;
  except
    IncR := 0;
  end;
  try
    IncG := (EndG - StartG) / Steps;
  except
    IncG := 0;
  end;
  try
    IncB := (EndB - StartB) / Steps;
  except
    IncB := 0;
  end;

  CrrR := StartR;
  CrrG := StartG;
  CrrB := StartB;

  for I := Steps downto 0 do
  begin
    Canvas.Pen.Color := RGB(Round(CrrR), Round(CrrG), Round(CrrB));
    case FOrientation of
      vpbHrizontal:
        begin
          Canvas.MoveTo(Rect.Right - I, Rect.Top);
          Canvas.LineTo(Rect.Right - I, Rect.Bottom);
        end;
      vpbVertical:
        begin
          Canvas.MoveTo(Rect.Left, Rect.Top + I);
          Canvas.LineTo(Rect.Right, Rect.Top + I);
        end;
    end;
    CrrR := CrrR + IncR;
    CrrG := CrrG + IncG;
    CrrB := CrrB + IncB;
  end;
end;

procedure TWMVolumeProgressBar.GraphControlEvent(Event: Longint; Param1, Param2: LONG_PTR);
begin
{  case Event of
    EC_PALETTE_CHANGED:
      begin
        if FVideoWindow <> nil then
        begin
          SetFullScreen(FFullScreen);
          FVideoWindow.put_Caption(name);
          FVideoWindow.put_MessageDrain(Handle);
        end;
      end;
    EC_VMR_RENDERDEVICE_Set:
      begin
        if (FVMROptions.FMode = vmrWindowed) then
        begin
          FVideoWindow.put_Caption(name);
          FVideoWindow.put_MessageDrain(Handle);
        end;
      end;
  end; }
end;

procedure TWMVolumeProgressBar.MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
begin
  case Event of
    mcePlay: TimerEnabled := Enabled;
    mcePause..mceStop: TimerEnabled := False;
    mceActive: case Param of
                 0: FBasicAudio := nil;
                 1: FFilterGraph.QueryInterface(IBasicAudio, FBasicAudio);
               end;
  end;
end;

procedure TWMVolumeProgressBar.AudioCallBack(var Message: TMessage);
var LP,RP:pointer;
    Size:Word;
begin
  with Message do
    case Msg of
  //    mm_wim_OPEN  : FRecorder.Active:=True;
  //    mm_wim_CLOSE : FRecorder.Active:=False;
      mm_wim_DATA  : ShowMessage('ok');
      else Result := DefWindowProc(FHandle, Msg, wParam, lParam);
    end;
end;

end.
