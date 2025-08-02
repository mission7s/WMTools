unit WMTools;

interface

uses
	Windows, Forms, SysUtils, ActiveX, DirectSound, Controls, Classes, Messages, Dialogs,
  Contnrs, Graphics, Consts, ExtCtrls, Math, SyncObjs,
  DirectShow9, Direct3D9, MMSystem, WMUtils, WMF9;

const
	WM_FGNOTIFY   = WM_APP + 1001;
	WM_FGINSTANCE = WM_USER + 1002;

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
  TVideoMode = (vmNormal, vmVMR);

  { Graph Mode to use with @link(TFilterGraph).}
  TFilterGraphMode = (fgmNormal, fgmCapture, fgmDVD);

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

  { Render device returned by then OnGraphVMRRenderDevice event. }
  TVMRRenderDevice = (
    rdOverlay = 1,
    rdVidMem  = 2,
    rdSysMem  = 4
  );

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
  ['{887F94DA-29E9-44C6-B48E-1FBF0FB59879}']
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
    procedure GraphControlEvent(Event, Param1, Param2: Integer);
    { Control Events. }
    procedure MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
  end;

type
  TOnMediaEvent = procedure(Sender: TComponent; Event, Param1, Param2: Integer) of object;

	TWMFilterGraph = class(TComponent)
  private
    FActive: Boolean;
    FAutoCreate: Boolean;
    FHandle: THandle; // Event handle
    FMode: TFilterGraphMode;

    // Builders
		FGraphBuilder: IGraphBuilder;
		FCaptureGraph: ICaptureGraphBuilder2;
    FDvdGraphBuilder: IDvdGraphBuilder;

//		FMediaControl: IMediaControl; // Play, Stop, Pause
//		FMediaSeeking: IMediaSeeking; // Set position
		FMediaEvent: IMediaEventEx; // Event handling
//		FVideoWindow: IVideoWindow; // Window positioning
//    FBasicVideo: IBasicVideo2; // Video source size
//    FBasicAudio: IBasicAudio; // Volume/Balance control

//    FVideoInputFilter: IBaseFilter;
//		FAudioInputFilter: IBaseFilter;

    FFilters: TInterfaceList;
    FGraphControlEvents: TInterfaceList;

    FOnMediaEvent: TOnMediaEvent;

    procedure HandleEvents;
    procedure WndProc(var Msg: TMessage);
    procedure SetActive(Value: Boolean);
    procedure SetFilterGraphMode(Value: TFilterGraphMode);

    function GetState: TGraphState;
    function GetVolume: integer;
    procedure SetVolume(Volume: Integer);
    function GetBalance: integer;
    procedure SetBalance(Balance: integer);
    function GetSeekCaps: TSeekingCaps;
    procedure SetRate(Rate: double);
    function GetRate: double;
    function GetDuration: integer;

//    procedure WMFGNotify(var message: TMessage); message WM_FGNOTIFY;

    procedure RemoveAllFilters;
    procedure AddAllFilters;
    procedure GraphControlEvents(Event, Param1, Param2: Integer);
    procedure MediaControlEvents(Event: TMediaControlEvent; Param: Integer = 0);
	protected
		procedure RemoveFilter(WMFilter: IWMFilter);
		procedure AddFilter(WMFilter: IWMFilter);
    procedure RemoveControlEvent(Event: IWMEvent);
    procedure AddControlEvent(Event: IWMEvent);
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
    procedure DisconnectFilters;
    { Disconnect and remove all filters from the filter graph excepting the custom components. }
    procedure ClearGraph;

    function RenderFile(FileName: WideString): HResult;
    function RenderFileEx(FileName: WideString): HResult;
    function RenderDVD(out Status: TAMDVDRenderStatus;
                       FileName: WideString = '';
                       Mode: Integer = AM_DVD_HWDEC_PREFER): HResult;

//		procedure FindVideoWindow;

    { Retrieve the total duration of a stream. }
    property Duration: Integer read GetDuration;
    { Retrieve/Set the rate. }
    property Rate: Double read GetRate write SetRate;
    { Retrieve the seeking capabilities. }
    property SeekCapabilities: TSeekingCaps read GetSeekCaps;
    { The volume balance. }
    property Balance: integer read GetBalance write SetBalance;
    { The volume. }
    property Volume: integer read GetVolume write SetVolume;
    { Current state of the filter graph. }
    property State: TGraphState read GetState;
    { TFilterGraph constructor. }

		property GraphBuilder: IGraphBuilder read FGraphBuilder;
//		property MediaControl: IMediaControl read FMediaControl;
//		property MediaSeeking: IMediaSeeking read FMediaSeeking;
		property MediaEvent: IMediaEventEx read FMediaEvent;
//		property VideoWindow: IVideoWindow read FVideoWindow;
//		property BasicVideo: IBasicVideo2 read FBasicVideo;
//		property BasicAudio: IBasicAudio read FBasicAudio;
//    property VideoInputFilter: IBaseFilter read FVideoInputFilter;
//    property AudioInputFilter: IBaseFilter read FAudioInputFilter;
//		property VideoScreen: TWMVideoScreen read FVideoScreen write FVideoScreen;
  published
    property Active: Boolean read FActive write SetActive default False;
    property AutoCreate: Boolean read FAutoCreate write FAutoCreate default False;
    property Mode: TFilterGraphMode read FMode write SetFilterGraphMode default fgmNormal;

    property OnMediaEvent: TOnMediaEvent read FOnMediaEvent write FOnMediaEvent;
	end;

// *****************************************************************************
//  TWMFilter
// *****************************************************************************

type
  { This component is an easy way to add a specific filter to a filter graph.
    You can retrieve an interface using the <b>as</b> operator whith D6 :)}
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

  TWMProfileMode = (pmSystem, pmCustom);

  TWMProfile = class(TPersistent)
  private
//    FWMASFWriter: TWMASFWriter;
    FWMASFComponent: TComponent;
    FMode: TWMProfileMode;
    FProfileSystem: TWMProfiles8;
    FProfileCustom: WideString;
    procedure SetMode(Value: TWMProfileMode);
    procedure SetProfileSystem(Value: TWMProfiles8);
    procedure SetProfileCustom(Value: WideString);
  public
    constructor Create;
    destructor Destroy; override;
  published
    property Mode: TWMProfileMode read FMode write SetMode;
    property ProfileSystem: TWMProfiles8 read FProfileSystem write SetProfileSystem;
    property ProfileCustom: WideString read FProfileCustom write SetProfileCustom;
  end;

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
    procedure SetFilterGraph(Value: TWMFilterGraph);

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
  end;

type
  TOnTrimProgressEvent = procedure(Sender: TComponent; Percent: Integer) of object;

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
  TWMVideoScreen = class(TCustomControl, IWMFilter, IWMEvent)
  private
    FMode          : TVideoMode;
    FVMROptions    : TVMROptions;
    FFilter    : IBaseFilter;
    FVideoWindow   : IVideoWindow; // VMR Windowed & Normal
    FWindowLess    : IVMRWindowlessControl9; // VMR Windowsless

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
    procedure GraphControlEvent(Event, Param1, Param2: Integer);
    function GetName: string;
    function GetVideoHandle: THandle;
    procedure MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
    procedure SetTopMost(TopMost: Boolean);
    function GetVisible: Boolean;
    procedure SetVisible(Vis: Boolean);
  protected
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
    class function CheckVMR: Boolean;
    { Retrieve the current bitmap, only in WindowLess VMR Mode. }
    function VMRGetBitmap(Stream: TStream): Boolean;
    function CheckInputPinsConnected: Boolean;
    procedure SetAllocator(Allocator: TAbstractAllocatorClass; UserID: Cardinal);

    property Filter: IBaseFilter read GetFilter;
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

  TOnBuffer = procedure(Sender: TObject; SampleTime: Double; pBuffer: Pointer; BufferLen: Longint) of object;

  {@exclude}
  TWMSampleGrabber = class;

  { This class is designed make a snapshoot of Video or Audio Datas.
    WARNING: There is know problems with some DIVX movies, so use RGB32 Media Type
    instead of RBG24.}
  TWMSampleGrabber = class(TComponent, IWMFilter, ISampleGrabberCB)
  private
    FOnBuffer: TOnBuffer;
    FBaseFilter: IBaseFilter;
    FFilterGraph : TWMFilterGraph;
    FMediaType: TMediaType;
    BMPInfo : PBitmapInfo;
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
      This méthod disconnect the Input pin if connected.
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
    { This method read the current buffer from the Sample Grabber Filter and paint the bitmap.}
    function GetBitmap(Bitmap: TBitmap): boolean; overload;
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
type
  TMediaTimerEvent = procedure(Sender: TObject; CurrentPos, StopPos: Cardinal) of object;

  TWMTrackBar = class(TGraphicControl, IWMEvent)
  private
    FFilterGraph: TWMFilterGraph;
    FMediaSeeking: IMediaSeeking;
    FWindowHandle: HWND;
    FInterval: Cardinal;
    FOnTimer: TMediaTimerEvent;
    FEnabled: Boolean;
    FMouseDown: Boolean;

    FMin: Integer;
    FMax: Integer;
    FPosition: Integer;
    FOnChange: TNotifyEvent;
    FBarEnable: TBitmap;
    FBarDisable: TBitmap;
    FRail: TBitmap;

    procedure UpdateTimer;
    procedure SetTimerEnabled(Value: Boolean);
    procedure SetInterval(Value: Cardinal);
    procedure SetOnTimer(Value: TMediaTimerEvent);
    procedure SetFilterGraph(AFilterGraph: TWMFilterGraph);
    procedure GraphControlEvent(Event, Param1, Param2: integer);
    procedure MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
    procedure TimerWndProc(var Msg: TMessage);
    property TimerEnabled: Boolean read FEnabled write SetTimerEnabled;

    Procedure SetMin(Value: Integer);
    Procedure SetMax(Value: Integer);
    Procedure SetPosition(Value: Integer);
 protected
    { Protected declarations }
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y:Integer); override;
    procedure Timer; dynamic;

    procedure DrawTick; virtual;
    procedure Paint; override;
    procedure SetBarEnable(Value: TBitmap);
    procedure SetBarDisable(Value: TBitmap);
    procedure SetRail(Value: TBitmap);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property FilterGraph: TWMFilterGraph read FFilterGraph Write SetFilterGraph;
    property TimerInterval: Cardinal read FInterval write SetInterval default 1000;
    property OnTimer: TMediaTimerEvent read FOnTimer write SetOnTimer;
    property Color;

    property Min: Integer read FMin  write SetMin default 0;
    property Max: Integer read FMax  write SetMax default 10;
    property Position:Integer  read FPosition write SetPosition default 1;
    property OnChange:TNotifyEvent read FOnChange write FOnChange;
    property BarEnable: TBitmap read FBarEnable write SetBarEnable;
    property BarDisable: TBitmap read FBarDisable write SetBarDisable;
    property Rail: TBitmap read FRail write SetRail;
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
  TFillBufferEvent = function(Buffer: PChar; var Size: Integer): Boolean of object;

  TWMAudioIO = class;
  TWMAudioIn = class;
  TWMAudioOut = class;

  TCallBackAudioIn = class(TWinControl)
  private
    { Private declarations }
    FWMAudioIn: TWMAudioIn;
    procedure MMWimData(var Msg: TMessage); message MM_WIM_DATA;
    procedure MMWimOpen(var Msg: TMessage); message MM_WIM_OPEN;
    procedure MMWimClose(var Msg: TMessage); message MM_WIM_CLOSE;
  end;

  TCallBackAudioOut = class(TWinControl)
  private
    { Private declarations }
    FWMAudioOut: TWMAudioOut;
    procedure MMWomDone(var Msg: TMessage); message MM_WOM_DONE;
    procedure MMWomOpen(var Msg: TMessage); message MM_WOM_OPEN;
    procedure MMWomClose(var Msg: TMessage); message MM_WOM_CLOSE;
  end;

  TWMAudioIO = class(TComponent)
  private
    FBufferSize: Integer;
    FRequestedBufferSize: Integer;
    FNumBuffers: Integer;
    FPaused: Boolean;

    FWaveFmtEx: TWaveFormatEx;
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
    function GetFrameRate: Integer;
    function GetStereo: Boolean;

    procedure SetNumBuffers(Value: Integer);
    procedure SetBufferSize(Value: Integer);
    procedure SetFrameRate(Value: Integer);
    procedure SetStereo(Value: Boolean);
    procedure SetBits(Value: Word);

    procedure MakeWaveFmtConsistent;
  protected
    { Protected declarations }
    function InitWaveHeaders: Boolean;
    function AllocPCMBuffers: Boolean;
    procedure FreePCMBuffers;
    function AllocWaveHeaders: Boolean;
    procedure FreeWaveHeaders;
  public
    { Public declarations }
    Active: Boolean;
    FilledBuffers: Integer;
    QueuedBuffers: integer;
    ProcessedBuffers: Integer;

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure StopAtOnce; virtual;
    procedure StopGracefully; virtual;
  published
    { Published declarations }
    property BufferSize: Integer read FBufferSize write SetBufferSize default 8192;
    property NumBuffers: Integer read FNumBuffers write SetNumBuffers default 4;
    property FrameRate: Integer read GetFrameRate write SetFrameRate default 22055;
    property Stereo: Boolean read GetStereo write SetStereo default False;
    property Quantization: Word read FWaveFmtEx.wBitsPerSample write SetBits default 16;
    property WaveDevice: Cardinal read FWaveDevice write FWaveDevice default WAVE_MAPPER;
    property OnStart: TNotifyEvent read FOnOpen write FOnOpen;
    property OnStop: TNotifyEvent read FOnClose write FOnClose;
  end;

  TWMAudioIn = class(TWMAudioIO)
  private
    { Private declarations }
    FWaveDeviceOpen: Boolean;
    FCallBackAudioIn: TCallBackAudioIn;
    FOnBufferFilled: TFillBufferEvent;
    function QueueBuffer: Boolean;
    function ProcessBuffer(Buffer: lpstr; Size: Integer): Boolean;
    procedure CloseWaveDevice;
    function Setup: Boolean;
    function StartIt: Boolean;
  public
    { Public declarations }
    WaveHandle: HWaveIn; { Waveform output handle }
    function Start: Boolean;
    procedure StopAtOnce; override;
    procedure StopGracefully; override;
    function ElapsedTime: Real;
  published
    { Published declarations }
    property OnBufferFilled: TFillBufferEvent read FOnBufferFilled write FOnBufferFilled;
  end;

  TWMAudioOut = class(TWMAudioIO)
  private
    { Private declarations }
    FWaveDeviceOpen: Boolean;
    FCallBackAudioOut: TCallBackAudioOut;
    FOnFillBuffer: TFillBufferEvent;
    function QueueBuffer: Boolean;
    function ReadBuffer(Index, Size: Integer): Boolean; virtual;
    procedure SetPaused(Value: Boolean);
    procedure CloseWaveDevice; virtual;
    function Setup: Boolean; virtual;
    function StartIt: Boolean;
  public
    { Public declarations }
    WaveHandle: HWaveOut; { Waveform output handle }
    function Start: Boolean;
    procedure StopAtOnce; override;
    procedure StopGracefully; override;
    function ElapsedTime: Real;
  published
    { Published declarations }
    property Paused: Boolean read FPaused write SetPaused default False;
    property OnFillBuffer: TFillBufferEvent read FOnFillBuffer write FOnFillBuffer;
  end;

type
  TVUMeterStyle = (vusVertical, vusHorizontal);
  TVUMeterDirection = (vudRightDown, vudLeftUp);

  TWMVUMeter = class(TCustomControl)
  private
    { Private-Deklarationen }
    FBevelStyle: TPanelBevel;
    FBevelWidth: Byte;

    FGreens: Integer;
    FYellows: Integer;
    FReds: Integer;
    FGreensMax: Integer;
    FYellowMax: Integer;
    FRedMax: Integer;

    FColor: array [1..3, False..True] of TColor;

    FShowJustOne: Boolean;
    FSepWidth: Integer;
    FSepColor: TColor;
    FStyle: TVUMeterStyle;
    FDirection: TVUMeterDirection;
    FPosition: Integer;
    FBmp: TBitmap;

    FLevels: Variant;
    FCurrent: Integer;

    FPeakValue: Single;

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

    procedure SetShowJustOne(Value: Boolean);
    procedure SetSepWidth(Value: Integer);
    procedure SetSepColor(Value: TColor);
    procedure SetStyle(Value: TVUMeterStyle);
    procedure SetDirection(Value: TVUMeterDirection);
    procedure SetPosition(Value: Integer);

    procedure SetLevels;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected-Deklarationen }
    procedure Paint; override;
    function KompX(X: Integer): Integer;
    function KompY(Y: Integer): Integer;
    function GetLPos(Value: Integer): Integer;
  public
    { Public-Deklarationen }
    constructor Create(AOwner : Tcomponent); override;
    destructor Destroy; override;

    procedure SetValue(Value: Single);

    property PeakValue: Single read FPeakValue;
  published
    { Published-Deklarationen }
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

    property ShowJustOne: Boolean read FShowJustOne write SetShowJustOne;
    property SepWidth: Integer read FSepWidth write SetSepWidth;
    property SepColor: TColor read FSepColor write SetSepColor;
    property Style: TVUMeterStyle read FStyle write SetStyle;
    property Direction: TVUMeterDirection read FDirection write SetDirection;
    property Position: Integer read FPosition write SetPosition;
  end;

type
  TPushStyle = (psButton, psCheck);
  TWMImageButton = class(TGraphicControl)
  private
    FPicture: TPicture;
    FEnableBitmap, FDisableBitmap, FDownBitmap, FFocusBitmap: TBitmap;
//    FAutoSize: Boolean;
    FStretch: Boolean;
    FCenter: Boolean;
    FTransparent: Boolean;
    FDrawing: Boolean;
    FAllowAllUp: Boolean;
    FDown: Boolean;
    FGroupIndex:integer;
    FOnEnter, FOnExit: TNotifyEvent;
    FPushed: Boolean;
    FFocused: Boolean;
    FOwnerDown: Boolean;
    FPushStyle: TPushStyle;
    FOnClick: TNotifyEvent;
    FProportional: Boolean;
    FCaptureControl: TControl;
    function GetCanvas: TCanvas;
    function GetDown: Boolean;
    procedure PictureChanged(Sender: TObject);
    procedure EnableBitmapChanged(Sender: TObject);
    procedure DownBitmapChanged(Sender: TObject);
    procedure FocusBitmapChanged(Sender: TObject);
    procedure DisableBitmapChanged(Sender: TObject);
    procedure SetCenter(Value: Boolean);
    procedure SetPicture(Value: TPicture);
    procedure SetEnableBitmap(Value: TBitmap);
    procedure SetDisableBitmap(Value: TBitmap);
    procedure SetFocusBitmap(Value: TBitmap);
    procedure SetDownBitmap(Value: TBitmap);
    procedure SetStretch(Value: Boolean);
    procedure SetTransparent(Value: Boolean);
    procedure SetProportional(Value: Boolean);
    procedure SetAllowAllUp(Value: Boolean);
    procedure SetDown(Value: Boolean);
    procedure SetPushed(Value: Boolean);
    procedure SetGroupIndex(Value: Integer);
    procedure AllocGraphic;
//    procedure CMMouseEnter(var Msg: TMessage); message CM_MOUSEENTER;
//    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
  protected
    function DestRect: TRect;
    function DoPaletteChange: Boolean;
    function GetPalette: HPALETTE; override;
    procedure Paint; override;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure SetAutoSize(Value: Boolean); override;
    procedure SetEnabled(Value: Boolean); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Click; override;
    property Canvas: TCanvas read GetCanvas;
    property Focused: Boolean read FFocused;
  published
    property Action;
    property Align;
//    property AutoSize: Boolean read FAutoSize write SetAutoSize default False;
    property AutoSize;
    property Center: Boolean read FCenter write SetCenter default False;
    property DragCursor;
    property DragMode;
    property Enabled;
    property ParentShowHint;
    property EnableBitmap: TBitmap read FEnableBitmap write SetEnableBitmap;
    property DisableBitmap: TBitmap read FDisableBitmap write SetDisableBitmap;
    property DownBitmap: TBitmap read FDownBitmap write SetDownBitmap;
    property FocusBitmap: TBitmap read FFocusBitmap write SetFocusBitmap;
    property Picture: TPicture read FPicture write SetPicture;
    property PopupMenu;
    property Proportional: Boolean read FProportional write SetProportional default false;
    property ShowHint;
    property Stretch: Boolean read FStretch write SetStretch default False;
    property Transparent: Boolean read FTransparent write SetTransparent default False;
    property Visible;
    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property GroupIndex: Integer read FGroupIndex write SetGroupIndex stored True default 0;
    property AllowAllUp: Boolean read FAllowAllUp write SetAllowAllUp stored True default False;
    property Down: Boolean read GetDown write SetDown stored True default False;
    property PushStyle: TPushStyle read FPushStyle write FPushStyle default psButton;
    property Pushed: Boolean read FPushed write SetPushed;
    property OnEnter: TNotifyEvent read FOnEnter write FOnEnter;
    property OnExit: TNotifyEvent read FOnExit write FOnExit;
    property OnStartDrag;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
  end;

type
  TColorScheme = (csCustom, csDesert, csGrass, csSilver, csSky, csRose, csSun);
  TVolumeProgressBarOrientation = (vpbHrizontal, vpbVertical);
  TVolumeProgressBarTimerEvent = procedure(Sender: TObject; Volume: Cardinal) of object;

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
    procedure GraphControlEvent(Event, Param1, Param2: Integer);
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

uses Variants;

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
  FHandle := AllocateHWnd(Self.WndProc);
end;

destructor TWMFilterGraph.Destroy;
begin
  SetActive(False);
  DeallocateHWnd(FHandle);
	inherited Destroy;
end;

procedure TWMFilterGraph.Initialize;
begin
  CoInitializeEx(nil, COINIT_APARTMENTTHREADED);
  case FMode of
    fgmNormal:
      begin
        if Failed(CoCreateInstance(CLSID_FilterGraph, nil, CLSCTX_INPROC_SERVER,
                                   IID_IGraphBuilder, FGraphBuilder)) then
        begin
          FGraphBuilder := nil;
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
                                   IID_IGraphBuilder, FGraphBuilder)) then
        begin
          FGraphBuilder := nil;
          raise EAbort.Create('Initialize: Failed to create filter graph!');
        end;
        FCaptureGraph.SetFilterGraph(FGraphBuilder);
      end;
    fgmDVD:
      begin
        if Failed(CoCreateInstance(CLSID_DvdGraphBuilder, nil, CLSCTX_INPROC_SERVER,
                                   IID_IDvdGraphBuilder, FDvdGraphBuilder)) then
        begin
          FDvdGraphBuilder := nil;
          raise EAbort.Create('Initialize: Failed to create dvd filter graph!');
        end;
        FDvdGraphBuilder.GetFilterGraph(FGraphBuilder);
      end;
  end;
  AddAllFilters;

//	QueryInterface(IID_IMediaControl, FMediaControl);
//	QueryInterface(IID_IMediaSeeking, FMediaSeeking);
  if Succeeded(QueryInterface(IMediaEventEx, FMediaEvent)) then
  begin
    FMediaEvent.SetNotifyFlags(0);
  	FMediaEvent.SetNotifyWindow(FHandle, WM_FGNOTIFY, ULONG(FMediaEvent));//WM_FGINSTANCE);
  end;
//  QueryInterface(IID_IVideoWindow, FVideoWindow);
//  QueryInterface(IID_IBasicVideo2, FBasicVideo);
//  QueryInterface(IID_IBasicAudio, FBasicAudio);

  MediaControlEvents(mceActive, 1);
end;

procedure TWMFilterGraph.Uninitialize;
begin
  MediaControlEvents(mceActive, 0);
  RemoveAllFilters;

//  MediaControl.Stop;
  if FMediaEvent <> nil then
  begin
    FMediaEvent.SetNotifyFlags(AM_MEDIAEVENT_NONOTIFY); // disable events notification
    FMediaEvent := nil;
  end;

//  FBasicVideo := nil;
//  FBasicAudio := nil;
//  FVideoWindow := nil;
//  FMediaSeeking := nil;
//  FMediaControl := nil;
  FGraphBuilder := nil;
  FCaptureGraph := nil;
  FDvdGraphBuilder := nil;

	CoUninitialize();
end;

procedure TWMFilterGraph.Loaded;
begin
  if AutoCreate and (not (csDesigning in ComponentState)) then SetActive(True);
  inherited Loaded;
end;

procedure TWMFilterGraph.SetActive(Value: Boolean);
begin
  if FActive = Value then exit;
  FActive := Value;

  case Value of
    True: Initialize;
    False: UnInitialize;
  end;
end;

procedure TWMFilterGraph.WndProc(var Msg: TMessage);
begin
  with Msg do
    if Msg = WM_FGNOTIFY then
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
  Event, Param1, Param2: Integer;
begin
  if Assigned(FMediaEvent) then
  begin
    HR := FMediaEvent.GetEvent(Event, Param1, Param2, 0);
    while HR = S_OK do
    begin
      GraphControlEvents(Event, Param1, Param2);
      if Assigned(FOnMediaEvent) then FOnMediaEvent(Self, Event, Param1, Param2);
  		FMediaEvent.FreeEventParams(Event, Param1, Param2);
      HR := FMediaEvent.GetEvent(Event, Param1, Param2, 0);
    end;
  end;
end;

procedure TWMFilterGraph.SetFilterGraphMode(Value: TFilterGraphMode);
var
  PActive: Boolean;
begin
  if FMode = Value then exit;

  PActive := Active;
  Active := False;
  FMode := Value;
  Active := PActive;
end;

procedure TWMFilterGraph.RemoveFilter(WMFilter: IWMFilter);
begin
  FFilters.Remove(WMFilter);
  if Active then
  begin
    WMFilter.NotifyFilter(foRemoving);
    FGraphBuilder.RemoveFilter(WMFilter.GetFilter);
    WMFilter.NotifyFilter(foRemoved);
  end;
  if FFilters.Count = 0 then FreeAndNil(FFilters);

{	if Assigned(Filter) then
  begin
    if FFilters = nil then FFilters := TInterfaceList.Create;
    FFilters.Remove(Filter);

		if Assigned(FGraphBuilder) then FGraphBuilder.RemoveFilter(Filter);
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
    FGraphBuilder.AddFilter(WMFilter.GetFilter, PWideChar(FilterName));
    WMFilter.NotifyFilter(foAdded);
  end;
{
	if Assigned(Filter) then
  begin
    if FFilters = nil then FFilters := TInterfaceList.Create;
    FFilters.Add(Filter);

		if Assigned(FGraphBuilder) then FGraphBuilder.AddFilter(Filter, PWideChar(FilterName));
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
        FGraphBuilder.RemoveFilter(IWMFilter(FFilters.Items[I]).GetFilter);
        IWMFilter(FFilters.Items[I]).NotifyFilter(foRemoved);
      end;

{  if Active and (FFilters <> nil) then
    for I := 0 to FFilters.Count - 1 do
      begin
        FGraphBuilder.RemoveFilter(IBaseFilter(FFilters.Items[i]));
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
        FGraphBuilder.AddFilter(IWMFilter(FFilters.Items[I]).GetFilter, PWideChar(FilterName));
        IWMFilter(FFilters.Items[I]).NotifyFilter(foAdded);
      end;

{  if Active and (FFilters <> nil) then
    for I := 0 to FFilters.Count - 1 do
      begin
        FGraphBuilder.AddFilter(IBaseFilter(FFilters.Items[i]), nil);
      end; }
end;

{procedure TWMFilterGraph.WMFGNotify(var message: TMessage);
var
  Event: Integer;
  Param1: Integer;
  Param2: Integer;
begin
  if message.lParam <> WM_FGINSTANCE then exit;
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

{procedure TWMFilterGraph.FindVideoWindow;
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

  if Failed(Result) and FActive then
    case FMode of
      fgmNormal: Result := FGraphBuilder.QueryInterface(IID, Obj);
      fgmCapture:
        begin
          Result := FCaptureGraph.QueryInterface(IID, Obj);
          if Failed(Result) then Result := FGraphBuilder.QueryInterface(IID, Obj);
        end;
      fgmDVD:
        begin
          Result := FDvdGraphBuilder.QueryInterface(IID, Obj);
          if Failed(Result) then Result := FDvdGraphBuilder.GetDvdInterface(IID, Obj);
          if Failed(Result) then Result := FGraphBuilder.QueryInterface(IID, Obj);
        end;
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

procedure TWMFilterGraph.GraphControlEvents(Event, Param1, Param2: Integer);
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
	  Result := Succeeded(DSCheckError(MediaControl.Run));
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
	  Result := Succeeded(DSCheckError(MediaControl.Pause));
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
	  Result := Succeeded(DSCheckError(MediaControl.Stop));
    MediaControl := nil;
  end;
end;

procedure TWMFilterGraph.DisconnectFilters;
var
  FilterList: TFilterList;
  PinList: TPinList;
  BaseFilter: IBaseFilter;
  i, j: Integer;
begin
  if Assigned(FGraphBuilder) then
  begin
    FilterList:= TFilterList.Create(FGraphBuilder);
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
  i: Integer;
  FilterList: TFilterList;
begin
  if Assigned(FGraphBuilder) then
  begin
    Stop;
    DisconnectFilters;

    FilterList:= TFilterList.Create(FGraphBuilder);
    if Assigned(FFilters) then
      if FFilters.Count > 0 then
        for i := 0 to FFilters.count - 1 do
          FilterList.Remove(IWMFilter(FFilters.Items[i]).GetFilter);
    if FilterList.count > 0 then
    for i := 0 to FilterList.Count - 1 do
      FGraphBuilder.RemoveFilter(FilterList.Items[i]);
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
      State_Stopped : result := gsStopped;
      State_Paused  : result := gsPaused;
      State_Running : result := gsPlaying;
    end;
    MediaControl := nil;
  end;
end;

function TWMFilterGraph.GetVolume: integer;
var
  BasicAudio: IBasicAudio;
  AVolume: Integer;
begin
  Result := 0;
  if Succeeded(QueryInterface(IBasicAudio, BasicAudio)) then
  begin
    BasicAudio.get_Volume(AVolume);
    Result := AVolume + 10000;
    BasicAudio := nil;
  end;
end;

procedure TWMFilterGraph.SetVolume(Volume: Integer);
var
  BasicAudio: IBasicAudio;
begin
  if Succeeded(QueryInterface(IBasicAudio, BasicAudio)) then
  begin
    BasicAudio.put_Volume(Volume - 10000);
    BasicAudio := nil;
  end;
end;

function TWMFilterGraph.GetBalance: integer;
var
  BasicAudio: IBasicAudio;
begin
  if Succeeded(QueryInterface(IBasicAudio, BasicAudio)) then
  begin
    BasicAudio.get_Balance(result);
    BasicAudio := nil;
  end;
end;

procedure TWMFilterGraph.SetBalance(Balance: integer);
var
  BasicAudio: IBasicAudio;
begin
  if Succeeded(QueryInterface(IBasicAudio, BasicAudio)) then
  begin
    BasicAudio.put_Balance(Balance);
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
  if Assigned(FGraphBuilder) then
  begin
    MediaControlEvents(mceFileRendering);
    Result := DSCheckError(FGraphBuilder.RenderFile(PWideChar(FileName), nil));
    if Result = S_OK then MediaControlEvents(mceFileRendeRed);
  end
end;

function TWMFilterGraph.RenderFileEx(FileName: WideString): HResult;
var
  SourceFilter: IBaseFilter;
  PinList: TPinList;
  I: Integer;
begin
  Result := S_False;
  if Assigned(FGraphBuilder) then
  begin
    MediaControlEvents(mceFileRendering);
    DSCheckError(FGraphBuilder.AddSourceFilter(PWideChar(FileName), PWideChar(FileName), SourceFilter));
    PinList := TPinList.Create(SourceFilter);
    try
      for I := 0 to PinList.Count - 1 do
      begin
        DSCheckError(IFilterGraph2(FGraphBuilder).RenderEx(PinList.Items[i],
                     AM_RENDEREX_RENDERTOEXISTINGRENDERERS, nil));
      end;
    finally
      PinList.Free;
    end;
    if Result = S_OK then MediaControlEvents(mceFileRendeRed);
  end;
end;

function TWMFilterGraph.RenderDVD(out Status: TAMDVDRenderStatus;
                                  FileName: WideString = '';
                                  Mode: Integer = AM_DVD_HWDEC_PREFER): HResult;
begin
  Result := HResult(VFW_E_DVD_RENDERFAIL);
  if Assigned(FDvdGraphBuilder) then
  begin
    MediaControlEvents(mceDVDRendering, Mode);
    if FileName <> '' then
      Result := DSCheckError(FDvdGraphBuilder.RenderDvdVideoVolume(PWideChar(FileName), Mode, Status))
    else
      Result := DSCheckError(FDvdGraphBuilder.RenderDvdVideoVolume(nil, Mode, Status));
    if Result in [S_OK..S_False] then MediaControlEvents(mceDVDRendeRed, Mode);
  end;
end;

procedure TWMFilterGraph.SetRate(Rate: double);
var
  MediaSeeking: IMediaSeeking;
begin
  if Succeeded(QueryInterface(IMediaSeeking, MediaSeeking)) then
  begin
    MediaSeeking.SetRate(Rate);
    MediaSeeking := nil;
  end;
end;

function TWMFilterGraph.GetRate: double;
var
  MediaSeeking: IMediaSeeking;
begin
  if Succeeded(QueryInterface(IMediaSeeking, MediaSeeking)) then
  begin
    MediaSeeking.GetRate(result);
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
begin
  case Operation of
    foAdding: FFilter := BaseFilter.CreateFilter;
    foRemoving: if FFilter <> nil then FFilter.Stop;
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
  FProfile.Free;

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

procedure TWMASFWriter.SetFilterGraph(Value: TWMFilterGraph);
begin
  if Value = FFilterGraph then exit;
  if FFilterGraph <> nil then FFilterGraph.RemoveFilter(Self);
  if Value <> nil then Value.AddFilter(Self);
  FFilterGraph := Value;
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
  PinList: TPinList;
  ServiceProvider: IServiceProvider;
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
        if Assigned(AudioInput) then AudioInput.Disconnect;
        if Assigned(VideoInput) then VideoInput.Disconnect;
      end;
    foRemoved:
      begin
        WriterAdvanced2   := nil;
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
  LParam1, LParam2: LongInt;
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
    if (mode <> vmVMR) or (FilterGraph = nil) then exit;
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
    if (mode <> vmVMR) or (FilterGraph = nil) then exit;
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
    if (mode <> vmVMR) or (FilterGraph = nil) then exit;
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
        if Succeeded(FOwner.QueryInterface(IVMRAspectRatioControl9, AspectRatioControl)) then
        case Keep of
          True: AspectRatioControl.SetAspectRatioMode(VMR_ARMODE_LETTER_BOX);
          False: AspectRatioControl.SetAspectRatioMode(VMR_ARMODE_NONE);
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
                  //DSCheckError(FFilter.QueryInterface(IVMRWindowlessControl9, FWindowLess));
                  //DSCheckError(FWindowLess.SetVideoClippingWindow(Handle));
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
  if (AMode = vmVMR) and (not CheckVMR)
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
  VMRFilterConfig: IVMRFilterConfig9;
  VMRSurfaceAllocatorNotify: IVMRSurfaceAllocatorNotify9;
  VMRSurfaceAllocator: IVMRSurfaceAllocator9;
  MyPrefs: TVMRPreferences;
  APrefs: cardinal;
  i: Integer;
  CW: Word;
  hr: HResult;
  WMToolException: EWMToolException;

  procedure UpdatePreferences;
  begin
    // VMR9 preferences
    MyPrefs := FVMROptions.FPreferences - [vpForceMixer];
    DSCheckError(VMRFilterConfig.SetRenderingPrefs(PByte(@MyPrefs)^));
    APrefs := 0;
    DSCheckError(VMRFilterConfig.GetRenderingPrefs(APrefs));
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
          vmVMR:
            begin
              CW := Get8087CW;
              try
                CoCreateInstance(CLSID_VideoMixingRenderer9, nil, CLSCTX_INPROC, IID_IBaseFilter ,FFilter);
                FFilter.QueryInterface(IVMRFilterConfig9, VMRFilterConfig);
                case FVMROptions.Mode of
                vmrWindowed: DSCheckError(VMRFilterConfig.SetRenderingMode(VMR9Mode_Windowed));
                vmrWindowless: DSCheckError(VMRFilterConfig.SetRenderingMode(VMR9Mode_Windowless));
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

                    DSCheckError(VMRFilterConfig.SetRenderingMode(VMR9Mode_Renderless));
                    DSCheckError(FFilter.QueryInterface(IID_IVMRSurfaceAllocatorNotify9, VMRSurfaceAllocatorNotify));
                    DSCheckError(FCurrentAllocator.QueryInterface(IID_IVMRSurfaceAllocator9, VMRSurfaceAllocator));

                    VMRSurfaceAllocatorNotify.AdviseSurfaceAllocator(FRenderLessUserID, VMRSurfaceAllocator);
                    VMRSurfaceAllocator._AddRef; // manual increment;
                    VMRSurfaceAllocator.AdviseNotify(VMRSurfaceAllocatorNotify);
                  end;
                end;
                VMRFilterConfig := nil;
              finally
                Set8087CW(CW);
              end;
            end;
          vmNormal: CoCreateInstance(CLSID_VideoRenderer, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter ,FFilter);
        end;
      end;
    foAdded:
      begin
        case mode of
          vmVMR:
            begin
              if (FFilter <> nil) then
                if DSCheckError(FFilter.QueryInterface(IVMRFilterConfig9, VMRFilterConfig)) = S_OK then
                begin
                  if (FVMROptions.FStreams <> 4)
                    or (vpForceMixer in FVMROptions.FPreferences) then
                  begin
                    DSCheckError(VMRFilterConfig.SetNumberOfStreams(FVMROptions.FStreams));
                    DSCheckError(VMRFilterConfig.GetNumberOfStreams(FVMROptions.FStreams));
                  end;


                  case FVMROptions.Mode of
                    vmrWindowed   :
                      begin

                        DSCheckError(FFilter.QueryInterface(IVideoWindow, FVideoWindow));
                        UpdatePreferences;
                      end;
                    vmrWindowless :
                      begin

                        DSCheckError(FFilter.QueryInterface(IVMRWindowlessControl9, FWindowLess));
                        DSCheckError(FWindowLess.SetVideoClippingWindow(Handle));
                        UpdatePreferences;
                        Resize;
                      end;
                    vmrRenderless :
                      begin
                        //Assert(False, 'not yet imlemented.');
                        //DSCheckError(FFilter.QueryInterface(IVMRWindowlessControl9, FWindowLess));
                        //DSCheckError(FWindowLess.SetVideoClippingWindow(Handle));
                      end;

                  end;
                  VMRFilterConfig := nil;
                  VMROptions.SetKeepAspectRatio(VMROptions.FKeepAspectRatio);
                end;
            end;
          vmNormal: DSCheckError(FFilter.QueryInterface(IVideoWindow, FVideoWindow));
        end;
        FIsVideoWindow := True;
      end;
    foRemoving:
      if FFilter <> nil then
        begin
          // it's important to stop and disconnect the filter before removing the VMR filter.
          DSCheckError(FFilter.Stop);
          EnumPins := TPinList.Create(FFilter);
          if EnumPins.Count > 0 then
            for i := 0 to EnumPins.Count - 1 do
              DSCheckError(EnumPins.Items[i].Disconnect);
          EnumPins.Free;
          if (FCurrentAllocator <> nil) and (mode = vmVMR) and (VMROptions.Mode = vmrRenderless) then
          begin
            IUnKnown(FCurrentAllocator)._Release;
            FCurrentAllocator := nil;
          end;
        end;
    foRemoved :
      begin
        FVideoWindow     := nil;
        FWindowLess      := nil;
        FFilter      := nil;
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
          FVideoWindow.SetWindowPosition(Left,Top,Width,Height);
      end;
    vmVMR:
      case FVMROptions.Mode of
        vmrWindowed:
          begin
            if (FVideoWindow <> nil) and (not FullScreen) then
              FVideoWindow.SetWindowPosition(Left,Top,Width,Height);
          end;
        vmrWindowless:
          if FWindowLess <> nil then
          begin
            ARect := Rect(0,0, width, height);
            FWindowLess.SetVideoPosition(nil, @ARect);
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

class function TWMVideoScreen.CheckVMR: Boolean;
var
  AFilter: IBaseFilter;
  CW: Word;
begin
  CW := Get8087CW;
  try
  Result := (CoCreateInstance(CLSID_VideoMixingRenderer9, nil, CLSCTX_INPROC, IID_IBaseFilter ,AFilter) = S_OK);
  finally
    Set8087CW(CW);
    AFilter := nil;
  end;
end;

procedure TWMVideoScreen.SetFullScreen(Value: Boolean);
var
  StyleEX: LongWord;
begin
  if FVideoWindow <> nil then
    case Value of
      True:
        begin
          FVideoWindow.put_Owner(0);
          FVideoWindow.put_WindowStyle(FWindowStyle and not(WS_BORDER or WS_CAPTION or WS_THICKFRAME));
          StyleEX := FWindowStyleEx and not(WS_EX_CLIENTEDGE or WS_EX_STATICEDGE
            or WS_EX_WINDOWEDGE or WS_EX_DLGMODALFRAME);
          if FTopMost then StyleEX := StyleEX or WS_EX_TOPMOST;
          FVideoWindow.put_WindowStyleEx(StyleEX);
          FVideoWindow.SetWindowPosition(0, 0, Screen.Width, Screen.Height);
          FIsFullScreen := True;
        end;
      False:
        begin
          FVideoWindow.put_Owner(Parent.Handle);
          FVideoWindow.put_WindowStyle(FWindowStyle or WS_CHILD or WS_CLIPSIBLINGS);
          FVideoWindow.put_WindowStyleEx(FWindowStyleEx);
          FVideoWindow.SetWindowForeground(0);
          FVideoWindow.SetWindowPosition(Self.Left, Self.Top, Self.Width, Self.Height);
          FIsFullScreen := False;
        end;
    end;

  if FWindowLess <> nil then FIsFullScreen := False;

  FFullScreen := Value;
end;

function TWMVideoScreen.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  if IsEqualGUID(IID_IVMRWindowlessControl9, IID) and (FWindowLess <> nil) then
  begin
    Result := S_OK;
    IunKnown(Obj) := FWindowLess;
    exit;
  end;
  Result := inherited QueryInterface(IID, Obj);
  if Failed(Result) and Assigned(FFilter) then
    Result := FFilter.QueryInterface(IID, Obj);
end;

procedure TWMVideoScreen.GraphControlEvent(Event, Param1, Param2: Integer);
begin
  case Event of
    EC_PALETTE_CHANGED:
      begin
        if FVideoWindow <> nil then
        begin
          SetFullScreen(FFullScreen);
          FVideoWindow.put_Caption(Name);
          FVideoWindow.put_MessageDrain(Handle);
        end;
      end;
    EC_VMR_RENDERDEVICE_SET:
      begin
        if (FVMROptions.FMode = vmrWindowed) then
        begin
          FVideoWindow.put_Caption(Name);
          FVideoWindow.put_MessageDrain(Handle);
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
        DSCheckError(FFilter.QueryFilterInfo(FilterInfo));
        if not Assigned(FilterInfo.pGraph) then
        begin
          FilterList:= TFilterList.Create(FilterGraph.FGraphBuilder);
          if FilterList.Count > 0 then
            for i := 0 to FilterList.Count - 1 do
            begin
              FilterList.Items[i].GetClassID(GUID);
              if ISEqualGUID(GUID, CLSID_VideoRenderer) and (Mode = vmNormal) then
                begin
                  FFilter  := nil;
                  FVideoWindow := nil;
                  FWindowLess  := nil;
                  FFilter := FilterList.Items[i];
                  FFilter.QueryInterface(IVideoWindow, FVideoWindow);
                  Break;
                end;
            end;
        end;
      end;
//    mcePlay:
    mcePlay, mcePause:
      if FIsVideoWindow then
      begin
        case FMode of
          vmNormal:
            if FVideoWindow <> nil then
            begin
              SetFullScreen(FFullScreen);
              DSCheckError(FVideoWindow.put_Caption(Name));
              DSCheckError(FVideoWindow.put_MessageDrain(Handle));
            end;
          vmVMR: SetFullScreen(FFullScreen);
        end;
        FIsVideoWindow := False;
      end;
{    mceFileRendered, mceStreamRendered:
      case FMode of
        vmNormal:
          if FVideoWindow <> nil then
          begin
            SetFullScreen(FFullScreen);
            DSCheckError(FVideoWindow.put_Caption(Name));
            DSCheckError(FVideoWindow.put_MessageDrain(Handle));
          end;
        vmVMR: SetFullScreen(FFullScreen);
      end; }
  end;
end;

procedure TWMVideoScreen.WndProc(var Message: TMessage);
var
  A: Boolean;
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
  if FWindowLess <> nil then
  if Succeeded(FWindowLess.GetCurrentImage(PByte(image))) then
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
         if assigned(FOnBuffer) then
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
  new(BMPInfo);
end;

destructor TWMSampleGrabber.Destroy;
begin
  FilterGraph := nil;
  FMediaType.Free;
  Dispose(BMPInfo);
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

function TWMSampleGrabber.GetBitmap(Bitmap: TBitmap; Buffer: Pointer; BufferLen: Integer): boolean;
var
  hr         : HRESULT;
  BMIHeader  : TBitmapInfoHeader;
  AMediaType : TAMMediaType;
  buf        : pointer;
begin
  result := false;
  if ((Buffer = nil) or (BufferLen = 0)) then exit;
  if not assigned(Bitmap) then exit;
  hr := SampleGrabber.GetConnectedMediaType(AMediaType);
  if (hr <> S_OK) then exit;
  if IsEqualGUID(AMediaType.majortype, MEDIATYPE_Video) then
  begin
    case Amediatype.formattype.D1 of
      $05589F80: BMIHeader := PVideoInfoHeader(Amediatype.pbFormat)^.bmiHeader;
      $F72A76A0: BMIHeader := PVideoInfoHeader2(Amediatype.pbFormat)^.bmiHeader;
    end;
    FillChar(BMPInfo^, 44, 0);
    Move(bmiHeader, BMPInfo.bmiHeader, 40);
    bitmap.Handle := CreateDIBSection(0, BMPInfo^, DIB_RGB_COLORS, buf, 0, 0);
    if buf = nil then exit;
    Move(buffer^, buf^, BufferLen);
    result := true;
  end;
  FreeMediaType(@AMediaType);
end;

function TWMSampleGrabber.GetBitmap(Bitmap: TBitmap): boolean;
var
  hr         : HRESULT;
  BMIHeader  : TBitmapInfoHeader;
  BufferSize : longint;
  AMediaType : TAMMediaType;
  buffer     : pointer;
begin
  result := false;
  if not assigned(Bitmap) then exit;
  if not assigned(SampleGrabber) then exit;
  hr := SampleGrabber.GetConnectedMediaType(AMediaType);
  if (hr <> S_OK) then exit;
  if IsEqualGUID(AMediaType.majortype, MEDIATYPE_Video) then
  begin
    case Amediatype.formattype.D1 of
      $05589F80: BMIHeader := PVideoInfoHeader(Amediatype.pbFormat)^.bmiHeader;
      $F72A76A0: BMIHeader := PVideoInfoHeader2(Amediatype.pbFormat)^.bmiHeader;
    end;
    ZeroMemory(BMPInfo, sizeof(TBitmapInfo));
    CopyMemory(@BMPInfo.bmiHeader, @bmiHeader, sizeof(TBITMAPINFOHEADER));
    bitmap.Handle := CreateDIBSection(0, BMPInfo^, DIB_RGB_COLORS, buffer, 0, 0);
    HR := SampleGrabber.GetCurrentBuffer(BufferSize, buffer);
    if (hr <> S_OK) then exit;
    result := true;
  end;
  FreeMediaType(@AMediaType);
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
  FMouseDown    := False;
  FEnabled      := False;
  FInterval     := 1000;
  FWindowHandle := AllocateHWnd(TimerWndProc);

  Width := 320;
  Height := 10;

  FMin := 0;
  FMax := 320;

  FPosition := 0;
  FBarEnable := TBitmap.Create;
  FBarDisable := TBitmap.Create;
  FRail := TBitmap.CReate;
end;

destructor TWMTrackBar.Destroy;
begin
  FEnabled := False;
  UpdateTimer;
  FilterGraph := nil;
  DeallocateHWnd(FWindowHandle);
  FMediaSeeking := nil;

  FBarEnable.Free;
  FBarDisable.Free;
  FRail.Free;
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

procedure TWMTrackBar.GraphControlEvent(Event, Param1, Param2: Integer);
var
  Duration: Int64;
  Zero: Int64;
begin
  case Event of
    EC_CLOCK_CHANGED:
      if Assigned(FMediaSeeking) then
      begin
        Zero := 0;
        FMediaSeeking.GetDuration(Duration);
        FMediaSeeking.SetPositions(Zero, AM_SEEKING_AbsolutePositioning,
                                   Duration, AM_SEEKING_NoPositioning);
      end;
   end;
end;

procedure TWMTrackBar.MediaControlEvent(Event: TMediaControlEvent; Param: Integer = 0);
begin
  case event of
    mcePlay: TimerEnabled := Enabled;
    mcePause..mceStop: TimerEnabled := Enabled;//False;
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
  CurrentPos, StopPos: Int64;
  MlsCurrentPos, MlsStopPos: Cardinal;
begin
  if Assigned(FMediaSeeking) and (not FMouseDown) then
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

procedure TWMTrackBar.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  StopPosition, CurrentPosition: int64;
begin
  if Button = mbLeft then
  begin
    FPosition := Trunc((X / (Width{ - (FRail.Width div 2)})) * (FMax - FMin));
    if FPosition < FMin then FPosition := FMin
    else if FPosition > FMax then FPosition := FMax;
    if Assigned(FMediaSeeking) then
    begin
      FMediaSeeking.GetStopPosition(StopPosition);
      CurrentPosition := (StopPosition * FPosition) div FMax ;
      FMediaSeeking.SetPositions(CurrentPosition, AM_SEEKING_AbsolutePositioning,
                                 StopPosition, AM_SEEKING_NoPositioning);
    end;
    Repaint;
  end;

  TimerEnabled := Enabled;
  FMouseDown := False;

  inherited MouseUp(Button, Shift, X, Y);
end;

procedure TWMTrackBar.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
    TimerEnabled := False;
    FMouseDown := True;
  end;
end;

procedure TWMTrackBar.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  if (ssLeft in Shift) and FMouseDown then
  begin
    FPosition := Trunc((X / Width) * (FMax - FMin));
    if FPosition < FMin then FPosition := FMin
    else if FPosition > FMax then FPosition := FMax;
    Repaint;
  end;
end;

procedure TWMTrackBar.DrawTick;
begin
// Not Implemented
end;

procedure TWMTrackBar.Paint;
var
  Margin: Integer;
  BRWidth, BRHeight: Integer;
  BR, RR: TRect;
  DrawBitmap: TBitmap;
begin
  Margin := 0;
  DrawBitmap := TBitmap.Create;
  try
    DrawBitmap.Width := Width;
    DrawBitmap.Height := Height;

    with DrawBitmap.Canvas do
    begin
      Pen.Style := psSolid;
      Pen.Color := Color;
      Brush.Style := bsSolid;
      Brush.Color := Color;// clSilver;
      Rectangle(0, 0, DrawBitmap.Width , DrawBitmap.Height);
    end;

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

    BR.Left := Margin;

    BR.Top := Margin + (Height - BRHeight - (Margin * 2)) div 2;
    if BR.Top > Height then BR.Top := 0
    else if BR.Top < 0 then BR.Top := 0;

    BR.Bottom := BR.Top + BRHeight;

    BR.Right := BR.Left + Width - (Margin * 2);
    BR.Bottom := BR.Top + BRHeight;

    if (FMax - FMin) = 0 then RR.Left := 0
    else RR.Left := Trunc((Width - (Margin * 2)) * FPosition / (FMax - FMin)) - (FRail.Width div 2) + 1;
    if RR.Left > (Width - (Margin * 2) - FRail.Width) then RR.Left := Width - (Margin * 2) - FRail.Width
    else if RR.Left < 0 then RR.Left := Margin;

    RR.Top := Margin + (Height - (Margin * 2) - FRail.Height) div 2;
    if RR.Top > Height then RR.Top := 0
    else if RR.Top < 0 then RR.Top := 0;

    RR.Right := RR.Left + FRail.Width;
    RR.Bottom := RR.Top + FRail.Height;

    if Enabled then
    begin
      DrawBitmap.Canvas.StretchDraw(BR, FBarEnable);
      DrawBitmap.Canvas.StretchDraw(RR, FRail);
    end
    else DrawBitmap.Canvas.StretchDraw(BR, FBarDisable);

    inherited Canvas.Draw(0, 0, DrawBitmap);
  finally
    DrawBitmap.Free;
  end;
end;

procedure TWMTrackBar.SetPosition(Value: Integer);
begin
  if Value <> FPosition then
  begin
    if Value < FMin then Value := FMin
    else if Value > FMax Then Value := FMax;

    FPosition := Value;

    Repaint;
  end;
end;

procedure TWMTrackBar.SetMin(Value:Integer);
begin
  if Value <> FMin then
  begin
    if Value < 0 then Value := 0
    else if Value > FMax then Value := FMax;
    FMin := Value;
  end;
end;

procedure TWMTrackBar.SetMax(Value:Integer);
begin
  if Value <> FMax then
  begin
    if Value < FMin then Value := FMin;
    FMax := Value;
  end;
end;

procedure TWMTrackBar.SetBarEnable(value: TBitmap);
begin
	FBarEnable.Assign(Value);
  if not FBarEnable.Empty then
  begin
    FBarEnable.Dormant;
    if csDesigning in ComponentState then
    begin
      Height := FBarEnable.Height;
//      if not FRail.Empty then Width := FRail.Width;
      Repaint;
    end;
  end;
end;

procedure TWMTrackBar.SetBarDisable(value: TBitmap);
begin
	FBarDisable.Assign(Value);
  if not FBarDisable.Empty then
  begin
    FBarDisable.Dormant;
    if csDesigning in ComponentState then
    begin
      Height := FBarDisable.Height;
//      if not FRail.Empty then Width := FRail.Width;
      Repaint;
    end;
  end;
end;

procedure TWMTrackBar.SetRail(value: TBitmap);
begin
	FRail.Assign(Value);
  if not FRail.Empty then
  begin
    FRail.Dormant;
    if csDesigning in ComponentState then
    begin
//      Width := Frail.Width;
      Repaint;
    end;
  end;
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
  FProductName := StrPas(FMixerCaps.szPName);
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

// TWMAudioIO
constructor TWMAudioIO.Create(AOwner: TComponent);
var
  I: Integer;
begin
  inherited Create(AOwner);
  FNumBuffers := 4;
  FRequestedBufferSize := 8192;
  FPaused := False;
  FWaveDevice := WAVE_MAPPER;

  Active := False;

  { Set the indendent sampling rates }
  FWaveFmtEx.wFormatTag := WAVE_FORMAT_PCM;
  FWaveFmtEx.wBitsPerSample := 16;
  FWaveFmtEx.nchannels := 1;
  FWaveFmtEx.nSamplesPerSec := 22050;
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
procedure TWMAudioIO.SetNumBuffers(Value: Integer);
begin
  if (Value < 2) then Value := 2;
  if (Value > AUDIO_IO_MaxBUFFERS) then Value := AUDIO_IO_MaxBUFFERS;

  FNumBuffers := Value;
end;

// This just Set the numbers of channels, True 2, False 1.
procedure TWMAudioIO.SetStereo(Value: Boolean);
begin
  if Value then FWaveFmtEx.nChannels := 2
  else FWaveFmtEx.nChannels := 1;

  MakeWaveFmtConsistent;
end;

// This just Set the numbers of buffers making sure it is between
// and MaxNumberBuffers
procedure TWMAudioIO.SetBits(Value: Word);
begin
  if (Value < 8) then Value := 8;
  if (Value > 8) then Value := 16;

  FWaveFmtEx.wBitsPerSample := Value;
  MakeWaveFmtConsistent;
end;

// This just Set the frame rate for sampling.
procedure TWMAudioIO.SetFrameRate(Value: Integer);
begin
  FWaveFmtEx.nSamplesPerSec := Value;
  MakeWaveFmtConsistent;
end;

// This just returns the framerate for the current header.
function TWMAudioIO.GetFrameRate: Integer;
begin
  Result := FWaveFmtEx.nSamplesPerSec;
end;

// This just returns the True if stereo, e.g. 2 channels
function TWMAudioIO.GetStereo: Boolean;
begin
  Result := (FWaveFmtEx.nChannels = 2);
end;

// This just trys to find the correct avgBytes and blockalign that
// one needs to use for the format.  I DO NOT UNDERSTAND WHY MICROSOFT
// did this.
procedure TWMAudioIO.MakeWaveFmtConsistent;
begin
  with FWaveFmtEx do
  begin
    nBlockAlign := (wBitsPerSample div 8) * nchannels;
    nAvgBytesPerSec := nSamplesPerSec * nBlockAlign;
  end;
  FBufferSize := FRequestedBufferSize - (FRequestedBufferSize mod FWaveFmtEx.nBlockAlign);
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
  for I := 0 to fNumBuffers - 1 do
  begin
    FHandleWaveBuffer[I] := GlobalAlloc(GMEM_MOVEABLE or GMEM_SHARE, fBufferSize);
    if (FHandleWaveBuffer[I] = 0) then
    begin
      FreePCMBuffers;
      raise EWMToolException.Create('Error allocating wave buffer memory.');
      Result := False;
      exit;
    end;
    FWaveBuffer[I] := GlobalLock(FHandleWaveBuffer[I]);
    if (FWaveBuffer[I] = nil) then
    begin
      FreePCMBuffers;
      raise EWMToolException.Create('Error Locking wave buffer memory.');
      Result := False;
      exit;
    end;
    FWaveHdr[I].lpData := FWaveBuffer[I];
  end;

  Result := True;
end;

// Free up the meomry AllocPCMBuffers used.
procedure TWMAudioIO.FreePCMBuffers;
var
  I: Integer;
begin
  for I := 0 to AUDIO_IO_MaxBUFFERS - 1 do
  begin
    if (FHandleWaveBuffer[I] <> 0) then
    begin
      GlobalUnlock(FHandleWaveBuffer[I]);
      GlobalFree(FHandleWaveBuffer[I]);
      FHandleWaveBuffer[I] := 0;
      FWaveBuffer[I] := nil;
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
      raise EWMToolException.Create('Error allocating wave header memory.');
      Result := False;
      exit;
    end;

    FWaveHdr[I] := GlobalLock(FHandleWaveHeader[I]);
    if (FWaveHdr[I] = nil) then
    begin
      FreeWaveHeaders;
      raise EWMToolException.Create('Could not lock header memory for recording.');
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

// Write the buffer to the wave device and toggel buffer index.
procedure TWMAudioIO.StopAtOnce;
begin
  Active := False;
  FContinueProcessing := False;
end;

// Write the buffer to the wave device and toggel buffer index.
procedure TWMAudioIO.StopGracefully;
begin
  FContinueProcessing := False;
end;

// TWMAudioIn
// This function returns the time since start of playout.
function TWMAudioIn.ElapsedTime: Real;
var
  PMMT: TMMTime;
begin
  if (Active) then
  begin
    PMMT.wType := TIME_SAMPLES;
    if (waveInGetPosition(WaveHandle, @PMMT, Sizeof(TMMTime)) <> 0) then
      Result := 0
    else Result := PMMT.sample / FrameRate;
  end
  else Result := 0;
end;

// Closes the wave output device.
procedure TWMAudioIn.CloseWaveDevice;
var
  I: Integer;
begin
  { unprepare the headers }
  Active := False;
  for I := 0 to FNumBuffers - 1 do
    waveInUnprepareHeader(WaveHandle, FWaveHdr[I], sizeof(TWaveHdr));

  { close the device }
  waveInReSet(WaveHandle);
  waveInClose(WaveHandle);
  FWaveDeviceOpen := False;
end;

// This function just Sets up the board for output.
function TWMAudioIn.Setup: Boolean;
var
  ErrorCode: Integer;
  I: Integer;
begin
  { if the device is still open, return error }
  if (FWaveDeviceOpen) then
  begin
    raise EWMToolException.Create('Wave Input device is already open.');
    Result := False;
    Exit;
  end;

  FBufferIndex := 0;
  { Now create the window component to handle the processing }
  FCallBackAudioIn := TCallBackAudioIn.CreateParented(TWinControl(Owner).Handle);
  FCallBackAudioIn.Visible := False;
  FCallBackAudioIn.FWMAudioIn := Self;

  { Open the device for playout }
  { Either go via interrupt or window }
  ErrorCode := WaveInOpen(@WaveHandle, FWaveDevice, @FWaveFmtEx, Integer(FCallBackAudioIn.Handle),
    0, CALLBACK_WINDOW or WAVE_ALLOWSYNC);

  if (ErrorCode <> 0) then
  begin
    raise EWMToolException.Create('WaveInOpen error : ' +
                                  WMWaveInGetErrorText(ErrorCode));
    Result := False;
    Exit;
  end;

  FWaveDeviceOpen := True;

  { Setup the buffers and headers }
  if (not InitWaveHeaders) then
  begin
    Result := False;
    Exit;
  end;

  { Now Prepare the buffers for output }
  for I := 0 to FNumBuffers - 1 do
  begin
    ErrorCode := WaveInPrepareHeader(WaveHandle, FWaveHdr[I], sizeof(TWaveHdr));
    if (ErrorCode <> 0) then
    begin
      raise EWMToolException.Create('WaveInPrepareHeader error : ' +
                                    WMWaveInGetErrorText(ErrorCode));
      CloseWaveDevice;
      Result := False;
      Exit;
    end;
  end;

  { Read in the buffers }
  QueuedBuffers := 0;
  ProcessedBuffers := 0;
  FilledBuffers := 0;
  FContinueProcessing := True;
  Active := True;

  Result := True;
end;

// Write the buffer to the wave device and toggel buffer index.
function TWMAudioIn.QueueBuffer: Boolean;
var
  ErrorCode: Integer;
begin
  { reSet flags field (remove WHDR_DONE attribute) }
  FWaveHdr[FBufferIndex].dwFlags := WHDR_PREPARed;

  { now queue the buffer for output }
  ErrorCode := waveInAddBuffer(WaveHandle, FWaveHdr[FBufferIndex], sizeof(TWaveHdr));
  if (ErrorCode <> 0) then
  begin
    raise EWMToolException.Create('WaveInAddBuffer error : ' +
                                  WMWaveInGetErrorText(ErrorCode));
    StopGracefully;
    Result := False;
    Exit;
  end;

  { Advance index }
  FBufferIndex := (FBufferIndex + 1) mod FNumBuffers;
  QueuedBuffers := QueuedBuffers + 1;

  Result := True;
end;

// This function just starts the waveform playing
function TWMAudioIn.StartIt: Boolean;
var
  ErrorCode, I: Integer;
begin
  { start recording to first buffer }
  ErrorCode := WaveInStart(WaveHandle);
  if (ErrorCode <> 0) then
  begin
    CloseWaveDevice;
    raise EWMToolException.Create('Error starting wave record : ' +
                                  WMWaveInGetErrorText(ErrorCode));
    Result := False;
    Exit;
  end;

  Active := True;

  { Now we are ready to start the output }
  for I := 0 to FNumBuffers - 1 do
    if not QueueBuffer then
    begin
      CloseWaveDevice;
      Result := False;
      Exit;
    end;

  Result := True;
end;

// This function first Sets up the output and then starts it.
function TWMAudioIn.Start: Boolean;
begin
  Result := Setup;
  if not Result then Exit;

  Result := StartIt;
  if not Result then Exit;
end;

// This is called whenver move buffer data is needed.
function TWMAudioIn.ProcessBuffer(Buffer: lpstr; Size: Integer): Boolean;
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
    Result := FOnBufferFilled(Buffer, Size);
  end
  else Result := True;

  { On a filled buffer, increment it }
  if (Result) then FilledBuffers := FilledBuffers + 1;
end;

// Write the buffer to the wave device and toggel buffer index.
procedure TWMAudioIn.StopAtOnce;
begin
  { if the device isn't open, just return }
  if (not FWaveDeviceOpen) then Exit;

  Active := False;
  FContinueProcessing := False;

  { stop playing }
  waveInReSet(WaveHandle);

  { close the device and unprepare the headers }
  CloseWaveDevice;
end;

// Write the buffer to the wave device and toggel buffer index.
procedure TWMAudioIn.StopGracefully;
begin
  { if the device isn't open, just return }
  if (not FWaveDeviceOpen) then Exit;
  FContinueProcessing := False;
end;

// This is called when each buffer is filled.
procedure TCallBackAudioIn.MMWimData(var Msg: TMessage);
begin
  with FWMAudioIn do
  begin
    ProcessedBuffers := ProcessedBuffers + 1;
    QueuedBuffers := QueuedBuffers - 1;
    Active := (QueuedBuffers > 0);
    if (ProcessBuffer(FWaveBuffer[FBufferIndex], FBufferSize)) then QueueBuffer;

    if (not Active) then
    begin
      FContinueProcessing := False;
      CloseWaveDevice;
    end;
  end;
end;

// This is called at the termination of each buffer.
procedure TCallBackAudioIn.MMWimOpen(var Msg: TMessage);
begin
  if Assigned(FWMAudioIn.FOnOpen) then FWMAudioIn.FOnOpen(Self);
end;

// This is called at the termination of each buffer.
procedure TCallBackAudioIn.MMWimClose(var Msg: TMessage);
begin
  if Assigned(FWMAudioIn.FOnClose) then FWMAudioIn.FOnClose(Self);
end;

// TWMAudioOut
// This function returns the time since start of playout.
function TWMAudioOut.ElapsedTime: Real;
var
  PMMT: TMMTime;
begin
  if (Active) then
  begin
    PMMT.wType := TIME_SAMPLES;
    if (waveOutGetPosition(WaveHandle, @PMMT, Sizeof(TMMTime)) <> 0) then
      Result := 0
    else Result := PMMT.Sample / FrameRate;
  end
  else Result := 0;
end;

// This pauses or restarts the output.
procedure TWMAudioOut.SetPaused(Value: Boolean);
begin
  FPaused := Value;
  if (not Active) then Exit;
  if FPaused then WaveOutPause(WaveHandle)
  else WaveOutReStart(WaveHandle);
end;

// Closes the wave output device.
procedure TWMAudioOut.CloseWaveDevice;
var
  I: Integer;
begin
  { unprepare the headers }
  Active := False;
  Paused := False;
  for I := 0 to FNumBuffers - 1 do
    waveOutUnprepareHeader(WaveHandle, FWaveHdr[I], sizeof(TWaveHdr));

  { close the device }
  waveOutClose(WaveHandle);
  FWaveDeviceOpen := False;
end;

// This function just Sets up the board for output.
function TWMAudioOut.Setup: Boolean;
var
  ErrorCode: Integer;
  I: Integer;
begin
  { if the device is still open, return error }
  if (FWaveDeviceOpen) then
  begin
    raise EWMToolException.Create('Wave output device is already open.');
    Result := False;
    exit;
  end;

  FBufferIndex := 0;

  { Now create the window component to handle the processing }
  FCallBackAudioOut := TCallBackAudioOut.CreateParented(TWinControl(Owner).Handle);
  FCallBackAudioOut.Visible := False;
  FCallBackAudioOut.FWMAudioOut := self;

  { Open the device for playout }
  { Either go via interrupt or window }
  ErrorCode := WaveOutOpen(@WaveHandle, FWaveDevice, @FWaveFmtEx, Integer(FCallBackAudioOut.Handle),
    0, CALLBACK_WINDOW or WAVE_ALLOWSYNC);

  if (ErrorCode <> 0) then
  begin
    raise EWMToolException.Create('WaveOutOpen error : ' +
                                  WMWaveOutGetErrorText(ErrorCode));
    Result := False;
    exit;
  end;

  FWaveDeviceOpen := True;

  { Setup the buffers and headers }
  if not InitWaveHeaders then
  begin
    Result := False;
    exit;
  end;

  { Now Prepare the buffers for output }
  for I := 0 to FNumBuffers - 1 do
  begin
    ErrorCode := WaveOutPrepareHeader(WaveHandle, FWaveHdr[I], sizeof(TWaveHdr));
    if (ErrorCode <> 0) then
    begin
      raise EWMToolException.Create('WaveOutPrepareHeader error : ' +
                                    WMWaveOutGetErrorText(ErrorCode));
      CloseWaveDevice;
      Result := False;
      Exit;
    end;
  end;

  { Read in the buffers }
  QueuedBuffers := 0;
  ProcessedBuffers := 0;
  FilledBuffers := 0;
  FContinueProcessing := True;
  Active := True;

  if (not ReadBuffer(0, FBufferSize)) then
  begin
    CloseWaveDevice;
    raise EWMToolException.Create('There must be at least one filled buffer.');
    Result := False;
    Exit;
  end;

  for I := 1 to FNumBuffers - 1 do ReadBuffer(I, FBufferSize);

  Result := True;
end;

// Write the buffer to the wave device and toggel buffer index.
function TWMAudioOut.QueueBuffer: Boolean;
var
  ErrorCode: Integer;
begin
  { reSet flags field (remove WHDR_DONE attribute) }
  FWaveHdr[FBufferIndex].dwFlags := WHDR_PREPARed;

  { now queue the buffer for output }
  ErrorCode := waveOutWrite(WaveHandle, FWaveHdr[FBufferIndex], sizeof(TWaveHdr));
  if (ErrorCode <> 0) then
  begin
    raise EWMToolException.Create('WaveOutWrite error : ' +
                                  WMWaveOutGetErrorText(ErrorCode));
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
  Active := True;

  if (FPaused) then WaveOutPause(WaveHandle);
  { Now we are ready to start the output }
  if (not QueueBuffer) then
  begin
    CloseWaveDevice;
    Result := False;
    Exit;
  end;

  for I := 0 to FNumBuffers - 2 do QueueBuffer;
  Result := True;
end;

// This function first Sets up the output and then starts it.
function TWMAudioOut.Start: Boolean;
begin
  Result := Setup;
  if (not Result) then Exit;
  Result := StartIt;
  if (not Result) then Exit;
end;

// This is called whenver move buffer data is needed.
function TWMAudioOut.ReadBuffer(Index, Size: Integer): Boolean;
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
    NSize := Size;
    Result := FOnFillBuffer(FWaveBuffer[Index], NSize);
    FWaveHdr[Index].dwBufferLength := NSize;
  end
  else Result := False;

  { On a filled buffer, increment it }
  if (Result) then FilledBuffers := FilledBuffers + 1;
  QueuedBuffers := FilledBuffers - ProcessedBuffers;
end;

// Write the buffer to the wave device and toggel buffer index.
procedure TWMAudioOut.StopAtOnce;
begin
  { if the device isn't open, just return }
  if (not FWaveDeviceOpen) then Exit;

  Active := False;
  FContinueProcessing := False;

  { stop playing }
  waveOutReSet(WaveHandle);
  CloseWaveDevice;
end;

// Write the buffer to the wave device and toggel buffer index.
procedure TWMAudioOut.StopGracefully;
begin
  { if the device isn't open, just return }
  if (not FWaveDeviceOpen) then Exit;
  FContinueProcessing := False;
end;

// This is called when a buffer si done playing
procedure TCallBackAudioOut.MMWomDone(var Msg: TMessage);
begin
  with FWMAudioOut do
  begin
    ProcessedBuffers := ProcessedBuffers + 1;
    QueuedBuffers := FilledBuffers - ProcessedBuffers;
    Active := (QueuedBuffers > 0);
    if (ReadBuffer(FBufferIndex, FBufferSize)) then QueueBuffer;
    if (not Active) then
    begin
      FContinueProcessing := False;
      CloseWaveDevice;
    end;
  end;
end;

// This is called at the termination of each buffer.
procedure TCallBackAudioOut.MMWomOpen(var Msg: TMessage);
begin
  if Assigned(FWMAudioOut.FOnOpen) then FWMAudioOut.FOnOpen(Self);
end;

// This is called at the termination of each buffer.
procedure TCallBackAudioOut.MMWomClose(var Msg: TMessage);
begin
  if Assigned(FWMAudioOut.FOnClose) then FWMAudioOut.FOnClose(Self);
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
  FColor[1, False] := clGray;
  FColor[2, False] := clGray;
  FColor[3, False] := clGray;
  FGreensMax := 38;
  FYellowMax := 6;
  FRedMax := 6;
  FGreens := 44;
  FYellows := 8;
  FReds := 8;

  FSepWidth := 1;
  FSepColor := clSilver;
  FStyle := vusVertical;
  FDirection := vudLeftUp;
  FPosition := 0;
  FBmp := TBitmap.Create;

  FCurrent := 0;

  FPeakValue := 0;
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

procedure TWMVUMeter.SetShowJustOne(Value: Boolean);
begin
  if Value <> FShowJustOne then
  begin
    FShowJustOne := Value;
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

procedure TWMVUMeter.SetValue(Value: Single);
var
  I: Integer;
begin
  I := FCurrent;
  if Value > FLevels[I] then
  begin
    while ((I < FGreensMax + FYellowMax + FRedMax) and (Value > FLevels[I])) do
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
  Repaint;

  FPeakValue := Value;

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

  FLevels := VarArrayCreate([0, Range], varSingle);
  for I := VarArrayHighBound(FLevels, 1) downto VarArrayLowBound(FLevels, 1) do
  begin
    FLevels[I] := Power(10, -1.0 * (Range - I) / (Range) * (Range / 20.0));
  end;
//    ShowMessage(FloatToStr(FLevels[0]));

//  for I := 49 downto 0 do
//    levels[i] := power(10, -1.0 * (49 - i) / 49 * (50 / 20.0));
end;

function TWMVUMeter.GetLPos(Value: Integer): Integer;
var
  Num: Integer;
  Ye, Gr: Integer;
begin
  Ye := FYellowMax;
  if Yellows = 0 then Ye := 0;
  Gr := FGreensMax;
  if Greens = 0 then Gr := 0;
  Result := 0;

  if FPosition >= (FRedMax + Gr + Ye) then
  begin
    Result := Value;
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
    Result := Round((FReds / FRedMax) * Num) + FGreens + FYellows;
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

  // Grüne Position berechnen
  if Gr = 0 then
  begin
    Result := 0;
    exit;
  end;
  Result := Round((FGreens / Gr) * FPosition);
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

  //Anzahl der Kästchen berechnen
  Anz := FGreens + FReds + FYellows;
  if Anz > 0 then
  begin
    // Breite berechnen
    Breite := Width div Anz;
    Hoehe  := Height;
    if FStyle = vusVertical then
    begin
      Breite := Height div Anz;
      Hoehe  := Width;
    end;
    if Breite > FSepWidth then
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
        if Anz < Num then if FShowJustOne then Akt := False;
        if Anz > Num then Akt := False;

        Farbe := 1;

        if Anz > Greens + Yellows then Farbe := 3
        else if Anz > Greens then Farbe := 2;

        FBmp.Canvas.Brush.Color := FColor[Farbe, Akt];
        FBmp.Canvas.Pen.Color   := FColor[Farbe, Akt];

        // Positionen berechnen
        case FStyle of
          vusHorizontal:
            begin
              X0 := (Anz - 1) * Breite;
              X1 := Anz * Breite;
              Y0 := 0;
              Y1 := Hoehe - 1;
              // Strich
              X2 := Anz * Breite - FSepWidth;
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
              Y0 := (Anz - 1) * Breite;
              Y1 := Anz * Breite;
              X0 := 0;
              X1 := Hoehe - 1;
              // Strich
              Y2 := Anz * Breite - FSepWidth;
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
        if SepWidth > 0 then
        begin
          FBmp.Canvas.Brush.Color := FSepColor;
          FBmp.Canvas.Pen.Color := FSepColor;
          FBmp.Canvas.Rectangle(X2, Y2, X3, Y3);
        end;
      end;
    end;
  end;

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

// TWMImageButton
constructor TWMImageButton.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csReplicatable];
  FPicture := TPicture.Create;
  FPicture.OnChange := PictureChanged;
  FEnableBitmap := TBitmap.Create;
  FEnableBitmap.OnChange := EnableBitmapChanged;
  FDisableBitmap := TBitmap.Create;
  FDisableBitmap.OnChange := DisableBitmapChanged;
  FDownBitmap := TBitmap.Create;
  FDownBitmap.OnChange := DownBitmapChanged;
  FFocusBitmap := TBitmap.Create;
  FFocusBitmap.OnChange := FocusBitmapChanged;
  FFocused := False;
  if FDown then FPushed := True
  else FPushed := False;
  Width := 50;
  Height := 40;
  FAllowAllUp := False;
  FPicture.Assign(FEnableBitmap);
end;

destructor TWMImageButton.Destroy;
begin
  FDownBitmap.Free;
  FDisableBitmap.Free;
  FEnableBitmap.Free;
  FPicture.Free;
  inherited Destroy;
end;

procedure TWMImageButton.Click;
var
  I: Integer;
  NearButton: TWMImageButton;
begin
//  if (GroupIndex <> 0) and not (FAllowAllUp) and FDown then exit;

  if FPushStyle = psCheck then
  begin
    if (GroupIndex <> 0) and not (FAllowAllUp) and FDown then exit;
//    if (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y <= ClientHeight) then
    begin
      FDown := not FDown;
      FPushed := FDown;
      if GroupIndex <> 0 then
      begin
        for I := 0 to Parent.ControlCount - 1 do
        begin
          if Parent.Controls[I] is TWMImageButton then
          begin
            NearButton := (Parent.Controls[I] as TWMImageButton);
            if (NearButton <> Self) and (NearButton.GroupIndex = GroupIndex) and
               (NearButton.Down) then
            begin
              NearButton.Down := not FDown;
              NearButton.Pushed := NearButton.Down;
//              NearButton.Paint;
            end;
          end
        end;
      end;
    end;
  end
  else FPushed := False;
//  AllocGraphic;
//  Repaint;

//  ShowMessage('1');
  inherited Click;
//  ShowMessage('2');
end;

function TWMImageButton.GetPalette: HPALETTE;
begin
  Result := 0;
  if FPicture.Graphic <> nil then Result := FPicture.Graphic.Palette;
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

procedure TWMImageButton.Paint;
var
  Save: Boolean;
  CurrentBmp: TBitmap;
begin
  if csDesigning in ComponentState then
	with inherited Canvas do
	begin
	  Pen.Style := psDash;
	  Brush.Style := bsClear;
	  Rectangle(0, 0, Width, Height);
	end;
  Save := FDrawing;
  FDrawing := True;
  try
{  if Enabled then
  begin
    if Pushed then Picture.Assign(DownBitmap)
    else if Focused then Picture.Assign(FocusBitmap)
    else Picture.Assign(EnableBitmap);
  end
  else Picture.Assign(DisableBitmap); }

	with inherited Canvas do
	  StretchDraw(DestRect, Picture.Graphic);
  finally
	FDrawing := Save;
  end;


{  Save := FDrawing;
  FDrawing := True;

  if Enabled then
  begin
    if Pushed then Picture.Assign(DownBitmap)
    else if Focused then Picture.Assign(FocusBitmap)
    else Picture.Assign(EnableBitmap);
  end
  else Picture.Assign(DisableBitmap); }
{  CurrentBmp := TBitmap.Create;
  if not Enabled then CurrentBmp.Assign(DisableBitmap)
  else if Pushed then CurrentBmp.Assign(DownBitmap)
  else if Focused then CurrentBmp.Assign(FocusBitmap)
  else CurrentBmp.Assign(EnableBitmap); }


{  FPicture.Assign(nil);
  if not Enabled then FPicture.Assign(DisableBitmap)
  else if Pushed then FPicture.Assign(DownBitmap)
  else if Focused then FPicture.Assign(FocusBitmap)
  else FPicture.Assign(EnableBitmap); }

{  if not Enabled then Picture.Bitmap := DisableBitmap
  else if Pushed then Picture.Bitmap := DownBitmap
  else if Focused then Picture.Bitmap := FocusBitmap
  else Picture.Bitmap := EnableBitmap; }


{  try
    with inherited Canvas do
    begin
{      Picture.Bitmap.Transparent := FTransparent;
      Picture.Bitmap.TransparentColor := Picture.Bitmap.Canvas.Pixels[0, 0];
      Picture.Bitmap.TransparentMode := tmAuto;

      StretchDraw(DestRect, Picture.Graphic);
//      StretchDraw(DestRect, CurrentBmp);

      if csDesigning in ComponentState then
      begin
        Pen.Style := psDash;
        Brush.Style := bsClear;
        Rectangle(ClientRect);
      end;
    end;
  finally
    FDrawing := Save;
  end;
//  CurrentBmp.Free; }
end;

function TWMImageButton.DoPaletteChange: Boolean;
var
  ParentForm: TCustomForm;
  Tmp: TGraphic;
begin
  Result := False;
  Tmp := Picture.Graphic;
  if Visible and (not (csLoading in ComponentState)) and (Tmp <> nil) and
	(Tmp.PaletteModified) then
  begin
	if (Tmp.Palette = 0) then
	  Tmp.PaletteModified := False
	else
	begin
	  ParentForm := GetParentForm(Self);
	  if Assigned(ParentForm) and ParentForm.Active and Parentform.HandleAllocated then
	  begin
		if FDrawing then
		  ParentForm.Perform(wm_QueryNewPalette, 0, 0)
		else
		  PostMessage(ParentForm.Handle, wm_QueryNewPalette, 0, 0);
		Result := True;
		Tmp.PaletteModified := False;
	  end;
	end;
  end;
end;

function TWMImageButton.GetCanvas: TCanvas;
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

procedure TWMImageButton.SetEnabled(Value: Boolean);
var
  Saving: Boolean;
begin
  Saving := Enabled;
  try
    inherited;
    if (Enabled <> Saving) then
    begin
      AllocGraphic;
    end;
  finally
  end;
end;

procedure TWMImageButton.AllocGraphic;
begin
  if Enabled then
  begin
    if Pushed then Picture.Assign(DownBitmap)
    else if Focused then Picture.Assign(FocusBitmap)
    else Picture.Assign(EnableBitmap);
  end
  else Picture.Assign(DisableBitmap);
//  if not FDrawing then Invalidate;
end;

procedure TWMImageButton.SetAutoSize(Value: Boolean);
begin
  inherited;
//  FAutoSize := Value;
  PictureChanged(Self);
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
  AllocGraphic;
//  if not FEnableBitmap.Empty then FEnableBitmap.Dormant;
//  Repaint;
end;

procedure TWMImageButton.DisableBitmapChanged(Sender: TObject);
begin
  AllocGraphic;
//  if not FDisableBitmap.Empty then FDisableBitmap.Dormant;
//  Repaint;
end;

procedure TWMImageButton.DownBitmapChanged(Sender: TObject);
begin
  AllocGraphic;
//  if not FDownBitmap.Empty then DownBitmap.Dormant;
//  Repaint;
end;

procedure TWMImageButton.FocusBitmapChanged(Sender: TObject);
begin
  AllocGraphic;
//  if not FFocusBitmap.Empty then FocusBitmap.Dormant;
//  Repaint;
end;

procedure TWMImageButton.SetEnableBitmap(value: TBitmap);
begin
	FEnableBitmap.Assign(Value);
//  if not FEnableBitmap.Empty then FEnableBitmap.Dormant;
end;

procedure TWMImageButton.SetDisableBitmap(value: TBitmap);
begin
	FDisableBitmap.Assign(Value);
//  if not FDisableBitmap.Empty then FDisableBitmap.Dormant;
end;

procedure TWMImageButton.SetDownBitmap(value: TBitmap);
begin
  FDownBitmap.Assign(Value);
//  if not FDownBitmap.Empty then FDownBitmap.Dormant;
end;

procedure TWMImageButton.SetFocusBitmap(value: TBitmap);
begin
  FFocusBitmap.Assign(Value);
//  if not FFocusBitmap.Empty then FFocusBitmap.Dormant;
end;

procedure TWMImageButton.SetAllowAllUp(Value: Boolean);
var
  I: Integer;
	NearButton: TWMImageButton;
begin
	FAllowAllUp := Value;
	if FGroupIndex <> 0 then
  begin
	  for I := 0 to Parent.ControlCount - 1 do
    begin
		  if Parent.Controls[I] is TWMImageButton then
      begin
		    NearButton := (Parent.Controls[I] as TWMImageButton);

        if (NearButton <> Self) and (NearButton.GroupIndex = GroupIndex) then
	        NearButton.FAllowAllUp := Value;
  	  end;
    end;
	end;
end;

procedure TWMImageButton.SetDown(Value: Boolean);
var
  I: Integer;
	NearButton: TWMImageButton;
begin
  if FDown = Value then exit;

  if FPushStyle = psCheck then
  begin
    FDown := Value;
    FPushed := Value;
    if (FGroupIndex <> 0) and Value then
    begin
      for I := 0 to Parent.ControlCount - 1 do
      begin
        if Parent.Controls[I] is TWMImageButton then
        begin
          NearButton := (Parent.Controls[I] as TWMImageButton);
          if (NearButton <> Self) and (NearButton.GroupIndex = GroupIndex) and
             (NearButton.Down) then
          begin
            NearButton.Pushed := False;
            NearButton.Down := False;
            NearButton.Repaint;
          end;
        end;
      end;
    end;
    AllocGraphic;
//    Repaint;
  end;

{  FDown := Value;
  FPushed := FDown;
  FOwnerDown := FDown;

	if (FGroupIndex <> 0) and Value then
  begin
    for I := 0 to Parent.ControlCount - 1 do
    begin
		  if Parent.Controls[I] is TWMImageButton then
      begin
		    NearButton := (Parent.Controls[I] as TWMImageButton);
		    if (NearButton <> Self) and (NearButton.GroupIndex = GroupIndex) then
        begin
		   	  NearButton.Pushed := False;
          NearButton.FDown := False;
          NearButton.Repaint;
        end;
	    end;
    end;
	end;
  Repaint; }
end;

procedure TWMImageButton.SetPushed(Value: Boolean);
begin
  if FPushed <> Value then
  begin
    FPushed := Value;
    AllocGraphic;
  end;
end;

function TWMImageButton.GetDown: Boolean;
begin
  if FPushStyle = psCheck then Result := FDown
  else Result := False;
{	if GroupIndex = 0 then
  begin
   	if FPushStyle then Result := FOwnerDown
   	else Result := FDown;
  end
  else Result := FDown; }
end;

procedure TWMImageButton.SetGroupIndex(Value: Integer);
begin
	if FGroupIndex = Value then exit;
	FGroupIndex := Value;
end;

{procedure TWMImageButton.CMMouseLeave(var Msg: TMessage);
begin
  if csDesigning in ComponentState then exit;

  FFocused := False;
  AllocGraphic;
//  Repaint;

{  if FPushed and (GroupIndex = 0) then Pushed := False;

  FFocused := False;
  Repaint;
end; }

{procedure TWMImageButton.CMMouseEnter(var Msg: TMessage);
var
  I: Integer;
	NearButton: TWMImageButton;
begin
  if csDesigning in ComponentState then exit;

  FFocused := True;
  AllocGraphic;
//  Repaint; }

{      for I := 0 to Parent.ControlCount - 1 do
      begin
        if Parent.Controls[I] is TWMImageButton then
        begin
          NearButton := (Parent.Controls[I] as TWMImageButton);
          if (NearButton <> Self) then
          begin
//            NearButton.Pushed := False;
            if NearButton.Visible and NearButton.Enabled then
            begin
              NearButton.FFocused := False;
              NearButton.Paint;
            end;
          end;
        end;
      end; }
{  if not FFocusBitmap.Empty then
  begin
    FFocused := True;
    Repaint;
  end;
end; }

procedure TWMImageButton.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  I: Integer;
//  NearButton: TWMImageButton;
  FBDown: Boolean;
begin
  if (Button = mbLeft) and Enabled and not Pushed then
  begin
    if not GetParentForm(Self).Active then GetParentForm(Self).BringToFront;

    Pushed := True;
//    AllocGraphic;
    FCaptureControl := Self;
//    Repaint;
  end;
  inherited MouseDown(Button, Shift, X, Y);
//  if Assigned(OnMouseDown) then OnMouseDown(self, Button, Shift, X, Y);
end;

procedure TWMImageButton.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
//  if Assigned(OnMouseMove) then OnMouseMove(self, Shift, X, Y);
{  if (GetCaptureControl = Self) and MouseCapture then
  begin
    if (FPushStyle = psCheck) and FDown then exit;
    if (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y < ClientHeight) then Pushed := True
    else Pushed := False;
    AllocGraphic;
//    Repaint;
  end; }

  if (GetCaptureControl = nil) then
  begin
    SetCaptureControl(Self);
    FFocused := True;
    AllocGraphic;
//    Invalidate;
//    exit;
  end

  else if (GetCaptureControl = Self) then //and MouseCapture then
  begin
{    if (FPushStyle = psCheck) and FDown then exit;
    if (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y < ClientHeight) then Pushed := True
    else Pushed := False;
//    Repaint; }

    if (ssLeft in Shift) and (FCaptureControl = Self) then
    begin
//      if (FPushStyle = psCheck) and FDown then exit;
      if (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y < ClientHeight) then FPushed := True
      else
      begin
      SetCaptureControl(nil);
        FPushed := False;
        FFocused := False;
      end;
    end
    else if (X < 0) or (X >= ClientWidth) or (Y < 0) or (Y >= ClientHeight) then
    begin
      SetCaptureControl(nil);
      FFocused := False;
    end;
    AllocGraphic;
  end;
end;

procedure TWMImageButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  I: Integer;
//  NearButton: TWMImageButton;
  P: TPoint;
begin
//  if Assigned(OnMouseUp) then OnMouseUp(self, Button, Shift, X, Y);

//  GetCursorPos(P);
{  Application.MainForm.Caption := IntToStr(X) + ' : ' + IntToStr(Y);
    if (X < 0) or (X >= ClientWidth) or (Y < 0) or (Y >= ClientHeight) then
    begin
      SetCaptureControl(nil);
      FFocused := False;
    end; }
  if (Button = mbLeft) then
  begin

    if (PushStyle = psButton) and Pushed then Pushed := False;
//    AllocGraphic;
    FCaptureControl := nil;
//    Repaint;
  end;

  inherited MouseUp(Button, Shift, X, Y);
{  if (Button = mbLeft) and (FPushStyle = psCheck) then
  begin
    if (GroupIndex <> 0) and not (FAllowAllUp) and FDown then exit;
    if (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y <= ClientHeight) then
    begin
      FDown := not FDown;
      FPushed := FDown;
      if GroupIndex <> 0 then
      begin
        for I := 0 to Parent.ControlCount - 1 do
        begin
          if Parent.Controls[I] is TWMImageButton then
          begin
            NearButton := (Parent.Controls[I] as TWMImageButton);
            if (NearButton <> Self) and (NearButton.GroupIndex = GroupIndex) and
               (NearButton.Down) then
            begin
              NearButton.Down := not FDown;
              NearButton.Repaint;
            end;
          end
        end;
      end;
    end;
  end
  else FPushed := False;
  Repaint; }

{  if (Button = mbLeft) then
    if (X >= 0) and (X < ClientWidth) and (Y >= 0) and (Y <= ClientHeight) then
      if Assigned(OnClick) then OnClick(Self); }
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

procedure TWMVolumeProgressBar.GraphControlEvent(Event, Param1, Param2: Integer);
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
