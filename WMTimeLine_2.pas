{
    TWMTimeLine - multimedia timeline management
    Copyright (C) 2010  Sungbo data system Co., LTD.

    This library is license software;

    Web:   http://www.sungboi.co.kr
    Email: mission7s@naver.com
}

{$I WMTools.inc}
unit WMTimeLine;

interface

uses
  Controls, Math, Classes, Windows, Messages, SysUtils, Dialogs, Graphics, Forms,
  ExtCtrls, Mask, MMSystem, ActiveX, SyncObjs, DirectShow9, WMF9,
  WMUtils, WMTools, WMControls, Jpeg, GIFImg;

resourcestring
  SSnapHint = 'Snap(S)';
  SExpandHint = 'Expand/Collapse Track';
  STrackOutputHint = 'Toggle Track Output';
  STrackLockHint = 'Toggle Track Lock';
  SDisplayStyleHint = 'Set Display Style';

const
  crTrackHead = 101;
  crTrackTail = 102;

  MAX_WRITE_BUFSIZE = 65536;

  WM_TIMELINE_SELECTED_FRAME = 90001;

type
  // base word types
  Int24 = packed record
    vtSmallInt: SmallInt;
    vtShortInt: ShortInt;
  end;
  PInt24 = ^Int24;

  TGradientOrientation = (grHorizontal, grVertical);
  TTrimTrackType = (ttHead, ttTail);

  TTimeZone = class;
  TTimeZoneProperty = class;
  TCompositionBarProperty = class;
  TZoomBarProperty = class;

  TRailControl = class;
  TDragControl = class;
  TGroup = class;
  TVideoGroup = class;
  TAudioGroup = class;

  TThumbnail = class;
  TThumbnails = class;
  TMediaProperty = class;

  TThumbnailThread = class;
  TWaveCreateThread = class;
  TTransition = class;
  TTrack = class;
  TTracks = class;
  TComposition = class;
  TVideoComposition = class;
  TAudioComposition = class;

  TTimecodeBar = class;
  TGroupBar = class;
  TVideoGroupBar = class;
  TAudioGroupBar = class;
  TCompositionBar = class;
  TVideoCompositionBar = class;
  TAudioCompositionBar = class;
  TControlBar = class;

  TInplaceEdit = class;

  THorzScrollThread = class;

  TWMTimeLine = class;

  TTrackDragOverEvent = procedure(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean) of object;
  TTrackDragDropEvent = procedure(Sender, Source: TObject; X, Y: Integer) of object;

  TTrackTrimOverEvent = procedure(Sender: TObject; X, Y: Integer) of object;
  TTrackTrimDropEvent = procedure(Sender: TObject; X, Y: Integer) of object;

  TTLFrameNumberNotifyEvent = procedure(Sender: TObject; FrameNumber: Integer) of object;
  TVideoGroupDrawEvent = procedure(Sender: TObject; Panel: TVideoComposition;
    Index: Integer) of object;
  TAudioGroupDrawEvent = procedure(Sender: TObject; Panel: TAudioComposition;
    Index: Integer) of object;
  TTLScrollEvent = procedure(Sender: TObject; Message: TWMHScroll) of object;

  TTLZoomChangeEvent = procedure(Sender: TObject; Position: Integer) of object;

  THitTest = (htVideoBlank, htAudioBlank, htVideoComp, htAudioComp, htVideoScroll, htAudioScroll,
              htVideoBarBlank, htAudioBarBlank, htVideoCompBar, htAudioCompBar,
              htGroupBarVertSplit, htGroupVertSplit, htVideoCompSplit, htAudioCompSplit, htCompHorzSplit,
              htTrackHead, htTrackTail, htTransitionHead, htTransitionTail,
              htHorzScroll, htTimecodeBar, htTimeZone, htControlBar, htRail, htRailLine,
              htToLeft, htToRight, htToTop, htToBottom, htNowhere);

  THitTests = set of THitTest;

  TCompositionStyle = (csExpand, csCollapse);
  TVideoDisplayStyle = (vsHeadOnly, vsHeadTail, vsFrames, vsNameOnly);
  TAudioDisplayStyle = (asWaveForm, asNameOnly);

  TCompositionInfo = record
    CompositionBar: TCompositionBar;
    Composition: TComposition;
  end;
  PCompositionInfo = ^TCompositionInfo;

  TThumbnailDrawInfo = record
    X, Y, W, H: Integer;
    Bitmap: TBitmap;
  end;
  PThumbnailDrawInfo = ^TThumbnailDrawInfo;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMTimeLine = class(TCustomControl)
  private
    { Private declarations }
    FCompositionBarProperty: TCompositionBarProperty;
    FZoomBarProperty: TZoomBarProperty;

    FTimeZone: TTimeZone;
    FTimeZoneProperty: TTimeZoneProperty;
    FHorzScrollThread: THorzScrollThread;

    FAspectRatioX: Word;
    FAspectRatioY: Word;
    FResolutionX: Word;
    FResolutionY: Word;

    FChannels: Word;
    FSamplesPerSec: Cardinal;
    FBitsPerSample: Word;

    FWorkAreaVisible: Boolean;
    FSaveHeight: Integer;
    FHorzScrollWidth: Integer;
    FHorzScrollHeight: Integer;
    FVertScrollWidth: Integer;
    FVertScrollHeight: Integer;

    FLineDC: HDC;
    FLineBrush: TBrush;
    FLinePrevBrush: HBrush;
    FLineBitmap: TBitmap;
    FLineDrawed: Boolean;

    FRailDC: HDC;
    FRailBrush: TBrush;
    FRailPrevBrush: HBrush;
    FRailBitmap: TBitmap;
    FRailLineBitmap: TBitmap;
    FRailDrawed: Boolean;
    FRailDrawPossible: Boolean;
    FRailRect: TRect;
    FRailLineRect: TRect;
    FRailXPos: Integer;
    FRailInnered: Boolean;
    FRailPainted: Boolean;

    FTimeZonePainted: Boolean;

    FDragSelectRect: TRect;
    FDragSelectDC: HDC;
    FDragSelectBrush: TBrush;
    FDragSelectPrevBrush: HBrush;
    FDragSelectPossible: Boolean;
    FDragSelectMode: Boolean;
    FDragSelecting: Boolean;

    FDragDC: HDC;
    FDragBrush: TBrush;
    FDragPrevBrush: HBrush;
    FDragBitmap: TBitmap;
    FDragDrawed: Boolean;
    FDragObject: TDragObject;

    FTrimDC: HDC;
    FTrimBrush: TBrush;
    FTrimPrevBrush: HBrush;
    FTrimBitmap: TBitmap;
    FTrimDrawed: Boolean;

    FSplitDC: HDC;
    FSplitBrush: TBrush;
    FSplitPrevBrush: HBrush;
    FSplitYPos: Integer;
    FSplitXPos: Integer;

    FGroupDefaultHeight: Integer;
    FGroupHeightRate: Double;
    FGroupBarVertSplitRect: TRect;
    FGroupBarVertSplitInnered: Boolean;
    FGroupBarVertSplitEnabled: Boolean;

    FGroupVertSplitRect: TRect;
    FGroupVertSplitInnered: Boolean;
    FGroupVertSplitEnabled: Boolean;

    FCompVertSplitBar: TCompositionBar;
    FCompVertSplitInnered: Boolean;
    FVideoCompVertSplitEnabled: Boolean;
    FAudioCompVertSplitEnabled: Boolean;
    FNewCompHeight: Integer;

    FCompHorzSplitRect: TRect;
    FCompHorzSplitInnered: Boolean;
    FCompHorzSplitEnabled: Boolean;
    FNewCompWidth: Integer;

    FNowhereRect: TRect;

    FActivated: Boolean;
    FInActivated: Boolean;
    FClickActivated: Boolean;
    FDrawCompleted: Boolean;

    FFrameNumber: Integer;
    FMarkIn: Integer;
    FMarkOut: Integer;
    FFrameSelectEnabled: Boolean;

    FVideoCount: Integer;
    FAudioCount: Integer;
    FAudioChannelStereo: Boolean;

    FVideoCompositionList: TList;
    FAudioCompositionList: TList;

//    FRailControl: TRailControl;
    FDragControl: TDragControl;
    FVideoGroup: TVideoGroup;
    FAudioGroup: TAudioGroup;

    FTimecodeBar: TTimecodeBar;
    FVideoGroupBar: TVideoGroupBar;
    FAudioGroupBar: TAudioGroupBar;

    FControlBar: TControlBar;

//    FSelectedTracks: TTracks;
    FDragTrackPassible: Boolean;
//    FDragTracks: TTracks;
    FDragOrgRect: TRect;
    FDragSourceComp: TComposition;
    FDragTargetComp: TComposition;
    FDragSourcePoint: TPoint;
    FDragTargetPoint: TPoint;
    FDragHotSpotX: Integer;
    FDragSaveHotSpotX: Integer;
    FDragFrames: Integer;
    FDragXPos: Integer;
    FDragImage: TDragImageList;
    FDragLeftOffet: Integer;
    FDragRightOffset: Integer;
    FDragScrolled: Boolean;
    FDragX: Integer;
    FDragTracking: Boolean;

    FTrimTrack: TTrack;
    FTrimTrackPassible: Boolean;
    FTrimTrackType: TTrimTrackType;
    FTrimTracking: Boolean;
    FTrimScrolled: Boolean;

    FTrimTransitionPassible: Boolean;
    FTrimTransitioning: Boolean;
    FTrimTransition: TTransition;

    FSelectedTrackList: TList;
    FSelectedTransitionList: TList;
    FDragTrackList: TList;

    FClicked: Boolean;

    FSelectedVideoCompositionBar: TCompositionBar;
    FSelectedAudioCompositionBar: TCompositionBar;

    FNewAppProc, FOldAppProc: TFarProc;

    FMousePoint: TPoint;
    FViewSplitter: Boolean;

    FOnTrackDragOverEvent: TTrackDragOverEvent;
    FOnTrackDragDropEvent: TTrackDragDropEvent;

    FOnTrackTrimOverEvent: TTrackTrimOverEvent;
    FOnTrackTrimDropEvent: TTrackTrimDropEvent;

    FOnFrameNumberChangedEvent: TTLFrameNumberNotifyEvent;
    FOnMarkInSelectedEvent: TTLFrameNumberNotifyEvent;
    FOnMarkOutSelectedEvent: TTLFrameNumberNotifyEvent;

    FOnFrameNumberSelectedEvent: TTLFrameNumberNotifyEvent;
    FOnVideoGroupDrawEvent: TVideoGroupDrawEvent;
    FOnAudioGroupDrawEvent: TAudioGroupDrawEvent;
    FOnScrollEvent: TTLScrollEvent;
    FOnSizeChangedEvent: TNotifyEvent;
    FOnZoomChangeEvent: TTLZoomChangeEvent;
    FOnZoomPrevClickEvent: TNotifyEvent;
    FOnZoomNextClickEvent: TNotifyEvent;

    function GetTimeZoneProperty: TTimeZoneProperty;
    function GetCompositionBarProperty: TCompositionBarProperty;
    function GetZoomBarProperty: TZoomBarProperty;
    function GetVideoComposition(Index: Integer): TVideoComposition;
    function GetAudioComposition(Index: Integer): TAudioComposition;
    function GetVideoCompositionBar(Index: Integer): TVideoCompositionBar;
    function GetAudioCompositionBar(Index: Integer): TAudioCompositionBar;

    function GetHorzScrollPos: Integer;
    function GetHorzScrollMin: Integer;
    function GetHorzScrollMax: Integer;

    function GetVideoVertScrollPos: Integer;
    function GetVideoVertScrollMin: Integer;
    function GetVideoVertScrollMax: Integer;

    function GetAudioVertScrollPos: Integer;
    function GetAudioVertScrollMin: Integer;
    function GetAudioVertScrollMax: Integer;

//    function GetSelectedTracks: TTracks;

    function GetViewMinFrameNumber: Integer;
    function GetViewMaxFrameNumber: Integer;
    function GetMaxFrameNumber: Integer;

    function GetMinInPoint: Integer;
    function GetMaxOutPoint: Integer;

//    function GetSelectedTrack: TTrack;
//    function GetSelectedTransition: TTransition;

    procedure SetAspectRatioX(Value: Word);
    procedure SetAspectRatioY(Value: Word);

    procedure SetGroupDefaultHeight(const Value: Integer);
    procedure SetTimeZoneProperty(const Value: TTimeZoneProperty);
    procedure SetCompositionBarProperty(const Value: TCompositionBarProperty);
    procedure SetZoomBarProperty(const Value: TZoomBarProperty);
    procedure SetFrameNumber(const Value: Integer);
    procedure SetMarkIn(Value: Integer);
    procedure SetMarkOut(Value: Integer);
    procedure SetVideoCount(const Value: Integer);
    procedure SetAudioCount(const Value: Integer);
    procedure SetAudioChannelStereo(const Value: Boolean);
    procedure SetVideoComposition(Index: Integer; Value: TVideoComposition);
    procedure SetAudioComposition(Index: Integer; Value: TAudioComposition);
    procedure SetVideoCompositionBar(Index: Integer; Value: TVideoCompositionBar);
    procedure SetAudioCompositionBar(Index: Integer; Value: TAudioCompositionBar);
    procedure SetWorkAreaVisible(Value: Boolean);

    procedure SetDragSelectRect(Value: TRect);
//    procedure SetSelectedTracks(Value: TTracks);

    procedure IndexingVideoComposition;
    procedure IndexingAudioComposition;

    procedure CreateVideoComposition(ACount: Integer);
    procedure CreateAudioComposition(ACount: Integer);

    procedure UpdateScrollRange;

    procedure AllocateLineDC;
    procedure ReleaseLineDC;

    procedure WMCreate(var Message: TWMCreate); message WM_CREATE;
    procedure WMDestroy(var Message: TWMDestroy); message WM_DESTROY;
    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
    procedure CMExit(var Message: TCMExit); message CM_EXIT;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
  protected
    { Protected declarations }
    procedure Paint; override;

    procedure AdjustClientRect(var Rect: TRect); override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure DestroyWindowHandle; override;
    procedure NewAppWndProc(var Message: TMessage);

    procedure ClearTrackGap;
    procedure CheckingTrackGap(X, Y: Integer);
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;

    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;

    procedure DragSelectePossibleAll(Value: Boolean);
    procedure DragTrackSelect(ANewSelect: Boolean);

    procedure DrawLinePrev;
    procedure DrawLineNext;

    procedure DrawRailPrev;
    procedure DrawRailNext;

    procedure DrawDragSelectRect;

    procedure DrawDragLinePrev;
    procedure DrawDragLineNext;

    procedure DrawTrackTrimRect;
    procedure DrawTransitionTrimRect;

    procedure DrawVertSplit;
    procedure CalcGroupVertSplitSize(Y: Integer);
    procedure CalcCompVertSplitSize(Y: Integer);

    procedure DrawHorzSplit;
    procedure CalcCompHorzSplitSize(X: Integer);

    function GetDragRect: TRect;
    procedure CreateDragImage(ARect: TRect);
    procedure DoStartDrag(var DragObject: TDragObject); override;

    procedure DoDragEnter(Source: TObject; X, Y: Integer);
    procedure DoDragOver(Source: TDragObject; X, Y: Integer; CanDrop: Boolean);
    procedure DoDragDrop(Source: TObject; X, Y: Integer);
    procedure DoDragCancel(Source: TObject; X, Y: Integer);
    procedure DoDragLeave(Source: TObject; X, Y: Integer);
    procedure DoEndDrag(Target: TObject; X, Y: Integer); override;
    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;
    function FindTrackByGUID(ATrackGUID: TGUID): TTrack;

    procedure DoStartTrimTrack(X, Y: Integer);
    procedure DoTrimTrackOver(X, Y: Integer);
    procedure DoTrimTrackDrop(X, Y: Integer);
    procedure DoEndTrimTrack(X, Y: Integer);

    procedure DoStartTrimTransition(X, Y: Integer);
    procedure DoTrimTransitionOver(X, Y: Integer);
    procedure DoTrimTransitionDrop(X, Y: Integer);
    procedure DoEndTrimTransition(X, Y: Integer);

    procedure KeyDown(var Key: Word; Shift: TShiftState); override;

    property VideoCompositionList: TList read FVideoCompositionList;
    property AudioCompositionList: TList read FAudioCompositionList;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Invalidate; override;

    function AddVideoComposition: TComposition;
    function AddAudioComposition: TComposition;
    function InsertAudioComposition(AIndex: Integer): TComposition;
    function InsertVideoComposition(AIndex: Integer): TComposition;
    procedure DeleteVideoComposition(AIndex: Integer);
    procedure DeleteAudioComposition(AIndex: Integer);

    function GetVideoCompositionHeight: Integer;
    function GetAudioCompositionHeight: Integer;

    function GetVideoCompositionBarHeight: Integer;
    function GetAudioCompositionBarHeight: Integer;

    function GetFrameNumberFromXPos(X: Integer): Integer;
    function GetXPosFromFrameNumber(F: Integer): Integer;

    function GetHitTestInfoAt(X, Y: Integer): THitTests;
    function GetCompositionAt(X, Y: Integer): TComposition;
    function GetCompositionBarAt(X, Y: Integer): TCompositionBar;
    function MoveDragComp(ATrack: TTrack; ACount: Integer): Boolean;
    function GetGapComp(ASrcComp, ADestComp: TComposition): Integer;

    function GetDragMinVideoComp: TComposition;
    function GetDragMinAudioComp: TComposition;
    function GetDragGapComp(ASrcComp, ADestComp: TComposition): Integer;

    function GetDragMinComp(AComp: TComposition): TComposition;
    function GetDragMaxComp(AComp: TComposition): TComposition;

    function GetTrackAt(X, Y: Integer): TTrack;
    function TrackInRect(ATrack: TTrack; ARect: TRect): Boolean;
    procedure TrackSeletedAll(Value: Boolean);

    function GetTransitionAt(X, Y: Integer): TTransition;
    procedure TransitionSeletedAll(Value: Boolean);

//    procedure GapSeletedAll(Value: Boolean);

    procedure ZoomToFit;
    procedure ViewSplitter;
    procedure ViewAreaRepaint;

    procedure ExternalDragTracksImport;

    property FrameNumber: Integer read FFrameNumber write SetFrameNumber;
    property MarkIn: Integer read FMarkIn write SetMarkIn;
    property MarkOut: Integer read FMarkOut write SetMarkOut;
    property MinInPoint: Integer read GetMinInPoint;
    property MaxOutPoint: Integer read GetMaxOutPoint;

    property FrameSelectEnabled: Boolean read FFrameSelectEnabled write FFrameSelectEnabled;

    property AspectRatioX: Word read FAspectRatioX write SetAspectRatioX;
    property AspectRatioY: Word read FAspectRatioY write SetAspectRatioY;
    property ResolutionX: Word read FResolutionX write FResolutionX;
    property ResolutionY: Word read FResolutionY write FResolutionY;

    property Channels: Word read FChannels write FChannels;
    property SamplesPerSec: Cardinal read FSamplesPerSec write FSamplesPerSec;
    property BitsPerSample: Word read FBitsPerSample write FBitsPerSample;

    property TimeZone: TTimeZone read FTimeZone;
    property VideoGroup: TVideoGroup read FVideoGroup;
    property AudioGroup: TAudioGroup read FAudioGroup;
    property TimecodeBar: TTimecodeBar read FTimecodeBar;
    property VideoGroupBar: TVideoGroupBar read FVideoGroupBar;
    property AudioGroupBar: TAudioGroupBar read FAudioGroupBar;
    property ControlBar: TControlBar read FControlBar;

    property GroupDefaultHeight: Integer read FGroupDefaultHeight write SetGroupDefaultHeight;
    property GroupBarVertSplitEnabled: Boolean read FGroupBarVertSplitEnabled write FGroupBarVertSplitEnabled;
    property GroupVertSplitEnabled: Boolean read FGroupVertSplitEnabled write FGroupVertSplitEnabled;
    property VideoCompVertSplitEnabled: Boolean read FVideoCompVertSplitEnabled write FVideoCompVertSplitEnabled;
    property AudioCompVertSplitEnabled: Boolean read FAudioCompVertSplitEnabled write FAudioCompVertSplitEnabled;
    property CompHorzSplitEnabled: Boolean read FCompHorzSplitEnabled write FCompHorzSplitEnabled;

    property VideoCompositions[Index: Integer]: TVideoComposition read GetVideoComposition write SetVideoComposition; default;
    property AudioCompositions[Index: Integer]: TAudioComposition read GetAudioComposition write SetAudioComposition;

    property VideoCompositionBars[Index: Integer]: TVideoCompositionBar read GetVideoCompositionBar write SetVideoCompositionBar;
    property AudioCompositionBars[Index: Integer]: TAudioCompositionBar read GetAudioCompositionBar write SetAudioCompositionBar;

    property RailXPos: Integer read FRailXPos write FRailXPos;
    property RailDrawPossible: Boolean read FRailDrawPossible write FRailDrawPossible default False;

    property HorzScrollPos: Integer read GetHorzScrollPos;
    property HorzScrollMin: Integer read GetHorzScrollMin;
    property HorzScrollMax: Integer read GetHorzScrollMax;

    property VideoVertScrollPos: Integer read GetVideoVertScrollPos;
    property VideoVertScrollMin: Integer read GetVideoVertScrollMin;
    property VideoVertScrollMax: Integer read GetVideoVertScrollMax;

    property AudioVertScrollPos: Integer read GetAudioVertScrollPos;
    property AudioVertScrollMin: Integer read GetAudioVertScrollMin;
    property AudioVertScrollMax: Integer read GetAudioVertScrollMax;

    property DragSelecting: Boolean read FDragSelecting;
    property DragSelectRect: TRect read FDragSelectRect write SetDragSelectRect;
    property TrimTracking: Boolean read FTrimTracking;
    property TrimTransitioning: Boolean read FTrimTransitioning;

//    property SelectedTracks: TTracks read GetSelectedTracks;// write SetSelectedTracks;
//    property DragTracks: TTracks read FDragTracks;

    property SelectedTrackList: TList read FSelectedTrackList;
    property DragTrackList: TList read FDragTrackList;

//    property SelectedTrack: TTrack read GetSelectedTrack;
//    property SelectedTransition: TTransition read GetSelectedTransition;

    property ViewMinFrameNumber: Integer read GetViewMinFrameNumber;
    property ViewMaxFrameNumber: Integer read GetViewMaxFrameNumber;
    property MaxFrameNumber: Integer read GetMaxFrameNumber;

    property DragTracking: Boolean read FDragTracking;

    property SelectedVideoCompositionBar: TCompositionBar read FSelectedVideoCompositionBar;
    property SelectedAudioCompositionBar: TCompositionBar read FSelectedAudioCompositionBar;
  published
    { Published declarations }
    property Align;
    property Anchors;
    property Color;
    property Font;
    property ParentFont;
    property ShowHint default False;
    property TabStop;
    property Visible;

    property OnClick;
    property OnConstrainedResize;
    property OnContextPopup;
    property OnDblClick;
    property OnDragOver;
    property OnDragDrop;
    property OnEndDock;
    property OnEndDrag;
    property OnMouseActivate;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheel;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnResize;
    property OnStartDock;
    property OnStartDrag;

//    property Color;

    property TimeZoneProperty: TTimeZoneProperty read GetTimeZoneProperty write SetTimeZoneProperty;
    property CompositionBarProperty: TCompositionBarProperty read GetCompositionBarProperty write SetCompositionBarProperty;
    property ZoomBarProperty: TZoomBarProperty read GetZoomBarProperty write SetZoomBarProperty;
    property VideoCount: Integer read FVideoCount write SetVideoCount default 0;
    property AudioCount: Integer read FAudioCount write SetAudioCount default 0;
    property AudioChannelStereo: Boolean read FAudioChannelStereo write SetAudioChannelStereo default True;
    property WorkAreaVisible: Boolean read FWorkAreaVisible write SetWorkAreaVisible;

    property OnTrackDragOverEvent: TTrackDragOverEvent read FOnTrackDragOverEvent write FOnTrackDragOverEvent;
    property OnTrackDragDropEvent: TTrackDragDropEvent read FOnTrackDragDropEvent write FOnTrackDragDropEvent;

    property OnTrackTrimOverEvent: TTrackTrimOverEvent read FOnTrackTrimOverEvent write FOnTrackTrimOverEvent;
    property OnTrackTrimDropEvent: TTrackTrimDropEvent read FOnTrackTrimDropEvent write FOnTrackTrimDropEvent;

    property OnFrameNumberChangedEvent: TTLFrameNumberNotifyEvent read FOnFrameNumberChangedEvent write FOnFrameNumberChangedEvent;
    property OnMarkInSelectedEvent: TTLFrameNumberNotifyEvent read FOnMarkInSelectedEvent write FOnMarkInSelectedEvent;
    property OnMarkOutSelectedEvent: TTLFrameNumberNotifyEvent read FOnMarkOutSelectedEvent write FOnMarkOutSelectedEvent;

    property OnFrameNumberSelectedEvent: TTLFrameNumberNotifyEvent read FOnFrameNumberSelectedEvent write FOnFrameNumberSelectedEvent;
    property OnVideoGroupDrawEvent: TVideoGroupDrawEvent read FOnVideoGroupDrawEvent write FOnVideoGroupDrawEvent;
    property OnAudioGroupDrawEvent: TAudioGroupDrawEvent read FOnAudioGroupDrawEvent write FOnAudioGroupDrawEvent;
    property OnScrollEvent: TTLScrollEvent read FOnScrollEvent write FOnScrollEvent;
    property OnSizeChangedEvent: TNotifyEvent read FOnSizeChangedEvent write FOnSizeChangedEvent;
    property OnZoomChangeEvent: TTLZoomChangeEvent read FOnZoomChangeEvent write FOnZoomChangeEvent;
    property OnZoomPrevClickEvent: TNotifyEvent read FOnZoomPrevClickEvent write FOnZoomPrevClickEvent;
    property OnZoomNextClickEvent: TNotifyEvent read FOnZoomNextClickEvent write FOnZoomNextClickEvent;
  end;

  TTimeZoneProperty = class(TPersistent)
  private
    FTimeLine: TWMTimeLine;

    FHeight: Integer;
    FSaveHeightWorkArea: Integer;
    FSaveHeightVisible: Integer;
    FFrameCount: Integer;
    FFrameRate: Double;
    FFrameStep: Integer;
    FFrameGap: Integer;
    FFrameSkip: Integer;

    FBarGap: Integer;
    FBarLarge: Integer;
    FBarSmall: Integer;
    FBarColor: TColor;

    FColor: TColor;
    FColorTo: TColor;

    FFont: TFont;

    FRailImage: TPicture;

    FSnap: Boolean;
    FVisible: Boolean;

    procedure SetHeight(Value: Integer);

    procedure SetFrameCount(Value: Integer);
    procedure SetFrameRate(Value: Double);
    procedure SetFrameStep(Value: Integer);
    procedure SetFrameGap(Value: Integer);
    procedure SetFrameSkip(Value: Integer);

    procedure SetBarGap(Value: Integer);
    procedure SetBarLarge(Value: Integer);
    procedure SetBarSmall(Value: Integer);
    procedure SetBarColor(Value: TColor);

    procedure SetColor(Value: TColor);
    procedure SetColorTo(Value: TColor);
    procedure SetFont(Value: TFont);

    procedure SetRailImage(Value: TPicture);
    procedure SetSnap(Value: Boolean);
    procedure SetVisible(Value: Boolean);

    procedure FontChanged(Sender: TObject);
  public
    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property TimeLine: TWMTimeLine read FTimeLine;
  published
    property Height: Integer read FHeight write SetHeight;

    property FrameCount: Integer read FFrameCount write SetFrameCount;
    property FrameRate: Double read FFrameRate write SetFrameRate;
    property FrameStep: Integer read FFrameStep write SetFrameStep;
    property FrameGap: Integer read FFrameGap write SetFrameGap;
    property FrameSkip: Integer read FFrameSkip write SetFrameSkip;

    property BarGap: Integer read FBarGap write SetBarGap;
    property BarLarge: Integer read FBarLarge write SetBarLarge;
    property BarSmall: Integer read FBarSmall write SetBarSmall;
    property BarColor: TColor read FBarColor write SetBarColor;

    property Color: TColor read FColor write SetColor;
    property ColorTo: TColor read FColorTo write SetColorTo;
    property Font: TFont read FFont write SetFont;

    property RailImage: TPicture read FRailImage write SetRailImage;

    property Snap: Boolean read FSnap write SetSnap default True;
    property Visible: Boolean read FVisible write SetVisible;
  end;

  TCompositionBarProperty = class(TPersistent)
  private
    FTimeLine: TWMTimeLine;

    FMinWidth: Integer;
    FMaxWidth: Integer;
    FMinHeight: Integer;
    FMaxHeight: Integer;
    FWidth: Integer;
    FSaveWidth: Integer;
    FCaptionHeight: Integer;

    FColor: TColor;
    FSelectedColor: TColor;
    FVisible: Boolean;
    FFont: TFont;
    FTimecodeBarFont: TFont;

    FLineHorzColor: TColor;
    FLineVertColor: TColor;

    procedure SetMinWidth(Value: Integer);
    procedure SetMaxWidth(Value: Integer);
    procedure SetMinHeight(Value: Integer);
    procedure SetMaxHeight(Value: Integer);
    procedure SetWidth(Value: Integer);
    procedure SetCaptionHeight(Value: Integer);

    procedure SetColor(Value: TColor);
    procedure SetSelectedColor(Value: TColor);
    procedure SetVisible(Value: Boolean);
    procedure SetFont(Value: TFont);
    procedure SetTimecodeBarFont(Value: TFont);

    procedure SetLineHorzColor(Value: TColor);
    procedure SetLineVertColor(Value: TColor);

    procedure FontChanged(Sender: TObject);
    procedure TimecodeBarFontChanged(Sender: TObject);
  public
    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property TimeLine: TWMTimeLine read FTimeLine;
  published
    property MinWidth: Integer read FMinWidth write SetMinWidth;
    property MaxWidth: Integer read FMaxWidth write SetMaxWidth;
    property MinHeight: Integer read FMinHeight write SetMinHeight;
    property MaxHeight: Integer read FMaxHeight write SetMaxHeight;
    property Width: Integer read FWidth write SetWidth;
    property CaptionHeight: Integer read FCaptionHeight write SetCaptionHeight;

    property Color: TColor read FColor write SetColor;
    property SelectedColor: TColor read FSelectedColor write SetSelectedColor;
    property Visible: Boolean read FVisible write SetVisible;
    property Font: TFont read FFont write SetFont;
    property TimecodeBarFont: TFont read FTimecodeBarFont write SetTimecodeBarFont;

    property LineHorzColor: TColor read FLineHorzColor write SetLineHorzColor;
    property LineVertColor: TColor read FLineVertColor write SetLineVertColor;
  end;

  TZoomBarProperty = class(TPersistent)
  private
    FTimeLine: TWMTimeLine;

    FMin: Integer;
    FMax: Integer;
    FPosition: Integer;
    procedure SetMin(Value: Integer);
    procedure SetMax(Value: Integer);
    procedure SetPosition(Value: Integer);
  public
    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property TimeLine: TWMTimeLine read FTimeLine;
  published
    property Min: Integer read FMin write SetMin;
    property Max: Integer read FMax write SetMax;
    property Position: Integer read FPosition write SetPosition;
  end;

  TTimeZone = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FClicked: Boolean;

    function GetDisplayRect: TRect;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
  protected
    { Protected declarations }
    procedure DrawTime;
    procedure DrawVideoTrackOutput(ACanvas: TCanvas);
    procedure DrawRail;
    procedure Paint; override;
  public
    { Public declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
    property DisplayRect: TRect read GetDisplayRect;
  published
    { Published declarations }
  end;

  TRailControl = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FFrameNumber: Integer;

    function GetDisplayRect: TRect;
    procedure SetFrameNumber(Value: Integer);

    procedure SetPosition;
    procedure MakeTransparentArea(ALeft: Integer);

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    procedure Paint; override;
    procedure CreateParams(var Params: TCreateParams); override;

    constructor Create(ATimeLine: TWMTimeLine); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
  public
    { Public declarations }
    property DisplayRect: TRect read GetDisplayRect;
    property FrameNumber: Integer read FFrameNumber write SetFrameNumber;
  published
    { Published declarations }
  end;

  TDragControl = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;

    function GetDisplayRect: TRect;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
  protected
    { Protected declarations }
    procedure Paint; override;
    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;

    constructor Create(ATimeLine: TWMTimeLine); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
  public
    { Public declarations }
    property DisplayRect: TRect read GetDisplayRect;
  published
    { Published declarations }
  end;

  TGroup = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FGroupBar: TGroupBar;
    FVScrollPos: Integer;
    FVScrollMin: Integer;
    FVScrollMax: Integer;

    function GetDisplayRect: TRect;
    function GetMinInPoint: Integer; virtual;
    function GetMaxOutPoint: Integer; virtual;

    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;
    procedure AdjustComposition; virtual;

    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;

    constructor Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
    property VScrollPos: Integer read FVScrollPos;
    property VScrollMin: Integer read FVScrollMin;
    property VScrollMax: Integer read FVScrollMax;
    property MinInPoint: Integer read GetMinInPoint;
    property MaxOutPoint: Integer read GetMaxOutPoint;
  public
    { Public declarations }
    property DisplayRect: TRect read GetDisplayRect;
  published
    { Published declarations }
  end;

  TVideoGroup = class(TGroup)
  private
    { Private declarations }
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;

    constructor Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar); override;
    destructor Destroy; override;

    function GetMinInPoint: Integer; override;
    function GetMaxOutPoint: Integer; override;
  public
    { Public declarations }
    procedure AdjustComposition; override;

    property TimeLine;
    property MinInPoint;
    property MaxOutPoint;
    property DisplayRect;
  published
    { Published declarations }
  end;

  TAudioGroup = class(TGroup)
  private
    { Private declarations }
    FHorzScrollPos: Integer;
    FHorzScrollMin: Integer;
    FHorzScrollMax: Integer;

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;

    constructor Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar); override;
    destructor Destroy; override;

    function GetMinInPoint: Integer; override;
    function GetMaxOutPoint: Integer; override;
  public
    { Public declarations }
    procedure AdjustComposition; override;

    property TimeLine;
    property MinInPoint;
    property MaxOutPoint;
    property DisplayRect;
  published
    { Published declarations }
  end;

  TThumbnail = class(TCollectionItem)
  private
    FFrameNumber: Integer;
    FBitmap: TBitmap;

    procedure SetFrameNumber(Value: Integer);
    procedure SetBitmap(Value: TBitmap);
  protected
    procedure SetIndex(Value: Integer); override;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;

    property FrameNumber: Integer read FFrameNumber write SetFrameNumber;
    property Bitmap: TBitmap read FBitmap write SetBitmap;
  end;

  TThumbnailClass = class of TThumbnail;

  TThumbnails = class(TCollection)
  private
    FMediaProperty: TMediaProperty;
    FHeight: Integer;

    function GetThumbnail(Index: Integer): TThumbnail;

    procedure SetHeight(Value: Integer);
    procedure SetThumbnail(Index: Integer; Value: TThumbnail);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AMediaProperty: TMediaProperty; AHeight: Integer; AThumbnailClass: TThumbnailClass);
    function Add: TThumbnail;
    procedure Delete(Index: Integer);

    property Height: Integer read FHeight write SetHeight;
    property Items[Index: Integer]: TThumbnail read GetThumbnail write SetThumbnail; Default;
  end;

  TRiffChunk = packed record
    Signature: array[0..3] of AnsiChar;
    ChunkSize: DWORD;  // filesize - 8
    Format:    array[0..3] of AnsiChar;
  end;

  TFmtSubChunk = packed record
    ID:            array[0..3] of AnsiChar;
    Size:          DWORD;
    AudioFmt:      Word;
    Channels:      Word;
    SampleRate:    DWORD;
    ByteRate:      DWORD;
    BlockAlign:    Word;
    BitsperSample: Word;
  end;

  TDataSubChunk = packed record
    ID:   array[0..3] of AnsiChar;
    Size: DWORD;
  end;

  TDoubleArray = array of Double;
  TDoubleChannelArray = array of TDoubleArray;

  TWaveformCreateStartEvent = procedure(Sender: TObject) of object;
  TWaveformCreateProgressEvent = procedure(Sender: TObject; APercent: Word; AFrameNumber: Integer) of object;
  TWaveformCreateCompletedEvent = procedure(Sender: TObject) of object;

  TMediaPropertyType = (mtUnknown, mtSequence, mtVideoAndAudio, mtVideo, mtAudio, mtImage);
  TMediaProperty = class(TPersistent)
  private
    FMediaDet: IMediaDet;

    FMediaPropertyType: TMediaPropertyType;
    FFileName: String;
    FOrgFileName: String;
    FDisplayName: String;
    FWaveformFileName: String;

    FStreamCount: Integer;
    FStreamLength: Double;

    FCheckStart: Boolean;
    FStartPos: TReferenceTime;
    FStartFrame: Integer;
    FMediaDuration: TReferenceTime;

    FFrameRate: Double;
    FFrameCount: Integer;
    FAspectRatioX: Word;
    FAspectRatioY: Word;
    FPixelAspectRatio: Double;
    FPosterFrame: Integer;
    FPosterImage: TBitmap;
    FOriginImage: TBitmap;

    FHasVideo: Boolean;
    FHasAudio: Boolean;
    FIsWave: Boolean;

    FBitmapInfoHeader: TBitmapInfoHeader;
    FWaveFormatEx: TWaveFormatExtensible;
    FWaveformFactor: Double;
    FWaveformAutoCreate: Boolean;
    FWaveformFormat: TWaveFormatExtensible;
    FWaveformBitsPerSample: Integer;
    FWaveformValidBitsPerSample: Integer;
    FWaveformStream: TMemoryStream;//Pointer;//TDoubleChannelArray;
    FWaveformUnsignedRange, FWaveformMaxAvailableSignedValue: Int64;
    FWaveformFullScaleDB: Double;
    FWaveformDuration: Double;

    FSamplesPerBlock: Integer;
    FImportWaveCompleted: Boolean;
    FImportWaveFailed: Boolean;

    FOnWaveformCreateStartEvent: TWaveformCreateStartEvent;
    FOnWaveformCreateProgressEvent: TWaveformCreateProgressEvent;
    FOnWaveformCreateCompletedEvent: TWaveformCreateCompletedEvent;

    function GetThumbnails(AHeight, AFrameNumber: Integer): TBitmap;

    procedure SetFileName(Value: String);
    procedure SetDisplayName(Value: String);
    procedure SetProperties;
    procedure SetThumbnails(AHeight, AFrameNumber: Integer; Value: TBitmap);
    procedure SetPixelAspectRatio(Value: Double);
    procedure SetWaveFormatEx(Value: TWaveFormatExtensible);
    procedure SetWaveformFactor(Value: Double);
    procedure SetWaveformFormat(Value: TWaveFormatExtensible);
  public
    FWaveformMaxData: TDoubleArray;
    FThumbnailList: TList;
    FWaveCreateThread: TWaveCreateThread;

    constructor Create; overload;
    constructor Create(AFileName: String; AWaveformAutoCreate: Boolean = True; ACheckStart: Boolean = True); overload;
//    constructor Create(ATrack: TTrack); overload;
    destructor Destroy; override;

//    procedure Init;

    function GetPixelAspectRatio(const Width, Height: Integer): Double;

    procedure Assign(Source: TPersistent); override;
    procedure ClearThumbnailList;
    procedure GetBitmap(ABitmap: TBitmap; AFrameNumber, AWidth, AHeight: Integer);
    procedure WriteBitmap(AFileName: String; AFrameNumber, AWidth, AHeight: Integer);
    procedure SetPosterImage(APosterFrame, AWidth, AHeight: Integer);
    procedure ImportWaveformData;
    function ReadWaveformStream(AChannel, ABlock: Integer): Double;
    function WriteWaveformStream(ADataBuf: Pointer; ADataSize: Integer): Integer;
    procedure SetWaveformMaxData;
    procedure SetWaveformData;
    procedure SaveWaveformStream;

    property Thumbnails[AHeight, AIndex: Integer]: TBitmap read GetThumbnails write SetThumbnails;
    property WaveformStream: TMemoryStream read FWaveformStream;
    property WaveformDuration: Double read FWaveformDuration;
    property SamplesPerBlock: Integer read FSamplesPerBlock;
  published
    property MediaDet: IMediaDet read FMediaDet;
    property FileName: String read FFileName write SetFileName;
    property OrgFileName: String read FOrgFileName;
    property DisplayName: String read FDisplayName write SetDisplayName;
    property WaveformFileName: String read FWaveformFileName;

    property StreamCount: Integer read FStreamCount;
    property StreamLength: Double read FStreamLength;

    property CheckStart: Boolean read FCheckStart write FCheckStart;
    property StartPos: TReferenceTime read FStartPos;
    property StartFrame: Integer read FStartFrame;
    property MediaDuration: TReferenceTime read FMediaDuration;

    property FrameRate: Double read FFrameRate write FFrameRate;
    property FrameCount: Integer read FFrameCount write FFrameCount;
    property PosterFrame: Integer read FPosterFrame;
    property PosterImage: TBitmap read FPosterImage;
    property OriginImage: TBitmap read FOriginImage;

    property BitmapInfoHeader: TBitmapInfoHeader read FBitmapInfoHeader;
    property AspectRatioX: Word read FAspectRatioX;
    property AspectRatioY: Word read FAspectRatioY;
    property PixelAspectRatio: Double read FPixelAspectRatio write SetPixelAspectRatio;
    property WaveFormatEx: TWaveFormatExtensible read FWaveFormatEx write SetWaveFormatEx;
    property WaveformFormat: TWaveFormatExtensible read FWaveformFormat write SetWaveformFormat;

    property MediaPropertyType: TMediaPropertyType read FMediaPropertyType write FMediaPropertyType;
    property HasVideo: Boolean read FHasVideo write FHasVideo;
    property HasAudio: Boolean read FHasAudio write FHasAudio;
    property IsWave: Boolean read FIsWave;
//    property WaveformData: Pointer read FWaveformData;
//    property WaveformData: TDoubleChannelArray read FWaveformData;
    property WaveformAutoCreate: Boolean read FWaveformAutoCreate write FWaveformAutoCreate;
    property WaveformMaxData: TDoubleArray read FWaveformMaxData;

    property ImportWaveCompleted: Boolean read FImportWaveCompleted;
    property ImportWaveFailed: Boolean read FImportWaveFailed;

    property OnWaveformCreateStartEvent: TWaveformCreateStartEvent read FOnWaveformCreateStartEvent write FOnWaveformCreateStartEvent;
    property OnWaveformCreateProgressEvent: TWaveformCreateProgressEvent read FOnWaveformCreateProgressEvent write FOnWaveformCreateProgressEvent;
    property OnWaveformCreateCompletedEvent: TWaveformCreateCompletedEvent read FOnWaveformCreateCompletedEvent write FOnWaveformCreateCompletedEvent;
  end;

  TThumbnailThread = class(TThread)
  private
    FTrack: TTrack;
    FCriticalSection: TCriticalSection;

    FExecuteEvent: THandle;
    FCompleteEvent: THandle;

    FWidth: Integer;
    FHeight: Integer;
    FFrameNumber: Integer;

    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(ATrack: TTrack); virtual;
    destructor Destroy; override;

    procedure CreateThumbnail(AFrameNumber, AWidth, AHeight: Integer);
  end;

  TWaveCreateThread = class(TThread)
  private
    FMediaProperty: TMediaProperty;

    FFilterGraph: TWMFilterGraph;
    FMediaSeeking: IMediaSeeking;
    FMediaEvent: IMediaEvent;

    FFileSourceAsync: TWMFilter;
    FACMWrapper: IBaseFilter;
    FWavformDest: TWMFilter;
    FFileWriter: TWMFilter;
    FNullRenderer: TWMFilter;

//    FWaveformDataBuf: TDoubleChannelArray;

//    FHR: HResult;

    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(AMediaProperty: TMediaProperty); virtual;
    destructor Destroy; override;
  end;

  TTransitionType = (trHead, trTail);
  TTransition = class(TPersistent)
  private
    FTransitionType: TTransitionType;

    FTrack: TTrack;
    FDuration: Integer;
    FDragDuration: Integer;
    FSelected: Boolean;

    function GetDisplayRect: TRect;
    function GetDragRect: TRect;

    function GetOrgDisplayRect: TRect;
    function GetOrgDragRect: TRect;

    procedure SetDuration(Value: Integer);
    procedure SetSelected(const Value: Boolean);
  public
    constructor Create(ATransitionType: TTransitionType; ATrack: TTrack; ADuration: Integer);
    destructor Destroy; override;
  public
    property TransitionType: TTransitionType read FTransitionType;
    property Track: TTrack read FTrack;
    property Duration: Integer read FDuration write SetDuration;
    property DragDuration: Integer read FDragDuration;

    property DisplayRect: TRect read GetDisplayRect;
    property DragRect: TRect read GetDragRect;

    property OrgDisplayRect: TRect read GetOrgDisplayRect;
    property OrgDragRect: TRect read GetOrgDragRect;

    property Selected: Boolean read FSelected write SetSelected;
  end;

  TTrackType = (ttVideo, ttAudio);
  TTrack = class(TCollectionItem)
  private
    FTrackType: TTrackType;
    FTrackGUID: TGUID;

    FMediaProperty: TMediaProperty;

    // Audio Channel
    FAudioChannelStereo: Boolean;
    FAudioChannel1: Word;
    FAudioChannel2: Word;

    // Unit is frame
    FInPoint: Integer;
    FOutPoint: Integer;
    FDuration: Integer;

    FOrgInPoint: Integer;
    FOrgOutPoint: Integer;
    FOrgDuration: Integer;

    FSelected: Boolean;
    FSelectPossible: Boolean;
    FDragSelect: Boolean;

    FDragSourceComp: TComposition;
    FDragTargetComp: TComposition;
    FDragTargetIndex: Integer;

    FDragInPoint: Integer;
    FDragOutPoint: Integer;

    FTransitionHead: TTransition;
    FTransitionTail: TTransition;

    FThumbnailThread: TThumbnailThread;

    FLinkedTrackGUID: TGUID;
    FLinkedTrack: TTrack;

    function GetMediaProperty: TMediaProperty;
    function GetDisplayRect: TRect;
    function GetDragRect: TRect;

    function GetOrgDisplayRect: TRect;
    function GetOrgDragRect: TRect;

    procedure SetMediaProperty(Value: TMediaProperty);
    procedure SetInPoint(const Value: Integer);
    procedure SetOutPoint(const Value: Integer);
    procedure SetDuration(const Value: Integer);

    procedure SetSelected(const Value: Boolean);
    procedure SetLinkedTrack(const Value: TTrack);
  protected
    function GetTimeLine: TWMTimeLine;
    function GetComposition: TComposition;
    procedure SetIndex(Value: Integer); override;

    procedure ImportMediaProperty;

    property DragSourceComp: TComposition read FDragSourceComp write FDragSourceComp;
    property DragTargetComp: TComposition read FDragTargetComp write FDragTargetComp;
    property DragTargetIndex: Integer read FDragTargetIndex write FDragTargetIndex;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    procedure AddTransition(ATransitionType: TTransitionType; ADuration: Integer);
    procedure DeleteTransition(ATransitionType: TTransitionType);

    property MediaProperty: TMediaProperty read GetMediaProperty write SetMediaProperty;
    property TimeLine: TWMTimeLine read GetTimeLine;
    property Composition: TComposition read GetComposition;
    property TrackType: TTrackType read FTrackType write FTrackType;
    property TrackGUID: TGUID read FTrackGUID;
    property AudioChannelStereo: Boolean read FAudioChannelStereo;
    property AudioChannel1: Word read FAudioChannel1;
    property AudioChannel2: Word read FAudioChannel2;

    property InPoint: Integer read FInPoint write SetInPoint;
    property OutPoint: Integer read FOutPoint write SetOutPoint;
    property Duration: Integer read FDuration write SetDuration;

    property OrgInPoint: Integer read FOrgInPoint write FOrgInPoint;
    property OrgOutPoint: Integer read FOrgOutPoint write FOrgOutPoint;
    property OrgDuration: Integer read FOrgDuration write FOrgDuration;

    property Selected: Boolean read FSelected write SetSelected;

    property DragInPoint: Integer read FDragInPoint;
    property DragOutPoint: Integer read FDragOutPoint;

    property DisplayRect: TRect read GetDisplayRect;
    property DragRect: TRect read GetDragRect;

    property OrgDisplayRect: TRect read GetOrgDisplayRect;
    property OrgDragRect: TRect read GetOrgDragRect;

    property TransitionHead: TTransition read FTransitionHead write FTransitionHead;
    property TransitionTail: TTransition read FTransitionTail write FTransitionTail;

    property LinkedTrackGUID: TGUID read FLinkedTrackGUID write FLinkedTrackGUID;
    property LinkedTrack: TTrack read FLinkedTrack write SetLinkedTrack;
  end;

  TTrackClass = class of TTrack;

  TTracks = class(TCollection)
  private
    FTimeLine: TWMTimeLine;
    FComposition: TComposition;
    function GetTrack(Index: Integer): TTrack;
    procedure SetTrack(Index: Integer; Value: TTrack);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(ATimeLine: TWMTimeLine; AComposition: TComposition; ATrackClass: TTrackClass);
    function Add: TTrack; overload;
    function Add(AMediaProperty: TMediaProperty): TTrack; overload;
    function Add(AMediaProperty: TMediaProperty; ATrackType: TTrackType): TTrack; overload;
    function Add(AMediaProperty: TMediaProperty; AAudioChannel1, AAudioChannel2: Word): TTrack; overload;
    procedure Delete(Index: Integer);

    property TimeLine: TWMTimeLine read FTimeLine;
    property Composition: TComposition read FComposition;
    property Items[Index: Integer]: TTrack read GetTrack write SetTrack; Default;
  end;

  TComposition = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FGroup: TGroup;
    FIndex: Integer;

    FCompositionBar: TCompositionBar;

    FTracks: TTracks;
    FSelectedTrack: TTrack;
    FSortTrackList: TList;

    FGapInPoint: Integer;
    FGapOutPoint: Integer;

    FCanvasBitmap: TBitmap;
    FReInvalidated: Boolean;

    function GetDisplayRect: TRect;
    function GetMinInPoint: Integer;
    function GetMaxOutPoint: Integer;

    procedure SetTracks(Value: TTracks);
    procedure SetSelectedTrack(Value: TTrack);
    procedure TrackSeletedAll(Value: Boolean);
    procedure TransitionSeletedAll(Value: Boolean);

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
  protected
    { Protected declarations }
//    procedure CreateParams(var Params: TCreateParams); override;
    procedure DrawMark(ACanvas: TCanvas); virtual;
    procedure DrawTrack(ACanvas: TCanvas; ATrack: TTrack); virtual;
    procedure Paint; override;

    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;

    constructor Create(AGroup: TGroup; AIndex: Integer); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
    property Group: TGroup read FGroup;
    property CompositionBar: TCompositionBar read FCompositionBar;
    property Tracks: TTracks read FTracks write SetTracks;
    property SelectedTrack: TTrack read FSelectedTrack write SetSelectedTrack;
    property SortTrackList: TList read FSortTrackList;
    property CanvasBitmap: TBitmap read FCanvasBitmap;
  public
    { Public declarations }
    property Index: Integer read FIndex;
    property DisplayRect: TRect read GetDisplayRect;
    property MinInPoint: Integer read GetMinInPoint;
    property MaxOutPoint: Integer read GetMaxOutPoint;
    property GapInPoint: Integer read FGapInPoint write FGapInPoint;
    property GapOutPoint: Integer read FGapOutPoint write FGapOutPoint;
  published
    { Published declarations }
  end;

  TVideoComposition = class(TComposition)
  private
    { Private declarations }
  protected
    { Protected declarations }
    procedure DrawMark(ACanvas: TCanvas); override;
    procedure DrawTrack(ACanvas: TCanvas; ATrack: TTrack); override;
    procedure Paint; override;

    constructor Create(AGroup: TGroup; AIndex: Integer); override;
    destructor Destroy; override;
  public
    { Public declarations }
    procedure WndProc(var Message: TMessage); override;

    property TimeLine;
    property Group;
    property CompositionBar: TCompositionBar read FCompositionBar;
    property Tracks;
    property SelectedTrack;
    property SortTrackList;
  published
    { Published declarations }
  end;

  TWaveFormStyle = (wfConnectedLine, wfVerticalLine, wfMirroredLine,
                    wfConnectedFill, wfVerticalFill, wfMirroredFill);

  TAudioComposition = class(TComposition)
  private
    { Private declarations }
    FWaveFormStyle: TWaveFormStyle;
    FWaveFormPenColor: TColor;
    FWaveFormBrushColor: TColor;

    procedure SetWaveFormStyle(Value: TWaveFormStyle);
    procedure SetWaveFormPenColor(Value: TColor);
    procedure SetWaveFormBrushColor(Value: TColor);
  protected
    { Protected declarations }
    procedure DrawMark(ACanvas: TCanvas); override;
    procedure DrawTrack(ACanvas: TCanvas; ATrack: TTrack); override;
    procedure Paint; override;

    constructor Create(AGroup: TGroup; AIndex: Integer); override;
    destructor Destroy; override;
  public
    { Public declarations }
    property TimeLine;
    property Group;
    property Tracks;
    property SelectedTrack;
    property SortTrackList;

    property WaveFormStyle: TWaveFormStyle read FWaveFormStyle write SetWaveFormStyle;
    property WaveFormPenColor: TColor read FWaveFormPenColor write SetWaveFormPenColor;
    property WaveFormBrushColor: TColor read FWaveFormBrushColor write SetWaveFormBrushColor;
  published
    { Published declarations }
  end;

  TTimecodeBar = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;

    FFrameNumber: Integer;
    FTimecodePanel: TWMPanel;
    FTimecodeEdit: TInplaceEdit;
    FSnapButton: TWMImageSpeedButton;

    function GetDisplayRect: TRect;
    procedure SetFrameNumber(const Value: Integer);

    procedure TimecodePanelMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer);
    procedure TimecodePanelMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure TimecodePanelMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer);
    procedure TimecodeEditMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure TimecodeEditExit(Sender: TObject);
    procedure TimecodeEditKeyPress(Sender: TObject; var Key: Char);

    procedure SnapButtonClick(Sender: TObject);

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;
    procedure AdjustClientRect(var Rect: TRect); override;

    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;

    constructor Create(ATimeLine: TWMTimeLine); virtual;
    destructor Destroy; override;

    property FrameNumber: Integer read FFrameNumber write SetFrameNumber;
  public
    { Public declarations }
    property TimeLine: TWMTimeLine read FTimeLine;
    property DisplayRect: TRect read GetDisplayRect;
    property TimecodePanel: TWMPanel read FTimecodePanel;
    property TimecodeEdit: TInplaceEdit read FTimecodeEdit;
  published
    { Published declarations }
  end;

  TGroupBar = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;

    function GetDisplayRect: TRect;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;
    procedure AdjustComposition; virtual;

    constructor Create(ATimeLine: TWMTimeLine); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
  public
    { Public declarations }
    property DisplayRect: TRect read GetDisplayRect;
  published
    { Published declarations }
  end;

  TVideoGroupBar = class(TGroupBar)
  private
    { Private declarations }
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;

    constructor Create(ATimeLine: TWMTimeLine); override;
    destructor Destroy; override;
  public
    { Public declarations }
    procedure AdjustComposition; override;

    property TimeLine;
    property DisplayRect;
  published
    { Published declarations }
  end;

  TAudioGroupBar = class(TGroupBar)
  private
    { Private declarations }
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;

    constructor Create(ATimeLine: TWMTimeLine); override;
    destructor Destroy; override;
  public
    { Public declarations }
    procedure AdjustComposition; override;

    property TimeLine;
    property DisplayRect;
  published
    { Published declarations }
  end;

  TCompositionBar = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FGroupBar: TGroupBar;
    FIndex: Integer;

    FComposition: TComposition;

    FName: String;
    FTrackOutput: Boolean;
    FTrackLock: Boolean;
    FSelected: Boolean;

    FCompositionStyle: TCompositionStyle;
    FHeight: Integer;
    FSaveHeight: Integer;

    FColor: TColor;
    FSelectedColor: TColor;
    FNameTextColor: TColor;

    FExpandButton: TImage;
    FTrackOutputButton: TImage;
    FLockButton: TImage;
    FDisplayButton: TWMImageSpeedButton;

    function GetDisplayRect: TRect;

    procedure SetName(Value: String);
    procedure SetTrackOutput(Value: Boolean); virtual;
    procedure SetTrackLock(Value: Boolean);
    procedure SetSelected(Value: Boolean);
    procedure SetCompositionStyle(Value: TCompositionStyle);
    procedure SetHeight(Value: Integer);
    procedure SetColor(Value: TColor);
    procedure SetSelectedColor(Value: TColor);
    procedure SetNameTextColor(Value: TColor);

    procedure ExpandButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ExpandButtonMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure ExpandButtonMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);

    procedure TrackOutputButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure TrackOutputButtonMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure TrackOutputButtonMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);

    procedure LockButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure LockButtonMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure LockButtonMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);

    procedure DisplayButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); virtual;
    procedure DisplayButtonMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer); virtual;
    procedure DisplayButtonMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer); virtual;
    procedure DisplayButtonClick(Sender: TObject); virtual;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
  protected
    { Protected declarations }
//    procedure CreateParams(var Params: TCreateParams); override;
    procedure AdjustClientRect(var Rect: TRect); override;
    procedure Paint; override;

    constructor Create(AGroupBar: TGroupBar; AIndex: Integer); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
    property GroupBar: TGroupBar read FGroupBar;
    property Composition: TComposition read FComposition;
  public
    { Public declarations }
    property Index: Integer read FIndex;
    property Name: String read FName write SetName;
    property TrackOutput: Boolean read FTrackOutput write SetTrackOutput;
    property TrackLock: Boolean read FTrackLock write SetTrackLock;
    property Selected: Boolean read FSelected write SetSelected;

    property DisplayRect: TRect read GetDisplayRect;
    property CompositionStyle: TCompositionStyle read FCompositionStyle write SetCompositionStyle;
    property Height: Integer read FHeight write SetHeight;
    property Color: TColor read FColor write SetColor;
    property SelectedColor: TColor read FSelectedColor write SetSelectedColor;
    property NameTextColor: TColor read FNameTextColor write SetNameTextColor;
  published
    { Published declarations }
  end;

  TVideoCompositionBar = class(TCompositionBar)
  private
    { Private declarations }
    FDisplayStyle: TVideoDisplayStyle;

    procedure SetTrackOutput(Value: Boolean); override;
    procedure SetDisplayStyle(Value: TVideoDisplayStyle);

    procedure DisplayButtonClick(Sender: TObject); override;
  protected
    { Protected declarations }
    procedure Paint; override;

    constructor Create(AGroupBar: TGroupBar; AIndex: Integer); override;
    destructor Destroy; override;
  public
    { Public declarations }
    property TimeLine;
    property GroupBar;
    property Composition: TComposition read FComposition;

    property Name: String read FName write SetName;
    property DisplayStyle: TVideoDisplayStyle read FDisplayStyle write SetDisplayStyle;
    property TrackOutput: Boolean read FTrackOutput write SetTrackOutput;
    property TrackLock: Boolean read FTrackLock write SetTrackLock;
    property CompositionStyle;
  published
    { Published declarations }
  end;

  TAudioCompositionBar = class(TCompositionBar)
  private
    { Private declarations }
    FDisplayStyle: TAudioDisplayStyle;
    FAudioChannels: Integer;
{    FVUMeterLeft: TWMVUMeter;
    FVUMeterRight: TWMVUMeter; }

    procedure SetTrackOutput(Value: Boolean); override;
    procedure SetDisplayStyle(Value: TAudioDisplayStyle);

    procedure DisplayButtonClick(Sender: TObject); override;
  protected
    { Protected declarations }
    procedure AdjustClientRect(var Rect: TRect); override;
    procedure Paint; override;

    constructor Create(AGroupBar: TGroupBar; AIndex: Integer); override;
    destructor Destroy; override;
  public
    { Public declarations }
    property TimeLine;
    property GroupBar;

    property Name: String read FName write SetName;
    property DisplayStyle: TAudioDisplayStyle read FDisplayStyle write SetDisplayStyle;
    property TrackOutput: Boolean read FTrackOutput write SetTrackOutput;
    property TrackLock: Boolean read FTrackLock write SetTrackLock;
    property CompositionStyle;
  published
    { Published declarations }
  end;

  TControlBar = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;

    FZoomBar: TWMTrackBar;
    FSliderPrevButton: TWMImageSpeedButton;
    FSliderNextButton: TWMImageSpeedButton;

    function GetDisplayRect: TRect;
    procedure ZoomBarChange(Sender: TObject);
    procedure SliderPrevButtonClick(Sender: TObject);
    procedure SliderNextButtonClick(Sender: TObject);

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;
    procedure AdjustClientRect(var Rect: TRect); override;
    procedure Paint; override;

    constructor Create(ATimeLine: TWMTimeLine); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
  public
    { Public declarations }
    property DisplayRect: TRect read GetDisplayRect;
    property ZoomBar: TWMTrackBar read FZoomBar;
  published
    { Published declarations }
  end;

  THorzScrollThread = class(TThread)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FScrollTerm: Integer;
    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TWMTimeLine; AScrollTerm: Integer);
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
  end;

{ TInplaceEdit }

  TInplaceEditType = (etString, etDate, etDateYM, etDateYear, etNumber);

  TInplaceEdit = class(TCustomMaskEdit)
  private
    FAlignment: TAlignment;
    FCanvas: TControlCanvas;
    FFocused: Boolean;
    FModified: Boolean;
    FEditChar: Set of char;
    FEditFormat: String;
    FEditType: TInplaceEditType;
    FRequired: Boolean;
    FTempFormat: String;
    FTextBitmap: TBitmap;
    FOldValue: String;
    NumLength: Integer;

    FText: String;

    function GetModified: Boolean;
    function GetTextMargins: TPoint;
    function IsValidChar(const Key: Char; const SelPos: Integer): Boolean;
    function GetText: String;
    procedure SetAlignment(Value: TAlignment);
    procedure SetEditFormat(Value: String);
    procedure SetEditType(Value: TInplaceEditType);
    procedure SetFocused(Value: Boolean);
    procedure SetRequired(Value: Boolean);
    procedure SetText(Value: String);
    procedure SetModified(Value: Boolean);
    procedure WMCut(var Message: TMessage); message WM_CUT;
    procedure WMPaste(var Message: TMessage); message WM_PASTE;
    procedure CMEnter(var Message: TCMEnter); message CM_ENTER;
    procedure CMExit(var Message: TCMExit); message CM_EXIT;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;

    procedure KeyBack(var Key: Char);
    procedure KeyDelete(var Key: Word);
    procedure KeyDowns(var Key: Word);
    procedure KeyInsert(var Key: Word);
    procedure KeyLeftHome(var Key: Word);
    procedure KeyPressString(var Key: Char);
    procedure KeyRightEnd(var Key: Word);
    procedure KeyUps(var Key: Word);
    procedure SetDefaultFormat;
    procedure SetFormatEditing;
    procedure SetFormatText;
    procedure UnFormatText;
  protected
    procedure Change; override;
    function EditCanModify: Boolean; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyPress(var Key: Char); override;
    procedure Loaded; override;
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
    procedure Reset; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property Modified: Boolean read GetModified write SetModified;
    function IsNullText: Boolean;
    function IsValidText: Boolean;
    function NullToVariant: Variant;
    procedure Clear;
  published
    property Anchors;
    property Alignment: TAlignment read FAlignment write SetAlignment;
    property AutoSelect;
    property AutoSize;
    property BorderStyle;
    property CharCase;
    property Color;
    property Ctl3D;
    property DragCursor;
    property DragMode;
    property EditFormat: String read FEditFormat write SetEditFormat;
    property EditType: TInplaceEditType read FEditType write SetEditType;
    property Enabled;
    property Font;
    property ImeMode;
    property ImeName;
    property MaxLength;
    property ParentColor;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property PasswordChar;
    property PopupMenu;
    property ReadOnly;
    property Required: Boolean read FRequired write SetRequired default False;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Text: String read GetText write SetText;
    property Visible;
    property OnChange;
    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
  end;

implementation

uses Types, ImgList, StrUtils{, PTimeLineTest}, Variants;

{$R WMTimeLine.res}

function SelectedTrackListSortProc(AItem1, AItem2: Pointer): Integer;
var
  T1, T2: TTrack;
begin
  T1 := AItem1;
  T2 := AItem2;
  if (T1.DragSourceComp <> nil) and (T2.DragSourceComp <> nil) then
  begin
    if T1.DragSourceComp.Index > T2.DragSourceComp.Index then Result := 1
    else if T1.DragSourceComp.Index < T2.DragSourceComp.Index then Result := -1
    else Result := 0;
  end
  else if (T1.DragSourceComp <> nil) then Result := 1
  else if (T2.DragSourceComp <> nil) then Result := -1
  else Result := 0;
end;

function TrackListSortProc(AItem1, AItem2: Pointer): Integer;
var
  T1, T2: TTrack;
begin
  T1 := AItem1;
  T2 := AItem2;
  if T1.InPoint > T2.InPoint then Result := 1
  else if T1.InPoint < T2.InPoint then Result := -1
  else if T1.OutPoint > T2.OutPoint then Result := 1
  else if T1.OutPoint < T2.OutPoint then Result := -1
  else Result := 0;
end;

procedure GradientFillRect(Orient: TGradientOrientation; Canvas: TCanvas; Rect: TRect;
                StarTColor, EndColor: TColor);
var
  Steps: Integer;
  StartR, StartG, StartB, EndR, EndG, EndB: Byte;
  CrrR, CrrG, CrrB: Double;
  IncR, IncG, incB: Double;
  I: Integer;
begin
  case Orient of
    grHorizontal: Steps := Rect.Right - Rect.Left;
    grVertical: Steps := Rect.Bottom - Rect.Top;
  end;

  if Steps = 0 then exit;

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
    case Orient of
      grHorizontal:
        begin
          Canvas.MoveTo(Rect.Right - I, Rect.Top);
          Canvas.LineTo(Rect.Right - I, Rect.Bottom);
        end;
      grVertical:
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

constructor TWMTimeLine.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];

  Screen.Cursors[crTrackHead] := LoadCursor(HInstance, 'TRACKHEAD_CURSOR');
  Screen.Cursors[crTrackTail] := LoadCursor(HInstance, 'TRACKTAIL_CURSOR');

  FAspectRatioX := 16;
  FAspectRatioY := 9;
  FResolutionX  := 1920;
  FResolutionY  := 1080;

  FChannels       := 2;
  FSamplesPerSec  := 48000;
  FBitsPerSample  := 16;

  FWorkAreaVisible := True;
  FSaveHeight := Height;
  FHorzScrollWidth  := GetSystemMetrics(SM_CXHSCROLL);
  FHorzScrollHeight := GetSystemMetrics(SM_CYHSCROLL);
  FVertScrollWidth  := GetSystemMetrics(SM_CXVSCROLL);
  FVertScrollHeight := GetSystemMetrics(SM_CYVSCROLL);

  FVideoCompositionList := TList.Create;
  FVideoCount := 0;

  FAudioCompositionList := TList.Create;
  FAudioCount := 0;
  FAudioChannelStereo := True;

  FLineDrawed := False;
  FRailDrawed := False;
  FDragDrawed := False;
  FTrimDrawed := False;

  FRailXPos := -1;
  FRailDrawPossible := True;
  FGroupBarVertSplitInnered := False;
  FGroupBarVertSplitEnabled := True;
  FGroupDefaultHeight := -1;
  FGroupHeightRate := 0.5;

  FGroupVertSplitEnabled := True;

  FCompVertSplitInnered := False;
  FVideoCompVertSplitEnabled := True;
  FAudioCompVertSplitEnabled := True;

  FCompHorzSplitInnered := False;
  FCompHorzSplitEnabled := True;

  FRailPainted := False;
  FTimeZonePainted := False;
  FActivated := False;
  FInActivated := False;
  FClickActivated := False;
  FDrawCompleted := False;
//  FHorzScrollPos := 0;

  FDragTrackPassible := False;
  FDragSelecting := False;
  FDragSelectPossible := False;
  FDragScrolled := False;

  FTrimTrackPassible := False;
  FTrimTracking := False;
  FTrimScrolled := False;

  FTrimTransitionPassible := False;
  FTrimTransitioning := False;

  FFrameNumber := 0;
  FRailInnered := False;
  FMarkIn := -1;
  FMarkOut := -1;
  FFrameSelectEnabled := True;

  FTimeZoneProperty := TTimeZoneProperty.Create(Self);
  FCompositionBarProperty := TCompositionBarProperty.Create(Self);
  FZoomBarProperty := TZoomBarProperty.Create(Self);

  FTimecodeBar := TTimecodeBar.Create(Self);
  FAudioGroupBar := TAudioGroupBar.Create(Self);
  FVideoGroupBar := TVideoGroupBar.Create(Self);

  FControlBar := TControlBar.Create(Self);

  FTimeZone := TTimeZone.Create(Self);

//  FRailControl := TRailControl.Create(Self);
//  FRailControl.Parent := Self;

  FDragControl := TDragControl.Create(Self);
  FAudioGroup := TAudioGroup.Create(Self, FAudioGroupBar);
  FVideoGroup := TVideoGroup.Create(Self, FVideoGroupBar);

  FHorzScrollThread := THorzScrollThread.Create(Self, 200);
  FHorzScrollThread.Resume;

//  FSelectedTracks := TTracks.Create(Self, nil, TTrack);
//  FDragTracks := TTracks.Create(Self, nil, TTrack);

  FSelectedTrackList := TList.Create;
  FSelectedTransitionList := TList.Create;
  FDragTrackList := TList.Create;

  FClicked := False;
  FViewSplitter := False;
end;

destructor TWMTimeLine.Destroy;
var
  I: Integer;
  PComp: PCompositionInfo;
begin
  FHorzScrollThread.Terminate;
  FHorzScrollThread.WaitFor;
  FHorzScrollThread.Free;

  FSelectedTrackList.Clear;
  FSelectedTrackList.Free;

  FSelectedTransitionList.Clear;
  FSelectedTransitionList.Free;

  FDragTrackList.Clear;
  FDragTrackList.Free;

//  FSelectedTracks.Clear;
//  FSelectedTracks.Free;

//  FDragTracks.Clear;
//  FDragTracks.Free;

  for I := FVideoCompositionList.Count - 1 downto 0 do
    if Assigned(FVideoCompositionList[I]) then
    begin
      PComp := PCompositionInfo(FVideoCompositionList[I]);
      if Assigned(PComp^.CompositionBar) then PComp^.CompositionBar.Free;
      if Assigned(PComp^.Composition) then PComp^.Composition.Free;
      Dispose(PComp);
    end;
  FVideoCompositionList.Free;

  for I := FAudioCompositionList.Count - 1  downto 0 do
    if Assigned(FAudioCompositionList[I]) then
    begin
      PComp := PCompositionInfo(FAudioCompositionList[I]);
      if Assigned(PComp^.CompositionBar) then PComp^.CompositionBar.Free;
      if Assigned(PComp^.Composition) then PComp^.Composition.Free;
      Dispose(PComp);
    end;
  FAudioCompositionList.Free;

  FVideoGroupBar.Free;
  FAudioGroupBar.Free;
  FTimecodeBar.Free;
  FDragControl.Free;
  FVideoGroup.Free;
  FAudioGroup.Free;
  FTimeZone.Free;
  FTimeZoneProperty.Free;
  FCompositionBarProperty.Free;
  FZoomBarProperty.Free;

//  FRailControl.Free;
  inherited Destroy;
end;

procedure TWMTimeLine.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
//  Params.ExStyle := Params.ExStyle or WS_EX_TRANSPARENT;
{  with Params do
  begin
    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);
  end; }
end;

procedure TWMTimeLine.CreateWnd;
begin
  inherited;
//  AllocateLineDC;
  if not (csDesigning in ComponentState) then
  begin
//    if Application.MainForm = nil then
    begin
      FNewAppProc := MakeObjectInstance(NewAppWndProc);
      FOldAppProc := Pointer(GetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC));
      SetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC, Longint(FNewAppProc));
    end;
  end;

  FTimeZoneProperty.Font.Assign(Font);
end;

procedure TWMTimeLine.DestroyWindowHandle;
begin
  if not(csDesigning in ComponentState) then
  begin
//    if Application.MainForm = nil then
    begin
      SetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC, Longint(FOldAppProc));
      FreeObjectInstance(FNewAppProc);
    end;
  end;
//  ReleaseLineDC;
  inherited;
end;

procedure TWMTimeLine.AdjustClientRect(var Rect: TRect);
var
  L, T: Integer;
begin
  inherited AdjustClientRect(Rect);
  UpdateScrollRange;
  VideoGroup.AdjustComposition;
  AudioGroup.AdjustComposition;
  VideoGroupBar.AdjustComposition;
  AudioGroupBar.AdjustComposition;

{  with TimecodeBar do
  begin
    L := (CompositionBarProperty.Width - 66) - 6;
    T := (TimeZoneProperty.Height - 20) div 2;
    FTimecodePanel.SetBounds(L, T, 66, 20);

    L := (CompositionBarProperty.Width - 62) - 7;
    T := (TimeZoneProperty.Height - 14) div 2;
    FTimecodeEdit.SetBounds(L, T, 62, 14);
  end;  }
//  Invalidate;
end;

procedure TWMTimeLine.NewAppWndProc(var Message: TMessage);
var
  Form: TCustomForm;
  Style: NativeInt;
begin
  with Message do
  begin
    case Msg of
{      WM_ACTIVATEAPP: //TForm1(GetParentForm(Self)).Memo1.Lines.Add('WM_ACTIVATEAPP');
        case TWMActivateApp(Message).Active of
          WA_ACTIVE:
            begin
              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WM_ACTIVATEAPP_WA_ACTIVE');
            end;
          WA_CLICKACTIVE:
            begin
              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WM_ACTIVATEAPP_WA_CLICKACTIVE');
            end;
          WA_INACTIVE:
            begin
              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WM_ACTIVATEAPP_WA_INACTIVE');
            end;
        end; }
      WM_ACTIVATE:
//      WM_ACTIVATEAPP:
      begin
        case TWMActivate(Message).Active of
          WA_ACTIVE:
            begin
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WA_ACTIVE');
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add(Format('%d', [TWMActivate(Message).ActiveWindow]));
//              FRailInnered := False;
              FClickActivated := False;
//              DrawRailNext;

              FActivated := True;

{              if (TWMActivate(Message).ActiveWindow <> 0) and not (FInActivated) then
              begin
//              FInActivated := True;
              FRailPainted := False;
              end;  }

              FTimeZonePainted := False;
//        Style := GetWindowLong(Handle, GWL_STYLE);
//        SetWindowLong(Handle, GWL_STYLE, Style and not WS_CLIPCHILDREN);
            end;
          WA_CLICKACTIVE:
            begin
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WA_CLICKACTIVE');
//              FRailInnered := False;
              FRailDrawPossible := False;
              FClickActivated := True;
              FActivated := True;
//        Style := GetWindowLong(Handle, GWL_STYLE);
//        SetWindowLong(Handle, GWL_STYLE, Style and not WS_CLIPCHILDREN);
//DrawRailPrev;
            end;
          WA_INACTIVE:
            begin
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WA_INACTIVE');
              FRailInnered := False;
              if FDragSelecting then DrawDragSelectRect;
              FDragSelecting := False;
              FDragSelectPossible := False;
//              FRailDrawPossible := False;
//              DrawRailNext;
              FActivated := False;
              FInActivated := False;
            end;
        end;
//        if TWMActivate(Message).Active then ShowMessage('Active')
//        else ShowMessage('Deactive');
      end;
//      WM_NCACTIVATE: TForm1(GetParentForm(Self)).Memo1.Lines.Add('WM_NCACTIVATE');
      WM_PAINT:
      begin
//        Style := GetWindowLong(Handle, GWL_STYLE);
//        SetWindowLong(Handle, GWL_STYLE, Style or WS_CLIPCHILDREN);
      end;
      WM_SIZE:
      begin
//        Style := GetWindowLong(Handle, GWL_STYLE);
//        SetWindowLong(Handle, GWL_STYLE, Style and not WS_CLIPCHILDREN);
      end;
      WM_NCPAINT:
      begin
        FDrawCompleted := False;
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WM_NCPAINT');
//        FRailDrawPossible := False;
//              DrawRailNext;
      end;
//      WM_ERASEBKGND: GetParentForm(Self).Caption := 'WM_ERASEBKGND';
  {    WM_SETFOCUS:
        begin
          ShowMessage('1');
  //        Form := GetParentForm(Self);
  //        if (Form <> nil) and not Form.SetFocusedControl(Self) then Exit;
        end;
      WM_KILLFOCUS:
          ShowMessage('2');
  //      if csFocusing in ControlState then Exit;  }
    end;
    Result := CallWindowProc(FOldAppProc, GetParentForm(Self).Handle, Msg, wParam, lParam);
  end;
end;

function TWMTimeLine.GetTimeZoneProperty: TTimeZoneProperty;
begin
  Result := FTimeZoneProperty;
end;

function TWMTimeLine.GetCompositionBarProperty: TCompositionBarProperty;
begin
  Result := FCompositionBarProperty;
end;

function TWMTimeLine.GetZoomBarProperty: TZoomBarProperty;
begin
  Result := FZoomBarProperty;
end;

function TWMTimeLine.GetVideoComposition(Index: Integer): TVideoComposition;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FVideoCompositionList.Count - 1 then exit;

  with PCompositionInfo(FVideoCompositionList[Index])^ do
    Result := TVideoComposition(Composition);
end;

function TWMTimeLine.GetAudioComposition(Index: Integer): TAudioComposition;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FAudioCompositionList.Count - 1 then exit;

  with PCompositionInfo(FAudioCompositionList[Index])^ do
    Result := TAudioComposition(Composition);
end;

function TWMTimeLine.GetVideoCompositionBar(Index: Integer): TVideoCompositionBar;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FVideoCompositionList.Count - 1 then exit;

  with PCompositionInfo(FVideoCompositionList[Index])^ do
    Result := TVideoCompositionBar(CompositionBar);
end;

function TWMTimeLine.GetAudioCompositionBar(Index: Integer): TAudioCompositionBar;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FAudioCompositionList.Count - 1 then exit;

  with PCompositionInfo(FAudioCompositionList[Index])^ do
    Result := TAudioCompositionBar(CompositionBar);
end;

function TWMTimeLine.GetHorzScrollPos: Integer;
begin
  Result := FAudioGroup.FHorzScrollPos;
end;

function TWMTimeLine.GetHorzScrollMin: Integer;
begin
  Result := FAudioGroup.FHorzScrollMin;
end;

function TWMTimeLine.GetHorzScrollMax: Integer;
begin
  Result := FAudioGroup.FHorzScrollMax;
end;

function TWMTimeLine.GetVideoVertScrollPos: Integer;
begin
  Result := FVideoGroup.FVScrollPos;
end;

function TWMTimeLine.GetVideoVertScrollMin: Integer;
begin
  Result := FVideoGroup.FVScrollMin;
end;

function TWMTimeLine.GetVideoVertScrollMax: Integer;
begin
  Result := FVideoGroup.FVScrollMax;
end;

function TWMTimeLine.GetAudioVertScrollPos: Integer;
begin
  Result := FAudioGroup.FVScrollPos;
end;

function TWMTimeLine.GetAudioVertScrollMin: Integer;
begin
  Result := FAudioGroup.FVScrollMin;
end;

function TWMTimeLine.GetAudioVertScrollMax: Integer;
begin
  Result := FAudioGroup.FVScrollMax;
end;

{
function TWMTimeLine.GetSelectedTracks: TTracks;
var
  I, J: Integer;
  Track, SelectedTrack: TTrack;
begin
  FSelectedTracks.Clear;

  for I := 0 to FSelectedTrackList.Count - 1 do
  begin
    SelectedTrack := TTrack.Create(FSelectedTracks);
    SelectedTrack.Assign(FSelectedTrackList[I]);
  end;
  Result := FSelectedTracks;

  exit;
  for I := 0 to VideoCompositionList.Count - 1 do
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      if Track.Selected then
      begin
        SelectedTrack := TTrack.Create(FSelectedTracks);
        SelectedTrack.Assign(Track);
      end;
    end;

  for I := 0 to AudioCompositionList.Count - 1 do
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      if Track.Selected then
      begin
        SelectedTrack := TTrack.Create(FSelectedTracks);;
        SelectedTrack.Assign(Track);
      end;
    end;
  Result := FSelectedTracks;
end;
}

function TWMTimeLine.GetViewMinFrameNumber: Integer;
var
  F, X: Integer;
begin
  Result := GetFrameNumberFromXPos(CompositionBarProperty.Width + 1);
  X := GetXPosFromFrameNumber(Result);
  if X < CompositionBarProperty.Width + 1 then
    Result := Result + 1;
end;

function TWMTimeLine.GetViewMaxFrameNumber: Integer;
var
  F, X: Integer;
begin
  Result := GetFrameNumberFromXPos(CompositionBarProperty.Width + TimeZone.Width);
  X := GetXPosFromFrameNumber(Result);
  if X > CompositionBarProperty.Width + TimeZone.Width then
    Result := Result - 1;
end;

function TWMTimeLine.GetMaxFrameNumber: Integer;
begin
  with TimeZoneProperty do
    if HorzScrollMax = 0 then
      Result := Trunc((TimeZone.ClientWidth - 1) / (FrameGap / FrameSkip))
    else Result := Trunc((TimeZone.ClientWidth + (HorzScrollMax - AudioGroup.ClientWidth) - 1) / (FrameGap / FrameSkip));
end;

function TWMTimeLine.GetMinInPoint: Integer;
begin
  Result := Min(VideoGroup.MinInPoint, AudioGroup.MinInPoint);
end;

function TWMTimeLine.GetMaxOutPoint: Integer;
begin
  Result := Max(VideoGroup.MaxOutPoint, AudioGroup.MaxOutPoint);
end;

{function TWMTimeLine.GetSelectedTrack: TTrack;
var
  I: Integer;
begin
  Result := nil;
  if FSelectedTrackList.Count > 0 then Result := FSelectedTrackList.Last;
end;

function TWMTimeLine.GetSelectedTransition: TTransition;
var
  I: Integer;
begin
  Result := nil;
  if FSelectedTransitionList.Count > 0 then Result := FSelectedTransitionList.Last;
end; }

procedure TWMTimeLine.SetAspectRatioX(Value: Word);
begin
  if Value <= 0 then exit;
  if FAspectRatioX <> Value then
  begin
    FAspectRatioX := Value;
    ViewAreaRepaint;
  end;
end;

procedure TWMTimeLine.SetAspectRatioY(Value: Word);
begin
  if FAspectRatioY <> Value then
  begin
    FAspectRatioY := Value;
    ViewAreaRepaint;
  end;
end;

procedure TWMTimeLine.SetGroupDefaultHeight(const Value: Integer);
var
  NewGroupHeight: Integer;
  VL, VT, VW, VH: Integer;
  AL, AT, AW, AH: Integer;
begin
  if FGroupDefaultHeight <> Value then
  begin
    FGroupDefaultHeight := Value;
    FGroupHeightRate := FGroupDefaultHeight / (ClientHeight - FTimeZoneProperty.Height - FHorzScrollHeight - 2);
    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
  end;
end;

procedure TWMTimeLine.SetTimeZoneProperty(const Value: TTimeZoneProperty);
begin
  FTimeZoneProperty.Assign(Value);
end;

procedure TWMTimeLine.SetCompositionBarProperty(const Value: TCompositionBarProperty);
begin
  FCompositionBarProperty.Assign(Value);
end;

procedure TWMTimeLine.SetZoomBarProperty(const Value: TZoomBarProperty);
begin
  FZoomBarProperty.Assign(Value);
end;

procedure TWMTimeLine.SetFrameNumber(const Value: Integer);
var
  F: Integer;
  NewPos: Integer;
begin
  if FFrameNumber <> Value then
  begin
    if Value <= MaxFrameNumber then F := Value
    else F := MaxFrameNumber;

    if FFrameNumber <> F then
    begin
//      if Assigned(FRailControl) then
//        FRailControl.FrameNumber := F;

      DrawLinePrev;
      DrawRailPrev;
      FFrameNumber := F;
      TimecodeBar.FrameNumber := FFrameNumber;

      if (FFrameNumber < ViewMinFrameNumber) or (FFrameNumber > ViewMaxFrameNumber) then ViewSplitter
      else DrawRailNext;

      if Assigned(FOnFrameNumberChangedEvent) and (FFrameNumber <> F) then
        FOnFrameNumberChangedEvent(Self, FFrameNumber);
    end;
  end;
end;

procedure TWMTimeLine.SetMarkIn(Value: Integer);
begin
  if FMarkIn <> Value then
  begin
    FMarkIn := Value;
    if (FMarkIn >= 0) and (FMarkIn >= FMarkOut) then FMarkOut := FTimeZoneProperty.FFrameCount
    else if (FMarkIn < 0) and (FMarkOut >= FTimeZoneProperty.FFrameCount) then FMarkOut := -1
    else if (FMarkIn < 0) and (FMarkOut > 0) then FMarkIn := 0;
    ViewAreaRepaint;

    if Assigned(FOnMarkInSelectedEvent) then FOnMarkInSelectedEvent(Self, FMarkIn);
//    Invalidate;
  end;
end;

procedure TWMTimeLine.SetMarkOut(Value: Integer);
begin
  if FMarkOut <> Value then
  begin
    FMarkOut := Value;
    if (FMarkOut > 0) and (FMarkOut <= FMarkIn) then FMarkIn := 0
    else if (FMarkOut < 0) and (FMarkIn > 0) then FMarkOut := FTimeZoneProperty.FFrameCount;
    ViewAreaRepaint;

    if Assigned(FOnMarkOutSelectedEvent) then FOnMarkOutSelectedEvent(Self, FMarkOut);
//    Invalidate;
  end;
end;

procedure TWMTimeLine.SetVideoCount(const Value: Integer);
begin
  if Value < 0 then exit;

  if FVideoCount <> Value then
  begin
    VideoGroup.FVScrollPos := VideoGroup.FVScrollMin;
    CreateVideoComposition(Value);
    VideoGroup.AdjustComposition;
    VideoGroupBar.AdjustComposition;
    ViewAreaRepaint;
  end;
end;

procedure TWMTimeLine.SetAudioCount(const Value: Integer);
begin
  if Value < 0 then exit;

  if FAudioCount <> Value then
  begin
    AudioGroup.FVScrollPos := AudioGroup.FVScrollMin;
    CreateAudioComposition(Value);
    AudioGroup.AdjustComposition;
    AudioGroupBar.AdjustComposition;
    ViewAreaRepaint;
  end;
end;

procedure TWMTimeLine.SetAudioChannelStereo(const Value: Boolean);
begin
  if FAudioChannelStereo <> Value then
  begin
    FAudioChannelStereo := Value;
  end;
end;

procedure TWMTimeLine.SetVideoComposition(Index: Integer; Value: TVideoComposition);
begin
  VideoCompositions[Index].Assign(Value);
end;

procedure TWMTimeLine.SetAudioComposition(Index: Integer; Value: TAudioComposition);
begin
  AudioCompositions[Index].Assign(Value);
end;

procedure TWMTimeLine.SetVideoCompositionBar(Index: Integer; Value: TVideoCompositionBar);
begin
  VideoCompositionBars[Index].Assign(Value);
end;

procedure TWMTimeLine.SetAudioCompositionBar(Index: Integer; Value: TAudioCompositionBar);
begin
  AudioCompositionBars[Index].Assign(Value);
end;

procedure TWMTimeLine.SetWorkAreaVisible(Value: Boolean);
begin
  if FWorkAreaVisible <> Value then
  begin
    FWorkAreaVisible := Value;
    if FWorkAreaVisible then
    begin
      FHorzScrollWidth  := GetSystemMetrics(SM_CXHSCROLL);
      FHorzScrollHeight := GetSystemMetrics(SM_CYHSCROLL);
      FVertScrollWidth  := GetSystemMetrics(SM_CXVSCROLL);
      FVertScrollHeight := GetSystemMetrics(SM_CYVSCROLL);

      TimeZoneProperty.Height := TimeZoneProperty.FSaveHeightWorkArea;
//      Height := FSaveHeight;
    end
    else
    begin
      FHorzScrollWidth  := 0;
      FHorzScrollHeight := 0;
      FVertScrollWidth  := 0;
      FVertScrollHeight := 0;

      TimeZoneProperty.FSaveHeightWorkArea := TimeZoneProperty.Height;
      TimeZoneProperty.Height := ClientHeight;
//      FSaveHeight := Height;
//      Height := TimeZoneProperty.Height;
    end;
//    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
    VideoGroup.FVScrollPos := VideoGroup.FVScrollMin;
    AudioGroup.FVScrollPos := VideoGroup.FVScrollMin;
    GroupDefaultHeight := -1;

{    if FWorkAreaVisible then
      Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight))
    else
      Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, TimeZoneProperty.Height));
}  end;
end;

procedure TWMTimeLine.SetDragSelectRect(Value: TRect);
begin
  if not EqualRect(FDragSelectRect, Value) then
    FDragSelectRect := Value;
end;

{
procedure TWMTimeLine.SetSelectedTracks(Value: TTracks);
begin
  FSelectedTracks.Assign(Value);
end;
}

procedure TWMTimeLine.IndexingVideoComposition;
var
  I: Integer;
begin
  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    VideoCompositionBars[I].FIndex  := I;
    VideoCompositions[I].FIndex     := I;
  end;
end;

procedure TWMTimeLine.IndexingAudioComposition;
var
  I: Integer;
begin
  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    AudioCompositionBars[I].FIndex  := I;
    AudioCompositions[I].FIndex     := I;
  end;
end;

procedure TWMTimeLine.CreateVideoComposition(ACount: Integer);
var
  I: Integer;
begin
  if ACount < 0 then exit;

  if VideoCompositionList.Count < ACount then
  begin
    for I := VideoCompositionList.Count to ACount - 1 do
      AddVideoComposition;
  end
  else if VideoCompositionList.Count > ACount then
  begin
    for I := VideoCompositionList.Count - 1 downto ACount do
      DeleteVideoComposition(I);
  end;
end;

procedure TWMTimeLine.CreateAudioComposition(ACount: Integer);
var
  I: Integer;
  Panel: TAudioComposition;
begin
  if ACount < 0 then exit;

  if AudioCompositionList.Count < ACount then
  begin
    for I := AudioCompositionList.Count to ACount - 1 do
      AddAudioComposition;
  end
  else if FAudioCompositionList.Count > ACount then
  begin
    for I := AudioCompositionList.Count - 1 downto ACount do
      DeleteAudioComposition(I);
  end;
end;

procedure TWMTimeLine.UpdateScrollRange;
var
  Pos, Min, Max: Int64;
  HorzSI: TScrollInfo;
  HorzVisible: Boolean;
  ScrollInfo: TScrollInfo;
begin
  with FTimeZoneProperty do
  begin
    // Audio Panel
    with FAudioGroup do
    begin
      if ((FAudioGroup.ClientWidth) < Trunc((FFrameCount / FFrameSkip) * FFrameGap){ * 2}) then
      begin
        FHorzScrollMin := 0;
        FHorzScrollMax := Trunc((FFrameCount / FFrameSkip) * FFrameGap);// * 2;// - ClientWidth + 3;
        FHorzScrollPos := GetScrollPos(Handle, SB_HORZ);
        with ScrollInfo do
        begin
          cbSize := sizeof(TScrollInfo);
          fMask := SIF_ALL;
          nPage := ClientWidth;
          nMin := FHorzScrollMin;
          nMax := FHorzScrollMax;

          nPos := FHorzScrollPos;
        end;
        SetScrollInfo(Handle, SB_HORZ, ScrollInfo, true);

//        SetScrollRange(Handle, SB_HORZ, FHorzScrollMin, FHorzScrollMax, True);
        EnableScrollBar(Handle, SB_HORZ, ESB_ENABLE_BOTH);
      end
      else
      begin
        FHorzScrollPos := FHorzScrollMin;
        FHorzScrollMin := 0;
        FHorzScrollMax := 0;
        SetScrollPos(Handle, SB_HORZ, FHorzScrollPos, False);
        EnableScrollBar(Handle, SB_HORZ, ESB_DISABLE_BOTH);
      end;

      if FAudioGroup.ClientHeight < GetAudioCompositionHeight then
      begin
        FVScrollMin := 0;
        FVScrollMax := GetAudioCompositionHeight;
        FVScrollPos := GetScrollPos(Handle, SB_VERT);
        with ScrollInfo do
        begin
          cbSize := sizeof(TScrollInfo);
          fMask := SIF_ALL;
          nPage := ClientHeight;
          nMin := FVScrollMin;
          nMax := FVScrollMax;

          nPos := FVScrollPos;
        end;
        SetScrollInfo(Handle, SB_VERT, ScrollInfo, true);

//        SetScrollRange(Handle, SB_VERT, FVScrollMin, FVScrollMax, True);
        EnableScrollBar(Handle, SB_VERT, ESB_ENABLE_BOTH);
      end
      else
      begin
        FVScrollPos := FVScrollMin;
        FVScrollMin := 0;
        FVScrollMax := 0;
        SetScrollPos(Handle, SB_VERT, FVScrollPos, False);
        EnableScrollBar(Handle, SB_VERT, ESB_DISABLE_BOTH);
      end;
    end;

    // Video Panel
    with FVideoGroup do
    begin
      if FVideoGroup.ClientHeight < GetVideoCompositionHeight then
      begin
        GetScrollInfo(Handle, SB_VERT, ScrollInfo);
        if (FVScrollMax = 0) or (FVScrollPos + ScrollInfo.nPage = FVScrollMax + 1) then
          FVScrollPos := GetVideoCompositionHeight - ClientHeight + 1
        else FVScrollPos := GetScrollPos(Handle, SB_VERT);
        FVScrollMin := 0;
        FVScrollMax := GetVideoCompositionHeight;
        with ScrollInfo do
        begin
          cbSize := sizeof(TScrollInfo);
          fMask := SIF_ALL;
          nPage := ClientHeight;
          nMin := FVScrollMin;
          nMax := FVScrollMax;

          nPos := FVScrollPos;
        end;
//GetParentForm(Self).Caption := IntToStr(FVScrollMax) + ': ' + IntToStr(FVScrollPos);

        SetScrollInfo(Handle, SB_VERT, ScrollInfo, true);

//        SetScrollRange(Handle, SB_VERT, FVScrollMin, FVScrollMax, True);
        EnableScrollBar(Handle, SB_VERT, ESB_ENABLE_BOTH);
      end
      else
      begin
        FVScrollPos := FVScrollMax;//GetVideoCompositionHeight - FVideoGroup.ClientHeight + 1;
        FVScrollMin := 0;
        FVScrollMax := 0;
        SetScrollPos(Handle, SB_VERT, FVScrollPos, False);
        EnableScrollBar(Handle, SB_VERT, ESB_DISABLE_BOTH);
      end;
    end;
  end;
end;

procedure TWMTimeLine.AllocateLineDC;
begin
//  if FLineDC = 0 then
    FLineDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);
//      or DCX_LOCKWINDOWUPDATE);

  if FLineBrush = nil then
  begin
    FLineBrush := TBrush.Create;
    FLineBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FLineBrush.Bitmap := AllocPatternBitmap(clBlack, clGray);
//{$ENDIF}
//{$IFDEF LINUX}
    FLineBrush.Color := clGray;
//{$ENDIF}
  end;
  FLinePrevBrush := SelectObject(FLineDC, FLineBrush.Handle);

  FRailDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS or DCX_PARENTCLIP);

  if FRailBrush = nil then
  begin
    FRailBrush := TBrush.Create;
    FRailBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FTimeZoneProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FRailBrush.Color := clRed;
//{$ENDIF}
  end;
  FRailPrevBrush := SelectObject(FRailDC, FRailBrush.Handle);

  FDragSelectDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS
    or DCX_LOCKWINDOWUPDATE);

  if FDragSelectBrush = nil then
  begin
    FDragSelectBrush := TBrush.Create;
//    FDragSelectBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FTimeZoneProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FDragSelectBrush.Style := bsClear;
    FDragSelectBrush.Color := clGray;
//{$ENDIF}
  end;
  FDragSelectPrevBrush := SelectObject(FDragSelectDC, FDragSelectBrush.Handle);

  FDragDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if FDragBrush = nil then
  begin
    FDragBrush := TBrush.Create;
//    FDragSelectBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FTimeZoneProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FDragBrush.Color := clBlack;
//{$ENDIF}
  end;
  FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);

  FTrimDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if FTrimBrush = nil then
  begin
    FTrimBrush := TBrush.Create;
//    FDragSelectBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FTimeZoneProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FTrimBrush.Style := bsClear;
    FTrimBrush.Color := $008F9580;
//{$ENDIF}
  end;
  FTrimPrevBrush := SelectObject(FTrimDC, FTrimBrush.Handle);

  FSplitDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS
    or DCX_LOCKWINDOWUPDATE);
//  if ResizeStyle = rsPattern then
//  begin
    if FSplitBrush = nil then
    begin
      FSplitBrush := TBrush.Create;
{$IFDEF MSWINDOWS}
      FSplitBrush.Bitmap := AllocPatternBitmap(clBlack, clWhite);
{$ENDIF}
{$IFDEF LINUX}
      FBrush.Color := clGray;
{$ENDIF}
    end;
    FSplitPrevBrush := SelectObject(FSplitDC, FSplitBrush.Handle);
//  end;

  FLineBitmap := TBitmap.Create;
  FRailBitmap := TBitmap.Create;
  FRailLineBitmap := TBitmap.Create;
  FDragBitmap := TBitmap.Create;
  FTrimBitmap := TBitmap.Create;
end;

procedure TWMTimeLine.ReleaseLineDC;
begin
  if FLinePrevBrush <> 0 then
    SelectObject(FLineDC, FLinePrevBrush);
  ReleaseDC(Handle, FLineDC);
  if FLineBrush <> nil then
  begin
    FLineBrush.Free;
    FLineBrush := nil;
  end;

  if FRailPrevBrush <> 0 then
    SelectObject(FRailDC, FRailPrevBrush);
  ReleaseDC(Handle, FRailDC);
  if FRailBrush <> nil then
  begin
    FRailBrush.Free;
    FRailBrush := nil;
  end;

  if FDragSelectPrevBrush <> 0 then
    SelectObject(FDragSelectDC, FDragSelectPrevBrush);
  ReleaseDC(Handle, FDragSelectDC);
  if FDragSelectBrush <> nil then
  begin
    FDragSelectBrush.Free;
    FDragSelectBrush := nil;
  end;

  if FDragPrevBrush <> 0 then
    SelectObject(FDragDC, FDragPrevBrush);
  ReleaseDC(Handle, FDragDC);
  if FDragBrush <> nil then
  begin
    FDragBrush.Free;
    FDragBrush := nil;
  end;

  if FTrimPrevBrush <> 0 then
    SelectObject(FTrimDC, FTrimPrevBrush);
  ReleaseDC(Handle, FTrimDC);
  if FTrimBrush <> nil then
  begin
    FTrimBrush.Free;
    FTrimBrush := nil;
  end;

  if FSplitPrevBrush <> 0 then
    SelectObject(FSplitDC, FSplitPrevBrush);
  ReleaseDC(Handle, FSplitDC);
  if FSplitBrush <> nil then
  begin
    FSplitBrush.Free;
    FSplitBrush := nil;
  end;

  FLineBitmap.Free;
  FRailBitmap.Free;
  FRailLineBitmap.Free;
  FDragBitmap.Free;
  FTrimBitmap.Free;
end;

procedure TWMTimeLine.WMCreate(var Message: TWMCreate);
begin
  inherited;
  AllocateLineDC;
end;

procedure TWMTimeLine.WMDestroy(var Message: TWMDestroy);
begin
  inherited;
  ReleaseLineDC;
end;

procedure TWMTimeLine.WMHScroll(var Message: TWMHScroll);
var
//  Key: TDBCtrlGridKey;
  SI: TScrollInfo;
  SB: TScrollBarInfo;
//  ScrollUnit: Integer;
  A, NewPos: Longint;
  P: TPoint;
  HotSpotX: Integer;
begin
  with FAudioGroup, FTimeZoneProperty do
  begin
    if (FHorzScrollMin = 0) and (FHorzScrollMax = 0) then exit;

    SB.cbSize := sizeof(SB);
    GetScrollBarInfo(Handle, OBJID_HSCROLL, SB);
    SI.cbSize := sizeof(SI);
    SI.fMask := SIF_ALL;
    GetScrollInfo(Handle, SB_HORZ, SI);
//    ScrollUnit := FFrameStep * FFrameGap;

    NewPos := FHorzScrollPos;
    case Message.ScrollCode of
      SB_LEFT: NewPos := FHorzScrollMin;
      SB_RIGHT: NewPos := FHorzScrollMax;
      SB_PAGELEFT: Dec(NewPos, ClientWidth);
      SB_PAGERIGHT: Inc(NewPos, ClientWidth);
      SB_LINELEFT: Dec(NewPos, FFrameGap);
      SB_LINERIGHT: Inc(NewPos, FFrameGap);
      SB_THUMBTRACK, SB_THUMBPOSITION:
      begin
    SI.fMask := SIF_TRACKPOS;
    GetScrollInfo(Handle, SB_HORZ, SI);

        NewPos := SI.nTrackPos;
//        A := GetScrollPos(Handle, SB_HORZ);
//    OutputDebugString(PChar(Format('%d, %d', [SI.nTrackPos, ( (SI.nMax - SI.nPage) div (SI.nPage - 17 - 30))])));
      end
      else exit;
    end;


//    ShowMessage(IntToStr(SI.nPage));
    if NewPos < FHorzScrollMin then NewPos := FHorzScrollMin;
    if NewPos > FHorzScrollMax - SI.nPage + 1 then NewPos := FHorzScrollMax - SI.nPage + 1;

    if FHorzScrollPos = NewPos then exit;

    Self.DrawRailPrev;
    SetScrollPos(Handle, SB_HORZ, NewPos, True);
// Reapint, Invalidate 모두 사용해야 끊김없는 스크롤 처리 됨
//    Self.Repaint;
//    Self.Invalidate;
//---

{    if FDragImage <> nil then
    begin
      Dec(FDragSourcePoint.X, NewPos - FHorzScrollPos);
      FDragImage.HideDragImage;
    end;
    if DragSelecting then
    begin
      Dec(FDragSelectRect.Left, NewPos - FHorzScrollPos);
    DragTrackSelect;
    end; }
    FHorzScrollPos := NewPos;
    FRailPainted := False;

    Self.VideoGroup.Repaint;
    Self.AudioGroup.Repaint;
//    Self.TimecodeBar.Repaint;
    Self.TimeZone.Repaint;
//    FRailControl.SetPosition;

{    Self.VideoGroup.Invalidate;
    Self.AudioGroup.Invalidate;
//    Self.TimecodeBar.Repaint;
    Self.TimeZone.Invalidate; }

//    Self.Repaint;
//    Self.Invalidate;

    if Assigned(FOnScrollEvent) then
      FOnScrollEvent(Self, Message);
  end;
end;

procedure TWMTimeLine.WMSize(var Msg: TWMSize);
var
  A: Integer;
FullRgn, ClientRgn, ButtonRgn: THandle;
Margin, X, Y: Integer;
NewGroupHeight: Integer;
  L, T, W, H: Integer;
  VL, VT, VW, VH: Integer;
  AL, AT, AW, AH: Integer;
  Style: NativeInt;
begin
  inherited;
  if (not WorkAreaVisible) and (FTimeZoneProperty.Visible) then
  begin
    FTimeZoneProperty.Height := Msg.Height;
//    ShowMessage(IntToStr(Msg.Height));
  end;

  FRailPainted := False;


//  else
//    FGroupDefaultHeight := Trunc(((Msg.Height - FTimeZoneProperty.Height - FHorzScrollHeight - 2) div 2)/ FVideoGroup.Height * FGroupDefaultHeight);

  L := FCompositionBarProperty.Width + 1;
  T := FTimeZoneProperty.Height;
  W := Msg.Width - FCompositionBarProperty.Width - 2 - FVertScrollWidth;
  H := Msg.Height - FTimeZoneProperty.Height - FHorzScrollHeight - 2;
  if H < 0 then H := 0;

  FDragControl.SetBounds(L, T, W, H);

  NewGroupHeight := (Msg.Height - FTimeZoneProperty.Height - FHorzScrollHeight - 2) div 2;
//  if NewGroupHeight < 0 then NewGroupHeight := 0;

  if FGroupDefaultHeight < 0 then
  begin
    FGroupDefaultHeight := NewGroupHeight;
  end
  else FGroupDefaultHeight := Round((Msg.Height - FTimeZoneProperty.Height - FHorzScrollHeight - 2) * FGroupHeightRate);
  if FGroupDefaultHeight < 0 then FGroupDefaultHeight := 0;

  if (FGroupDefaultHeight <> 0) then
    FGroupHeightRate := FGroupDefaultHeight / (Msg.Height - FTimeZoneProperty.Height - FHorzScrollHeight - 2);
  if FGroupHeightRate < 0 then FGroupHeightRate := 0;

  VL := FCompositionBarProperty.Width + 1;
  VT := FTimeZoneProperty.Height;
  VW := ClientWidth - FCompositionBarProperty.Width - 2;
  VH := FGroupDefaultHeight;

  AL := FCompositionBarProperty.Width + 1;
  AT := FTimeZoneProperty.Height + FGroupDefaultHeight + 2;
  AW := ClientWidth - FCompositionBarProperty.Width - 2;
  AH := ClientHeight - FTimeZoneProperty.Height - FGroupDefaultHeight - 3;//2;
  if AH < 0 then AH := 0;

  if AT + AH < Msg.Height then
  begin
    FGroupDefaultHeight := -1;
  end;


  FVideoGroup.SetBounds(VL, VT, VW, VH);
//  FVideoGroup.AdjustComposition;

  if VW < FHorzScrollWidth then
    FVertScrollWidth := 0
  else
    FVertScrollWidth  := GetSystemMetrics(SM_CXVSCROLL);

  if VH < FHorzScrollHeight then
    FVertScrollHeight := 0
  else
    FVertScrollHeight := GetSystemMetrics(SM_CYVSCROLL);


  FAudioGroup.SetBounds(AL, AT, AW, AH);
//  FAudioGroup.AdjustComposition;

  if AW < FHorzScrollWidth then
    FHorzScrollWidth := 0
  else
    FHorzScrollWidth  := GetSystemMetrics(SM_CXHSCROLL);

  if AH < FHorzScrollHeight then
    FHorzScrollHeight := 0
  else
    FHorzScrollHeight := GetSystemMetrics(SM_CYHSCROLL);


  VL := 1;
  VW := FCompositionBarProperty.Width;

  AL := 1;
  AW := FCompositionBarProperty.Width;
  AH := AH - FHorzScrollHeight - 1;
  if AH < 0 then AH := 0;

  FVideoGroupBar.SetBounds(VL, VT, VW, VH);
//  FVideoGroupBar.AdjustComposition;
  FAudioGroupBar.SetBounds(AL, AT, AW, AH);
//  FAudioGroupBar.AdjustComposition;

  FControlBar.SetBounds(AL, AT + AH, AW, FVertScrollWidth + 1);

  L := 1;
  T := 1;
  W := FCompositionBarProperty.Width;
  H := FTimeZoneProperty.Height;// - 1;
  if H > ClientHeight - 1 then H := ClientHeight - 1;
  FTimecodeBar.SetBounds(L, T, W, H);

  L := FCompositionBarProperty.Width + 1;
  T := 1;
  W := Msg.Width - FCompositionBarProperty.Width - FVertScrollWidth - 2;
  H := Msg.Height - FHorzScrollHeight;// - 1;
  if H > ClientHeight - 1 then H := ClientHeight - 1;

  FTimeZone.SetBounds(L, T, W, H);
{  FTimeZone.Width := Msg.Width - FVertScrollWidth;
//  FTimeZone.Height := Msg.Height - FHorzScrollHeight;
  FTimeZone.Height := FTimeZoneProperty.Height;  }

//  FTimeZone.FTimecodeBarRect := FTimeZone.ClientRect;
//  FTimeZone.FTimecodeBarRect.Left := FCompositionBarProperty.Width + 1;

//  FTimeZone.FTimecodeBarRect := FTimeZone.ClientRect;
//  FTimeZone.FTimecodeBarRect.Right := FCompositionBarProperty.Width;

//  W := FTimeZoneProperty.RailImage.Bitmap.Width;
//  FRailControl.SetBounds(FRailControl.Left, T, W, H);
//  FRailControl.SetPosition;
//  FRailControl.Repaint;
{  FRailControl.Left := FCompositionBarProperty.Width + 100;
  FRailControl.Top := 0;
  FRailControl.Width := FTimeZoneProperty.RailImage.Bitmap.Width;
  FRailControl.Height := MSg.Height;
  FRailControl.Visible := True; }
//  FRailControl.BringToFront;
//  FRailControl.Brush.Style := bsClear;

  FNowhereRect := FTimeZone.ClientRect;
  FNowhereRect.Left   := FCompositionBarProperty.Width + FTimeZone.ClientWidth + 1;
  FNowhereRect.Right  := ClientWidth;

{  if not WorkAreaVisible then
  begin
    L := 0;
    T := 0;
    W := 0;
    H := 0;
    FDragControl.SetBounds(L, T, W, H);
    FVideoGroup.SetBounds(L, T, W, H);
    FAudioGroup.SetBounds(L, T, W, H);

//    ShowMessage(IntToStr(Msg.Height));
    exit;
  end;  }



{  FVideoGroup.Width := Msg.Width - FBarWidth - 2;// - FVertScrollWidth;
  FAudioGroup.Width := Msg.Width - FBarWidth - 2;// - FVertScrollWidth;

  FVideoGroup.Height := FGroupDefaultHeight;//(Msg.Height - FTimeZoneProperty.Height - FHorzScrollHeight - 2) div 2;
  FAudioGroup.Height := Msg.Height - FTimeZoneProperty.Height - FVideoGroup.Height - 2;// - + FHorzScrollHeight;
  FVideoGroup.Left := FBarWidth + 1;
  FAudioGroup.Left := FBarWidth + 1;
  FVideoGroup.Top := FTimeZoneProperty.Height;
  FAudioGroup.Top := FTimeZoneProperty.Height + FVideoGroup.Height + 2;

  FVideoGroupBar.Width := BarWidth;
  FAudioGroupBar.Width := BarWidth;

  FVideoGroupBar.Height := FVideoGroup.Height;
  FAudioGroupBar.Height := FAudioGroup.Height;
  FVideoGroupBar.Left := 1;
  FAudioGroupBar.Left := 1;
  FVideoGroupBar.Top := FVideoGroup.Top;
  FAudioGroupBar.Top := FAudioGroup.Top; }

  FGroupBarVertSplitRect := Rect(0, FVideoGroup.Top + FVideoGroup.Height, FCompositionBarProperty.Width, FAudioGroup.Top);
  FGroupVertSplitRect := Rect(FCompositionBarProperty.Width + 1, FVideoGroup.Top + FVideoGroup.Height, ClientWidth, FAudioGroup.Top);
  FCompHorzSplitRect  := Rect(FCompositionBarProperty.Width - 3, FTimeZoneProperty.Height, FCompositionBarProperty.Width + 1, ClientHeight - FHorzScrollHeight);

//  FSaveHeight := FGroupDefaultHeight;
//  FCompVertSplitRect  := Rect(BarWidth - 5, FTimeZoneProperty.Height, BarWidth + 5, ClientHeight);
//  FCompHorzSplitRect  := Rect(TRect;
{  FRailXPoster.Width := FTimeZoneProperty.RailImage.Width;
  FRailXPoster.Height := Msg.Height - FTimeZone.Height - FHorzScrollHeight + FTimeZoneProperty.RailImage.Height - 1;
  FRailXPoster.Top := FTimeZone.Height - FTimeZoneProperty.RailImage.Height;
//  FRailXPoster.Invalidate;

with FRailXPoster do
begin
Margin := (Width - ClientWidth) div 2;
FullRgn := CreateRectRgn(0, 0, Width, Height);
X := Margin;
Y := Height - ClientHeight - Margin;
ClientRgn := CreateRectRgn(X, Y, X + ClientWidth, Y + ClientHeight);
CombineRgn(FullRgn, FullRgn, ClientRgn, RGN_DIFF);

//*******************************************************************************
// 여기에서 보여주고 싶은 컨트롤의 역역은 투명한 영역에서 제외를 한다.
// 아래의 코드는 폼에 버튼이 하나 있다는 설정하에 코딩한 것임.
// 보여주고 싶은 컨트롤의 영역은 아래의 코드를 참고해서 모두 제거해 주어야함.
{X := X + FTimeZoneProperty.RailImage.Width div 2;
Y := Y; }
{ButtonRgn := CreateRectRgn(0, 0, Width, FTimeZoneProperty.RailImage.Height);
CombineRgn(FullRgn, FullRgn, ButtonRgn, RGN_OR);

ButtonRgn := CreateRectRgn(FTimeZoneProperty.RailImage.Height, FTimeZoneProperty.RailImage.Width div 2 - 1, FTimeZoneProperty.RailImage.Width div 2 - 1, Height);
CombineRgn(FullRgn, FullRgn, ButtonRgn, RGN_OR);
//*******************************************************************************

// 새로운 윈도 영역을 설정
SetWindowRgn(Handle, FullRgn, True);
end; }


{  UpdateScrollRange;
  AdjustVideoCompositions;
  AdjustAudioCompositions;
  Invalidate; }

//  Paint;
{  FVideoGroup.Paint;
  FAudioGroup.Paint;

  VideoCompositions[0].Paint;
  FTimeZone.Paint; }
//  if UseRightToLeftAlignment then Invalidate;

  UpdateScrollRange;
  if Assigned(FOnSizeChangedEvent) then FOnSizeChangedEvent(Self);
//        Style := GetWindowLong(Handle, GWL_STYLE);
//        SetWindowLong(Handle, GWL_STYLE, Style or WS_CLIPCHILDREN);
end;

procedure TWMTimeLine.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  R: TRect;
begin
//exit;
Canvas.Brush.Color := $003E3E3E;//$0097A3A5;
  R := ClientRect;
  R.Right  := R.Right - FVertScrollWidth;
  R.Bottom := R.Bottom - FHorzScrollHeight;
    FrameRect(Message.DC, R, Canvas.Brush.Handle);
    R := ClientRect;
    R.Left := R.Left + 1;
    R.Right := R.Right - 1;
    R.Top := FVideoGroup.Top + FVideoGroup.Height - 1;;
    R.Bottom := FAudioGroup.Top;

    FillRect(Message.DC, R, Canvas.Brush.Handle);

    R := ClientRect;
    R.Bottom := FTimeZoneProperty.Height;
    R.Left := CompositionBarProperty.Width + FTimeZone.Width + 1;

    FillRect(Message.DC, R, Canvas.Brush.Handle);

{    R := ClientRect;
    R.Top := R.Bottom - FHorzScrollHeight;
    R.Left := FTimeZone.Width;

    FillRect(Message.DC, R, Canvas.Brush.Handle); }

    Message.Result := 0;
//    Draw;
//    Message.Result := 1;
//    DefaultHandler(Message);
end;

procedure TWMTimeLine.CMDrag(var Message: TCMDrag);
begin
  inherited;
  with Message, DragRec^ do
    case DragMessage of
      dmDragMove: with ScreenToClient(Pos) do DoDragOver(Source, X, Y, Message.Result <> 0);
      dmDragEnter:
        begin
  FDragTracking := True;
  if ((Source as TDragControlObject).Control <> Self) and (FDragImage = nil) then
  begin
//    ShowMessage(TWinControl((Source as TDragControlObject).Control).Name);
//    ShowMessage(TWinControl(Target).Name);
          with ScreenToClient(Pos) do
    DoDragEnter(Source, X, Y);
  end;


//          if FDragImage <> nil then
          begin
//            ShowMessage('1');
           with ScreenToClient(Pos) do begin
//      CreateDragImage(FDragOrgRect);
//      FDragImage.SetDragImage(0, X, Y - FDragOrgRect.Top);
//      FDragImage.ShowDragImage;// BeginDrag(Handle, X, Y);
//      FDragSourcePoint := Point(X, Y);
//             FDragImage.BeginDrag(Handle, X, Y);
             end;
//            FDragImage.ShowDragImage;
          end;
{          GetCursorPos(P);
          P := ScreenToClient(P);
          Application.MainForm.Caption := Format('X : %d, Y : %d', [P.X, P.Y]);
          //
          if (P.X < 0) or (P.X > Width) or (P.Y < 0) or (P.Y > Height) then  }
//          Application.MainForm.Caption := '';
          FDragObject := TDragObject(Source);
        end;
      dmDragCancel:
        begin
          with ScreenToClient(Pos) do DoDragCancel(Target, X, Y);
//          DrawDragLinePrev;
          if FDragObject <> nil then FDragObject := nil;
        end;
      dmDragLeave:
        begin
//          if FDragImage <> nil then
          begin
//            with ScreenToClient(Pos) do
//              if Pos.X <= 0 then
  FDragTracking := False;
            DrawDragLinePrev;
            if FDragImage <> nil then FDragImage.HideDragImage;
//          Target
//          ShowMessage(Target.GetName);
  if ((Source as TDragControlObject).Control <> Self) and (FDragImage <> nil) then
  begin
//    ShowMessage(TWinControl((Source as TDragControlObject).Control).Name);
//    ShowMessage(TWinControl(Target).Name);
          with ScreenToClient(Pos) do
            DoDragLeave(Source, X, Y);
  end;
//          if (Source <> Target) and (FDragImage <> nil) then
//            with ScreenToClient(Pos) do FDragImage.EndDrag;
//      FDragImage.HideDragImage;// EndDrag;
//      FDragImage.Free;
//      FDragImage := nil;
          end;
//          if Source <> TDragObject(Self) then
//          ShowMessage(TWinControl(Source).name);
          if FDragObject <> nil then FDragObject := nil;
        end;
      dmDragDrop:
        begin
          with ScreenToClient(Pos) do DoDragDrop(Target, X, Y);
          if FDragObject <> nil then FDragObject := nil;
        end;
    end
end;

procedure TWMTimeLine.CMExit(var Message: TCMExit);
begin
  inherited;
  with TimecodeBar do
    if FTimecodeEdit <> nil then
    begin
      FTimecodeEdit.Hide;
    end;
end;

procedure TWMTimeLine.WMPaint(var Message: TWMPaint);
begin
  inherited;
  DrawLinePrev;
  DrawRailPrev;
end;

procedure TWMTimeLine.Paint;
var
  L, T, W, H: Integer;
  R: TRect;
  P: TPoint;
begin
  inherited;
//  GetParentForm(Self).Caption := IntToStr(Canvas.ClipRect.Left) + ' : ' + IntToStr(Canvas.ClipRect.Top) + ' : ' +
//                                 IntToStr(Canvas.ClipRect.Right) + ' : ' + IntToStr(Canvas.ClipRect.Bottom);

//    DrawRailPrev;
//  GetCursorPos(P);
//  P := ScreenToClient(P);
  R := ClientRect;
  Canvas.Brush.Color := $003E3E3E;//$00797979;
  Canvas.FrameRect(R);

  R := ClientRect;
  InflateRect(R, -1, -1);
  R.Bottom := TimeZoneProperty.Height;
  R.Left := CompositionBarProperty.Width + TimeZone.Width + 1;
  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  R := ClientRect;
  R.Left := R.Left + 1;
  R.Right := R.Right - 1;
  R.Top := VideoGroup.Top + VideoGroup.ClientHeight;
  R.Bottom := AudioGroup.Top;
  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);
end;

procedure TWMTimeLine.ClearTrackGap;
var
  I: Integer;
  Comp: TComposition;
begin
  DrawRailPrev;
  try
    for I := 0 to VideoCompositionList.Count - 1 do
    begin
      Comp := VideoCompositions[I];
      if (Comp.GapInPoint <> 0) or (Comp.GapOutPoint <> 0) then
      begin
        Comp.GapInPoint := 0;
        Comp.GapOutPoint := 0;
        Comp.Repaint;
      end;
    end;

    for I := 0 to AudioCompositionList.Count - 1 do
    begin
      Comp := AudioCompositions[I];
      if (Comp.GapInPoint <> 0) or (Comp.GapOutPoint <> 0) then
      begin
        Comp.GapInPoint := 0;
        Comp.GapOutPoint := 0;
        Comp.Repaint;
      end;
    end;
  finally
    DrawRailNext;
  end;
end;

procedure TWMTimeLine.CheckingTrackGap(X, Y: Integer);
var
  HitTests: THitTests;
  I, F: Integer;
  Comp: TComposition;
  Track: TTrack;
  GapFlag: Boolean;
  GapInPoint, GapOutPoint: Integer;
begin
  Comp := GetCompositionAt(X, Y);
//  if Comp = nil then exit;
//  if Comp.Tracks.Count <= 0 then exit;

  if Comp <> nil then
  begin
    if Comp.Tracks.Count <= 0 then
    begin
      ClearTrackGap;
      exit;
    end;

    F := GetFrameNumberFromXPos(X);
    GapFlag := True;
    for I := 0 to Comp.Tracks.Count - 1 do
    begin
      Track := Comp.Tracks[I];
      if InRange(F, Track.InPoint, Track.OutPoint) then
      begin
        GapFlag := False;
        ClearTrackGap;
        exit;
      end;
    end;

    if GapFlag then
    begin
      GapInPoint   := 0;
      GapOutPoint  := TimeZoneProperty.FrameCount;
      for I := 0 to Comp.Tracks.Count - 1 do
      begin
        Track := Comp.Tracks[I];
        if (F > Track.OutPoint) and (GapInPoint < Track.OutPoint) then GapInPoint := Track.OutPoint;
        if (F < Track.InPoint) and (GapOutPoint > Track.InPoint) then GapOutPoint := Track.InPoint;
      end;

      if GapOutPoint = TimeZoneProperty.FrameCount then GapOutPoint := 0;

      if (Comp.GapInPoint <> GapInPoint) or (Comp.GapOutPoint <> GapOutPoint) then
      begin
        ClearTrackGap;

        Comp.GapInPoint   := GapInPoint;
        Comp.GapOutPoint  := GapOutPoint;
        DrawRailPrev;
        try
          Comp.Repaint;
        finally
          DrawRailNext;
        end;
      end;
    end;
  end
  else
  begin
    HitTests := GetHitTestInfoAt(X, Y);
    if (htVideoBlank in HitTests) or (htAudioBlank in HitTests) or
       (htVideoComp in HitTests) or (htAudioComp in HitTests) then
      ClearTrackGap;
  end;
end;

procedure TWMTimeLine.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  SplitPos: Integer;
  P: TPoint;
  I, J, V, InXPos, OutXPos: Integer;
  R: TRect;
  VTrack: TTrack;
  ATrack: TTrack;
  NewSelectedTrack: TTrack;
  NewSelectedTransition: TTransition;
  HitTests: THitTests;
begin
  inherited MouseDown(Button, Shift, X, Y);
  FMousePoint := Point(X, Y);
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseDown');
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseDown');
  HitTests := GetHitTestInfoAt(X, Y);
  if Button = mbLeft then
  begin
    FClicked := True;
    SetFocus;
{    SplitPos := GetXPosFromFrameNumber(FrameNumber);

    GetCursorPos(P);
    P := FAudioGroup.ScreenToClient(P);
    if InRange(P.X, 1, FAudioGroup.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then
    begin
      FRailInnered := True;

      DrawLinePrev;
      DrawRailPrev;
      FFrameNumber := GetFrameNumberFromXPos(X);
      DrawRailNext;
    end  }
    if (htGroupBarVertSplit in HitTests) and (FGroupBarVertSplitEnabled) then
    begin
      FGroupBarVertSplitInnered := True;
      FSplitYPos := FGroupBarVertSplitRect.Top;
      DrawVertSplit;
    end
    else if (htGroupVertSplit in HitTests) and (FGroupVertSplitEnabled) then
    begin
      FGroupVertSplitInnered := True;
      FSplitYPos := FGroupVertSplitRect.Top;
      DrawVertSplit;
    end
    else if (htCompHorzSplit in HitTests) and (FCompHorzSplitEnabled) then
    begin
      FCompHorzSplitInnered := True;
      FSplitXPos := FCompHorzSplitRect.Right;
      FNewCompWidth := CompositionBarProperty.Width;
      DrawHorzSplit;
    end
    else if (htVideoCompSplit in HitTests) and (FVideoCompVertSplitEnabled) then
    begin
      for I := 0 to VideoCompositionList.Count - 1 do
        if (VideoCompositionBars[I] <> nil) and
           (VideoCompositionBars[I].CompositionStyle = csExpand) and
           (PtInRect(VideoCompositionBars[I].DisplayRect, Point(X, Y))) and
           (InRange(Y, VideoCompositionBars[I].DisplayRect.Top + 1, VideoCompositionBars[I].DisplayRect.Top + 5)) then
        begin
          FCompVertSplitBar := VideoCompositionBars[I];
          break;
        end;

      if FCompVertSplitBar <> nil then
      begin
        FCompVertSplitInnered := True;
        FSplitYPos := FCompVertSplitBar.DisplayRect.Top;
        FNewCompHeight := FCompVertSplitBar.Height;
        DrawVertSplit;
      end;
    end
    else if (htAudioCompSplit in HitTests) and (FAudioCompVertSplitEnabled) then
    begin
      for I := 0 to AudioCompositionList.Count - 1 do
        if (AudioCompositionBars[I] <> nil) and
           (AudioCompositionBars[I].CompositionStyle = csExpand) and
           (PtInRect(AudioCompositionBars[I].DisplayRect, Point(X, Y))) and
           (InRange(Y, AudioCompositionBars[I].DisplayRect.Bottom - 5, AudioCompositionBars[I].DisplayRect.Bottom - 1)) then
        begin
          FCompVertSplitBar := AudioCompositionBars[I];
          break;
        end;

      if FCompVertSplitBar <> nil then
      begin
        FCompVertSplitInnered := True;
        FSplitYPos := FCompVertSplitBar.DisplayRect.Bottom - 4;
        FNewCompHeight := FCompVertSplitBar.Height;
        DrawVertSplit;
      end;
    end
    else if ((htRailLine in HitTests) or (htRail in HitTests)) and
            not (htTrackHead in HitTests) and not (htTrackTail in HitTests) and
            not (htTransitionHead in HitTests) and not (htTransitionTail in HitTests) then
    begin
      FRailInnered := True;

      DrawLinePrev;
{      DrawRailPrev;
      FFrameNumber := GetFrameNumberFromXPos(X);
      DrawRailNext;  }
    end
    else if (htVideoBlank in HitTests) or
            (htVideoComp in HitTests) or
            (htAudioBlank in HitTests) or
            (htAudioComp in HitTests) then
    begin
        FDragTrackPassible := False;
        if (htTrackHead in HitTests) or (htTrackTail in HitTests) then
        begin
          FTrimTrackPassible := True;
          if (htTrackHead in HitTests) then
            FTrimTrackType := ttHead
          else
            FTrimTrackType := ttTail;
//          exit;
        end
        else if (htTransitionHead in HitTests) or (htTransitionTail in HitTests) then
        begin
          FTrimTransitionPassible := True;
        end
        else
        begin
//          FDragTrackPassible := True;
          FTrimTrackPassible := False;
          FTrimTransitionPassible := False;
        end;

      // Transition select checking;
      NewSelectedTransition := GetTransitionAt(X, Y);
      if NewSelectedTransition <> nil then
      begin
        if not (ssShift in Shift) then
        begin
          if not NewSelectedTransition.Selected then
          begin
            TrackSeletedAll(False);
            TransitionSeletedAll(False);
          end;
          NewSelectedTransition.Selected := True;
        end
        else if not (htTransitionHead in HitTests) and not (htTransitionTail in HitTests) then
        begin
          NewSelectedTransition.Selected := not NewSelectedTransition.Selected;
        end;
        if NewSelectedTransition.Selected then FTrimTransition := NewSelectedTransition
        else FTrimTransition := nil;
{        if NewSelectedTransition.Selected then
        begin
          if FSelectedTransitionList.IndexOf(NewSelectedTransition) < 0 then
            FSelectedTransitionList.Add(NewSelectedTransition);
          FTrimTransition := NewSelectedTransition;
        end
        else
        begin
          if FSelectedTransitionList.IndexOf(NewSelectedTransition) >= 0 then
            FSelectedTransitionList.Remove(NewSelectedTransition);
          FTrimTransition := nil;
        end;}

        ClearTrackGap;
        FDragSelectPossible := False;
        FDragTrackPassible := False;
        exit;
      end;

      // Track select checking
      NewSelectedTrack := GetTrackAt(X, Y);
      if NewSelectedTrack <> nil then
      begin
        if (NewSelectedTrack.Composition.CompositionBar <> nil) and NewSelectedTrack.Composition.CompositionBar.TrackLock then
        begin
          TrackSeletedAll(False);
          TransitionSeletedAll(False);
          FDragSelectPossible := True;
          exit;
        end;
        if not (ssShift in Shift) then
        begin
          if not NewSelectedTrack.Selected then
          begin
            TrackSeletedAll(False);
            TransitionSeletedAll(False);
          end;
          NewSelectedTrack.Composition.SelectedTrack := NewSelectedTrack;
        end
        else
        begin
          if NewSelectedTrack.Selected then
          begin
            NewSelectedTrack.Selected := False;
          end
          else NewSelectedTrack.Composition.SelectedTrack := NewSelectedTrack;
        end;

        ClearTrackGap;
        FDragTrackPassible := True;
        FDragSelectPossible := False;
//        BeginDrag(False);
      end
      else
      begin
        if not (ssShift in Shift) then
        begin
        TrackSeletedAll(False);
        TransitionSeletedAll(False);
        end;
        FDragSelectPossible := True;
        FDragSelectMode := not (ssShift in Shift);
      end;

    end;


//    FRailInnered := True;
//  AllocateLineDC;
//      DrawLine;
  end;
end;

procedure TWMTimeLine.MouseMove(Shift: TShiftState; X, Y: Integer);
//const
//  HitTestValues: array[htVideoBlank.. htNowhere] of String = ('VideoBlank', 'AudioBlank', 'VideoComp', 'AudioComp', 'VideoScroll', 'AudioScroll',
//  'HorzScrol', 'TimeLine', 'Rail', 'RailLine', 'Nowhere');
var
  NewRailXPos, F: Integer;
  NewSize, Split: Integer;
  SplitPos: Integer;
  P: TPoint;
  I, J, V: Integer;
  R, T: TRect;
  Track: TTrack;
  HitTests: THitTests;
  NewSelectedTrack: TTrack;
  HitTestStr: String;
//  MouseMoved: Boolean;
begin
  inherited MouseMove(Shift, X, Y);
//  MouseMoved := (FMousePoint.X <> X) or (FMousePoint.Y <> Y);

  HitTests := GetHitTestInfoAt(X, Y);

{  if htVideoBlank in HitTests then HitTestStr := HitTestStr + 'VideoBlank' + ' : ';
  if htAudioBlank in HitTests then HitTestStr := HitTestStr + 'AudioBlank' + ' : ';
  if htVideoComp in HitTests then HitTestStr := HitTestStr + 'VideoComp' + ' : ';
  if htAudioComp in HitTests then HitTestStr := HitTestStr + 'AudioComp' + ' : ';
  if htVideoScroll in HitTests then HitTestStr := HitTestStr + 'VideoScroll' + ' : ';
  if htAudioScroll in HitTests then HitTestStr := HitTestStr + 'AudioScroll' + ' : ';
  if htVideoBarBlank in HitTests then HitTestStr := HitTestStr + 'VideoBarBlank' + ' : ';
  if htAudioBarBlank in HitTests then HitTestStr := HitTestStr + 'AudioBarBlank' + ' : ';
  if htVideoCompBar in HitTests then HitTestStr := HitTestStr + 'VideoCompBar' + ' : ';
  if htAudioCompBar in HitTests then HitTestStr := HitTestStr + 'AudioCompBar' + ' : ';
  if htGroupBarVertSplit in HitTests then HitTestStr := HitTestStr + 'GroupVertSplit' + ' : ';
  if htVideoCompSplit in HitTests then HitTestStr := HitTestStr + 'VideoCompSplit' + ' : ';
  if htAudioCompSplit in HitTests then HitTestStr := HitTestStr + 'AudioCompSplit' + ' : ';
  if htCompHorzSplit in HitTests then HitTestStr := HitTestStr + 'CompHorzSplit' + ' : ';
  if htHorzScroll in HitTests then HitTestStr := HitTestStr + 'HorzScroll' + ' : ';
  if htTimecodeBar in HitTests then HitTestStr := HitTestStr + 'TimecodeBar' + ' : ';
  if htTimeZone in HitTests then HitTestStr := HitTestStr + 'TimeZone' + ' : ';
  if htControlBar in HitTests then HitTestStr := HitTestStr + 'ControlBar' + ' : ';
  if htRail in HitTests then HitTestStr := HitTestStr + 'Rail' + ' : ';
  if htRailLine in HitTests then HitTestStr := HitTestStr + 'RailLine' + ' : ';
  if htToLeft in HitTests then HitTestStr := HitTestStr + 'ToLeft' + ' : ';
  if htToRight in HitTests then HitTestStr := HitTestStr + 'ToRight' + ' : ';
  if htToTop in HitTests then HitTestStr := HitTestStr + 'ToTop' + ' : ';
  if htToBottom in HitTests then HitTestStr := HitTestStr + 'ToBottom' + ' : ';
  if htNowhere in HitTests then HitTestStr := HitTestStr + 'Nowhere' + ' : ';

  GetParentForm(Self).Caption := HitTestStr;}
//  OutputDebugString(PChar(HitTestStr));
//  GetParentForm(Self).Caption := HitTestValues[H];
//GetParentForm(Self).Caption := IntToStr(X) + ': ' + IntToStr(Y);
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseMove');
//  GetParentForm(Self).Caption := IntToStr(GetFrameNumberFromXPos(X));
//    if not FRailDrawPossible then  exit;
//  if csLoading in ComponentState then exit;


  if (FFrameSelectEnabled) and (FRailInnered) and (FClicked) and (not FViewSplitter) then
  begin
//    if FClicked then //and MouseMoved{(ssLeft in Shift)} then
    begin
//      if InRange(X, 1, FAudioGroup.ClientWidth - 1) then
      begin
{        if X < CompositionBarProperty.Width + 1 then
          F := ViewMinFrameNumber//(CompositionBarProperty.Width + 1)
        else if X > TimeZone.ClientWidth + CompositionBarProperty.Width then
          F := ViewMaxFrameNumber// GetFrameNumberFromXPos(TimeZone.ClientWidth + CompositionBarProperty.Width)
        else F := GetFrameNumberFromXPos(X); }

        F := GetFrameNumberFromXPos(X);
        if (F < ViewMinFrameNumber) then F := ViewMinFrameNumber
        else if (F > ViewMaxFrameNumber) then F := ViewMaxFrameNumber;

        if FrameNumber <> F then
        begin
        {if FRailDrawPossible then }DrawRailPrev;
          FFrameNumber := F;
          TimecodeBar.FrameNumber := FFrameNumber;

        {if FRailDrawPossible then }DrawRailNext;
        FRailDrawPossible := True;

        if Assigned(FOnFrameNumberSelectedEvent) then FOnFrameNumberSelectedEvent(Self, FFrameNumber);
        end;
  {      DrawRailPrev;
        FrameNumber := GetFrameNumberFromXPos(X);
  //      if (FrameNumber <= 1) then FrameNumber := 1;
  //      RePaint;
  //      GetParentForm(Self).Caption := Format('%d', [FrameNumber]);
        DrawRailNext;   }
      end;
{    end
    else
    begin
      DrawLineNext;
      FRailInnered := False; }
    end;
  end
  else if FClicked {and MouseMoved{(ssLeft in Shift)} and (FGroupBarVertSplitInnered) then
  begin
    DrawVertSplit;
    CalcGroupVertSplitSize(Y);
//    FSplitYPos := Y;
    DrawVertSplit;
    Screen.Cursor := crVSplit
  end
  else if FClicked {and MouseMoved{(ssLeft in Shift)} and (FGroupVertSplitInnered) then
  begin
    DrawVertSplit;
    CalcGroupVertSplitSize(Y);
//    FSplitYPos := Y;
    DrawVertSplit;
    Screen.Cursor := crVSplit
  end
  else if FClicked {and MouseMoved{(ssLeft in Shift)} and (FCompHorzSplitInnered) then
  begin
    DrawHorzSplit;
    CalcCompHorzSplitSize(X);
//    FSplitYPos := Y;
    DrawHorzSplit;
    Screen.Cursor := crHSplit
  end
  else if FClicked {and MouseMoved{(ssLeft in Shift)} and (FCompVertSplitInnered) then
  begin
    DrawVertSplit;
    CalcCompVertSplitSize(Y);
//    FSplitYPos := Y;
    DrawVertSplit;
//    Screen.Cursor := crVSplit;
  end
  else
  begin
    if FClicked {and MouseMoved{(ssLeft in Shift)} then
    begin
      if FTrimTrackPassible then DoStartTrimTrack(X, Y)
      else if FTrimTracking then DoTrimTrackOver(X, Y)
      else if FTrimTransitionPassible then DoStartTrimTransition(X, Y)
      else if FTrimTransitioning then DoTrimTransitionOver(X, Y)
      else if FDragSelectPossible then
      begin
        Screen.Cursor := crCross;
        if DragSelecting then
        begin
          DrawDragSelectRect;
          DragSelectRect := Rect(DragSelectRect.Left, DragSelectRect.Top, X, Y);
        end
        else
        begin
          FDragSelecting := True;
          DragSelectRect := Rect(X, Y, X, Y);
//          Screen.Cursor := crCross;
          if FDragSelectMode then
          begin
          TrackSeletedAll(False);
          TransitionSeletedAll(False);
          end;
          DragSelectePossibleAll(False);
          ClearTrackGap;
        end;

        DrawDragSelectRect;

        DragTrackSelect(FDragSelectMode);
      end
      else if FDragTrackPassible then
      begin
        BeginDrag(False);
      end;

{      else
      begin
        NewSelectedTrack := GetTrackAt(X, Y);
        if NewSelectedTrack <> nil then
          BeginDrag(False);
//        else
//        DraggingTrack(X, Y);
      end; }
    end
    else
    begin
{      SplitPos := GetXPosFromFrameNumber(FrameNumber);

      GetCursorPos(P);
      P := FAudioGroup.ScreenToClient(P);
      if InRange(P.X, 1, FAudioGroup.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then
        Screen.Cursor := crHSplit
      else Screen.Cursor := crDefault;  }
      if ((htGroupBarVertSplit in HitTests) and (FGroupBarVertSplitEnabled)) or
         ((htGroupVertSplit in HitTests) and (FGroupVertSplitEnabled)) or
         ((htVideoCompSplit in HitTests) and (FVideoCompVertSplitEnabled)) or
         ((htAudioCompSplit in HitTests) and (FAudioCompVertSplitEnabled)) then
        Screen.Cursor := crVSplit
      else if (htTrackHead in HitTests) then
        Screen.Cursor := crTrackHead
      else if (htTrackTail in HitTests)  then
        Screen.Cursor := crTrackTail
      else if (htTransitionHead in HitTests) then
        Screen.Cursor := crTrackHead
      else if (htTransitionTail in HitTests) then
        Screen.Cursor := crTrackTail
      else if (htRailLine in HitTests) or
              ((htCompHorzSplit in HitTests) and (FCompHorzSplitEnabled)) then
        Screen.Cursor := crHSplit
      else Screen.Cursor := crDefault;
    end;
  end;

//  NewRailXPos := X;
//  DrawLine;
//  if FRailXPos <> NewRailXPos then
//  if FDrawCompleted then
  if //(htTimeZone in HitTests) or
     (htVideoBlank in HitTests) or
     (htAudioBlank in HitTests) or
     (htVideoComp in HitTests) or
     (htAudioComp in HitTests) or
     (htGroupVertSplit in HitTests) then
  begin
        if X < CompositionBarProperty.Width + 1 then
          NewRailXPos := CompositionBarProperty.Width + 1// + HorzScrollPos
        else if X > TimeZone.ClientWidth + CompositionBarProperty.Width - 1 then
          NewRailXPos := TimeZone.ClientWidth + CompositionBarProperty.Width - 1
        else NewRailXPos := X;
    if not FRailInnered then DrawLinePrev;
    FRailXPos := NewRailXPos;
  //  DrawLine;
    if not FRailInnered then DrawLineNext;
  end;

  if (FRailInnered and (ssLeft in Shift)) or FDragSelecting or FTrimTracking then
  begin
//    if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
//    if X > ClientWidth then
//      Perform(WM_HSCROLL, SB_LINERIGHT, 0);
      //SendMessage(Handle, SB_LINERIGHT, 0, 0);
{  end
  else
  begin
    if Assigned(FHorzScrollThread) and not (FHorzScrollThread.Suspended) then FHorzScrollThread.Suspend; }
  end;

  FMousePoint := Point(X, Y);
  exit;


  if not FRailInnered and (ssLeft in Shift) then
  begin
    GetCursorPos(P);
    P := ScreenToClient(P);
    if FDragSelecting then
    begin
      DrawDragSelectRect;
      FDragSelectRect := Rect(FDragSelectRect.Left, FDragSelectRect.Top, P.X, P.Y);
    end
    else
    begin
      FDragSelecting := True;
      FDragSelectRect := Rect(P.X, P.Y, P.X, P.Y);
    end;

    DrawDragSelectRect;
  end;

  if FRailInnered and not (ssLeft in Shift) then
  begin
    DrawLineNext;
    FRailInnered := False;
  end;

  if FRailInnered and (ssLeft in Shift) then
  begin
  if InRange(X, 1, FAudioGroup.ClientWidth - 1) then
  begin
      if FRailDrawPossible then DrawRailPrev;
      FFrameNumber := GetFrameNumberFromXPos(X);
      TimecodeBar.FrameNumber := FFrameNumber;
      if FRailDrawPossible then DrawRailNext;
      FRailDrawPossible := True;

    if Assigned(FOnFrameNumberSelectedEvent) then
    begin
      FOnFrameNumberSelectedEvent(Self, FFrameNumber);
    end;
{      DrawRailPrev;
      FrameNumber := GetFrameNumberFromXPos(X);
//      if (FrameNumber <= 1) then FrameNumber := 1;
//      RePaint;
//      GetParentForm(Self).Caption := Format('%d', [FrameNumber]);
      DrawRailNext;   }
  end;
  end
  else
  begin
  SplitPos := GetXPosFromFrameNumber(FrameNumber);

  GetCursorPos(P);
  P := FAudioGroup.ScreenToClient(P);
  if InRange(P.X, 1, FAudioGroup.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then
    Screen.Cursor := crHSplit
  else Screen.Cursor := crDefault;
  end;

  NewRailXPos := X;
//  DrawLine;
//  if FRailXPos <> NewRailXPos then
  if FDrawCompleted then
  begin
  if not FRailInnered then DrawLinePrev;
  FRailXPos := x;
//  DrawLine;
  if not FRailInnered then DrawLineNext;
  end;

  if (FRailInnered and (ssLeft in Shift)) or FDragSelecting or FTrimTracking then
  begin
    if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
//    if X > ClientWidth then
//      Perform(WM_HSCROLL, SB_LINERIGHT, 0);
      //SendMessage(Handle, SB_LINERIGHT, 0, 0);
  end
  else
  begin
    if Assigned(FHorzScrollThread) and not (FHorzScrollThread.Suspended) then FHorzScrollThread.Suspend;
  end;
end;

procedure TWMTimeLine.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  HitTests: THitTests;
  NewSelectedTrack: TTrack;
  NewSelectedTransition: TTransition;
begin
  inherited MouseUp(Button, Shift, X, Y);
  FMousePoint := Point(X, Y);
  if (Button = mbLeft) and (FClicked) then
  begin
    if FDragSelecting then
    begin
      DrawDragSelectRect;
      FDragSelectPossible := False;
      FDragSelecting := False;
    end
    else if FRailInnered then
    begin
      DrawLineNext;
      FRailInnered := False;
    end
    else if FGroupBarVertSplitInnered then
    begin
      DrawVertSplit;
      FGroupBarVertSplitInnered := False;

      GroupDefaultHeight := FSplitYPos - TimeZoneProperty.Height;
    end
    else if FGroupVertSplitInnered then
    begin
      DrawVertSplit;
      FGroupVertSplitInnered := False;

      GroupDefaultHeight := FSplitYPos - TimeZoneProperty.Height;
    end
    else if FCompHorzSplitInnered then
    begin
      DrawHorzSplit;
      FCompHorzSplitInnered := False;
      CompositionBarProperty.Width := FNewCompWidth;
    end
    else if FCompVertSplitInnered then
    begin
      DrawVertSplit;
      FCompVertSplitInnered := False;
      FCompVertSplitBar.Height := FNewCompHeight;
      FCompVertSplitBar.GroupBar.AdjustComposition;
      Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
      ViewAreaRepaint;
//      FCompVertSplitBar.Composition.Height := FNewCompHeight;
//      VideoGroupBar.AdjustComposition;
//      VideoGroup.AdjustComposition;
    end
    else if FTrimTracking then
    begin
      DoTrimTrackDrop(X, Y);
      DoEndTrimTrack(X, Y);
    end
    else if FTrimTransitioning then
    begin
      DoTrimTransitionDrop(X, Y);
      DoEndTrimTransition(X, Y);
    end
    else //if SelectedTrack = nil then
    begin
      CheckingTrackGap(X, Y);
    end;

//    if Assigned(FHorzScrollThread) and not (FHorzScrollThread.Suspended) then FHorzScrollThread.Suspend;
    FClicked := False;
    FViewSplitter := False;
  end
  else if Button = mbRight then
  begin
    HitTests := GetHitTestInfoAt(X, Y);
    if (htVideoBlank in HitTests) or
       (htVideoComp in HitTests) or
       (htAudioBlank in HitTests) or
       (htAudioComp in HitTests) then
    begin
      FDragTrackPassible := False;
      if (htTrackHead in HitTests) or (htTrackTail in HitTests) then
      begin
        FTrimTrackPassible := True;
        if (htTrackHead in HitTests) then
          FTrimTrackType := ttHead
        else
          FTrimTrackType := ttTail;
//          exit;
      end
      else if (htTransitionHead in HitTests) or (htTransitionTail in HitTests) then
      begin
        FTrimTransitionPassible := True;
      end
      else
      begin
//          FDragTrackPassible := True;
        FTrimTrackPassible := False;
        FTrimTransitionPassible := False;
      end;

      // Transition select checking;
      NewSelectedTransition := GetTransitionAt(X, Y);
      if NewSelectedTransition <> nil then
      begin
        if not (ssShift in Shift) then
        begin
          if not NewSelectedTransition.Selected then
          begin
            TrackSeletedAll(False);
            TransitionSeletedAll(False);
          end;
          NewSelectedTransition.Selected := True;
        end
        else if not (htTransitionHead in HitTests) and not (htTransitionTail in HitTests) then
        begin
          NewSelectedTransition.Selected := not NewSelectedTransition.Selected;
        end;
        if NewSelectedTransition.Selected then FTrimTransition := NewSelectedTransition
        else FTrimTransition := nil;
{        if NewSelectedTransition.Selected then
        begin
          if FSelectedTransitionList.IndexOf(NewSelectedTransition) < 0 then
            FSelectedTransitionList.Add(NewSelectedTransition);
          FTrimTransition := NewSelectedTransition;
        end
        else
        begin
          if FSelectedTransitionList.IndexOf(NewSelectedTransition) >= 0 then
            FSelectedTransitionList.Remove(NewSelectedTransition);
          FTrimTransition := nil;
        end; }

        ClearTrackGap;
        FDragSelectPossible := False;
        FDragTrackPassible := False;
        exit;
      end;

      // Track select checking
      NewSelectedTrack := GetTrackAt(X, Y);
      if NewSelectedTrack <> nil then
      begin
        if (NewSelectedTrack.Composition.CompositionBar <> nil) and NewSelectedTrack.Composition.CompositionBar.TrackLock then
        begin
          TrackSeletedAll(False);
          TransitionSeletedAll(False);
          FDragSelectPossible := True;
          exit;
        end;
        if not (ssShift in Shift) then
        begin
          if not NewSelectedTrack.Selected then
          begin
            TrackSeletedAll(False);
            TransitionSeletedAll(False);
          end;
          NewSelectedTrack.Composition.SelectedTrack := NewSelectedTrack;
        end
        else
        begin
          if NewSelectedTrack.Selected then
          begin
            NewSelectedTrack.Selected := False;
          end
          else NewSelectedTrack.Composition.SelectedTrack := NewSelectedTrack;
        end;

        ClearTrackGap;
        FDragTrackPassible := True;
        FDragSelectPossible := False;
  //        BeginDrag(False);
      end
      else
      begin
        TrackSeletedAll(False);
        TransitionSeletedAll(False);
        FDragSelectPossible := True;
        CheckingTrackGap(X, Y);
      end;
    end;
  end;
//  Screen.Cursor := crDefault;
end;

procedure TWMTimeLine.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Repaint;
end;

procedure TWMTimeLine.CMMouseEnter(var Message: TMessage);
begin
  inherited;
//  Screen.Cursor := crDefault;
end;

procedure TWMTimeLine.CMMouseLeave(var Message: TMessage);
var
  P: TPoint;
begin
  inherited;
  GetCursorPos(P);
  P := ScreenToClient(P);
  if not PtInRect(ClientRect, P) then Screen.Cursor := crDefault;
end;

procedure TWMTimeLine.DragSelectePossibleAll(Value: Boolean);
var
  I, J, V: Integer;
  Track: TTrack;
begin
  for I := 0 to VideoCount - 1 do
  begin
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      Track.FSelectPossible := Value;
    end;
  end;

  for I := 0 to AudioCount - 1 do
  begin
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      Track.FSelectPossible := Value;
    end;
  end;
end;

procedure TWMTimeLine.DragTrackSelect(ANewSelect: Boolean);
var
  R: TRect;
  I, J, V: Integer;
  Track: TTrack;
  Selected: Boolean;
begin
  // Checking selected
  R := DragSelectRect;
  if R.Right < R.Left then
  begin
    V := R.Left;
    R.Left := R.Right;
    R.Right := V;
  end;

  if R.Bottom < R.Top then
  begin
    V := R.Top;
    R.Top := R.Bottom;
    R.Bottom := V;
  end;

  for I := 0 to VideoCount - 1 do
  begin
    if VideoCompositions[I].CompositionBar.TrackLock then Continue;

    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];

      Selected := TrackInRect(Track, R);
      if ANewSelect then Track.FDragSelect := Selected
      else
      begin
        if not Track.FSelectPossible and Track.Selected then
          begin
            if Selected then
            begin
              Track.FSelectPossible := True;
              if (Track.LinkedTrack <> nil) and (Track.LinkedTrack.FDragSelect)  then Track.LinkedTrack.FSelectPossible := True;
            end
            else Track.FDragSelect := True;
            Continue;
          end
        else if Track.FSelectPossible then Track.FDragSelect := Selected;
      end;
    end;
  end;

  for I := 0 to AudioCount - 1 do
  begin
    if AudioCompositions[I].CompositionBar.TrackLock then Continue;

    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];

      Selected := TrackInRect(Track, R);
      if ANewSelect then Track.FDragSelect := Selected
      else
      begin
        if not Track.FSelectPossible and Track.Selected then
          begin
            if Selected then
            begin
              Track.FSelectPossible := True;
              if (Track.LinkedTrack <> nil) and (Track.LinkedTrack.FDragSelect)  then Track.LinkedTrack.FSelectPossible := True;
            end
            else Track.FDragSelect := True;
            Continue;
          end
        else if Track.FSelectPossible then Track.FDragSelect := Selected;
      end;
    end;
  end;

  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    if VideoCompositions[I].CompositionBar.TrackLock then Continue;

    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      if (Track.LinkedTrack <> nil) and (Track.LinkedTrack.FDragSelect) {and
        { not (Track.LinkedTrack.Composition.CompositionBar.TrackLock)} then
        Track.FDragSelect := True;
      Track.Selected := Track.FDragSelect;
    end;
  end;

  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    if AudioCompositions[I].CompositionBar.TrackLock then Continue;

    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      if (Track.LinkedTrack <> nil) and (Track.LinkedTrack.FDragSelect) {and
        { not (Track.LinkedTrack.Composition.CompositionBar.TrackLock)} then
        Track.FDragSelect := True;
      Track.Selected := Track.FDragSelect;
    end;
  end;
end;

procedure TWMTimeLine.DrawLinePrev;
var
  P: TPoint;
  R: TRect;
begin
  if not FLineDrawed then exit;

  if FLineDC = 0 then exit;
  if FLineBitmap = nil then exit;

    P.Y := 1;
    P.X := FRailXPos;// else

  BitBlt(FLineDC, P.X, P.Y, 1, FTimeZoneProperty.Height - 1, FLineBitmap.Canvas.Handle, 0, 0, SRCCOPY);
{  R.Left := P.X;
  R.Top  := 1;
  R.Right := P.X+1;
  R.Bottom := TimeZone.Height - 1;
  InvalidateRect(TimeZone.Handle, @r, True); }
  FLineDrawed := False;
end;

procedure TWMTimeLine.DrawLineNext;
var
  P: TPoint;
begin
  if FLineDrawed then exit;
  if FLineDC = 0 then exit;
  if FLineBitmap = nil then exit;
  if TimeZoneProperty.Height <= 0 then exit;

  if (FRailXPos < CompositionBarProperty.Width + 1) then exit;
  if (FRailXPos > CompositionBarProperty.Width + TimeZone.Width - 1) then exit;

    P.Y := 1;
    P.X := FRailXPos;// else

  FLineBitmap.Width := 1;
  FLineBitmap.Height := FTimeZoneProperty.Height - 1;
  BitBlt(FLineBitmap.Canvas.Handle,0, 0, FLineBitmap.Width, FLineBitmap.Height, Canvas.Handle, P.X, P.Y, SRCCOPY);
  with P do PatBlt(FLineDC, X, Y, 1, FTimeZoneProperty.Height - 1, PATCOPY);
  FLineDrawed := True;
end;

procedure TWMTimeLine.DrawRailPrev;
var
  P: TPoint;
  XPos: Integer;
  RailWidth: Integer;
begin
//exit;
  if not Enabled then exit;
  if not FRailDrawed then exit;

  if FRailDC = 0 then exit;
  if FRailBitmap = nil then exit;
  if FRailLineBitmap = nil then exit;

  P.Y := TimeZoneProperty.Height;
  P.X := GetXPosFromFrameNumber(FrameNumber);

  if P.X < CompositionBarProperty.Width + 1 then exit;
  if P.X > ClientWidth - FVertScrollWidth - 1 then exit;

  XPos := P.X;
  RailWidth := TimeZoneProperty.RailImage.Width;
  if ((XPos - (RailWidth div 2)) < CompositionBarProperty.Width + 1) then
  begin
    RailWidth := RailWidth - (CompositionBarProperty.Width - (P.X - (RailWidth div 2)) + 1);
    XPos := CompositionBarProperty.Width + 1;
  end
  else XPos := XPos - (RailWidth div 2);

  with TimeZoneProperty do
  begin
    BitBlt(FRailDC, XPos, P.Y - FRailImage.Height, RailWidth, RailImage.Height, FRailBitmap.Canvas.Handle, 0, 0, SRCCOPY);
    BitBlt(FRailDC, P.X, P.Y, 1, ClientHeight - P.Y - FHorzScrollHeight - 1, FRailLineBitmap.Canvas.Handle, 0, 0, SRCCOPY);
  end;
  FRailDrawed := False;
end;

procedure TWMTimeLine.DrawRailNext;
var
  P: TPoint;
  XPos: Integer;
  RailWidth: Integer;
  MaskDC: HDC;
  SaveHandle: THandle;
begin
{  P.Y := TimeZoneProperty.Height;
  P.X := GetXPosFromFrameNumber(FrameNumber);

  if P.X < FCompositionBarProperty.Width + 1 then exit;
  if P.X > ClientWidth - FVertScrollWidth - 1 then exit;

//  P := ClientToScreen(P);
  XPos := P.X;
  RailWidth := TimeZoneProperty.RailImage.Width;
  XPos := XPos - (RailWidth div 2);

  FRailControl.Left := XPos;
  FRailControl.MakeTransparentArea; }

//  FRailControl.FrameNumber := FFrameNumber;
////  FRailControl.SetPosition;
//  exit;

  if not Enabled then exit;
  if FRailDrawed then exit;

  if FRailDC = 0 then exit;
  if FRailBitmap = nil then exit;
  if FRailLineBitmap = nil then exit;

  FRailRect := Rect(-1, -1, -1, -1);
  FRailLineRect := Rect(-1, -1, -1, -1);
  P.Y := TimeZoneProperty.Height;
  P.X := GetXPosFromFrameNumber(FrameNumber);

  if P.X < FCompositionBarProperty.Width + 1 then exit;
  if P.X > ClientWidth - FVertScrollWidth - 1 then exit;

//  P := ClientToScreen(P);
  XPos := P.X;
  RailWidth := TimeZoneProperty.RailImage.Width;
  if ((XPos - (RailWidth div 2)) < CompositionBarProperty.Width + 1) then
  begin
    RailWidth := RailWidth - (CompositionBarProperty.Width - (P.X - (RailWidth div 2)) + 1);
    XPos := CompositionBarProperty.Width + 1;
  end
  else XPos := XPos - (RailWidth div 2);

  with TimeZoneProperty do
  begin
    FRailBitmap.Width := RailWidth;
    FRailBitmap.Height := RailImage.Height;
    BitBlt(FRailBitmap.Canvas.Handle, 0, 0, RailWidth, RailImage.Height, Canvas.Handle, XPos, P.Y - RailImage.Height, SRCCOPY);

    if (ClientHeight - P.Y - FHorzScrollHeight - 1 >= 0) then
    begin
      FRailLineBitmap.Width := 1;
      FRailLineBitmap.Height := ClientHeight - P.Y - 1;
      BitBlt(FRailLineBitmap.Canvas.Handle, 0, 0, 1, ClientHeight - P.Y - FHorzScrollHeight - 1, Canvas.Handle, P.X, P.Y, SRCCOPY);
    end;

    SaveHandle := 0;
    MaskDC := 0;
    try
      MaskDC := CreateCompatibleDC(0);
      SaveHandle := SelectObject(MaskDC, RailImage.Bitmap.MaskHandle);
      FRailRect := Rect(XPos, P.Y - RailImage.Height, XPos + RailWidth, P.Y);
      TransparentStretchBlt(FRailDC, XPos, P.Y - RailImage.Height, RailWidth, RailImage.Height, RailImage.Bitmap.Canvas.Handle, RailImage.Width - RailWidth, 0, RailWidth, RailImage.Height, MaskDC, RailImage.Width - RailWidth, 0);
    finally
      if SaveHandle <> 0 then SelectObject(MaskDC, SaveHandle);
      if MaskDC <> 0 then DeleteDC(MaskDC);
    end;

    FRailLineRect := Rect(P.X - 5, P.Y, P.X + 5, ClientHeight - FHorzScrollHeight - 1);
    if FRailLineRect.Left < FCompositionBarProperty.Width then FRailLineRect.Left := FCompositionBarProperty.Width;
    if FRailLineRect.Right > ClientWidth - 1 then FRailLineRect.Right := ClientWidth - 1;
    if (ClientHeight - P.Y - FHorzScrollHeight - 1 >= 0) then
      with P do PatBlt(FRailDC, X, Y, 1, ClientHeight - P.Y - FHorzScrollHeight - 1, PATCOPY);
  end;

  FRailDrawed := True;
end;

procedure TWMTimeLine.DrawDragSelectRect;
var
  R, L: TRect;
  V: Integer;
begin
  if FDragSelectDC = 0 then exit;

  R := DragSelectRect;
//  GetParentForm(Self).Caption := IntToStr(R.Top);
  with R do
  begin
    if Bottom < Top then
    begin
      V := Top;
      Top := Bottom;
      Bottom := V;
    end;

    if Right < Left then
    begin
      V := Left;
      Left := Right;
      Right := V;
    end;

    L := R;
    if L.Top < TimeZoneProperty.Height then
      L.Top := TimeZoneProperty.Height;
    if L.Bottom > ClientHeight - FHorzScrollHeight - 1 then
      L.Bottom := ClientHeight - FHorzScrollHeight - 1;

    if L.Left >= ClientWidth - FVertScrollWidth then
      L.Left := ClientWidth - FVertScrollWidth;
    if L.Right >= ClientWidth - FVertScrollWidth - 1 then
      L.Right := ClientWidth - FVertScrollWidth - 1;

    if L.Left <= FCompositionBarProperty.Width then
      L.Left := FCompositionBarProperty.Width;

    if L.Right <= FCompositionBarProperty.Width then
      L.Right := FCompositionBarProperty.Width;

    if L.Top = L.Bottom then exit;
    if L.Left = L.Right then exit;

    // 윗줄
    if Top >= TimeZoneProperty.Height then
    begin
      PatBlt(FDragSelectDC, L.Left + 1, L.Top, L.Right - L.Left - 1, 1, PATINVERT);
    end;

    // 아랫줄
    if Bottom <= ClientHeight - FHorzScrollHeight then
    begin
      PatBlt(FDragSelectDC, L.Left + 1, L.Bottom - 1, L.Right - L.Left - 1, 1, PATINVERT);
    end;

    // 오른줄
    if Right < ClientWidth - FVertScrollWidth then
    begin
      PatBlt(FDragSelectDC, L.Right, L.Top, 1, L.Bottom - L.Top, PATINVERT);
    end;

    // 왼줄
    if Left > FCompositionBarProperty.Width then
      PatBlt(FDragSelectDC, L.Left, L.Top, 1, L.Bottom - L.Top, PATINVERT);
  end;
end;

procedure TWMTimeLine.DrawDragLinePrev;
var
  P: TPoint;
  X, iPos: Integer;
begin
  if not FDragDrawed then exit;

  if FDragDC = 0 then exit;
  if FDragBitmap = nil then exit;
  if FDragXPos <= CompositionBarProperty.Width then exit;
  if FDragXPos > ClientWidth - FVertScrollWidth then exit;

  P.Y := FTimeZoneProperty.Height;
  P.X := FDragXPos;
//    GetParentForm(Self).Caption := '2 : ' + IntToStr(FDragXPos);

  BitBlt(FDragDC, P.X - (20 div 2), P.Y, 20, ClientHeight - P.Y - FHorzScrollHeight, FDragBitmap.Canvas.Handle, 0, 0, SRCCOPY);

  FDragDrawed := False;
end;

procedure TWMTimeLine.DrawDragLineNext;
var
  P: TPoint;
  I, J: Integer;
  Track: TTrack;
  R: TRect;
begin
  if FDragDrawed then exit;

  if FDragDC = 0 then exit;
  if FDragBitmap = nil then exit;
  if FDragXPos <= CompositionBarProperty.Width then exit;
  if FDragXPos > ClientWidth - FVertScrollWidth then exit;

  P.Y := FTimeZoneProperty.Height;
  P.X := FDragXPos;
//    GetParentForm(Self).Caption := '1 : ' + IntToStr(FDragXPos);

  FDragBitmap.Width   := 20;
  FDragBitmap.Height  := ClientHeight - FHorzScrollHeight;
  BitBlt(FDragBitmap.Canvas.Handle, 0, 0, FDragBitmap.Width, FDragBitmap.Height, Canvas.Handle, P.X - (FDragBitmap.Width div 2), P.Y, SRCCOPY);

  FDragBrush.Color := clBlack;
  FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
  PatBlt(FDragDC, P.X, P.Y, 1, ClientHeight - P.Y - FHorzScrollHeight, PATCOPY);

  if FDragXPos = GetXPosFromFrameNumber(FrameNumber) then
  begin
    // Top line
    MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), P.Y, nil);
    LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), P.Y);
  end;

  // Video track
  for I := 0 to VideoCount - 1 do
  begin
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      R := Track.OrgDisplayRect;

      if (R.Left = P.X) or (R.Right = P.X) then
      begin
        if R.Top >= VideoGroup.DisplayRect.Top then
        begin
          MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Top, nil);
          LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Top);
        end;

        if R.Bottom <= VideoGroup.DisplayRect.Bottom then
        begin
          MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Bottom, nil);
          LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Bottom);
        end;
      end;
    end;
  end;

  // Audio track
  for I := 0 to AudioCount - 1 do
  begin
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      R := Track.OrgDisplayRect;

      if (R.Left = P.X) or (R.Right = P.X) then
      begin
        if R.Top >= AudioGroup.DisplayRect.Top then
        begin
          MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Top, nil);
          LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Top);
        end;

        if R.Bottom <= AudioGroup.DisplayRect.Bottom - FHorzScrollHeight then
        begin
          MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Bottom, nil);
          LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Bottom);
        end;
      end;
    end;
  end;

  if FDragXPos = GetXPosFromFrameNumber(FrameNumber) then
  begin
    // Bottom line
    MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), ClientHeight - FHorzScrollHeight - 1, nil);
    LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), ClientHeight - FHorzScrollHeight - 1);
  end;

  // 트랙의 시작점과 만나는 부분은 제외 (지움)
//  for I := 0 to DragTracks.Count - 1 do
  for I := 0 to FDragTrackList.Count - 1 do
  begin
    Track := FDragTrackList[I];
    R := Track.OrgDragRect;

    if R.Left = P.X then
    begin
      if Track.TrackType = ttVideo then
      begin
        if R.Top < VideoGroup.DisplayRect.Top then R.Top := VideoGroup.DisplayRect.Top - 1;
        if R.Bottom > VideoGroup.DisplayRect.Bottom then
        begin
          R.Bottom := VideoGroup.DisplayRect.Bottom;

          FDragBrush.Color := $00E4E6D7;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Top + 1, 1, R.Bottom - R.Top - 1, PATCOPY);
        end
        else
        begin
          FDragBrush.Color := $00E4E6D7;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Top + 1, 1, R.Bottom - R.Top - 2, PATCOPY);

          FDragBrush.Color := $00828C8E;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Bottom - 1, 1, 1, PATCOPY);
        end;
      end
      else if Track.TrackType = ttAudio then
      begin
        if R.Top < AudioGroup.DisplayRect.Top then R.Top := AudioGroup.DisplayRect.Top - 1;
        if R.Bottom > AudioGroup.DisplayRect.Bottom - FHorzScrollHeight then
        begin
          R.Bottom := AudioGroup.DisplayRect.Bottom - FHorzScrollHeight;

          FDragBrush.Color := $00E4E6D7;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Top + 1, 1, R.Bottom - R.Top - 1, PATCOPY);
        end
        else
        begin
          FDragBrush.Color := $00E4E6D7;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Top + 1, 1, R.Bottom - R.Top - 2, PATCOPY);

          FDragBrush.Color := $00828C8E;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Bottom - 1, 1, 1, PATCOPY);
        end;
      end;
    end;
  end;

  FDragDrawed := True;
end;

procedure TWMTimeLine.DrawTrackTrimRect;
var
  I: Integer;
  Track: TTrack;
  R, L: TRect;
  V: Integer;
begin
  if FTrimDC = 0 then exit;
//  if FDragTracks.Count <= 0 then exit;
  if FDragTrackList.Count <= 0 then exit;

//  for I := 0 to FDragTracks.Count - 1 do
  for I := 0 to FDragTrackList.Count - 1 do
  begin
    Track := FDragTrackList[I];
    R := Track.OrgDragRect;
    InflateRect(R, 0, -1);

{    if FTrimTrackType = ttHead then
      R.Left := R.Left + (FTrimXPos - FDragSourcePoint.X)
    else
      R.Right := R.Right - (FDragSourcePoint.X - FTrimXPos); }

    with R do
    begin
{    if Bottom < Top then
    begin
      V := Top;
      Top := Bottom;
      Bottom := V;
    end;

    if Right < Left then
    begin
      V := Left;
      Left := Right;
      Right := V;
    end; }

      L := R;

      if L.Right >= ClientWidth - FVertScrollWidth then
        L.Right := ClientWidth - FVertScrollWidth + 2;

      if L.Left >= ClientWidth - FVertScrollWidth then
        L.Left := ClientWidth - FVertScrollWidth + 2;

      if L.Left <= FCompositionBarProperty.Width then
        L.Left := FCompositionBarProperty.Width - 2;

      if L.Right <= FCompositionBarProperty.Width then
        L.Right := FCompositionBarProperty.Width - 2;

      if Abs(L.Left - L.Right) <= 5 then Continue;

      if Track.TrackType = ttVideo then
      begin
        if L.Top < VideoGroup.DisplayRect.Top then
          L.Top := VideoGroup.DisplayRect.Top;

        if L.Bottom > VideoGroup.DisplayRect.Bottom then
          L.Bottom := VideoGroup.DisplayRect.Bottom;

        // 윗줄
        if (Top >= VideoGroup.DisplayRect.Top) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FTrimDC, L.Left + 3, L.Top, L.Right - L.Left - 6, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= VideoGroup.DisplayRect.Bottom) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FTrimDC, L.Left + 3, L.Bottom - 3, L.Right - L.Left - 6, 3, PATINVERT);
      end
      else if Track.TrackType = ttAudio then
      begin
        if L.Top < AudioGroup.DisplayRect.Top then
          L.Top := AudioGroup.DisplayRect.Top;

        if L.Bottom > AudioGroup.DisplayRect.Bottom - FHorzScrollHeight then
          L.Bottom := AudioGroup.DisplayRect.Bottom - FHorzScrollHeight;

        // 윗줄
        if (Top >= AudioGroup.DisplayRect.Top) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FTrimDC, L.Left + 3, L.Top, L.Right - L.Left - 6, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= AudioGroup.DisplayRect.Bottom - FHorzScrollHeight) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FTrimDC, L.Left + 3, L.Bottom - 3, L.Right - L.Left - 6, 3, PATINVERT);
      end;

      // 오른줄
      if Right < ClientWidth - FVertScrollWidth - 1 then
        PatBlt(FTrimDC, L.Right - 3, L.Top, 3, L.Bottom - L.Top, PATINVERT);

      // 왼줄
      if (Left > FCompositionBarProperty.Width) and (Left < ClientWidth - FVertScrollWidth - 1) then
        PatBlt(FTrimDC, L.Left, L.Top, 3, L.Bottom - L.Top, PATINVERT);
    end;
  end;
end;

procedure TWMTimeLine.DrawTransitionTrimRect;
var
  I: Integer;
  R, L: TRect;
  V: Integer;
begin
  if FTrimDC = 0 then exit;
  if FTrimTransition = nil then exit;

    R := FTrimTransition.OrgDragRect;
    InflateRect(R, 0, -1);

    with R do
    begin
      L := R;

      if L.Right >= ClientWidth - FVertScrollWidth then
        L.Right := ClientWidth - FVertScrollWidth + 2;

      if L.Left >= ClientWidth - FVertScrollWidth then
        L.Left := ClientWidth - FVertScrollWidth + 2;

      if L.Left <= FCompositionBarProperty.Width then
        L.Left := FCompositionBarProperty.Width - 2;

      if L.Right <= FCompositionBarProperty.Width then
        L.Right := FCompositionBarProperty.Width - 2;

      if Abs(L.Left - L.Right) <= 5 then exit;

      if FTrimTransition.Track.TrackType = ttVideo then
      begin
        if L.Top < VideoGroup.DisplayRect.Top then
          L.Top := VideoGroup.DisplayRect.Top;

        if L.Bottom > VideoGroup.DisplayRect.Bottom then
          L.Bottom := VideoGroup.DisplayRect.Bottom;

        // 윗줄
        if (Top >= VideoGroup.DisplayRect.Top) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FTrimDC, L.Left + 3, L.Top, L.Right - L.Left - 6, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= VideoGroup.DisplayRect.Bottom) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FTrimDC, L.Left + 3, L.Bottom - 2, L.Right - L.Left - 6, 3, PATINVERT);
      end
      else if FTrimTransition.Track.TrackType = ttAudio then
      begin
        if L.Top < AudioGroup.DisplayRect.Top then
          L.Top := AudioGroup.DisplayRect.Top;

        if L.Bottom > AudioGroup.DisplayRect.Bottom - FHorzScrollHeight then
          L.Bottom := AudioGroup.DisplayRect.Bottom - FHorzScrollHeight;

        // 윗줄
        if (Top >= AudioGroup.DisplayRect.Top) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FTrimDC, L.Left + 3, L.Top, L.Right - L.Left - 6, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= AudioGroup.DisplayRect.Bottom - FHorzScrollHeight) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FTrimDC, L.Left + 3, L.Bottom - 2, L.Right - L.Left - 6, 3, PATINVERT);
      end;

      // 오른줄
      if Right < ClientWidth - FVertScrollWidth - 1 then
        PatBlt(FTrimDC, L.Right - 3, L.Top, 3, L.Bottom - L.Top + 1, PATINVERT);

      // 왼줄
      if (Left > FCompositionBarProperty.Width) and (Left < ClientWidth - FVertScrollWidth - 1) then
        PatBlt(FTrimDC, L.Left, L.Top, 3, L.Bottom - L.Top + 1, PATINVERT);
    end;
end;

procedure TWMTimeLine.DrawVertSplit;
var
  P: TPoint;
begin
  if FSplitYPos <= TimeZoneProperty.Height then exit;
  if FSplitYPos >= ClientHeight - GetSystemMetrics(SM_CYHSCROLL) - 4 then exit;
  
  P.X := 0;
  P.Y := FSplitYPos;
  with P do PatBlt(FSplitDC, X, Y, ClientWidth, 4, PATINVERT);
end;

procedure TWMTimeLine.CalcGroupVertSplitSize(Y: Integer);
var
  NewPos: Integer;
begin
  NewPos := Y;
  if NewPos < TimeZoneProperty.Height then
    NewPos := TimeZoneProperty.Height
  else if NewPos > ClientHeight - FHorzScrollHeight - 4 then
    NewPos := ClientHeight - FHorzScrollHeight - 4;

  FSplitYPos := NewPos;
end;

procedure TWMTimeLine.CalcCompVertSplitSize(Y: Integer);
var
  R: TRect;
  NewPos: Integer;
begin
  if FCompVertSplitBar = nil then exit;

  R := FCompVertSplitBar.DisplayRect;
  NewPos := Y;

  if FCompVertSplitBar is TVideoCompositionBar then
  begin
    if R.Bottom - Y < CompositionBarProperty.MinHeight then
      NewPos := R.Bottom - CompositionBarProperty.MinHeight //+ 2
    else if R.Bottom - Y > CompositionBarProperty.MaxHeight then
      NewPos := R.Bottom - CompositionBarProperty.MaxHeight;// + 2;

    FSplitYPos := NewPos;
    FNewCompHeight := R.Bottom - NewPos;// + 2;
  end
  else if FCompVertSplitBar is TAudioCompositionBar then
  begin
    if Y - R.Top < CompositionBarProperty.MinHeight then
      NewPos := R.Top + CompositionBarProperty.MinHeight //- 2
    else if Y - R.Top > CompositionBarProperty.MaxHeight then
      NewPos := R.Top + CompositionBarProperty.MaxHeight; //- 2;

    FSplitYPos := NewPos - 4;
    FNewCompHeight := NewPos - R.Top;// + 2;
  end;
end;

procedure TWMTimeLine.DrawHorzSplit;
var
  P: TPoint;
begin
  if FSplitXPos <= 0 then exit;
  if FSplitXPos >= ClientWidth - GetSystemMetrics(SM_CXVSCROLL) - 4 then exit;

  P.X := FSplitXPos;
  P.Y := TimeZoneProperty.Height;
  with P do PatBlt(FSplitDC, X, Y, 4, ClientHeight - FHorzScrollHeight, PATINVERT);
end;

procedure TWMTimeLine.CalcCompHorzSplitSize(X: Integer);
var
  R: TRect;
  NewPos: Integer;
begin
  NewPos := X;

  if X < CompositionBarProperty.MinWidth then
    NewPos := CompositionBarProperty.MinWidth
  else if X > CompositionBarProperty.MaxWidth then
    NewPos := CompositionBarProperty.MaxWidth;

  FSplitXPos := NewPos;
  FNewCompWidth := NewPos;
end;

function TWMTimeLine.GetDragRect: TRect;
var
  I: Integer;
  R, VideoRect, AudioRect: TRect;
  Track: TTrack;
  Comp, VideoComp, AudioComp: TComposition;
  VideoDragIndex, AudioDragIndex: Integer;
begin
  Result := Rect(MaxInt, MaxInt, 0, 0);

  VideoComp := nil;
  AudioComp := nil;
  VideoDragIndex  := VideoCount;
  AudioDragIndex  := AudioCount;
  for I := 0 to FDragTrackList.Count - 1 do
  begin
    Track := FDragTrackList[I];
    with Track do
    begin
      Comp := DragTargetComp;
      if Comp = nil then
      begin
        if TrackType = ttVideo then
        begin
          if (VideoComp <> nil) and (VideoComp <> DragSourceComp) then
            Inc(VideoDragIndex);

          Track.DragTargetIndex := VideoDragIndex;

          Comp := VideoCompositions[VideoCount - 1];
          R := Comp.DisplayRect;

          R.Top    := R.Top - (Track.DragTargetIndex - VideoCount + 1) * 19 + (Track.DragTargetIndex - VideoCount + 1);
          R.Bottom := R.Top + 19;

          VideoComp := Track.DragSourceComp;
        end
        else if TrackType = ttAudio then
        begin
          if (AudioComp <> nil) and (AudioComp <> DragSourceComp) then
            Inc(AudioDragIndex);

          Track.DragTargetIndex := AudioDragIndex;

          Comp := AudioCompositions[AudioCount - 1];
          R := Comp.DisplayRect;

          R.Top    := R.Bottom + (Track.DragTargetIndex - AudioCount) * 19 - (Track.DragTargetIndex - AudioCount) - 1;
          R.Bottom := R.Top + 19;

          AudioComp := Track.DragSourceComp;
        end
        else Continue;
      end
      else
      begin
        R := Comp.DisplayRect;
//        R.TopLeft     := Comp.ClientToParent(R.TopLeft);
//        R.BottomRight := Comp.ClientToParent(R.BottomRight);
      end;

      if TrackType = ttVideo then
        if R.Bottom > VideoGroup.Top + VideoGroup.Height + 1 then R.Bottom := VideoGroup.Top + VideoGroup.Height + 1;

      if TrackType = ttAudio then
        if R.Top < AudioGroup.Top - 1 then R.Top := AudioGroup.Top - 1;

      InflateRect(R, -1, -1);
      R.Left  := GetXPosFromFrameNumber(DragInPoint);
      R.Right := GetXPosFromFrameNumber(DragOutPoint);

      if Result.Left > R.Left then Result.Left := R.Left;
      if Result.Top > R.Top then Result.Top := R.Top;
      if Result.Right < R.Right then Result.Right := R.Right;
      if Result.Bottom < R.Bottom then Result.Bottom := R.Bottom;
    end;
  end;
{  if Result.Left < ClientRect.Left then Result.Left := ClientRect.Left;// - ClientWidth;
  if Result.Top < TimeZoneProperty.Height then Result.Top := TimeZoneProperty.Height;
  if Result.Right > ClientRect.Right - FVertScrollWidth then Result.Right := (ClientRect.Right - FVertScrollWidth) * 2;
  if Result.Bottom > ClientRect.Bottom - FHorzScrollHeight then Result.Bottom := (ClientRect.Bottom - FHorzScrollHeight * 2);
}
  Result.TopLeft := ClientToScreen(Result.TopLeft);
  Result.BottomRight := ClientToScreen(Result.BottomRight);

  Result.TopLeft := FDragControl.ScreenToClient(Result.TopLeft);
  Result.BottomRight := FDragControl.ScreenToClient(Result.BottomRight);
end;

procedure TWMTimeLine.CreateDragImage(ARect: TRect);
var
  Bitmap: TBitmap;
  I, W, H, MinXPos, MaxXPos, XOffSet: Integer;
  R, C, O, T, VideoRect, AudioRect: TRect;
  Track: TTrack;
  Comp, VideoComp, AudioComp: TComposition;
begin
  O := ARect;
  FDragLeftOffet := 0;
  MinXPos := GetXPosFromFrameNumber(ViewMinFrameNumber);
  if (ARect.Left < MinXPos - ClientWidth) then
  begin
    FDragLeftOffet := MinXPos - ClientWidth - ARect.Left;
  end
  else FDragLeftOffet := 0;

  FDragRightOffset := 0;
  MaxXPos := GetXPosFromFrameNumber(ViewMaxFrameNumber);
  if ((ARect.Right)) > MaxXPos + ClientWidth then
  begin
    FDragRightOffset := ARect.Right - MaxXPos - ClientWidth;
  end
  else FDragRightOffset := 0;

  W := Arect.Right - Arect.Left - FDragLeftOffet - FDragRightOffset;
//  if W > ClientWidth * 2 then W := ClientWidth * 2;

  H := Arect.Bottom - Arect.Top;
//  if H > ClientHeight * 2 then H := ClientHeight * 2;


  Bitmap := TBitmap.Create;
  try
    with Bitmap do
    begin
//      if (W > 4096) or (H > 4096) then //exit;
//        ShowMessage('Large !!!');
//      if (W <= 0) or (H <= 0) then //exit;
//        ShowMessage('Small !!!');
      Width  := W;//ARect.Right - ARect.Left;
      Height := H;//ARect.Bottom - ARect.Top;

      Canvas.Brush.Color := clBtnFace;
      Canvas.FillRect(Rect(0, 0, Width, Height));

      VideoComp := nil;
      AudioComp := nil;
      for I := 0 to FDragTrackList.Count - 1 do
      begin
        Track := FDragTrackList[I];
        with Track do
        begin
          Comp := DragTargetComp;
          if Comp = nil then
          begin
            if TrackType = ttVideo then
            begin
              Comp := VideoCompositions[VideoCount - 1];
              R := Comp.DisplayRect;

              R.Top    := R.Top - (Track.DragTargetIndex - VideoCount + 1) * 19 + (Track.DragTargetIndex - VideoCount + 1);
              R.Bottom := R.Top + 19;
            end
            else if TrackType = ttAudio then
            begin
              Comp := AudioCompositions[AudioCount - 1];
              R := Comp.DisplayRect;

              R.Top    := R.Bottom + (Track.DragTargetIndex - AudioCount) * 19 - (Track.DragTargetIndex - AudioCount) - 1;
              R.Bottom := R.Top + 19;
            end
            else Continue;
          end
          else
          begin
            R := Comp.DisplayRect;
//            R.TopLeft     := Comp.ClientToParent(R.TopLeft);
//            R.BottomRight := Comp.ClientToParent(R.BottomRight);
          end;

          InflateRect(R, -1, -1);
          R.Left  := GetXPosFromFrameNumber(DragInPoint);
          R.Right := GetXPosFromFrameNumber(DragOutPoint);

  R.TopLeft := ClientToScreen(R.TopLeft);
  R.BottomRight := ClientToScreen(R.BottomRight);

  R.TopLeft := FDragControl.ScreenToClient(R.TopLeft);
  R.BottomRight := FDragControl.ScreenToClient(R.BottomRight);

          R.Left    := R.Left - O.Left - FDragLeftOffet;
          R.Top     := R.Top - O.Top;
          R.Right   := R.Right - O.Left - FDragLeftOffet;
          R.Bottom  := R.Bottom - O.Top;

          if (DragTargetComp <> nil) and (DragTargetComp.CompositionBar <> nil) and (DragTargetComp.CompositionBar.CompositionStyle = csExpand) then
          begin
            // Track Fill Rect
            if Track.Selected then
            begin
              Canvas.Brush.Color := $008F9580;
              Canvas.FillRect(R);
            end
            else
            begin
              Canvas.Brush.Color := $00D3D7BD;
              Canvas.FillRect(R);
            end;
          end;

          // Left Bar
//          Canvas.Pen.Color := $00E4E6D7;
          Canvas.Pen.Color := clWhite;
          Canvas.MoveTo(R.Left, R.Top);
          Canvas.LineTo(R.Left, R.Bottom);

          // Top Bar
//          Canvas.Pen.Color := $00E4E6D7;
          Canvas.Pen.Color := clWhite;
          Canvas.MoveTo(R.Left, R.Top);
          Canvas.LineTo(R.Right - 1, R.Top);

          // Right Bar
//          Canvas.Pen.Color := $00828C8E;
          Canvas.Pen.Color := clBlack;
          Canvas.MoveTo(R.Right - 1, R.Top);
          Canvas.LineTo(R.Right - 1, R.Bottom);

          // Bottom Bar
{          Canvas.Pen.Color := $00828C8E;
          Canvas.MoveTo(R.Left + 1, R.Bottom);
          Canvas.LineTo(R.Right - 1, R.Bottom); }

          // Clip Name
          T := R;
          InflateRect(T, -1, -1);
//          T.Right := R.Right;
          T.Bottom := R.Bottom;
          if (DragTargetComp <> nil) and (DragTargetComp.CompositionBar <> nil) and (DragTargetComp.CompositionBar.CompositionStyle = csExpand) then
            T.Bottom := T.Top + 15;

          Canvas.Font.Assign(Font);
          if Track.Selected then
          begin
            Canvas.Brush.Color := $00565946;//$005E614D;
            Canvas.Font.Color  := clWhite;
          end
          else
          begin
            Canvas.Brush.Color := $00BBC19A;
            Canvas.Font.Color  := clBlack;
          end;
          Canvas.FillRect(T);

          // 원본과 In이 동일할 경우 표시
{          if Track.InPoint = Track.OrgInPoint then
          begin
            Canvas.Pen.Color := $00595959;
            Canvas.MoveTo(R.Left + 1, R.Top + 1);
            Canvas.LineTo(R.Left, R.Top + 2);
            Canvas.MoveTo(R.Left + 2, R.Top + 1);
            Canvas.LineTo(R.Left, R.Top + 3);
            Canvas.MoveTo(R.Left + 3, R.Top + 1);
            Canvas.LineTo(R.Left, R.Top + 4);
            Canvas.MoveTo(R.Left + 4, R.Top + 1);
            Canvas.LineTo(R.Left, R.Top + 5);
            Canvas.MoveTo(R.Left + 5, R.Top + 1);
            Canvas.LineTo(R.Left, R.Top + 6);
          end;

          // 원본과 Out이 동일할 경우 표시
          if Track.OutPoint = Track.OrgOutPoint then
          begin
            Canvas.Pen.Color := $00595959;
            Canvas.MoveTo(R.Right - 2, R.Top + 1);
            Canvas.LineTo(R.Right - 1, R.Top + 2);
            Canvas.MoveTo(R.Right - 3, R.Top + 1);
            Canvas.LineTo(R.Right - 1, R.Top + 3);
            Canvas.MoveTo(R.Right - 4, R.Top + 1);
            Canvas.LineTo(R.Right - 1, R.Top + 4);
            Canvas.MoveTo(R.Right - 5, R.Top + 1);
            Canvas.LineTo(R.Right - 1, R.Top + 5);
            Canvas.MoveTo(R.Right - 6, R.Top + 1);
            Canvas.LineTo(R.Right - 1, R.Top + 6);
          end; }

          //  Canvas.Font.Size := 7;
          Canvas.Brush.Style := bsClear;
          if MediaProperty <> nil then
            Canvas.TextRect(T, T.Left + 1, T.Top + 1, ExtractFileName(MediaProperty.FileName));
        end;
      end;

      if FDragImage <> nil then FDragImage.Free;
      FDragImage := TImageList.CreateSize(Width, Height);
    end;
    FDragImage.AddMasked(Bitmap, clBtnFace);
  finally
    Bitmap.Free;
  end;
end;

procedure TWMTimeLine.DoStartDrag(var DragObject: TDragObject);
var
  I, J, F: Integer;
  Track, DragTrack: TTrack;
  R, T, O: TRect;
  Comp: TComposition;
  P, A: TPoint;
begin
  inherited DoStartDrag(DragObject);
  GetCursorPos(P);
  P := ScreenToClient(P);
{  GetCursorPos(A);
  A := FDragControl.ScreenToClient(A);  }
  F := GetFrameNumberFromXPos(P.X);
  P.X := GetXPosFromFrameNumber(F);

//  if FDragTracks.Count <= 0 then
//  begin
//    if SelectedTracks.Count <= 0 then exit;
//    FDragTracks.Assign(SelectedTracks);
    if FSelectedTrackList.Count <= 0 then exit;
    FDragTrackList.Assign(FSelectedTrackList);
//  end;

  FDragOrgRect := GetDragRect;
  FDragX := P.X;// - FDragOrgRect.Left;
  CreateDragImage(FDragOrgRect);

  FDragSourceComp := GetCompositionAt(P.X, P.Y);
  FDragTargetComp := GetCompositionAt(P.X, P.Y);
  FDragImage.SetDragImage(0, P.X - FDragOrgRect.Left - FDragLeftOffet, P.Y - FDragOrgRect.Top);
  FDragImage.BeginDrag(FDragControl.Handle, P.X, P.Y);
//  FDragX := FDragImage.GetHotSpot.X;

  FDragSourcePoint := P;//Point(X, Y);
  FDragTargetPoint := P;//Point(X, Y);
//  Screen.Cursor := crDrag;
  ShowCursor(True);

    FDragHotSpotX := P.X;
    FDragXPos := CompositionBarProperty.Width + FDragOrgRect.Left + 1;
    FDragFrames := 0;
    FDragSaveHotSpotX := 0;

//    DrawDragLineNext;

//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FDragTrackPassible := False;
end;

procedure TWMTimeLine.DoDragEnter(Source: TObject; X, Y: Integer);
var
  I, J, F: Integer;
  Track, DragTrack: TTrack;
  R, T, O: TRect;
  Comp: TComposition;
  P, A: TPoint;
begin
  if FDragTrackList.Count <= 0 then exit;

  P := Point(X, Y);
  F := GetFrameNumberFromXPos(P.X);
  P.X := GetXPosFromFrameNumber(F);

  FDragOrgRect := GetDragRect;
  FDragX := P.X;// - FDragOrgRect.Left;
  CreateDragImage(FDragOrgRect);

  FDragSourceComp := GetCompositionAt(P.X, P.Y);
  FDragTargetComp := GetCompositionAt(P.X, P.Y);
  FDragImage.SetDragImage(0, P.X - FDragOrgRect.Left - FDragLeftOffet, P.Y - FDragOrgRect.Top);
  FDragImage.BeginDrag(FDragControl.Handle, P.X, P.Y);
//  FDragX := FDragImage.GetHotSpot.X;

  FDragSourcePoint := P;//Point(X, Y);
  FDragTargetPoint := P;//Point(X, Y);
//  Screen.Cursor := crDrag;
  ShowCursor(True);

    FDragHotSpotX := 0;
    FDragXPos := CompositionBarProperty.Width + FDragOrgRect.Left + 1;
    FDragFrames := 0;
    FDragSaveHotSpotX := 0;

//    DrawDragLineNext;

//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FDragTrackPassible := False;
end;

procedure TWMTimeLine.DoDragOver(Source: TDragObject; X, Y: Integer; CanDrop: Boolean);
var
  I, J, K, HotSpotX, Gap: Integer;
  Comp, MaxComp, MinComp: TComposition;
  CompBar: TCompositionBar;
  Track, DragTrack: TTrack;
  Moved: Boolean;
  MovingFrames, SubFrames, Dur, F: Integer;
  R, T: TRect;
  A: TPoint;
  AAA: Integer;
  LeftLimit: Boolean;
  NewRailXPos: Integer;
  HitTests: THitTests;

  procedure DoDragSplitterRight(X, Y: Integer; ATrack: TTrack);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
  begin
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    // Chekcking 0 Frame
    XPos := GetXPosFromFrameNumber(0);
  //    GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(FDragImage.GetHotSpot.X - HorzScrollPos) + ' : ' + IntToStr(SplitPos) + ' : ' + IntToStr(D.Left) + ' : ' + IntToStr(ATrack.FDragInPoint);
    if (X < FDragImage.GetHotSpot.X - HorzScrollPos) and (D.Left = XPos) then
    begin
      FDragHotSpotX := FDragImage.GetHotSpot.X - HorzScrollPos;
      FDragFrames := 0 - ATrack.InPoint;
      FDragXPos := XPos;
      exit;
    end;

    // Chekcking 0 Frame
  {    SplitPos := GetXPosFromFrameNumber(0);
    if D.Left < SplitPos then
    begin
      FDragHotSpotX := XPos + (SplitPos - D.Left);
      FDragFrames := 0 - ATrack.InPoint;
      FDragXPos := SplitPos;
      exit;
    end; }

    for I := 0 to 2 do
    begin
      case I of
        0:
          begin
            XPos  := GetXPosFromFrameNumber(FrameNumber);
            Frame := FrameNumber;
          end;
        1:
          begin
            if (MarkIn <= MarkOut) and (MarkIn >= 0) then
            begin
              XPos  := GetXPosFromFrameNumber(MarkIn);
              Frame := MarkIn;
            end
            else Continue;
          end;
        2:
          begin
            if (MarkOut >= MarkIn) and (MarkOut >= 0) then
            begin
              XPos  := GetXPosFromFrameNumber(MarkOut);
              Frame := MarkOut;
            end
            else Continue;
          end;
      end;

      if Inrange(D.Left, XPos - 20, XPos - 1) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
        FDragFrames := Frame - ATrack.InPoint;
        FDragXPos := XPos;
        break;
      end
      else if Inrange(D.Right, XPos - 20, XPos - 1) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
        FDragFrames := Frame - ATrack.OutPoint;
        FDragXPos := XPos;
        break;
      end;
    end;
  end;

  procedure DoDragSplitterLeft(X, Y: Integer; ATrack: TTrack);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
  begin
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    // Chekcking 0 Frame
    XPos := GetXPosFromFrameNumber(0);
    if D.Left <= XPos + 20 then
    begin
      FDragHotSpotX := FDragImage.GetHotSpot.X - HorzScrollPos;// XPos + (XPos - D.Left);
      FDragFrames := 0 - ATrack.InPoint;
      FDragXPos := XPos;
  //    GetParentForm(Self).Caption := IntToStr(FDragHotSpotX) + ' : ' + IntToStr(FDragFrames) + ' : ' + IntToStr(FDragXPos);
      exit;
    end;

    for I := 0 to 2 do
    begin
      case I of
        0:
          begin
            XPos  := GetXPosFromFrameNumber(FrameNumber);
            Frame := FrameNumber;
          end;
        1:
          begin
            if (MarkIn <= MarkOut) and (MarkIn >= 0) then
            begin
              XPos  := GetXPosFromFrameNumber(MarkIn);
              Frame := MarkIn;
            end
            else Continue;
          end;
        2:
          begin
            if (MarkOut >= MarkIn) and (MarkOut >= 0) then
            begin
              XPos  := GetXPosFromFrameNumber(MarkOut);
              Frame := MarkOut;
            end
            else Continue;
          end;
      end;

      if Inrange(D.Left, XPos + 1, XPos + 20) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
        FDragFrames := Frame - ATrack.InPoint;
        FDragXPos := XPos;
        break;
      end
      else if Inrange(D.Right, XPos + 1, XPos + 20) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
        FDragFrames := Frame - ATrack.OutPoint;
        FDragXPos := XPos;
        break;
      end;
    end;

  //    GetParentForm(Self).Caption := IntToStr(FDragHotSpotX) + ' : ' + IntToStr(FDragFrames) + ' : ' + IntToStr(FDragXPos);
  //    if (FDragHotSpotX <> 0) and (FDragHotSpotX <= FDragImage.GetHotSpot.X) then
  //      FDragHotSpotX := FDragImage.GetHotSpot.X + 1;
  end;

  procedure DoDragTrackRight(X, Y: Integer; ATrack, BTrack: TTrack);
  var
    R, D, O: TRect;
  begin
    R := BTrack.DisplayRect;
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    if Inrange(D.Left, R.Left - 20, R.Left - 1) then
    begin
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.InPoint - ATrack.InPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Left, R.Right - 20, R.Right - 1) then
    begin
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.OutPoint - ATrack.InPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionHead <> nil) and Inrange(D.Left, BTrack.TransitionHead.DisplayRect.Right - 20, BTrack.TransitionHead.DisplayRect.Right - 1) then
    begin
      R := BTrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.InPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionTail <> nil) and Inrange(D.Left, BTrack.TransitionTail.DisplayRect.Left - 20, BTrack.TransitionTail.DisplayRect.Left - 1) then
    begin
      R := BTrack.TransitionTail.DisplayRect;
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.OutPoint - BTrack.TransitionTail.Duration - ATrack.InPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Right, R.Left - 20, R.Left - 1) then
    begin
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.InPoint - ATrack.OutPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Right, R.Right - 20, R.Right - 1) then
    begin
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.OutPoint - ATrack.OutPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionHead <> nil) and Inrange(D.Right, BTrack.TransitionHead.DisplayRect.Right - 20, BTrack.TransitionHead.DisplayRect.Right - 1) then
    begin
      R := BTrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.OutPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionTail <> nil) and Inrange(D.Right, BTrack.TransitionTail.DisplayRect.Left - 20, BTrack.TransitionTail.DisplayRect.Left - 1) then
    begin
      R := BTrack.TransitionTail.DisplayRect;
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.OutPoint - BTrack.TransitionTail.Duration - ATrack.OutPoint;
      FDragXPos := R.Left;
    end;
  end;

  procedure DoDragTrackLeft(X, Y: Integer; ATrack, BTrack: TTrack);
  var
    R, D, O: TRect;
  begin
    R := BTrack.DisplayRect;
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    if Inrange(D.Left, R.Left + 1, R.Left + 20) then
    begin
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.InPoint - ATrack.InPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Left, R.Right + 1, R.Right + 20) then
    begin
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.OutPoint - ATrack.InPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionHead <> nil) and Inrange(D.Left, BTrack.TransitionHead.DisplayRect.Right + 1, BTrack.TransitionHead.DisplayRect.Right + 20) then
    begin
      R := BTrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.InPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionTail <> nil) and Inrange(D.Left, BTrack.TransitionTail.DisplayRect.Left + 1, BTrack.TransitionTail.DisplayRect.Left + 20) then
    begin
      R := BTrack.TransitionTail.DisplayRect;
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.OutPoint - BTrack.TransitionTail.Duration - ATrack.InPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Right, R.Left + 1, R.Left + 20) then
    begin
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.InPoint - ATrack.OutPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Right, R.Right + 1, R.Right + 20) then
    begin
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.OutPoint - ATrack.OutPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionHead <> nil) and Inrange(D.Right, BTrack.TransitionHead.DisplayRect.Right + 1, BTrack.TransitionHead.DisplayRect.Right + 20) then
    begin
      R := BTrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.OutPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionTail <> nil) and Inrange(D.Right, BTrack.TransitionTail.DisplayRect.Left + 1, BTrack.TransitionTail.DisplayRect.Left + 20) then
    begin
      R := BTrack.TransitionTail.DisplayRect;
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.OutPoint - BTrack.TransitionTail.Duration - ATrack.OutPoint;
      FDragXPos := R.Left;
    end;
  end;

begin
//      FDragImage.DragMove(X, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
//      exit;
//  GetParentForm(Self).Caption := IntToStr(Y);// + ' : ' + IntToStr(FDragOrgRect.Top);
  Moved := False;
  if CanDrop then
  begin
      F := GetFrameNumberFromXPos(X);
//  GetParentForm(Self).Caption := IntToStr(F) + ' : ' + IntToStr(FDragX) + ' : ' +
//                                                       IntToStr(GetFrameNumberFromXPos(FDragX)) + ' : ' +
//                                                       IntToStr(GetFrameNumberFromXPos(FDragX + FDragLeftOffet)) + ' : ' +
//                                                       IntToStr(GetFrameNumberFromXPos(FDragX - FDragRightOffset));

//    FDragImage.BeginDrag(Handle, X, Y);
    FDragImage.ShowDragImage;
    Comp := GetCompositionAt(X, Y);
//  GetParentForm(Self).Caption := IntToStr(Comp.Index) + ' : ' + IntToStr(FDragTargetComp.Index);
    if Comp = nil then
    begin
      CompBar := GetCompositionBarAt(X, Y);
      if CompBar <> nil then
        if CompBar.GroupBar is TVideoGroupBar then Comp := VideoCompositions[CompBar.Index]
        else if CompBar.GroupBar is TAudioGroupBar then Comp := AudioCompositions[CompBar.Index];
    end;
    if (FDragTargetComp <> Comp) then
    begin
      HitTests := GetHitTestInfoAt(X, Y);
      // Video
      if (htVideoBarBlank in HitTests) or (htVideoCompBar in HitTests) or
         (htVideoBlank in HitTests) or (htVideoComp in HitTests) then
      begin
        MinComp := GetDragMinVideoComp;
        Gap := GetDragGapComp(FDragSourceComp, Comp);
        for I := 0 to FDragTrackList.Count - 1 do
        begin
          Track := FDragTrackList[I];
          if Track.TrackType = ttVideo then
          begin
            if (MinComp = nil) or ((MinComp <> nil) and (MinComp.Index + Gap >= 0)) then
            begin
              if MoveDragComp(Track, Gap) then Moved := True;
              if (Track.DragSourceComp = nil) and (Track.LinkedTrack <> nil) then
                if MoveDragComp(Track.LinkedTrack, Gap) then Moved := True;
            end;
          end;
        end;
      end
      // Audio
      else if (htAudioBarBlank in HitTests) or (htAudioCompBar in HitTests) or
              (htAudioBlank in HitTests) or (htAudioComp in HitTests) then
      begin
        MinComp := GetDragMinAudioComp;
        Gap := GetDragGapComp(FDragSourceComp, Comp);
        for I := 0 to FDragTrackList.Count - 1 do
        begin
          Track := FDragTrackList[I];
          if Track.TrackType = ttAudio then
          begin
            if (MinComp = nil) or ((MinComp <> nil) and (MinComp.Index + Gap >= 0)) then
            begin
              if MoveDragComp(Track, Gap) then Moved := True;
              if (Track.DragSourceComp = nil) and (Track.LinkedTrack <> nil) then
                if MoveDragComp(Track.LinkedTrack, Gap) then Moved := True;
            end;
          end;
        end;
      end;

{      Gap := GetGapComp(FDragSourceComp, Comp);
      if Gap <= 0 then
      begin
        MinComp := GetDragMinComp(FDragSourceComp);
        if (MinComp = nil) or ((MinComp <> nil) and (MinComp.Index + Gap >= 0)) then
        begin
          for I := 0 to DragTracks.Count - 1 do
          begin
            Track := DragTracks[I];
{            HitTests := GetHitTestInfoAt(X, Y);
            if (Track.DragSourceComp = nil) and not (htGroupVertSplit in HitTests) and not (htGroupBarVertSplit in HitTests) then
              Moved := MoveDragComp(Track, Gap)
            else //if Comp = nil then }
//            begin
//              if ((Track.TrackType = ttVideo) and ((htVideoBarBlank in HitTests) or (htVideoCompBar in HitTests) or (htVideoBlank in HitTests) or (htVideoComp in HitTests))) or
//                 ((Track.TrackType = ttAudio) and ((htAudioBarBlank in HitTests) or (htAudioCompBar in HitTests) or (htAudioBlank in HitTests) or (htAudioComp in HitTests))) then
{                Moved := MoveDragComp(Track, Gap);
            end;
          end;
        end;
      end
      else
      begin
        for I := 0 to DragTracks.Count - 1 do
        begin
          Track := DragTracks[I];
{            HitTests := GetHitTestInfoAt(X, Y);
            if (Track.DragSourceComp = nil) and not (htGroupVertSplit in HitTests) and not (htGroupBarVertSplit in HitTests) then
              Moved := MoveDragComp(Track, Gap)
            else //if Comp = nil then }
{            begin
//              if ((Track.TrackType = ttVideo) and ((htVideoBarBlank in HitTests) or (htVideoCompBar in HitTests) or (htVideoBlank in HitTests) or (htVideoComp in HitTests))) or
//                 ((Track.TrackType = ttAudio) and ((htAudioBarBlank in HitTests) or (htAudioCompBar in HitTests) or (htAudioBlank in HitTests) or (htAudioComp in HitTests))) then
                Moved := MoveDragComp(Track, Gap);
            end;
        end;
      end; }
      FDragTargetComp := Comp;
    end;

    if Moved then
    begin
      if TimeZoneProperty.Snap then DrawDragLinePrev;
      HotSpotX := FDragImage.GetHotSpot.X;
      FDragOrgRect := GetDragRect;
      FDragImage.EndDrag;
      FDragImage.Free;
      FDragImage := nil;

      CreateDragImage(FDragOrgRect);

      F := GetFrameNumberFromXPos(X);
      if FDragLeftOffet <= 0 then
      FDragImage.SetDragImage(0, HotSpotX, Y - FDragOrgRect.Top)
      else
      FDragImage.SetDragImage(0, GetXPosFromFrameNumber(F) - FDragOrgRect.Left - FDragLeftOffet, Y - FDragOrgRect.Top);
//      GetParentForm(Self).Caption := IntToStr(X);// + ' : ' + IntToStr(FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPos);
{      if X <= CompositionBarProperty.Width + HotSpotX then FDragImage.BeginDrag(FDragControl.Handle, CompositionBarProperty.Width + HotSpotX + 1, Y)
      else FDragImage.BeginDrag(FDragControl.Handle, GetXPosFromFrameNumber(F), Y); }
{      if X < FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPos then
         FDragImage.BeginDrag(FDragControl.Handle, FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPos, Y)
      else} FDragImage.BeginDrag(FDragControl.Handle, GetXPosFromFrameNumber(F), Y);
//      FDragHotSpotX := 0;
      FDragSaveHotSpotX := 0;
//      exit;
    end;

    // 드래깅시 트랙과 근접시 자동 이동 처리
    // Left -> Right
//    FDragSaveHotSpotX :=  FDragHotSpotX;
    // Chekcking 0 Frame
//    GetParentForm(Self).Caption := IntToStr(SplitPos) + ' : ' + IntToStr(GetFrameNumberFromXPos(FDragTargetPoint.X + CompositionBarProperty.Width - FDragImage.GetHotSpot.X)) + ' : ' + IntToStr(D.Left);
{    if X < FDragImage.GetHotSpot.X then
    begin
{      SplitPos := GetXPosFromFrameNumber(0);
      XPos := GetXPosFromFrameNumber(GetFrameNumberFromXPos(FDragTargetPoint.X)); }
{      FDragHotSpotX := FDragImage.GetHotSpot.X;
      FDragFrames := 0;
      FDragXPos := GetXPosFromFrameNumber(0);
    end
    else }
{    if Abs(X - FDragSourcePoint.X) < TimeZoneProperty.FrameGap then
    else }if {(X >= CompositionBarProperty.Width + FDragImage.GetHotSpot.X) and}
       TimeZoneProperty.Snap and
       {(X - FDragSourcePoint.X >= TimeZoneProperty.FrameGap) and }(X > FDragTargetPoint.X) then
    begin
      if (FDragHotSpotX = 0) or
         ((X >= FDragImage.GetHotSpot.X - HorzScrollPos) and (X - FDragHotSpotX > 0)) or
         ((X < FDragImage.GetHotSpot.X - HorzScrollPos) and (FDragSaveHotSpotX <> FDragHotSpotX)) then
      begin
        if FDragHotSpotX > 0 then
        begin
        DrawDragLinePrev;
          FDragTargetPoint := Point(FDragHotSpotX, Y);
        end;
        FDragHotSpotX := 0;
        for I := 0 to FDragTrackList.Count - 1 do
        begin
          Track := FDragTrackList[I];

          DoDragSplitterRight(X, Y, Track);
          if FDragHotSpotX > 0 then break;

          for J := 0 to VideoCount - 1 do
          begin
            Comp := VideoCompositions[J];
            for K := 0 to Comp.Tracks.Count - 1 do
            begin
//              if not Comp.Tracks[K].Selected then
              DoDragTrackRight(X, Y, Track, Comp.Tracks[K]);
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;
          end;
          if FDragHotSpotX > 0 then break;

          for J := 0 to AudioCount - 1 do
          begin
            Comp := AudioCompositions[J];
            for K := 0 to Comp.Tracks.Count - 1 do
            begin
//              if not Comp.Tracks[K].Selected then
              DoDragTrackRight(X, Y, Track, Comp.Tracks[K]);
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;
          end;
          if FDragHotSpotX > 0 then break;
        end;
      end;
//      else exit;
    end
    // Right -> Left
    else if {(X >= CompositionBarProperty.Width + FDragImage.GetHotSpot.X) and} TimeZoneProperty.Snap and
            {(FDragSourcePoint.X - X >= TimeZoneProperty.FrameGap) and }(X < FDragTargetPoint.X) then
    begin
      if (FDragHotSpotX = 0) or
         ((X >= FDragImage.GetHotSpot.X - HorzScrollPos) and (FDragHotSpotX - X > 0)) or
         ((X < FDragImage.GetHotSpot.X - HorzScrollPos) and (FDragSaveHotSpotX <> FDragHotSpotX)) then
      begin
        if FDragHotSpotX > 0 then
        begin
        DrawDragLinePrev;
        FDragTargetPoint := Point(FDragHotSpotX, Y);
        end;
        FDragHotSpotX := 0;
        for I := 0 to FDragTrackList.Count - 1 do
        begin
          Track := FDragTrackList[I];

          DoDragSplitterLeft(X, Y, Track);
          if FDragHotSpotX > 0 then break;

          for J := 0 to VideoCount - 1 do
          begin
            Comp := VideoCompositions[J];
            for K := 0 to Comp.Tracks.Count - 1 do
            begin
//              if not Comp.Tracks[K].Selected then
              DoDragTrackLeft(X, Y, Track, Comp.Tracks[K]);
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;
          end;
          if FDragHotSpotX > 0 then break;

          for J := 0 to AudioCount - 1 do
          begin
            Comp := AudioCompositions[J];
            for K := 0 to Comp.Tracks.Count - 1 do
            begin
//              if not Comp.Tracks[K].Selected then
              DoDragTrackLeft(X, Y, Track, Comp.Tracks[K]);
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;
          end;
          if FDragHotSpotX > 0 then break;
        end;
      end;
//      else exit;
    end;

//      GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(FDragTargetPoint.X) + ' : ' + IntToStr(FDragHotSpotX);
{    if X >= FDragImage.GetHotSpot.X then }
//    else F := 1;
    if not (TimeZoneProperty.Snap) or (FDragHotSpotX <= 0) then
    begin
      if X <= FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPos then
      begin
        F := GetFrameNumberFromXPos(FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPos);
        FDragImage.DragMove(FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPos, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      end
      else
      begin
        F := GetFrameNumberFromXPos(X);
      FDragImage.DragMove(GetXPosFromFrameNumber(F), FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      end;
      MovingFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);


//      F := GetFrameNumberFromXPos(X);
//      MovingFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);

      LeftLimit := False;
      SubFrames := 0;
      for I := 0 to FDragTrackList.Count - 1 do
      begin
        DragTrack := FDragTrackList[I];
        DragTrack.FDragInPoint   := DragTrack.InPoint + MovingFrames - SubFrames;
        DragTrack.FDragOutPoint  := DragTrack.OutPoint + MovingFrames - SubFrames;

        if (DragTrack.FDragInPoint < 0) then
        begin
          DragTrack.FDragInPoint  := 0;
          DragTrack.FDragOutPoint := DragTrack.FDragInPoint + DragTrack.Duration;
          LeftLimit := True;
        end;

        if (DragTrack.DragRect.Left <= GetXPosFromFrameNumber(0)) then
        begin
          SubFrames := DragTrack.FDragInPoint;
          DragTrack.FDragInPoint   := DragTrack.FDragInPoint - SubFrames;
          DragTrack.FDragOutPoint  := DragTrack.FDragOutPoint - SubFrames;
        end;
      end;
{      if LeftLimit then
        FDragImage.DragMove(FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPos, FDragOrgRect.Top + FDragImage.GetHotSpot.Y)
      else FDragImage.DragMove(GetXPosFromFrameNumber(F), FDragOrgRect.Top + FDragImage.GetHotSpot.Y); }
//        FDragImage.DragMove(GetXPosFromFrameNumber(F), FDragOrgRect.Top + FDragImage.GetHotSpot.Y);

{      if X < FDragImage.GetHotSpot.X then
      begin
        F := GetFrameNumberFromXPos(FDragImage.GetHotSpot.X); //FDragImage.DragMove(BarWidth + FDragImage.GetHotSpot.X + 1, FDragOrgRect.Top + FDragImage.GetHotSpot.Y)
        MovingFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);
       for I := 0 to DragTracks.Count - 1 do
      begin
        DragTrack := DragTracks[I];
        DragTrack.FDragInPoint   := DragTrack.InPoint + MovingFrames;
        DragTrack.FDragOutPoint  := DragTrack.OutPoint + MovingFrames;

        if (DragTrack.FDragInPoint < 0) then
        begin
          DragTrack.FDragInPoint  := 0;
          DragTrack.FDragOutPoint := DragTrack.FDragInPoint + DragTrack.Duration;
        end;
      end;
       for I := 0 to DragTracks.Count - 1 do
        begin
          DragTrack := DragTracks[I];
          if (DragTrack.DragRect.Left <= GetXPosFromFrameNumber(0)) then
          begin
            MovingFrames := - DragTrack.InPoint;
    GetParentForm(Self).Caption := '1 : ' + IntToStr(DragTrack.DragRect.Left);// + ' : ' + IntToStr(GetFrameNumberFromXPos(FDragSourcePoint.X)) + ' : ' + IntToStr(FDragSourcePoint.X) + ' : ' + IntToStr(FDragImage.GetHotSpot.X);// + ' : ' + IntToStr(D.Left) + ' : ' + IntToStr(ATrack.FDragInPoint);
            break;
          end;
        end;
      end
//      if X < FDragImage.GetHotSpot.X then F := 0 //FDragImage.DragMove(BarWidth + FDragImage.GetHotSpot.X + 1, FDragOrgRect.Top + FDragImage.GetHotSpot.Y)
      else
      begin
        F := GetFrameNumberFromXPos(X);//FDragImage.DragMove(GetXPosFromFrameNumber(F), FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
        MovingFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);
    GetParentForm(Self).Caption := IntToStr(MovingFrames);// + ' : ' + IntToStr(GetFrameNumberFromXPos(FDragSourcePoint.X)) + ' : ' + IntToStr(FDragSourcePoint.X) + ' : ' + IntToStr(FDragImage.GetHotSpot.X);// + ' : ' + IntToStr(D.Left) + ' : ' + IntToStr(ATrack.FDragInPoint);
      end;
      FDragImage.DragMove(GetXPosFromFrameNumber(F), FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      for I := 0 to DragTracks.Count - 1 do
      begin
        DragTrack := DragTracks[I];
        DragTrack.FDragInPoint   := DragTrack.InPoint + MovingFrames;
        DragTrack.FDragOutPoint  := DragTrack.OutPoint + MovingFrames;

        if (DragTrack.FDragInPoint < 0) then
        begin
          DragTrack.FDragInPoint  := 0;
          DragTrack.FDragOutPoint := DragTrack.FDragInPoint + DragTrack.Duration;
        end;
      end;
//    GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(F);
//      GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(MovingFrames);
//     GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(MovingFrames); }
    end
    else if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> FDragHotSpotX) then
    begin
      for I := 0 to FDragTrackList.Count - 1 do
      begin
        DragTrack := FDragTrackList[I];
        DragTrack.FDragInPoint   := DragTrack.InPoint + FDragFrames;
        DragTrack.FDragOutPoint  := DragTrack.OutPoint + FDragFrames;

        if DragTrack.FDragInPoint < 0 then
        begin
          DragTrack.FDragInPoint  := 0;
          DragTrack.FDragOutPoint := DragTrack.FDragInPoint + DragTrack.Duration;
        end;
      end;
      // DragMove를 2번 해줘야 맨 왼쪽의 라인이 겹치지 않음
{      if FDragHotSpotX < FDragImage.GetHotSpot.X then
      begin
        FDragImage.DragMove(FDragImage.GetHotSpot.X, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
  //      FDragXPos := BarWidth + 1;
      end
      else }FDragImage.DragMove(FDragHotSpotX, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      DrawDragLineNext;
{      if FDragHotSpotX < FDragImage.GetHotSpot.X then FDragImage.DragMove(FDragImage.GetHotSpot.X, FDragOrgRect.Top + FDragImage.GetHotSpot.Y)
      else }//FDragImage.DragMove(FDragHotSpotX, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
//      GetParentForm(Self).Caption := IntToStr(FrameNumber) + ' : ' + IntToStr(DragTrack.FDragOutPoint) + ' : ' + IntToStr(FDragHotSpotX);
    end;
    FDragSaveHotSpotX := FDragHotSpotX;
    FDragTargetPoint := Point(X, Y);

//    exit;
  end
  else
  begin
    DrawDragLinePrev;
    if FDragImage <> nil then FDragImage.HideDragImage;
  end;

  if X < CompositionBarProperty.Width + 1 then
    NewRailXPos := CompositionBarProperty.Width + 1// + HorzScrollPos
  else if X > TimeZone.ClientWidth + CompositionBarProperty.Width - 1 then
    NewRailXPos := TimeZone.ClientWidth + CompositionBarProperty.Width - 1
  else NewRailXPos := X;
  DrawLinePrev;
  FRailXPos := NewRailXPos;
  DrawLineNext;
end;

procedure TWMTimeLine.DoDragDrop(Source: TObject; X, Y: Integer);
var
  I, J: Integer;
  TargetTrack, SubTrack, DragTrack: TTrack;
  Comp: TComposition;
begin
  DrawDragLinePrev;
//  DrawRailPrev;
//  FRailPainted := False;
  // 드래그한 트랙 추가
  for I := 0 to FDragTrackList.Count - 1 do
  begin
    DragTrack := FDragTrackList[I];
    if (DragTrack.DragTargetComp <> nil) then
    begin
      // 드래그한 트랙에 원본 트랙이 존재할 경우 처리
      for J := DragTrack.DragTargetComp.Tracks.Count - 1  downto 0 do
      begin
        TargetTrack := DragTrack.DragTargetComp.Tracks[J];
        if (not (DragTrack.Selected) or not (TargetTrack.Selected)) and
           (TrackInRect(TargetTrack, DragTrack.DragRect)){ and
           (DragTrack.InPoint <> TargetTrack.InPoint) and
           (DragTrack.OutPoint <> TargetTrack.OutPoint)} then
        begin
          // 드래그 트랙 영역안에 있으면 트랙 삭제
          if (DragTrack.DragInPoint <= TargetTrack.InPoint) and
             (DragTrack.DragOutPoint >= TargetTrack.OutPoint) then
             TargetTrack.Free
          // 드래그 트랙이 트랙 영역안에 있으면 분리
          else if (DragTrack.DragInPoint > TargetTrack.InPoint) and
                  (DragTrack.DragOutPoint < TargetTrack.OutPoint) then
          begin
            SubTrack := DragTrack.DragTargetComp.Tracks.Add;
            SubTrack.Assign(TargetTrack);
            SubTrack.LinkedTrack := nil;

            TargetTrack.FOutPoint     := DragTrack.DragInPoint;
            TargetTrack.FDragOutPoint := DragTrack.DragInPoint;
            TargetTrack.FDuration     := TargetTrack.OutPoint - TargetTrack.InPoint;
//            TargetTrack.Changed(False);
            
            SubTrack.FInPoint     := DragTrack.DragOutPoint;
            SubTrack.FDragInPoint := DragTrack.DragOutPoint;
            SubTrack.FDuration    := SubTrack.OutPoint - SubTrack.InPoint;
//            SubTrack.Changed(False);
          end
          else if (DragTrack.DragInPoint > TargetTrack.InPoint) and
                  (DragTrack.DragInPoint < TargetTrack.OutPoint) then
          begin
            TargetTrack.FOutPoint     := DragTrack.DragInPoint;
            TargetTrack.FDragOutPoint := DragTrack.DragInPoint;
            TargetTrack.FDuration     := TargetTrack.OutPoint - TargetTrack.InPoint;
//            TargetTrack.Changed(False);
          end
          else if (DragTrack.DragOutPoint < TargetTrack.OutPoint) and
                  (DragTrack.DragOutPoint > TargetTrack.InPoint) then
          begin
            TargetTrack.FInPoint     := DragTrack.DragOutPoint;
            TargetTrack.FDragInPoint := DragTrack.DragOutPoint;
            TargetTrack.FDuration    := TargetTrack.OutPoint - TargetTrack.InPoint;
//            TargetTrack.Changed(False);
          end;
        end;
      end;

      // 드래그한 트랙과 원본 트랙이 같으면 이동, 같지 않으면 삭제 처리
      if (DragTrack.DragSourceComp <> nil) and
         (DragTrack.DragSourceComp = DragTrack.DragTargetComp) then
      begin
        for J := DragTrack.DragSourceComp.Tracks.Count - 1 downto 0 do
        begin
          SubTrack := DragTrack.DragSourceComp.Tracks[J];

          if {(SubTrack.Selected) and}
             (SubTrack.InPoint = DragTrack.InPoint) and
             (SubTrack.OutPoint = DragTrack.OutPoint) then
          begin
            SubTrack.FOrgInPoint   := SubTrack.OrgInPoint + (DragTrack.DragInPoint - SubTrack.InPoint);
            SubTrack.FOrgOutPoint  := SubTrack.OrgOutPoint + (DragTrack.DragOutPoint - SubTrack.OutPoint);
            SubTrack.FInPoint      := DragTrack.DragInPoint;
            SubTrack.FOutPoint     := DragTrack.DragOutPoint;
            SubTrack.FDragInPoint  := DragTrack.DragInPoint;
            SubTrack.FDragOutPoint := DragTrack.DragOutPoint;
//            SubTrack.Changed(False);
            break;
          end;
        end;
//  DrawRailPrev;
//        DragTrack.DragSourceComp.Repaint;
//  DrawRailNext;
      end
      else
      begin
        SubTrack := DragTrack.DragTargetComp.Tracks.Add;
        SubTrack.Assign(DragTrack);
        SubTrack.FOrgInPoint       := DragTrack.OrgInPoint + (DragTrack.DragInPoint - DragTrack.InPoint);
        SubTrack.FOrgOutPoint      := DragTrack.OrgOutPoint + (DragTrack.DragOutPoint - DragTrack.OutPoint);
        SubTrack.FInPoint          := DragTrack.DragInPoint;
        SubTrack.FOutPoint         := DragTrack.DragOutPoint;
        SubTrack.FDragInPoint      := DragTrack.DragInPoint;
        SubTrack.FDragOutPoint     := DragTrack.DragOutPoint;
        SubTrack.FDragSourceComp   := DragTrack.DragTargetComp;
        SubTrack.FDragTargetComp   := DragTrack.DragTargetComp;
        SubTrack.FDragTargetIndex  := DragTrack.DragTargetComp.Index;
//        SubTrack.Changed(False);
//        SubTrack.Selected         := True;

        if (DragTrack.DragSourceComp <> nil) then
          for J := DragTrack.DragSourceComp.Tracks.Count - 1 downto 0 do
          begin
            SubTrack := DragTrack.DragSourceComp.Tracks[J];
            if {(SubTrack.Selected) and}
               (SubTrack.InPoint = DragTrack.InPoint) and
               (SubTrack.OutPoint = DragTrack.OutPoint) then
            begin
              DragTrack.DragSourceComp.Tracks.Delete(J);
              break;
            end;
          end;

//  DrawRailPrev;
//        if (DragTrack.DragSourceComp <> nil) then DragTrack.DragSourceComp.Repaint;
//        DragTrack.DragTargetComp.Repaint;
//  DrawRailNext;
      end;

{      SubTrack := DragTrack.DragTargetComp.Tracks.Add;
      SubTrack.Assign(DragTrack);
      SubTrack.DragSourceComp   := DragTrack.DragTargetComp;
      SubTrack.DragTargetComp   := DragTrack.DragTargetComp;
      SubTrack.DragTargetIndex  := DragTrack.DragTargetComp.Index; }
    end
    else
    begin
      Comp := nil;
      // 드래그한 Composition이 nil 이면 새로운 Composition 생성
      if DragTrack.TrackType = ttVideo then
        if DragTrack.DragTargetIndex > VideoCount - 1 then
          Comp := AddVideoComposition
        else Comp := VideoCompositions[DragTrack.DragTargetIndex]
      else if DragTrack.TrackType = ttAudio then
        if DragTrack.DragTargetIndex > AudioCount - 1 then
          Comp := AddAudioComposition
        else Comp := AudioCompositions[DragTrack.DragTargetIndex];

      if Comp <> nil then
      begin
        if Comp.CompositionBar <> nil then Comp.CompositionBar.CompositionStyle := csCollapse;
        SubTrack := Comp.Tracks.Add;
        SubTrack.Assign(DragTrack);

        SubTrack.FOrgInPoint       := DragTrack.OrgInPoint + (DragTrack.DragInPoint - DragTrack.InPoint);
        SubTrack.FOrgOutPoint      := DragTrack.OrgOutPoint + (DragTrack.DragOutPoint - DragTrack.OutPoint);
        SubTrack.FInPoint          := DragTrack.DragInPoint;
        SubTrack.FOutPoint         := DragTrack.DragOutPoint;
        SubTrack.FDragInPoint          := DragTrack.DragInPoint;
        SubTrack.FDragOutPoint         := DragTrack.DragOutPoint;
        SubTrack.FDragSourceComp   := Comp;
        SubTrack.FDragTargetComp   := Comp;
        SubTrack.FDragTargetIndex  := Comp.Index;
//        SubTrack.Changed(False);
//        SubTrack.Selected         := True;

//  DrawRailPrev;
//        if (DragTrack.DragSourceComp <> nil) then DragTrack.DragSourceComp.Repaint;
//        Comp.Repaint;
//  DrawRailNext;
      end;

      // 원본트랙 삭제
      if DragTrack.DragSourceComp <> nil then
        for J := DragTrack.DragSourceComp.Tracks.Count - 1 downto 0 do
        begin
          SubTrack := DragTrack.DragSourceComp.Tracks[J];
          if {(SubTrack.Selected) and}
             (SubTrack.InPoint = DragTrack.InPoint) and
             (SubTrack.OutPoint = DragTrack.OutPoint) then
          begin
            DragTrack.DragSourceComp.Tracks.Delete(J);
            break;
          end;
        end;
    end;
  end;

  for I := 0 to VideoCount - 1 do
  begin
    Comp := VideoCompositions[I];
    for J := 0 to Comp.Tracks.Count - 1 do
    begin
      SubTrack := Comp.Tracks[J];
      if not IsEqualGUID(SubTrack.LinkedTrackGUID, GUID_NULL) then SubTrack.LinkedTrack := FindTrackByGUID(SubTrack.LinkedTrackGUID);
    end;
  end;

  for I := 0 to AudioCount - 1 do
  begin
    Comp := AudioCompositions[I];
    for J := 0 to Comp.Tracks.Count - 1 do
    begin
      SubTrack := Comp.Tracks[J];
      if not IsEqualGUID(SubTrack.LinkedTrackGUID, GUID_NULL) then SubTrack.LinkedTrack := FindTrackByGUID(SubTrack.LinkedTrackGUID);
    end;
  end;

  Invalidate;
//  ViewAreaRepaint;
//  DrawRailNext;
  if Assigned(FOnTrackDragDropEvent) then FOnTrackDragDropEvent(Self, Source, X, Y);

//  ShowCursor(False);
//  VideoGroup.Repaint;
//  AudioGroup.Repaint;
//  TimeZone.Repaint;


{  for I := SelectedTracks.Count - 1 downto 0 do
  begin
    Track := SelectedTracks[I];
    if Track.TrackType = ttVideo then
    begin
      for J := 0 to VideoCompositionList.Count - 1 to
        if Track = VideoCompositions[J].Tracks..
    ShowMessage(SelectedTracks[I].Composition.Name);
//    SelectedTracks[I].Composition;
  end;  }

//  SelectedTracks.Assign(DragTracks);

//  if FDragImage <> nil then ShowMessage('1');
end;

procedure TWMTimeLine.DoDragCancel(Source: TObject; X, Y: Integer);
begin
  FDragTrackPassible := False;

  if (FDragImage <> nil) then
  begin
    FDragImage.EndDrag;
    FDragImage.Free;
    FDragImage := nil;
  end;

  FDragSourceComp := nil;
  FDragTargetComp := nil;

  FDragTrackList.Clear;
//  ShowCursor(False);
end;

procedure TWMTimeLine.DoDragLeave(Source: TObject; X, Y: Integer);
begin
  FDragTrackPassible := False;

  if (FDragImage <> nil) then
  begin
    FDragImage.EndDrag;
    FDragImage.Free;
    FDragImage := nil;
  end;

  FDragSourceComp := nil;
  FDragTargetComp := nil;
  ShowCursor(False);
end;

procedure TWMTimeLine.DoEndDrag(Target: TObject; X, Y: Integer);
begin
  inherited DoEndDrag(Target, X, Y);
//  if Assigned(FHorzScrollThread) and not (FHorzScrollThread.Suspended) then FHorzScrollThread.Suspend;

//  Invalidate; // Cancel 시 잔상 처리
  FDragTrackPassible := False;

  if FDragImage <> nil then
  begin
    FDragImage.EndDrag;
    FDragImage.Free;
    FDragImage := nil;
  end;

  FDragSourceComp := nil;
  FDragTargetComp := nil;

  FDragTrackList.Clear;
  ShowCursor(False);

  FClicked := False;
end;

procedure TWMTimeLine.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
{const
  HitTestValues: array[htVideoBlank.. htNowhere] of String = ('VideoBlank', 'AudioBlank', 'VideoComp', 'AudioComp', 'VideoScroll', 'AudioScroll',
  'VideoBarBlank', 'AudioBarBlank', 'VideoCompBar', 'AudioCompBar',
  'GroupVertSplit', 'VideoCompSplit', 'AudioCompSplit', 'CompHorzSplit',
  'HorzScroll', 'TimecodeBar', 'TimeZone', 'Rail', 'RailLine', 'ToLeft', 'ToRight', 'Nowhere'); }
var
{  THitTest = (htVideoBlank, htAudioBlank, htVideoComp, htAudioComp, htVideoScroll, htAudioScroll,
              htVideoBarBlank, htAudioBarBlank, htVideoCompBar, htAudioCompBar,
              htGroupBarVertSplit, htVideoCompSplit, htAudioCompSplit, htCompHorzSplit,
              htHorzScroll, htTimecodeBar, htTimeZone, htRail, htRailLine, htToLeft, htToRight, htNowhere); }


  P: TPoint;
//  B: TBitmap;
  I, XSub, HotSpotX, Gap: Integer;
  Comp, DestComp, MinComp: TComposition;
  DestCompBar: TCompositionBar;
  Track: TTrack;
  HitTests: THitTests;
  ReDraw: Boolean;
  HitTestStr: String;
begin
//  FDragImage.HideDragImage;
{  FDragImage.SetDragImage(0, 2, 2);
  P := ClientToScreen(Point(X, Y));
  FDragImage.DragMove(P.X, P.Y); }
  inherited DragOver(Source, X, Y, State, Accept);
  if Assigned(FOnTrackDragOverEvent) then FOnTrackDragOverEvent(Self, Source, X, Y, State, Accept);

//  GetParentForm(Self).Caption := IntToStr(X) + ': ' + IntToStr(Y);
//ShowCursor(True);

//  P := ClientToScreen(Point(X, Y));
{  if BA.Width <> ClientWidth then
  begin
  FDragImage.EndDrag;
  FDragImage.Width := ClientWidth;
  FDragImage.Height := ClientHeight;
  BA.Width := ClientWidth;
  BA.Height := ClientHeight;
  BA.Canvas.Brush.Style := bsClear;
  BA.Canvas.Brush.Color := clWhite;
  BA.Canvas.FillRect(Rect(0, 0, 400, 400));
  BA.Canvas.Brush.Color := clYellow;
  BA.Canvas.FillRect(Rect(0, 0, 100, 100));
  BA.Canvas.Brush.Color := clRed;
  BA.Canvas.FillRect(Rect(300, 200, 400, 400));
  BA.Canvas.TextOut(0, 0, 'asdasdasdasdasd');
//  FDragImage.Delete(0);
  FDragImage.AddMasked(BA, clWhite);
  FDragImage.SetDragImage(0, 2, 2);

  FDragImage.BeginDrag(GetDesktopWindow, P.X, P.Y);
  end; }
//  FDragImage.DragCursor := crDrag;
//  FDragImage.SetDragImage(0, 2, 100);



  HitTests := GetHitTestInfoAt(X, Y);

  DestComp := GetCompositionAt(X, Y);
  DestCompBar := GetCompositionBarAt(X, Y);
//  Accept := True;
//  exit;
  Accept := (Accept and
            ((htVideoComp in HitTests) or
             (htAudioComp in HitTests) or
             (htVideoBlank in HitTests) or
             (htAudioBlank in HitTests) or
             (htVideoCompBar in HitTests) or
             (htAudioCompBar in HitTests) or
             (htVideoBarBlank in HitTests) or
             (htAudioBarBlank in HitTests) or
             (htGroupBarVertSplit in HitTests) or
             (htGroupVertSplit in HitTests)));// or
//             (FDragSourceComp <> nil)));
{  Accept := (FDragSourceComp <> nil) and
            (((FDragSourceComp is TVideoComposition) and (htVideoComp in HitTests) and (DestComp <> nil) and (DestComp.CompositionBar <> nil) and not (DestComp.CompositionBar.TrackLock)) or
             ((FDragSourceComp is TAudioComposition) and (htAudioComp in HitTests) and (DestComp <> nil) and (DestComp.CompositionBar <> nil) and not (DestComp.CompositionBar.TrackLock)) or
             ((FDragSourceComp is TVideoComposition) and (htVideoBlank in HitTests)) or
             ((FDragSourceComp is TAudioComposition) and (htAudioBlank in HitTests)) or
             ((FDragSourceComp is TVideoComposition) and (htVideoCompBar in HitTests) and (DestCompBar <> nil) and not (DestCompBar.TrackLock)) or
             ((FDragSourceComp is TAudioComposition) and (htAudioCompBar in HitTests) and (DestCompBar <> nil) and not (DestCompBar.TrackLock)) or
             ((FDragSourceComp is TVideoComposition) and (htVideoBarBlank in HitTests)) or
             ((FDragSourceComp is TAudioComposition) and (htAudioBarBlank in HitTests)) or
             (htToLeft in HitTests) or (htToRight in HitTests)); }
end;

function TWMTimeLine.FindTrackByGUID(ATrackGUID: TGUID): TTrack;
var
  I, J: Integer;
  Comp: TComposition;
  Track: TTrack;
begin
  Result := nil;
  if IsEqualGUID(ATrackGUID, GUID_NULL) then exit;

//  if ATrack.TrackType = ttVideo then
//  begin
    for I := 0 to VideoCount - 1 do
    begin
      Comp := VideoCompositions[I];
      for J := 0 to Comp.Tracks.Count - 1 do
      begin
        Track := Comp.Tracks[J];
        if IsEqualGUID(ATrackGUID, Track.TrackGUID) then
        begin
          Result := Track;
          exit;
        end;
      end;
    end;
//  end
//  else if ATrack.TrackType = ttAudio then
//  begin
    for I := 0 to AudioCount - 1 do
    begin
      Comp := AudioCompositions[I];
      for J := 0 to Comp.Tracks.Count - 1 do
      begin
        Track := Comp.Tracks[J];
        if IsEqualGUID(ATrackGUID, Track.TrackGUID) then
        begin
          Result := Track;
          exit;
        end;
      end;
    end;
//  end;
end;

procedure TWMTimeLine.DoStartTrimTrack(X, Y: Integer);
var
  I, F: Integer;
  P: TPoint;
begin
  for I := 0 to 5 do
  begin
    if FTrimTrackType = ttHead then FTrimTrack := GetTrackAt(X + I, Y)
    else FTrimTrack := GetTrackAt(X - I - 1, Y);
    if FTrimTrack <> nil then break;
  end;

  P := Point(X, Y);
  if (FTrimTrack <> nil) then
  begin
    if not (FTrimTrack.Selected) then
    begin
      TrackSeletedAll(False);
      TransitionSeletedAll(False);

      FTrimTrack.Selected := True;
    end;
    if FTrimTrackType = ttHead then P.X := FTrimTrack.DisplayRect.Left
    else P.X := FTrimTrack.DisplayRect.Right;
  end;

  if FSelectedTrackList.Count <= 0 then exit;

  FDragTrackList.Assign(FSelectedTrackList);

  FDragSourcePoint := P;
  FDragTargetPoint := P;

  FDragHotSpotX := P.X;
  FDragXPos := P.X;
    FDragFrames := 0;
    FDragSaveHotSpotX := 0;


//    DrawDragLineNext;

//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FTrimTracking := True;
  FTrimTrackPassible := False;
  DrawTrackTrimRect;
end;

procedure TWMTimeLine.DoTrimTrackOver(X, Y: Integer);
var
  I, J, K: Integer;
  Comp: TComposition;
  Track, TrimTrack: TTrack;
  F: Integer;

  procedure DoTrimSplitterRight(X, Y: Integer; ATrack: TTrack);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
  begin
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    if FTrimTrackType = ttHead then
    begin
      // Chekcking 0 Frame
      XPos := GetXPosFromFrameNumber(0);
    //    GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(FDragImage.GetHotSpot.X - HorzScrollPos) + ' : ' + IntToStr(XPos) + ' : ' + IntToStr(D.Left) + ' : ' + IntToStr(ATrack.FDragInPoint);
  //    if (D.Left <= XPos + 20) and (ATrack.OrgInPoint = 0) then
      if (X < XPos) and (D.Left = XPos) then
      begin
        FDragHotSpotX := XPos;
        FDragFrames := 0 - ATrack.InPoint;
        FDragXPos := XPos;
        exit;
      end;
    end;

    for I := 0 to 2 do
    begin
      case I of
        0:
          begin
            XPos  := GetXPosFromFrameNumber(FrameNumber);
            Frame := FrameNumber;
          end;
        1:
          begin
            if (MarkIn <= MarkOut) and (MarkIn >= 0) then
            begin
              XPos  := GetXPosFromFrameNumber(MarkIn);
              Frame := MarkIn;
            end
            else Continue;
          end;
        2:
          begin
            if (MarkOut >= MarkIn) and (MarkOut >= 0) then
            begin
              XPos  := GetXPosFromFrameNumber(MarkOut);
              Frame := MarkOut;
            end
            else Continue;
          end;
      end;

      if FTrimTrackType = ttHead then
      begin
        if Inrange(D.Left, XPos - 20, XPos - 1) {and (ATrack.OrgInPoint <= FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
          FDragFrames := Frame - ATrack.InPoint;
          FDragXPos := XPos;
          break;
        end;
      end
      else if FTrimTrackType = ttTail then
      begin
        if Inrange(D.Right, XPos - 20, XPos - 1) {and (ATrack.OrgOutPoint > FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
          FDragFrames := Frame - ATrack.OutPoint;
          FDragXPos := XPos;
          break;
        end;
      end;
    end;
  end;

  procedure DoTrimSplitterLeft(X, Y: Integer; ATrack: TTrack);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
  begin
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    if FTrimTrackType = ttHead then
    begin
      // Chekcking 0 Frame
      XPos := GetXPosFromFrameNumber(0);
      if (D.Left <= XPos + 20) {and (ATrack.OrgInPoint = 0) }then
      begin
        FDragHotSpotX := XPos;
        FDragFrames := 0 - ATrack.InPoint;
        FDragXPos := XPos;
//      GetParentForm(Self).Caption := IntToStr(FDragHotSpotX) + ' : ' + IntToStr(FDragFrames) + ' : ' + IntToStr(FDragXPos);
        exit;
      end;
    end;

    for I := 0 to 2 do
    begin
      case I of
        0:
          begin
            XPos  := GetXPosFromFrameNumber(FrameNumber);
            Frame := FrameNumber;
          end;
        1:
          begin
            if (MarkIn <= MarkOut) and (MarkIn >= 0) then
            begin
              XPos  := GetXPosFromFrameNumber(MarkIn);
              Frame := MarkIn;
            end
            else Continue;
          end;
        2:
          begin
            if (MarkOut >= MarkIn) and (MarkOut >= 0) then
            begin
              XPos  := GetXPosFromFrameNumber(MarkOut);
              Frame := MarkOut;
            end
            else Continue;
          end;
      end;

      if FTrimTrackType = ttHead then
      begin
        if Inrange(D.Left, XPos + 1, XPos + 20) {and (ATrack.OrgInPoint <= FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
          FDragFrames := Frame - ATrack.InPoint;
          FDragXPos := XPos;
          break;
        end;
      end
      else if FTrimTrackType = ttTail then
      begin
        if Inrange(D.Right, XPos + 1, XPos + 20) {and (ATrack.OrgOutPoint > FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
          FDragFrames := Frame - ATrack.OutPoint;
          FDragXPos := XPos;
          break;
        end;
      end;
    end;

//    GetParentForm(Self).Caption := IntToStr(FDragHotSpotX) + ' : ' + IntToStr(FDragFrames) + ' : ' + IntToStr(FDragXPos);
//    if (FDragHotSpotX <> 0) and (FDragHotSpotX <= FDragImage.GetHotSpot.X) then
//      FDragHotSpotX := FDragImage.GetHotSpot.X + 1;
  end;

  procedure DoTrimTrackRight(X, Y: Integer; ATrack, BTrack: TTrack);
  var
    R, D, O: TRect;
  begin
    R := BTrack.DisplayRect;
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    if FTrimTrackType = ttHead then
    begin
      if Assigned(ATrack.MediaProperty) and (ATrack.MediaProperty.MediaPropertyType <> mtImage) and
        (ATrack = FTrimTrack) and (X >= GetXPosFromFrameNumber(ATrack.OutPoint) - 20) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.OutPoint) + (FDragSourcePoint.X - O.Left);
        FDragFrames := ATrack.OutPoint - ATrack.InPoint;
        FDragXPos := GetXPosFromFrameNumber(ATrack.OutPoint);
      end
      else if Inrange(D.Left, R.Left - 20, R.Left - 1) {and (ATrack.OrgInPoint <= BTrack.InPoint) }then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.InPoint - ATrack.InPoint;
        FDragXPos := R.Left;
      end
      else if Inrange(D.Left, R.Right - 20, R.Right - 1) or ((ATrack = FTrimTrack) and (X >= R.Right - 20)) {and (ATrack.OrgInPoint <= BTrack.OutPoint) }then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.OutPoint - ATrack.InPoint;
        FDragXPos := R.Right;
      end
      else if (ATrack <> BTrack) and (BTrack.TransitionHead <> nil) and Inrange(D.Left, BTrack.TransitionHead.DisplayRect.Right - 20, BTrack.TransitionHead.DisplayRect.Right - 1) then
      begin
        R := BTrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.InPoint;
        FDragXPos := R.Right;
      end
      else if (ATrack <> BTrack) and (BTrack.TransitionTail <> nil) and Inrange(D.Left, BTrack.TransitionTail.DisplayRect.Left - 20, BTrack.TransitionTail.DisplayRect.Left - 1) then
      begin
        R := BTrack.TransitionTail.DisplayRect;
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.OutPoint - BTrack.TransitionTail.Duration - ATrack.InPoint;
        FDragXPos := R.Left;
      end;
    end
    else if FTrimTrackType = ttTail then
    begin
//    GetParentForm(Self).Caption := IntToStr(D.Right) + ' : ' + IntToStr(R.Left);
      if Assigned(ATrack.MediaProperty) and (ATrack.MediaProperty.MediaPropertyType <> mtImage) and
        (ATrack = FTrimTrack) and (X >= GetXPosFromFrameNumber(ATrack.OrgOutPoint) - 20) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.OrgOutPoint) + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATrack.OrgOutPoint - ATrack.OutPoint;
        FDragXPos := GetXPosFromFrameNumber(ATrack.OrgOutPoint);
      end
      else if Inrange(D.Right, R.Left - 20, R.Left - 1) {and (ATrack.OrgOutPoint >= BTrack.InPoint) }then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.InPoint - ATrack.OutPoint;
        FDragXPos := R.Left;
      end
      else if Inrange(D.Right, R.Right - 20, R.Right - 1) {and (ATrack.OrgOutPoint >= BTrack.OutPoint) }then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.OutPoint - ATrack.OutPoint;
        FDragXPos := R.Right;
      end
      else if (ATrack <> BTrack) and (BTrack.TransitionHead <> nil) and Inrange(D.Right, BTrack.TransitionHead.DisplayRect.Right - 20, BTrack.TransitionHead.DisplayRect.Right - 1) then
      begin
        R := BTrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.OutPoint;
        FDragXPos := R.Right;
      end
      else if (ATrack <> BTrack) and (BTrack.TransitionTail <> nil) and Inrange(D.Right, BTrack.TransitionTail.DisplayRect.Left - 20, BTrack.TransitionTail.DisplayRect.Left - 1) then
      begin
        R := BTrack.TransitionTail.DisplayRect;
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.OutPoint - BTrack.TransitionTail.Duration - ATrack.OutPoint;
        FDragXPos := R.Left;
      end;
    end;
  end;

  procedure DoTrimTrackLeft(X, Y: Integer; ATrack, BTrack: TTrack);
  var
    R, D, O: TRect;
  begin
    R := BTrack.DisplayRect;
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    if FTrimTrackType = ttHead then
    begin
      if Assigned(ATrack.MediaProperty) and (ATrack.MediaProperty.MediaPropertyType <> mtImage) and
        (ATrack = FTrimTrack) and (X <= GetXPosFromFrameNumber(ATrack.OrgInPoint) + 20) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.OrgInPoint) + (FDragSourcePoint.X - O.Left);
        FDragFrames := ATrack.OrgInPoint - ATrack.InPoint;
        FDragXPos := GetXPosFromFrameNumber(ATrack.OrgInPoint);
      end
      else if Inrange(D.Left, R.Left + 1, R.Left + 20) {and (ATrack.OrgInPoint <= BTrack.InPoint) }then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.InPoint - ATrack.InPoint;
        FDragXPos := R.Left;
      end
      else if Inrange(D.Left, R.Right + 1, R.Right + 20) {and (ATrack.OrgInPoint <= BTrack.OutPoint) }then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.OutPoint - ATrack.InPoint;
        FDragXPos := R.Right;
      end
      else if (ATrack <> BTrack) and (BTrack.TransitionHead <> nil) and Inrange(D.Left, BTrack.TransitionHead.DisplayRect.Right + 1, BTrack.TransitionHead.DisplayRect.Right + 20) then
      begin
        R := BTrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.InPoint;
        FDragXPos := R.Right;
      end
      else if (ATrack <> BTrack) and (BTrack.TransitionTail <> nil) and Inrange(D.Left, BTrack.TransitionTail.DisplayRect.Left + 1, BTrack.TransitionTail.DisplayRect.Left + 20) then
      begin
        R := BTrack.TransitionTail.DisplayRect;
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.OutPoint - BTrack.TransitionTail.Duration - ATrack.InPoint;
        FDragXPos := R.Left;
      end;
    end
    else if FTrimTrackType = ttTail then
    begin
//    GetParentForm(Self).Caption := IntToStr(ATrack.DragOutPoint) + ' : ' + IntToStr(D.Right) + ' : ' + IntToStr(R.Left);
      if Assigned(ATrack.MediaProperty) and (ATrack.MediaProperty.MediaPropertyType <> mtImage) and
        (ATrack = FTrimTrack) and (X <= GetXPosFromFrameNumber(ATrack.InPoint) + 20) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.InPoint) + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATrack.InPoint - ATrack.OutPoint;
        FDragXPos := GetXPosFromFrameNumber(ATrack.InPoint);
      end
      else if Inrange(D.Right, R.Left + 1, R.Left + 20) {and (ATrack.OrgOutPoint >= BTrack.InPoint) }then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.InPoint - ATrack.OutPoint;
        FDragXPos := R.Left;
      end
      else if Inrange(D.Right, R.Right + 1, R.Right + 20) {and (ATrack.OrgOutPoint >= BTrack.OutPoint) }then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.OutPoint - ATrack.OutPoint;
        FDragXPos := R.Right;
      end
      else if (ATrack <> BTrack) and (BTrack.TransitionHead <> nil) and Inrange(D.Right, BTrack.TransitionHead.DisplayRect.Right + 1, BTrack.TransitionHead.DisplayRect.Right + 20) then
      begin
        R := BTrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.OutPoint;
        FDragXPos := R.Right;
      end
      else if (ATrack <> BTrack) and (BTrack.TransitionTail <> nil) and Inrange(D.Right, BTrack.TransitionTail.DisplayRect.Left + 1, BTrack.TransitionTail.DisplayRect.Left + 20) then
      begin
        R := BTrack.TransitionTail.DisplayRect;
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.OutPoint - BTrack.TransitionTail.Duration - ATrack.OutPoint;
        FDragXPos := R.Left;
      end;
    end;
  end;

begin
//    if not FTrimScrolled then
    begin
    if X <= CompositionBarProperty.Width then exit;
    if X >= ClientWidth - FVertScrollWidth then exit;

    if Abs(X - FDragSourcePoint.X) < TimeZoneProperty.FrameGap then
    else if TimeZoneProperty.Snap and
       (X >= FDragTargetPoint.X) then
    begin
      if (FDragHotSpotX = 0) or
         ((X - FDragHotSpotX > 0)) or
         ((FDragSaveHotSpotX <> FDragHotSpotX)) then
      begin
        if FDragHotSpotX > 0 then
        begin
        DrawDragLinePrev;
          FDragTargetPoint := Point(FDragHotSpotX, Y);
        end;
        FDragHotSpotX := 0;

//        DoTrimTrackRight(X, Y, FTrimTrack, FTrimTrack);
        if FDragHotSpotX <= 0 then
          for I := 0 to FDragTrackList.Count - 1 do
          begin
            Track := FDragTrackList[I];

            DoTrimSplitterRight(X, Y, Track);
            if FDragHotSpotX > 0 then break;

            for J := 0 to VideoCount - 1 do
            begin
              Comp := VideoCompositions[J];
              for K := 0 to Comp.Tracks.Count - 1 do
              begin
  //              if not Comp.Tracks[K].Selected then
                DoTrimTrackRight(X, Y, Track, Comp.Tracks[K]);
                if FDragHotSpotX > 0 then break;
              end;
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;

            for J := 0 to AudioCount - 1 do
            begin
              Comp := AudioCompositions[J];
              for K := 0 to Comp.Tracks.Count - 1 do
              begin
  //              if not Comp.Tracks[K].Selected then
                DoTrimTrackRight(X, Y, Track, Comp.Tracks[K]);
                if FDragHotSpotX > 0 then break;
              end;
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;
          end;
      end;
//      else exit;
    end
    // Right -> Left
    else if {(X >= CompositionBarProperty.Width + FDragImage.GetHotSpot.X) and} TimeZoneProperty.Snap and
            {(FDragSourcePoint.X - X >= TimeZoneProperty.FrameGap) and }(X < FDragTargetPoint.X) then
    begin
      if (FDragHotSpotX = 0) or
         ((FDragHotSpotX - X > 0)) or
         ((FDragSaveHotSpotX <> FDragHotSpotX)) then
      begin
        if FDragHotSpotX > 0 then
        begin
        DrawDragLinePrev;
        FDragTargetPoint := Point(FDragHotSpotX, Y);
        end;
        FDragHotSpotX := 0;

//        DoTrimTrackLeft(X, Y, FTrimTrack, FTrimTrack);
        if FDragHotSpotX <= 0 then
          for I := 0 to FDragTrackList.Count - 1 do
          begin
            Track := FDragTrackList[I];

            DoTrimSplitterLeft(X, Y, Track);
            if FDragHotSpotX > 0 then break;

            for J := 0 to VideoCount - 1 do
            begin
              Comp := VideoCompositions[J];
              for K := 0 to Comp.Tracks.Count - 1 do
              begin
  //              if not Comp.Tracks[K].Selected then
                DoTrimTrackLeft(X, Y, Track, Comp.Tracks[K]);
                if FDragHotSpotX > 0 then break;
              end;
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;

            for J := 0 to AudioCount - 1 do
            begin
              Comp := AudioCompositions[J];
              for K := 0 to Comp.Tracks.Count - 1 do
              begin
  //              if not Comp.Tracks[K].Selected then
                DoTrimTrackLeft(X, Y, Track, Comp.Tracks[K]);
                if FDragHotSpotX > 0 then break;
              end;
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;
          end;
      end;
//      else exit;
    end;

    if not (TimeZoneProperty.Snap) or (FDragHotSpotX <= 0) then
    begin
  F := GetFrameNumberFromXPos(X);
    FDragFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);
//    GetParentForm(Self).Caption := IntToStr(F) + ' : ' + IntToStr(GetFrameNumberFromXPos(FDragSourcePoint.X));
    end;
//    GetParentForm(Self).Caption := IntToStr(FDragFrames) + ' : ' + IntToStr(GetFrameNumberFromXPos(FDragSourcePoint.X));
//  if TrimFrames <> 0 then
  begin
    DrawTrackTrimRect;
//    FDragXPos := NewTrimXPos;

    for I := 0 to FDragTrackList.Count - 1 do
    begin
      TrimTrack := FDragTrackList[I];
      if FTrimTrackType = ttHead then
      begin
        TrimTrack.FDragInPoint := TrimTrack.InPoint + FDragFrames;

        if Assigned(TrimTrack.MediaProperty) and (TrimTrack.MediaProperty.MediaPropertyType <> mtImage) then
          if TrimTrack.FDragInPoint < TrimTrack.OrgInPoint then
            TrimTrack.FDragInPoint  := TrimTrack.OrgInPoint;

        if TrimTrack.FDragInPoint >= TrimTrack.OutPoint then
          TrimTrack.FDragInPoint  := TrimTrack.OutPoint - 1;
      end
      else if FTrimTrackType = ttTail then
      begin
        TrimTrack.FDragOutPoint := TrimTrack.OutPoint + FDragFrames;

        if Assigned(TrimTrack.MediaProperty) and (TrimTrack.MediaProperty.MediaPropertyType <> mtImage) then
          if TrimTrack.FDragOutPoint > TrimTrack.OrgOutPoint then
            TrimTrack.FDragOutPoint  := TrimTrack.OrgOutPoint;

        if TrimTrack.FDragOutPoint <= TrimTrack.InPoint then
          TrimTrack.FDragOutPoint  := TrimTrack.InPoint + 1;
      end;
//    GetParentForm(Self).Caption := IntToStr(TrimTrack.FDragOutPoint) + ' : ' + IntToStr(TrimTrack.DragRect.Right) + ' : ' + IntToStr(TrimTrack.DisplayRect.Left);
    end;


    DrawTrackTrimRect;
  end;

    if TimeZoneProperty.Snap and (FDragHotSpotX <> 0) then
    begin
        DrawDragLineNext;
    end;
    FDragSaveHotSpotX := FDragHotSpotX;
    FDragTargetPoint := Point(X, Y);

  end;
  if Assigned(FOnTrackTrimOverEvent) then FOnTrackTrimOverEvent(Self, X, Y);
//GetParentForm(Self).Caption := IntToStr(FDragHotSpotX);
//exit;
end;

procedure TWMTimeLine.DoTrimTrackDrop(X, Y: Integer);
var
  I, J: Integer;
  TrimTrack, SubTrack: TTrack;
  HeadDuration, TailDuration: Integer;
begin
  DrawDragLinePrev;
  DrawTrackTrimRect;
//  DrawRailPrev;
  for I := 0 to FDragTrackList.Count - 1 do
  begin
    TrimTrack := FDragTrackList[I];
    for J := TrimTrack.DragSourceComp.Tracks.Count - 1 downto 0 do
    begin
      SubTrack := TrimTrack.DragSourceComp.Tracks[J];
      if (SubTrack.Selected) and
         (SubTrack.InPoint = TrimTrack.InPoint) and
         (SubTrack.OutPoint = TrimTrack.OutPoint) then
      begin
        // 스틸이미지의 경우 Orign point 조정
        // OrgInPoint를 InPoint보다 먼저 조정해야 이미지 쓰레드에서 에러 발생하지 않음
        if Assigned(SubTrack.MediaProperty) and (SubTrack.MediaProperty.MediaPropertyType = mtImage) then
        begin
          SubTrack.Duration     := TrimTrack.DragOutPoint - TrimTrack.DragInPoint;
          SubTrack.OrgInPoint   := TrimTrack.DragInPoint;
          SubTrack.OrgOutPoint  := TrimTrack.DragOutPoint;
          SubTrack.OrgDuration  := TrimTrack.DragOutPoint - TrimTrack.DragInPoint;
        end;

        SubTrack.InPoint   := TrimTrack.DragInPoint;
        SubTrack.OutPoint  := TrimTrack.DragOutPoint;
        SubTrack.Duration  := TrimTrack.DragOutPoint - TrimTrack.DragInPoint;

        if FTrimTrackType = ttHead then
        begin
          if (SubTrack.TransitionHead <> nil) then
          begin
            if (SubTrack.InPoint + SubTrack.TransitionHead.Duration > SubTrack.OutPoint) then
              SubTrack.TransitionHead.Duration := SubTrack.OutPoint - SubTrack.InPoint;

            if (SubTrack.TransitionTail <> nil) then
            begin
              if (SubTrack.TransitionHead.Duration + SubTrack.TransitionTail.Duration > SubTrack.Duration) then
              begin
                SubTrack.TransitionTail.Duration := SubTrack.Duration - SubTrack.TransitionHead.Duration;
                if SubTrack.TransitionTail.Duration <= 0 then SubTrack.DeleteTransition(trTail);
              end;
            end;

            if SubTrack.TransitionHead.Duration <= 0 then SubTrack.DeleteTransition(trHead);
          end;
          if (SubTrack.TransitionTail <> nil) then
          begin
            if (SubTrack.OutPoint - SubTrack.TransitionTail.Duration < SubTrack.InPoint) then
              SubTrack.TransitionTail.Duration := SubTrack.OutPoint - SubTrack.InPoint;

            if SubTrack.TransitionTail.Duration <= 0 then SubTrack.DeleteTransition(trTail);
          end;
        end
        else if FTrimTrackType = ttTail then
        begin
          if (SubTrack.TransitionTail <> nil) then
          begin
            if (SubTrack.OutPoint - SubTrack.TransitionTail.Duration < SubTrack.InPoint) then
              SubTrack.TransitionTail.Duration := SubTrack.OutPoint - SubTrack.InPoint;

            if (SubTrack.TransitionHead <> nil) then
            begin
              if (SubTrack.TransitionTail.Duration + SubTrack.TransitionHead.Duration > SubTrack.Duration) then
              begin
                SubTrack.TransitionHead.Duration := SubTrack.Duration - SubTrack.TransitionTail.Duration;
                if SubTrack.TransitionHead.Duration <= 0 then SubTrack.DeleteTransition(trHead);
              end;
            end;

            if SubTrack.TransitionTail.Duration <= 0 then SubTrack.DeleteTransition(trTail);
          end;

          if (SubTrack.TransitionHead <> nil) then
          begin
            if (SubTrack.InPoint + SubTrack.TransitionHead.Duration > SubTrack.OutPoint) then
              SubTrack.TransitionHead.Duration := SubTrack.OutPoint - SubTrack.InPoint;

            if SubTrack.TransitionHead.Duration <= 0 then SubTrack.DeleteTransition(trHead);
          end;
        end;
//  DrawRailPrev;
//        SubTrack.DragSourceComp.Repaint;
//  DrawRailNext;
//        break;
      end
      else
      begin
        // 트림 트랙 영역안에 있으면 트랙 삭제
        if (TrimTrack.DragInPoint <= SubTrack.InPoint) and
           (TrimTrack.DragOutPoint >= SubTrack.OutPoint) then
           SubTrack.Free
        else if (TrimTrack.DragInPoint > SubTrack.InPoint) and
                (TrimTrack.DragInPoint < SubTrack.OutPoint) then
        begin
          SubTrack.OutPoint := TrimTrack.DragInPoint;
          SubTrack.Duration := SubTrack.OutPoint - SubTrack.InPoint;
        end
        else if (TrimTrack.DragOutPoint < SubTrack.OutPoint) and
                (TrimTrack.DragOutPoint > SubTrack.InPoint) then
        begin
          SubTrack.InPoint := TrimTrack.DragOutPoint;
          SubTrack.Duration := SubTrack.OutPoint - SubTrack.InPoint;
        end;
//  DrawRailPrev;
//        SubTrack.DragSourceComp.Repaint;
//  DrawRailNext;
      end;
    end;
  end;
//  ViewAreaRepaint;
//  DrawRailNext;
  Invalidate;
  if Assigned(FOnTrackTrimDropEvent) then FOnTrackTrimDropEvent(Self, X, Y);
end;

procedure TWMTimeLine.DoEndTrimTrack(X, Y: Integer);
begin
  FTrimTrackPassible := False;
  FTrimTracking := False;

  FDragTrackList.Clear;
  FTrimTrack := nil;
end;

procedure TWMTimeLine.DoStartTrimTransition(X, Y: Integer);
var
  I, F: Integer;
  P: TPoint;
  HitTests: THitTests;
begin
  if (FTrimTransition <> nil) then
  begin
    if FTrimTransition.TransitionType = trHead then P.X := FTrimTransition.DisplayRect.Right
    else P.X := FTrimTransition.DisplayRect.Left;
  end
  else exit;
//  FTrimTransition := GetTransitionAt(X - 1, Y);

//  if FTrimTransition = nil then exit;

{  P := Point(X, Y);
  F := GetFrameNumberFromXPos(P.X);
  P.X := GetXPosFromFrameNumber(F);  }

  FDragSourcePoint := P;
  FDragTargetPoint := P;

  FDragHotSpotX := P.X;
  FDragXPos := P.X;
    FDragFrames := 0;
    FDragSaveHotSpotX := 0;


//    DrawDragLineNext;

//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FTrimTransitioning := True;
  FTrimTransitionPassible := False;
  DrawTransitionTrimRect;
end;

procedure TWMTimeLine.DoTrimTransitionOver(X, Y: Integer);
var
  I, J, K: Integer;
  Comp: TComposition;
  Track, TrimTrack: TTrack;
  F: Integer;

begin
    if X <= CompositionBarProperty.Width then exit;
    if X >= ClientWidth - FVertScrollWidth then exit;

  F := GetFrameNumberFromXPos(X);
    if FTrimTransition.TransitionType = trHead then
    FDragFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X)
    else FDragFrames := GetFrameNumberFromXPos(FDragSourcePoint.X) - F;
    GetParentForm(Self).Caption := IntToStr(F) + ' : ' + IntToStr(GetFrameNumberFromXPos(FDragSourcePoint.X));
    DrawTransitionTrimRect;

        FTrimTransition.FDragDuration := FTrimTransition.Duration + FDragFrames;

        if (FTrimTransition.TransitionType = trHead) then
        begin
          if (FTrimTransition.Track.TransitionTail <> nil) and
             (FTrimTransition.FDragDuration + FTrimTransition.Track.TransitionTail.Duration > FTrimTransition.Track.Duration) then
            FTrimTransition.FDragDuration := FTrimTransition.Track.Duration - FTrimTransition.Track.TransitionTail.Duration;
        end
        else
        begin
          if (FTrimTransition.Track.TransitionHead <> nil) and
             (FTrimTransition.FDragDuration + FTrimTransition.Track.TransitionHead.Duration > FTrimTransition.Track.Duration) then
            FTrimTransition.FDragDuration := FTrimTransition.Track.Duration - FTrimTransition.Track.TransitionHead.Duration;
        end;

        if FTrimTransition.FDragDuration >= FTrimTransition.Track.Duration then
          FTrimTransition.FDragDuration := FTrimTransition.Track.Duration;

        if FTrimTransition.FDragDuration <= 0 then
          FTrimTransition.FDragDuration := 1;





    DrawTransitionTrimRect;
end;

procedure TWMTimeLine.DoTrimTransitionDrop(X, Y: Integer);
var
  I, J: Integer;
  TrimTrack, SubTrack: TTrack;
  HeadDuration, TailDuration: Integer;
begin
  DrawTransitionTrimRect;
        FTrimTransition.Duration   := FTrimTransition.DragDuration;
  DrawRailPrev;
        FTrimTransition.Track.DragSourceComp.Repaint;
  DrawRailNext;
end;

procedure TWMTimeLine.DoEndTrimTransition(X, Y: Integer);
begin
  FTrimTransitionPassible := False;
  FTrimTransitioning := False;

  FTrimTransition := nil;
end;

procedure TWMTimeLine.KeyDown(var Key: Word; Shift: TShiftState);
var
  P: TPoint;
begin
  inherited KeyDown(Key, Shift);

  if (ssCtrl in Shift) then
  begin
    if (Key in [Ord('A'), Ord('a')]) then TrackSeletedAll(True)
  end
  else
  begin
    if (Key = VK_ESCAPE) then
    begin
      FClicked := False;
      if FTrimTracking then
      begin
        DrawDragLinePrev;
        DrawTrackTrimRect;

        GetCursorPos(P);
        P := ScreenToClient(P);
        DoEndTrimTrack(P.X, P.Y);
      end
      else if FGroupBarVertSplitInnered then
      begin
        DrawVertSplit;
        FGroupBarVertSplitInnered := False;
        Screen.Cursor := crDefault;
      end
      else if FGroupVertSplitInnered then
      begin
        DrawVertSplit;
        FGroupVertSplitInnered := False;
        Screen.Cursor := crDefault;
      end
      else if FCompVertSplitInnered then
      begin
        DrawVertSplit;
        FCompVertSplitInnered := False;
        Screen.Cursor := crDefault;
      end
      else if FCompHorzSplitInnered then
      begin
        DrawHorzSplit;
        FCompHorzSplitInnered := False;
        Screen.Cursor := crDefault;
      end;
    end;
  end;
end;

procedure TWMTimeLine.Invalidate;
begin
  FRailPainted := False;
  inherited;
end;

function TWMTimeLine.AddVideoComposition: TComposition;
var
  CompBar: TCompositionBar;
  PComp: PCompositionInfo;
begin
  with VideoCompositionList do
  begin
    CompBar := TVideoCompositionBar.Create(VideoGroupBar, Count);
    Result := TVideoComposition.Create(VideoGroup, Count);

    CompBar.FComposition := Result;
    Result.FCompositionBar := CompBar;

    PComp := New(PCompositionInfo);
    PComp^.CompositionBar := CompBar;
    PComp^.Composition    := Result;
    Add(PComp);

    FVideoCount := Count;
  end;
  VideoGroup.AdjustComposition;
  VideoGroupBar.AdjustComposition;
end;

function TWMTimeLine.AddAudioComposition: TComposition;
var
  CompBar: TCompositionBar;
  PComp: PCompositionInfo;
begin
  with AudioCompositionList do
  begin
    CompBar := TAudioCompositionBar.Create(AudioGroupBar, Count);
    Result := TAudioComposition.Create(AudioGroup, Count);

    CompBar.FComposition := Result;
    Result.FCompositionBar := CompBar;

    PComp := New(PCompositionInfo);
    PComp^.CompositionBar := CompBar;
    PComp^.Composition    := Result;
    Add(PComp);

    FAudioCount := Count;
  end;
  AudioGroup.AdjustComposition;
  AudioGroupBar.AdjustComposition;
end;

function TWMTimeLine.InsertVideoComposition(AIndex: Integer): TComposition;
var
  CompBar: TCompositionBar;
  PComp: PCompositionInfo;
begin
  with VideoCompositionList do
  begin
    CompBar := TVideoCompositionBar.Create(VideoGroupBar, AIndex);
    Result := TVideoComposition.Create(VideoGroup, AIndex);

    CompBar.FComposition := Result;
    Result.FCompositionBar := CompBar;

    PComp := New(PCompositionInfo);
    PComp^.CompositionBar := CompBar;
    PComp^.Composition    := Result;
    Insert(AIndex, PComp);

    FVideoCount := Count;
    IndexingVideoComposition;
  end;
  VideoGroup.AdjustComposition;
  VideoGroupBar.AdjustComposition;
end;

function TWMTimeLine.InsertAudioComposition(AIndex: Integer): TComposition;
var
  CompBar: TCompositionBar;
  PComp: PCompositionInfo;
begin
  with AudioCompositionList do
  begin
    CompBar := TAudioCompositionBar.Create(AudioGroupBar, AIndex);
    Result := TAudioComposition.Create(AudioGroup, AIndex);

    CompBar.FComposition := Result;
    Result.FCompositionBar := CompBar;

    PComp := New(PCompositionInfo);
    PComp^.CompositionBar := CompBar;
    PComp^.Composition    := Result;
    Insert(AIndex, PComp);

    FAudioCount := Count;
    IndexingAudioComposition;
  end;
  AudioGroup.AdjustComposition;
  AudioGroupBar.AdjustComposition;
end;

procedure TWMTimeLine.DeleteVideoComposition(AIndex: Integer);
var
  P: PCompositionInfo;
begin
  with VideoCompositionList do
    if AIndex <= Count - 1 then
    begin
      P := VideoCompositionList[AIndex];
      FVideoCount := Count - 1;
      Delete(AIndex);

      P^.CompositionBar.FComposition := nil;
      P^.Composition.FCompositionBar := nil;

      P^.CompositionBar.Free;
      P^.Composition.Free;
      Dispose(P);

      IndexingVideoComposition;
    end;
  VideoGroup.AdjustComposition;
  VideoGroupBar.AdjustComposition;
end;

procedure TWMTimeLine.DeleteAudioComposition(AIndex: Integer);
var
  P: PCompositionInfo;
begin
  with AudioCompositionList do
    if AIndex <= Count - 1 then
    begin
      P := AudioCompositionList[AIndex];
      FAudioCount := Count - 1;
      Delete(AIndex);

      P^.CompositionBar.FComposition := nil;
      P^.Composition.FCompositionBar := nil;

      P^.CompositionBar.Free;
      P^.Composition.Free;
      Dispose(P);

      IndexingVideoComposition;
    end;
  AudioGroup.AdjustComposition;
  AudioGroupBar.AdjustComposition;
end;

function TWMTimeLine.GetVideoCompositionHeight: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FVideoCompositionList.Count - 1 do
  begin
    Inc(Result, VideoCompositions[I].Height);
  end;
  Dec(Result, 2);
end;

function TWMTimeLine.GetAudioCompositionHeight: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FAudioCompositionList.Count - 1 do
  begin
    Inc(Result, AudioCompositions[I].Height);
  end;
  Dec(Result, 2);
end;

function TWMTimeLine.GetVideoCompositionBarHeight: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FVideoCompositionList.Count - 1 do
  begin
    Inc(Result, VideoCompositionBars[I].Height);
  end;
  Dec(Result, 2);
end;

function TWMTimeLine.GetAudioCompositionBarHeight: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FAudioCompositionList.Count - 1 do
  begin
    Inc(Result, AudioCompositionBars[I].Height);
  end;
  Dec(Result, 2);
end;

function TWMTimeLine.GetFrameNumberFromXPos(X: Integer): Integer;
begin
  with FTimeZoneProperty do
  begin
    Result := Round((X - FCompositionBarProperty.Width + HorzScrollPos - 1) / (FrameGap / FrameSkip));
    if (Result < 0) then Result := 0;
  end;
end;

function TWMTimeLine.GetXPosFromFrameNumber(F: Integer): Integer;
begin
  with FTimeZoneProperty do
  begin
    Result := Round(F * (FrameGap / FrameSkip)) + FCompositionBarProperty.Width - HorzScrollPos + 1;
  end;
end;

function TWMTimeLine.GetHitTestInfoAt(X, Y: Integer): THitTests;
var
  I, J, K: Integer;
  P, C: TPoint;
  CompRect, ScrollRect, TrackHeadRect, TrackTailRect: TRect;
  Track: TTrack;
begin
  Result := [];

  P := Point(X, Y);
  if PtInRect(FRailRect, P) then Include(Result, htRail);
  if PtInRect(FRailLineRect, P) then Include(Result, htRailLine);
  if PtInRect(TimeZone.DisplayRect, P) then Include(Result, htTimeZone);
  if PtInRect(TimecodeBar.DisplayRect, P) then Include(Result, htTimecodeBar);
  if PtInRect(ControlBar.DisplayRect, P) then Include(Result, htControlBar);
  if PtInRect(FNowhereRect, P) then Include(Result, htNowhere);
  if PtInRect(VideoGroup.DisplayRect, P) then
  begin
    if P.X >= VideoGroup.DisplayRect.Right - FVertScrollWidth then
      Include(Result, htVideoScroll)
    else
    begin
      for I := 0 to VideoCompositionList.Count - 1 do
        if (VideoCompositions[I] <> nil) and
           (PtInRect(VideoCompositions[I].DisplayRect, P)) then
        begin
          Include(Result, htVideoComp);
          break;
        end;

      if not (htVideoComp in Result) then Include(Result, htVideoBlank);
    end;
  end
  else if PtInRect(AudioGroup.DisplayRect, P) then
  begin
    if P.X >= AudioGroup.DisplayRect.Right - FVertScrollWidth then
      Include(Result, htAudioScroll)
    else if P.Y >= AudioGroup.DisplayRect.Bottom - FHorzScrollHeight then
      Include(Result, htHorzScroll)
    else
    begin
      for I := 0 to AudioCompositionList.Count - 1 do
        if (AudioCompositions[I] <> nil) and
           (PtInRect(AudioCompositions[I].DisplayRect, P)) then
        begin
          Include(Result, htAudioComp);
          break;
        end;

      if not (htAudioComp in Result) then Include(Result, htAudioBlank);
    end;
  end;

  if PtInRect(VideoGroupBar.DisplayRect, P) then
  begin
    for I := 0 to VideoCompositionList.Count - 1 do
      if (VideoCompositionBars[I] <> nil) and
         (PtInRect(VideoCompositionBars[I].DisplayRect, P)) then
      begin
        Include(Result, htVideoCompBar);
        break;
      end;

    if not (htVideoCompBar in Result) then Include(Result, htVideoBarBlank);

    for I := 0 to VideoCompositionList.Count - 1 do
      if (VideoCompositionBars[I] <> nil) and
         (VideoCompositionBars[I].CompositionStyle = csExpand) and
         (PtInRect(VideoCompositionBars[I].DisplayRect, P)) and
         (InRange(P.Y, VideoCompositionBars[I].DisplayRect.Top + 1, VideoCompositionBars[I].DisplayRect.Top + 5)) then
      begin
        Include(Result, htVideoCompSplit);
        break;
      end;
  end
  else if PtInRect(AudioGroupBar.DisplayRect, P) then
  begin
    for I := 0 to AudioCompositionList.Count - 1 do
      if (AudioCompositionBars[I] <> nil) and
         (PtInRect(AudioCompositionBars[I].DisplayRect, P)) then
      begin
        Include(Result, htAudioCompBar);
        break;
      end;

    if not (htAudioCompBar in Result) then Include(Result, htAudioBarBlank);

    for I := 0 to AudioCompositionList.Count - 1 do
      if (AudioCompositionBars[I] <> nil) and
         (AudioCompositionBars[I].CompositionStyle = csExpand) and
         (PtInRect(AudioCompositionBars[I].DisplayRect, P)) and
         (InRange(P.Y, AudioCompositionBars[I].DisplayRect.Bottom - 5, AudioCompositionBars[I].DisplayRect.Bottom - 1)) then
      begin
        Include(Result, htAudioCompSplit);
        break;
      end;
  end;

  if PtInRect(FGroupBarVertSplitRect, P) then Include(Result, htGroupBarVertSplit);
  if PtInRect(FGroupVertSplitRect, P) then Include(Result, htGroupVertSplit);
  if PtInRect(FCompHorzSplitRect, P) then Include(Result, htCompHorzSplit);

  // Video track/transition head/tail
  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    if (VideoCompositions[I] = nil) then Continue;
    if (VideoCompositions[I].CompositionBar <> nil) and (VideoCompositions[I].CompositionBar.TrackLock) then Continue;
    if (VideoCompositions[I] <> nil) and not (PtInRect(VideoCompositions[I].DisplayRect, P)) then Continue;

    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      TrackHeadRect := Track.DisplayRect;
      TrackHeadRect.Right := TrackHeadRect.Left + 5;
      TrackHeadRect.Left  := TrackHeadRect.Left - 5;
      if TrackHeadRect.Right > Track.DisplayRect.Right then
        TrackHeadRect.Right := Track.DisplayRect.Right;

      TrackTailRect := Track.DisplayRect;
      TrackTailRect.Left := TrackTailRect.Right - 5;
      TrackTailRect.Right := TrackTailRect.Right + 5;
      if TrackTailRect.Left < Track.DisplayRect.Left then
        TrackTailRect.Left := Track.DisplayRect.Left;

      for K := 0 to VideoCompositions[I].Tracks.Count - 1 do
      begin
        if Track = VideoCompositions[I].Tracks[K] then Continue;

        if TrackInRect(VideoCompositions[I].Tracks[K], TrackHeadRect) then
          TrackHeadRect.Left := VideoCompositions[I].Tracks[K].DisplayRect.Right;

        if TrackInRect(VideoCompositions[I].Tracks[K], TrackTailRect) then
          TrackTailRect.Right := VideoCompositions[I].Tracks[K].DisplayRect.Left;
      end;

      if PtInRect(TrackHeadRect, P) then Include(Result, htTrackHead);
      if PtInRect(TrackTailRect, P) then Include(Result, htTrackTail);

      if Track.TransitionHead <> nil then
      begin
        TrackHeadRect := Track.TransitionHead.DisplayRect;
        TrackHeadRect.Right := TrackHeadRect.Left + 10;
        if TrackHeadRect.Right > Track.TransitionHead.DisplayRect.Right then
          TrackHeadRect.Right := Track.TransitionHead.DisplayRect.Right;

        TrackTailRect := Track.TransitionHead.DisplayRect;
        TrackTailRect.Left := TrackTailRect.Right - 10;
        if TrackTailRect.Left < Track.TransitionHead.DisplayRect.Left then
          TrackTailRect.Left := Track.TransitionHead.DisplayRect.Left;

        for K := 0 to VideoCompositions[I].Tracks.Count - 1 do
        begin
          if Track = VideoCompositions[I].Tracks[K] then Continue;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackHeadRect) then
            TrackHeadRect.Left := VideoCompositions[I].Tracks[K].DisplayRect.Right;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackTailRect) then
            TrackTailRect.Right := VideoCompositions[I].Tracks[K].DisplayRect.Left;
        end;

        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);
        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);
      end;
      if Track.TransitionTail <> nil then
      begin
        TrackHeadRect := Track.TransitionTail.DisplayRect;
        TrackHeadRect.Right := TrackHeadRect.Left + 10;
        if TrackHeadRect.Right > Track.TransitionTail.DisplayRect.Right then
          TrackHeadRect.Right := Track.TransitionTail.DisplayRect.Right;

        TrackTailRect := Track.TransitionTail.DisplayRect;
        TrackTailRect.Left := TrackTailRect.Right - 10;
        if TrackTailRect.Left < Track.TransitionTail.DisplayRect.Left then
          TrackTailRect.Left := Track.TransitionTail.DisplayRect.Left;

        for K := 0 to VideoCompositions[I].Tracks.Count - 1 do
        begin
          if Track = VideoCompositions[I].Tracks[K] then Continue;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackHeadRect) then
            TrackHeadRect.Left := VideoCompositions[I].Tracks[K].DisplayRect.Right;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackTailRect) then
            TrackTailRect.Right := VideoCompositions[I].Tracks[K].DisplayRect.Left;
        end;

        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);
        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);
      end;
    end;
  end;

  // Audio track/transition head/tail
  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    if (AudioCompositions[I] = nil) then Continue;
    if (AudioCompositions[I].CompositionBar <> nil) and (AudioCompositions[I].CompositionBar.TrackLock) then Continue;
    if (AudioCompositions[I] <> nil) and not (PtInRect(AudioCompositions[I].DisplayRect, P)) then Continue;

    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      TrackHeadRect := Track.DisplayRect;
      TrackHeadRect.Right := TrackHeadRect.Left + 5;
      TrackHeadRect.Left  := TrackHeadRect.Left - 5;
      if TrackHeadRect.Right > Track.DisplayRect.Right then
        TrackHeadRect.Right := Track.DisplayRect.Right;

      TrackTailRect := Track.DisplayRect;
      TrackTailRect.Left := TrackTailRect.Right - 5;
      TrackTailRect.Right := TrackTailRect.Right + 5;
      if TrackTailRect.Left < Track.DisplayRect.Left then
        TrackTailRect.Left := Track.DisplayRect.Left;

      if PtInRect(TrackHeadRect, P) then Include(Result, htTrackHead);
      if PtInRect(TrackTailRect, P) then Include(Result, htTrackTail);

      if Track.TransitionHead <> nil then
      begin
        TrackHeadRect := Track.TransitionHead.DisplayRect;
        TrackHeadRect.Right := TrackHeadRect.Left + 10;
        if TrackHeadRect.Right > Track.TransitionHead.DisplayRect.Right then
          TrackHeadRect.Right := Track.TransitionHead.DisplayRect.Right;

        TrackTailRect := Track.TransitionHead.DisplayRect;
        TrackTailRect.Left := TrackTailRect.Right - 10;
        if TrackTailRect.Left < Track.TransitionHead.DisplayRect.Left then
          TrackTailRect.Left := Track.TransitionHead.DisplayRect.Left;

        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);
        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);
      end;
      if Track.TransitionTail <> nil then
      begin
        TrackHeadRect := Track.TransitionTail.DisplayRect;
        TrackHeadRect.Right := TrackHeadRect.Left + 10;
        if TrackHeadRect.Right > Track.TransitionTail.DisplayRect.Right then
          TrackHeadRect.Right := Track.TransitionTail.DisplayRect.Right;

        TrackTailRect := Track.TransitionTail.DisplayRect;
        TrackTailRect.Left := TrackTailRect.Right - 10;
        if TrackTailRect.Left < Track.TransitionTail.DisplayRect.Left then
          TrackTailRect.Left := Track.TransitionTail.DisplayRect.Left;

        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);
        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);
      end;
    end;
  end;

{
  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    if AudioCompositions[I].CompositionBar.TrackLock then Continue;
    T := AudioCompositions[I].DisplayRect;// ClientRect;

    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];

      Track.Selected := TrackInRect(Track, R);
    end;
  end; }


  if (P.X < 0) then Include(Result, htToLeft);
  if (P.X > ClientWidth) then Include(Result, htToRight);
  if (P.Y < 0) then Include(Result, htToTop);
  if (P.Y > ClientHeight) then Include(Result, htToBottom);
//  else


exit;
{    P := ClientToScreen(P);

    C := VideoGroup.ScreenToClient(P);
    CompRect := VideoGroup.ClientRect;
    if PtInRect(CompRect, C) then
    begin
      CompRect.Top := CompRect.Bottom - GetVideoCompositionHeight + 1;
      if PtInRect(CompRect, C) then Result := htVideoComp
      else Result := htVideoBlank;
    end
    else
    begin
      ScrollRect := CompRect;
      ScrollRect.Left := CompRect.Right + 1;
      ScrollRect.Right := CompRect.Right + FVertScrollWidth;
      if PtInRect(ScrollRect, C) then Result := htVideoScroll;
    end;

    C := AudioGroup.ScreenToClient(P);
    CompRect := AudioGroup.ClientRect;
    if PtInRect(CompRect, C) then
    begin
      CompRect.Bottom := CompRect.Top + GetAudioCompositionHeight + 1;
      if PtInRect(CompRect, C) then Result := htAudioComp
      else Result := htAudioBlank;
    end
    else
    begin
      ScrollRect := CompRect;
      ScrollRect.Left := CompRect.Right + 1;
      ScrollRect.Right := CompRect.Right + FVertScrollWidth;
      if PtInRect(ScrollRect, C) then Result := htAudioScroll;

      ScrollRect := CompRect;
      ScrollRect.Top := CompRect.Bottom + 1;
      ScrollRect.Bottom := CompRect.Bottom + FHorzScrollHeight;
      if PtInRect(ScrollRect, C) then Result := htHorzScroll;
    end;
  end; }
end;

function TWMTimeLine.GetCompositionAt(X, Y: Integer): TComposition;
var
  P: TPoint;
  I: Integer;
  R: TRect;
  Track: TTrack;
begin
  Result := nil;

  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    if (VideoCompositions[I] <> nil) and
       (PtInRect(VideoCompositions[I].DisplayRect, Point(X, Y))) then
    begin
      Result := VideoCompositions[I];
      exit;
    end;
  end;

  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    if (AudioCompositions[I] <> nil) and
       (PtInRect(AudioCompositions[I].DisplayRect, Point(X, Y))) then
    begin
      Result := AudioCompositions[I];
      exit;
    end;
  end;
end;

function TWMTimeLine.GetCompositionBarAt(X, Y: Integer): TCompositionBar;
var
  I: Integer;
begin
  Result := nil;

  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    if (VideoCompositionBars[I] <> nil) and
       (PtInRect(VideoCompositionBars[I].DisplayRect, Point(X, Y))) then
    begin
      Result := VideoCompositionBars[I];
      exit;
    end;
  end;

  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    if (VideoCompositionBars[I] <> nil) and
       (PtInRect(AudioCompositionBars[I].DisplayRect, Point(X, Y))) then
    begin
      Result := AudioCompositionBars[I];
      exit;
    end;
  end;
end;

function TWMTimeLine.MoveDragComp(ATrack: TTrack; ACount: Integer): Boolean;
var
  SourceComp, TargetComp: TComposition;
  TargetAudioCompBar: TAudioCompositionBar;
  TargetAudioCount: Integer;
begin
  Result := False;
  if ATrack = nil then exit;
//  if ATrack.DragSourceComp = nil then exit;

  SourceComp := ATrack.DragSourceComp;
  if SourceComp <> nil then
  begin
    if SourceComp is TVideoComposition then
    begin
      if (SourceComp.Index >= 0) and (SourceComp.Index + ACount < VideoCount) then
      begin
        TargetComp := VideoCompositions[SourceComp.Index + ACount];
        if ATrack.DragTargetComp <> TargetComp then
        begin
          ATrack.DragTargetComp := TargetComp;
          if TargetComp <> nil then
            ATrack.DragTargetIndex  := TargetComp.Index
          else ATrack.DragTargetIndex  := -1;
          Result := True;
        end;
      end
      else
      begin
        ATrack.DragTargetComp   := nil;
        ATrack.DragTargetIndex  := -1;//SourceComp.Index + ACount;
        Result := True;
      end;
    end
    else if SourceComp is TAudioComposition then
    begin
      if (SourceComp.Index >= 0) and (SourceComp.Index + ACount < AudioCount) then
      begin
        TargetComp := AudioCompositions[SourceComp.Index + ACount];
        if ATrack.DragTargetComp <> TargetComp then
        begin
{          if TargetComp <> nil then
          begin
            TargetAudioCompBar := TAudioCompositionBar(TargetComp.CompositionBar);
            TargetAudioCount   := TargetAudioCompBar.FAudioChannels;
          end
          else TargetAudioCount := -1; }

{          if (TargetAudioCount < 0) or
             (TargetAudioCount = ATrack.MediaProperty.WaveformFormat.nChannels) then }
          begin
            ATrack.DragTargetComp := TargetComp;
            if TargetComp <> nil then
              ATrack.DragTargetIndex  := TargetComp.Index
            else ATrack.DragTargetIndex  := -1;
            Result := True;
          end;
        end;
      end
      else
      begin
        ATrack.DragTargetComp   := nil;
        ATrack.DragTargetIndex  := -1;//SourceComp.Index + ACount;
        Result := True;
      end;
    end;
  end
  else
  begin
    if ATrack.TrackType = ttVideo then
    begin
      if (VideoCount + ACount >= 0) then
      begin
        TargetComp := VideoCompositions[VideoCount + ACount];
        if ATrack.DragTargetComp <> TargetComp then
        begin
          ATrack.DragTargetComp := TargetComp;
          if TargetComp <> nil then
            ATrack.DragTargetIndex  := TargetComp.Index
          else ATrack.DragTargetIndex  := -1;
          Result := True;
        end;
      end
      else
      begin
//        ATrack.DragTargetComp   := nil;
//        ATrack.DragTargetIndex  := -1;
        Result := True;
      end;
    end
    else if ATrack.TrackType = ttAudio then
    begin
      if (AudioCount + ACount >= 0) then
      begin
        TargetComp := AudioCompositions[AudioCount + ACount];
        if ATrack.DragTargetComp <> TargetComp then
        begin
{          if TargetComp <> nil then
          begin
            TargetAudioCompBar := TAudioCompositionBar(TargetComp.CompositionBar);
            TargetAudioCount   := TargetAudioCompBar.FAudioChannels;
          end
          else TargetAudioCount := -1;

          if (TargetAudioCount < 0) or
             (TargetAudioCount = ATrack.MediaProperty.WaveformFormat.nChannels) then }
          begin
            ATrack.DragTargetComp := TargetComp;
            if TargetComp <> nil then
              ATrack.DragTargetIndex  := TargetComp.Index
            else ATrack.DragTargetIndex  := -1;
            Result := True;
          end;
        end;
      end
      else
      begin
//        ATrack.DragTargetComp   := nil;
//        ATrack.DragTargetIndex  := -1;
        Result := True;
      end;
    end;
  end;
end;

function TWMTimeLine.GetGapComp(ASrcComp, ADestComp: TComposition): Integer;
var
  SrcIndex, DestIndex: Integer;
begin
  Result := 0;
  if ASrcComp = nil then exit;

  SrcIndex := ASrcComp.Index;
  if ADestComp <> nil then DestIndex := ADestComp.Index
  else if (ASrcComp is TVideoComposition) then DestIndex := VideoCompositionList.Count
  else if (ASrcComp is TAudioComposition) then DestIndex := AudioCompositionList.Count;

  Result := DestIndex - SrcIndex;
exit;
  Result := 0;
//  if ASrcComp = nil then exit;
//  SrcIndex := ASrcComp.Index;

//  if (ASrcComp <> nil) and (ADestComp <> nil) and
//     (ASrcComp.ClassType <> ADestComp.ClassType) then exit;

  if ASrcComp <> nil then SrcIndex := ASrcComp.Index
  else if ADestComp <> nil then
  begin
    if (ADestComp is TVideoComposition) then SrcIndex := VideoCompositionList.Count
    else if (ADestComp is TAudioComposition) then SrcIndex := AudioCompositionList.Count
    else SrcIndex := -1;
  end
  else SrcIndex := -1;

  if ADestComp <> nil then DestIndex := ADestComp.Index
  else if ASrcComp <> nil then
  begin
    if (ASrcComp is TVideoComposition) then DestIndex := VideoCompositionList.Count
    else if (ASrcComp is TAudioComposition) then DestIndex := AudioCompositionList.Count
    else DestIndex := -1;
  end
  else DestIndex := -1;

  Result := DestIndex - SrcIndex;
end;

function TWMTimeLine.GetDragMinVideoComp: TComposition;
var
  I: Integer;
  Track: TTrack;
begin
  Result := nil;

  for I := 0 to FDragTrackList.Count - 1 do
  begin
    Track := FDragTrackList[I];
    if (Track.TrackType = ttVideo) and (Track.DragSourceComp <> nil) then
    begin
      if Result = nil then Result := Track.DragSourceComp
      else if Result.Index > Track.DragSourceComp.Index then
        Result := Track.DragSourceComp;
    end;
  end;
end;

function TWMTimeLine.GetDragMinAudioComp: TComposition;
var
  I: Integer;
  Track: TTrack;
begin
  Result := nil;

  for I := 0 to FDragTrackList.Count - 1 do
  begin
    Track := FDragTrackList[I];
    if (Track.TrackType = ttAudio) and (Track.DragSourceComp <> nil) then
    begin
      if Result = nil then Result := Track.DragSourceComp
      else if Result.Index > Track.DragSourceComp.Index then
        Result := Track.DragSourceComp;
    end;
  end;
end;

function TWMTimeLine.GetDragGapComp(ASrcComp, ADestComp: TComposition): Integer;
var
  SrcIndex, DestIndex: Integer;
begin
  Result := 0;
  if ASrcComp = nil then
  begin
    if (ASrcComp is TVideoComposition) then SrcIndex := VideoCount
    else if (ASrcComp is TAudioComposition) then SrcIndex := AudioCount;
  end
  else SrcIndex := ASrcComp.Index;
{  else if (ASrcComp is TVideoComposition) then SrcIndex := ASrcComp.Index
  else SrcIndex := 0; }

  if ADestComp = nil then
  begin
    if (ASrcComp is TVideoComposition) then DestIndex := VideoCount
    else if (ASrcComp is TAudioComposition) then DestIndex := AudioCount;
  end
  else DestIndex := ADestComp.Index;
{  else if (ADestComp is TVideoComposition) then DestIndex := ADestComp.Index
  else DestIndex := 0; }

  Result := DestIndex - SrcIndex;
end;

function TWMTimeLine.GetDragMinComp(AComp: TComposition): TComposition;
var
  I: Integer;
  Track: TTrack;
begin
  Result := nil;
  if AComp = nil then exit;

  for I := 0 to FDragTrackList.Count - 1 do
  begin
    Track := FDragTrackList[I];
    if (Track.DragSourceComp <> nil) and (AComp.ClassType = Track.DragSourceComp.ClassType) then
    begin
      if Result = nil then Result := Track.DragSourceComp
      else if Result.Index > Track.DragSourceComp.Index then
        Result := Track.DragSourceComp;
    end;
  end;
end;

function TWMTimeLine.GetDragMaxComp(AComp: TComposition): TComposition;
var
  I: Integer;
  Track: TTrack;
begin
  Result := nil;
  if AComp = nil then exit;

  for I := 0 to FDragTrackList.Count - 1 do
  begin
    Track := FDragTrackList[I];
    if (Track.DragSourceComp <> nil) and (AComp.ClassType = Track.DragSourceComp.ClassType) then
    begin
      if Result = nil then Result := Track.DragSourceComp
      else if Result.Index < Track.DragSourceComp.Index then
        Result := Track.DragSourceComp;
    end;
  end;
end;

function TWMTimeLine.GetTrackAt(X, Y: Integer): TTrack;
var
  P: TPoint;
  I, J: Integer;
  R: TRect;
  Track: TTrack;
begin
  Result := nil;

  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      R := Track.DisplayRect;
      if R.Left = R.Right then R.Right := R.Left + 1;
      if PtInRect(R, Point(X, Y)) then
      begin
        Result := Track;
        exit;
      end;
    end;
  end;

  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      R := Track.DisplayRect;
      if R.Left = R.Right then R.Right := R.Left + 1;
      if PtInRect(R, Point(X, Y)) then
      begin
        Result := Track;
        exit;
      end;
    end;
  end;

  exit;

  P := ClientToScreen(Point(X, Y));
  P := VideoGroup.ScreenToClient(P);
  if PtInRect(VideoGroup.ClientRect, P) then
  begin
    for I := 0 to VideoCompositionList.Count - 1 do
    begin
      R := VideoCompositions[I].ClientRect;
      R.TopLeft := VideoCompositions[I].ClientToScreen(R.TopLeft);
      R.BottomRight := VideoCompositions[I].ClientToScreen(R.BottomRight);

      R.TopLeft := VideoGroup.ScreenToClient(R.TopLeft);
      R.BottomRight := VideoGroup.ScreenToClient(R.BottomRight);

      for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
      begin
        Track := VideoCompositions[I].Tracks[J];

        R.Left  := GetXPosFromFrameNumber(Track.InPoint);
        R.Right := GetXPosFromFrameNumber(Track.OutPoint);
        if InRange(P.X, R.Left, R.Right) and InRange(P.Y, R.Top, R.Bottom) then
        begin
          Result := Track;
          exit;
        end;
      end;
    end;
    exit;
  end;

  P := ClientToScreen(Point(X, Y));
  P := AudioGroup.ScreenToClient(P);
  if PtInRect(AudioGroup.ClientRect, P) then
  begin
    for I := 0 to AudioCompositionList.Count - 1 do
    begin
      R := AudioCompositions[I].ClientRect;
      R.TopLeft := AudioCompositions[I].ClientToScreen(R.TopLeft);
      R.BottomRight := AudioCompositions[I].ClientToScreen(R.BottomRight);

      R.TopLeft := AudioGroup.ScreenToClient(R.TopLeft);
      R.BottomRight := AudioGroup.ScreenToClient(R.BottomRight);

      for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
      begin
        Track := AudioCompositions[I].Tracks[J];

        R.Left  := GetXPosFromFrameNumber(Track.InPoint);
        R.Right := GetXPosFromFrameNumber(Track.OutPoint);
        if InRange(P.X, R.Left, R.Right) and InRange(P.Y, R.Top, R.Bottom) then
        begin
          Result := Track;
          exit;
        end;
      end;
    end;
    exit;
  end;
{
  for I := 0 to Tracks.Count - 1 do
  begin
    Track := Tracks[I];
    InXPos  := TimeLine.GetXPosFromFrameNumber(Track.InPoint);
    OutXPos := TimeLine.GetXPosFromFrameNumber(Track.OutPoint);
    if InRange(X, InXPos, OutXPos) then
    begin
      Result := Track;
      exit;
    end;
  end;  }
end;

function TWMTimeLine.TrackInRect(ATrack: TTrack; ARect: TRect): Boolean;
var
  R: TRect;
  I, J: Integer;
begin
  Result := False;
  if ATrack = nil then exit;

  R := ATrack.DisplayRect;
  if ((InRange(ARect.Top, R.Top, R.Bottom) or InRange(ARect.Bottom, R.Top, R.Bottom)) and (InRange(ARect.Left, R.Left, R.Right) or InRange(ARect.Right, R.Left, R.Right) or
                                                                                           InRange(R.Left, ARect.Left, ARect.Right) or InRange(R.Right, ARect.Left, ARect.Right))) or
     ((InRange(R.Top, ARect.Top, ARect.Bottom) or InRange(R.Bottom, ARect.Top, ARect.Bottom)) and (InRange(ARect.Left, R.Left, R.Right) or InRange(ARect.Right, R.Left, R.Right) or
                                                                                                   InRange(R.Left, ARect.Left, ARect.Right) or InRange(R.Right, ARect.Left, ARect.Right))) then
    Result := True;
end;

procedure TWMTimeLine.TrackSeletedAll(Value: Boolean);
var
  I: Integer;
begin
  for I := 0 to VideoCompositionList.Count - 1 do
    VideoCompositions[I].TrackSeletedAll(Value);

  for I := 0 to AudioCompositionList.Count - 1 do
    AudioCompositions[I].TrackSeletedAll(Value);
end;

function TWMTimeLine.GetTransitionAt(X, Y: Integer): TTransition;
var
  P: TPoint;
  I, J: Integer;
  R: TRect;
  Track: TTrack;
begin
  Result := nil;

  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
//      if PtInRect(Track.DisplayRect, Point(X, Y)) then
      begin
        if (Track.TransitionHead <> nil) then
        begin
          R := Track.TransitionHead.DisplayRect;
          R.Left := R.Left + 5;
          if (PtInRect(R, Point(X, Y))) then
          begin
            Result := Track.TransitionHead;
            exit;
          end;
        end;

        if (Track.TransitionTail <> nil) then
        begin
          R := Track.TransitionTail.DisplayRect;
          R.Right := R.Right - 5;
          if (PtInRect(R, Point(X, Y))) then
          begin
            Result := Track.TransitionTail;
            exit;
          end;
        end;
      end;
    end;
  end;

  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
//      if PtInRect(Track.DisplayRect, Point(X, Y)) then
      begin
        if (Track.TransitionHead <> nil) then
        begin
          R := Track.TransitionHead.DisplayRect;
          R.Left := R.Left + 5;
          if (PtInRect(R, Point(X, Y))) then
          begin
            Result := Track.TransitionHead;
            exit;
          end;
        end;

        if (Track.TransitionTail <> nil) then
        begin
          R := Track.TransitionTail.DisplayRect;
          R.Right := R.Right - 5;
          if (PtInRect(R, Point(X, Y))) then
          begin
            Result := Track.TransitionTail;
            exit;
          end;
        end;
      end;
    end;
  end;
end;

procedure TWMTimeLine.TransitionSeletedAll(Value: Boolean);
var
  I: Integer;
begin
  for I := 0 to VideoCompositionList.Count - 1 do
    VideoCompositions[I].TransitionSeletedAll(Value);

  for I := 0 to AudioCompositionList.Count - 1 do
    AudioCompositions[I].TransitionSeletedAll(Value);
end;

procedure TWMTimeLine.ZoomToFit;
var
  I, J: Integer;
  Max: Integer;
begin
{  // 트랙 최대 Outpoint 압축
  Max := MaxOutPoint;
  if (Max <= 0) then Max := TimeZoneProperty.FFrameCount;

  TimeZoneProperty.FFrameCount := Max;  }

  // 전체 타임라인 압축
  with FTimeZoneProperty do
  begin
//    DrawPrev;
//    FFrameCount := 100;
    FrameGap := 7;
    FrameStep := 15;
    FrameSkip := Round((FrameCount) / (FAudioGroup.ClientWidth - 2) * FrameGap);

    if FrameSkip <= 1 then
    begin
      FrameGap := (FAudioGroup.ClientWidth - 2) div FrameCount;
      FrameSkip := 1;
    end
    else
    begin
      if ((FAudioGroup.ClientWidth - 2) < ((FrameCount div FrameSkip) * FrameGap)) then
      begin
        FrameGap := Trunc((FAudioGroup.ClientWidth - 2) / (FrameCount / FrameSkip));
      end
    end;

//    UpdateScrollRange;
//    FTimeZone.DrawTime;
//    FControl.VideoCompositions[0].DrawPanel;
//    FControl.AudioCompositions[0].DrawPanel;
//    DrawNext;

    VideoGroup.Repaint;
    AudioGroup.Repaint;
//    ViewAreaRepaint;
//    Invalidate;
//    FControl.UpdateScrollRange;
//    VideoCompositions[0].Paint;
//    AudioCompositions[0].Paint;
//    FTimeZone.Paint;
  end;
//  ShowMessage(IntToStr(GetFrameNumberFromXPos(ClientWidth - 1)));
end;

procedure TWMTimeLine.ViewSplitter;
var
  ScrollUnit: Integer;
  SplitPos, NewPos, DivPos: Integer;
begin
//  FRailInnered := True;
  with FAudioGroup, FTimeZoneProperty do
  begin
    SplitPos := Trunc(FFrameNumber / FrameSkip * FrameGap);
    if (FHorzScrollMax > 0) then //and not (InRange(SplitPos, FXScrollPos, FXScrollPos + ClientWidth - 4)) then
    begin
      ScrollUnit := FrameSkip * FrameGap;
      NewPos := SplitPos - (ClientWidth div 2);//(FFrameNumber div ScrollUnit) * ScrollUnit;
//      DivPos := ((NewPos div ClientWidth)) * ClientWidth;// + ((ClientWidth) div 2);
//      NewPos := NewPos - ((NewPos - DivPos) div 2);
//      NewPos := NewPos - (ScrollUnit div 2);
      if NewPos < FHorzScrollMin then NewPos := FHorzScrollMin;
      if NewPos > FHorzScrollMax then NewPos := FHorzScrollMax;
      SetScrollPos(Handle, SB_HORZ, NewPos, True);
      Perform(WM_HSCROLL, MakeLong(SB_THUMBPOSITION, NewPos), 0);
    end;
  end;
end;

procedure TWMTimeLine.ViewAreaRepaint;
begin
  FRailPainted := False;
  DrawLinePrev;
  DrawRailPrev;
  VideoGroupBar.Repaint;
  VideoGroup.Repaint;
  AudioGroupBar.Repaint;
  AudioGroup.Repaint;
  TimeZone.Repaint;
end;

procedure TWMTimeLine.ExternalDragTracksImport;
var
  I, J: Integer;
  TargetTrack, SubTrack, DragTrack: TTrack;
  Comp: TComposition;
begin
//  DrawRailPrev;
  // 드래그한 트랙 추가
  for I := 0 to FDragTrackList.Count - 1 do
  begin
    DragTrack := FDragTrackList[I];
    if (DragTrack.TrackType = ttVideo) and (SelectedVideoCompositionBar <> nil) then
      DragTrack.DragTargetComp := SelectedVideoCompositionBar.Composition
    else if (DragTrack.TrackType = ttAudio) and (SelectedAudioCompositionBar <> nil) then
      DragTrack.DragTargetComp := SelectedAudioCompositionBar.Composition;

    if (DragTrack.DragTargetComp <> nil) then
    begin
      // 드래그한 트랙에 원본 트랙이 존재할 경우 처리
      for J := DragTrack.DragTargetComp.Tracks.Count - 1  downto 0 do
      begin
        TargetTrack := DragTrack.DragTargetComp.Tracks[J];
        if (not (DragTrack.Selected) or not (TargetTrack.Selected)) and
           (TrackInRect(TargetTrack, DragTrack.DragRect)){ and
           (DragTrack.InPoint <> TargetTrack.InPoint) and
           (DragTrack.OutPoint <> TargetTrack.OutPoint)} then
        begin
          // 드래그 트랙 영역안에 있으면 트랙 삭제
          if (DragTrack.DragInPoint <= TargetTrack.InPoint) and
             (DragTrack.DragOutPoint >= TargetTrack.OutPoint) then
             TargetTrack.Free
          // 드래그 트랙이 트랙 영역안에 있으면 분리
          else if (DragTrack.DragInPoint > TargetTrack.InPoint) and
                  (DragTrack.DragOutPoint < TargetTrack.OutPoint) then
          begin
            SubTrack := DragTrack.DragTargetComp.Tracks.Add;
            SubTrack.Assign(TargetTrack);
            SubTrack.LinkedTrack := nil;

            TargetTrack.OutPoint := DragTrack.DragInPoint;
            TargetTrack.Duration := TargetTrack.OutPoint - TargetTrack.InPoint;
            SubTrack.InPoint  := DragTrack.DragOutPoint;
            SubTrack.Duration := SubTrack.OutPoint - SubTrack.InPoint;
          end
          else if (DragTrack.DragInPoint > TargetTrack.InPoint) and
                  (DragTrack.DragInPoint < TargetTrack.OutPoint) then
          begin
            TargetTrack.OutPoint := DragTrack.DragInPoint;
            TargetTrack.Duration := TargetTrack.OutPoint - TargetTrack.InPoint;
          end
          else if (DragTrack.DragOutPoint < TargetTrack.OutPoint) and
                  (DragTrack.DragOutPoint > TargetTrack.InPoint) then
          begin
            TargetTrack.InPoint := DragTrack.DragOutPoint;
            TargetTrack.Duration := TargetTrack.OutPoint - TargetTrack.InPoint;
          end;
        end;
      end;

      SubTrack := DragTrack.DragTargetComp.Tracks.Add;
      SubTrack.Assign(DragTrack);
      SubTrack.OrgInPoint       := DragTrack.OrgInPoint + (DragTrack.DragInPoint - DragTrack.InPoint);
      SubTrack.OrgOutPoint      := DragTrack.OrgOutPoint + (DragTrack.DragOutPoint - DragTrack.OutPoint);
      SubTrack.InPoint          := DragTrack.DragInPoint;
      SubTrack.OutPoint         := DragTrack.DragOutPoint;
      SubTrack.DragSourceComp   := DragTrack.DragTargetComp;
      SubTrack.DragTargetComp   := DragTrack.DragTargetComp;
      SubTrack.DragTargetIndex  := DragTrack.DragTargetComp.Index;

//  DrawRailPrev;
//      if (DragTrack.DragSourceComp <> nil) then DragTrack.DragSourceComp.Repaint;
//      DragTrack.DragTargetComp.Repaint;
//  DrawRailNext;
    end;
  end;

  for I := 0 to VideoCount - 1 do
  begin
    Comp := VideoCompositions[I];
    for J := 0 to Comp.Tracks.Count - 1 do
    begin
      SubTrack := Comp.Tracks[J];
      if not IsEqualGUID(SubTrack.LinkedTrackGUID, GUID_NULL) then SubTrack.LinkedTrack := FindTrackByGUID(SubTrack.LinkedTrackGUID);
    end;
  end;

  for I := 0 to AudioCount - 1 do
  begin
    Comp := AudioCompositions[I];
    for J := 0 to Comp.Tracks.Count - 1 do
    begin
      SubTrack := Comp.Tracks[J];
      if not IsEqualGUID(SubTrack.LinkedTrackGUID, GUID_NULL) then SubTrack.LinkedTrack := FindTrackByGUID(SubTrack.LinkedTrackGUID);
    end;
  end;

{  VideoGroup.Repaint;
  AudioGroup.Repaint; }
//  TimeZone.Repaint;
//  ViewAreaRepaint;
//  DrawRailNext;
  Invalidate;
//  if Assigned(FOnTrackDragDropEvent) then FOnTrackDragDropEvent(Self, Source, X, Y);

//  ShowCursor(False);
//  VideoGroup.Repaint;
//  AudioGroup.Repaint;
//  TimeZone.Repaint;


{  for I := SelectedTracks.Count - 1 downto 0 do
  begin
    Track := SelectedTracks[I];
    if Track.TrackType = ttVideo then
    begin
      for J := 0 to VideoCompositionList.Count - 1 to
        if Track = VideoCompositions[J].Tracks..
    ShowMessage(SelectedTracks[I].Composition.Name);
//    SelectedTracks[I].Composition;
  end;  }

//  SelectedTracks.Assign(DragTracks);

//  if FDragImage <> nil then ShowMessage('1');
end;

{ TTimeZoneProperty}

constructor TTimeZoneProperty.Create(ATimeLine: TWMTimeLine);
begin
  FTimeLine := ATimeLine;

  FHeight     := 32;
  FSaveHeightWorkArea := FHeight;
  FSaveHeightVisible := FHeight;
  FFrameCount := 180000;
  FFrameRate  := FrameRate29_97;
  FFrameStep  := 15;
  FFrameGap   := 7;
  FFrameSkip  := 30;

  FBarGap   := 14;
  FBarLarge := 20;
  FBarSmall := 10;
  FBarColor := clGray;

  FColor    := clSilver;
  FColorTo  := clGray;
  FFont     := TFont.Create;
  FFont.Assign(FTimeLine.Font);
  FFont.OnChange := FontChanged;

  FRailImage := TPicture.Create;

  FSnap := True;
end;

destructor TTimeZoneProperty.Destroy;
begin
  FFont.Free;
  FRailImage.Free;
  inherited;
end;

procedure TTimeZoneProperty.Assign(Source: TPersistent);
var
  TimeZoneProperty: TTimeZoneProperty;
begin
  if Source is TTimeZoneProperty then
  begin
    TimeZoneProperty := TTimeZoneProperty(Source);
    FHeight := TimeZoneProperty.Height;
    FFrameCount := TimeZoneProperty.FrameCount;
    FFrameRate := TimeZoneProperty.FrameRate;
    FFrameStep := TimeZoneProperty.FrameStep;
    FFrameGap := TimeZoneProperty.FrameGap;
    FFrameSkip := TimeZoneProperty.FrameSkip;
    FBarGap := TimeZoneProperty.BarGap;
    FBarLarge := TimeZoneProperty.BarLarge;
    FBarSmall := TimeZoneProperty.BarSmall;
    FBarColor := TimeZoneProperty.BarColor;
    FColor := TimeZoneProperty.Color;
    FFont.Assign(TimeZoneProperty.Font);
    FRailImage.Assign(TimeZoneProperty.RailImage);
    FSnap := TimeZoneProperty.Snap;
  end
  else inherited Assign(Source);
end;

procedure TTimeZoneProperty.SetHeight(Value: Integer);
begin
  if (FHeight <> Value) then
  begin
    FSaveHeightVisible := Value;
    if TimeLine.WorkAreaVisible then
    begin
      FSaveHeightWorkArea := FHeight;
      FHeight := Value;
      with TimeLine do Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
    end
    else
    begin
      FHeight := Value;
      TimeLine.ClientHeight := Value;
//      with TimeLine do Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, FHeight));
    end;
  end;
end;

procedure TTimeZoneProperty.SetFrameCount(Value: Integer);
begin
  if FFrameCount <> Value then
  begin
    TimeLine.DrawLinePrev;
    TimeLine.DrawRailPrev;

    FFrameCount := Value;
    TimeLine.UpdateScrollRange;
    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetFrameRate(Value: Double);
begin
  if FFrameRate <> Value then
  begin
    TimeLine.DrawLinePrev;
    TimeLine.DrawRailPrev;

    FFrameRate := Value;
    TimeLine.UpdateScrollRange;
    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetFrameStep(Value: Integer);
begin
  if FFrameStep <> Value then
  begin
    TimeLine.DrawLinePrev;
    TimeLine.DrawRailPrev;

    FFrameStep := Value;
    TimeLine.UpdateScrollRange;
    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetFrameGap(Value: Integer);
begin
  if FFrameGap <> Value then
  begin
    TimeLine.DrawLinePrev;
    TimeLine.DrawRailPrev;

    FFrameGap := Value;
    TimeLine.UpdateScrollRange;
    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetFrameSkip(Value: Integer);
begin
  if FFrameSkip <> Value then
  begin
    TimeLine.DrawLinePrev;
    TimeLine.DrawRailPrev;

    FFrameSkip := Value;
    TimeLine.UpdateScrollRange;
    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetBarGap(Value: Integer);
begin
  if FBarGap  <> Value then
  begin
//    FControl.DrawPrev;
    FBarGap  := Value;
//    FControl.TimeZone.DrawTime;
//    FControl.DrawNext;
    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetBarLarge(Value: Integer);
begin
  if FBarLarge  <> Value then
  begin
//    FControl.DrawPrev;
    FBarLarge  := Value;
//    FControl.TimeZone.DrawTime;
//    FControl.DrawNext;
    TimeLine.ViewAreaRepaint;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetBarSmall(Value: Integer);
begin
  if FBarSmall  <> Value then
  begin
//    FControl.DrawPrev;
    FBarSmall  := Value;
//    FControl.TimeZone.DrawTime;
//    FControl.DrawNext;
    TimeLine.ViewAreaRepaint;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetBarColor(Value: TColor);
begin
  if FBarColor <> Value then
  begin
//    FControl.DrawPrev;
    FBarColor := Value;
//    FControl.TimeZone.DrawTime;
//    FControl.DrawNext;
    TimeLine.ViewAreaRepaint;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    TimeLine.ViewAreaRepaint;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetColorTo(Value: TColor);
begin
  if FColorTo <> Value then
  begin
    FColorTo := Value;
    TimeLine.ViewAreaRepaint;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
end;

procedure TTimeZoneProperty.SetRailImage(Value: TPicture);
begin
//  DrawPrev;
  FRailImage.Assign(Value);
//  FControl.TimeZone.DrawTime;
//  DrawNext;
  TimeLine.ViewAreaRepaint;
//  TimeLine.Invalidate;
end;

procedure TTimeZoneProperty.SetSnap(Value: Boolean);
begin
  if FSnap <> Value then
  begin
    FSnap := Value;
    TimeLine.TimecodeBar.FSnapButton.Down := Value;
  end;
end;

procedure TTimeZoneProperty.SetVisible(Value: Boolean);
begin
  if FVisible <> Value then
  begin
    FVisible := Value;
    if Value then
    begin
      FHeight := FSaveHeightVisible;
    end
    else
    begin
      FHeight := 0;
    end;

    TimeLine.Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(TimeLine.ClientWidth, TimeLine.ClientHeight));
  end;
end;

procedure TTimeZoneProperty.FontChanged(Sender: TObject);
begin
  TimeLine.ViewAreaRepaint;
//  TimeLine.Invalidate;
end;

{ TCompositionBarProperty}

constructor TCompositionBarProperty.Create(ATimeLine: TWMTimeLine);
begin
  FTimeLine := ATimeLine;

  FMinWidth := 120;
  FMaxWidth := 240;

  FMinHeight := 48;
  FMaxHeight := 480;

  FWidth := 120;
  FSaveWidth := FWidth;
  FCaptionHeight := 20;

  FColor := $00D8E9EC;
  FSelectedColor := $00C2D2D4;
  FVisible := True;

  FFont := TFont.Create;
  FFont.Assign(FTimeLine.Font);
  FFont.OnChange := FontChanged;

  FTimecodeBarFont := TFont.Create;
  FTimecodeBarFont.Assign(FTimeLine.Font);
  FTimecodeBarFont.OnChange := TimecodeBarFontChanged;

  FLineHorzColor := $00828C8E;
  FLineVertColor := $00B9ADAD;
end;

destructor TCompositionBarProperty.Destroy;
begin
  FFont.Free;
  FTimecodeBarFont.Free;
  inherited;
end;

procedure TCompositionBarProperty.Assign(Source: TPersistent);
var
  CompositionBarProperty: TCompositionBarProperty;
begin
  if Source is TCompositionBarProperty then
  begin
    CompositionBarProperty := TCompositionBarProperty(Source);
    FMinWidth := CompositionBarProperty.MinWidth;
    FMaxWidth := CompositionBarProperty.MaxWidth;
    FMinHeight := CompositionBarProperty.MinHeight;
    FMaxHeight := CompositionBarProperty.MaxHeight;
    FWidth := CompositionBarProperty.Width;
    FColor := CompositionBarProperty.Color;
    FSelectedColor := CompositionBarProperty.SelectedColor;
    FVisible := CompositionBarProperty.Visible;
    FFont.Assign(CompositionBarProperty.Font);
    FTimecodeBarFont.Assign(CompositionBarProperty.TimecodeBarFont);
  end
  else inherited Assign(Source);
end;

procedure TCompositionBarProperty.SetMinWidth(Value: Integer);
begin
  if Value < 0 then exit;
  if FMinWidth <> Value then
  begin
    FMinWidth := Value;
  end;
end;

procedure TCompositionBarProperty.SetMaxWidth(Value: Integer);
begin
  if Value < 0 then exit;
  if FMaxWidth <> Value then
  begin
    FMaxWidth := Value;
  end;
end;

procedure TCompositionBarProperty.SetMinHeight(Value: Integer);
begin
  if Value < 0 then exit;
  if FMinHeight <> Value then
  begin
    FMinHeight := Value;
  end;
end;

procedure TCompositionBarProperty.SetMaxHeight(Value: Integer);
begin
  if Value < 0 then exit;
  if FMaxHeight <> Value then
  begin
    FMaxHeight := Value;
  end;
end; 

procedure TCompositionBarProperty.SetWidth(Value: Integer);
begin
  if Value < 0 then exit;
  if FWidth <> Value then
  begin
    if InRange(Value, MinWidth, MaxWidth) and FVisible then
    begin
      FWidth := Value;
      FSaveWidth := Value;
      TimeLine.Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(TimeLine.ClientWidth, TimeLine.ClientHeight));
    end;
  end;
end;

procedure TCompositionBarProperty.SetCaptionHeight(Value: Integer);
begin
  if FCaptionHeight <> Value then
  begin
    FCaptionHeight := Value;
    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TCompositionBarProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    TimeLine.Repaint;// ViewAreaRepaint;
  end;
end;

procedure TCompositionBarProperty.SetSelectedColor(Value: TColor);
begin
  if FSelectedColor <> Value then
  begin
    FSelectedColor := Value;
    TimeLine.Repaint;// ViewAreaRepaint;
  end;
end;

procedure TCompositionBarProperty.SetVisible(Value: Boolean);
begin
  if FVisible <> Value then
  begin
    FVisible := Value;
    if Value then
    begin
      FWidth := FSaveWidth;
    end
    else
    begin
      FWidth := 0;
    end;
      TimeLine.Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(TimeLine.ClientWidth, TimeLine.ClientHeight));
  end;
end;

procedure TCompositionBarProperty.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
end;

procedure TCompositionBarProperty.SetTimecodeBarFont(Value: TFont);
begin
  FTimecodeBarFont.Assign(Value);
end;

procedure TCompositionBarProperty.SetLineHorzColor(Value: TColor);
begin
  if FLineHorzColor <> Value then
  begin
    FLineHorzColor := Value;
    TimeLine.Repaint;
  end;
end;

procedure TCompositionBarProperty.SetLineVertColor(Value: TColor);
begin
  if FLineVertColor <> Value then
  begin
    FLineVertColor := Value;
    TimeLine.Repaint;
  end;
end;

procedure TCompositionBarProperty.FontChanged(Sender: TObject);
begin
  TimeLine.Repaint;
end;

procedure TCompositionBarProperty.TimecodeBarFontChanged(Sender: TObject);
begin
  TimeLine.TimecodeBar.FTimecodePanel.Font.Assign(TimecodeBarFont);
  TimeLine.TimecodeBar.FTimecodeEdit.Font.Assign(TimecodeBarFont);
end;

{ TZoomBarProperty}

constructor TZoomBarProperty.Create(ATimeLine: TWMTimeLine);
begin
  FTimeLine := ATimeLine;

  FMin := 0;
  FMax := 100;
  FPosition := 0;
end;

destructor TZoomBarProperty.Destroy;
begin
  inherited;
end;

procedure TZoomBarProperty.Assign(Source: TPersistent);
var
  ZoomBarProperty: TZoomBarProperty;
begin
  if Source is TCompositionBarProperty then
  begin
    ZoomBarProperty := TZoomBarProperty(Source);
    FMin := ZoomBarProperty.Min;
    FMax := ZoomBarProperty.Max;
    FPosition := ZoomBarProperty.Position;

    with TimeLine.ControlBar do
    begin
      ZoomBar.Min := FMin;
      ZoomBar.Max := FMax;
      ZoomBar.Position := FPosition;
    end;
  end
  else inherited Assign(Source);
end;

procedure TZoomBarProperty.SetMin(Value: Integer);
begin
  if Value < 0 then exit;
  if FMin <> Value then
  begin
    FMin := Value;
    with TimeLine.ControlBar do
      ZoomBar.Min := FMin;
  end;
end;

procedure TZoomBarProperty.SetMax(Value: Integer);
begin
  if Value < 0 then exit;
  if FMax <> Value then
  begin
    FMax := Value;
    with TimeLine.ControlBar do
      ZoomBar.Max := FMax;
  end;
end;

procedure TZoomBarProperty.SetPosition(Value: Integer);
begin
  if Value < 0 then exit;
  if FPosition <> Value then
  begin
    FPosition := Value;
    with TimeLine.ControlBar do
      ZoomBar.Position := FPosition;
  end;
end;

{ TTimeZone }

procedure TTimeZone.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  with Params do
  begin
//    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);
  end;
//  Params.ExStyle := Params.ExStyle or WS_EX_TRANSPARENT;
end; 

constructor TTimeZone.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
{  TControlStyle = set of (csAcceptsControls, csCaptureMouse,
    csDesignInteractive, csClickEvents, csFramed, csSetCaption, csOpaque,
    csDoubleClicks, csFixedWidth, csFixedHeight, csNoDesignVisible,
    csReplicatable, csNoStdEvents, csDisplayDragImage, csReflector,
    csActionClient, csMenuEvents, csNeedsBorderPaint, csParentBackground); }


  ControlStyle := ControlStyle + [csOpaque];
  FTimeLine := ATimeLine;
  Parent := ATimeLine;
  FClicked := False;

//  Height := AControl.TimeZoneProperty.Height;
//  Align := alTop;
//  inherited Create(AOwner);
//  FControl := AControl;

//  ControlStyle := [csOpaque];

//  ControlStyle := ControlStyle + [csNoStdEvents	];
//  DoubleBuffered := True;
end;

destructor TTimeZone.Destroy;
begin
  inherited Destroy;
end;

procedure TTimeZone.DrawTime;
var
  I: Integer;
  XPos: Integer;
  L, T, W, H: Integer;
  StartFrameNumber: Integer;
  SkipCount: Integer;
  DropFrameGap: Integer;
  TCStr: String;
  TCLeft, TCRight, TCWidth: Integer;

  R: TRect;
  Bitmap: TBitmap;

  function GetDropFrameGap(AFrame: Integer; AFrameRate: Double): Integer;
  var
    F, Minutes: Integer;
    HH, MI, SS, FF: Integer;
  begin
    Result := 0;
    F := AFrame;

    if (AFrameRate = FrameRate23_98) then
    begin
      HH := (F div 86400);
      F  := (F mod 86400);
      MI := (F div 1440);
      F  := (F mod 1440);// + (((MI - (MI div 10)) + (MI div 10) * 2));
      if (F >= 1440) then
      begin
        Inc(MI);
        Dec(F, 1440);
        if MI > 60 then
        begin
          Inc(HH);
          Dec(MI, 60);
        end;

//        if ((MI mod 5) <> 0) then F := F + 1
//        else if (MI <> 0) and ((MI mod 5) = 0) then F := F + 2;
      end;
      Minutes := (HH * 60) + MI;
      Result := (Minutes - (Minutes div 5)) + ((Minutes div 5) * 2) - (Minutes div 60);
    end
    else if (AFrameRate = FrameRate29_97) then
    begin
      HH := (F div 108000);
      F  := (F mod 108000);
      MI := (F div 1800);
      F  := (F mod 1800);// + (((MI - (MI div 10)) * 2));
      if (F >= 1800) then
      begin
        Inc(MI);
        Dec(F, 1800);
        if MI > 60 then
        begin
          Inc(HH);
          Dec(MI, 60);
        end;

//        if ((MI mod 10) <> 0) then F := F + 2;
      end;
      Minutes := (HH * 60) + MI;
      Result := (Minutes - (Minutes div 10)) * 2;
    end
    else if (AFrameRate = FrameRate59_94) then
    begin
      HH := (F div 216000);
      F  := (F mod 216000);
      MI := (F div 3600);
      F  := (F mod 3600);// + (((MI - (MI div 10)) * 4));
      if (F >= 3600) then
      begin
        Inc(MI);
        Dec(F, 3600);
        if MI > 60 then
        begin
          Inc(HH);
          Dec(MI, 60);
        end;

//        if ((MI mod 10) <> 0) then F := F + 4;
      end;
      Minutes := (HH * 60) + MI;
      Result := (Minutes - (Minutes div 10)) * 4;
    end;
  end;

begin
  inherited;
  if TimeLine.TimeZoneProperty.Height <= 0 then
    exit;

  Bitmap := TBitmap.Create;
  try
    Bitmap.Width := ClientWidth;
    Bitmap.Height := TimeLine.TimeZoneProperty.Height;
    with TimeLine.TimeZoneProperty, Bitmap do
    begin
      R := ClientRect;
      R.Bottom := TimeLine.TimeZoneProperty.Height - 1;
      if TimeLine.Enabled then
      begin
        Canvas.Brush.Color := Color;
        GradientFillRect(grVertical, Canvas, R, ColorTo, Color);
      end
      else
      begin
        Canvas.Brush.Color := clGray;
        GradientFillRect(grVertical, Canvas, R, clDkGray, clDkGray);
      end;

      if (TimeLine.MarkIn >= 0) and (TimeLine.MarkOut >= 0) and
         (TimeLine.MarkIn < TimeLine.MarkOut) then
      begin
        L := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkIn) - TimeLine.CompositionBarProperty.Width - 1;
        if L < 0 then L := -1;

        W := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkOut) - TimeLine.CompositionBarProperty.Width - L - 1;

        T := 0;
        H := TimeLine.TimeZoneProperty.Height;

        if (W > 0) and (H > 0) then
        begin
          TimeLine.DrawLinePrev;
          Canvas.Brush.Color := $0069605C;
          Canvas.FillRect(Rect(L, T, L + W, T + H));
        end;
      end;

      Canvas.Pen.Color := BarColor;

      Canvas.Font.Assign(TimeLine.TimeZoneProperty.Font);
      if not TimeLine.Enabled then Canvas.Font.Color := clSilver;

      XPos := 0;
      I := TimeLine.GetFrameNumberFromXPos(TimeLine.CompositionBarProperty.Width + 1);

      SetBkMode(Canvas.Handle, Windows.TransParent);
//      SetBkColor(Canvas.Handle, TransParent);

      I := ((I div (FrameSkip * FrameStep)) - 1) * (FrameSkip * FrameStep);
      StartFrameNumber := I;
      SkipCount := 0;
      DropFrameGap := 0;
      TCLeft  := 0;
      TCRight := 0;
      while True do //(XPos <= ClientWidth - 1) do
      begin
        XPos := Trunc(I * (FrameGap / FrameSkip)) - TimeLine.FAudioGroup.FHorzScrollPos;//// (I / FrameSkip) * FrameGap - FControl.FAudioGroup.FHorzScrollPos + 1;

//        DropFrameGap := GetDropFrameGap(I - 1, FrameRate);
        DropFrameGap := GetDropFrameGap(I - 1 + DropFrameGap, FrameRate);
//        if (FrameSkip > FrameRate) then
        begin
          if (DropFrameGap > 0) then
            I := StartFrameNumber + FrameSkip * SkipCount - DropFrameGap
          else I := I;
        end;

          TCStr := FrameToTimeCode(I + 1, FrameRate);
          if TCStr = '01:00:56:00' then
            TCStr := '01:00:56:00';
          if TCStr = '00:11:00:02' then
            TCStr := '00:11:00:02';
        if ((I + DropFrameGap) mod (FrameSkip * FrameStep) = 0) then
        begin
          TCStr := FrameToTimeCode(I + 1, FrameRate);


          TCWidth := Canvas.TextWidth(TCStr);
          TCLeft  := XPos - (TCWidth div 2) + 1;
          if (TCRight = 0) or (TCRight < TCLeft) then
          begin
            Canvas.TextOut(TCLeft, 2, TCStr);
            Canvas.MoveTo(XPos, BarGap);
            Canvas.LineTo(XPos, BarGap + BarLarge);
            TCRight := TCLeft + TCWidth;
          end
          else
          begin
            Canvas.MoveTo(XPos, BarGap + BarLarge - BarSmall);
            Canvas.LineTo(XPos, BarGap + BarLarge);
          end;

          if (XPos > ClientWidth - 1) then break;
        end
        else //if ((I + DropFrameGap) mod FrameSkip) = 0 then
        begin
          Canvas.MoveTo(XPos, BarGap + BarLarge - BarSmall);
          Canvas.LineTo(XPos, BarGap + BarLarge);
        end;
        Inc(I, FrameSkip);
        Inc(SkipCount);
      end;

      Canvas.Pen.Color := $00828C8E;
      Canvas.MoveTo(R.Right - 1, R.Top);
      Canvas.LineTo(R.Right - 1, R.Bottom);
      Canvas.MoveTo(R.Left, R.Bottom - 1);
      Canvas.LineTo(R.Right - 1, R.Bottom - 1);

      if (TimeLine.MarkIn >= 0) and (TimeLine.MarkOut >= 0) and
         (TimeLine.MarkIn < TimeLine.MarkOut) then
      begin
        if (W > 0) and (H > 0) then
        begin
          Canvas.Pen.Color := clBlack;
          if L >= 0 then
          begin
            Canvas.MoveTo(L, T);
            Canvas.LineTo(L, T + H - 2);
          end;
          if L + W < ClientWidth - 1 then
          begin
            Canvas.MoveTo(L + W, T);
            Canvas.LineTo(L + W, T + H - 2);
          end;
        end;
      end;
      TimeLine.DrawLinePrev;
    end;

    DrawVideoTrackOutput(Bitmap.Canvas);
    BitBlt(Canvas.Handle, 0, 0, Bitmap.Width, Bitmap.Height, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
  finally
    Bitmap.Free;
  end;
end;

//procedure TTimeZone.DrawTime;
//var
//  I, J: Integer;
//  iLine, iStep, iPos, iLength: Integer;
//  TC: String;
//  P: TPoint;
//  L, T, W, H, F: Integer;
//  TCWidth: Integer;
//  TCRight: Integer;
//
//  R: TRect;
//  Bitmap, B: TBitmap;
//  BlendFunction: TBlendFunction;
//  Track: TTrack;
////  F: Integer;
//  HH, MI, SS, FF: Integer;
//  Gap: Integer;
//begin
//  inherited;
//
//  if TimeLine.TimeZoneProperty.Height <= 0 then
//    exit;
//
////  FHorzScrollPos
//
//  Bitmap := TBitmap.Create;
//  Bitmap.Width := ClientWidth;// - TimeLine.CompositionBarProperty.Width;// - FVertScrollWidth;
//  Bitmap.Height := TimeLine.TimeZoneProperty.Height;//Width ClientHeight;
//  with TimeLine.TimeZoneProperty, Bitmap do
//  begin
//{  R := ClientRect;
//  R.Right  := R.Right - FVertScrollWidth;
//  R.Bottom := R.Bottom - FHorzScrollHeight;
//  Canvas.Brush.Color := $00797979;
////  Canvas.FrameRect(R); }
//
//  R := ClientRect;
//  R.Bottom := TimeLine.TimeZoneProperty.Height - 1;
////  R.Bottom := Height;
////  R.Right := Width;// - FVertScrollWidth;
////  InflateRect(R, -1, -1);
////  R.Left := ClientRect.Left;
//  if TimeLine.Enabled then
//  begin
//    Canvas.Brush.Color := Color;
////    Canvas.FillRect(R);
////    GradientFillRect(grVertical, Canvas, Rect(R.Left, R.Top, R.Right, 10), Color, $00C3C3C3);
//    GradientFillRect(grVertical, Canvas, R, ColorTo, Color);
//  end
//  else
//  begin
//    Canvas.Brush.Color := clGray;
//    GradientFillRect(grVertical, Canvas, R, clDkGray, clDkGray);
//  end;
//
//  if (TimeLine.MarkIn >= 0) and (TimeLine.MarkOut >= 0) and
//     (TimeLine.MarkIn < TimeLine.MarkOut) then
//  begin
//  L := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkIn) - TimeLine.CompositionBarProperty.Width - 1;
//  if L < 0 then L := -1;
//  W := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkOut) - TimeLine.CompositionBarProperty.Width - L - 1;
////  if W > ClientWidth - FVertScrollWidth then W := ClientWidth - FVertScrollWidth;
//  T := 0;
//  H := TimeLine.TimeZoneProperty.Height;
//
//  if (W > 0) and (H > 0) then
//  begin
//    TimeLine.DrawLinePrev;
//
//
//{  B := TBitmap.Create;
//  B.Width := W;
//  B.Height := H;
//  B.Canvas.Brush.Color := clNavy;
//  B.Canvas.FillRect(Rect(0, 0, W, H));
//          with BlendFunction do
//          begin
//    BlendOp := AC_SRC_OVER;
//    BlendFlags := 0;
//    AlphaFormat := AC_SRC_OVER;
////    SourceConstantAlpha := $3A;
//    SourceConstantAlpha := 25;
//
//          end;
////  BitBlt(Bitmap, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCINVERT);
//          Alphablend(Canvas.Handle, L, T, W, H,
//                     B.Canvas.Handle, 0, 0, B.Width, B.Height, BlendFunction);
//  B.Free;  }
//  Canvas.Brush.Color := $0069605C;
//  Canvas.FillRect(Rect(L, T, L + W, T + H));
//  end;
////  Canvas.FrameRect(Rect(L, T, L + W, T + H));
////  FMarkCanvas.
////  AlphaBlend()
//end;
//{  FControl.FMarkIn := 0;
//  FControl.FMarkOut := 100;
//  L := FControl.GetXPosFromFrameNumber(FControl.FMarkIn);
//  if L < 0 then L := 0;
//  W := FControl.GetXPosFromFrameNumber(FControl.FMarkOut) - L;
//  T := 0;
//  H := ClientHeight; }
//
////    Canvas.Brush.Color := $00BBAEA9;
////  Canvas.FillRect(Rect(L, T, W, H));
//
//    Canvas.Pen.Color := BarColor;
//
//    Canvas.Font.Assign(TimeLine.TimeZoneProperty.Font);
//    if not TimeLine.Enabled then Canvas.Font.Color := clSilver;
//
//    iPos := 0;//TimeLine.CompositionBarProperty.Width;
//    I := TimeLine.GetFrameNumberFromXPos(TimeLine.CompositionBarProperty.Width + 1);
//
////    FScrollMax := (FFrameCount div FFrameSkip) * FFrameGap;
////    SetScrollRange(Handle, SB_HORZ, FScrollMin, FScrollMax, True);
//
//
//Gap := 0;
//L := 0;
//TCRight := 0;
//    while (iPos <= ClientWidth - 1) do
//  //  for I := 0 to FFrameCount - 1 do
//    begin
//    if I = 1800 then
//      I := 1800;
//      iPos := Trunc(I * (FrameGap / FrameSkip)) - TimeLine.FAudioGroup.FHorzScrollPos;//// (I / FrameSkip) * FrameGap - FControl.FAudioGroup.FHorzScrollPos + 1;
//
//      if (FrameRate = FrameRate29_97) then
//      begin
//        F := I - 1;
//        HH := (F div 107892);
//        F  := (F mod 107892);
//        MI := (F div 1800);
//        F  := (F mod 1800) + (((MI - (MI div 10)) * 2));
//        if (F >= 1800) then
//        begin
//          Inc(MI);
//          Dec(F, 1800);
//          if MI > 60 then
//          begin
//            Inc(HH);
//            Dec(MI, 60);
//          end;
//
//          if ((MI mod 10) <> 0) then F := F + 2;
//        end;
//        MI := (HH * 60) + MI;
//        Gap := (MI - (MI div 10)) * 2;
//
//{        F := Trunc(FrameToSampleTime(I) / 60);
//        Gap := (F - (F div 10)) * 2;
//
//        TC := FrameToTimeCode(I + 1, FrameRate);
//        HH := StrToIntDef(Copy(TC, 1, 2), 0);
//        MI := StrToIntDef(Copy(TC, 4, 2), 0);
//        SS := StrToIntDef(Copy(TC, 7, 2), 0);
//        FF := StrToIntDef(Copy(TC, 10, 2), 0); }
//      end
//      else F := -1;
//
//      if I = 11239 then
//        I := 11239;
//      if I = 11238 then
//        I := 11238;
////      if {(I = FrameCount) or} (((I div FrameSkip) mod FrameStep) = 0) then
//      if //{(I = FrameCount) or} (((MI mod 10) > 0) and (SS = 0) and (FF = 2) and ((I - Gap) mod (FrameSkip * FrameStep) = 0) {(((FrameSkip * FrameStep) mod 60) = 0)}) or //(((MI mod 10) = 0) and (SS = 0) and (FF = 0)) or
//      ((I + Gap) mod (FrameSkip * FrameStep) = 0) then
//      begin
//        TC := FrameToTimeCode(I + 1, FrameRate);
//
//        SetBkMode(Canvas.Handle, Windows.TransParent);
////        SetBkColor(Canvas.Handle, TransParent);
//        TCWidth := Canvas.TextWidth(TC);
//        L := iPos - (TCWidth div 2) + 1;
//        if (TCRight = 0) or (TCRight < L) then
//        begin
//        Canvas.TextOut(iPos - Canvas.TextWidth(TC) div 2 + 1, 2, TC);
//        Canvas.MoveTo(iPos, BarGap);
//        Canvas.LineTo(iPos, BarGap + BarLarge);
//        TCRight := L + TCWidth;
//        end
//        else
//        begin
//          Canvas.MoveTo(iPos, BarGap + BarLarge - BarSmall);
//          Canvas.LineTo(iPos, BarGap + BarLarge);
//        end;
//      end
//      else if ((I + Gap) mod FrameSkip) = 0 then
//      begin
//        Canvas.MoveTo(iPos, BarGap + BarLarge - BarSmall);
//        Canvas.LineTo(iPos, BarGap + BarLarge);
//      end;
//      Inc(I);
//    end;
//
////    iPos := 0;
////    iPos := FControl.GetXPosFromFrameNumber(FControl.FrameNumber);
////    Canvas.Draw(iPos - (FRailImage.Width div 2), Height - FRailImage.Height, FRailImage.Graphic);
////    StretchBlt(FControl.FRailDC, iPos - (FRailImage.Height div 2), Height - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCCOPY);
//
////  R := ClientRect;
//  Canvas.Pen.Color := $00828C8E;
////  Canvas.MoveTo(R.Left, R.Top);
////  Canvas.LineTo(R.Right, R.Top);
//  Canvas.MoveTo(R.Right - 1, R.Top);
//  Canvas.LineTo(R.Right - 1, R.Bottom);
//  Canvas.MoveTo(R.Left, R.Bottom - 1);
//  Canvas.LineTo(R.Right - 1, R.Bottom - 1);
////  InflateRect(R, 1, 1);
////    Canvas.Brush.Color := $00797979;
////  Canvas.FrameRect(R);
//
//
//  if (TimeLine.MarkIn >= 0) and (TimeLine.MarkOut >= 0) and
//     (TimeLine.MarkIn < TimeLine.MarkOut) then
//  begin
//  if (W > 0) and (H > 0) then
//  begin
//  Canvas.Pen.Color := clBlack;
//  if L >= 0 then
//  begin
//    Canvas.MoveTo(L, T);
//    Canvas.LineTo(L, T + H - 2);
//  end;
//  if L + W < ClientWidth - 1 then
//  begin
//    Canvas.MoveTo(L + W, T);
//    Canvas.LineTo(L + W, T + H - 2);
//  end;
//  end;
//  end;
//  TimeLine.DrawLinePrev;
//
//{    // Track position draw
//    Canvas.Brush.Color := clRed;
//    R := Rect(0, TimeLine.TimeZoneProperty.Height - 3, 0, TimeLine.TimeZoneProperty.Height - 1);
//    with TimeLine do
//    begin
//      for I := 0 to VideoCompositionList.Count - 1 do
//      begin
//        for J := 0 to VideoCompositions3[I].Tracks.Count - 1 do
//        begin
//          Track := VideoCompositions[I].Tracks[J];
//          R.Left := Track.DisplayRect.Left - CompositionBarProperty.Width - 1;
//          R.Right := Track.DisplayRect.Right - CompositionBarProperty.Width;
//          Bitmap.Canvas.FillRect(R);
//        end;
//      end;
//
//{      for I := 0 to AudioCompositionList.Count - 1 do
//      begin
//        for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
//        begin
//          Track := AudioCompositions[I].Tracks[J];
//          R.Left := Track.DisplayRect.Left - CompositionBarProperty.Width;
//          R.Right := Track.DisplayRect.Right - CompositionBarProperty.Width + 1;
//          Bitmap.Canvas.FillRect(R);
//        end;
//      end; }
////    end;
//  end;
//
////  Canvas.Draw(TimeLine.CompositionBarProperty.Width, 0, Bitmap);
////  Canvas.Draw(0, 0, Bitmap);
//  DrawVideoTrackOutput(Bitmap.Canvas);
//  BitBlt(Canvas.Handle, 0, 0, Bitmap.Width, Bitmap.Height, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
//  Bitmap.Free;
//
//{  R := ClientRect;
//  R.Left := 1;
//  R.Top := TimeLine.FVideoGroup.Top + TimeLine.FVideoGroup.Height;
//  R.Bottom := TimeLine.FAudioGroup.Top;
//  Canvas.Brush.Color := $00797979;//$0097A3A5;
//  Canvas.FillRect(R); }
//end;

procedure TTimeZone.DrawVideoTrackOutput(ACanvas: TCanvas);
var
  R: TRect;
  I, J: Integer;
  Track: TTrack;
begin
  // Track position draw
  ACanvas.Brush.Color := clRed;
  R := Rect(0, TimeLine.TimeZoneProperty.Height - 3, 0, TimeLine.TimeZoneProperty.Height - 1);
  with TimeLine do
  begin
    for I := 0 to VideoCompositionList.Count - 1 do
    begin
      if (VideoCompositions[I].CompositionBar <> nil) and not (VideoCompositions[I].CompositionBar.TrackOutput) then Continue;
      for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
      begin
        Track := VideoCompositions[I].Tracks[J];
        R.Left := Track.DisplayRect.Left - CompositionBarProperty.Width - 1;
        R.Right := Track.DisplayRect.Right - CompositionBarProperty.Width;
        ACanvas.FillRect(R);
      end;
    end;
  end;
end;

procedure TTimeZone.DrawRail;
var
  P: TPoint;
  XPos: Integer;
  RailWidth: Integer;
  MaskDC: HDC;
  SaveHandle: THandle;
begin
  with TimeLine do
  begin
//    if FRailDrawed then exit;
    if FRailDC = 0 then exit;
    if FRailBitmap = nil then exit;
    if FRailLineBitmap = nil then exit;

    FRailRect := Rect(-1, -1, -1, -1);
    FRailLineRect := Rect(-1, -1, -1, -1);
    P.Y := TimeZoneProperty.Height;
    P.X := GetXPosFromFrameNumber(FrameNumber);

    if P.X < FCompositionBarProperty.Width + 1 then exit;
    if P.X > ClientWidth - FVertScrollWidth - 1 then exit;

    XPos := P.X;
    RailWidth := TimeZoneProperty.RailImage.Width;
    if ((XPos - (RailWidth div 2)) < CompositionBarProperty.Width + 1) then
    begin
      RailWidth := RailWidth - (CompositionBarProperty.Width - (P.X - (RailWidth div 2)) + 1);
      XPos := CompositionBarProperty.Width + 1;
    end
    else XPos := XPos - (RailWidth div 2);

    with TimeZoneProperty do
    begin
      if not FRailPainted then
      begin
        FRailBitmap.Width := RailWidth;
        FRailBitmap.Height := RailImage.Height;
        BitBlt(FRailBitmap.Canvas.Handle, 0, 0, RailWidth, RailImage.Height, Canvas.Handle, XPos, P.Y - RailImage.Height, SRCCOPY);

        if (ClientHeight - P.Y - FHorzScrollHeight - 1 >= 0) then
        begin
          FRailLineBitmap.Width := 1;
          FRailLineBitmap.Height := ClientHeight - P.Y - 1;
          BitBlt(FRailLineBitmap.Canvas.Handle, 0, 0, 1, ClientHeight - P.Y - FHorzScrollHeight - 1, Canvas.Handle, P.X, P.Y, SRCCOPY);
        end;

        FRailPainted := True;
      end;

      SaveHandle := 0;
      MaskDC := 0;
      try
        MaskDC := CreateCompatibleDC(0);
        SaveHandle := SelectObject(MaskDC, RailImage.Bitmap.MaskHandle);
        FRailRect := Rect(XPos, P.Y - RailImage.Height, XPos + RailWidth, P.Y);
        TransparentStretchBlt(FRailDC, XPos, P.Y - RailImage.Height, RailWidth, RailImage.Height, RailImage.Bitmap.Canvas.Handle, RailImage.Width - RailWidth, 0, RailWidth, RailImage.Height, MaskDC, RailImage.Width - RailWidth, 0);
      finally
        if SaveHandle <> 0 then SelectObject(MaskDC, SaveHandle);
        if MaskDC <> 0 then DeleteDC(MaskDC);
      end;

      FRailLineRect := Rect(P.X - 5, P.Y, P.X + 5, ClientHeight - FHorzScrollHeight - 1);
      if FRailLineRect.Left < FCompositionBarProperty.Width then FRailLineRect.Left := FCompositionBarProperty.Width;
      if FRailLineRect.Right > ClientWidth - 1 then FRailLineRect.Right := ClientWidth - 1;
      if ClientHeight - P.Y - FHorzScrollHeight - 1 >= 0 then
        with P do PatBlt(FRailDC, X, Y, 1, ClientHeight - P.Y - FHorzScrollHeight - 1, PATCOPY);
    end;
//    FRailDrawed := True;
  end;
end;

procedure TTimeZone.Paint;
var
  I: Integer;
  iLine, iStep, iPos, iLength: Integer;
  TC: String;
  P: TPoint;
  F, NewRailXPos: Integer;
  R: TRect;

begin
//    GetParentForm(Self).Caption := 'Paint';
  inherited;
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('Paint');
  R := ClientRect;
//  InflateRect(R, -1, -1);
//  Canvas.Brush.Color := $00D8E9EC;
//  Canvas.FillRect(R);

//  R.Right  := TimeLine.CompositionBarProperty.Width + 1;
//  Canvas.Brush.Color := $00828C8E;
//  Canvas.FrameRect(R);
{  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Left, R.Top);
  Canvas.LineTo(R.Right, R.Top);
  Canvas.MoveTo(R.Right, R.Top);
  Canvas.LineTo(R.Right, R.Bottom);
  Canvas.MoveTo(R.Left, R.Bottom);
  Canvas.LineTo(R.Right, R.Bottom); }

{    Canvas.Pen.Color := $00828C8E;
    Canvas.MoveTo(R.Left, R.Top);
    Canvas.LineTo(R.Right, R.Top);
    Canvas.MoveTo(R.Left, R.Bottom - 1);
    Canvas.LineTo(R.Right, R.Bottom - 1);

    // Panel Fill Rect
    InflateRect(R, 0, -1);
    Canvas.Brush.Color := $00C2D2D4; }

//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('Paint');
//  FControl.FRailDrawPossible := False;

//  FHorzScrollPos
           DrawTime;
//if TimeLine.FDragSelecting then TimeLine.DrawDragSelectRect;
{      R := Canvas.ClipRect;
  P.X := FControl.GetXPosFromFrameNumber(FControl.FrameNumber);
  if InRange(P.X - FControl.TimeZoneProperty.RailImage.width div 2, R.Left, R.Right) or
     InRange(P.X + FControl.TimeZoneProperty.RailImage.width div 2, R.Left, R.Right) then
    begin
      FControl.FRailPainted := False;
    end
    else FControl.FRailPainted := True; }
//      if TimeLine.FClickActivated then TimeLine.DrawRailPrev;
{      if not TimeLine.FClickActivated then
      TimeLine.DrawRailPrev;
      if not TimeLine.FClickActivated then
      TimeLine.DrawRailNext; }
//      if not (TimeLine.FClickActivated) and not (TimeLine.FRailInnered) then
//      TimeLine.DrawRailPrev;

//      DrawRail;
//      if not TimeLine.FRailInnered and TimeLine.FDrawCompleted then TimeLine.DrawLineNext;


{  GetCursorPos(P);
  P := ScreenToClient(P);

  if InRange(P.Y, ClientRect.Top, FControl.TimeZoneProperty.Height - 1) then
  begin
    with FControl.TimeZoneProperty do
    begin
      NewRailXPos := FControl.GetXPosFromFrameNumber(FControl.GetFrameNumberFromXPos(P.X));
    end;
  end
  else NewRailXPos := P.X;

//  if FControl.FRailXPos <> NewRailXPos then
  begin
      if FControl.FRailXPos > 0 then
        FControl.DrawLinePrev;
  FControl.FRailXPos := NewRailXPos;
      FControl.DrawLineNext;
  end; }
//            FControl.DrawLineNext;
  TimeLine.FDrawCompleted := True;
if TimeLine.FActivated then TimeLine.FInActivated := True;
              TimeLine.FTimeZonePainted := True;
//if not FClicked then TimeLine.DrawLineNext;
end;

function TTimeZone.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
  Result.Bottom := TimeLine.TimeZoneProperty.Height - 1;
end;

procedure TTimeZone.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  I: Integer;
  R: TRect;
  P: TPoint;
  F: Integer;
begin
//  if GetParentForm(Self).Active then GetParentForm(Self).Caption := 'Active'
//  else GetParentForm(Self).Caption := 'Not Active';
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseDown1 ');
  inherited MouseDown(Button, Shift, X, Y);
      R := Canvas.ClipRect;
//    if not FControl.FRailDrawPossible then  exit;
  if (Button = mbLeft) and (TimeLine.FrameSelectEnabled) then
  begin
    FClicked := True;
    TimeLine.FClicked := True;
    TimeLine.SetFocus;
    TimeLine.FRailInnered := True;

    TimeLine.DrawLinePrev;
//    if TimeLine.FRailPainted then
    TimeLine.DrawRailPrev;

{    F := TimeLine.GetFrameNumberFromXPos(X + TimeLine.CompositionBarProperty.Width + 1);
    if (F > TimeLine.ViewMaxFrameNumber) then TimeLine.ViewSplitter;  }

    TimeLine.FFrameNumber := TimeLine.GetFrameNumberFromXPos(X + TimeLine.CompositionBarProperty.Width + 1);
    TimeLine.TimecodeBar.FrameNumber := FTimeLine.FrameNumber;
    if (TimeLine.FFrameNumber < TimeLine.ViewMinFrameNumber) or
       (TimeLine.FFrameNumber > TimeLine.ViewMaxFrameNumber) then
    begin
      TimeLine.ViewSplitter;
      TimeLine.FViewSplitter := True;
    end;

//              TForm1(GetParentForm(Self)).Memo1.Lines.Add(Format('MouseDown Frame : %d', [FControl.FrameNumber]));
//    Paint;
{    if TimeLine.FTimeZonePainted then
    begin
    if TimeLine.FInActivated then
    TimeLine.DrawRailNext
    else TimeLine.FRailPainted := False;
    end
    else }TimeLine.DrawRailNext;
//    FControl.DrawLine;
//  AllocateLineDC;
//      DrawLine;
    if Assigned(TimeLine.FOnFrameNumberSelectedEvent) then
    begin
      TimeLine.FOnFrameNumberSelectedEvent(TimeLine, TimeLine.FFrameNumber);
    end;
  end;

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TTimeZone.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewRailXPos: Integer;
  F: Integer;
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
//    if not FControl.FRailDrawPossible then  exit;

  with TimeLine do
  begin
//  if FRailInnered and not (ssLeft in Shift) then
//  begin
//    DrawLineNext;
//    FRailInnered := False;
//  end;
//
//    if (ssLeft in Shift) and (FrameSelectEnabled) and (FRailInnered) then
//    begin
////  if InRange(X, 1, FAudioGroup.ClientWidth - 1) then
////  begin
////              GetParentForm(Self).Caption := 'Move';
////    if Assigned(FHorzScrollThread) then FHorzScrollThread.Resume;
//
//        if X < 1 then
//          F := ViewMinFrameNumber//GetFrameNumberFromXPos(CompositionBarProperty.Width + 1)
//        else if X > Self.ClientWidth - 1 then
//          F := ViewMaxFrameNumber//GetFrameNumberFromXPos(Self.ClientWidth + CompositionBarProperty.Width)
//        else F := GetFrameNumberFromXPos(X + CompositionBarProperty.Width + 1);
////      TimeLine.FFrameNumber := TimeLine.GetFrameNumberFromXPos(X);
////      RePaint;
//    if TimeLine.FrameNumber <> F then
//    begin
//      {if TimeLine.FRailDrawPossible then }TimeLine.DrawRailPrev;
//      TimeLine.FFrameNumber := F;
//      TimecodeBar.FrameNumber := TimeLine.FFrameNumber;
//      {if TimeLine.FRailDrawPossible then }TimeLine.DrawRailNext;
//    TimeLine.FRailDrawPossible := True;
//
//    if Assigned(TimeLine.FOnFrameNumberSelectedEvent) then
//    begin
//      TimeLine.FOnFrameNumberSelectedEvent(TimeLine, TimeLine.FFrameNumber);
//    end;
//    end;
//        if X < 1 then
//          F := ViewMinFrameNumber//GetFrameNumberFromXPos(CompositionBarProperty.Width + 1)
//        else if X > Self.ClientWidth then
//          F := ViewMaxFrameNumber//GetFrameNumberFromXPos(Self.ClientWidth + CompositionBarProperty.Width)
//        else F := GetFrameNumberFromXPos(X + CompositionBarProperty.Width + 1);
//    FRailXPos := NewRailXPos;
////  end{
////  else ShowMessage('1')};
//    end
{    else }if not (ssLeft in Shift) then
    begin
//    Screen.Cursor := crDefault;
//    if FDrawCompleted then
    begin
    F := GetFrameNumberFromXPos(X + CompositionBarProperty.Width + 1);
    with TimeZoneProperty do
    begin
        if X < 0 then
          NewRailXPos := GetFrameNumberFromXPos(CompositionBarProperty.Width + 1)
        else if X >= Self.ClientWidth then
          NewRailXPos := GetFrameNumberFromXPos(Self.ClientWidth + CompositionBarProperty.Width)
        else NewRailXPos := GetXPosFromFrameNumber(F);
    end;
    if FRailXPos <> NewRailXPos then
    begin
    DrawLinePrev;

    FRailXPos := NewRailXPos;
//    GetParentForm(Self).Caption := IntToStr(F);
//      if InRange(X, 0, ClientWidth - 1) then
    begin
     DrawLineNext;
     end;
//    DrawLine;
    end;
    end;
    end;
  end;
//  ReleaseLineDC;

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseMove(Shift, P.X, P.Y);
//  exit;

end;

procedure TTimeZone.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseUp(Button, Shift, P.X, P.Y);
  exit;

  if Button = mbLeft then
//  if Assigned(FControl) then
  begin
    if TimeLine.FRailInnered then
      if InRange(X, 0, ClientWidth - 1) then
    TimeLine.DrawLineNext;
//    UpdateControlSize;
//    StopSizing;
//    ReleaseLineDC;
    TimeLine.FRailInnered := False;
    TimeLine.FClicked := False;
//    if Assigned(TimeLine.FHorzScrollThread) then TimeLine.FHorzScrollThread.Suspend;
    FClicked := False;
  end;
end;

procedure TTimeZone.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  R: TRect;
begin
//  TForm1(GetParentForm(Self)).Memo1.Lines.Add('WM_ERASEBKGND');
{Canvas.Brush.Color := $00797979;
  R := ClientRect;
    R.Left := Width - FVertScrollWidth;

    FillRect(Message.DC, R, Canvas.Brush.Handle);  }
    exit;
Canvas.Brush.Color := $00797979;
  R := ClientRect;
    R.Top := TimeLine.FVideoGroup.Top + TimeLine.FVideoGroup.Height;
    R.Bottom := TimeLine.FAudioGroup.Top;

    FillRect(Message.DC, R, Canvas.Brush.Handle);

    Message.Result := 0;

//    FControl.FDrawCompleted := True;
    exit;

  begin
    DC := GetDC(0);
    MemBitmap := CreateCompatibleBitmap(DC, ClientRect.Right, ClientRect.Bottom);
    ReleaseDC(0, DC);
    MemDC := CreateCompatibleDC(0);
    OldBitmap := SelectObject(MemDC, MemBitmap);
    try
      DC := BeginPaint(Handle, PS);
//      Perform(WM_ERASEBKGND, MemDC, MemDC);
//      Message.DC := MemDC;
//      WMPaint(Message);
//      Message.DC := 0;
      BitBlt(DC, 0, 0, ClientRect.Right, ClientRect.Bottom, MemDC, 0, 0, SRCCOPY);
      EndPaint(Handle, PS);
    finally
      SelectObject(MemDC, OldBitmap);
      DeleteDC(MemDC);
      DeleteObject(MemBitmap);
    end;
  end;
end;

procedure TTimeZone.WMPaint(var Message: TWMPaint);
begin
  inherited;
  if not TimeLine.FRailInnered then
  begin
    TimeLine.DrawLineNext;
  end;
  TimeLine.DrawRailNext;
end;

{ TRailControl }

constructor TRailControl.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;

  FFrameNumber := 0;

//  Canvas.Brush.Style := bsClear;

//  ParentColor := True;
//  DoubleBuffered := True;
end;

destructor TRailControl.Destroy;
begin
  inherited Destroy;
end;

procedure TRailControl.Paint;
var
  RailBitmap: TBitmap;
  XPos, YPos: Integer;
begin
  inherited;
//  SetWindowPosition;
  with TimeLine.TimeZoneProperty do
    RailBitmap := RailImage.Bitmap;

  XPos := (RailBitmap.Width div 2);
  YPos := (TimeLine.TimeZoneProperty.Height - RailBitmap.Height);

  Canvas.Draw(0, YPos, RailBitmap);

  Canvas.Brush.Color := clRed;
  PatBlt(Canvas.Handle, XPos, YPos + RailBitmap.Height, 1, ClientHeight - 1, PATCOPY);
end;

procedure TRailControl.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
//  Params.Style := Params.Style or WS_CHILD;
//  Params.ExStyle := Params.ExStyle or WS_EX_TRANSPARENT;
  with Params do
  begin
    WindowClass.style := WindowClass.style and (not CS_HREDRAW) and (not CS_VREDRAW);
  end;
end;

function TRailControl.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure TRailControl.SetFrameNumber(Value: Integer);
var
  XPos: Integer;
begin
//  if (FFrameNumber <> Value) then
  begin
    FFrameNumber := Value;
    SetPosition;
  end;
end;

procedure TRailControl.SetPosition;
var
  X: Integer;
  RailBitmap: TBitmap;
  hd: HDWP;
begin
  inherited;
  RailBitmap := TimeLine.TimeZoneProperty.RailImage.Bitmap;

  // Setting Left Position
  X := TimeLine.GetXPosFromFrameNumber(Self.FrameNumber);
{  if X < TimeLine.CompositionBarProperty.Width + 1 then exit;
  if X > TimeLine.ClientWidth - TimeLine.FVertScrollWidth - 1 then
  begin
    exit;
  end; }

  X := X - (RailBitmap.Width div 2);

//  Left := X;
//  SetBounds(X, Top, Width, Height);
{hd := BeginDeferWindowPos(1);

DeferWindowPos (hd , Handle, HWND_TOP,
X, 0, Width, Height ,
SWP_NOZORDER or SWP_SHOWWINDOW);
EndDeferWindowPos (hd); }

//SetWindowPos(Handle, HWND_TOPMOST, X, 0, Width, Height, SWP_NOZORDER or SWP_SHOWWINDOW);

  MakeTransparentArea(X);
//  MoveWindow(Handle, X, 0, Width, Height, True);
  SetWindowPos(Handle, HWND_TOPMOST, X, 0, Width, Height, SWP_ASYNCWINDOWPOS or SWP_NOACTIVATE or SWP_NOZORDER);
//  InvalidateRect(Handle, nil, True);
//  UpdateControlState;
end;

procedure TRailControl.MakeTransparentArea(ALeft: Integer);
var
  X: Integer;
  RailBitmap: TBitmap;
  TransColor: TColor;
  XPos, YPos: Integer;
  FullRgn: HRGN;
  ExtractRgn: HRGN;
  LineRgn: HRGN;
begin
  inherited;
{  X := TimeLine.GetXPosFromFrameNumber(FrameNumber);
  if (X < (TimeLine.CompositionBarProperty.Width + 1)) or
     (X >= (TimeLine.ClientWidth - TimeLine.FVertScrollWidth - 1)) then
  begin
    FullRgn := CreateRectRgn(0, 0, 0, 0);
    SetWindowRgn(Handle, FullRgn, True);
    DeleteObject(FullRgn);
    exit;
  end;}

  // Setting Transparent area
  RailBitmap := TimeLine.TimeZoneProperty.RailImage.Bitmap;

  X := ALeft;
  XPos := (RailBitmap.Width div 2);
  YPos := (TimeLine.TimeZoneProperty.Height - RailBitmap.Height);

  TimeLine.FRailRect := Rect(-1, -1, -1, -1);

  with RailBitmap do
    TransColor := Canvas.Pixels[Width - 1, Height - 1];
  FullRgn := BitmapToRegion(RailBitmap, TransColor);
  OffsetRgn(FullRgn, 0, YPos);

  TimeLine.FRailRect := Rect(X, YPos, X + RailBitmap.Width, YPos + RailBitmap.Height - 1);

  if X <= TimeLine.CompositionBarProperty.Width + 1 then
  begin
    X := TimeLine.CompositionBarProperty.Width - X + 1;
    ExtractRgn := CreateRectRgn(0, YPos, X, YPos + RailBitmap.Height);
    CombineRgn(FullRgn, FullRgn, ExtractRgn, RGN_DIFF);

    TimeLine.FRailRect.Left := TimeLine.CompositionBarProperty.Width + 1;
  end
  else if X + Width >= TimeLine.CompositionBarProperty.Width + TimeLine.TimeZone.ClientWidth + 1 then
  begin
    X := X + Width - (TimeLine.CompositionBarProperty.Width + TimeLine.TimeZone.ClientWidth + 1);
    ExtractRgn := CreateRectRgn(Width - X, YPos, Width, YPos + RailBitmap.Height);
    CombineRgn(FullRgn, FullRgn, ExtractRgn, RGN_DIFF);

    TimeLine.FRailRect.Right := TimeLine.CompositionBarProperty.Width + TimeLine.TimeZone.ClientWidth + 1;
  end;

  X := TimeLine.GetXPosFromFrameNumber(FrameNumber);
  if (X >= (TimeLine.CompositionBarProperty.Width + 1)) and
     (X < (TimeLine.ClientWidth - TimeLine.FVertScrollWidth - 1)) then
  begin
    LineRgn := CreateRectRgn(XPos, YPos + RailBitmap.Height, XPos + 1, ClientHeight - 1);
    CombineRgn(FullRgn, FullRgn, LineRgn, RGN_OR);

    TimeLine.FRailLineRect := Rect(X - 5, YPos + RailBitmap.Height, X + 5, ClientHeight - 1);
  end
  else
    TimeLine.FRailLineRect := Rect(-1, -1, -1, -1);

  SetWindowRgn(Handle, FullRgn, True);
  DeleteObject(ExtractRgn);
  DeleteObject(LineRgn);
  DeleteObject(FullRgn);
end;

procedure TRailControl.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.TimeZone.ScreenToClient(P);
  TimeLine.TimeZone.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TRailControl.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.TimeZone.ScreenToClient(P);
  TimeLine.TimeZone.MouseMove(Shift, P.X, P.Y);
end;

procedure TRailControl.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.TimeZone.ScreenToClient(P);
  TimeLine.TimeZone.MouseUp(Button, Shift, P.X, P.Y);
end;

procedure TRailControl.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
begin
inherited;
exit;
  R := ClientRect;
{  Canvas.Pen.Color := $0097A3A5;
  Canvas.MoveTo(R.Left, R.Top);
  Canvas.LineTo(R.Right, R.Top); }

  Message.Result := 0;
end;

{ TDragControl }

constructor TDragControl.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;
end;

destructor TDragControl.Destroy;
begin
  inherited Destroy;
end;


procedure TDragControl.Paint;
begin
  inherited;
end;

procedure TDragControl.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
var
  P: TPoint;
begin
  inherited DragOver(Source, X, Y, State, Accept);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.DragOver(Source, P.X, P.Y, State, Accept);
end;

function TDragControl.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure TDragControl.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TDragControl.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseMove(Shift, P.X, P.Y);
end;

procedure TDragControl.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseUp(Button, Shift, P.X, P.Y);
end;

procedure TDragControl.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
begin
  R := ClientRect;
{  Canvas.Pen.Color := $0097A3A5;
  Canvas.MoveTo(R.Left, R.Top);
  Canvas.LineTo(R.Right, R.Top); }

  Message.Result := 0;
end;

procedure TDragControl.CMDrag(var Message: TCMDrag);
begin
  inherited;
  TimeLine.CMDrag(Message);
end;

{ TGroup }

constructor TGroup.Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  FGroupBar := AGroupBar;
  Parent := ATimeLine;

  FVScrollPos := 0;
end;

destructor TGroup.Destroy;
begin
  inherited Destroy;
end;

procedure TGroup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
//  if TimeLine.WorkAreaVisible then
    Params.Style := Params.Style or WS_VSCROLL;
//  else Params.Style := Params.Style or not WS_VSCROLL;
end;

procedure TGroup.Paint;
var
  R: TRect;
begin
  inherited;
  Canvas.Brush.Color := Color;
//  Canvas.FillRect(ClientRect);
//  Canvas.MoveTo(ClientRect);
end;

procedure TGroup.SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
begin
  inherited SetBounds(ALeft, ATop, AWidth, AHeight);
  AdjustComposition;
end;

procedure TGroup.AdjustComposition;
begin
end;

procedure TGroup.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
var
  P: TPoint;
begin
  inherited DragOver(Source, X, Y, State, Accept);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.DragOver(Source, P.X, P.Y, State, Accept);
end;

function TGroup.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

function TGroup.GetMinInPoint: Integer;
begin
end;

function TGroup.GetMaxOutPoint: Integer;
begin
end;

procedure TGroup.WMVScroll(var Message: TWMVScroll);
var
  SI: TScrollInfo;
  ScrollUnit: Integer;
  NewPos: Longint;
begin
  if (FVScrollMin = 0) and (FVScrollMax = 0) then exit;

  ScrollUnit := 8;

  SI.cbSize := sizeof(SI);
  SI.fMask := SIF_ALL;
  GetScrollInfo(Handle, SB_VERT, SI);

  NewPos := FVScrollPos;
  case Message.ScrollCode of
    SB_TOP: NewPos := FVScrollMin;
    SB_BOTTOM: NewPos := FVScrollMax;
    SB_PAGEUP: Dec(NewPos, (ClientHeight div ScrollUnit) * ScrollUnit);
    SB_PAGEDOWN: Inc(NewPos, (ClientHeight div ScrollUnit) * ScrollUnit);
    SB_LINEUP: Dec(NewPos, ScrollUnit);
    SB_LINEDOWN: Inc(NewPos, ScrollUnit);
    SB_THUMBTRACK, SB_THUMBPOSITION: NewPos := SI.nTrackPos;
  end;
  if NewPos < FVScrollMin then NewPos := FVScrollMin;
  if NewPos > FVScrollMax - SI.nPage + 1 then NewPos := FVScrollMax - SI.nPage + 1;

  if FVScrollPos = NewPos then exit;

  TimeLine.DrawRailPrev;
  SetScrollPos(Handle, SB_VERT, NewPos, True);
  FVScrollPos := NewPos;
  AdjustComposition;
  FGroupBar.AdjustComposition;
  TimeLine.FRailPainted := False;
  Repaint;
  TimeLine.TimeZone.Repaint;

{  TimeLine.DrawRailPrev;
  SetScrollPos(Handle, SB_VERT, NewPos, True);
  FVScrollPos := NewPos;
  AdjustComposition;
  Repaint;
  TimeLine.TimeZone.Repaint; }
end;

procedure TGroup.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TGroup.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseMove(Shift, P.X, P.Y);
end;

procedure TGroup.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseUp(Button, Shift, P.X, P.Y);
end;

procedure TGroup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
begin
  R := ClientRect;
{  Canvas.Pen.Color := $0097A3A5;
  Canvas.MoveTo(R.Left, R.Top);
  Canvas.LineTo(R.Right, R.Top); }

  Message.Result := 0;
end;

procedure TGroup.CMDrag(var Message: TCMDrag);
begin
  inherited;
  TimeLine.CMDrag(Message);
end;

{ TVideoGroup }

constructor TVideoGroup.Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar);
begin
  inherited Create(ATimeLine, AGroupBar);
end;

destructor TVideoGroup.Destroy;
begin
  inherited Destroy;
end;

procedure TVideoGroup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
end;

procedure TVideoGroup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
  I: Integer;
  Panel: TVideoComposition;
begin
//  inherited;
  Message.Result := 1;
  exit;
{  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if VideoCompositionList.Count > 0 then
      R.Bottom := VideoCompositions[VideoCompositionList.Count - 1].Top;

  Canvas.Brush.Color := $0097A3A5;
  Canvas.FillRect(R);
  Message.Result := 0; }
end;

procedure TVideoGroup.Paint;
var
  R: TRect;
  I: Integer;
  Panel: TVideoComposition;
begin
  inherited;
  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if VideoCompositionList.Count > 0 then
      if VideoCompositions[VideoCompositionList.Count - 1] <> nil then R.Bottom := VideoCompositions[VideoCompositionList.Count - 1].Top;

  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);
end;

function TVideoGroup.GetMinInPoint: Integer;
var
  I: Integer;
begin
  Result := MaxInt;
  for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
    Result := Min(Result, TimeLine.VideoCompositions[I].MinInPoint);
end;

function TVideoGroup.GetMaxOutPoint: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
    Result := Max(Result, TimeLine.VideoCompositions[I].MaxOutPoint);
end;

procedure TVideoGroup.AdjustComposition;
var
  I: Integer;
  Panel: TVideoComposition;
  PanelTop, PanelHeight: Integer;
begin
  if TimeLine.VideoCompositionList.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoGroup.ClientHeight + FVideoCompositionList.Count - 1) div FVideoCompositionList.Count;
  if ClientHeight > TimeLine.GetVideoCompositionHeight then
    PanelTop := ClientHeight - VScrollPos - 1
  else PanelTop := TimeLine.GetVideoCompositionHeight - VScrollPos;// - 1;

  for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
  begin
    if TimeLine.VideoCompositions[I] = nil then Continue;
    Panel := TimeLine.VideoCompositions[I];
    Panel.Width := ClientWidth;
//    Panel.Height := PanelHeight;
    Panel.Left := 0;
    Panel.Top := PanelTop - Panel.Height + 1;// - I;
    PanelTop := Panel.Top;
//    Panel.Paint;
  end;
end;

{ TAudioGroup }

constructor TAudioGroup.Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar);
begin
  inherited Create(ATimeLine, AGroupBar);
end;

destructor TAudioGroup.Destroy;
begin
  inherited Destroy;
end;

procedure TAudioGroup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
//  if TimeLine.WorkAreaVisible then
    Params.Style := Params.Style or WS_HSCROLL;
//  else
//    Params.Style := Params.Style or not WS_HSCROLL
end;

procedure TAudioGroup.Paint;
var
  R: TRect;
  I: Integer;
  Panel: TVideoComposition;
begin
  inherited;
  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if AudioCompositionList.Count > 0 then
      if AudioCompositions[AudioCompositionList.Count - 1] <> nil then R.Top := AudioCompositions[AudioCompositionList.Count - 1].Top + AudioCompositions[AudioCompositionList.Count - 1].Height;

  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);
end;

function TAudioGroup.GetMinInPoint: Integer;
var
  I: Integer;
begin
  Result := MaxInt;
  for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
    Result := Min(Result, TimeLine.AudioCompositions[I].MinInPoint);
end;

function TAudioGroup.GetMaxOutPoint: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
    Result := Max(Result, TimeLine.AudioCompositions[I].MaxOutPoint);
end;

procedure TAudioGroup.AdjustComposition;
var
  I: Integer;
  Panel: TAudioComposition;
  PanelTop, PanelHeight: Integer;
begin
  if TimeLine.AudioCompositionList.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoGroup.ClientHeight + FVideoCompositionList.Count - 1) div FVideoCompositionList.Count;
  PanelTop := -VScrollPos;

  for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
  begin
    if TimeLine.AudioCompositions[I] = nil then Continue;
    
    Panel := TimeLine.AudioCompositions[I];
    Panel.Width := ClientWidth;
//    Panel.Height := PanelHeight;
    Panel.Left := 0;
    Panel.Top := PanelTop;
    PanelTop := Panel.Top + Panel.Height - 1;// + I;
//    Panel.Paint;
  end;
end;

procedure TAudioGroup.WMHScroll(var Message: TWMHScroll);
begin
  inherited;
  TimeLine.WMHScroll(Message);
end;

procedure TAudioGroup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
  I: Integer;
  Panel: TVideoComposition;
begin
//  inherited;
  Message.Result := 1;
  exit;
{  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if AudioCompositionList.Count > 0 then
      R.Top := AudioCompositions[AudioCompositionList.Count - 1].Top + AudioCompositions[AudioCompositionList.Count - 1].Height;

  Canvas.Brush.Color := $0097A3A5;
  Canvas.FillRect(R);
  Message.Result := 0; }
end;

{ TThumbnail }

constructor TThumbnail.Create(ACollection: TCollection);
begin
  inherited Create(ACollection);

  FFrameNumber := -1;
//  FBitmap := TBitmap.Create;
end;

destructor TThumbnail.Destroy;
begin
  if FBitmap <> nil then FBitmap.Free;
  inherited Destroy;
end;

procedure TThumbnail.Assign(Source: TPersistent);
var
  I: Integer;
begin
  if Source is TThumbnail then
  begin
    if Assigned(Collection) then Collection.BeginUpdate;
    try
      FFrameNumber := TThumbnail(Source).FrameNumber;
      FBitmap.Assign(TThumbnail(Source).Bitmap);
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

procedure TThumbnail.SetFrameNumber(Value: Integer);
begin
  FFrameNumber := Value;
end;

procedure TThumbnail.SetBitmap(Value: TBitmap);
begin
  FBitmap := Value;//.Assign(Value);
end;

procedure TThumbnail.SetIndex(Value: Integer);
begin
  inherited SetIndex(Value);
end;

{ TThumbnails }

constructor TThumbnails.Create(AMediaProperty: TMediaProperty; AHeight: Integer; AThumbnailClass: TThumbnailClass);
begin
  inherited Create(AThumbnailClass);
  FMediaProperty := AMediaProperty;
  FHeight := AHeight;
end;

function TThumbnails.Add: TThumbnail;
begin
  Result := TThumbnail(inherited Add);
end;

procedure TThumbnails.Delete(Index: Integer);
begin
  inherited Delete(Index);
end;

function TThumbnails.GetThumbnail(Index: Integer): TThumbnail;
begin
  Result := TThumbnail(inherited Items[Index]);
end;

procedure TThumbnails.SetHeight(Value: Integer);
begin
  if FHeight <> Value then
  begin
    FHeight := Value;
    Clear;
  end;
end;

procedure TThumbnails.SetThumbnail(Index: Integer; Value: TThumbnail);
begin
  Items[Index].Assign(Value);
end;

function TThumbnails.GetOwner: TPersistent;
begin
  Result := FMediaProperty;
end;

procedure TThumbnails.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
end;

{ TMediaProperty }

constructor TMediaProperty.Create;
begin
  inherited Create;

//  FTrack := nil;
//  Init;

  CoCreateInstance(CLSID_MediaDet, nil, CLSCTX_INPROC_SERVER, IID_IMediaDet, FMediaDet);

  FMediaPropertyType := mtUnknown;
  FStreamCount := 0;
  FStreamLength := 0;

  FCheckStart := False;
  FStartPos := 0;
  FStartFrame := 0;
  FMediaDuration := 0;

  FFrameRate := 0;
  FFrameCount := 0;
  FPosterFrame := -1;
  FPosterImage := TBitmap.Create;
//  FPosterImage := nil;

  FHasVideo := False;
  FHasAudio := False;
  FAspectRatioX := 16;
  FAspectRatioY := 9;
  FPixelAspectRatio := 1;

  FillChar(FBitmapInfoHeader, SizeOf(TBitmapInfoHeader), #0);
  FillChar(FWaveFormatEx, SizeOf(TWaveFormatEx), #0);

  FWaveformFactor := 0.005;

  FWaveformStream := TMemoryStream.Create;
  FWaveformAutoCreate := False;

  FThumbnailList := TList.Create;
end;

constructor TMediaProperty.Create(AFileName: String; AWaveformAutoCreate: Boolean = True; ACheckStart: Boolean = True);
begin
  Create;
  FWaveformAutoCreate := AWaveformAutoCreate;
  FCheckStart := ACheckStart;

  FileName := AFileName;
end;

{constructor TMediaProperty.Create(ATrack: TTrack);
begin
  inherited Create;

  FTrack := ATrack;
  Init;
end;  }

{procedure TMediaProperty.Init;
begin
  CoCreateInstance(CLSID_MediaDet, nil, CLSCTX_INPROC_SERVER, IID_IMediaDet, FMediaDet);
  FStreamCount := 0;
  FStreamLength := 0;
  FFrameRate := 0;
  FFrameCount := 0;

  FHasVideo := False;
  FHasAudio := False;

  FillChar(FBitmapInfoHeader, SizeOf(TBitmapInfoHeader), #0);
  FillChar(FWaveFormatEx, SizeOf(TWaveFormatEx), #0);
end;}

destructor TMediaProperty.Destroy;
begin
  if Assigned(FWaveCreateThread) then
  begin
    FWaveCreateThread.Terminate;
    FWaveCreateThread.WaitFor;
    FreeAndNil(FWaveCreateThread);
  end;

  if Assigned(FWaveformStream) then
    FreeAndNil(FWaveformStream);

  ClearThumbnailList;
  if Assigned(FPosterImage) then FreeAndNil(FPosterImage);
  if Assigned(FOriginImage) then FreeAndNil(FOriginImage);

  FMediaDet := nil;
  inherited Destroy;
end;

procedure TMediaProperty.Assign(Source: TPersistent);
var
  MediaProperty: TMediaProperty;
  I: Integer;
begin
  if Source is TMediaProperty then
  begin
    MediaProperty := TMediaProperty(Source);
    FMediaDet := MediaProperty.MediaDet;
    FFileName := MediaProperty.FileName;
    FStreamCount := MediaProperty.StreamCount;
    FStreamLength := MediaProperty.StreamLength;
    FStartPos := MediaProperty.StartPos;
    FStartFrame := MediaProperty.StartFrame;
    FMediaDuration := MediaProperty.MediaDuration;
    FFrameRate := MediaProperty.FrameRate;
    FFrameCount := MediaProperty.FrameCount;
    FPosterFrame := MediaProperty.PosterFrame;
    if Assigned(MediaProperty.PosterImage) then
    begin
//      FPosterImage := TBitmap.Create;
      FPosterImage.Assign(MediaProperty.PosterImage);
    end;
    if Assigned(MediaProperty.OriginImage) then
    begin
      FOriginImage := TBitmap.Create;
      FOriginImage.Assign(MediaProperty.OriginImage);
    end;
    FHasVideo := MediaProperty.HasVideo;
    FHasAudio := MediaProperty.HasAudio;
    FIsWave := MediaProperty.IsWave;
    FBitmapInfoHeader := MediaProperty.BitmapInfoHeader;
    FWaveFormatEx := MediaProperty.WaveFormatEx;
    FWaveformFormat := MediaProperty.WaveformFormat;

    FWaveformAutoCreate := MediaProperty.WaveformAutoCreate;
    FWaveformMaxData := MediaProperty.WaveformMaxData;
    FImportWaveCompleted := MediaProperty.ImportWaveCompleted;
    FImportWaveFailed := MediaProperty.ImportWaveFailed;

    FWaveformStream := TMemoryStream.Create;
    FWaveformStream.CopyFrom(MediaProperty.WaveformStream, MediaProperty.WaveformStream.Size);

    FWaveformDuration := MediaProperty.WaveformDuration;
    FSamplesPerBlock := MediaProperty.FSamplesPerBlock;

//    CopyMemory(FThumbnailList, MediaProperty.FThumbnailList, SizeOf(MediaProperty.FThumbnailList));
//    FThumbnailList.Assign(MediaProperty.FThumbnailList);

//    Form1.Caption := IntToStr(FThumbnailList.Count);
{    for I := 0 to FThumbnailList.Count - 1 do
    begin
      FThumbnailList[I].Assign(MediaProperty.FThumbnailList[I]);
    end; }
    if FThumbnailList.Count > 0 then
    begin
//      Form1.Caption := IntToStr(TThumbnails(FThumbnailList[0]).Height);
//TThumbnails(FThumbnailList[0]).
//      Form1.Caption := IntToStr(TThumbnails(FThumbnailList[0]).Count);
    end;


{    if FTrack <> nil then
      FTrack.ImportMediaProperty; }
  end
  else inherited Assign(Source);
end;

procedure TMediaProperty.ClearThumbnailList;
var
  I, J: Integer;
  Thumbnails: TThumbnails;
begin
  for I := FThumbnailList.Count - 1 downto 0 do
  begin
    Thumbnails := FThumbnailList[I];
    Thumbnails.Clear;
  end;
  FThumbnailList.Clear;
end;

function TMediaProperty.GetThumbnails(AHeight, AFrameNumber: Integer): TBitmap;
var
  I, J: Integer;
  Thumbnails: TThumbnails;
  Thumbnail: TThumbnail;
begin
  Result := nil;

  for I := 0 to FThumbnailList.Count - 1 do
  begin
    Thumbnails := FThumbnailList[I];
    if (Thumbnails.Height = AHeight) then
      for J := 0 to Thumbnails.Count - 1 do
      begin
        Thumbnail := Thumbnails[J];
        if (Thumbnail.FrameNumber = AFrameNumber) then
        begin
          Result := Thumbnail.Bitmap;
          break;
        end;
      end;
  end;
end;

procedure TMediaProperty.SetFileName(Value: String);
begin
  if FFileName <> Value then
  begin
    FFileName := Value;
    FOrgFileName := Value;
    FDisplayName := ExtractFileName(Value);
//    FWaveformFileName := '';
    FWaveformFileName := Format('%s.wfm1', [Value]);

    SetProperties;
  end;
end;

procedure TMediaProperty.SetDisplayName(Value: String);
begin
  if FDisplayName <> Value then
  begin
    FDisplayName := Value;
  end;
end;

function TMediaProperty.GetPixelAspectRatio(const Width, Height: Integer): Double;
var
  X, Y: Integer;
begin
  Result := 1;

  // 16 : 9
  if (Width >= 960) then
  begin
    FAspectRatioX := 16;
    FAspectRatioY := 9;
  end
  // 4 : 3
  else
  begin
    FAspectRatioX := 4;
    FAspectRatioY := 3;
  end;

  WMUtils.GetPixelAspectRatio(Width, Height, FAspectRatioX, FAspectRatioY, X, Y);
  Result := (FAspectRatioX / FAspectRatioY) / (X / Y);
end;

procedure TMediaProperty.SetProperties;
var
  F: TFileStream;
  Bitmap: TBitmap;
  Jpeg: TJpegImage;
  GIF: TGIFImage;
  HR: HResult;
  I: Integer;
  StreamType: TGUID;
  MediaType: TAMMediaType;
  pbFormat: Pointer;

  H: HMMIO;
  MR: MMResult;
  ParentChunk, ChildChunk: MMCKINFO; //parent chunk information

  function GetbmiHeader(const MediaType: TAMMediaType): PBitmapInfoHeader;
  begin
    Result := nil;
    if MediaType.pbFormat = nil then exit;
    if (IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo) and
        (MediaType.cbFormat >= Sizeof(TVideoInfoHeader))) then
      Result := @PVideoInfoHeader(MediaType.pbFormat)^.bmiHeader
    else if (IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo2) and
             (MediaType.cbFormat >= Sizeof(TVideoInfoHeader2))) then
      Result := @PVideoInfoHeader2(MediaType.pbFormat)^.bmiHeader;
  end;

  function GetWaveFormatEx(const MediaType: TAMMediaType): PWaveFormatEx;
  begin
    Result := nil;
    if MediaType.pbFormat = nil then exit;
    if (IsEqualGUID(MediaType.formattype, FORMAT_WaveFormatEx) and
        (MediaType.cbFormat > 0) and Assigned(MediaType.pbFormat)) then
      Result := PWaveFormatEx(MediaType.pbFormat);
  end;

begin
  FMediaPropertyType := mtUnknown;
  FHasVideo := False;
  FHasAudio := False;
  FStreamCount := 0;
  FStreamLength := 0;
  FStartPos := 0;
  FStartFrame := 0;
  FMediaDuration := 0;
  FFrameRate := 0;
  FFrameCount := 0;
  FPixelAspectRatio := 1;
  FPosterFrame := -1;
  FPosterImage.FreeImage;
  FWaveformDuration := 0;
  FImportWaveCompleted := False;
  FImportWaveFailed := False;
  if Assigned(FOriginImage) then FreeAndNil(FOriginImage);

  if not FileExists(FFileName) then exit;

  // XDCAM MXF 인 경우 Start Position을 구함
  FStartPos := 0;
  if FCheckStart then
  begin
    HR := GetSonyXDCAMStartMediaTime(FFileName, FStartPos, FMediaDuration, FFrameRate);
    if Succeeded(HR) then
    begin
      FStreamLength := FMediaDuration / UNITS;
      FStartFrame := SampleTimeToFrame((FStartPos / UNITS), FFrameRate);
      FFrameCount := Round(FStreamLength * FFrameRate);
      FHasVideo := True;
    end;
  end
  else FStartPos := 0;

  if MediaDet <> nil then
  begin
    HR := MediaDet.put_Filename(FFileName);
    if Succeeded(HR) then
    begin
      HR := MediaDet.get_OutputStreams(FStreamCount);
      if Succeeded(HR) then
      begin
        for I := 0 to FStreamCount - 1 do
        begin
          HR := MediaDet.put_CurrentStream(I);
          if Succeeded(HR) then
          begin
            HR := MediaDet.get_StreamType(StreamType);
            if Succeeded(HR) then
            begin
              if IsEqualGUID(StreamType, MEDIATYPE_Video) then
              begin
                FHasVideo := True;

                FillChar(MediaType, SizeOf(TAMMediaType), #0);
                HR := MediaDet.get_StreamMediaType(MediaType);
                if Succeeded(HR) then
                begin
                  pbFormat := GetbmiHeader(MediaType);
                  if pbFormat <> nil then
                    CopyMemory(@FBitmapInfoHeader, pbFormat, SizeOf(TBitmapInfoHeader))
                  else FillChar(FBitmapInfoHeader, SizeOf(TBitmapInfoHeader), #0);
                end;

                HR := MediaDet.get_StreamLength(FStreamLength);
//                  if Failed(HR) then exit;

                // 현재의 스트림의 frame rate를 얻어온다.
                HR := MediaDet.get_FrameRate(FFrameRate);
//                  if Failed(HR) then exit;

                if FFrameRate <= 0 then FFrameRate := 1//FrameRate29_97; // Default
                else FFrameRate := Trunc(FFrameRate * 100) / 100;

                // Asf/Wmv인 경우 초수로 제한
//                ShowMessage(GUIDToString(MediaType.subtype));
                if IsEqualGUID(MediaType.subtype, MEDIASUBTYPE_Asf) or
                   IsEqualGUID(MediaType.subtype, WMMEDIASUBTYPE_WMV1) or
                   IsEqualGUID(MediaType.subtype, WMMEDIASUBTYPE_WMV2) or
                   IsEqualGUID(MediaType.subtype, WMMEDIASUBTYPE_WMV3) or
                   IsEqualGUID(MediaType.subtype, MEDIASUBTYPE_WVC1) then
                  FStreamLength := Trunc(FStreamLength);// - (1 / FFrameRate);

                if FCheckStart then
                  FStartFrame := Round((FStartPos / UNITS) * FFrameRate)
                else
                  FStartFrame := 0;

                FMediaDuration := Round(FStreamLength * UNITS);

                FFrameCount := Round(FStreamLength * FFrameRate);// - FStartFrame;
//                FFrameCount := SampleTimeToFrame(FStreamLength, FFrameRate);
              end
              else if IsEqualGUID(StreamType, MEDIATYPE_Audio) then
              begin
                FHasAudio := True;

                FillChar(MediaType, SizeOf(TAMMediaType), #0);
                HR := MediaDet.get_StreamMediaType(MediaType);
                if Succeeded(HR) then
                begin
                  pbFormat := GetWaveFormatEx(MediaType);
                  if pbFormat <> nil then
                    CopyMemory(@FWaveFormatEx, pbFormat, SizeOf(TWaveFormatEx))
                  else FillChar(FWaveFormatEx, SizeOf(TWaveFormatEx), #0);
                  SetWaveFormatEx(FWaveFormatEx);
                end;

                if not FHasVideo then
                begin
                  FFrameRate := 0;
                  HR := MediaDet.get_StreamLength(FStreamLength);

                  if (WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_AUDIO) or
                     (WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_AUDIO9_PRO) or
                     (WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_AUDIO9_LOSS) or
                     (WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_GSM_AMR) or
                     (WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_GSM_AMR_SID) then
                    FStreamLength := Trunc(FStreamLength);

                  FFrameCount := 0;
                end;
                
{                if FWaveFormatEx.wFormatTag <> WAVE_FORMAT_PCM then
                begin
                  FWaveformFileName := Format('%s_wtl', [FFileName]);
                  TWaveCreateThread.Create(Self).Resume;
                end
                else
                begin
                  FWaveformFileName := FFileName;
                  CopyMemory(@FWaveformFormat, @FWaveFormatEx, SizeOf(TWaveFormatEx));
                  ImportWaveformData;
                end; }
                // WAVE 파일 검사
                // RIFF 파일을 연다.
                FIsWave := False;
                try
                  H := mmioOpen(PChar(FFileName), nil, MMIO_READ or MMIO_ALLOCBUF);
                  if H <> 0 then
                  try
                    // RIFF 파일의 선두에서 seek한다.
                    mmioSeek(H, 0, SEEK_SET);

                    // 부모 정크를 찾기 위해서
                    ParentChunk.fccType := mmioStringToFOURCC('WAVE', 0);
                    // 현재 위치에서 하위 정크로 내려간다.
                    MR := mmioDescend(H, @ParentChunk, nil, MMIO_FINDRIFF);
                    if MR = MMSYSERR_NOERROR then FIsWave := True;
                  finally
                    mmioClose(H, 0);
                  end;
                finally
{                  if Iswave then
                  begin
                    FWaveformFileName := FFileName;
                    CopyMemory(@FWaveformFormat, @FWaveFormatEx, SizeOf(TWaveFormatEx));
                    ImportWaveformData;
                  end
                  else }
                  begin
                    if FWaveformAutoCreate then
                    begin
//                      FWaveformFileName := Format('%s.wfm1', [FFileName]);
                      if FileExists(FWaveformFileName) then
                        ImportWaveformData
                      else
                      begin
                        FWaveCreateThread := TWaveCreateThread.Create(Self);
                        FWaveCreateThread.Resume;
                      end;
                    end;
                  end;
                end;
              end;
            end;
          end;
        end;

        if FHasVideo and FHasAudio then FMediaPropertyType := mtVideoAndAudio
        else if FHasVideo and (FStreamLength > 0) then FMediaPropertyType := mtVideo
        else if FHasVideo and (FStreamLength = 0) then FMediaPropertyType := mtImage
        else if FHasAudio then FMediaPropertyType := mtAudio;

        if (FMediaPropertyType in [mtVideoAndAudio, mtVideo]) then
        begin
          // Animation GIF 포맷일 경우 PixelAspectRatio = 1
          F := TFileStream.Create(FFileName, fmOpenRead or fmShareDenyNone);
          try
            F.ReadBuffer(H, SizeOf(H));
            if (H = GIFHeader) then FPixelAspectRatio := 1
            else
              with FBitmapInfoHeader do FPixelAspectRatio := GetPixelAspectRatio(biWidth, biHeight);
          finally
            F.Free;
          end;
        end
        else if (FMediaPropertyType in [mtImage]) then FPixelAspectRatio := 1;
      end;
    end
    else
    begin
      // Mediadet가 파일확장자 오류시 put_filename 오류 처리 및 이미지 처리
      F := TFileStream.Create(FFileName, fmOpenRead or fmShareDenyNone);
      try
        try
        F.ReadBuffer(H, SizeOf(H));
        if (H = BMPHeader) or (H = JPGHeader) or (H = GIFHeader) then
        begin
          FHasVideo := True;

          FMediaPropertyType := mtImage;
          Bitmap := TBitmap.Create;
          try
            if (H = BMPHeader) then
            begin
              Bitmap.LoadFromFile(FFileName);

              FOrgFileName := ChangeFileExt(FFileName, '.bmp');
              Bitmap.SaveToFile(FOrgFileName);
            end
            else if (H = JPGHeader) then
            begin
              Jpeg := TJPEGImage.Create;
              try
                Jpeg.LoadFromFile(FFileName);

                FOrgFileName := ChangeFileExt(FFileName, '.jpg');
                Jpeg.SaveToFile(FOrgFileName);
                Bitmap.Assign(Jpeg);
              finally
                Jpeg.Free;
              end;
            end
            else if (H = GIFHeader) then
            begin
              GIF := TGIFImage.Create;
              try
                GIF.LoadFromFile(FFileName);

                FOrgFileName := ChangeFileExt(FFileName, '.gif');
                GIF.SaveToFile(FOrgFileName);
                Bitmap.Assign(GIF);
              finally
                GIF.Free;
              end;
            end;

            FillChar(FBitmapInfoHeader, SizeOf(TBitmapInfoHeader), #0);
            with FBitmapInfoHeader do
            begin
              biWidth := Bitmap.Width;
              biHeight := Bitmap.Height;
              case Bitmap.PixelFormat of
                pf1bit: biBitCount := 1;
                pf4bit: biBitCount := 4;
                pf8bit: biBitCount := 8;
                pf15bit: biBitCount := 15;
                pf16bit: biBitCount := 16;
                pf24bit: biBitCount := 24;
                pf32bit: biBitCount := 32;
                else biBitCount := 0;
              end;
              biSizeImage := (biWidth * biHeight * biBitCount) div 8;
            end;
          finally
            FOriginImage := TBitmap.Create;
            FOriginImage.Assign(Bitmap);
            Bitmap.Free;
          end;

          FStreamCount := 1;
          FStreamLength := 0;
          FFrameRate := 1;
          FFrameCount := 1;
          FPixelAspectRatio := 1;
        end;
        except
        end;
      finally
        F.Free;
      end;
    end;
  end;

{  if FTrack <> nil then
  begin
    FTrack.ImportMediaProperty;
  end;  }
end;

procedure TMediaProperty.SetThumbnails(AHeight, AFrameNumber: Integer; Value: TBitmap);
begin
  Thumbnails[AHeight, AFrameNumber].Assign(Value);
end;

procedure TMediaProperty.SetPixelAspectRatio(Value: Double);
begin
  if FPixelAspectRatio <> Value then
  begin
    FPixelAspectRatio := Value;
    ClearThumbnailList;
  end;
end;

procedure TMediaProperty.SetWaveFormatEx(Value: TWaveFormatExtensible);
begin
  FWaveFormatEx := Value;
  FWaveformFormat := Value;

  with FWaveformFormat do
  begin
    FWaveformBitsPerSample := Format.wBitsPerSample;
    FWaveformValidBitsPerSample := FWaveformBitsPerSample;
    if (Format.wFormatTag = WAVE_FORMAT_EXTENSIBLE) then
    begin
      FWaveformValidBitsPerSample := Samples.wValidBitsPerSample;
    end;

    Format.nSamplesPerSec  := Format.nSamplesPerSec div Trunc(1 / FWaveformFactor);
    Format.nAvgBytesPerSec := Format.nSamplesPerSec *
                              Format.nChannels *
                              FWaveformValidBitsPerSample div 8;
  end;
  SetWaveformFormat(FWaveformFormat);
end;

procedure TMediaProperty.SetWaveformFactor(Value: Double);
begin
  if FWaveformFactor <> Value then
  begin
    FWaveformFactor := Value;
    SetWaveFormatEx(FWaveFormatEx);
  end;
end;

procedure TMediaProperty.SetWaveformFormat(Value: TWaveFormatExtensible);
var
  I: Integer;
begin
  FWaveformFormat := Value;

  FWaveformBitsPerSample := Value.Format.wBitsPerSample;
  FWaveformValidBitsPerSample := FWaveformBitsPerSample;
  if (Value.Format.wFormatTag = WAVE_FORMAT_EXTENSIBLE) then
  begin
    FWaveformValidBitsPerSample := Value.Samples.wValidBitsPerSample;
  end;

  FWaveformUnsignedRange := Int64(1) shl FWaveformFormat.Format.wBitsPerSample;
  FWaveformMaxAvailableSignedValue := FWaveformUnsignedRange div 2 - 1;
  FWaveformFullScaleDB := 6.02 * FWaveformFormat.Format.wBitsPerSample;

  SetLength(FWaveformMaxData, FWaveformFormat.Format.nChannels);
  for I := 0 to FWaveformFormat.Format.nChannels - 1 do
    FWaveformMaxData[I] := FWaveformMaxAvailableSignedValue;
end;

procedure TMediaProperty.GetBitmap(ABitmap: TBitmap; AFrameNumber, AWidth, AHeight: Integer);
var
  HR: HResult;
  StreamTime: Double;
  BufferSize: Integer;
  Buffer: Pointer;
  BitmapHandle: HBITMAP;
  BMIHeader: PBITMAPINFOHEADER;
  BMPInfo: TBitmapInfo;
  Data: Pointer;
  HDCDest: HDC;
begin
  if ABitmap = nil then exit;
  if FrameRate <= 0 then exit;

  StreamTime := AFrameNumber / (FrameRate);
  HR := MediaDet.GetBitmapBits(StreamTime, @BufferSize, nil, AWidth, AHeight);
  if Succeeded(HR) then
  begin
    BitmapHandle := 0;
//    repeat
      Buffer := AllocMem(BufferSize);
      if ((Buffer <> nil) and (BufferSize > 0)) then
      begin
        try
          try
            // GetBitmapBits 메서드는, 지정된 미디어 타임의 비디오 프레임을 얻어온다.
            // 돌려받는 프레임은, 항상 24 비트 RGB 포맷이다.
            HR := FMediaDet.GetBitmapBits(StreamTime, nil, Buffer, AWidth, AHeight);
    {        case Result of
              S_OK: ShowMessage('성공.');
              E_NOINTERFACE: ShowMessage(' 샘플 grabber 필터를 그래프에 추가할 수 없었다.');
              E_OUTOFMEMORY: ShowMessage(' 메모리 부족.');
              E_POINTER: ShowMessage(' NULL 포인터 에러.');
              E_UNEXPECTED: ShowMessage(' 예기치 못한 에러.');
              VFW_E_INVALIDMediaPropertyType: ShowMessage('무효인 미디어 타입.');
            end; }
          except
            exit;
          end;

          if Succeeded(HR) then
          begin
            HDCDest := GetDC(Application.Handle);
            BMIHeader := PBitmapInfoHeader(Buffer);
            // 화면 캡쳐
//            ABitmap.Handle := CreateCompatibleBitmap(HDCDest, AWidth, AHeight);
            Data := Buffer;
            Inc(PByte(Data), SizeOf(TBITMAPINFOHEADER));
            ZeroMemory(@BMPInfo, Sizeof(TBitmapInfo));
            CopyMemory(@(BMPInfo.bmiHeader), BMIHeader, sizeof(BITMAPINFOHEADER));

            //CreateDIBitmap라는 함수를 사용하면, 윈도우에서 스스로
            // red,green,blue를 나눠서 비트맵을 만들어준다.
            BitmapHandle := CreateDIBitmap(HDCDest, BMIHeader^, CBM_INIT,
                Data, BMPInfo, DIB_RGB_COLORS);
//            ABitmap.Canvas.Lock;
            ABitmap.Handle := BitmapHandle;
//            ABitmap.Canvas.Unlock;

            ReleaseDC(Application.Handle, HDCDest);
            HR := S_OK;
          end
          else HR := S_FALSE;
        finally
          FreeMem(Buffer);
        end;
      end;
//    until BitmapHandle <> 0;
  end;
end;

procedure TMediaProperty.WriteBitmap(AFileName: String; AFrameNumber, AWidth, AHeight: Integer);
var
  HR: HResult;
  StreamTime: Double;
begin
  StreamTime := AFrameNumber / Round(FrameRate);
  HR := MediaDet.WriteBitmapBits(StreamTime, AWidth, AHeight, AFileName);
end;

procedure TMediaProperty.SetPosterImage(APosterFrame, AWidth, AHeight: Integer);
var
  OrgWidth, OrgHeight: Integer;
  W, H, IW, IH: Integer;
  Rate: Double;
begin
  if not HasVideo then exit;
  if APosterFrame > FrameCount - 1 then exit;

  with BitmapInfoHeader do
  begin
    OrgWidth  := biWidth;
    OrgHeight := biHeight;
  end;

{  if OrgWidth > OrgHeight then
  begin
    Rate := OrgHeight / OrgWidth;
    W := AWidth;
    H := Round(AWidth * Rate);
  end
  else
  begin
    Rate := OrgWidth / OrgHeight;
    W := Round(AHeight * Rate);
    H := AHeight;
  end; }

  IH := AHeight;
  IW := Round(OrgWidth * (AHeight / OrgHeight) * PixelAspectRatio);
  if IW > AWidth then
  begin
    IH := Round(AHeight * (AWidth / IW));
    IW := AWidth;
  end;

  if (FMediaPropertyType in [mtVideoAndAudio, mtVideo, mtImage]) then
  begin
    if Assigned(FOriginImage) then
    begin
      FPosterFrame := 0;
      FPosterImage.Width  := IW;
      FPosterImage.Height := IH;
      FPosterImage.Canvas.Brush.Color := clBlack;
      FPosterImage.Canvas.FillRect(Rect(0, 0, IW, IH));

      FPosterImage.Canvas.StretchDraw(Rect(0, 0, IW, IH), FOriginImage);
  //    StretchBlt(FPosterImage.Canvas.Handle, 0, 0, W, H, FOriginImage.Canvas.Handle, 0, 0, OrgWidth, OrgHeight, SRCCOPY);
    end
    else
    begin
      FPosterFrame := APosterFrame;
    //  if FPosterImage = nil then FPosterImage := TBitmap.Create;
    //  GetBitmap(FPosterImage, FPosterFrame, AWidth, AHeight);

      GetBitmap(FPosterImage, FPosterFrame, IW, IH);
    end;
  end;
end;

function TMediaProperty.ReadWaveformStream(AChannel, ABlock: Integer): Double;
var
  BytesPerSample: Integer;
//  DataBuf: Pointer;
  DataBuf: array [0..63] of Byte;
  DataPos: Cardinal;
  ReadSize: Integer;
  I: Integer;
  X: Double;
begin
  Result := 0;

  if FWaveformStream = nil then exit;

  BytesPerSample := FWaveformValidBitsPerSample div 8;
  DataPos := (ABlock * FWaveformFormat.Format.nChannels + AChannel) * BytesPerSample;
  if (DataPos) > (FWaveformStream.Size - BytesPerSample) then exit;

//  DataBuf := GetMemory(BytesPerSample);
  try
    FWaveformStream.Position := DataPos;
    ReadSize := FWaveformStream.Read(DataBuf, BytesPerSample);
//    OutputDebugString(PChar(Format('%d, %d', [FWaveformStream.Size, ReadSize])));
    if (ReadSize < BytesPerSample) then exit;

    X := 0;
    if (FWaveformFormat.Format.wBitsPerSample = 8) then
    begin
//      X := PByte(DataBuf)^;
      X := DataBuf[0];
    end
    else if (WaveformFormat.Format.wBitsPerSample <= 64) then
    begin
      for I := 0 to BytesPerSample - 1 do
      begin
//        X := X + PByte(DataBuf)^ shl (I * 8);
//        Inc(PByte(DataBuf));
        X := X + DataBuf[I] shl (I * 8);
      end;
    end;

    // restore twos-complement arithmetics
    if (X > FWaveformMaxAvailableSignedValue) then
      X := - (FWaveformUnsignedRange - X);
  finally
//    FreeMemory(DataBuf);
  end;
  Result := X;
end;

function TMediaProperty.WriteWaveformStream(ADataBuf: Pointer; ADataSize: Integer): Integer;
begin
  Result := 0;
  if (FWaveformStream = nil) then exit;

  FWaveformStream.Position := FWaveformStream.Size;
  Result := FWaveformStream.Write(ADataBuf, ADataSize);
end;

procedure TMediaProperty.SetWaveformData;
begin
  if (FWaveformStream = nil) then exit;

  if FWaveformFormat.Format.nBlockAlign <> 0 then
  begin
    FWaveformDuration := FWaveformStream.Size / (FWaveformFormat.Format.nSamplesPerSec * FWaveformFormat.Format.nChannels * FWaveformBitsPerSample / 8);
    FSamplesPerBlock := Trunc(FWaveformStream.Size / FWaveformFormat.Format.nBlockAlign);
  end
  else
  begin
    FWaveformDuration := 0;
    FSamplesPerBlock := 0;
  end;
  SetWaveformMaxData;
end;

procedure TMediaProperty.SaveWaveformStream;
var
  OutFile: TFileStream;
  RiffChunk: TRiffChunk;
  FmtSubChunk: TFmtSubChunk;
  DataSubChunk: TDataSubChunk;
begin
  FWaveformStream.Position := 0;
  OutFile := TFileStream.Create(FWaveformFileName, fmCreate or fmShareDenyNone);
  try
    OutFile.Size := Sizeof(TRiffChunk);
    OutFile.Position := Sizeof(TRiffChunk);

    with FmtSubChunk do
    begin
      id := 'fmt ';
      Size := Sizeof(TFmtSubChunk) - 8;
      AudioFmt := WAVE_FORMAT_PCM; //WMAudioIn.WaveFmtEx.Format.wFormatTag;
      // Adjust the following WAVE info fields if necessary.
      Channels := FWaveformFormat.Format.nChannels;
      SampleRate := FWaveformFormat.Format.nSamplesPerSec;
      ByteRate := FWaveformFormat.Format.nAvgBytesPerSec;
      BlockAlign := FWaveformFormat.Format.nBlockAlign;
      BitsperSample := FWaveformFormat.Format.wBitsperSample;
    end;
    OutFile.Write(FmtSubChunk, Sizeof(TFmtSubChunk));

    DataSubChunk.id := 'data';
    DataSubChunk.Size := FWaveformStream.Size;
    OutFile.Write(DataSubChunk, Sizeof(TDataSubChunk));

    OutFile.CopyFrom(FWaveformStream, FWaveformStream.Size);

    OutFile.Position := 0;
    RiffChunk.Signature := 'RIFF';
    RiffChunk.ChunkSize := OutFile.Size - 8;
    RiffChunk.Format := 'WFM1';
    OutFile.Write(RiffChunk, Sizeof(RiffChunk));
  finally
    OutFile.Free;
  end;
end;

procedure TMediaProperty.SetWaveformMaxData;
var
  I, J: Integer;
  X: Double;
begin
  for I := 0 to FWaveformFormat.Format.nChannels - 1 do
  begin
    FWaveformMaxData[I] := FWaveformMaxAvailableSignedValue;

{    FWaveformMaxData[I] := 0;
    for J := 0 to FSamplesPerBlock - 1 do
    begin
      X := ReadWaveformStream(I, J);
      FWaveformMaxData[I] := Max(Abs(FWaveformMaxData[I]), Abs(X));
    end;
    if FWaveformMaxData[I] = 0.0 then FWaveformMaxData[I] := 1.0; }
  end;
end;

procedure TMediaProperty.ImportWaveformData;
var
  NewAttributes: Word;
  H: HMMIO;
  MR: MMResult;
  ParentChunk, ChildChunk: MMCKINFO; //parent chunk information
  FormatData, Data: Pointer;
  FormatSize, DataSize: Integer;

  ReadSize, WriteSize: Integer;

{  function ReadWaveformData(APData: Pointer; AChannel, ABlock: Integer): Double;
  var
	  UnsignedRange, MaxAvailableSignedValue: Int64;
    BytesPerSample: Integer;
    X: Double;
    B: Integer;
    PX8: PByte;
    PX16: PSmallInt;
    PX24: PInt24;
    PX32: PInteger;
    PX64: PDouble;
  begin
    Result := 0;
    if APData = nil then exit;

    UnsignedRange := Int64(1) shl FWaveformFormat.wBitsPerSample;
    MaxAvailableSignedValue := UnsignedRange div 2 - 1;

	  BytesPerSample := FWaveformFormat.wBitsPerSample div 8;
    Inc(PByte(APData), (ABlock * FWaveformFormat.nChannels + AChannel) * BytesPerSample);

    X := 0;
    if (FWaveformFormat.wBitsPerSample = 8) then
    begin
      X := PByte(APData)^;
    end
    else if (WaveformFormat.wBitsPerSample <= 64) then
    begin
      for B := 0 to BytesPerSample - 1 do
      begin
        X := X + PByte(APData)^ shl (B * 8);
        Inc(PByte(APData));
      end;
    end;

    // restore twos-complement arithmetics
    if (X > MaxAvailableSignedValue) then
      X := UnsignedRange - X;
    X := Abs(X);

    Result := X;
    exit;


//    with FMediaProperty do
    begin
      case FWaveformFormat.wBitsPerSample of
        8:
          begin
//            Result := (Byte(APData[ABlock * FWaveformFormat.nChannels + AChannel]) - $80) shl 8
            PX8 := PByte(APData);
            Inc(PX8, ABlock * FWaveformFormat.nChannels + AChannel);
            Result := (PX8^ - $80) shl 24;
          end;
        16:
          begin
            PX16 := PSmallInt(APData); // AData : DATAchunk의 어드레스
            Inc(PX16, ABlock * FWaveformFormat.nChannels + AChannel);
            Result := PX16^ shl 16;
          end;
        24:
          begin
            PX24 := PInt24(APData); // AData : DATAchunk의 어드레스
            Inc(PX24, ABlock * FWaveformFormat.nChannels + AChannel);
            Result := (PX24^.vtSmallInt shl 16) + (PX24^.vtShortInt shl 8);
          end;
        32:
          begin
            PX32 := PInteger(APData); // AData : DATAchunk의 어드레스
            Inc(PX32, ABlock * FWaveformFormat.nChannels + AChannel);
            Result := PX32^;
          end;
         64:
          begin
            PX64 := PDouble(APData); // AData : DATAchunk의 어드레스
            Inc(PX64, ABlock * FWaveformFormat.nChannels + AChannel);
            Result := PX64^;
          end;
        else Result := 0;
      end;
    end;

//    if Result > $7FFF then Result := $7FFF;
//    if Result < -$8000 then Result := -$8000;
  end; }

begin
  FImportWaveCompleted := False;

{  NewAttributes := FileGetAttr(FWaveformFileName);
  NewAttributes := NewAttributes or faHidden;
  FileSetAttr(FWaveformFileName, NewAttributes); }

  // RIFF 파일을 연다.
  H := mmioOpen(PChar(WaveformFileName), nil, MMIO_READ or MMIO_ALLOCBUF);
  if H = 0 then
  begin
//    MessageDlg('Failed to open file', mtError, [mbOK], 0);
    exit;
  end;

  // RIFF 파일의 선두에서 seek한다.
  mmioSeek(H, 0, SEEK_SET);

  // 부모 정크를 찾기 위해서
  ParentChunk.fccType := mmioStringToFOURCC('WFM1', 0);
  // 현재 위치에서 하위 정크로 내려간다.
  MR := mmioDescend(H, @ParentChunk, nil, MMIO_FINDRIFF);
  if MR <> MMSYSERR_NOERROR then
  begin
//    MessageDlg('Not a waveform-audio file.', mtError, [mbOK], 0);
    exit;
  end;

  // 포멧 정크를 찾기 위해서
  ChildChunk.ckid := mmioStringToFOURCC('fmt ', 0);
  // 현재 위치에서 하위 정크로 내려간다.
  MR := mmioDescend(H, @ChildChunk, @ParentChunk, MMIO_FINDCHUNK);
  if MR <> MMSYSERR_NOERROR then
  begin
//    MessageDlg('Unable to locate fmt chunk.', mtError, [mbOK], 0);
    exit;
  end;

  // 데이터를 읽어오기 위해서
  FormatSize := ChildChunk.cksize;
  GetMem(FormatData, FormatSize);
  try
    if (mmioRead(H, FormatData, FormatSize) <> FormatSize) then
    begin
  //    MessageDlg('Error reading fmt chunk.', mtError, [mbOK], 0);
      exit;
    end;

    CopyMemory(@FWaveformFormat, FormatData, FormatSize);
    SetWaveformFormat(FWaveformFormat);

    // 현재 위치에서 위 정크로 올라간다.
    mmioAscend(H, @ChildChunk, 0);
    // 데이터 정크로 내려가기 위해서
    ChildChunk.ckid := mmioStringToFOURCC('data', 0);
    MR := mmioDescend(H, @ChildChunk, @ParentChunk, MMIO_FINDCHUNK);
    if MR <> MMSYSERR_NOERROR then
    begin
  //    MessageDlg('Unable to locate data chunk', mtError, [mbOK], 0);
      exit;
    end;

    // 데이터를 읽어오기 위해서
    DataSize := ChildChunk.cksize;
    GetMem(Data, MAX_WRITE_BUFSIZE);
    try
      if FWaveformStream.Size > 0 then
      begin
        FWaveformStream.Position := FWaveformStream.Size;
        mmioSeek(H, FWaveformStream.Position, SEEK_CUR);
        Dec(DataSize, FWaveformStream.Size);
      end;
      
      while DataSize > 0 do
      begin
        ReadSize := mmioRead(H, Data, MAX_WRITE_BUFSIZE);
        if ReadSize <= 0 then
        begin
    //      MessageDlg('Error reading data chunk.', mtError, [mbOK], 0);
          exit;
        end;

        WriteSize := WriteWaveformStream(Data, ReadSize);
        if ReadSize <> WriteSize then
        begin
          mmioSeek(H, (WriteSize - ReadSize), SEEK_CUR);
        end;
        Dec(DataSize, WriteSize);
      end;
    finally
      FreeMem(Data);
    end;
//    SetWaveformMaxData;
    SetWaveformData;
  finally
    FreeMem(FormatData);
  end;

  mmioClose(H, 0);

{  if Assigned(FWaveformStream) then
    FreeAndNil(FWaveformStream);

  if FileExists(FWaveformFileName) then
    FWaveformStream := TFileStream.Create(FWaveformFileName, fmOpenRead or fmShareDenyNone);

  SetWaveformData; }

  FImportWaveCompleted := True;
end;

{ TThumbnailThread }

constructor TThumbnailThread.Create(ATrack: TTrack);
begin
  inherited Create(True);
  FTrack := ATrack;
  FCriticalSection := TCriticalSection.Create;

  FreeOnTerminate := True;
end;

destructor TThumbnailThread.Destroy;
begin
  FCriticalSection.Free;
  inherited Destroy;
end;

procedure TThumbnailThread.CreateThumbnail(AFrameNumber, AWidth, AHeight: Integer);
begin
  WaitForSingleObject(FCompleteEvent, INFINITE);

  FFrameNumber := AFrameNumber;
  FWidth := AWidth;
  FHeight := AHeight;

  SetEvent(FExecuteEvent);
end;

procedure TThumbnailThread.Execute;
var
  R: Integer;
begin
  { Place thread code here }
  FExecuteEvent := CreateEvent(nil, True, False, nil);
  FCompleteEvent := CreateEvent(nil, True, True, nil);

  while not Terminated do
  begin
    R := WaitForSingleObject(FExecuteEvent, INFINITE);
    case R of
      WAIT_OBJECT_0: Synchronize(DoControl);
    end;
  end;
  CloseHandle(FCompleteEvent);
  CloseHandle(FExecuteEvent);
end;

procedure TThumbnailThread.DoControl;
var
  Bitmap: TBitmap;

  function AddThumbnail(AFrameNumber, AWidth, AHeight: Integer): TBitmap;
  var
    I: Integer;
    Thumbs: TThumbnails;
    Thumb: TThumbnail;
  begin
    Result := nil;
    Thumbs := nil;

    with FTrack.MediaProperty do
      for I := 0 to FThumbnailList.Count - 1 do
        if TThumbnails(FThumbnailList[I]).Height = AHeight then
        begin
          Thumbs := FThumbnailList[I];
          break;
        end;

    with FTrack.MediaProperty do
      if Thumbs = nil then
      begin
        Thumbs := TThumbnails.Create(FTrack.MediaProperty, AHeight, TThumbnail);
        FThumbnailList.Add(Thumbs);
      end;

    Thumb := Thumbs.Add;
    Thumb.FrameNumber := AFrameNumber;
    Thumb.Bitmap := TBitmap.Create;

    with FTrack.MediaProperty do
      if (FMediaPropertyType in [mtVideoAndAudio, mtVideo, mtImage]) then
      begin
        if Assigned(OriginImage) then
        begin
          Thumb.Bitmap.Width  := AWidth;
          Thumb.Bitmap.Height := AHeight;
          Thumb.Bitmap.Canvas.StretchDraw(Rect(0, 0, AWidth, AHeight), OriginImage);
        end
        else GetBitmap(Thumb.Bitmap, AFrameNumber, AWidth, AHeight);
      end;

    Result := Thumb.Bitmap;  
{    for I := 0 to Thumbs.Count - 1 do
      if Thumbs[I].FrameNumber = AFrameNumber then
      begin
        Thumb := Thumbs[I];
        break;
      end; }
  end;

begin
  ResetEvent(FCompleteEvent);
  ResetEvent(FExecuteEvent);

  if FTrack = nil then exit;

  Bitmap := FTrack.MediaProperty.Thumbnails[FHeight, FFrameNumber];
  if Bitmap = nil then Bitmap := AddThumbnail(FFrameNumber, FWidth, FHeight);

  FTrack.Composition.FReInvalidated := True;
  FTrack.Composition.Invalidate;
  SetEvent(FCompleteEvent);
end;

{ TWaveCreateThread }

constructor TWaveCreateThread.Create(AMediaProperty: TMediaProperty);
begin
  if Assigned(AMediaProperty.FOnWaveformCreateStartEvent) then
  begin
    AMediaProperty.FOnWaveformCreateStartEvent(AMediaProperty);
  end;
  FMediaProperty := AMediaProperty;

//  FreeOnTerminate := True;

  inherited Create(True);
end;

destructor TWaveCreateThread.Destroy;
begin
  inherited Destroy;
end;

procedure TWaveCreateThread.Execute;
var
  HR: HRESULT;
  DMOWrapper: IDMOWrapperFilter;

  I: Integer;
  StopPos, CurrentPos: Int64;
  Event: Longint;
  Param1, Param2: LONG_PTR;
  PinList: TPinList;
  AudioInPin, AudioOutPin: IPin;
  SourceOutPin: IPin;
  Percent: Word;
  FrameNumber: Integer;
  A: TPinInfo;
  SourceFilter: IBaseFilter;
  Splitter: IBaseFilter;
  SplitterInPin: IPin;
  WaveDestInPin, WaveDestOutPin, FileWriterInPin: IPin;

  Enum: IEnumPins;
  EnumMT: IEnumMediaTypes;
  pmt: PAMMediaType;
  Found: Cardinal;
  Pin: IPin;
  PinDir: TPinDirection;

  function GetFileSize(AFileName: WideString): Int64;
  var
    FS: TFileStream;
  begin
    Result := 0;
    if not FileExists(AFileName) then exit;
    try
      FS := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
      try
        Result := FS.Size;
        exit;
      finally
        FS.Free;
      end;
    except
      Result := 0;
    end;
  end;

begin
  { Place thread code here }
  HR := NOERROR;
  try
    if FMediaProperty = nil then exit;
    if not FMediaProperty.HasAudio then exit;

    FFilterGraph              := TWMFilterGraph.Create(Application);
    FFilterGraph.Mode         := fgmNormal;
    FFilterGraph.GraphEdit    := True;

  //  FFileSourceAsync          := TWMFilter.Create(Application);
  //  FFileSourceAsync.Name := 'FFileSourceAsync';
  //  FACMWrapper               := TWMFilter.Create(Application);
    FWavformDest                  := TWMFilter.Create(Application);
  //  FWavformDest.Name := 'FWavformDest';
    FFileWriter               := TWMFilter.Create(Application);
  //  FFileWriter.Name := 'FFileWriter';
  //  FNullRenderer             := TWMFilter.Create(Application);
  //  FNullRenderer.Name := 'FNullRenderer';

    try
  {    if (FMediaProperty.WaveFormatEx.wFormatTag = WAVE_FORMAT_ASF_AUDIO) or
         (FMediaProperty.WaveFormatEx.wFormatTag = WAVE_FORMAT_ASF_AUDIO9_PRO) or
         (FMediaProperty.WaveFormatEx.wFormatTag = WAVE_FORMAT_ASF_AUDIO9_LOSS) or
         (FMediaProperty.WaveFormatEx.wFormatTag = WAVE_FORMAT_ASF_GSM_AMR) or
         (FMediaProperty.WaveFormatEx.wFormatTag = WAVE_FORMAT_ASF_GSM_AMR_SID) then
        FFileSourceAsync.BaseFilter.Moniker := GetMonikerByCLSID(CLSID_WMAsfReader)
      else FFileSourceAsync.BaseFilter.Moniker := GetMonikerByCLSID(CLSID_FileSourceAsync);  }

      FWavformDest.BaseFilter.Moniker     := GetMonikerByCLSID(CLSID_WaveformDest);
      FFileWriter.BaseFilter.Moniker      := GetMonikerByCLSID(CLSID_FileWriter);
  //    FNullRenderer.BaseFilter.Moniker      := GetMonikerByCLSID(CLSID_NullRenderer);
    except
      exit;
    end;

  //  FFileSourceAsync.FilterGraph  := FFilterGraph;
  //  FACMWrapper.FilterGraph       := FFilterGraph;
  //  FNullRenderer.FilterGraph     := FFilterGraph;
    FWavformDest.FilterGraph          := FFilterGraph;
    FFileWriter.FilterGraph       := FFilterGraph;

    FFilterGraph.Active := True;

    if (FMediaProperty.WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_AUDIO) or
       (FMediaProperty.WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_AUDIO9_PRO) or
       (FMediaProperty.WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_AUDIO9_LOSS) or
       (FMediaProperty.WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_GSM_AMR) or
       (FMediaProperty.WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_GSM_AMR_SID) then
    begin
      HR := CoCreateInstance(CLSID_DMOWrapperFilter, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter, FACMWrapper);
      if (Succeeded(HR)) then
      begin
        // IDMOWrapperFilter 를 문의한다.
        HR := FACMWrapper.QueryInterface(IID_IDMOWrapperFilter, DMOWrapper);

        if (Succeeded(HR)) then
        begin
          // 필터를 초기화한다.
          HR := DMOWrapper.Init(CLSID_WMAudioDecoderDMO, CLSID_LegacyAmFilterCategory);
          DMOWrapper := nil;

          if (Succeeded(HR)) then
          begin
            // 그래프에 필터를 추가한다.
            HR := FFilterGraph.FilterGraph.AddFilter(FACMWrapper, 'FACMWrapper');
          end;
        end;
      end;
{    end
    else
    begin
      HR := CoCreateInstance(CLSID_ACMWrapper, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter, FACMWrapper);
      if (Succeeded(HR)) then
      begin
          if (Succeeded(HR)) then
          begin
            // 그래프에 필터를 추가한다.
            HR := FFilterGraph.FilterGraph.AddFilter(FACMWrapper, 'FACMWrapper');
          end;
      end; }
    end;

    if FFileWriter.Filter <> nil then
    begin
      HR := (FFileWriter.Filter as IFileSinkFilter2).SetFileName(StringToOleStr(FMediaProperty.WaveformFileName), nil);
      if Failed(HR) then exit;

      HR := (FFileWriter.Filter as IFileSinkFilter2).SetMode(DWORD(AM_FILE_OVERWRITE));
      if Failed(HR) then exit;
    end;
{  finally
    if Failed(HR) then FMediaProperty.FImportWaveFailed := True;
  end;

  try  }
//--- 2010.07.06
//--- DV avi 로딩시 오래 걸리는 부분 수정
//    FFilterGraph.RenderFile(FMediaProperty.FileName);
{    with FFilterGraph as ICaptureGraphBuilder2 do
    begin
//      with FFileSourceAsync as IFileSourceFilter do Load(StringToOleStr(FMediaProperty.FileName), nil);
//      RenderStream(nil, nil, FFileSourceAsync, FACMWrapper, FFileWriter.Filter);
    end; }
//--- 2010.07.06
    HR := FFilterGraph.FilterGraph.AddSourceFilter(StringToOleStr(FMediaProperty.FileName), nil, SourceFilter);
    if Failed(HR) then exit;

    HR := FindPinOnFilter(SourceFilter, PINDIR_OUTPUT, MEDIATYPE_Audio, AudioOutPin);
    if Failed(HR) then
    begin
      HR := FindPinOnFilter(SourceFilter, PINDIR_OUTPUT, SourceOutPin);
      if Failed(HR) then exit;

      if FMediaProperty.FIsWave then
      begin
        HR := CoCreateInstance(CLSID_WavParser, nil, CLSCTX_INPROC, IID_IBaseFilter, Splitter);
        if Failed(HR) then exit;
      end
      else
      begin
        SourceOutPin.EnumMediaTypes(EnumMT);
        while (S_OK = EnumMT.Next(1, pmt, nil)) do
          if IsEqualGUID(pmt^.subtype, CLSID_SonyMXFSplitter) then
          begin
            HR := CoCreateInstance(CLSID_SonyMXFSplitter, nil, CLSCTX_INPROC, IID_IBaseFilter, Splitter);
            if Failed(HR) then exit;

            break;
          end;
      end;

      if Splitter = nil then exit;

      HR := FFilterGraph.FilterGraph.AddFilter(Splitter, 'Splitter');
      if Failed(HR) then exit;

      HR := FindPinOnFilter(Splitter, PINDIR_INPUT, SplitterInPin);
      if Failed(HR) then exit;

      HR := FFilterGraph.FilterGraph.Connect(SourceOutPin, SplitterInPin);
      if Failed(HR) then exit;

      HR := FindPinOnFilter(Splitter, PINDIR_OUTPUT, MEDIATYPE_Audio, AudioOutPin);
      if Failed(HR) then exit;
    end;

{      HR := FindPinOnFilter(FWavformDest.Filter, PINDIR_INPUT, WaveDestInPin);
      if Failed(HR) then exit;

      HR := FFilterGraph.FilterGraph.Connect(AudioOutPin, WaveDestInPin);
      if Failed(HR) then exit;

      HR := FindPinOnFilter(FWavformDest.Filter, PINDIR_OUTPUT, WaveDestOutPin);
      if Failed(HR) then exit;

      HR := FindPinOnFilter(FFileWriter.Filter, PINDIR_INPUT, FileWriterInPin);
      if Failed(HR) then exit;

      HR := FFilterGraph.FilterGraph.Connect(WaveDestOutPin, FileWriterInPin);
      if Failed(HR) then exit; }

//  WaveDestInPin, WaveDestOutPin, FileWriterInPin: IPin;

    HR := FFilterGraph.FilterGraph.Render(AudioOutPin);
    if Failed(HR) then exit;

//    SaveGraphFile(FFilterGraph.FilterGraph, 'C:\A4.grf');

{    PinList := TPinList.Create(SourceFilter);
    try
      I := 0;
      while I < PinList.Count do
        if PinList.PinInfo[i].dir = PINDIR_INPUT then
        begin
          AudioInPin := PinList.Items[i];
          PinList.Delete(i);
        end else if PinList.PinInfo[i].dir = PINDIR_OUTPUT then
        begin
          AudioOutPin := PinList.Items[i];
          PinList.Delete(i);
        end else inc(i);
    finally
      PinList.Free;
    end;

{    if Failed(AudioOutPin.QueryInterface(IMediaSeeking, FDurationSeeking)) then
    begin
      SetTaskStatus(tsErrorAbort, WMTError_NoGetMediaDuration);
      exit;
    end;
//    FDurationSeeking.GetDuration(Duration);
//    FTaskInfo.TaskStatusInfo.Duration := Duration;

    if Failed(FFilterGraph.QueryInterface(IMediaSeeking, FCurPosSeeking)) then
    begin
      SetTaskStatus(tsErrorAbort, WMTError_NoGetMediaSeeking);
      exit;
    end;

    if Failed(FFilterGraph.QueryInterface(IMediaEvent, FMediaEvent)) then
    begin
      SetTaskStatus(tsErrorAbort, WMTError_NoGetMediaEvent);
      exit;
    end;
    SetTaskStatus(tsTranscoding, WMTSuccess);  }

    if Terminated then
    begin
      HR := E_FAIL;
      exit;
    end;

    HR := FFilterGraph.QueryInterface(IMediaSeeking, FMediaSeeking);
    if Failed(HR) then exit;

    HR := FFilterGraph.FilterGraph.QueryInterface(IMediaEvent, FMediaEvent);
    if Failed(HR) then exit;

    HR := E_FAIL;
    FFilterGraph.Play;
    try
      while not Terminated do
      begin
//            DoStatus;
//        FMediaProperty.ImportWaveformData;
        if Succeeded(FMediaEvent.GetEvent(Event, Param1, Param2, 1000)) then// WaitForCompletion(INFINITE, Event)) then
        begin
          FMediaEvent.FreeEventParams(Event, Param1, Param2);

          if Event in [EC_COMPLETE, 0] then
          begin
            if GetFileSize(FMediaProperty.WaveformFileName) <= 0 then break;
            HR := S_OK;
            break;
          end
          else if Event in [EC_ERRORABORT, EC_USERABORT] then break;

          if Assigned(FMediaProperty.FOnWaveformCreateProgressEvent) then
          begin
            try
              if Succeeded(FMediaSeeking.GetPositions(CurrentPos, StopPos)) then
              begin
                Percent := Round((CurrentPos / StopPos) * 100);
                FrameNumber := SampleTimeToFrame(RefTimeToSampleTime(CurrentPos), FMediaProperty.FrameRate);
              end
              else Percent := 0;
            except
              Percent := 0;
              FrameNumber := 0;
            end;

            FMediaProperty.FOnWaveformCreateProgressEvent(FMediaProperty, Percent, FrameNumber);
          end;
        end
        else
        begin
          // 길이가 0보다 작거나 같은 경우에는 실패로 처리함
          if FMediaProperty.StreamLength <= 0 then break;

          // FMediaEvent.WaitForCompletion 실패시 파일사이즈로 처리함
          with FMediaProperty.WaveformFormat.Format do
            StopPos := Trunc(((wBitsPerSample * nChannels * nSamplesPerSec) / 8) * FMediaProperty.StreamLength);// + 44; // Wave header size added

          CurrentPos := GetFileSize(FMediaProperty.WaveformFileName);
          if Assigned(FMediaProperty.FOnWaveformCreateProgressEvent) then
          begin
            Percent := Round((CurrentPos / StopPos) * 100);
            FrameNumber := SampleTimeToFrame(FMediaProperty.FWaveformDuration, FMediaProperty.FrameRate);
            FMediaProperty.FOnWaveformCreateProgressEvent(FMediaProperty, Percent, FrameNumber);
          end;

          if CurrentPos >= StopPos then
          begin
            HR := S_OK;
            break;
          end;
        end;
      end;
    finally
      FFilterGraph.Stop;
    end;
  finally
    FMediaEvent := nil;
    FMediaSeeking := nil;
    SourceOutPin := nil;
    SourceFilter := nil;
    Splitter := nil;
    SplitterInPin := nil;

//    FCurPosSeeking := nil;
//    FDurationSeeking := nil;

    if Failed(HR) then
    begin
      FMediaProperty.FImportWaveFailed := True;
      // 생성중이던 파일이 존재하면 삭제처리
      if (FileExists(FMediaProperty.WaveformFileName)) then
        DeleteFile(FMediaProperty.WaveformFileName);
    end
    else
    begin
      FMediaProperty.ImportWaveformData;

      if Assigned(FMediaProperty.FOnWaveformCreateProgressEvent) then
        FMediaProperty.FOnWaveformCreateProgressEvent(FMediaProperty, 100, FMediaProperty.FrameCount - 1);

      if Assigned(FMediaProperty.FOnWaveformCreateCompletedEvent) then
        FMediaProperty.FOnWaveformCreateCompletedEvent(FMediaProperty);
    end;

    FFilterGraph.Stop;
    FFilterGraph.Active := False;
    FFilterGraph.ClearGraph;

    if Assigned(FFileWriter) then
    begin
      FFileWriter.FilterGraph := nil;
      FFileWriter := nil;
      FFileWriter.Free;
    end;

    if Assigned(FWavformDest) then
    begin
      FWavformDest.FilterGraph := nil;
      FWavformDest := nil;
      FWavformDest.Free;
    end;
  //  FFileSourceAsync.FilterGraph  := nil;

    FACMWrapper := nil;
  //  FFileSourceAsync.Free;

    FFilterGraph := nil;  // 이 문장이 없으면 System error 1400 에러 남
    FFilterGraph.Free;
  end;
end;

procedure TWaveCreateThread.DoControl;
begin
end;

{ TTransition }

constructor TTransition.Create(ATransitionType: TTransitionType; ATrack: TTrack; ADuration: Integer);
begin
  inherited Create;
  FTransitionType := ATransitionType;
  FTrack := ATrack;
  FDuration := ADuration;
  FSelected := False;
end;

destructor TTransition.Destroy;
begin
  inherited Destroy;
end;

function TTransition.GetDisplayRect: TRect;
begin
  Result := FTrack.DisplayRect;
  case TransitionType of
    trHead: Result.Right := FTrack.TimeLine.GetXPosFromFrameNumber(FTrack.InPoint + Duration);
    trTail: Result.Left  := FTrack.TimeLine.GetXPosFromFrameNumber(FTrack.OutPoint - Duration);
    else exit;
  end;

  if (FTrack.Composition.CompositionBar <> nil) then
    if FTrack.Composition.CompositionBar.CompositionStyle = csExpand then
      if FTrack.TimeLine.CompositionBarProperty.MinHeight < 16 then
        Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.MinHeight
      else Result.Bottom := Result.Top + 16;

//  if Result.Left = Result.Right then Result.Right := Result.Right + 1;
end;

function TTransition.GetDragRect: TRect;
begin
  Result := FTrack.DisplayRect;
  case TransitionType of
    trHead: Result.Right := FTrack.TimeLine.GetXPosFromFrameNumber(FTrack.InPoint + DragDuration);
    trTail: Result.Left  := FTrack.TimeLine.GetXPosFromFrameNumber(FTrack.OutPoint - DragDuration);
    else exit;
  end;

  if (FTrack.Composition.CompositionBar <> nil) then
    if FTrack.Composition.CompositionBar.CompositionStyle = csExpand then
      if FTrack.TimeLine.CompositionBarProperty.MinHeight < 16 then
        Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.MinHeight
      else Result.Bottom := Result.Top + 16;

//  if Result.Left = Result.Right then Result.Right := Result.Right + 1;
end;

function TTransition.GetOrgDisplayRect: TRect;
begin
  Result := FTrack.OrgDisplayRect;
  case TransitionType of
    trHead: Result.Right := FTrack.TimeLine.GetXPosFromFrameNumber(FTrack.InPoint + Duration);
    trTail: Result.Left  := FTrack.TimeLine.GetXPosFromFrameNumber(FTrack.OutPoint - Duration);
    else exit;
  end;

  if (FTrack.Composition.CompositionBar <> nil) then
    if FTrack.Composition.CompositionBar.CompositionStyle = csExpand then
      if FTrack.TimeLine.CompositionBarProperty.MinHeight < 16 then
        Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.MinHeight
      else Result.Bottom := Result.Top + 16;

//  if Result.Left = Result.Right then Result.Right := Result.Right + 1;
end;

function TTransition.GetOrgDragRect: TRect;
begin
  Result := FTrack.OrgDisplayRect;
  case TransitionType of
    trHead: Result.Right := FTrack.TimeLine.GetXPosFromFrameNumber(FTrack.InPoint + DragDuration);
    trTail: Result.Left  := FTrack.TimeLine.GetXPosFromFrameNumber(FTrack.OutPoint - DragDuration);
    else exit;
  end;

  if (FTrack.Composition.CompositionBar <> nil) then
    if FTrack.Composition.CompositionBar.CompositionStyle = csExpand then
      if FTrack.TimeLine.CompositionBarProperty.MinHeight < 16 then
        Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.MinHeight
      else Result.Bottom := Result.Top + 16;

//  if Result.Left = Result.Right then Result.Right := Result.Right + 1;
end;

procedure TTransition.SetDuration(Value: Integer);
begin
  if FDuration <> Value then
  begin
    FDuration := Value;
    FDragDuration := FDuration;

    FTrack.TimeLine.DrawRailPrev;
    FTrack.TimeLine.VideoGroup.Repaint;
    FTrack.TimeLine.AudioGroup.Repaint;
    FTrack.TimeLine.TimeZone.Repaint;
  end;
end;

procedure TTransition.SetSelected(const Value: Boolean);
begin
  if FSelected <> Value then
  begin
    FSelected := Value;
    FTrack.Changed(False);
  end;
  with FTrack.TimeLine do
    if FSelected and (FSelectedTransitionList.IndexOf(Self) < 0) then
      FSelectedTransitionList.Add(Self)
    else if not FSelected and (FSelectedTransitionList.IndexOf(Self) >= 0) then
      FSelectedTransitionList.Remove(Self);
end;

{ TTrack }

constructor TTrack.Create(ACollection: TCollection);
begin
  inherited Create(ACollection);
  FTrackType := ttVideo;
  CoCreateGUID(FTrackGUID);

//  FMediaProperty := TMediaProperty.Create;

  FAudioChannelStereo := TimeLine.AudioChannelStereo;
  FAudioChannel1 := 0;
  FAudioChannel2 := 0;

  FInPoint := 0;
  FOutPoint := 0;
  FDuration := 0;

  FOrgInPoint := 0;
  FOrgOutPoint := 0;
  FOrgDuration := 0;

  FSelected := False;
  FDragSelect := False;
  FLinkedTrackGUID := GUID_NULL;
  FLinkedTrack := nil;

  FDragSourceComp   := nil;
  FDragTargetComp   := nil;
  FDragTargetIndex  := -1;

  if Composition <> nil then
  begin
    Composition.FSortTrackList.Add(Self);
    Composition.FSortTrackList.Sort(@TrackListSortProc);
  end;

  FThumbnailThread := TThumbnailThread.Create(Self);
  FThumbnailThread.Resume;
end;

destructor TTrack.Destroy;
begin
  with TimeLine do
  begin
    if not FSelected and (FSelectedTrackList.IndexOf(Self) >= 0) then
      FSelectedTrackList.Remove(Self);
    FSelectedTrackList.Sort(@SelectedTrackListSortProc);
  end;

  if Composition <> nil then
  begin
    Composition.FSortTrackList.Remove(Self);
    Composition.FSortTrackList.Sort(@TrackListSortProc);
  end;

  FThumbnailThread.Terminate;
  DeleteTransition(trHead);
  DeleteTransition(trTail);
//  FMediaProperty.Free;
  inherited Destroy;
end;

procedure TTrack.Assign(Source: TPersistent);
var
  CompBar: TAudioCompositionBar;
begin
  if Source is TTrack then
  begin
    if Assigned(Collection) then Collection.BeginUpdate;
    try
      FTrackType  := TTrack(Source).TrackType;
      FTrackGUID  := TTrack(Source).TrackGUID;
      
//      FMediaProperty.Assign(TTrack(Source).MediaProperty);
      FMediaProperty := TTrack(Source).MediaProperty;
{      if FMediaProperty <> nil then
        with MediaProperty do
          if HasAudio and (Composition <> nil) then
          begin
            CompBar := TAudioCompositionBar(Composition.CompositionBar);
            if CompBar.FAudioChannels < 0 then
            begin
              CompBar.FAudioChannels := WaveformFormat.nChannels;
              CompBar.Repaint;
            end;
          end; }

      FAudioChannelStereo := TTrack(Source).AudioChannelStereo;
      FAudioChannel1 := TTrack(Source).AudioChannel1;
      FAudioChannel2 := TTrack(Source).AudioChannel2;

      FInPoint   := TTrack(Source).InPoint;
      FOutPoint  := TTrack(Source).OutPoint;
      FDuration  := TTrack(Source).Duration;

      FOrgInPoint   := TTrack(Source).OrgInPoint;
      FOrgOutPoint  := TTrack(Source).OrgOutPoint;
      FOrgDuration  := TTrack(Source).OrgDuration;

      FSelected  := TTrack(Source).Selected;

      FDragSourceComp  := TTrack(Source).DragSourceComp;
      FDragTargetComp  := TTrack(Source).DragTargetComp;
      FDragTargetIndex := TTrack(Source).DragTargetIndex;

      FDragInPoint  := TTrack(Source).DragInPoint;
      FDragOutPoint := TTrack(Source).DragOutPoint;

      if TTrack(Source).TransitionHead <> nil then
        AddTransition(TTrack(Source).TransitionHead.TransitionType, TTrack(Source).TransitionHead.Duration);

      if TTrack(Source).TransitionTail <> nil then
        AddTransition(TTrack(Source).TransitionTail.TransitionType, TTrack(Source).TransitionTail.Duration);

      FLinkedTrackGUID := TTrack(Source).LinkedTrackGUID;
      FLinkedTrack := TTrack(Source).LinkedTrack;
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

procedure TTrack.AddTransition(ATransitionType: TTransitionType; ADuration: Integer);
var
  T: TTransition;
begin
  case ATransitionType of
    trHead:
      if FTransitionHead = nil then
        FTransitionHead := TTransition.Create(ATransitionType, Self, ADuration)
      else FTransitionHead.Duration := ADuration;
    trTail:
      if FTransitionTail = nil then
        FTransitionTail := TTransition.Create(ATransitionType, Self, ADuration)
      else FTransitionHead.Duration := ADuration;
    else exit;
  end;
end;

procedure TTrack.DeleteTransition(ATransitionType: TTransitionType);
var
  T: TTransition;
begin
  case ATransitionType of
    trHead: if FTransitionHead <> nil then FreeAndNil(FTransitionHead);
    trTail: if FTransitionTail <> nil then FreeAndNil(FTransitionTail);
    else exit;
  end;
end;

function TTrack.GetMediaProperty: TMediaProperty;
begin
  Result := FMediaProperty;
end;

function TTrack.GetDisplayRect: TRect;
var
  Comp: TComposition;
  GroupRect: TRect;
begin
  Comp := Composition;
  if Comp <> nil then
  begin
    Result := Comp.ClientRect;
    Result.TopLeft := Comp.ClientToScreen(Result.TopLeft);
    Result.BottomRight := Comp.ClientToScreen(Result.BottomRight);

    Result.TopLeft := Comp.TimeLine.ScreenToClient(Result.TopLeft);
    Result.BottomRight := Comp.TimeLine.ScreenToClient(Result.BottomRight);

    GroupRect := Comp.Group.DisplayRect;
    if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top - 1;
    if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

    Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(InPoint);
    Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(OutPoint);
  end
  else
  begin
    with TimeLine do
    begin
      if TrackType = ttVideo then
      begin
        Comp := VideoCompositions[VideoCount - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Top - (DragTargetIndex - VideoCount + 1) * 19 + (DragTargetIndex - VideoCount + 1);
        Result.Bottom := Result.Top + 19;
      end
      else if TrackType = ttAudio then
      begin
        Comp := AudioCompositions[AudioCount - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Bottom + (DragTargetIndex - AudioCount) * 19 - (DragTargetIndex - AudioCount) - 1;
        Result.Bottom := Result.Top + 19;
      end;

      GroupRect := Comp.Group.DisplayRect;
      if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top - 1;
      if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

      Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(InPoint);
      Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(OutPoint);
    end;
  end;

{  if Comp = nil then Comp := DragSourceComp;
  if Comp = nil then exit;

  Result := Comp.ClientRect;
  Result.TopLeft := Comp.ClientToScreen(Result.TopLeft);
  Result.BottomRight := Comp.ClientToScreen(Result.BottomRight);

  Result.TopLeft := Comp.TimeLine.ScreenToClient(Result.TopLeft);
  Result.BottomRight := Comp.TimeLine.ScreenToClient(Result.BottomRight);

  GroupRect := Comp.Group.DisplayRect;
  if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top - 1;
  if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

  Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(InPoint);
  Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(OutPoint); }

//  if Result.Left = Result.Right then Result.Right := Result.Right + 1;
end;

function TTrack.GetDragRect: TRect;
var
  Comp: TComposition;
  GroupRect: TRect;
begin
  Comp := DragTargetComp;
  if Comp <> nil then
  begin
    Result := Comp.ClientRect;
    Result.TopLeft := Comp.ClientToScreen(Result.TopLeft);
    Result.BottomRight := Comp.ClientToScreen(Result.BottomRight);

    Result.TopLeft := Comp.TimeLine.ScreenToClient(Result.TopLeft);
    Result.BottomRight := Comp.TimeLine.ScreenToClient(Result.BottomRight);

    GroupRect := Comp.Group.DisplayRect;
    if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top - 1;
    if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

    Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(FDragInPoint);
    Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(FDragOutPoint);
  end
  else //if DragSourceComp <> nil then
  begin
    with {DragSourceComp.}TimeLine do
      if DragTargetIndex >= 0 then
      begin
        if TrackType = ttVideo then
        begin
          Comp := VideoCompositions[VideoCount - 1];
          Result := Comp.DisplayRect;

          Result.Top    := Result.Top - (DragTargetIndex - VideoCount + 1) * 19 + (DragTargetIndex - VideoCount + 1);
          Result.Bottom := Result.Top + 19;
        end
        else if TrackType = ttAudio then
        begin
          Comp := AudioCompositions[AudioCount - 1];
          Result := Comp.DisplayRect;

          Result.Top    := Result.Bottom + (DragTargetIndex - AudioCount) * 19 - (DragTargetIndex - AudioCount) - 1;
          Result.Bottom := Result.Top + 19;
        end;

        GroupRect := {DragSourceComp.}Comp.Group.DisplayRect;
        if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top - 1;
        if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

        Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(FDragInPoint);
        Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(FDragOutPoint);
      end;
  end;

//  if Result.Left = Result.Right then Result.Right := Result.Right + 1;
end;

function TTrack.GetOrgDisplayRect: TRect;
var
  Comp: TComposition;
  GroupRect: TRect;
begin
  Comp := Composition;

  if Comp <> nil then
  begin
    Result := Comp.ClientRect;
    Result.TopLeft := Comp.ClientToScreen(Result.TopLeft);
    Result.BottomRight := Comp.ClientToScreen(Result.BottomRight);

    Result.TopLeft := Comp.TimeLine.ScreenToClient(Result.TopLeft);
    Result.BottomRight := Comp.TimeLine.ScreenToClient(Result.BottomRight);

    Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(InPoint);
    Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(OutPoint);
  end
  else
  begin
    with TimeLine do
    begin
      if TrackType = ttVideo then
      begin
        Comp := VideoCompositions[VideoCount - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Top - (DragTargetIndex - VideoCount + 1) * 19 + (DragTargetIndex - VideoCount + 1);
        Result.Bottom := Result.Top + 19;
      end
      else if TrackType = ttAudio then
      begin
        Comp := AudioCompositions[AudioCount - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Bottom + (DragTargetIndex - AudioCount) * 19 - (DragTargetIndex - AudioCount) - 1;
        Result.Bottom := Result.Top + 19;
      end;

      Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(InPoint);
      Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(OutPoint);
    end;
  end;

{  if Comp = nil then Comp := DragSourceComp;
  if Comp = nil then exit;

  Result := Comp.ClientRect;
  Result.TopLeft := Comp.ClientToScreen(Result.TopLeft);
  Result.BottomRight := Comp.ClientToScreen(Result.BottomRight);

  Result.TopLeft := Comp.TimeLine.ScreenToClient(Result.TopLeft);
  Result.BottomRight := Comp.TimeLine.ScreenToClient(Result.BottomRight);

  Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(InPoint);
  Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(OutPoint); }

//  if Result.Left = Result.Right then Result.Right := Result.Right + 1;
end;

function TTrack.GetOrgDragRect: TRect;
var
  Comp: TComposition;
  GroupRect: TRect;
begin
  Comp := DragTargetComp;
  if Comp <> nil then
  begin
    Result := Comp.ClientRect;
    Result.TopLeft := Comp.ClientToScreen(Result.TopLeft);
    Result.BottomRight := Comp.ClientToScreen(Result.BottomRight);

    Result.TopLeft := Comp.TimeLine.ScreenToClient(Result.TopLeft);
    Result.BottomRight := Comp.TimeLine.ScreenToClient(Result.BottomRight);

    Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(FDragInPoint);
    Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(FDragOutPoint);
  end
  else //if DragSourceComp <> nil then
  begin
    with {DragSourceComp.}TimeLine do
      if DragTargetIndex >= 0 then
      begin
        if TrackType = ttVideo then
        begin
          Comp := VideoCompositions[VideoCount - 1];
          Result := Comp.DisplayRect;// ClientRect;

          Result.Top    := Result.Top - (DragTargetIndex - VideoCount + 1) * 19 + (DragTargetIndex - VideoCount + 1);
          Result.Bottom := Result.Top + 19;
        end
        else if TrackType = ttAudio then
        begin
          Comp := AudioCompositions[AudioCount - 1];
          Result := Comp.DisplayRect;//ClientRect;

          Result.Top    := Result.Bottom + (DragTargetIndex - AudioCount) * 19 - (DragTargetIndex - AudioCount) - 1;
          Result.Bottom := Result.Top + 19;
        end;

        Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(FDragInPoint);
        Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(FDragOutPoint);
      end;
  end;

//  if Result.Left = Result.Right then Result.Right := Result.Right + 1;
end;

{function TTrack.GetThumbnail(Index: Integer): TBitmap;
var
  I: Integer;
  PT: PThumbnail;
begin
  Result := nil;
//  if Index < 0 then exit;
//  if Index > FThumbnailList.Count - 1 then exit;

  for I := 0 to FThumbnailList.Count - 1 do
  begin
    PT := FThumbnailList[I];
    if (PT <> nil) and (PT^.FrameNumber = Index) then
    begin
      Result := PT^.Bitmap;
      break;
    end;
  end;
//  with PCompositionInfo(FVideoCompositionList[Index])^ do
//    Result := TVideoComposition(Composition);
end; }

procedure TTrack.SetMediaProperty(Value: TMediaProperty);
begin
//  FMediaProperty.Assign(Value);
  if FMediaProperty <> Value then
  begin
    FMediaProperty := Value;
    ImportMediaProperty;
    Changed(False);

    if Composition <> nil then
      Composition.FSortTrackList.Sort(@TrackListSortProc);
  end;
end;

procedure TTrack.SetInPoint(const Value: Integer);
begin
  if (FInPoint <> Value) then
  begin
    FInPoint := Value;
    FDragInPoint := FInPoint;
    if (FInPoint > FOutPoint) then
    begin
      FOutPoint := FInPoint;
      FDragOutPoint := FInPoint;
    end;
//    else FDuration := FOutPoint - FInPoint;

    Changed(False);

    if Composition <> nil then
      Composition.FSortTrackList.Sort(@TrackListSortProc);
  end;
end;

procedure TTrack.SetOutPoint(const Value: Integer);
begin
  if (FOutPoint <> Value) then
  begin
    FOutPoint := Value;
    FDragOutPoint := FOutPoint;
    if (FOutPoint < FInPoint) then
    begin
      FInPoint := FOutPoint;
      FDragInPoint := FOutPoint;
    end;
//    else FDuration := FOutPoint - FInPoint;

    Changed(False);

    if Composition <> nil then
      Composition.FSortTrackList.Sort(@TrackListSortProc);
  end;
end;

procedure TTrack.SetDuration(const Value: Integer);
begin
  if FDuration <> Value then
  begin
    FDuration := Value;

    Changed(False);

    if Composition <> nil then
      Composition.FSortTrackList.Sort(@TrackListSortProc);
  end;
end;

procedure TTrack.SetSelected(const Value: Boolean);
begin
  if FSelected <> Value then
  begin
    if not (Composition.CompositionBar.TrackLock) then
    begin
      FSelected := Value;

//    FDragSelect :=  not FSelected;
//    FSelectPossible := not FSelected;
      Changed(False);
    if (LinkedTrack <> nil) and not (LinkedTrack.Composition.CompositionBar.TrackLock) then
      LinkedTrack.Selected := Selected;

    end;

  end;

  with TimeLine do
  begin
    if FSelected and (FSelectedTrackList.IndexOf(Self) < 0) then
      FSelectedTrackList.Add(Self)
    else if not FSelected and (FSelectedTrackList.IndexOf(Self) >= 0) then
      FSelectedTrackList.Remove(Self);

    FSelectedTrackList.Sort(@SelectedTrackListSortProc);
  end;
end;

procedure TTrack.SetLinkedTrack(const Value: TTrack);
begin
  if FLinkedTrack <> Value then
  begin
    FLinkedTrack := Value;
    if FLinkedTrack <> nil then
      FLinkedTrackGUID := Value.TrackGUID
    else FLinkedTrackGUID := GUID_NULL;
  end;
end;

function TTrack.GetTimeLine: TWMTimeLine;
begin
  if Assigned(Collection) and (Collection is TTracks) then
    Result := TTracks(Collection).TimeLine
  else
    Result := nil;
end;

function TTrack.GetComposition: TComposition;
begin
  if Assigned(Collection) and (Collection is TTracks) then
    Result := TTracks(Collection).Composition
  else
    Result := nil;
end;

procedure TTrack.SetIndex(Value: Integer);
begin
  inherited SetIndex(Value);
end;

procedure TTrack.ImportMediaProperty;
var
  FrameRate: Double;
begin
  with MediaProperty do
    if HasVideo or HasAudio then
    begin
      FOrgDuration  := Round(StreamLength * TimeLine.TimeZoneProperty.FrameRate) - StartFrame;
      FOrgInPoint   := 0;
      FOrgOutPoint  := FOrgDuration + FOrgInPoint;

      FDuration     := FOrgDuration;
      FInPoint      := 0;//FOrgInPoint;
      FOutPoint     := FDuration + FInPoint;

      FDragInPoint  := FInPoint;
      FDragOutPoint := FOutPoint;
    end;
end;

{ TTracks }

constructor TTracks.Create(ATimeLine: TWMTimeLine; AComposition: TComposition; ATrackClass: TTrackClass);
begin
  inherited Create(ATrackClass);
  FTimeLine := ATimeLine;
  FComposition := AComposition;
end;

function TTracks.Add: TTrack;
begin
  Result := TTrack(inherited Add);
  Result.DragSourceComp   := Composition;
  Result.DragTargetComp   := Composition;
  if Composition <> nil then
  begin
    Result.DragTargetIndex  := Composition.Index;
    if Composition is TVideoComposition then Result.TrackType := ttVideo
    else if Composition is TAudioComposition then Result.TrackType := ttAudio;
  end
  else Result.DragTargetIndex  := -1;
  Changed;
end;

function TTracks.Add(AMediaProperty: TMediaProperty): TTrack;
begin
  Result := TTrack(inherited Add);
  Result.DragSourceComp   := Composition;
  Result.DragTargetComp   := Composition;
  if Composition <> nil then
  begin
    Result.DragTargetIndex  := Composition.Index;
    if Composition is TVideoComposition then Result.TrackType := ttVideo
    else if Composition is TAudioComposition then Result.TrackType := ttAudio;
  end
  else Result.DragTargetIndex  := -1;

  Result.MediaProperty := AMediaProperty;
  Changed;
end;

function TTracks.Add(AMediaProperty: TMediaProperty; ATrackType: TTrackType): TTrack;
begin
  Result := TTrack(inherited Add);
  Result.DragSourceComp   := Composition;
  Result.DragTargetComp   := Composition;
  if Composition <> nil then
  begin
    Result.DragTargetIndex  := Composition.Index;
    if Composition is TVideoComposition then Result.TrackType := ttVideo
    else if Composition is TAudioComposition then Result.TrackType := ttAudio;
  end
  else
  begin
    if ATrackType = ttVideo then Result.DragTargetIndex := TimeLine.VideoCount
    else if ATrackType = ttAudio then Result.DragTargetIndex := TimeLine.AudioCount
    else Result.DragTargetIndex  := -1;
    Result.TrackType := ATrackType;
  end;

  Result.MediaProperty := AMediaProperty;
  Changed;
end;

function TTracks.Add(AMediaProperty: TMediaProperty; AAudioChannel1, AAudioChannel2: Word): TTrack;
begin
  if (Composition <> nil) and (not (Composition is TAudioComposition)) then
  begin
    Result := nil;
    exit;
  end;

  Result := TTrack(inherited Add);
  Result.DragSourceComp   := Composition;
  Result.DragTargetComp   := Composition;
  Result.TrackType := ttAudio;
  Result.FAudioChannel1 := AAudioChannel1;
  Result.FAudioChannel2 := AAudioChannel2;
  if Composition <> nil then
  begin
    Result.DragTargetIndex  := Composition.Index;
  end
  else
  begin
    Result.DragTargetIndex := TimeLine.AudioCount;
  end;

  Result.MediaProperty := AMediaProperty;
  Changed;
end;

procedure TTracks.Delete(Index: Integer);
begin
  with TimeLine do
    if FSelectedTrackList.IndexOf(Items[Index]) >= 0 then
      FSelectedTrackList.Remove(Items[Index]);

  inherited Delete(Index);

  Changed;
end;

function TTracks.GetTrack(Index: Integer): TTrack;
begin
  Result := TTrack(inherited Items[Index]);
end;

procedure TTracks.SetTrack(Index: Integer; Value: TTrack);
begin
  Items[Index].Assign(Value);
end;

function TTracks.GetOwner: TPersistent;
begin
  Result := FComposition;
end;

procedure TTracks.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
//  if Item <> nil then
  if Composition <> nil then
  begin
    with Composition do
    begin
      if TimeLine.DragSelecting then TimeLine.DrawDragSelectRect;
      TimeLine.DrawRailPrev;
      Composition.Repaint;
      if not TimeLine.DragSelecting and (Item <> nil) and (TTrack(Item).TrackType = ttVideo) then
      begin
        TimeLine.FRailPainted := False;
        TimeLine.TimeZone.Repaint;
      end;{
      else
//      TimeLine.TimeZone.DrawVideoTrackOutput(TimeLine.TimeZone.Canvas);
//      DrawTrack(Canvas, TTrack(Item));
      // TrackLock
{      if Composition.CompositionBar.TrackLock then
      begin
//      Canvas.Brush.Style := bsClear;
        Canvas.Brush.Style := bsBDiagonal;
        Canvas.Brush.Color := clGray;
        Canvas.Pen.Style := psClear;
        Canvas.Rectangle(Composition.ClientRect);
      end; }
      TimeLine.DrawRailNext;
      if TimeLine.DragSelecting then TimeLine.DrawDragSelectRect;
    end;
  end;
  exit;

  if Composition <> nil then
    with Composition.TimeLine do
      if DragSelecting then Refresh
      else Invalidate;
end;

{ TComposition }

constructor TComposition.Create(AGroup: TGroup; AIndex: Integer);
begin
  inherited Create(AGroup);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := AGroup.TimeLine;

  FGroup := AGroup;
  Parent := AGroup;
  FIndex := AIndex;

  Height := FTimeLine.CompositionBarProperty.MinHeight;

  FSortTrackList := TList.Create;
  FTracks := TTracks.Create(FTimeLine, Self, TTrack);
  FSelectedTrack := nil;

  FGapInPoint   := 0;
  FGapOutPoint  := 0;

  FCanvasBitmap := TBitmap.Create;
  FReInvalidated := False;
end;

destructor TComposition.Destroy;
begin
  FSortTrackList.Clear;
  FSortTrackList.Free;

  FTracks.Free;

  FCanvasBitmap.Free;
  inherited Destroy;
end;

procedure TComposition.SetTracks(Value: TTracks);
begin
  Tracks.Assign(Value);
end;

procedure TComposition.SetSelectedTrack(Value: TTrack);
begin
  Value.Selected := True;
  FSelectedTrack := Value;
end;

procedure TComposition.TrackSeletedAll(Value: Boolean);
var
  I: Integer;
begin
  for I := 0 to Tracks.Count - 1 do
    Tracks[I].Selected := Value;
end;

procedure TComposition.TransitionSeletedAll(Value: Boolean);
var
  I: Integer;
begin
  for I := 0 to Tracks.Count - 1 do
  begin
    if Tracks[I].TransitionHead <> nil then Tracks[I].TransitionHead.Selected := Value;
    if Tracks[I].TransitionTail <> nil then Tracks[I].TransitionTail.Selected := Value;
  end;
end;

function TComposition.GetDisplayRect: TRect;
var
  GroupRect: TRect;
begin
  Result := ClientRect;
  Result.TopLeft := ClientToScreen(Result.TopLeft);
  Result.BottomRight := ClientToScreen(Result.BottomRight);

  Result.TopLeft := TimeLine.ScreenToClient(Result.TopLeft);
  Result.BottomRight := TimeLine.ScreenToClient(Result.BottomRight);

  GroupRect := Group.DisplayRect;
  if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top;
  if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;
end;

function TComposition.GetMinInPoint: Integer;
var
  I: Integer;
begin
  Result := MaxInt;
  for I := 0 to Tracks.Count - 1 do
    Result := Min(Result, Tracks[I].InPoint);
end;

function TComposition.GetMaxOutPoint: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to Tracks.Count - 1 do
    Result := Max(Result, Tracks[I].OutPoint);
end;

procedure TComposition.DrawMark(ACanvas: TCanvas);
var
  L, T, W, H: Integer;
  Bitmap, Blend: TBitmap;
  BlendFunction: TBlendFunction;
begin
  if TimeLine.MarkIn = TimeLine.MarkOut then exit;

  L := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkIn) - TimeLine.CompositionBarProperty.Width - 1;
  if L < 0 then L := 0;

  W := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkOut) - TimeLine.CompositionBarProperty.Width - L - 1;
  T := 0;
  H := ClientHeight - 1;

  if (W <= 0) or (H <= 0) then exit;

  ACanvas.Brush.Color := $00B9ADAD;
  ACanvas.FillRect(Rect(L, T, L + W, T + H));


{  Bitmap := TBitmap.Create;
  try
    with Bitmap do
    begin
      Width  := W;
      Height := H;
      Canvas.Brush.Color := $00C2D2D4;
      Canvas.FillRect(Rect(0, 0, W, H));
    end;

    Blend := TBitmap.Create;
    try
      with Blend do
      begin
        Width   := W;
        Height  := H;
        Canvas.Brush.Color := clNavy;
        Canvas.FillRect(Rect(0, 0, W, H));
        with BlendFunction do
        begin
          BlendOp := AC_SRC_OVER;
          BlendFlags := 0;
          AlphaFormat := AC_SRC_OVER;
//          SourceConstantAlpha := $3A;
          SourceConstantAlpha := 25;
        end;
        Alphablend(Bitmap.Handle, 0, 0, W, H,
                   Canvas.Handle, 0, 0, W, H, BlendFunction);
      end;
    finally
      Blend.Free;
    end;
    ACanvas.Draw(L, T, Bitmap);
  finally
    Bitmap.Free;
  end;  }

  // Top, Bottom Line 처리
  ACanvas.Pen.Color := clBlue;
  ACanvas.MoveTo(L, T);
  ACanvas.LineTo(L + W, T);
  ACanvas.MoveTo(L, T + H);
  ACanvas.LineTo(L + W, T + H);
end;

procedure TComposition.DrawTrack(ACanvas: TCanvas; ATrack: TTrack);
var
  R, T: TRect;
  I: Integer;

  procedure DrawTransition(ATransition: TTransition);
  var
    DR: TRect;
    Bitmap: TBitmap;
  begin
    if ATransition = nil then exit;

    DR := T;
    case ATransition.TransitionType of
      trHead:
        begin
          DR.Right := TimeLine.GetXPosFromFrameNumber(ATrack.InPoint + ATransition.Duration) - TimeLine.CompositionBarProperty.Width - 1;
          if DR.Left >= DR.Right then exit;
          if DR.Right > T.Right then DR.Right := T.Right;
          T.Left   := DR.Right;
        end;
      trTail:
        begin
          DR.Left := TimeLine.GetXPosFromFrameNumber(ATrack.OutPoint - ATransition.Duration) - TimeLine.CompositionBarProperty.Width - 1;
          if DR.Left >= DR.Right then exit;
          if DR.Left < T.Left then DR.Left := T.Left;
          T.Right := DR.Left;
        end;
      else exit;
    end;

    // Left Bar
    ACanvas.Pen.Color := $00E4E6D7;
    ACanvas.MoveTo(DR.Left, DR.Top);
    ACanvas.LineTo(DR.Left, DR.Bottom - 1);

    // Top Bar
    ACanvas.Pen.Color := $006A535B;
    ACanvas.MoveTo(DR.Left, DR.Top);
    ACanvas.LineTo(DR.Right - 1, DR.Top);

    // Right Bar
    ACanvas.Pen.Color := $006A535B;
    ACanvas.MoveTo(DR.Right - 1, DR.Top);
    ACanvas.LineTo(DR.Right - 1, DR.Bottom - 1);

    InflateRect(DR, -1, -1);
//    DR.Left := DR.Left + 1;
//    DR.Top := DR.Top + 1;
    DR.Right := DR.Right - 1;
    if ATransition.Selected then
      GradientFillRect(grHorizontal, ACanvas, DR, $00497062, $00233830)
    else GradientFillRect(grHorizontal, ACanvas, DR, $00DCC7CF, $00B68F9D);

{    Bitmap := TBitmap.Create;
    try
      Bitmap.Width := 7;
      Bitmap.Height := 7;
      Bitmap.Canvas.Pen.Color := $00B68F9D;
      Bitmap.Canvas.Brush.Color := $00B68F9D;
      Bitmap.Canvas.Polygon([Point(0, 0), Point(0, 7 - 1), Point(7 - 1, 0), Point(0, 0)]);
      Bitmap.Canvas.FloodFill(0, 0, $00B68F9D, fsBorder);

      Bitmap.Canvas.Pen.Color := $00C09DAA;
      Bitmap.Canvas.MoveTo(2, 7 - 1);
      Bitmap.Canvas.LineTo(7 - 3, 1);

      Bitmap.Canvas.Pen.Color := $00C9ABB6;
      Bitmap.Canvas.MoveTo(3, 7 - 1);
      Bitmap.Canvas.LineTo(7 - 2, 1);

      Bitmap.Canvas.Pen.Color := $00D3B9C2;
      Bitmap.Canvas.MoveTo(4, 7 - 1);
      Bitmap.Canvas.LineTo(7 - 1, 1);

      Bitmap.Canvas.Pen.Color := $00DCC7CF;
      Bitmap.Canvas.Brush.Color := $00DCC7CF;
      Bitmap.Canvas.Polygon([Point(5, 7 - 1), Point(7 - 1, 7 - 1), Point(7 - 1, 1), Point(5, 7 - 1)]);
      Bitmap.Canvas.FloodFill(5, 7 - 1, $00DCC7CF, fsBorder);
      InflateRect(DR, -1, -1);
      ACanvas.StretchDraw(DR, Bitmap);
    finally
      Bitmap.Free;
    end; }


{    ACanvas.Pen.Color := $00B68F9D;
    ACanvas.Brush.Color := $00B68F9D;
    ACanvas.Polygon([Point(DR.Left + 1, DR.Top + 1), Point(DR.Left + 1, DR.Bottom - 1), Point(DR.Right - 22, DR.Top + 1), Point(DR.Left + 1, DR.Top + 1)]);
    ACanvas.FloodFill(DR.Left + 1, DR.Top + 1, $00B68F9D, fsBorder);

    ACanvas.Pen.Color := $00C09DAA;
    ACanvas.MoveTo(DR.Left + 6, DR.Bottom - 1);
    ACanvas.LineTo(DR.Right - 17, DR.Top + 1);

    ACanvas.Pen.Color := $00C9ABB6;
    ACanvas.MoveTo(DR.Left + 11, DR.Bottom - 1);
    ACanvas.LineTo(DR.Right - 12, DR.Top + 1);

    ACanvas.Pen.Color := $00D3B9C2;
    ACanvas.MoveTo(DR.Left + 16, DR.Bottom - 1);
    ACanvas.LineTo(DR.Right - 7, DR.Top + 1);

    ACanvas.Pen.Color := $00DCC7CF;
    ACanvas.Brush.Color := $00DCC7CF;
    ACanvas.Polygon([Point(DR.Left + 21, DR.Bottom - 1), Point(DR.Right - 2, DR.Bottom - 1), Point(DR.Right - 2, DR.Top + 1), Point(DR.Left + 21, DR.Bottom - 1)]);
    ACanvas.FloodFill(DR.Left + 21, DR.Bottom - 1, $00DCC7CF, fsBorder); }
  end;

begin
  if ATrack = nil then exit;
  if ATrack.InPoint >= ATrack.OutPoint then exit;

  R := ClientRect;//Rect(0, 0, ClientWidth, ClientHeight);
  InflateRect(R, -1, -1);
  R.Left  := TimeLine.GetXPosFromFrameNumber(ATrack.InPoint) - TimeLine.CompositionBarProperty.Width - 1;
  R.Right := TimeLine.GetXPosFromFrameNumber(ATrack.OutPoint) - TimeLine.CompositionBarProperty.Width - 1;
  if R.Left >= R.Right then R.Right := R.Left + 1;

  ACanvas.Brush.Style := bsSolid;
  if (CompositionBar <> nil) and (CompositionBar.CompositionStyle = csExpand) then
  begin
    // Track Fill Rect
    if ATrack.Selected then
    begin
      ACanvas.Brush.Color := $008F9580;
      ACanvas.FillRect(R);
    end
    else
    begin
      ACanvas.Brush.Color := $00D3D7BD;
      ACanvas.FillRect(R);
    end;
  end;

  ACanvas.Pen.Style := psSolid;

  // Left Bar
  ACanvas.Pen.Color := $00E4E6D7;
  ACanvas.MoveTo(R.Left, R.Top);
  ACanvas.LineTo(R.Left, R.Bottom);

  // Top Bar
  ACanvas.Pen.Color := $00E4E6D7;
  ACanvas.MoveTo(R.Left, R.Top);
  ACanvas.LineTo(R.Right - 1, R.Top);

  // Right Bar
  ACanvas.Pen.Color := $00828C8E;
  ACanvas.MoveTo(R.Right - 1, R.Top);
  ACanvas.LineTo(R.Right - 1, R.Bottom);

  // Bottom Bar
{  ACanvas.Pen.Color := $00828C8E;
  ACanvas.MoveTo(R.Left + 1, R.Bottom);
  ACanvas.LineTo(R.Right - 1, R.Bottom);  }

  // Clip Name
  T := R;
//  InflateRect(T, -1, -1);
//  T.Right := R.Right;
  T.Bottom := R.Bottom;
  if (CompositionBar <> nil) and (CompositionBar.CompositionStyle = csExpand) then
    if TimeLine.CompositionBarProperty.MinHeight < 16 then
      T.Bottom := T.Top + TimeLine.CompositionBarProperty.MinHeight
    else T.Bottom := T.Top + 16;

  DrawTransition(ATrack.TransitionHead);
  DrawTransition(ATrack.TransitionTail);

  if T.Left >= T.Right - 1 then
  begin
    exit;
  end;

  ACanvas.Pen.Color := $00E4E6D7;
  ACanvas.MoveTo(T.Left, T.Top);
  ACanvas.LineTo(T.Left, T.Bottom - 1);
  ACanvas.MoveTo(T.Left, T.Top);
  ACanvas.LineTo(T.Right - 1, T.Top);
  ACanvas.Pen.Color := $00828C8E;
  ACanvas.MoveTo(T.Right - 1, T.Top);
  ACanvas.LineTo(T.Right - 1, T.Bottom - 1);

  InflateRect(T, -1, -1);
  ACanvas.Font.Assign(TimeLine.Font);
  if ATrack.Selected then
  begin
    ACanvas.Brush.Color := $005E614D;
    ACanvas.Font.Color  := clWhite;
  end
  else
  begin
    ACanvas.Brush.Color := $00BBC19A;
    ACanvas.Font.Color  := clBlack;
  end;
  ACanvas.FillRect(T);

  // 스틸이미지가 아닐 경우 원본 정보 표시
  if (Assigned(ATrack.MediaProperty)) and (ATrack.MediaProperty.MediaPropertyType <> mtImage) then
  begin
    // 원본과 In이 동일할 경우 표시
    if (ATrack.TransitionHead = nil) and (ATrack.InPoint = ATrack.OrgInPoint) then
    begin
      ACanvas.Pen.Color := $00595959;
      ACanvas.Brush.Color := $00595959;
      ACanvas.Polygon([Point(T.Left, T.Top), Point(T.Left, T.Top + 5), Point(T.Left + 5, T.Top), Point(T.Left, T.Top)]);
      ACanvas.FloodFill(T.Left, T.Top, $00595959, fsBorder);
  {    ACanvas.Pen.Color := $00595959;
      ACanvas.MoveTo(R.Left + 1, R.Top + 1);
      ACanvas.LineTo(R.Left, R.Top + 2);
      ACanvas.MoveTo(R.Left + 2, R.Top + 1);
      ACanvas.LineTo(R.Left, R.Top + 3);
      ACanvas.MoveTo(R.Left + 3, R.Top + 1);
      ACanvas.LineTo(R.Left, R.Top + 4);
      ACanvas.MoveTo(R.Left + 4, R.Top + 1);
      ACanvas.LineTo(R.Left, R.Top + 5);
      ACanvas.MoveTo(R.Left + 5, R.Top + 1);
      ACanvas.LineTo(R.Left, R.Top + 6); }
    end;

    // 원본과 Out이 동일할 경우 표시
    if (ATrack.TransitionTail = nil) and (ATrack.OutPoint = ATrack.OrgOutPoint) then
    begin
      ACanvas.Pen.Color := $00595959;
      ACanvas.Brush.Color := $00595959;
      ACanvas.Polygon([Point(T.Right - 1, T.Top), Point(T.Right - 1, T.Top + 5), Point(T.Right - 6, T.Top), Point(T.Right - 1, T.Top)]);
      ACanvas.FloodFill(T.Right - 1, T.Top, $00595959, fsBorder);
  {    ACanvas.Pen.Color := $00595959;
      ACanvas.MoveTo(R.Right - 2, R.Top + 1);
      ACanvas.LineTo(R.Right - 1, R.Top + 2);
      ACanvas.MoveTo(R.Right - 3, R.Top + 1);
      ACanvas.LineTo(R.Right - 1, R.Top + 3);
      ACanvas.MoveTo(R.Right - 4, R.Top + 1);
      ACanvas.LineTo(R.Right - 1, R.Top + 4);
      ACanvas.MoveTo(R.Right - 5, R.Top + 1);
      ACanvas.LineTo(R.Right - 1, R.Top + 5);
      ACanvas.MoveTo(R.Right - 6, R.Top + 1);
      ACanvas.LineTo(R.Right - 1, R.Top + 6); }
    end;
  end;

//  Canvas.Font.Size := 7;
  ACanvas.Brush.Style := bsClear;
  if ATrack.MediaProperty <> nil then
    ACanvas.TextRect(T, T.Left + 1, T.Top, ExtractFileName(ATrack.MediaProperty.FileName));

//  ACanvas.TextOut(R.Left + 2, R.Top + 30, IntToStr(ATrack.InPoint));
//  ACanvas.TextOut(R.Left + 2, R.Top + 50, IntToStr(ATrack.OutPoint));
end;

procedure TComposition.Paint;
var
  R, MarkRect, GapRect: TRect;
  I: Integer;
begin
  inherited;
  MarkRect := Rect(0, 0, 0, 0);
  GapRect := Rect(0, 0, 0, 0);
  with TimeLine do
  begin
    if (MarkIn >= 0) and (MarkOut >= 0) and
       (MarkIn < MarkOut) then
    begin
      MarkRect.Left := GetXPosFromFrameNumber(MarkIn) - CompositionBarProperty.Width - 1;
      if MarkRect.Left < 0 then MarkRect.Left := 0;

      MarkRect.Right := GetXPosFromFrameNumber(MarkOut) - CompositionBarProperty.Width - 1;
      MarkRect.Top := 0;
      MarkRect.Bottom := Self.ClientHeight - 1;
    end;

    if GapInPoint < GapOutPoint then
    begin
      GapRect.Left := GetXPosFromFrameNumber(GapInPoint) - CompositionBarProperty.Width - 1;
      if GapRect.Left < 0 then GapRect.Left := 0;

      GapRect.Right := GetXPosFromFrameNumber(GapOutPoint) - CompositionBarProperty.Width - 1;
      GapRect.Top := 0;
      GapRect.Bottom := Self.ClientHeight - 1;
    end;
  end;

  with FCanvasBitmap do
  begin
    Width   := ClientWidth;
    Height  := ClientHeight;

    R := Rect(0, 0, Width, Height);

  //    R := ClientRect;

{    // 전체 사각영역 프레임
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := $00828C8E;
    Canvas.FrameRect(R); }

    Canvas.Brush.Style := bsSolid;
    Canvas.Pen.Style := psSolid;

    // Panel Fill Rect
    Canvas.Brush.Color := TimeLine.CompositionBarProperty.Color;
    Canvas.FillRect(R);

    if (GapInPoint < GapOutPoint) then
    begin
      Canvas.Brush.Color := $00AFAFAF;
      Canvas.FillRect(GapRect);
    end;

//    GetParentForm(Self).CAption := IntToStr(DisplayRect.Top) + IntToStr(Index) + CompositionBar.Name;
    if (TimeLine.MarkIn < TimeLine.MarkOut) then
    begin
      if (Group is TVideoGroup) and (Index > 0) and
         (TimeLine.VideoCompositionBars[Index - 1] <> nil) and
         (TimeLine.VideoCompositionBars[Index - 1].Selected) and
         (not TimeLine.VideoCompositionBars[Index - 1].TrackLock) then
      begin
        Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Right, R.Top);
        Canvas.MoveTo(R.Left, R.Bottom - 1);
        Canvas.LineTo(R.Right, R.Bottom - 1);

        Canvas.MoveTo(MarkRect.Right, R.Bottom - 1);
        Canvas.LineTo(R.Right, R.Bottom - 1);

        Canvas.Pen.Color := clBlue;
        Canvas.MoveTo(MarkRect.Left, MarkRect.Bottom);
        Canvas.LineTo(MarkRect.Right, MarkRect.Bottom);
      end
      else if (Group is TAudioGroup) and (Index > 0) and
              (TimeLine.AudioCompositionBars[Index - 1] <> nil) and
              (TimeLine.AudioCompositionBars[Index - 1].Selected) and
              (not TimeLine.AudioCompositionBars[Index - 1].TrackLock) then
      begin
        Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
        Canvas.MoveTo(MarkRect.Right, R.Top);
        Canvas.LineTo(R.Right, R.Top);
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Right, R.Top);

        Canvas.MoveTo(R.Left, R.Bottom - 1);
        Canvas.LineTo(R.Right, R.Bottom - 1);

        Canvas.Pen.Color := clBlue;
        Canvas.MoveTo(MarkRect.Left, MarkRect.Top);
        Canvas.LineTo(MarkRect.Right, MarkRect.Top);
      end
      else
      begin
        Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Right, R.Top);
        Canvas.MoveTo(R.Left, R.Bottom - 1);
        Canvas.LineTo(R.Right, R.Bottom - 1);
      end;

      if (CompositionBar <> nil) and (CompositionBar.Selected) and (not CompositionBar.TrackLock) then
      begin
        Canvas.Brush.Color := $006A5A54;
        Canvas.FillRect(MarkRect);

        if (GapInPoint < GapOutPoint) then
        begin
          if GapRect.Left < MarkRect.Left then GapRect.Left := MarkRect.Left;
          if GapRect.Right > MarkRect.Right then GapRect.Right := MarkRect.Right;
          Canvas.Brush.Color := $0095A5AB;
          Canvas.FillRect(GapRect);
        end;

        // Top, Bottom Line 처리
        Canvas.Pen.Color := clBlue;
        Canvas.MoveTo(MarkRect.Left, MarkRect.Top);
        Canvas.LineTo(MarkRect.Right, MarkRect.Top);
        Canvas.MoveTo(MarkRect.Left, MarkRect.Bottom);
        Canvas.LineTo(MarkRect.Right, MarkRect.Bottom);
      end;
    end
    else
    begin
      Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
      Canvas.MoveTo(R.Left, R.Top);
      Canvas.LineTo(R.Right, R.Top);
      Canvas.MoveTo(R.Left, R.Bottom - 1);
      Canvas.LineTo(R.Right, R.Bottom - 1);
    end;

    // Track 처리
    for I := 0 to Tracks.Count - 1 do
    begin
      DrawTrack(Canvas, Tracks[I]);
    end;

    // TrackLock
    if (CompositionBar <> nil) and (CompositionBar.TrackLock) then
    begin
//      Canvas.Brush.Style := bsClear;
      Canvas.Brush.Style := bsBDiagonal;
      Canvas.Brush.Color := clGray;
      Canvas.Pen.Style := psClear;
      Canvas.Rectangle(R);
    end;
  end;
//  if fa then TimeLine.DrawRailPrev;
  BitBlt(Canvas.Handle, 0, 0, ClientWidth, ClientHeight, FCanvasBitmap.Canvas.Handle, 0, 0, SRCCOPY);
    // Track 처리
{    for I := 0 to Tracks.Count - 1 do
    begin
      DrawTrack(Canvas, Tracks[I]);
    end;

    // TrackLock
    if CompositionBar.TrackLock then
    begin
//      Canvas.Brush.Style := bsClear;
      Canvas.Brush.Style := bsBDiagonal;
      Canvas.Brush.Color := clGray;
      Canvas.Pen.Style := psClear;
      Canvas.Rectangle(R);
    end;  }
//  if fa then TimeLine.DrawRailNext;
//  Canvas.Draw(0, 0, FCanvasBitmap);
end;

procedure TComposition.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
var
  P: TPoint;
begin
  inherited DragOver(Source, X, Y, State, Accept);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Group.ScreenToClient(P);
  Group.DragOver(Source, P.X, P.Y, State, Accept);
end;

procedure TComposition.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Group.ScreenToClient(P);
  Group.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TComposition.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Group.ScreenToClient(P);
  Group.MouseMove(Shift, P.X, P.Y);
end;

procedure TComposition.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Group.ScreenToClient(P);
  Group.MouseUp(Button, Shift, P.X, P.Y);
end;

procedure TComposition.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 0;
end;

procedure TComposition.CMDrag(var Message: TCMDrag);
begin
  inherited;
  Group.CMDrag(Message);
end;

{ TVideoComposition }

constructor TVideoComposition.Create(AGroup: TGroup; AIndex: Integer);
begin
  inherited Create(AGroup, AIndex);
end;

destructor TVideoComposition.Destroy;
//var
//  ItemIndex: Integer;
begin
{  ItemIndex := TimeLine.VideoCompositionList.IndexOf(Self);
  if ItemIndex >= 0 then
    TimeLine.VideoCompositionList.Delete(ItemIndex); }

  inherited Destroy;
end;

procedure TVideoComposition.WndProc(var Message: TMessage);
var
  I: Integer;
  PInfo: PThumbnailDrawInfo;
begin
  case Message.Msg of
    WM_COPYDATA:
      begin
        PInfo := New(PThumbnailDrawInfo);
        CopyMemory(PInfo, PThumbnailDrawInfo(PCopyDataStruct(Message.lParam)^.lpData), SizeOf(TThumbnailDrawInfo));

        with PInfo^, TimeLine do
          if Bitmap <> nil then
          begin
            if InRange(GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width, X, X + W + 1) then
              DrawRailPrev;
            BitBlt(Self.Canvas.Handle, X, Y, W, H, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
            if InRange(GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width, X, X + W + 1) then
              DrawRailNext;
          end;
        Dispose(PInfo);
      end;
  end;
  inherited WndProc(Message);
end;

procedure TVideoComposition.DrawMark(ACanvas: TCanvas);
begin
  inherited;
end;

procedure TVideoComposition.DrawTrack(ACanvas: TCanvas; ATrack: TTrack);
var
  R: TRect;
  W, H, IW, IH, X, F: Integer;
  Bitmap: TBitmap;

  function GetFrameNo(X: Integer): Integer;
  begin
    with TimeLine.TimeZoneProperty do
    begin
      Result := Trunc((X - R.Left - 1) / (FrameGap / FrameSkip));
      if (Result < 0) then Result := 0;
    end;
  end;
begin
  inherited;
  if ATrack = nil then exit;
  if ATrack.Mediaproperty = nil then exit;
  if ATrack.InPoint >= ATrack.OutPoint then exit;

  if CompositionBar = nil then exit;
  if CompositionBar.CompositionStyle = csCollapse then exit;
  with (CompositionBar as TVideoCompositionBar) do
    if DisplayStyle = vsNameOnly then exit;

  with ATrack.Mediaproperty.FBitmapInfoHeader do
    if (biWidth = 0) or (biHeight = 0) then exit;

  R := ClientRect;
  InflateRect(R, -1, -1);
  with TimeLine do
  begin
    R.Left  := GetXPosFromFrameNumber(ATrack.InPoint) - CompositionBarProperty.Width - 1;
    R.Right := GetXPosFromFrameNumber(ATrack.OutPoint) - CompositionBarProperty.Width - 1;
  end;
{  if R.Left < 0 then R.Left := -1;
  if R.Right > ClientWidth then R.Right := ClientWidth + 1; }
//  if R.Left >= R.Right then R.Right := R.Left + 1;
  if R.Left >= R.Right then exit;

  InflateRect(R, -1, -1);
  R.Top := R.Top + 15;

  H := R.Bottom - R.Top;
  with TimeLine do
    W := Round(H * AspectRatioX / AspectRatioY);

  IH := H;
  with ATrack.Mediaproperty.FBitmapInfoHeader do
    IW := Round(biWidth * (H / biHeight) * ATrack.Mediaproperty.PixelAspectRatio);
  if IW > W then
  begin
    IH := Round(H * (W / IW));
    IW := W;
  end;

  with TimeLine do
  begin
    with (CompositionBar as TVideoCompositionBar) do
    begin
      if (DisplayStyle in [vsHeadOnly, vsHeadTail]) then
      begin
        if R.Left + W >= 0 then
        begin
          X := R.Left;
          F := ATrack.InPoint - ATrack.OrgInPoint;
          if F >= 0 then
          begin
            Bitmap := ATrack.MediaProperty.Thumbnails[IH, F];
            if Bitmap <> nil then
            begin
              ACanvas.Brush.Color := clBlack;
              if X + W < R.Right then
              begin
                ACanvas.FillRect(Rect(X, R.Top, X + W, R.Top + H));
                BitBlt(ACanvas.Handle, X + (W - IW) div 2, R.Top + (H - IH) div 2, IW, IH, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
              end
              else
              begin
                ACanvas.FillRect(Rect(X, R.Top, R.Right, R.Top + H));
                BitBlt(ACanvas.Handle, X + (W - IW) div 2, R.Top + (H - IH) div 2, R.Right - X - (W - IW) div 2, IH, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
              end;

              // 레일위치이면 레일라인비트맵 조정
  //            if InRange(GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, X, X + W) then
                BitBlt(FRailLineBitmap.Canvas.Handle, 0, DisplayRect.Top - TimeZoneProperty.Height, 1, Self.ClientHeight, ACanvas.Handle, GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, 0, SRCCOPY);
            end
            else ATrack.FThumbnailThread.CreateThumbnail(F, IW, IH);
          end;
        end;
      end;

      if (DisplayStyle in [vsHeadTail]) then
      begin
        if R.Right - W <= FComposition.ClientWidth then
        begin
          X := R.Right - W;
          F := ATrack.InPoint - ATrack.OrgInPoint + GetFrameNo(X);
          if F >= 0 then
          begin
            Bitmap := ATrack.MediaProperty.Thumbnails[H, F];
            if Bitmap <> nil then
            begin
              ACanvas.Brush.Color := clBlack;
              if X + W < R.Right then
              begin
                ACanvas.FillRect(Rect(X, R.Top, X + W, R.Top + H));
                BitBlt(ACanvas.Handle, X + (W - IW) div 2, R.Top + (H - IH) div 2, IW, IH, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
              end
              else
              begin
                if X < R.Left then X := R.Left;
                ACanvas.FillRect(Rect(X, R.Top, R.Right, R.Top + H));
                BitBlt(ACanvas.Handle, X + (W - IW) div 2, R.Top + (H - IH) div 2, R.Right - X - (W - IW) div 2, IH, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
              end;

              // 레일위치이면 레일라인비트맵 조정
  //            if InRange(GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, X, X + W) then
                BitBlt(FRailLineBitmap.Canvas.Handle, 0, DisplayRect.Top - TimeZoneProperty.Height, 1, Self.ClientHeight, ACanvas.Handle, GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, 0, SRCCOPY);
            end
            else ATrack.FThumbnailThread.CreateThumbnail(F, IW, H);
          end;
        end;
      end;

      if (DisplayStyle in [vsFrames]) then
      begin
        X := R.Left;
        if X <= 0 then
          X := R.Left - (R.Left div (W + 1)) * (W + 1);
        F := ATrack.InPoint - ATrack.OrgInPoint;
        while (X < R.Right) and (X < FComposition.ClientWidth) {and (F < ATrack.MediaProperty.FrameCount)} do
        begin
          if (X + W + 1) < 0 then
          begin
            Inc(X, W + 1);
            Continue;
          end;

          F := ATrack.InPoint - ATrack.OrgInPoint + GetFrameNo(X);
          if F >= 0 then
          begin
            Bitmap := ATrack.MediaProperty.Thumbnails[H, F];
            if Bitmap <> nil then
            begin
              ACanvas.Brush.Color := clBlack;
              if X + W < R.Right then
              begin
                ACanvas.FillRect(Rect(X, R.Top, X + W, R.Top + H));
                BitBlt(ACanvas.Handle, X + (W - IW) div 2, R.Top + (H - IH) div 2, IW, IH, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
              end
              else
              begin
                ACanvas.FillRect(Rect(X, R.Top, R.Right, R.Top + H));
                BitBlt(ACanvas.Handle, X + (W - IW) div 2, R.Top + (H - IH) div 2, R.Right - X - (W - IW) div 2, IH, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
              end;

              // 레일위치이면 레일라인비트맵 조정
  //            if InRange(GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, X, X + W) then
                BitBlt(FRailLineBitmap.Canvas.Handle, 0, DisplayRect.Top - TimeZoneProperty.Height, 1, Self.ClientHeight, ACanvas.Handle, GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, 0, SRCCOPY);
            end
            else
            begin
              ATrack.FThumbnailThread.CreateThumbnail(F, IW, H);
              break;
            end;
          end;
          Inc(X, W + 1);
        end;
      end;
    end;

    if ATrack.Composition.FReInvalidated then
    begin
//      if InRange(GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, R.Left - 1, R.Right + 1) then
      begin
        ACanvas.Pen.Color := clRed;
        ACanvas.MoveTo(GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, Self.ClientRect.Top);
        ACanvas.LineTo(GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, Self.ClientRect.Bottom);
        ATrack.Composition.FReInvalidated := False;
      end;
    end;
  end;
end;

procedure TVideoComposition.Paint;
begin
  inherited;
end;

{ TAudioComposition }

constructor TAudioComposition.Create(AGroup: TGroup; AIndex: Integer);
begin
  inherited Create(AGroup, AIndex);
//  AGroup.TimeLine.AudioCompositionList.Add(Self);

  FWaveFormStyle      := wfConnectedLine;
  FWaveFormPenColor   := clGray;
  FWaveFormBrushColor := clDkGray;
end;

destructor TAudioComposition.Destroy;
{var
  ItemIndex: Integer; }
begin
{  ItemIndex := TimeLine.AudioCompositionList.IndexOf(Self);
  if ItemIndex >= 0 then
    TimeLine.AudioCompositionList.Delete(ItemIndex);  }

  inherited Destroy;
end;

procedure TAudioComposition.SetWaveFormStyle(Value: TWaveFormStyle);
begin
  if FWaveFormStyle <> Value then
  begin
    FWaveFormStyle := Value;
    TimeLine.DrawLinePrev;
    TimeLine.DrawRailPrev;
    Repaint;
    TimeLine.DrawLineNext;
    TimeLine.DrawRailNext;
  end;
end;

procedure TAudioComposition.SetWaveFormPenColor(Value: TColor);
begin
  if FWaveFormPenColor <> Value then
  begin
    FWaveFormPenColor := Value;
    TimeLine.DrawLinePrev;
    TimeLine.DrawRailPrev;
    Repaint;
    TimeLine.DrawLineNext;
    TimeLine.DrawRailNext;
  end;
end;

procedure TAudioComposition.SetWaveFormBrushColor(Value: TColor);
begin
  if FWaveFormBrushColor <> Value then
  begin
    FWaveFormBrushColor := Value;
    TimeLine.DrawLinePrev;
    TimeLine.DrawRailPrev;
    Repaint;
    TimeLine.DrawLineNext;
    TimeLine.DrawRailNext;
  end;
end;

procedure TAudioComposition.DrawMark(ACanvas: TCanvas);
begin
  inherited;
end;

procedure TAudioComposition.DrawTrack(ACanvas: TCanvas; ATrack: TTrack);
var
  R{, D}: TRect;
  {I, J, }C, W, H, {N, X, Y, }F, L, T, Z, LW, RW: Integer;
  StartIndex, EndIndex: Integer;
  D1, D2: Double;
//  AA: Double;

{  function ReadWaveformData(APData: Pointer; AChannel, ABlock: Integer): Double;
  var
    PX8: PByte;
    PX16: PSmallInt;
    PX24: PInt24;
    PX32: PInteger;
    PX64: PDouble;
  begin
    Result := 0;
    if APData = nil then exit;

    with ATrack.MediaProperty do
    begin
      case FWaveformFormat.wBitsPerSample of
        8:
          begin
//            Result := (Byte(APData[ABlock * FWaveformFormat.nChannels + AChannel]) - $80) shl 8
            PX8 := PByte(APData);
            Inc(PX8, ABlock * FWaveformFormat.nChannels + AChannel);
            Result := (PX8^ - $80) shl 24;
          end;
        16:
          begin
            PX16 := PSmallInt(APData); // AData : DATAchunk의 어드레스
            Inc(PX16, ABlock * FWaveformFormat.nChannels + AChannel);
            Result := PX16^ shl 16;
          end;
        24:
          begin
            PX24 := PInt24(APData); // AData : DATAchunk의 어드레스
            Inc(PX24, ABlock * FWaveformFormat.nChannels + AChannel);
            Result := (PX24^.vtSmallInt shl 16) + (PX24^.vtShortInt shl 8);
          end;
        32:
          begin
            PX32 := PInteger(APData); // AData : DATAchunk의 어드레스
            Inc(PX32, ABlock * FWaveformFormat.nChannels + AChannel);
            Result := PX32^;
          end;
         64:
          begin
            PX64 := PDouble(APData); // AData : DATAchunk의 어드레스
            Inc(PX64, ABlock * FWaveformFormat.nChannels + AChannel);
            Result := PX64^;
          end;
        else Result := 0;
      end;
    end;

//    if Result > $7FFF then Result := $7FFF;
//    if Result < -$8000 then Result := -$8000;
  end;}

  function GetSampleBlockFromXPos(ATrack: TTrack; X: Integer): Integer;
  var
    SamplesWidth: Integer;
    SamplesPerBolck: Integer;
    D: TRect;
  begin
    Result := 0;
    
    if not Assigned(ATrack) then exit;
    if not Assigned(ATrack.Mediaproperty) then exit;

    SamplesPerBolck := ATrack.Mediaproperty.SamplesPerBlock;
    with ATrack.Mediaproperty do
    begin
      D.Left  := TimeLine.GetXPosFromFrameNumber(ATrack.InPoint) - TimeLine.CompositionBarProperty.Width - 1;
      D.Right := TimeLine.GetXPosFromFrameNumber(ATrack.OutPoint) - TimeLine.CompositionBarProperty.Width - 1;

      Result := Trunc(SamplesPerBlock / (D.Right - D.Left) * X);
      if (Result < 0) then Result := 0;
    end;
  end;


  procedure DrawWave(AChannel: Word; ARect: TRect; AWidth, AHeight: Integer);
  var
    SamplesPerBlock: Integer;
    I, C, X, Y: Integer;
    D, S: TRect;
    V, T: Double;
    LevelDB: Double;
    PPre, PCur: TPoint;
    ConnectedFillPoints1: array of TPoint;
    ConnectedFillPoints2: array of TPoint;

    StartX, CenterY: Integer;
    StartBlockX: Integer;
    SamplesWidth: Integer;
    TotalWidth: Integer;
    TotalWaveformDuration: Double;
    TotalWaveformFileSize: Int64;
    TotalSamplesPerBlock: Integer;
    DrawPoints: array of TPoint;
    Flags: DWORD;
    TextRect: TRect;
    TextStr: String;
    Scale: Double;
  begin
    if AChannel >= ATrack.Mediaproperty.WaveformFormat.Format.nChannels then
      exit;

    SamplesPerBlock := ATrack.Mediaproperty.SamplesPerBlock;
    S := ARect;
    D := ARect;
    with ATrack.Mediaproperty do
    begin
      with TimeLine do
      begin
        S.Left  := GetXPosFromFrameNumber(0) - CompositionBarProperty.Width - 1;
        S.Right := GetXPosFromFrameNumber(MaxFrameNumber) - CompositionBarProperty.Width - 1;
        InflateRect(S, -1, 0);

        TotalWidth := S.Right - S.Left;
        if TotalWidth <= 0 then exit;

        S.Left  := GetXPosFromFrameNumber(ATrack.OrgInPoint - StartFrame) - CompositionBarProperty.Width - 1;
        S.Right := GetXPosFromFrameNumber(ATrack.OrgOutPoint) - CompositionBarProperty.Width - 1;
        InflateRect(S, -1, 0);

        SamplesWidth := S.Right - S.Left;
        if SamplesWidth <= 0 then exit;

        D.Left  := GetXPosFromFrameNumber(ATrack.InPoint) - CompositionBarProperty.Width - 1;
        D.Right := GetXPosFromFrameNumber(ATrack.OutPoint) - CompositionBarProperty.Width - 1;
        InflateRect(D, -1, 0);
      end;

      if (AChannel = ATrack.AudioChannel1) then
      begin
        // Left channel
        D.Bottom := ARect.Bottom - AHeight;
        if ATrack.Selected then
          ACanvas.Brush.Color := $008F9580
        else
          ACanvas.Brush.Color := $00D3D7BD;
      end
      else
      begin
        // Right channel
        D.Top := R.Top + AHeight;
        if ATrack.Selected then
          ACanvas.Brush.Color := $005E614D
        else
          ACanvas.Brush.Color := $00BBC19A;
      end;
      ACanvas.FillRect(D);

      // Center line
      CenterY := D.Top + (AHeight div 2);
      StartBlockX := (S.Left - D.Left) * (-1);
      if D.Left < 0 then StartX := D.Left * (-1)
      else StartX := 0;

      if AChannel = ATrack.AudioChannel1 then
      begin
        // Left channel
        ACanvas.Pen.Color := $00BBC19A;// $00D3D7BD;
      end
      else
      begin
        // Right channel
        ACanvas.Pen.Color := $00D3D7BD;
      end;

      ACanvas.MoveTo(D.Left, CenterY);
      ACanvas.LineTo(D.Right, CenterY);

      // Draw waveform
      ACanvas.Pen.Color   := WaveFormPenColor;
      ACanvas.Brush.Color := WaveFormBrushColor;

      with FWaveformFormat.Format, TimeLine do
      begin
        TotalWaveformDuration := FrameToSampleTime(MaxFrameNumber + 1, TimeZoneProperty.FFrameRate);
        TotalWaveformFileSize := Trunc(TotalWaveformDuration * (nSamplesPerSec * nChannels * FWaveformValidBitsPerSample / 8));
        TotalSamplesPerBlock  := TotalWaveformFileSize div nBlockAlign;
      end;

      case WaveFormStyle of
        // Connected line, fill
        wfConnectedLine, wfConnectedFill:
          begin
            SetLength(DrawPoints, AWidth + 2);
            DrawPoints[0] := Point(D.Left, CenterY);
            for I := 0 to AWidth - 1 do
            begin
              V := ReadWaveformStream(AChannel, Round(TotalSamplesPerBlock / TotalWidth * (I + StartBlockX + StartX)));
              Y := Trunc(V / WaveformMaxData[AChannel] * (AHeight div 2));
              X := D.Left + StartX + I;
              DrawPoints[I + 1] := Point(X, CenterY - Y);
            end;
            DrawPoints[AWidth + 1] := Point(D.Right, CenterY);

            if WaveFormStyle = wfConnectedLine then
              ACanvas.PolyLine(DrawPoints)
            else
              ACanvas.Polygon(DrawPoints);
          end;
        // Vertical line, fill
        wfVerticalLine, wfVerticalFill:
          begin
            ACanvas.MoveTo(D.Left + StartX, CenterY);
            ACanvas.LineTo(D.Left + StartX + AWidth, CenterY);

            SetLength(DrawPoints, AWidth + 2);
            DrawPoints[0] := Point(D.Left, CenterY);
            for I := 0 to AWidth - 1 do
            begin
              V := ReadWaveformStream(AChannel, Round(TotalSamplesPerBlock / TotalWidth * (I + StartBlockX + StartX)));
              Y := Trunc(V / WaveformMaxData[AChannel] * (AHeight div 2));
              X := D.Left + StartX + I;
              DrawPoints[I + 1] := Point(X, CenterY - Y);

              ACanvas.MoveTo(X, CenterY - Y);
              ACanvas.LineTo(X, CenterY);
            end;
            DrawPoints[AWidth + 1] := Point(D.Right, CenterY);

            if WaveFormStyle = wfVerticalFill then
              ACanvas.Polygon(DrawPoints);
          end;
        // Mirrored line, fill
        wfMirroredLine, wfMirroredFill:
          begin
            ACanvas.MoveTo(D.Left + StartX, CenterY);
            ACanvas.LineTo(D.Left + StartX + AWidth, CenterY);

            SetLength(DrawPoints, (AWidth * 2) + 2);
            DrawPoints[0] := Point(D.Left, CenterY);
            for I := 0 to AWidth - 1 do
            begin
              V := ReadWaveformStream(AChannel, Round(TotalSamplesPerBlock / TotalWidth * (I + StartBlockX + StartX)));
              Y := Trunc(V / WaveformMaxData[AChannel] * (AHeight div 2));
              X := D.Left + StartX + I;
              DrawPoints[(I * 2) + 1] := Point(X, CenterY - Y);
              DrawPoints[(I * 2) + 2] := Point(X, CenterY + Y);

              ACanvas.MoveTo(X, CenterY - Y);
              ACanvas.LineTo(X, CenterY + Y);
            end;
            DrawPoints[(AWidth * 2) + 1] := Point(D.Right, CenterY);

            if WaveFormStyle = wfMirroredFill then
              ACanvas.Polygon(DrawPoints);
          end;
      end;

      TextRect := ARect;
      ACanvas.Font.Assign(TimeLine.CompositionBarProperty.Font);
      if ATrack.Selected then
        ACanvas.Font.Color := clWhite
      else
        ACanvas.Font.Color := clBlack;
      ACanvas.Brush.Style := bsClear;// SetBkMode(ACanvas.Handle, TRANSPARENT);
      Flags := DT_SINGLELINE {or DT_NOCLIP }or DT_BOTTOM or DT_RIGHT;
      if (ATrack.AudioChannelStereo) then
      begin
        if (AChannel = ATrack.AudioChannel1) then
        begin
          TextStr := 'L';
          TextRect.Bottom := TextRect.Top + AHeight;
          TextRect.Top    := CenterY;
        end
        else
        begin
          TextStr := 'R';
          TextRect.Top    := CenterY;
        end;
      end
      else
      begin
        TextStr := Format('Channel %d', [ATrack.AudioChannel1 + 1]);
      end;
      if (TextRect.Bottom - TextRect.Top) >= ACanvas.TextHeight(TextStr) then
      begin
        TextRect.Right := TextRect.Left + ACanvas.TextWidth(TextStr);
        InflateRect(TextRect, 2, 0);

        if TextRect.Right > ARect.Right - 2 then
          TextRect.Right := ARect.Right - 2;

        DrawText(ACanvas.Handle, TextStr, Length(TextStr), TextRect, Flags);
      end;

exit;


      // Zigzag Line
{      ACanvas.MoveTo(D.Left, CenterY);
      for I := 0 to AWidth - 1 do
      begin
        V := ReadWaveformData(FWaveformData, AChannel, Trunc(SamplesPerBlock / (D.Right - D.Left) * I));
//        Y := Trunc(((V + FWaveformMaxAvailableSignedValue) * (H div 2)) / FWaveformUnsignedRange);
        Y := Trunc(V / WaveformMaxData[AChannel] * (AHeight div 2));//WaveFormatEx.nChannels));
//        if Y < 0 then ShowMessage(IntToStr(Y));

//        Y := D.Top + (AHeight div 2) - Trunc(V / WaveformMaxData[AChannel] * (AHeight div 2));
        X := D.Left + I;
        if X < 0 then Continue;
        if X > D.Right then break;
        if X > ATrack.Composition.ClientWidth then break;

        ACanvas.LineTo(X, D.Top + (AHeight div 2) + Y);
//        ACanvas.MoveTo(X, Y);
      end;  }

      PPre := Point(ARect.Left, D.Top + (AHeight div 2));

      SetLength(ConnectedFillPoints1, W + 2);
      SetLength(ConnectedFillPoints2, W + 3);
      ConnectedFillPoints1[0] := PPre;
      ConnectedFillPoints2[0] := PPre;
	Scale := FWaveformMaxAvailableSignedValue / 2;
      // Vertical Line
      for I := 0 to W - 1 do
      begin
        try
          V := ReadWaveformStream(AChannel, Trunc(SamplesPerBlock / AWidth * I));
{          if (V > 0) then
          begin
            LevelDB := V / Scale;
//          Y := Trunc(WaveformData[I, StartIndex + Trunc((N - StartIndex - EndIndex) / W) * J] / WaveformMaxData[I] * (H div 2));
//          Y := Trunc(WaveformData[I, Trunc(N / W) * J] / WaveformMaxData[I] * (H div WaveformFormat.nChannels));

//          Y := Trunc(V / WaveformMaxData[AChannel] * (AHeight div 2));//WaveFormatEx.nChannels));
          Y := Trunc((1.0 - Power(10, -1.0 * (V / Scale))) * (AHeight div 2));
          end
          else if (V < 0) then
          begin
            LevelDB := V / Scale;
//          Y := Trunc(WaveformData[I, StartIndex + Trunc((N - StartIndex - EndIndex) / W) * J] / WaveformMaxData[I] * (H div 2));
//          Y := Trunc(WaveformData[I, Trunc(N / W) * J] / WaveformMaxData[I] * (H div WaveformFormat.nChannels));

//          Y := Trunc(V / WaveformMaxData[AChannel] * (AHeight div 2));//WaveFormatEx.nChannels));
          Y := Trunc((1.0 - Power(10, -1.0 * (V / Scale))) * (AHeight div 2));
          end
          else Continue; }

          Y := Trunc(V / WaveformMaxData[AChannel] * (AHeight div 2));//WaveFormatEx.nChannels));

//        Y := Trunc(((V + FWaveformMaxAvailableSignedValue) * (AHeight div 2)) / FWaveformUnsignedRange);

//          Z := StartIndex + Trunc((N - StartIndex - EndIndex) / W) * J;
//          if InRange(Z, Low(WaveformData[I]), High(WaveformData[I])) then
//          Y := Trunc(WaveformData[I, Z] / WaveformMaxData[I] * (H div 2))
//          else Y := 0;
//            D1 := WaveformData[I, StartIndex + Trunc((N - StartIndex - EndIndex) / W) * J];
//          else D1 := 0;
//          D2 := WaveformMaxData[I] * (H div 2);
{          if D2 <> 0 then }//Y := Trunc(D1 / D2);
        except
          Y := 1;
        end;
        X := ARect.Left + I;
        if (X < 0) or (X < D.Left) then Continue;
        if (X > D.Right) or (X > ATrack.Composition.ClientWidth)  then
        begin
          break;
        end;

        PCur := Point(X, D.Top + (AHeight div 2) - Y);
        ConnectedFillPoints1[I + 1] := PCur;

        if Y >= 0 then
        begin
//        ConnectedFillPoints1[I + 1] := PCur;
        end
        else
        begin
//        ConnectedFillPoints1[I + 1] := Point(X, D.Top + (AHeight div 2));
//        ConnectedFillPoints2[I + 1] := PCur;
        end;

//        SetPolyFillMode(ACanvas.Handle, WINDING);
        // Mirrored Fill
//        ACanvas.Polygon([PPre, PCur, Point(X, D.Top + (AHeight div 2) + Y)]);
        // Vertical Fill
//        ACanvas.Polygon([PPre, PCur, Point(X, D.Top + (AHeight div 2))]);


        // Mirrored Line
//        ACanvas.MoveTo(X, D.Top + (AHeight div 2) - Y);//WaveFormatEx.nChannels) - Y);
//        ACanvas.LineTo(X, D.Top + (AHeight div 2) + Y);//WaveFormatEx.nChannels) + Y);

        // Vertical Line
{        if Y >= 0 then
        begin
          ACanvas.MoveTo(PCur.X, PCur.Y);//WaveFormatEx.nChannels) - Y);
          ACanvas.LineTo(X, D.Top + (AHeight div 2));//WaveFormatEx.nChannels) + Y);
        end
        else
        begin
          ACanvas.MoveTo(X, D.Top + (AHeight div 2));//WaveFormatEx.nChannels) - Y);
          ACanvas.LineTo(PCur.X, PCur.Y);//WaveFormatEx.nChannels) + Y);
        end; }

        // Connected Line
        ACanvas.MoveTo(PPre.X, PPre.Y);
        ACanvas.LineTo(PCur.X, PCur.Y);//WaveFormatEx.nChannels) - Y);

        PPre := PCur;

//        if Y >= 0 then
//        begin
//          ACanvas.MoveTo(X, D.Top + (AHeight div 2) - Y);//WaveFormatEx.nChannels) - Y);
//          ACanvas.LineTo(X, D.Top + (AHeight div 2));//WaveFormatEx.nChannels) + Y);
//        end
//        else
//        begin
//          ACanvas.MoveTo(X, D.Top + (AHeight div 2));//WaveFormatEx.nChannels) - Y);
//          ACanvas.LineTo(X, D.Top + (AHeight div 2) + Y);//WaveFormatEx.nChannels) + Y);
//        end;
//        ACanvas.MoveTo(X, Y);
      end;

      ACanvas.Brush.Color := clRed;
        ConnectedFillPoints1[W + 1] := Point(ARect.Left + W , D.Top + (AHeight div 2));
//        ConnectedFillPoints1[W + 2] := Point(ARect.Left , D.Top + (AHeight div 2));
//      ACanvas.Polygon(ConnectedFillPoints1); 

{  if ATrack.Selected then
  begin
    ACanvas.Brush.Color := $005E614D;
    ACanvas.Font.Color  := clWhite;
  end
  else
  begin
    ACanvas.Brush.Color := $00BBC19A;
    ACanvas.Font.Color  := clBlack;
  end;
  ACanvas.FillRect(T); }

//      zoom := FZoomSpin * 0.01; }

{      L := -1;
      T := -1;
      for J := 1 to Length(FWaveformData[I]) - 1 do
      begin
        Y := Round(FWaveformData[I, StartIndex + J] * H / MaxData);
        X := Round((J * W) / (Length(FWaveformData[I])));
  //      Canvas.MoveTo(FOx + j,FOy - y);
  //      Canvas.MoveTo(FOx + i,FOy - y);
  //      Canvas.LineTo(FOx, (FOy));
  //      Canvas.LineTo((FOx + i) div 2 ,FOy - y);
        if D.Left + X > D.Right then break;
        if (L <> D.Left + X) or (T <> D.Top + Y) then
        begin
        ACanvas.LineTo(D.Left + X, D.Top + Y);
        L := D.Left + X;
        T := D.Top + Y;
        end;
      end; }
    end;
  end;

begin
  inherited;
  if ATrack = nil then exit;
  if ATrack.Mediaproperty = nil then exit;
  if ATrack.InPoint >= ATrack.OutPoint then exit;

  if CompositionBar = nil then exit;
  if CompositionBar.CompositionStyle = csCollapse then exit;
  with (CompositionBar as TAudioCompositionBar) do
    if DisplayStyle = asNameOnly then exit;

  with ATrack.Mediaproperty.WaveformFormat.Format do
    if ((wFormatTag <> WAVE_FORMAT_PCM) and (wFormatTag <> WAVE_FORMAT_EXTENSIBLE)) or
       (nChannels <= 0) then exit;

  R := ClientRect;
  InflateRect(R, -1, -1);
  with ATrack.Mediaproperty do
    with TimeLine do
    begin
      R.Left  := GetXPosFromFrameNumber(ATrack.InPoint) - CompositionBarProperty.Width - 2;
      R.Right := GetXPosFromFrameNumber(ATrack.OutPoint) - CompositionBarProperty.Width - 2;
    end;
  if R.Left < 0 then R.Left := -1;
  if R.Right > ClientWidth then R.Right := ClientWidth + 1;
//  if R.Left >= R.Right then R.Right := R.Left + 1;
  if R.Left >= R.Right then exit;

  InflateRect(R, -1, -1);
  R.Top := R.Top + 15;
  W := (R.Right - R.Left + 1);
  if ATrack.AudioChannelStereo then
  begin
    H := (R.Bottom - R.Top) div 2;//WaveFormatEx.nChannels;
    if H < 2 then exit;

    DrawWave(ATrack.AudioChannel1, R, W, H);
    DrawWave(ATrack.AudioChannel2, R, W, H);
  end
  else
  begin
    H := (R.Bottom - R.Top);
    if H < 2 then exit;

    DrawWave(ATrack.AudioChannel1, R, W, H);
  end;

{  with ATrack.Mediaproperty.WaveformFormat, TimeLine.TimeZoneProperty do
  begin
    StartIndex := Trunc((ATrack.Inpoint - ATrack.OrgInPoint) / FrameRate * nSamplesPerSec);
    EndIndex := Trunc((ATrack.OrgOutpoint - ATrack.OutPoint) / FrameRate * nSamplesPerSec);
  end; }



{  with ATrack.Mediaproperty do
    for I := 0 to 2 - 1 do //WaveFormatEx.nChannels - 1 do
    begin
      D := R;
      with TimeLine do
      begin
        D.Left  := GetXPosFromFrameNumber(ATrack.InPoint) - CompositionBarProperty.Width - 1;
        D.Right := GetXPosFromFrameNumber(ATrack.OutPoint) - CompositionBarProperty.Width - 1;
        InflateRect(D, -1, 0);
      end;
      if I = 0 then
      begin
        // Left channel
        D.Bottom := R.Bottom - H;
        if ATrack.Selected then
          ACanvas.Brush.Color := $008F9580
        else
          ACanvas.Brush.Color := $00D3D7BD;
      end
      else
      begin
        // Right channel
        D.Top := R.Top + H;
        if ATrack.Selected then
          ACanvas.Brush.Color := $005E614D
        else
          ACanvas.Brush.Color := $00BBC19A;
      end;
      ACanvas.FillRect(D);

{      ACanvas.MoveTo(D.Left, D.Top + H div 2);
      ACanvas.LineTo(D.Right, D.Top + H div 2); }
//      MaxData := Max(Abs(MaxValue(FWaveformData[I])), Abs(MinValue(FWaveformData[I])));

//      StartIndex := 0;

//      N := Length(FWaveformData[I]);
{  N := ATrack.Mediaproperty.FSamplesPerBlock;

//      SampleVol := n;
      // Target로 된다 Wave데이타가 그래프보다 작은 때
  //    if n > FGWidth then n:= FGWidth;
  //  	if n > FGWidth then n:= FGWidth;
//      DivideAverage := SampleVol div n;
//      M := FMaxData;
      // Wave 파일에 의해서는 최후등 제로데이타가  꽤?구 경우가 있고、
      // 그 때는 FMaxData가 제로가 되고 말고、부동 소수점의 EZeroDivide가 생기다
      // 그 기원을 피한다。
//      if MaxData = 0.0 then MaxData := 1.0;

      ACanvas.Pen.Color := clGray;

{      // Zigzag Line
      ACanvas.MoveTo(D.Left, D.Top + (H div 2));
      for J := 0 to W - 1 do
      begin
        Y := D.Top + (H div 2) - Round(FWaveformData[I, Round(N / W) * J] / MaxData * (H div 2));
        X := D.Left + J;
        if X < 0 then Continue;
        if X > D.Right then break;

        ACanvas.LineTo(X, Y);
      end; }

      // Vertical Line
{      for J := 0 to W - 1 do
      begin
        try
            AA := ReadWaveformData(FWaveformData, I, Trunc(N / W * J));
//          Y := Trunc(WaveformData[I, StartIndex + Trunc((N - StartIndex - EndIndex) / W) * J] / WaveformMaxData[I] * (H div 2));
//          Y := Trunc(WaveformData[I, Trunc(N / W) * J] / WaveformMaxData[I] * (H div WaveformFormat.nChannels));
          Y := Trunc(AA / WaveformMaxData[I] * (H div 2));//WaveFormatEx.nChannels));
//          Z := StartIndex + Trunc((N - StartIndex - EndIndex) / W) * J;
//          if InRange(Z, Low(WaveformData[I]), High(WaveformData[I])) then
//          Y := Trunc(WaveformData[I, Z] / WaveformMaxData[I] * (H div 2))
//          else Y := 0;
//            D1 := WaveformData[I, StartIndex + Trunc((N - StartIndex - EndIndex) / W) * J];
//          else D1 := 0;
//          D2 := WaveformMaxData[I] * (H div 2);
{          if D2 <> 0 then }//Y := Trunc(D1 / D2);
{        except
          Y := 1;
        end;
        X := R.Left + J;
        if (X < 0) or (X < D.Left) then Continue;
        if (X > D.Right) or (X > ATrack.Composition.ClientWidth)  then
        begin
          break;
        end;

        ACanvas.MoveTo(X, D.Top + (H div 2) - Y);//WaveFormatEx.nChannels) - Y);
        ACanvas.LineTo(X, D.Top + (H div 2) + Y);//WaveFormatEx.nChannels) + Y);
//        ACanvas.MoveTo(X, Y);
      end;

      if I = 0 then
      begin
        // Left channel
        ACanvas.Pen.Color := $00BBC19A;// $00D3D7BD;
      end
      else
      begin
        // Right channel
        ACanvas.Pen.Color := $00D3D7BD;
      end;

      ACanvas.MoveTo(D.Left, D.Top + (H div 2));
      ACanvas.LineTo(D.Right, D.Top + (H div 2));
{  if ATrack.Selected then
  begin
    ACanvas.Brush.Color := $005E614D;
    ACanvas.Font.Color  := clWhite;
  end
  else
  begin
    ACanvas.Brush.Color := $00BBC19A;
    ACanvas.Font.Color  := clBlack;
  end;
  ACanvas.FillRect(T); }

//      zoom := FZoomSpin * 0.01; }

{      L := -1;
      T := -1;
      for J := 1 to Length(FWaveformData[I]) - 1 do
      begin
        Y := Round(FWaveformData[I, StartIndex + J] * H / MaxData);
        X := Round((J * W) / (Length(FWaveformData[I])));
  //      Canvas.MoveTo(FOx + j,FOy - y);
  //      Canvas.MoveTo(FOx + i,FOy - y);
  //      Canvas.LineTo(FOx, (FOy));
  //      Canvas.LineTo((FOx + i) div 2 ,FOy - y);
        if D.Left + X > D.Right then break;
        if (L <> D.Left + X) or (T <> D.Top + Y) then
        begin
        ACanvas.LineTo(D.Left + X, D.Top + Y);
        L := D.Left + X;
        T := D.Top + Y;
        end;
      end; }
{    end; }
end;

procedure TAudioComposition.Paint;
begin
  inherited;
end;

{ TTimecodeBar }

constructor TTimecodeBar.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;

  FTimecodePanel := TWMPanel.Create(Self);
  FTimecodePanel.Parent := Self;
  FTimecodePanel.Color  := $00A6A6A6;
  FTimecodePanel.ColorHighLight := $0069615E;
  FTimecodePanel.ColorShadow    := $0069615E;
  FTimecodePanel.Caption := FrameToTimeCode(FTimeLine.FrameNumber, FTimeLine.TimeZoneProperty.FrameRate);
  FTimecodePanel.Font.Assign(FTimeLine.CompositionBarProperty.TimecodeBarFont);
  FTimecodePanel.OnMouseDown := TimecodePanelMouseDown;
  FTimecodePanel.OnMouseMove := TimecodePanelMouseMove;
  FTimecodePanel.OnMouseUp := TimecodePanelMouseUp;

  FTimecodeEdit := TInplaceEdit.Create(Self);
  FTimecodeEdit.Parent := Self;
  FTimecodeEdit.EditFormat := '99:99:99:99';
  FTimecodeEdit.BorderStyle := bsNone;
  FTimecodeEdit.Color := $00A6A6A6;
  FTimecodeEdit.Ctl3D := False;
  FTimecodeEdit.Font.Assign(FTimeLine.CompositionBarProperty.TimecodeBarFont);
  FTimecodeEdit.Text := FTimecodePanel.Caption;
  FTimecodeEdit.OnMouseMove := TimecodeEditMouseMove;
  FTimecodeEdit.OnExit := TimecodeEditExit;
  FTimecodeEdit.OnKeyPress := TimecodeEditKeyPress;
  FTimecodeEdit.Hide; 

  FSnapButton := TWMImageSpeedButton.Create(Self);
  FSnapButton.Parent := Self;
  FSnapButton.AutoSize := True;
  FSnapButton.AllowAllUp := True;
  FSnapButton.GroupIndex := 1;
  FSnapButton.Transparent := True;
  FSnapButton.Hint := LoadResString(@SSnapHint);
  FSnapButton.EnableBitmap.Bitmap.LoadFromResourceName(HInstance, 'SNAP_ENABLE');
  FSnapButton.OverBitmap.Bitmap.LoadFromResourceName(HInstance, 'SNAP_OVER');
  FSnapButton.DownBitmap.Bitmap.LoadFromResourceName(HInstance, 'SNAP_DOWN');
  FSnapButton.DisableBitmap.Bitmap.LoadFromResourceName(HInstance, 'SNAP_DISABLE');
  FSnapButton.Picture.Assign(FSnapButton.EnableBitmap);
  FSnapButton.Down := ATimeLine.TimeZoneProperty.Snap;
  FSnapButton.OnClick := SnapButtonClick;
end;

destructor TTimecodeBar.Destroy;
begin
  FSnapButton.Free;
  FTimecodeEdit.Free;
  FTimecodePanel.Free;
  inherited Destroy;
end;

procedure TTimecodeBar.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
end;

procedure TTimecodeBar.SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
var
  R: TRect;
begin
  inherited SetBounds(ALeft, ATop, AWidth, AHeight);
  R := ClientRect;
  AdjustClientRect(R);
end;

procedure TTimecodeBar.AdjustClientRect(var Rect: TRect);
var
  L, T: Integer;
begin
  inherited AdjustClientRect(Rect);

  with TimeLine do
  begin
    if FTimecodePanel <> nil then
    begin
      L := (CompositionBarProperty.Width - 72) - 6;
      T := (TimeZoneProperty.Height - 20 - 2) div 2;
      FTimecodePanel.SetBounds(L, T, 72, 20);
    end;

    if FTimecodeEdit <> nil then
    begin
      L := (CompositionBarProperty.Width - 67) - 8;
      T := (TimeZoneProperty.Height - 14 - 2) div 2;
      FTimecodeEdit.SetBounds(L, T, 67, 14);
    end;

    if FSnapButton <> nil then
    begin
      L := 6;
      T := (TimeZoneProperty.Height - FSnapButton.Height - 2) div 2;
      FSnapButton.SetBounds(L, T, FSnapButton.Width, FSnapButton.Height);
    end;
  end;
end;

procedure TTimecodeBar.SetFrameNumber(const Value: Integer);
begin
//  if FFrameNumber <> Value then
  begin
    FFRameNumber := Value;
    FTimecodePanel.Caption  := FrameToTimeCode(Value + 1, TimeLine.TimeZoneProperty.FrameRate);
    FTimecodeEdit.Text      := FTimecodePanel.Caption;
  end;
end;

procedure TTimecodeBar.Paint;
var
  R: TRect;
  I: Integer;
begin
  inherited;
  R := ClientRect;

  // Panel Fill Rect
  Canvas.Brush.Color := TimeLine.CompositionBarProperty.Color;
//  Canvas.Brush.Color := $00595959;
  Canvas.FillRect(R);

//  Canvas.Pen.Color := $00828C8E;
  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
  Canvas.MoveTo(R.Left, R.Bottom - 1);
  Canvas.LineTo(R.Right, R.Bottom - 1);

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom - 1);
end;

function TTimecodeBar.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure TTimecodeBar.TimecodePanelMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
//  if FTimecodeEdit <> nil then FTimecodeEdit.Show;
end;

procedure TTimecodeBar.TimecodePanelMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
//  TimeLine.MouseMove();
end;

procedure TTimecodeBar.TimecodePanelMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  if FTimecodeEdit <> nil then
  begin
    FTimecodeEdit.Show;
    FTimecodeEdit.SetFocus;
  end;
end;

procedure TTimecodeBar.TimecodeEditMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
end;

procedure TTimecodeBar.TimecodeEditExit(Sender: TObject);
begin
  if FTimecodeEdit <> nil then
  begin
    FTimecodeEdit.Hide;
  end;
end;

procedure TTimecodeBar.TimecodeEditKeyPress(Sender: TObject; var Key: Char);
var
  Hour, Minute, Second, Frame: Integer;
begin
  if (FTimecodeEdit <> nil) then
  begin
    if (Key = #13) then
    begin
      with TimeLine do
      begin
        if not FrameSelectEnabled then exit;

        try
          if IsValidTimeCode(FTimecodeEdit.Text, TimeZoneProperty.FrameRate) then
            FrameNumber := TimeCodeToFrame(FTimecodeEdit.Text, TimeZoneProperty.FrameRate) - 1
          else
          begin
            Hour   := StrToInt(Copy(FTimecodeEdit.Text, 1, 2));
            Minute := StrToInt(Copy(FTimecodeEdit.Text, 4, 2));
            Second := StrToInt(Copy(FTimecodeEdit.Text, 7, 2));
            Frame  := StrToInt(Copy(FTimecodeEdit.Text, 10, 2));

            FrameNumber := TimeCodeToFrame(FTimecodeEdit.Text, TimeZoneProperty.FrameRate) - 1;
          end;
          if Assigned(FOnFrameNumberSelectedEvent) then FOnFrameNumberSelectedEvent(TimeLine, FrameNumber);
        except
        end;
        FTimecodeEdit.Text := FrameToTimeCode(FrameNumber + 1, TimeZoneProperty.FrameRate);
      end;
      TimeLine.SetFocus;
      Key := #0;
    end;
  end;
end;

procedure TTimecodeBar.SnapButtonClick(Sender: TObject);
begin
  if FSnapButton <> nil then
  begin
    TimeLine.TimeZoneProperty.Snap := FSnapButton.Down;
//    FTimeLine.Invalidate;
  end;
end;

procedure TTimecodeBar.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TTimecodeBar.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseMove(Shift, P.X, P.Y);
end;

procedure TTimecodeBar.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseUp(Button, Shift, P.X, P.Y);
end;

procedure TTimecodeBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 0;
end;

{ TGroupBar }

constructor TGroupBar.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;
end;

destructor TGroupBar.Destroy;
begin
  inherited Destroy;
end;

procedure TGroupBar.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
end;

procedure TGroupBar.Paint;
var
  R: TRect;
begin
  inherited;
end;

procedure TGroupBar.SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
begin
  inherited SetBounds(ALeft, ATop, AWidth, AHeight);
  AdjustComposition;
end;

procedure TGroupBar.AdjustComposition;
begin
end;

function TGroupBar.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure TGroupBar.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TGroupBar.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseMove(Shift, P.X, P.Y);
end;

procedure TGroupBar.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseUp(Button, Shift, P.X, P.Y);
end;

procedure TGroupBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 0;
end;

procedure TGroupBar.CMDrag(var Message: TCMDrag);
begin
  inherited;
  TimeLine.CMDrag(Message);
end;

{ TVideoGroupBar }

constructor TVideoGroupBar.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
end;

destructor TVideoGroupBar.Destroy;
begin
  inherited Destroy;
end;

procedure TVideoGroupBar.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
end;

procedure TVideoGroupBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
begin
  inherited;
  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if VideoCompositionList.Count > 0 then
      if VideoCompositionBars[VideoCompositionList.Count - 1] <> nil then R.Bottom := VideoCompositionBars[VideoCompositionList.Count - 1].Top;

  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
//  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom);
  Message.Result := 0;
end;

procedure TVideoGroupBar.Paint;
var
  R: TRect;
begin
  inherited;
  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if VideoCompositionList.Count > 0 then
      if VideoCompositionBars[VideoCompositionList.Count - 1] <> nil then
        R.Bottom := VideoCompositionBars[VideoCompositionList.Count - 1].Top;

  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
//  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom);
end;

procedure TVideoGroupBar.AdjustComposition;
var
  R: TRect;
  I: Integer;
  Panel: TVideoCompositionBar;
  PanelTop, PanelHeight: Integer;
begin
  if TimeLine.VideoCompositionList.Count <= 0 then exit;

  if ClientHeight > TimeLine.GetVideoCompositionBarHeight then
    PanelTop := ClientHeight - TimeLine.VideoGroup.VScrollPos - 1
  else PanelTop := TimeLine.GetVideoCompositionBarHeight - TimeLine.VideoGroup.VScrollPos;// - 1;

  for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
  begin
    if TimeLine.VideoCompositionBars[I] = nil then Continue;

    Panel := TimeLine.VideoCompositionBars[I];
    Panel.Width := ClientWidth;
//    Panel.Height := PanelHeight;
    Panel.Left := 0;
    Panel.Top := PanelTop - Panel.Height + 1;// - I;
    PanelTop := Panel.Top;
//    Panel.Paint;
  R := Panel.ClientRect;
  Panel.AdjustClientRect(R);

  end;
end;

{ TAudioGroupBar }

constructor TAudioGroupBar.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
end;

destructor TAudioGroupBar.Destroy;
begin
  inherited Destroy;
end;

procedure TAudioGroupBar.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
end;

procedure TAudioGroupBar.Paint;
var
  R: TRect;
begin
  inherited;
  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if AudioCompositionList.Count > 0 then
      if AudioCompositionBars[AudioCompositionList.Count - 1] <> nil then
        R.Top := AudioCompositionBars[AudioCompositionList.Count - 1].Top + AudioCompositionBars[AudioCompositionList.Count - 1].Height;

  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
//  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom);
end;

procedure TAudioGroupBar.AdjustComposition;
var
  R: TRect;
  I: Integer;
  Panel: TAudioCompositionBar;
  PanelTop, PanelHeight: Integer;
begin
  if TimeLine.AudioCompositionList.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoGroup.ClientHeight + FVideoCompositionList.Count - 1) div FVideoCompositionList.Count;
  PanelTop := -TimeLine.AudioGroup.VScrollPos;

  for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
  begin
    if TimeLine.AudioCompositionBars[I] = nil then Continue;
    
    Panel := TimeLine.AudioCompositionBars[I];
    Panel.Width := ClientWidth;
//    Panel.Height := PanelHeight;
    Panel.Left := 0;
    Panel.Top := PanelTop;
    PanelTop := Panel.Top + Panel.Height - 1;// + I;
//    Panel.Paint;
  R := Panel.ClientRect;
  Panel.AdjustClientRect(R);

  end;
end;

procedure TAudioGroupBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
begin
  inherited;
  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if AudioCompositionList.Count > 0 then
      if (AudioCompositionBars[AudioCompositionList.Count - 1] <> nil) then
        R.Top := AudioCompositionBars[AudioCompositionList.Count - 1].Top + AudioCompositionBars[AudioCompositionList.Count - 1].Height;

  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
//  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom);
  Message.Result := 0;
end;

{ TCompositionBar }

constructor TCompositionBar.Create(AGroupBar: TGroupBar; AIndex: Integer);
begin
  inherited Create(AGroupBar);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := AGroupBar.TimeLine;
  FGroupBar := AGroupBar;

  Parent := AGroupBar;
  FIndex := AIndex;

  Height := FTimeLine.CompositionBarProperty.MinHeight;

  if (FGroupBar is TVideoGroupBar) then FName := Format('비디오 %d', [AIndex + 1])
  else if (FGroupBar is TAudioGroupBar) then FName := Format('오디오 %d', [AIndex + 1]);
  FTrackOutput := True;
  FTrackLock := False;
  FSelected := False;
  FCompositionStyle := csExpand;
  FSaveHeight := Height;
  FColor := FTimeLine.CompositionBarProperty.Color;
  FSelectedColor := FTimeLine.CompositionBarProperty.SelectedColor;
  FNameTextColor := FTimeLine.CompositionBarProperty.Font.Color;

  FExpandButton := TImage.Create(Self);
  FExpandButton.Parent := Self;
  FExpandButton.AutoSize := True;
  FExpandButton.Transparent := True;
  FExpandButton.Hint := LoadResString(@SExpandHint);
  FExpandButton.Picture.Bitmap.LoadFromResourceName(HInstance, 'EXPAND_BUTTON');
  FExpandButton.OnMouseDown := ExpandButtonMouseDown;
  FExpandButton.OnMouseMove := ExpandButtonMouseMove;
  FExpandButton.OnMouseUp := ExpandButtonMouseUp;

  FTrackOutputButton := TImage.Create(Self);
  FTrackOutputButton.Parent := Self;
  FTrackOutputButton.AutoSize := True;
  FTrackOutputButton.Transparent := True;
  FTrackOutputButton.Hint := LoadResString(@STrackOutputHint);
//  FTrackOutputButton.Picture.Bitmap.LoadFromResourceName(HInstance, 'TRACKOUTPUT_ENABLE');
  FTrackOutputButton.OnMouseDown := TrackOutputButtonMouseDown;
  FTrackOutputButton.OnMouseMove := TrackOutputButtonMouseMove;
  FTrackOutputButton.OnMouseUp := TrackOutputButtonMouseUp;

  FLockButton := TImage.Create(Self);
  FLockButton.Parent := Self;
  FLockButton.AutoSize := True;
  FLockButton.Transparent := True;
  FLockButton.Hint := LoadResString(@STrackLockHint);
  FLockButton.Picture.Bitmap.LoadFromResourceName(HInstance, 'TRACKLOCK_DISABLE');
  FLockButton.OnMouseDown := LockButtonMouseDown;
  FLockButton.OnMouseMove := LockButtonMouseMove;
  FLockButton.OnMouseUp := LockButtonMouseUp;

  FDisplayButton := TWMImageSpeedButton.Create(Self);
  FDisplayButton.Parent := Self;
  FDisplayButton.AutoSize := True;
//  FDisplayButton.PushStyle := psCheck;
  FDisplayButton.Transparent := True;
  FDisplayButton.Hint := LoadResString(@SDisplayStyleHint);
//  FDisplayButton.Down := ATimeLine.TimeZoneProperty.Snap;
  FDisplayButton.OnMouseDown := DisplayButtonMouseDown;
  FDisplayButton.OnMouseMove := DisplayButtonMouseMove;
  FDisplayButton.OnMouseUp := DisplayButtonMouseUp;
  FDisplayButton.OnClick := DisplayButtonClick;
end;

destructor TCompositionBar.Destroy;
begin
  FDisplayButton.Free;
  FLockButton.Free;
  FTrackOutputButton.Free;
  FExpandButton.Free;
  inherited Destroy;
end;

procedure TCompositionBar.SetName(Value: String);
begin
  if FName <> Value then
  begin
    if Value = '' then
    begin
      if (GroupBar is TVideoGroupBar) then FName := Format('비디오 %d', [Index + 1])
      else if (GroupBar is TAudioGroupBar) then FName := Format('오디오 %d', [Index + 1]);
    end
    else FName := Value;
    Repaint;
  end;
end;

procedure TCompositionBar.SetTrackOutput(Value: Boolean);
var
  ResName: String;
begin
  if FTrackOutput <> Value then
  begin
    FTrackOutput := Value;
  end;
end;

procedure TCompositionBar.SetTrackLock(Value: Boolean);
var
  ResName: String;
  I: Integer;
begin
  if FTrackLock <> Value then
  begin
    if Value then
    begin
      Selected := False;
      if (Composition <> nil) then
      begin
        Composition.GapInPoint := 0;
        Composition.GapOutPoint := 0;
        Composition.TrackSeletedAll(False);
//        for I := 0 to Composition.Tracks.Count - 1 do
//          if Composition.Tracks[I].Selected then Composition.Tracks[I].Selected := False;
      end;
    end;

    FTrackLock := Value;
    case Value of
      True: ResName := 'TRACKLOCK_ENABLE';
      False: ResName := 'TRACKLOCK_DISABLE';
    end;
    FLockButton.Picture.Bitmap.LoadFromResourceName(HInstance, ResName);

    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TCompositionBar.SetSelected(Value: Boolean);
var
  I: Integer;
begin
  if FSelected <> Value then
  begin
    FSelected := Value;

    if FSelected then
    begin
      if GroupBar is TVideoGroupBar then
      begin
        TimeLine.FSelectedVideoCompositionBar := Self;
        for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
          if (TimeLine.VideoCompositionBars[I] <> nil) and
             (TimeLine.VideoCompositionBars[I] <> Self) then
            TimeLine.VideoCompositionBars[I].Selected := False;
      end
      else if GroupBar is TAudioGroupBar then
      begin
        TimeLine.FSelectedAudioCompositionBar := Self;
        for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
          if (TimeLine.AudioCompositionBars[I] <> nil) and
             (TimeLine.AudioCompositionBars[I] <> Self) then
            TimeLine.AudioCompositionBars[I].Selected := False;
      end;
    end
    else
    begin
      if GroupBar is TVideoGroupBar then
        TimeLine.FSelectedVideoCompositionBar := nil;

      if GroupBar is TAudioGroupBar then
        TimeLine.FSelectedAudioCompositionBar := nil;
    end;

    Repaint;
//    TimeLine.ViewAreaRepaint;
  end;

end;

procedure TCompositionBar.SetCompositionStyle(Value: TCompositionStyle);
var
  ResName: String;
begin
  if FCompositionStyle <> Value then
  begin
    FCompositionStyle := Value;
    if FCompositionStyle = csCollapse then
    begin
      FSaveHeight := Height;
      Height := TimeLine.CompositionBarProperty.CaptionHeight;
      ResName := 'COLLASPE_BUTTON';
    end
    else
    begin
      Height := FSaveHeight;
      ResName := 'EXPAND_BUTTON';
    end;
    FExpandButton.Picture.Bitmap.LoadFromResourceName(HInstance, ResName);

    if Composition <> nil then
    begin
      Composition.Height := Height;
      Composition.Group.AdjustComposition;
//      Composition.Invalidate;
    end;

    GroupBar.AdjustComposition;
//    GroupBar.Repaint;
    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TCompositionBar.SetHeight(Value: Integer);
begin
  if FHeight <> Value then
  begin
    inherited Height := Value;
    FHeight := Value;
    if FComposition <> nil then
    begin
      FComposition.Height := Value;
      FComposition.Group.AdjustComposition;
    end;
    GroupBar.AdjustComposition;
    TimeLine.Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(TimeLine.ClientWidth, TimeLine.ClientHeight));
  end;
end;

procedure TCompositionBar.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    Repaint;
  end;
end;

procedure TCompositionBar.SetSelectedColor(Value: TColor);
begin
  if FSelectedColor <> Value then
  begin
    FSelectedColor := Value;
    Repaint;
  end;
end;

procedure TCompositionBar.SetNameTextColor(Value: TColor);
begin
  if FNameTextColor <> Value then
  begin
    FNameTextColor := Value;
    Repaint;
  end;
end;

function TCompositionBar.GetDisplayRect: TRect;
var
  GroupRect: TRect;
begin
  Result := ClientRect;
  Result.TopLeft := ClientToScreen(Result.TopLeft);
  Result.BottomRight := ClientToScreen(Result.BottomRight);

  Result.TopLeft := TimeLine.ScreenToClient(Result.TopLeft);
  Result.BottomRight := TimeLine.ScreenToClient(Result.BottomRight);

  GroupRect := GroupBar.DisplayRect;
  if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top;
  if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;
end;

procedure TCompositionBar.AdjustClientRect(var Rect: TRect);
var
  L, T: Integer;
begin
  inherited AdjustClientRect(Rect);

  with TimeLine do
  begin
    if FExpandButton <> nil then
    begin
      L := Rect.Left + 4;
      T := Rect.Top + 4;
      FExpandButton.SetBounds(L, T, FExpandButton.Width, FExpandButton.Height);
    end;

    if FTrackOutputButton <> nil then
    begin
      L := Rect.Right - FTrackOutputButton.Width - 20;
      T := Rect.Top + 4;
      FTrackOutputButton.SetBounds(L, T, FTrackOutputButton.Width, FTrackOutputButton.Height);
    end;

    if FLockButton <> nil then
    begin
      L := Rect.Right - FLockButton.Width - 4;
      T := Rect.Top + 4;
      FLockButton.SetBounds(L, T, FLockButton.Width, FLockButton.Height);
    end;

    if FDisplayButton <> nil then
    begin
      L := Rect.Right - FDisplayButton.Width - 4;
      T := Rect.Top + 22;
      FDisplayButton.SetBounds(L, T, FDisplayButton.Width, FDisplayButton.Height);
    end;
  end;
end;

procedure TCompositionBar.Paint;
var
  R: TRect;
  I: Integer;
  Flags: Cardinal;
  TextRect: TRect;
begin
  inherited;
  R := ClientRect;

  Canvas.Brush.Style := bsSolid;

  // Panel Fill Rect
  InflateRect(R, 0, -1);
  if Selected then Canvas.Brush.Color := SelectedColor// TimeLine.CompositionBarProperty.SelectedColor// $00C2D2D4
  else Canvas.Brush.Color := Color;// TimeLine.CompositionBarProperty.Color;//$00D8E9EC;
  Canvas.FillRect(R);

  InflateRect(R, 0, 1);
  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
//  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Left, R.Top);
  Canvas.LineTo(R.Right, R.Top);
  Canvas.MoveTo(R.Left, R.Bottom - 1);
  Canvas.LineTo(R.Right, R.Bottom - 1);

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom - 1);

  Canvas.Font.Assign(TimeLine.CompositionBarProperty.Font);
  Canvas.Font.Color := NameTextColor;
  TextRect := Rect(R.Left + 20, R.Top + 4, R.Right - 34, R.Top + 14);
  Flags := DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOCLIP or DT_VCENTER or DT_LEFT;
  DrawText(Canvas.Handle, PChar(Name), Length(Name), TextRect, Flags);


  // TrackLock
{  if TrackLock then
  begin
//      Canvas.Brush.Style := bsClear;
    Canvas.Brush.Style := bsBDiagonal;
    Canvas.Brush.Color := clGray;
    Canvas.Pen.Style := psClear;
    Canvas.Rectangle(R);
  end; }
end;

procedure TCompositionBar.ExpandButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
{  P := Point(X, Y);
  P := FExpandButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseDown(Button, Shift, P.X, P.Y); }
end;

procedure TCompositionBar.ExpandButtonMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  Screen.Cursor := crDefault;
  P := Point(X, Y);
  P := FExpandButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseMove(Shift, P.X, P.Y);
end;

procedure TCompositionBar.ExpandButtonMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
  HT: THitTests;
begin
  P := Point(X, Y);
  if (Button = mbLeft) and (PtInRect(FExpandButton.ClientRect, P)) then
  begin
    P := FExpandButton.ClientToScreen(P);
    P := TimeLine.ScreenToClient(P);
    HT := TimeLine.GetHitTestInfoAt(P.X, P.Y);
    if not (htVideoCompSplit in HT) and not (htAudioCompSplit in HT) then
    begin
      case CompositionStyle of
        csCollapse: CompositionStyle := csExpand;
        csExpand: CompositionStyle := csCollapse;
      end;
      exit;
    end;
  end;

{  P := Point(X, Y);
  P := FExpandButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseUp(Button, Shift, P.X, P.Y); }
end;

procedure TCompositionBar.TrackOutputButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
{  P := Point(X, Y);
  P := FTrackOutputButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseDown(Button, Shift, P.X, P.Y); }
end;

procedure TCompositionBar.TrackOutputButtonMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  Screen.Cursor := crDefault;
  P := Point(X, Y);
  P := FTrackOutputButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseMove(Shift, P.X, P.Y);
end;

procedure TCompositionBar.TrackOutputButtonMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
  HT: THitTests;
begin
  P := Point(X, Y);
  if (Button = mbLeft) and (PtInRect(FTrackOutputButton.ClientRect, P)) then
  begin
    P := FTrackOutputButton.ClientToScreen(P);
    P := TimeLine.ScreenToClient(P);
    HT := TimeLine.GetHitTestInfoAt(P.X, P.Y);
    if not (htVideoCompSplit in HT) and not (htAudioCompSplit in HT) then
    begin
      TrackOutput := not TrackOutput;
      exit;
    end;
  end;

{  P := Point(X, Y);
  P := FTrackOutputButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseUp(Button, Shift, P.X, P.Y); }
end;

procedure TCompositionBar.LockButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
{  P := Point(X, Y);
  P := FLockButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseDown(Button, Shift, P.X, P.Y); }
end;

procedure TCompositionBar.LockButtonMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  Screen.Cursor := crDefault;
  P := Point(X, Y);
  P := FLockButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseMove(Shift, P.X, P.Y);
end;

procedure TCompositionBar.LockButtonMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
  HT: THitTests;
begin
  P := Point(X, Y);
  if (Button = mbLeft) and (PtInRect(FLockButton.ClientRect, P)) then
  begin
    P := FLockButton.ClientToScreen(P);
    P := TimeLine.ScreenToClient(P);
    HT := TimeLine.GetHitTestInfoAt(P.X, P.Y);
    if not (htVideoCompSplit in HT) and not (htAudioCompSplit in HT) then
    begin
      TrackLock := not TrackLock;
      exit;
    end;
  end;

{  P := Point(X, Y);
  P := FLockButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseUp(Button, Shift, P.X, P.Y); }
end;

procedure TCompositionBar.DisplayButtonMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
{  P := Point(X, Y);
  P := FDisplayButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseDown(Button, Shift, P.X, P.Y); }
end;

procedure TCompositionBar.DisplayButtonMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  Screen.Cursor := crDefault;
  P := Point(X, Y);
  P := FDisplayButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseMove(Shift, P.X, P.Y);
end;

procedure TCompositionBar.DisplayButtonMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
{  P := Point(X, Y);
  P := FDisplayButton.ClientToScreen(P);
  P := ScreenToClient(P);
  MouseUp(Button, Shift, P.X, P.Y); }
end;

procedure TCompositionBar.DisplayButtonClick(Sender: TObject);
begin
//
end;

procedure TCompositionBar.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := GroupBar.ScreenToClient(P);
  GroupBar.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TCompositionBar.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
//  Screen.Cursor := crDefault;

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := GroupBar.ScreenToClient(P);
  GroupBar.MouseMove(Shift, P.X, P.Y);
end;

procedure TCompositionBar.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  I: Integer;
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);

  if not (TimeLine.FGroupBarVertSplitInnered) and
     not (TimeLine.FGroupVertSplitInnered) and
     not (TimeLine.FCompVertSplitInnered) and
     not (TimeLine.FCompHorzSplitInnered) then
    if (TimeLine.FClicked) and (Button = mbLeft) and (PtInRect(ClientRect, Point(X, Y))) then
    begin
      if not TrackLock then
      begin
        Selected := not Selected;
{        if Selected then
          if GroupBar is TVideoGroupBar then
          begin
            for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
              if (TimeLine.VideoCompositionBars[I] <> nil) and
                 (TimeLine.VideoCompositionBars[I] <> Self) then
                TimeLine.VideoCompositionBars[I].Selected := False;
          end
          else if GroupBar is TAudioGroupBar then
          begin
            for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
              if (TimeLine.AudioCompositionBars[I] <> nil) and
                 (TimeLine.AudioCompositionBars[I] <> Self) then
                TimeLine.AudioCompositionBars[I].Selected := False;
          end; }
      end;
    end;

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := GroupBar.ScreenToClient(P);
  GroupBar.MouseUp(Button, Shift, P.X, P.Y);
end;

procedure TCompositionBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 0;
end;

procedure TCompositionBar.CMDrag(var Message: TCMDrag);
begin
  inherited;
  TimeLine.CMDrag(Message);
end;

{ TVideoCompositionBar }

constructor TVideoCompositionBar.Create(AGroupBar: TGroupBar; AIndex: Integer);
begin
  inherited Create(AGroupBar, AIndex);

  FTrackOutputButton.Picture.Bitmap.LoadFromResourceName(HInstance, 'TRACKOUTPUT_VIDEO_ENABLE');

  FDisplayButton.EnableBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_VIDEO_HEADONLY_ENABLE');
  FDisplayButton.OverBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_VIDEO_HEADONLY_OVER');
  FDisplayButton.DownBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_VIDEO_HEADONLY_DOWN');
  FDisplayButton.DisableBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_VIDEO_HEADONLY_DISABLE');
  FDisplayButton.Picture.Assign(FDisplayButton.EnableBitmap);
end;

destructor TVideoCompositionBar.Destroy;
//var
//  ItemIndex: Integer;
begin
{  ItemIndex := TimeLine.VideoCompositionList.IndexOf(Self);
  if ItemIndex >= 0 then
    TimeLine.VideoCompositionList.Delete(ItemIndex); }

  inherited Destroy;
end;

procedure TVideoCompositionBar.SetTrackOutput(Value: Boolean);
var
  ResName: String;
begin
  inherited;
  case FTrackOutput of
    True: ResName := 'TRACKOUTPUT_VIDEO_ENABLE';
    False: ResName := 'TRACKOUTPUT_VIDEO_DISABLE';
  end;
  FTrackOutputButton.Picture.Bitmap.LoadFromResourceName(HInstance, ResName);

  TimeLine.DrawRailPrev;
  TimeLine.FRailPainted := False;
  TimeLine.TimeZone.Repaint;
//      TimeLine.TimeZone.DrawVideoTrackOutput(TimeLine.TimeZone.Canvas);
//  TimeLine.ViewAreaRepaint;
end;

procedure TVideoCompositionBar.SetDisplayStyle(Value: TVideoDisplayStyle);
var
  ResName: String;
begin
  if FDisplayStyle <> Value then
  begin
    FDisplayStyle := Value;
    case Value of
      vsHeadOnly: ResName := 'DISP_VIDEO_HEADONLY';
      vsHeadTail: ResName := 'DISP_VIDEO_HEADTAIL';
      vsFrames: ResName := 'DISP_VIDEO_FRAMES';
      vsNameOnly: ResName := 'DISP_NAMEONLY';
    end;
    FDisplayButton.EnableBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'ENABLE']));
    FDisplayButton.OverBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'OVER']));
    FDisplayButton.DownBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'DOWN']));
    FDisplayButton.DisableBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'DISABLE']));

    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TVideoCompositionBar.DisplayButtonClick(Sender: TObject);
begin
//  ShowMessage('1');
end;

procedure TVideoCompositionBar.Paint;
begin
  inherited;
end;

{ TAudioCompositionBar }

constructor TAudioCompositionBar.Create(AGroupBar: TGroupBar; AIndex: Integer);
begin
  inherited Create(AGroupBar, AIndex);

//  FAudioChannels := -1;

  FTrackOutputButton.Picture.Bitmap.LoadFromResourceName(HInstance, 'TRACKOUTPUT_AUDIO_ENABLE');

  FDisplayButton.EnableBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_AUDIO_WAVEFORM_ENABLE');
  FDisplayButton.OverBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_AUDIO_WAVEFORM_OVER');
  FDisplayButton.DownBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_AUDIO_WAVEFORM_DOWN');
  FDisplayButton.DisableBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_AUDIO_WAVEFORM_DISABLE');
  FDisplayButton.Picture.Assign(FDisplayButton.EnableBitmap);

{  FVUMeterLeft  := TWMVUMeter.Create(Self);
  FVUMeterLeft.Parent := Self;
//  FVUMeterLeft.Anchors := [akTop, akRight, akBottom];
  FVUMeterLeft.BevelStyle := bvNone;
  FVUMeterLeft.Direction := vudRightDown;
  FVUMeterLeft.GreenMax := 26;
  FVUMeterLeft.Greens   := 26;
  FVUMeterLeft.RedMax := 10;
  FVUMeterLeft.Reds   := 10;
  FVUMeterLeft.YellowMax := 12;
  FVUMeterLeft.Yellows   := 12;
  FVUMeterLeft.Style   := vusHorizontal;
  FVUMeterLeft.Width  := 96;
  FVUMeterLeft.Height := 5;

  FVUMeterRight := TWMVUMeter.Create(Self);
  FVUMeterRight.Parent := Self;
//  FVUMeterRight.Anchors := [akTop, akRight, akBottom];
  FVUMeterRight.BevelStyle := bvNone;
  FVUMeterRight.Direction := vudRightDown;
  FVUMeterRight.GreenMax := 26;
  FVUMeterRight.Greens   := 26;
  FVUMeterRight.RedMax := 10;
  FVUMeterRight.Reds   := 10;
  FVUMeterRight.YellowMax := 12;
  FVUMeterRight.Yellows   := 12;
  FVUMeterRight.Style   := vusHorizontal;
  FVUMeterRight.Width  := 96;
  FVUMeterRight.Height := 5; }
end;

destructor TAudioCompositionBar.Destroy;
{var
  ItemIndex: Integer; }
begin
{  ItemIndex := TimeLine.AudioCompositionList.IndexOf(Self);
  if ItemIndex >= 0 then
    TimeLine.AudioCompositionList.Delete(ItemIndex);  }

{  FreeAndNil(FVUMeterLeft);
  FreeAndNil(FVUMeterRight); }
  inherited Destroy;
end;

procedure TAudioCompositionBar.SetTrackOutput(Value: Boolean);
var
  ResName: String;
begin
  inherited;
  case FTrackOutput of
    True: ResName := 'TRACKOUTPUT_AUDIO_ENABLE';
    False: ResName := 'TRACKOUTPUT_AUDIO_DISABLE';
  end;
  FTrackOutputButton.Picture.Bitmap.LoadFromResourceName(HInstance, ResName);
end;

procedure TAudioCompositionBar.SetDisplayStyle(Value: TAudioDisplayStyle);
var
  ResName: String;
begin
  if FDisplayStyle <> Value then
  begin
    FDisplayStyle := Value;
    case Value of
      asWaveForm: ResName := 'DISP_AUDIO_HEADONLY';
      asNameOnly: ResName := 'DISP_NAMEONLY';
    end;
    FDisplayButton.EnableBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'ENABLE']));
    FDisplayButton.OverBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'OVER']));
    FDisplayButton.DownBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'DOWN']));
    FDisplayButton.DisableBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'DISABLE']));

    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TAudioCompositionBar.DisplayButtonClick(Sender: TObject);
begin
//  ShowMessage('1');
end;

procedure TAudioCompositionBar.AdjustClientRect(var Rect: TRect);
var
  L, T: Integer;
begin
  inherited AdjustClientRect(Rect);

{  L := Rect.Left + 4;
  T := FDisplayButton.Top + FDisplayButton.Height + 4;
  FVUMeterLeft.SetBounds(L, T, FVUMeterLeft.Width, FVUMeterLeft.Height);
  FVUMeterLeft.SetValue(0.5);

  T := FVUMeterLeft.Top + FVUMeterLeft.Height + 1;
  FVUMeterRight.SetBounds(L, T, FVUMeterRight.Width, FVUMeterRight.Height);
  FVUMeterRight.SetValue(0.5); }
end;

procedure TAudioCompositionBar.Paint;
var
  R: TRect;
  I: Integer;
  Flags: Cardinal;
  TextRect: TRect;
  L, T: Integer;
begin
  inherited;
  if CompositionStyle = csCollapse then exit;

{  if FAudioChannels > 1 then
  begin
    R := ClientRect;

    InflateRect(R, 0, -1);

    Canvas.Font.Assign(TimeLine.CompositionBarProperty.Font);
  //  Canvas.Font.Color := clGray;
    TextRect := R;

    Flags := DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOCLIP or DT_VCENTER or DT_LEFT;

    TextRect.Top    := R.Top + 15;
    TextRect.Left   := R.Left + 4;
    TextRect.Bottom := R.Top + (R.Bottom - R.Top) div 2;
    DrawText(Canvas.Handle, 'L', Length('L'), TextRect, Flags);

    TextRect.Top    := R.Bottom - (R.Bottom - R.Top) div 2;
    TextRect.Left   := R.Left + 4;
    TextRect.Bottom := R.Bottom;
    DrawText(Canvas.Handle, 'R', Length('R'), TextRect, Flags);
  end; }
end;

{ TControlBar }

constructor TControlBar.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;

  FZoomBar := TWMTrackBar.Create(Self);
  FZoomBar.Parent := Self;
  FZoomBar.Min := 0;
  FZoomBar.Max := 100;
  FZoomBar.TransParent := False;
//  FZoomBar.Color := TimeLine.CompositionBarProperty.Color;
  FZoomBar.BarBorderEnableColor := $00232323;//$00AC7E61;
  FZoomBar.BarBorderDisableColor := clGray;
  FZoomBar.BarBorderWidth := 1;
  FZoomBar.BarEnable.LoadFromResourceName(HInstance, 'ZOOMBAR_ENABLE');
  FZoomBar.BarDisable.LoadFromResourceName(HInstance, 'ZOOMBAR_DISABLE');
  FZoomBar.BarProgress.LoadFromResourceName(HInstance, 'ZOOMBAR_PROGRESS');
  FZoomBar.Rail.LoadFromResourceName(HInstance, 'ZOOMBAR_RAIL');
  FZoomBar.OnChange := ZoomBarChange;

  FSliderPrevButton := TWMImageSpeedButton.Create(Self);
  FSliderPrevButton.Parent := Self;
  FSliderPrevButton.AutoSize := True;
  FSliderPrevButton.AllowAllUp := False;
  FSliderPrevButton.Transparent := True;
  FSliderPrevButton.Hint := LoadResString(@SSnapHint);
  FSliderPrevButton.EnableBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_PREV_ENABLE');
  FSliderPrevButton.OverBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_PREV_OVER');
  FSliderPrevButton.DownBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_PREV_DOWN');
  FSliderPrevButton.DisableBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_PREV_DISABLE');
  FSliderPrevButton.Picture.Assign(FSliderPrevButton.EnableBitmap);
  FSliderPrevButton.Down := ATimeLine.TimeZoneProperty.Snap;
  FSliderPrevButton.OnClick := SliderPrevButtonClick;

  FSliderNextButton := TWMImageSpeedButton.Create(Self);
  FSliderNextButton.Parent := Self;
  FSliderNextButton.AutoSize := True;
  FSliderNextButton.AllowAllUp := False;
  FSliderNextButton.Transparent := True;
  FSliderNextButton.Hint := LoadResString(@SSnapHint);
  FSliderNextButton.EnableBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_NEXT_ENABLE');
  FSliderNextButton.OverBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_NEXT_OVER');
  FSliderNextButton.DownBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_NEXT_DOWN');
  FSliderNextButton.DisableBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_NEXT_DISABLE');
  FSliderNextButton.Picture.Assign(FSliderNextButton.EnableBitmap);
  FSliderNextButton.Down := ATimeLine.TimeZoneProperty.Snap;
  FSliderNextButton.OnClick := SliderNextButtonClick;
end;

destructor TControlBar.Destroy;
begin
  FSliderPrevButton.Free;
  FSliderNextButton.Free;
  FZoomBar.Free;
  inherited Destroy;
end;

function TControlBar.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure TControlBar.ZoomBarChange(Sender: TObject);
begin
  if TimeLine = nil then exit;

  if Assigned(TimeLine.FOnZoomChangeEvent) then
    TimeLine.FOnZoomChangeEvent(TimeLine, ZoomBar.Position);
end;

procedure TControlBar.SliderPrevButtonClick(Sender: TObject);
begin
  if TimeLine = nil then exit;

  if Assigned(TimeLine.FOnZoomPrevClickEvent) then
    TimeLine.FOnZoomPrevClickEvent(TimeLine);
end;

procedure TControlBar.SliderNextButtonClick(Sender: TObject);
begin
  if TimeLine = nil then exit;

  if Assigned(TimeLine.FOnZoomNextClickEvent) then
    TimeLine.FOnZoomNextClickEvent(TimeLine);
end;

procedure TControlBar.SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
var
  R: TRect;
begin
  inherited SetBounds(ALeft, ATop, AWidth, AHeight);
  R := ClientRect;
  AdjustClientRect(R);
end;

procedure TControlBar.AdjustClientRect(var Rect: TRect);
var
  L, T, H, W: Integer;
begin
  inherited AdjustClientRect(Rect);

  W := (Rect.Right - Rect.Left) - FSliderPrevButton.Width - FSliderNextButton.Width - 4;
  H := (Rect.Bottom - Rect.Top) - 5;
  L := Rect.Left + FSliderPrevButton.Width + 2;
  T := Rect.Top + 4;
  FZoomBar.SetBounds(L, T, W, H);

  L := Rect.Left + 2;
  T := Rect.Top + 5;
  FSliderPrevButton.SetBounds(L, T, FSliderPrevButton.Width, FSliderPrevButton.Height);

  L := Rect.Right - FSliderNextButton.Width - 2;
  T := Rect.Top + 5;
  FSliderNextButton.SetBounds(L, T, FSliderNextButton.Width, FSliderNextButton.Height);
end;

procedure TControlBar.Paint;
var
  R: TRect;
  I: Integer;
begin
  inherited;
  R := ClientRect;

  // Bottom Control
//  InflateRect(R, 0, -1);
//  R.Top := R.Bottom - FHorzScrollHeight;
//  Canvas.Brush.Color := $00D8E9EC;
  Canvas.Brush.Color := TimeLine.CompositionBarProperty.Color;
  Canvas.FillRect(R);

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
//  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Left, R.Top);
  Canvas.LineTo(R.Right, R.Top);
  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom);

  FZoomBar.Color := TimeLine.CompositionBarProperty.Color;
end;

procedure TControlBar.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TControlBar.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
//  Screen.Cursor := crDefault;

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseMove(Shift, P.X, P.Y);
end;

procedure TControlBar.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  I: Integer;
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseUp(Button, Shift, P.X, P.Y);
end;

procedure TControlBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 0;
end;

{ THorzScrollThread }

constructor THorzScrollThread.Create(AOwner: TWMTimeLine; AScrollTerm: Integer);
begin
  FTimeLine := AOwner;
  FScrollTerm := AScrollTerm;

  FreeOnTerminate := False;
  inherited Create(True);
end;

destructor THorzScrollThread.Destroy;
begin
  inherited Destroy;
end;

procedure THorzScrollThread.Execute;

  procedure Delay(MilliSec: Integer);
  var
   P: DWord;
  begin
   P := GetTickCount + MilliSec;
   repeat
     Sleep(10);
//     Application.ProcessMessages;
   until GetTickCount > P;
  end;

begin
  { Place thread code here }
  while not Terminated do
  begin
    Synchronize(DoControl);
    Delay(FScrollTerm);
//     Application.ProcessMessages;
//    Sleep(300);
  end;
end;

procedure THorzScrollThread.DoControl;
var
  SI: TScrollInfo;
  ScrollUnit: Integer;
  NewPos: Longint;
  SubScrollLen: Integer;
  P: TPoint;
  HotSpotX: Integer;
  I, F, MovingFrames, TrimFrames: Integer;
  DragTrack, TrimTrack: TTrack;
  LXPos, RXPos: Integer;
begin
  if TimeLine = nil then exit;

  with TimeLine do
  begin
    if (not (FRailInnered) or not (FClicked)) and
       not (FDragSelecting) and
       not (FDragTracking) and not (FTrimTracking) and
       not (FTrimTransitioning) then exit;

    LXPos := CompositionBarProperty.Width + 1;// + 5;
    RXPos := TimeLine.ClientWidth - GetSystemMetrics(SM_CXVSCROLL) - 1;// - 5;

    GetCursorPos(P);
    P := TimeLine.ScreenToClient(P);

    if (P.Y < 0) or (P.Y > ClientHeight) then exit;
    if (P.X >= LXPos) and (P.X < RXPos) then exit;

    with AudioGroup do
    begin
      if (FHorzScrollMin = 0) and (FHorzScrollMax = 0) then exit;

      SI.cbSize := sizeof(SI);
      SI.fMask := SIF_ALL;
      GetScrollInfo(Handle, SB_HORZ, SI);

      NewPos := FHorzScrollPos;
      if (P.X < LXPos) then
      begin
        ScrollUnit := Abs(LXPos - P.X) * TimeZoneProperty.FrameGap;
        Dec(NewPos, ScrollUnit);
      end
      else if (P.X >= RXPos) then
      begin
        ScrollUnit := Abs(RXPos - P.X) * TimeZoneProperty.FrameGap;
        Inc(NewPos, ScrollUnit);
      end;

      if NewPos < FHorzScrollMin then NewPos := FHorzScrollMin;
      if NewPos > FHorzScrollMax - SI.nPage + 1 then NewPos := FHorzScrollMax - SI.nPage + 1;

      if FHorzScrollPos = NewPos then exit;

      SubScrollLen := NewPos - FHorzScrollPos;
//      FHorzScrollPos := NewPos;

//    if not FRailInnered then
      DrawRailPrev;
      SetScrollPos(Handle, SB_HORZ, NewPos, True);

      FViewSplitter := False;
    end;

    if DragTracking then
    begin
      Dec(FDragSourcePoint.X, SubScrollLen);
      Dec(FDragXPos, SubScrollLen);
//      Dec(FDragHotSpotX, NewPos - FHorzScrollPos);
//      Dec(FDragXPos, NewPos - FHorzScrollPos);
      // 스크롤 시 드래깅 중이면 드래깅 프레임 수 조정
//      GetCursorPos(P);
//      P := ScreenToClient(P);
      F := GetFrameNumberFromXPos(P.X);
      MovingFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);
      for I := 0 to FDragTrackList.Count - 1 do
      begin
        DragTrack := FDragTrackList[I];
        DragTrack.FDragInPoint   := DragTrack.InPoint + MovingFrames;
        DragTrack.FDragOutPoint  := DragTrack.OutPoint + MovingFrames;

        if DragTrack.FDragInPoint < 0 then
        begin
          DragTrack.FDragInPoint  := 0;
          DragTrack.FDragOutPoint := DragTrack.FDragInPoint + DragTrack.Duration;
        end;
      end;

      FDragSaveHotSpotX := 0;
      if FDragImage <> nil then FDragImage.HideDragImage;
      FDragScrolled := True;
    end;

    if DragSelecting then
    begin
      DrawDragSelectRect;
      Dec(FDragSelectRect.Left, SubScrollLen);
      DragTrackSelect(FDragSelectMode);
    end;

    if TrimTracking then
    begin
      if TimeZoneProperty.Snap then DrawDragLinePrev;
      Dec(FDragSourcePoint.X, SubScrollLen);
      Dec(FDragXPos, SubScrollLen);
    end;

    if TrimTransitioning then
    begin
      Dec(FDragSourcePoint.X, SubScrollLen);
    end;

    AudioGroup.FHorzScrollPos := NewPos;
    if (FrameSelectEnabled) and (FRailInnered) then
    begin
      if P.X < CompositionBarProperty.Width + 1 then
      begin
        FFrameNumber := ViewMinFrameNumber;//TimeLine.GetFrameNumberFromXPos(TimeLine.CompositionBarProperty.Width - ScrollUnit + Trunc(FrameGap / FrameSkip) div 2 + 1);
        TimecodeBar.FrameNumber := FFrameNumber;
//        GetParentForm(TimeLine).Caption := IntToStr(TimeLine.FFrameNumber);
      end
      else if P.X > (ClientWidth - GetSystemMetrics(SM_CXVSCROLL) - 1) then
      begin
        FFrameNumber := ViewMaxFrameNumber;
        TimecodeBar.FrameNumber := FFrameNumber;
      end;
      if Assigned(FOnFrameNumberSelectedEvent) then FOnFrameNumberSelectedEvent(TimeLine, FFrameNumber);
//---2010.06.08 스크롤 시 레일 잔상 생김
//      FRailPainted := False;
//---2010.06.08
    end;

// Reapint, Invalidate 모두 사용해야 끊김없는 스크롤 처리 됨
//    Self.Repaint;
//    Self.TimeZone.Repaint;
//    if not FRailInnered then
    FRailPainted := False;
    VideoGroup.Repaint;
    AudioGroup.Repaint;
//    TimeLine.TimecodeBar.Repaint;
    TimeZone.Repaint;
//    TimeLine.Repaint;

    if DragSelecting then
    begin
      DrawDragSelectRect;
    end;

    if TrimTracking then
    begin
      DrawTrackTrimRect;
//      TimeLine.FTrimScrolled := False;
    end;
    if TrimTransitioning then
    begin
      DrawTransitionTrimRect;
//      TimeLine.FTrimScrolled := False;
    end;
    if DragTracking  then
    begin
//      TimeLine.FDragScrolled := True;
    end;
  end;
end;

{ TInplaceEdit }

constructor TInplaceEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FEditChar := ['9', 'X', ' ', 'Y', 'M', 'D'];
  FModified := False;
  NumLength := 0;
  FTextBitmap := TBitmap.Create;
end;

destructor TInplaceEdit.Destroy;
begin
  FCanvas.Free;
  FTextBitmap.Free;
  inherited Destroy;
end;

procedure TInplaceEdit.Loaded;
begin
  inherited Loaded;
end;

procedure TInplaceEdit.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
end;

procedure TInplaceEdit.KeyDown(var Key: Word; Shift: TShiftState);
begin
  inherited KeyDown(Key, Shift);
  case Key of
//    VK_INSERT : KeyInsert(Key);
    VK_DELETE : KeyDelete(Key);
//    VK_UP     : KeyUps(Key);
//    VK_DOWN   : KeyDowns(Key);
  end;
  if not (ssCtrl in Shift) and
     not (ssShift in Shift) then
  begin
    case Key of
      VK_LEFT,
      VK_HOME   : KeyLeftHome(Key);
      VK_RIGHT,
      VK_END    : KeyRightEnd(Key);
    end;
  end;
end;

procedure TInplaceEdit.KeyPress(var Key: Char);
begin
  inherited KeyPress(Key);
  // Enter Key Check
  if Key = #13 then
  begin
    SendMessage(GetParentForm(Self).Handle, WM_NEXTDLGCTL, 0, 0);
    Key := #0;
  end;
  // ReadOnly Check
  if ReadOnly then Key := #0;
  // System Key Check
  if (FEditFormat <> '') and (Key in [#128..#255]) then Key := #0;

  if (Key in [#32..#255]) then
  begin
    if not (IsValidChar(Key, SelStart + 1)) then
    begin
      MessageBeep(0);
      Key := #0;
    end;
  end;
  case Key of
    ^H : KeyBack(Key);
    #32..#127 : KeyPressString(Key);
    #27 :
    begin
      Reset;
      SelectAll;
      Key := #0;
    end;
  end;
end;

function TInplaceEdit.EditCanModify: Boolean;
begin
  if not ReadOnly then Result := True
  else Result := False;
end;

procedure TInplaceEdit.Reset;
begin
  inherited;
  if FModified then
  begin
    EditText := FOldValue;
    FModified := False;
  end;
//  SetFormatText;
  SelectAll;
end;

procedure TInplaceEdit.SetFocused(Value: Boolean);
begin
  if FFocused <> Value then
  begin
    FFocused := Value;
    if FEditType <> etNumber then SetFormatText;
    if (FAlignment <> taLeftJustify) and not IsMasked then Invalidate;
    SelectAll;
  end;
end;

procedure TInplaceEdit.Change;
begin
  if not Focused then SetFormatText;
  inherited Change;
end;

function TInplaceEdit.GetModified: Boolean;
begin
  Result := FModified;
end;

procedure TInplaceEdit.SetAlignment(Value: TAlignment);
begin
  FAlignment := Value;
  Invalidate;
end;

procedure TInplaceEdit.SetDefaultFormat;
begin
  case FEditType of
    etString   : FEditFormat := '';
    etNumber   : FEditFormat := '#,0;-#,0';
    etDate     : FEditFormat := UpperCase(FormatSettings.ShortDateFormat);
    etDateYM   : FEditFormat := 'YYYY' + FormatSettings.DateSeparator + 'MM';
    etDateYear : FEditFormat := 'YYYY';
  end;
  if FEditType = etNumber then MaxLength := 0
  else MaxLength := Length(FEditFormat);
end;

procedure TInplaceEdit.SetEditFormat(Value: String);
begin
  if FEditType in [etString, etNumber] then FEditFormat := Value
  else if FEditType in [etDate] then FEditFormat := UpperCase(FormatSettings.ShortDateFormat)
  else if FEditType in [etDateYM] then FEditFormat := 'YYYY' + FormatSettings.DateSeparator + 'MM'
  else if FEditType in [etDateYear] then FEditFormat := 'YYYY';
  if (FEditType <> etNumber) and (FEditFormat <> '') then
    MaxLength := Length(FEditFormat)
  else MaxLength := 0;
  EditText := '';
  SetFormatText;
end;

procedure TInplaceEdit.SetEditType(Value: TInplaceEditType);
begin
{  if csDesigning in ComponentState then
    if Value = etNumber then FAlignment := taRightJustify
    else FAlignment := taLeftJustify;
  FEditType := Value;
  // Paste or DefaultFormat
  if ((csDesigning in ComponentState) and
      not (csLoading in ComponentState) and
      not (csReading in ComponentState)) and
     ((HandleAllocated) or
      (FEditType in [etDate, etDateYM, etDateYear])) then SetDefaultFormat;
  EditText := '';
  SetFormatText; }

  if FEditType <> Value then
  begin
{    if FEditType = etString then ShowMessage('String')
    else if FEditType = etNumber then ShowMessage('Number')
    else if FEditType = etDateYear then ShowMessage('DateYear')
    else if FEditType = etDateYm then ShowMessage('DateYm')
    else ShowMessage('Date'); }
    if csDesigning in ComponentState then
      if Value = etNumber then FAlignment := taRightJustify
      else FAlignment := taLeftJustify;

    FEditType := Value;
    if (FEditType in [etDate, etDateYM, etDateYear]) then SetDefaultFormat
    else if not (csReading in ComponentState) then SetDefaultFormat;
    EditText := '';
    SetFormatText;
  end;
end;

procedure TInplaceEdit.SetRequired(Value: Boolean);
begin
  FRequired := Value;
end;

procedure TInplaceEdit.KeyInsert(var Key: Word);
begin
  if Application.Tag = 0 then Application.Tag := 1
  else Application.Tag := 0;
//  IsInsertMode;
  Key := 0;
end;

procedure TInplaceEdit.KeyDelete(var Key: Word);
var
  i, PSelStart, PSelLength: Integer;
  Temp, SelTemp, InsTemp: String;
begin
  FModified := True;
  if ReadOnly then Key := 0;
  if (FEditType = etNumber) or (FEditFormat = '') then exit;
  if Key <> 0 then
  begin
    PSelStart   := SelStart;
    PSelLength  := SelLength;
    FTempFormat := FEditFormat;
    Temp        := EditText;
    if PSelLength > 0 then
    begin
      SelTemp := Copy(FEditFormat, PSelStart + 1, PSelLength);
      InsTemp := '';
      for i := 1 to Length(SelTemp) do
        if not (SelTemp[i] in FEditChar) then InsTemp := InsTemp + SelTemp[i];
      Delete(FTempFormat, PSelStart + 1, PSelLength);
      Delete(Temp, PSelStart + 1, PSelLength);
      Insert(InsTemp, FTempFormat, PSelStart + 1);
      Insert(InsTemp, Temp, PSelStart + 1);
    end
    else
    begin
      if (FTempFormat[PSelStart + 1] in FEditchar) then
      begin
        Delete(FTempFormat, PSelStart + 1, 1);
        Delete(Temp, PSelStart + 1, 1);
      end;
    end;
    EditText := TrimRight(Temp);
    SetFormatEditing;
    SelStart := PSelStart;
    Key := 0;
  end;
end;

procedure TInplaceEdit.KeyLeftHome(var Key: Word);
var
  StartSel, StopSel, WidthSel: Integer;
  i, PSelStart: Integer;
  CaretPos: TPoint;
begin
  if (FEditType = etNumber) or (FEditFormat = '') then exit;
  if Key = VK_HOME then PSelStart := 0
  else
  begin
    GetSel(StartSel, StopSel);
    if StartSel < StopSel then
    begin
      GetCaretPos(CaretPos);
      FTextBitmap.Canvas.Font.Assign(Font);
      WidthSel := FTextBitmap.Canvas.TextWidth(Copy(Text, 1, StopSel));
      if CaretPos.X >= WidthSel + 1 then PSelStart := StopSel
      else PSelStart := StartSel;
    end
    else PSelStart := SelStart;
  end;
  for i := PSelStart downto 1 do
    if not (FEditFormat[i] in FEditChar) then Dec(PSelStart)
    else break;
  SelStart := PSelStart - 1;
  if PSelStart <= 0 then
  begin
    PSelStart := 0;
    for i := 1 to MaxLength do
      if not (FEditFormat[i] in FEditChar) then Inc(PSelStart)
      else break;
    SelStart := PSelStart;
  end;
  Key := 0;
end;

procedure TInplaceEdit.KeyRightEnd(var Key: Word);
var
  StartSel, StopSel, WidthSel: Integer;
  i, PSelStart: Integer;
  CaretPos: TPoint;
begin
  if (FEditType = etNumber) or (FEditFormat = '') then exit;
  if Key = VK_END then PSelStart := MaxLength - 1
  else
  begin
    GetSel(StartSel, StopSel);
    if StartSel < StopSel then
    begin
      GetCaretPos(CaretPos);
      FTextBitmap.Canvas.Font.Assign(Font);
      WidthSel := FTextBitmap.Canvas.TextWidth(Copy(Text, 1, StopSel));
      if CaretPos.X >= WidthSel + 1 then PSelStart := StopSel
      else PSelStart := StartSel;
    end
    else PSelStart := SelStart;
  end;
  for i := PSelStart + 2 to MaxLength do
    if not (FEditFormat[i] in FEditChar) then Inc(PSelStart)
    else break;
  SelStart := PSelStart + 1;
  if PSelStart >= MaxLength - 1 then
  begin
    PSelStart := MaxLength - 1;
    for i := MaxLength downto 1 do
      if not (FEditFormat[i] in FEditChar) then Dec(PSelStart)
      else break;
      SelStart := PSelStart + 1;
  end;
  Key := 0;
end;

procedure TInplaceEdit.KeyUps(var Key: Word);
var
  i, FPreOrder: Integer;
begin
  FPreOrder := TabOrder - 1;
  with Parent do
    for i := 0 to ControlCount - 1 do
      if Controls[i] is TWinControl then
        with Controls[i] as TWinControl do
          if TabOrder = FPreOrder then SetFocus;
  Key := 0;
end;

procedure TInplaceEdit.KeyDowns(var Key: Word);
var
  i, FNextOrder: Integer;
begin
  FNextOrder := TabOrder + 1;
  with Parent do
    for i := 0 to ControlCount - 1 do
      if Controls[i] is TWinControl then
        with Controls[i] as TWinControl do
          if TabOrder = FNextOrder then SetFocus;
  Key := 0;
end;

procedure TInplaceEdit.KeyBack(var Key: Char);
var
  i, PSelStart, PSelLength: Integer;
  Temp, SelTemp, InsTemp: String;
begin
  FModified := True;
  if (FEditType = etNumber) or (FEditFormat = '') then exit;
  PSelStart   := SelStart;
  PSelLength  := SelLength;
  FTempFormat := FEditFormat;
  Temp := EditText;
  if PSelLength > 0 then
  begin
    SelTemp := Copy(FEditFormat, PSelStart + 1, PSelLength);
    InsTemp := '';
    for i := 1 to Length(SelTemp) do
      if not (SelTemp[i] in FEditChar) then InsTemp := InsTemp + SelTemp[i];
    Delete(FTempFormat, PSelStart + 1, PSelLength);
    Delete(Temp, PSelStart + 1, PSelLength);
    Insert(InsTemp, FTempFormat, PSelStart + 1);
    Insert(InsTemp, Temp, PSelStart + 1);
    if PSelStart <= 0 then
    begin
      PSelStart := 0;
      for i := 1 to MaxLength do
        if not (FEditFormat[i] in FEditChar) then Inc(PSelStart)
        else break;
    end;
  end
  else
  begin
    Dec(PSelStart);
    for i := PSelStart + 1 downto 1 do
      if not (FEditFormat[i] in FEditChar) then Dec(PSelStart)
      else break;
    if PSelStart < 0 then
    begin
      PSelStart := 0;
      for i := 1 to MaxLength do
        if not (FEditFormat[i] in FEditChar) then Inc(PSelStart)
        else break;
    end
    else
    begin
      Delete(FTempFormat, PSelStart + 1, 1);
      Delete(Temp, PSelStart + 1, 1);
    end;
  end;
  EditText := TrimRight(Temp);
  SetFormatEditing;
  SelStart := PSelStart;
  Key := #0;
end;

procedure TInplaceEdit.KeyPressString(var Key: Char);
var
  i, PSelStart, PSelLength: Integer;
  Temp, SelTemp, InsTemp: String;
begin
  FModified := True;
  if (FEditType = etNumber) or (FEditFormat = '') then exit;
  PSelStart  := SelStart + 1;
  PSelLength := SelLength;
  if (PSelStart = 1) and (FEditType <> etnumber) and (FEditFormat <> '') then
  begin
    for i := PSelStart to MaxLength do
      if not (FEditFormat[i] in FEditChar) then Inc(PSelStart)
      else break;
  end;
  if (PSelStart > MaxLength) and (MaxLength > 0) then Key := #0;
  if Key <> #0 then
  begin
    FTempFormat := FEditFormat;
    Temp := EditText;
    if PSelLength > 0 then
    begin
      SelTemp := Copy(FEditFormat, PSelStart, PSelLength);
      InsTemp := '';
      for i := 1 to Length(SelTemp) do
        if not (SelTemp[i] in FEditChar) then InsTemp := InsTemp + SelTemp[i];
      for i := 1 to Length(SelTemp) do
        if not (SelTemp[i] in FEditChar) then Inc(PSelStart)
        else break;
      if FTempFormat <> '' then
      begin
        Delete(FTempFormat, PSelStart, PSelLength);
        Insert(FEditFormat[PSelStart], FTempFormat, PSelStart);
        Insert(InsTemp, FTempFormat, PSelStart + 1);
      end;
      Delete(Temp, PSelStart, PSelLength);
      Insert(Key, Temp, PSelStart);
      Insert(InsTemp, Temp, PSelStart + 1);
    end
    else if FEditFormat[PSelStart] in FEditChar then
         begin
           Insert(FEditFormat[PSelStart], FTempFormat, PSelStart);
           Insert(Key, Temp, PSelStart);
         end;
    EditText := TrimRight(Temp);
    for i := PSelStart + 1 to MaxLength do
      if not (FEditFormat[i] in FEditChar) then Inc(PSelStart)
      else break;
    if PSelStart >= MaxLength then
      for i := MaxLength downto 1 do
        if not (FEditFormat[i] in FEditChar) then Dec(PSelStart)
        else break;
    SetFormatEditing;
    SelStart := PSelStart;
    Key := #0;
  end;
end;

procedure TInplaceEdit.SetFormatEditing;
var
  i, j: Integer;
  Temp: String;
begin
  if (FEditType <> etNumber) and (FEditFormat <> '') then
  begin
    j := 1;
    Temp := '';
    if Length(FTempFormat) < MaxLength then
    begin
      for i := 1 to MaxLength do
        if (Length(FTempFormat) >= j) and
           (FEditFormat[i] = FTempFormat[j]) then
        begin
          try
            if Length(EditText) >= j then Temp := Temp + EditText[j];
          except
          end;
          Inc(j);
        end
        else Temp := Temp + ' ';
    end
    else
    begin
      for i := 1 to Length(FTempFormat) do
        if (MaxLength >= j) and
           (FEditFormat[j] = FTempFormat[i]) then
        begin
          try
            if Length(EditText) >= i then Temp := Temp + EditText[i];
          except
          end;
          Inc(j);
        end;
    end;
    EditText := TrimRight(Temp);
  end;
end;

procedure TInplaceEdit.SetFormatText;
var
  i: Integer;
  Temp: String;
begin
  if FEditType = etNumber then
  begin
    try
      if EditText <> '' then EditText := FormatFloat(FEditFormat, StrToFloat(EditText))
      else EditText := Text;
    except
      EditText := Text;
    end;
  end
  else if FEditFormat <> '' then
  begin
    Temp := '';
    for i := 1 to MaxLength do
      if not (FEditFormat[i] in FEditChar) and
         (Length(FEditFormat) >= i) then Temp := Temp + FEditFormat[i]
      else if Length(EditText) >= i then
             Temp := Temp + EditText[i]
           else Temp := Temp + ' ';
    EditText := TrimRight(Temp);
  end;
end;

procedure TInplaceEdit.UnFormatText;
var
  i: Integer;
  Temp: String;
begin
  if FEditType = etNumber then
  begin
    Temp := '';
    if Length(EditText) > 0 then
      for i := 1 to Length(EditText) do
        if EditText[i] in ['0'..'9', '-', '+', '.', 'E'] then Temp := Temp + EditText[i];
    EditText := Temp;
  end;
end;

function TInplaceEdit.IsValidChar(const Key: Char; const SelPos: Integer): Boolean;
var
  Temp, Comp: String;
  i, RealPos: Integer;
  Year, Month: Integer;
  YoonFlag: Boolean;
  ValidChar: set of Char;
begin
  if FEditType = etNumber then
  begin
    ValidChar := ['0'..'9'];
    if (Pos('.', FEditFormat) > 0) and
       ((Pos('.', EditText) <= 0) or (Pos('.', SelText) > 0)) then
      ValidChar := ValidChar + ['.'];
    if SelPos = 1 then
    begin
       if (Pos('-', EditText) = 0) then
         ValidChar := ValidChar + ['-'];
       if (Pos('+', EditText) = 0) then
         ValidChar := ValidChar + ['+'];
    end;
    for i := Pos('.', FEditFormat) + 1 to Pos(';', FEditFormat) - 1 do
      if FEditFormat[i] in ['0', '#'] then Temp := Temp + FEditFormat[i];
    if Pos('.', EditText) > 0 then
    begin
      Comp := Copy(EditText, Pos('.', EditText) + 1, Length(EditText));
      if (SelPos > Pos('.', EditText)) and
         (Length(Comp) >= Length(Temp)) and
         (SelLength <= 0) then ValidChar := [];
    end
    else
    begin
      if (Pos('.', FEditFormat) > 0) and
         (MaxLength > 0) and
         (Length(EditText) >= MaxLength - Length(Temp) - 1) then
      begin
        if SelLength = 0 then ValidChar := ['.']
        else ValidChar := ['0'..'9'];
      end;
    end;
    if (Key in ValidChar) then Result := True
    else Result := False;
  end
  else if FEditFormat = '' then
       begin
         if (SelPos <= MaxLength) or (MaxLength <= 0) then Result := True
         else Result := False;
       end
  else
  begin
    RealPos := SelPos;
    for i := RealPos to MaxLength do
      if not (FEditFormat[i] in FEditChar) then Inc(RealPos)
      else break;

    if (RealPos <= Length(FEditFormat)) then
      case FEditFormat[RealPos] of
        'Y',
        '9' : ValidChar := ['0'..'9'];
        'X',
        ' ' : ValidChar := [#32..#255];
        'M' : if FEditFormat[RealPos - 1] = 'M' then
              begin
                if Text[RealPos - 1] = '1' then ValidChar := ['0'..'2']
                else ValidChar := ['1'..'9'];
              end
              else ValidChar := ['0'..'1'];
        'D' : begin
                if Pos('YYYY', FEditFormat) > 0 then
                  Temp := Copy(Text, Pos('YYYY', FEditFormat), 4)
                else Temp := Copy(Text, Pos('YY', FEditFormat), 2);
                try
                  Year := StrToInt(Temp);
                  if Year < 100 then Year := Year + 1900;
                except
                  Year := 0;
                end;
                Temp := Copy(Text, Pos('MM', FEditFormat), 2);
                try
                  Month := StrToInt(Temp);
                except
                  Month := 0;
                end;
                YoonFlag := (Year mod 4 = 0) and ((Year mod 100 <> 0) or
                            (Year mod 400 = 0));
                if FEditFormat[RealPos - 1] = 'D' then
                begin
                  if Text[RealPos - 1] in ['0'] then ValidChar := ['1'..'9']
                  else if Text[RealPos - 1] in ['1'] then ValidChar := ['0'..'9']
                  else if Text[RealPos - 1] = '2' then
                       begin
                         if Month = 2 then
                           if YoonFlag then ValidChar := ['0'..'9']
                           else ValidChar := ['0'..'8']
                         else ValidChar := ['0'..'9']
                       end
                  else if Text[RealPos - 1] = '3' then
                         if Month in [1, 3, 5, 7, 8, 10, 12] then
                           ValidChar := ['0'..'1']
                         else ValidChar := ['0'];
                end
                else if Month = 2 then ValidChar := ['0'..'2']
                     else ValidChar := ['0'..'3'];
              end;
        else  ValidChar := [];
      end;
      
    if (ValidChar <> []) and (Key in ValidChar) and
       (MaxLength <> 0) and (RealPos <= MaxLength) then Result := True
    else Result := False;
  end;
end;

function TInplaceEdit.IsNullText: Boolean;
var
  i: Integer;
  Temp: String;
begin
  Temp := EditText;
  if (FEditType <> etNumber) and
     (FEditFormat <> '') then
  begin
    Temp := '';
    for i := 1 to MaxLength do
    begin
      if (FEditFormat[i] in FEditChar) and
         (Length(EditText) >= i) and
         (EditText[i] <> '') and (EditText[i] <> ' ') then
        Temp := Temp + EditText[i];
    end;
  end;
  Temp := TrimRight(Temp);
  if Temp = '' then Result := True
  else Result := False;
end;

function TInplaceEdit.NullToVariant: Variant;
var
  i: Integer;
  Temp: String;
begin
  Result := EditText;
  if FEditType = etNumber then
  begin
    Temp := '';
    if Length(EditText) > 0 then
      for i := 1 to Length(EditText) do
        if EditText[i] in ['0'..'9', '-', '+', '.', 'E'] then Temp := Temp + EditText[i];
    if Temp <> '' then Result := Temp
    else Result := '0';
  end
  else if (FEditType in [etDate, etDateYM]) and (IsNullText) then Result := Variant('');
end;

procedure TInplaceEdit.Clear;
begin
  inherited;
  SetFormatText;
end;

procedure TInplaceEdit.WMPaste(var Message: TMessage);
begin
  FModified := True;
  inherited;
end;

procedure TInplaceEdit.WMCut(var Message: TMessage);
begin
  FModified := True;
  inherited;
end;

procedure TInplaceEdit.CMEnter(var Message: TCMEnter);
begin
  inherited;
//  if SysLocale.FarEast then
//    inherited ReadOnly := False;
  if (FEditType = etNumber) and (MaxLength > 0) and
     (Pos('.', FEditFormat) > 0) then
  begin
    NumLength := MaxLength;
    MaxLength := NumLength + 1;
  end;
  UnFormatText;
  FOldValue := EditText;
  FModified := False;
  SetFocused(True);
end;

function TInplaceEdit.IsValidText: Boolean;
var
  I: Integer;
  Temp: String;
begin
  Result := False;
  if (FRequired) and (IsNullText) then
  begin
    exit;
  end;
  if (FEditType <> etString) and not (IsNullText) then
  begin
    if FEditType <> etNumber then
    begin
      try
        if FEditType = etDate then Text := DatetoStr(StrToDate(Text))
        else Text := FormatDateTime(FEditFormat, StrToDate(Text + FormatSettings.DateSeparator + '01'));
      except
        exit;
      end;
    end
    else
    begin
      try
        if Pos('.', FEditFormat) > 0 then
          Temp := Copy(FEditFormat, Pos('.', FEditFormat) + 1,
                       Pos(';', FEditFormat) - Pos('.', FEditFormat) - 1);
        if (Pos('.', EditText) <= 0) and
           (Pos('.', FEditFormat) > 0) and
           (Length(EditText) >= MaxLength - Length(Temp) - 1) then
          EditText := Copy(EditText, 1, MaxLength - Length(Temp) - 1);
        Text := FormatFloat(FEditFormat, StrToFloat(EditText));
      except
        exit;
      end;
    end;
  end;
  Result := True;
end;

procedure TInplaceEdit.CMExit(var Message: TCMExit);
begin
  if not IsValidText then
  begin
    MessageBeep(MB_ICONERROR);
    exit;
  end;
  
  if (FEditType = etNumber) and (NumLength > 0) and
     (Pos('.', FEditFormat) > 0) then MaxLength := NumLength;
  SetFocused(False);
  SetCursor(Length(Text));
  DoExit;
end;

procedure TInplaceEdit.WMPaint(var Message: TWMPaint);
var
  Left: Integer;
  Margins: TPoint;
  R: TRect;
  DC: HDC;
  PS: TPaintStruct;
  S: string;
begin
  if ((FAlignment = taLeftJustify) or FFocused) and
     not (csPaintCopy in ControlState) then
  begin
    inherited;
    Exit;
  end;
{ Since edit controls do not handle justification unless multi-line (and
  then only poorly) we will draw right and center justify manually unless
  the edit has the focus. }
  if FCanvas = nil then
  begin
    FCanvas := TControlCanvas.Create;
    FCanvas.Control := Self;
  end;
  DC := Message.DC;
  if DC = 0 then DC := BeginPaint(Handle, PS);
  FCanvas.Handle := DC;
  try
    FCanvas.Font.Assign(Font);
    if not (csDesigning in ComponentState) and
       not Enabled and not FFocused then FCanvas.Font.Color := clGrayText;
    with FCanvas do
    begin
      R := ClientRect;
      if not (NewStyleControls and Ctl3D) and (BorderStyle = bsSingle) then
      begin
        Brush.Color := clWindowFrame;
        FrameRect(R);
        InflateRect(R, -1, -1);
      end;
      Brush.Color := Color;
      S := EditText;
      if PasswordChar <> #0 then FillChar(S[1], Length(S), PasswordChar);
      Margins := GetTextMargins;
      case FAlignment of
        taLeftJustify: Left := Margins.X;
        taRightJustify: Left := ClientWidth - TextWidth(S) - Margins.X - 1;
      else
        Left := (ClientWidth - TextWidth(S)) div 2;
      end;
      TextRect(R, Left, Margins.Y, S);
    end;
  finally
    FCanvas.Handle := 0;
    if Message.DC = 0 then EndPaint(Handle, PS);
  end;
end;

function TInplaceEdit.GetTextMargins: TPoint;
var
  DC: HDC;
  SaveFont: HFont;
  I: Integer;
  SysMetrics, Metrics: TTextMetric;
begin
  if NewStyleControls then
  begin
    if BorderStyle = bsNone then I := 0 else
      if Ctl3D then I := 1 else I := 2;
    Result.X := SendMessage(Handle, EM_GETMARGINS, 0, 0) and $0000FFFF + I;
    Result.Y := I;
  end else
  begin
    if BorderStyle = bsNone then I := 0 else
    begin
      DC := GetDC(0);
      GetTextMetrics(DC, SysMetrics);
      SaveFont := SelectObject(DC, Font.Handle);
      GetTextMetrics(DC, Metrics);
      SelectObject(DC, SaveFont);
      ReleaseDC(0, DC);
      I := SysMetrics.tmHeight;
      if I > Metrics.tmHeight then I := Metrics.tmHeight;
      I := I div 4;
    end;
    Result.X := I;
    Result.Y := I;
  end;
end;

function TInplaceEdit.GetText: String;
begin
  Result := inherited Text;
end;

procedure TInplaceEdit.SetText(Value: String);
begin
  inherited Text := Value;
  SetFormatText;
  FText := EditText;
end;

procedure TInplaceEdit.SetModified(Value: Boolean);
begin
{  if HandleAllocated then
    SendMessage(Handle, EM_SETMODIFY, Byte(Value), 0) else
    FModified := Value; }
    FModified := Value; 
end;

end.
