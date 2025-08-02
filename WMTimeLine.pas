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
  ExtCtrls, Mask, MMSystem, ActiveX, SyncObjs, Vcl.Themes, DirectShow9, WMF9,
  Jpeg, GIFImg, Commctrl, System.Generics.Collections,
  WMUtils, WMTools, WMControls, LAVFilterCLSID;

resourcestring
  SSnapHint = 'Snap(S)';
  SExpandHint = 'Expand/Collapse Track';
  STrackOutputHint = 'Toggle Track Output';
  STrackLockHint = 'Toggle Track Lock';
  SDisplayStyleHint = 'Set Display Style';

const
  crTrackHead = 101;
  crTrackTail = 102;

  MAX_WRITE_BUFSIZE = 1024;//65536;
  DRAG_THRESHOLD = 5;

  GROUP_VERTSPLIT_SIZE = 4;

  HORZSCROLL_DETECT_SIZE = 8;

  HORZSCROLL_AUTO_FRAME_COUNT = 10;

const
  ControlBarHeight      = 18;
  SnapSize = 20;

  ScrollInitRepeatPause = 400;  { pause before repeat timer (ms) }
  ScrollRepeatPause     = 100;  { pause before hint window displays (ms)}

  WM_REPEATSCROLL       = WM_USER + 2001;

type
  TGradientOrientation = (grHorizontal, grVertical);
  TTrimTrackType = (ttHead, ttTail);

  TTimeZone = class;
  TTimeZoneProperty = class;
  TCompositionBarProperty = class;
  TZoomBarProperty = class;

  TGroupProperty = class;
  TVideoGroupProperty = class;
  TAudioGroupProperty = class;
  TDataGroupProperty = class;

  TTrackProperty = class;
  TVideoTrackProperty = class;
  TAudioTrackProperty = class;
  TDataTrackProperty = class;

  TRailControl = class;
  TDragControl = class;

  TBottomLineControl = class;
  TGroup = class;
  TVideoGroup = class;
  TAudioGroup = class;
  TDataGroup = class;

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
  TDataComposition = class;

  TTimecodeBar = class;
  TGroupBar = class;
  TVideoGroupBar = class;
  TAudioGroupBar = class;
  TDataGroupBar = class;
  TCompositionBar = class;
  TVideoCompositionBar = class;
  TAudioCompositionBar = class;
  TDataCompositionBar = class;
  TControlBar = class;

  TScrollProperty = class;
  TScrollControl = class;
  TVertScrollControl = class;
  THorzScrollControl = class;
  THorzScrollBar = class;

  TInplaceEdit = class;

  THorzScrollThread = class;
  TVideoVertScrollThread = class;
  TAudioVertScrollThread = class;
  TDataVertScrollThread = class;

  TTimeLineHint = class;
  TTrackHintThread = class;

  TWMTimeLine = class;

  TTrackCustomDrawEvent = procedure(Sender: TObject; ATrack: TTrack; ACanvas: TCanvas; ARect: TRect; var ACustomDraw: Boolean) of object;

  TTrackHintEvent = procedure(Sender: TObject; Track: TTrack; var HintStr: String) of object;

  TTrackDragOverEvent = procedure(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean) of object;
  TTrackDragDropEvent = procedure(Sender, Source: TObject; X, Y: Integer) of object;
  TTrackDragCancelEvent = procedure(Sender, Source: TObject; X, Y: Integer) of object;

  TTrackTrimOverEvent = procedure(Sender: TObject; X, Y: Integer) of object;
  TTrackTrimDropEvent = procedure(Sender: TObject; X, Y: Integer) of object;
  TTrackTrimCancelEvent = procedure(Sender: TObject; X, Y: Integer) of object;

  TTransitionTrimOverEvent = procedure(Sender: TObject; X, Y: Integer) of object;
  TTransitionTrimDropEvent = procedure(Sender: TObject; X, Y: Integer) of object;
  TTransitionTrimCancelEvent = procedure(Sender: TObject; X, Y: Integer) of object;

  TTLFrameNumberNotifyEvent = procedure(Sender: TObject; FrameNumber: Integer) of object;

  TVideoGroupDrawEvent = procedure(Sender: TObject; Panel: TVideoComposition;
    Index: Integer) of object;

  TAudioGroupDrawEvent = procedure(Sender: TObject; Panel: TAudioComposition;
    Index: Integer) of object;
  TAudioTrackOutputEvent = procedure(Sender: TObject; Index: Integer; Output: Boolean) of object;

  TDataGroupDrawEvent = procedure(Sender: TObject; Panel: TDataComposition;
    Index: Integer) of object;

  TTLHorzScrollEvent = procedure(Sender: TObject; ScrollPos: Integer) of object;

  TTLVertScrollEvent = procedure(Sender: TObject; ScrollPos: Integer) of object;

  TTLZoomChangeEvent = procedure(Sender: TObject; Position: Integer) of object;

  THitTest = (htVideoBlank, htAudioBlank, htDataBlank, htVideoComp, htAudioComp, htDataComp, htVideoScroll, htAudioScroll, htDataScroll,
              htVideoBarBlank, htAudioBarBlank, htDataBarBlank, htVideoCompBar, htAudioCompBar, htDataCompBar,
              htAudioGroupBarVertSplit, htAudioGroupVertSplit, htDataGroupBarVertSplit, htDataGroupVertSplit, htVideoCompSplit, htAudioCompSplit, htDataCompSplit, htCompHorzSplit,
              htTrackHeadSizing, htTrackTailSizing,
              htTransitionHead, htTransitionHeadSizing, htTransitionTail, htTransitionTailSizing,
              htHorzScroll, htTimecodeBar, htTimeZone, htControlBar, htRail, htRailLine,
              htToLeft, htToRight, htToTop, htToBottom, htNowhere);

  THitTests = set of THitTest;

  TCompositionStyle = (csExpand, csCollapse);
  TVideoDisplayStyle = (vsHeadOnly, vsHeadTail, vsFrames, vsNameOnly);
  TAudioDisplayStyle = (asWaveForm, asNameOnly);
  TDataDisplayStyle = (dsHeadOnly, dsHeadTail, dsFrames, dsNameOnly);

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

  TScrollType = (ssNormal, ssMetro);

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMTimeLine = class(TCustomControl)
  private
    { Private declarations }
    FCompositionBarProperty: TCompositionBarProperty;
    FZoomBarProperty: TZoomBarProperty;

    FVideoGroupProperty: TVideoGroupProperty;
    FAudioGroupProperty: TAudioGroupProperty;
    FDataGroupProperty: TDataGroupProperty;

    FVideoTrackProperty: TVideoTrackProperty;
    FAudioTrackProperty: TAudioTrackProperty;
    FDataTrackProperty: TDataTrackProperty;

    FTimeZone: TTimeZone;
    FTimeZoneProperty: TTimeZoneProperty;
    FHorzScrollThread: THorzScrollThread;
    FVideoVertScrollThread: TVideoVertScrollThread;
    FAudioVertScrollThread: TAudioVertScrollThread;
    FDataVertScrollThread: TDataVertScrollThread;

    FTrackHintThread: TTrackHintThread;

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
    FScrollExt: Integer;

    FLineDC: HDC;
    FLineBrush: TBrush;
    FLinePrevBrush: HBrush;
    FLineBitmap: TBitmap;
    FLineDrawed: Boolean;
    FLineXPos: Integer;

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

    FHorzScrolling: Boolean;
    FDragSelectBitmap: TBitmap;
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

    FVideoTrimDC: HDC;
    FVideoTrimBrush: TBrush;
    FVideoTrimPrevBrush: HBrush;

    FAudioTrimDC: HDC;
    FAudioTrimBrush: TBrush;
    FAudioTrimPrevBrush: HBrush;

    FDataTrimDC: HDC;
    FDataTrimBrush: TBrush;
    FDataTrimPrevBrush: HBrush;

    FSplitDC: HDC;
    FSplitBrush: TBrush;
    FSplitPrevBrush: HBrush;
    FSplitYPos: Integer;
    FSplitXPos: Integer;

//    FGroupBarVertSplitRect: TRect;
//    FGroupBarVertSplitInnered: Boolean;
//    FGroupBarVertSplitEnabled: Boolean;

    FAudioGroupBarVertSplitRect: TRect;
    FAudioGroupBarVertSplitInnered: Boolean;
    FAudioGroupBarVertSplitEnabled: Boolean;

    FDataGroupBarVertSplitRect: TRect;
    FDataGroupBarVertSplitInnered: Boolean;
    FDataGroupBarVertSplitEnabled: Boolean;

//    FGroupVertSplitRect: TRect;
//    FGroupVertSplitInnered: Boolean;
//    FGroupVertSplitEnabled: Boolean;

    FAudioGroupVertSplitRect: TRect;
    FAudioGroupVertSplitInnered: Boolean;
    FAudioGroupVertSplitEnabled: Boolean;

    FDataGroupVertSplitRect: TRect;
    FDataGroupVertSplitInnered: Boolean;
    FDataGroupVertSplitEnabled: Boolean;

    FCompVertSplitBar: TCompositionBar;
    FCompVertSplitInnered: Boolean;
    FVideoCompVertSplitEnabled: Boolean;
    FAudioCompVertSplitEnabled: Boolean;
    FDataCompVertSplitEnabled: Boolean;
    FNewCompHeight: Integer;

    FCompHorzSplitRect: TRect;
    FCompHorzSplitInnered: Boolean;
    FCompHorzSplitEnabled: Boolean;
    FNewCompWidth: Integer;

    FNowhereTopRect: TRect;
    FNowhereBottomRect: TRect;

    FFrameNumber: Integer;
    FMarkIn: Integer;
    FMarkOut: Integer;
    FFrameSelectEnabled: Boolean;

    FVideoCompositionList: TList;
    FAudioCompositionList: TList;
    FDataCompositionList: TList;

    FRailControl: TRailControl;
    FDragControl: TDragControl;
    FVideoGroup: TVideoGroup;
    FAudioGroup: TAudioGroup;
    FDataGroup: TDataGroup;

    FTimecodeBar: TTimecodeBar;
    FVideoGroupBar: TVideoGroupBar;
    FAudioGroupBar: TAudioGroupBar;
    FDataGroupBar: TDataGroupBar;

    FControlBar: TControlBar;

    FVideoVertScroll: TVertScrollControl;
    FAudioVertScroll: TVertScrollControl;
    FDataVertScroll: TVertScrollControl;

    FHorzScrollBar: THorzScrollBar;
    FHorzScrollControl: THorzScrollControl;

    FTrackSelectEnabled: Boolean;
//    FSelectedTracks: TTracks;
    FDragTrackPossible: Boolean;
//    FDragTracks: TTracks;
    FDragOrgRect: TRect;
    FDragSourceGroup: TGroup;
    FDragSourceComp: TComposition;
    FDragTargetComp: TComposition;
    FDragSourcePoint: TPoint;
    FDragTargetPoint: TPoint;
    FDragHotSpotX: Integer;
    FDragSaveHotSpotX: Integer;
    FDragFrames: Integer;
    FDragXPos: Integer;
    FDragSplitXPos: Integer;
    FDragImage: TDragImageList;
    FDragLeftOffet: Integer;
    FDragRightOffset: Integer;
    FDragScrolled: Boolean;
    FDragTracking: Boolean;
    FDragAccept: Boolean;
    FDragReCreateImage: Boolean;
    FDragStart: Boolean;

    FTrackTrimEnabled: Boolean;
    FTrimTrack: TTrack;
    FTrimTrackPossible: Boolean;
    FTrimTrackType: TTrimTrackType;
    FTrimTracking: Boolean;
    FTrimScrolled: Boolean;

    FTrimTransitionPossible: Boolean;
    FTrimTransitioning: Boolean;
    FTrimTransition: TTransition;

    FSelectedTrackList: TList;
    FSelectedTransitionList: TList;
    FDragTrackList: TList;

    FLeftClicked: Boolean;
    FClickMoved: Boolean;

//    FSelectedVideoCompositionBar: TCompositionBar;
//    FSelectedAudioCompositionBar: TCompositionBar;
//    FSelectedDataCompositionBar: TCompositionBar;

    FNewAppProc, FOldAppProc: TFarProc;

    FLeftClickPoint: TPoint;
    FViewSplitter: Boolean;

    FTimeLineHint: TTimeLineHint;

    FScrollType: TScrollType;
    FScrollProperty: TScrollProperty;
    FHorzScrollRate: Double;
    FVideoVertScrollRate: Double;
    FAudioVertScrollRate: Double;
    FDataVertScrollRate: Double;


    FOnTrackCustomDrawEvent: TTrackCustomDrawEvent;
    FOnTrackHintEvent: TTrackHintEvent;

    FOnTrackDragOverEvent: TTrackDragOverEvent;
    FOnTrackDragDropEvent: TTrackDragDropEvent;
    FOnTrackDragCancelEvent: TTrackDragCancelEvent;

    FOnTrackTrimOverEvent: TTrackTrimOverEvent;
    FOnTrackTrimDropEvent: TTrackTrimDropEvent;
    FOnTrackTrimCancelEvent: TTrackTrimCancelEvent;

    FOnTransitionTrimOverEvent: TTransitionTrimOverEvent;
    FOnTransitionTrimDropEvent: TTransitionTrimDropEvent;
    FOnTransitionTrimCancelEvent: TTransitionTrimCancelEvent;

    FOnFrameNumberChangedEvent: TTLFrameNumberNotifyEvent;
    FOnMarkInSelectedEvent: TTLFrameNumberNotifyEvent;
    FOnMarkOutSelectedEvent: TTLFrameNumberNotifyEvent;

    FOnFrameNumberSelectedEvent: TTLFrameNumberNotifyEvent;
    FOnVideoGroupDrawEvent: TVideoGroupDrawEvent;
    FOnAudioGroupDrawEvent: TAudioGroupDrawEvent;
    FOnAudioTrackOutputEvent: TAudioTrackOutputEvent;
    FOnDataGroupDrawEvent: TDataGroupDrawEvent;
    FOnHorzScrollEvent: TTLHorzScrollEvent;
    FOnVideoGroupVertScrollEvent: TTLVertScrollEvent;
    FOnAudioGroupVertScrollEvent: TTLVertScrollEvent;
    FOnDataGroupVertScrollEvent: TTLVertScrollEvent;
    FOnSizeChangedEvent: TNotifyEvent;
    FOnZoomChangeEvent: TTLZoomChangeEvent;
    FOnZoomPrevClickEvent: TNotifyEvent;
    FOnZoomNextClickEvent: TNotifyEvent;

    class constructor Create;
    class destructor Destroy;

    function GetTimeZoneProperty: TTimeZoneProperty;
    function GetCompositionBarProperty: TCompositionBarProperty;
    function GetZoomBarProperty: TZoomBarProperty;

    function GetVideoGroupProperty: TVideoGroupProperty;
    function GetAudioGroupProperty: TAudioGroupProperty;
    function GetDataGroupProperty: TDataGroupProperty;

    function GetVideoTrackProperty: TVideoTrackProperty;
    function GetAudioTrackProperty: TAudioTrackProperty;
    function GetDataTrackProperty: TDataTrackProperty;

    function GetVideoComposition(Index: Integer): TVideoComposition;
    function GetAudioComposition(Index: Integer): TAudioComposition;
    function GetDataComposition(Index: Integer): TDataComposition;
    function GetVideoCompositionBar(Index: Integer): TVideoCompositionBar;
    function GetAudioCompositionBar(Index: Integer): TAudioCompositionBar;
    function GetDataCompositionBar(Index: Integer): TDataCompositionBar;

    function GetHorzScrollPosition: Integer;
    function GetHorzScrollRange: Integer;

    function GetVideoVertScrollPosition: Integer;
    function GetVideoVertScrollRange: Integer;

    function GetAudioVertScrollPosition: Integer;
    function GetAudioVertScrollRange: Integer;

    function GetDataVertScrollPosition: Integer;
    function GetDataVertScrollRange: Integer;

//    function GetSelectedTracks: TTracks;

    function GetViewMinFrameNumber: Integer;
    function GetViewMaxFrameNumber: Integer;
    function GetMaxFrameNumber: Integer;

    function GetMinInPoint: Integer;
    function GetMaxOutPoint: Integer;

//    function GetSelectedTrack: TTrack;
//    function GetSelectedTransition: TTransition;

    function GetScrollProperty: TScrollProperty;

    procedure SetAspectRatioX(Value: Word);
    procedure SetAspectRatioY(Value: Word);

    procedure SetTimeZoneProperty(const Value: TTimeZoneProperty);
    procedure SetCompositionBarProperty(const Value: TCompositionBarProperty);
    procedure SetZoomBarProperty(const Value: TZoomBarProperty);

    procedure SetVideoGroupProperty(const Value: TVideoGroupProperty);
    procedure SetAudioGroupProperty(const Value: TAudioGroupProperty);
    procedure SetDataGroupProperty(const Value: TDataGroupProperty);

    procedure SetVideoTrackProperty(const Value: TVideoTrackProperty);
    procedure SetAudioTrackProperty(const Value: TAudioTrackProperty);
    procedure SetDataTrackProperty(const Value: TDataTrackProperty);

    procedure SetFrameNumber(const Value: Integer);
    procedure SetMarkIn(Value: Integer);
    procedure SetMarkOut(Value: Integer);
    procedure SetVideoComposition(Index: Integer; Value: TVideoComposition);
    procedure SetAudioComposition(Index: Integer; Value: TAudioComposition);
    procedure SetDataComposition(Index: Integer; Value: TDataComposition);
    procedure SetVideoCompositionBar(Index: Integer; Value: TVideoCompositionBar);
    procedure SetAudioCompositionBar(Index: Integer; Value: TAudioCompositionBar);
    procedure SetDataCompositionBar(Index: Integer; Value: TDataCompositionBar);
    procedure SetWorkAreaVisible(Value: Boolean);

    procedure SetDragSelectRect(Value: TRect);
//    procedure SetSelectedTracks(Value: TTracks);

    procedure SetScrollType(const Value: TScrollType);
    procedure SetScrollProperty(const AValue: TScrollProperty);

    procedure IndexingVideoComposition;
    procedure IndexingAudioComposition;
    procedure IndexingDataComposition;

    procedure CreateVideoComposition(ACount: Integer);
    procedure CreateAudioComposition(ACount: Integer);
    procedure CreateDataComposition(ACount: Integer);

    procedure UpdateScrollControl;
    procedure UpdateScrollRange;
    procedure UpdateHorzScrollPosition(ADeltaPosition: Integer);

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

    procedure DrawRail;

    procedure DrawDragSelectRect(ADrawXPos: Integer = -1);

//    procedure DrawDragSelectPrev;
//    procedure DrawDragSelectNext;

    procedure DrawDragLinePrev;
    procedure DrawDragLineNext(APrevSave: Boolean = True);

    procedure DrawTrackTrimRect(ADrawXPos: Integer = -1);
    procedure DrawTransitionTrimRect(ADrawXPos: Integer = -1);

    procedure DrawVertSplit(ADrawXPos: Integer = -1);
    procedure CalcAudioGroupHightRate(Y: Integer);
    procedure CalcDataGroupHightRate(Y: Integer);
    procedure CalcGroupVertSplitSize(Y: Integer);
    procedure CalcCompVertSplitSize(Y: Integer);

    procedure DrawHorzSplit(ADrawXPos: Integer = -1);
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
    procedure DoTrimTrackCancel(X, Y: Integer);
    procedure DoEndTrimTrack(X, Y: Integer);

    procedure DoStartTrimTransition(X, Y: Integer);
    procedure DoTrimTransitionOver(X, Y: Integer);
    procedure DoTrimTransitionDrop(X, Y: Integer);
    procedure DoTrimTransitionCancel(X, Y: Integer);
    procedure DoEndTrimTransition(X, Y: Integer);

    procedure KeyDown(var Key: Word; Shift: TShiftState); override;

    procedure CreateMetroScrollers;
    procedure DestroyMetroScrollers;

    property VideoCompositionList: TList read FVideoCompositionList;
    property AudioCompositionList: TList read FAudioCompositionList;
    property DataCompositionList: TList read FDataCompositionList;
  public
    { Public declarations }
    FCnt: Integer;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Invalidate; override;

    procedure BeginUpdateCompositions;
    procedure EndUpdateCompositions;

    function AddVideoComposition(AAdjust: Boolean = True): TComposition;
    function AddAudioComposition(AAdjust: Boolean = True): TComposition;
    function AddDataComposition(AAdjust: Boolean = True): TComposition;
    function InsertVideoComposition(AIndex: Integer; AAdjust: Boolean = True): TComposition;
    function InsertAudioComposition(AIndex: Integer; AAdjust: Boolean = True): TComposition;
    function InsertDataComposition(AIndex: Integer; AAdjust: Boolean = True): TComposition;
    procedure DeleteVideoComposition(AIndex: Integer; AAdjust: Boolean = True);
    procedure DeleteAudioComposition(AIndex: Integer; AAdjust: Boolean = True);
    procedure DeleteDataComposition(AIndex: Integer; AAdjust: Boolean = True);

    function GetFrameNumberFromXPos(X: Integer): Integer;
    function GetXPosFromFrameNumber(F: Integer): Integer;

    function GetHitTestInfoAt(X, Y: Integer): THitTests;
    function GetGroupAt(X, Y: Integer): TGroup;
    function GetCompositionAt(X, Y: Integer): TComposition;
    function GetCompositionBarAt(X, Y: Integer): TCompositionBar;
    function MoveDragComp(ATrack: TTrack; ACount: Integer): Boolean;
    function GetGapComp(ASrcComp, ADestComp: TComposition): Integer;

    function GetDragMinVideoComp: TComposition;
    function GetDragMinAudioComp: TComposition;
    function GetDragMinDataComp: TComposition;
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

    property TimeLineHint: TTimeLineHint read FTimeLineHint;

    property TimeZone: TTimeZone read FTimeZone;
    property VideoGroup: TVideoGroup read FVideoGroup;
    property AudioGroup: TAudioGroup read FAudioGroup;
    property DataGroup: TDataGroup read FDataGroup;
    property TimecodeBar: TTimecodeBar read FTimecodeBar;
    property VideoGroupBar: TVideoGroupBar read FVideoGroupBar;
    property AudioGroupBar: TAudioGroupBar read FAudioGroupBar;
    property DataGroupBar: TDataGroupBar read FDataGroupBar;
    property ControlBar: TControlBar read FControlBar;
    property HorzScrollBar: THorzScrollBar read FHorzScrollBar;
    property HorzScrollControl: THorzScrollControl read FHorzScrollControl;
    property VideoVertScroll: TVertScrollControl read FVideoVertScroll;
    property AudioVertScroll: TVertScrollControl read FAudioVertScroll;
    property DataVertScroll: TVertScrollControl read FDataVertScroll;
    property DragControl: TDragControl read FDragControl;
    property RailControl: TRailControl read FRailControl;

    property AudioGroupBarVertSplitEnabled: Boolean read FAudioGroupBarVertSplitEnabled write FAudioGroupBarVertSplitEnabled;
    property AudioGroupVertSplitEnabled: Boolean read FAudioGroupVertSplitEnabled write FAudioGroupVertSplitEnabled;
    property DataGroupBarVertSplitEnabled: Boolean read FDataGroupBarVertSplitEnabled write FDataGroupBarVertSplitEnabled;
    property DataGroupVertSplitEnabled: Boolean read FDataGroupVertSplitEnabled write FDataGroupVertSplitEnabled;
    property VideoCompVertSplitEnabled: Boolean read FVideoCompVertSplitEnabled write FVideoCompVertSplitEnabled;
    property AudioCompVertSplitEnabled: Boolean read FAudioCompVertSplitEnabled write FAudioCompVertSplitEnabled;
    property DataCompVertSplitEnabled: Boolean read FDataCompVertSplitEnabled write FDataCompVertSplitEnabled;
    property CompHorzSplitEnabled: Boolean read FCompHorzSplitEnabled write FCompHorzSplitEnabled;

    property VideoCompositions[Index: Integer]: TVideoComposition read GetVideoComposition write SetVideoComposition; default;
    property AudioCompositions[Index: Integer]: TAudioComposition read GetAudioComposition write SetAudioComposition;
    property DataCompositions[Index: Integer]: TDataComposition read GetDataComposition write SetDataComposition;

    property VideoCompositionBars[Index: Integer]: TVideoCompositionBar read GetVideoCompositionBar write SetVideoCompositionBar;
    property AudioCompositionBars[Index: Integer]: TAudioCompositionBar read GetAudioCompositionBar write SetAudioCompositionBar;
    property DataCompositionBars[Index: Integer]: TDataCompositionBar read GetDataCompositionBar write SetDataCompositionBar;

    property LineXPos: Integer read FLineXPos write FLineXPos;

    property HorzScrollPosition: Integer read GetHorzScrollPosition;
    property HorzScrollRange: Integer read GetHorzScrollRange;

    property VideoVertScrollPosition: Integer read GetVideoVertScrollPosition;
    property VideoVertScrollRange: Integer read GetVideoVertScrollRange;

    property AudioVertScrollPosition: Integer read GetAudioVertScrollPosition;
    property AudioVertScrollRange: Integer read GetAudioVertScrollRange;

    property DataVertScrollPosition: Integer read GetDataVertScrollPosition;
    property DataVertScrollRange: Integer read GetDataVertScrollRange;

    property TrackSelectEnabled: Boolean read FTrackSelectEnabled write FTrackSelectEnabled;
    property DragSelecting: Boolean read FDragSelecting;
    property DragSelectRect: TRect read FDragSelectRect write SetDragSelectRect;

    property TrackTrimEnabled: Boolean read FTrackTrimEnabled write FTrackTrimEnabled;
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

//    property SelectedVideoCompositionBar: TCompositionBar read FSelectedVideoCompositionBar;
//    property SelectedAudioCompositionBar: TCompositionBar read FSelectedAudioCompositionBar;
//    property SelectedDataCompositionBar: TCompositionBar read FSelectedDataCompositionBar;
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

    property FrameNumber: Integer read FFrameNumber write SetFrameNumber;
    property TimeZoneProperty: TTimeZoneProperty read GetTimeZoneProperty write SetTimeZoneProperty;
    property CompositionBarProperty: TCompositionBarProperty read GetCompositionBarProperty write SetCompositionBarProperty;
    property ZoomBarProperty: TZoomBarProperty read GetZoomBarProperty write SetZoomBarProperty;

    property VideoGroupProperty: TVideoGroupProperty read GetVideoGroupProperty write SetVideoGroupProperty;
    property AudioGroupProperty: TAudioGroupProperty read GetAudioGroupProperty write SetAudioGroupProperty;
    property DataGroupProperty: TDataGroupProperty read GetDataGroupProperty write SetDataGroupProperty;

    property VideoTrackProperty: TVideoTrackProperty read GetVideoTrackProperty write SetVideoTrackProperty;
    property AudioTrackProperty: TAudioTrackProperty read GetAudioTrackProperty write SetAudioTrackProperty;
    property DataTrackProperty: TDataTrackProperty read GetDataTrackProperty write SetDataTrackProperty;

    property WorkAreaVisible: Boolean read FWorkAreaVisible write SetWorkAreaVisible;

    property ScrollType:TScrollType read FScrollType write SetScrollType default ssNormal;
    property ScrollProperty: TScrollProperty read GetScrollProperty write SetScrollProperty;

    property OnTrackCustomDrawEvent: TTrackCustomDrawEvent read FOnTrackCustomDrawEvent write FOnTrackCustomDrawEvent;
    property OnTrackHintEvent: TTrackHintEvent read FOnTrackHintEvent write FOnTrackHintEvent;

    property OnTrackDragOverEvent: TTrackDragOverEvent read FOnTrackDragOverEvent write FOnTrackDragOverEvent;
    property OnTrackDragDropEvent: TTrackDragDropEvent read FOnTrackDragDropEvent write FOnTrackDragDropEvent;
    property OnTrackDragCancelEvent: TTrackDragCancelEvent read FOnTrackDragCancelEvent write FOnTrackDragCancelEvent;

    property OnTrackTrimOverEvent: TTrackTrimOverEvent read FOnTrackTrimOverEvent write FOnTrackTrimOverEvent;
    property OnTrackTrimDropEvent: TTrackTrimDropEvent read FOnTrackTrimDropEvent write FOnTrackTrimDropEvent;
    property OnTrackTrimCancelEvent: TTrackTrimCancelEvent read FOnTrackTrimCancelEvent write FOnTrackTrimCancelEvent;

    property OnTransitionTrimOverEvent: TTransitionTrimOverEvent read FOnTransitionTrimOverEvent write FOnTransitionTrimOverEvent;
    property OnTransitionTrimDropEvent: TTransitionTrimDropEvent read FOnTransitionTrimDropEvent write FOnTransitionTrimDropEvent;
    property OnTransitionTrimCancelEvent: TTransitionTrimCancelEvent read FOnTransitionTrimCancelEvent write FOnTransitionTrimCancelEvent;

    property OnFrameNumberChangedEvent: TTLFrameNumberNotifyEvent read FOnFrameNumberChangedEvent write FOnFrameNumberChangedEvent;
    property OnMarkInSelectedEvent: TTLFrameNumberNotifyEvent read FOnMarkInSelectedEvent write FOnMarkInSelectedEvent;
    property OnMarkOutSelectedEvent: TTLFrameNumberNotifyEvent read FOnMarkOutSelectedEvent write FOnMarkOutSelectedEvent;

    property OnFrameNumberSelectedEvent: TTLFrameNumberNotifyEvent read FOnFrameNumberSelectedEvent write FOnFrameNumberSelectedEvent;
    property OnVideoGroupDrawEvent: TVideoGroupDrawEvent read FOnVideoGroupDrawEvent write FOnVideoGroupDrawEvent;
    property OnAudioGroupDrawEvent: TAudioGroupDrawEvent read FOnAudioGroupDrawEvent write FOnAudioGroupDrawEvent;
    property OnAudioTrackOutputEvent: TAudioTrackOutputEvent read FOnAudioTrackOutputEvent write FOnAudioTrackOutputEvent;
    property OnDataGroupDrawEvent: TDataGroupDrawEvent read FOnDataGroupDrawEvent write FOnDataGroupDrawEvent;
    property OnHorzScrollEvent: TTLHorzScrollEvent read FOnHorzScrollEvent write FOnHorzScrollEvent;
    property OnVideoGroupVertScrollEvent: TTLVertScrollEvent read FOnVideoGroupVertScrollEvent write FOnVideoGroupVertScrollEvent;
    property OnAudioGroupVertScrollEvent: TTLVertScrollEvent read FOnAudioGroupVertScrollEvent write FOnAudioGroupVertScrollEvent;
    property OnDataGroupVertScrollEvent: TTLVertScrollEvent read FOnDataGroupVertScrollEvent write FOnDataGroupVertScrollEvent;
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
    FFrameStart: Integer;
    FFrameCount: Integer;
    FFrameRate: Double;
    FFrameStep: Integer;
    FFrameGap: Integer;
    FFrameSkip: Integer;

    FFrameDayReset: Boolean;

    FBarGap: Integer;
    FBarLarge: Integer;
    FBarSmall: Integer;
    FBarColor: TColor;

    FColor: TColor;
    FColorTo: TColor;

    FMarkColor: TColor;
    FMarkLineColor: TColor;

    FFont: TFont;

    FRailImage: TPicture;
    FRailBarColor: TColor;
    FRailBarVisible: Boolean;

    FSnap: Boolean;
    FVisible: Boolean;

    FUpdating: Boolean;

    procedure SetHeight(Value: Integer);

    procedure SetFrameStart(Value: Integer);
    procedure SetFrameCount(Value: Integer);
    procedure SetFrameRate(Value: Double);
    procedure SetFrameStep(Value: Integer);
    procedure SetFrameGap(Value: Integer);
    procedure SetFrameSkip(Value: Integer);
    procedure SetFrameDayReset(Value: Boolean);

    procedure SetBarGap(Value: Integer);
    procedure SetBarLarge(Value: Integer);
    procedure SetBarSmall(Value: Integer);
    procedure SetBarColor(Value: TColor);

    procedure SetColor(Value: TColor);
    procedure SetColorTo(Value: TColor);
    procedure SetMarkColor(Value: TColor);
    procedure SetMarkLineColor(Value: TColor);
    procedure SetFont(Value: TFont);

    procedure SetRailImage(Value: TPicture);
    procedure SetRailBarColor(Value: TColor);
    procedure SetRailBarVisible(Value: Boolean);

    procedure SetSnap(Value: Boolean);
    procedure SetVisible(Value: Boolean);

    procedure FontChanged(Sender: TObject);
  public
    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;
    procedure BeginUpdate;
    procedure EndUpdate;
    procedure Update;

    property TimeLine: TWMTimeLine read FTimeLine;
  published
    property Height: Integer read FHeight write SetHeight;

    property FrameStart: Integer read FFrameStart write SetFrameStart;
    property FrameCount: Integer read FFrameCount write SetFrameCount;
    property FrameRate: Double read FFrameRate write SetFrameRate;
    property FrameStep: Integer read FFrameStep write SetFrameStep;
    property FrameGap: Integer read FFrameGap write SetFrameGap;
    property FrameSkip: Integer read FFrameSkip write SetFrameSkip;
    property FrameDayReset: Boolean read FFrameDayReset write SetFrameDayReset;

    property BarGap: Integer read FBarGap write SetBarGap;
    property BarLarge: Integer read FBarLarge write SetBarLarge;
    property BarSmall: Integer read FBarSmall write SetBarSmall;
    property BarColor: TColor read FBarColor write SetBarColor;

    property Color: TColor read FColor write SetColor;
    property ColorTo: TColor read FColorTo write SetColorTo;
    property MarkColor: TColor read FMarkColor write SetMarkColor;
    property MarkLineColor: TColor read FMarkLineColor write SetMarkLineColor;
    property Font: TFont read FFont write SetFont;

    property RailImage: TPicture read FRailImage write SetRailImage;
    property RailBarColor: TColor read FRailBarColor write SetRailBarColor;
    property RailBarVisible: Boolean read FRailBarVisible write SetRailBarVisible;

    property Snap: Boolean read FSnap write SetSnap default True;
    property Visible: Boolean read FVisible write SetVisible;
  end;

  TCompositionBarProperty = class(TPersistent)
  private
    FTimeLine: TWMTimeLine;

    FCaptionHeight: Integer;

    FMinWidth: Integer;
    FMaxWidth: Integer;
    FMinHeight: Integer;
    FMaxHeight: Integer;
    FWidth: Integer;
    FSaveWidth: Integer;

    FColor: TColor;
    FColorSelected: TColor;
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
    procedure SetColorSelected(Value: TColor);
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
    property CaptionHeight: Integer read FCaptionHeight write SetCaptionHeight;

    property MinWidth: Integer read FMinWidth write SetMinWidth;
    property MaxWidth: Integer read FMaxWidth write SetMaxWidth;
    property MinHeight: Integer read FMinHeight write SetMinHeight;
    property MaxHeight: Integer read FMaxHeight write SetMaxHeight;
    property Width: Integer read FWidth write SetWidth;

    property Color: TColor read FColor write SetColor;
    property ColorSelected: TColor read FColorSelected write SetColorSelected;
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

  TGroupProperty = class(TPersistent)
  private
    FTimeLine: TWMTimeLine;

    FCount: Integer;
    FHeightRate: Double;
    FVisible: Boolean;
  protected
    procedure SetCount(Value: Integer); virtual;
    procedure SetHeightRate(Value: Double); virtual;
    procedure SetVisible(Value: Boolean); virtual;
  public
    constructor Create(ATimeLine: TWMTimeLine); virtual;
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property TimeLine: TWMTimeLine read FTimeLine;
  published
    property Count: Integer read FCount write SetCount;
    property HeightRate: Double read FHeightRate write SetHeightRate;
    property Visible: Boolean read FVisible write SetVisible;
  end;

  TVideoGroupProperty = class(TGroupProperty)
  protected
    procedure SetCount(Value: Integer); override;
    procedure SetHeightRate(Value: Double); override;
    procedure SetVisible(Value: Boolean); override;
  public
    constructor Create(ATimeLine: TWMTimeLine); override;
  end;

  TAudioGroupProperty = class(TGroupProperty)
  private
    FDefaultChannelStereo: Boolean;

    procedure SetDefaultChannelStereo(Value: Boolean);
  protected
    procedure SetCount(Value: Integer); override;
    procedure SetHeightRate(Value: Double); override;
    procedure SetVisible(Value: Boolean); override;
  public
    constructor Create(ATimeLine: TWMTimeLine); override;

    procedure Assign(Source: TPersistent); override;
  published
    property DefaultChannelStereo: Boolean read FDefaultChannelStereo write SetDefaultChannelStereo;
  end;

  TDataGroupProperty = class(TGroupProperty)
  protected
    procedure SetCount(Value: Integer); override;
    procedure SetHeightRate(Value: Double); override;
    procedure SetVisible(Value: Boolean); override;
  public
    constructor Create(ATimeLine: TWMTimeLine); override;
  end;

  TTrackProperty = class(TPersistent)
  private
    FTimeLine: TWMTimeLine;

    FFont: TFont;

    FColor: TColor;
    FColorCaption: TColor;
    FColorFont: TColor;

    FColorSelected: TColor;
    FColorSelectedCaption: TColor;
    FColorSelectedFont: TColor;

    procedure SetFont(Value: TFont);
  protected
    procedure FontChanged(Sender: TObject); virtual;
    procedure SetColors(Index: Integer; Value: TColor); virtual;
  public
    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property TimeLine: TWMTimeLine read FTimeLine;
  published
    property Font: TFont read FFont write SetFont;

    property Color: TColor index 0 read FColor write SetColors default $008F9580;
    property ColorCaption: TColor index 1 read FColorCaption write SetColors default $005E614D;
    property ColorFont: TColor index 2 read FColorFont write SetColors default clBlack;

    property ColorSelected: TColor index 3 read FColorSelected write SetColors default $00D3D7BD;
    property ColorSelectedCaption: TColor index 4 read FColorSelectedCaption write SetColors default $00BBC19A;
    property ColorSelectedFont: TColor index 5 read FColorSelectedFont write SetColors default clBlack;
  end;

  TVideoTrackProperty = class(TTrackProperty)
  protected
    procedure FontChanged(Sender: TObject); override;
    procedure SetColors(Index: Integer; Value: TColor); override;
  end;

  TAudioTrackProperty = class(TTrackProperty)
  protected
    procedure FontChanged(Sender: TObject); override;
    procedure SetColors(Index: Integer; Value: TColor); override;
  end;

  TDataTrackProperty = class(TTrackProperty)
  protected
    procedure FontChanged(Sender: TObject); override;
    procedure SetColors(Index: Integer; Value: TColor); override;
  end;

  TTimeZone = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FLeftClicked: Boolean;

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
    FSplitSaveFrameNumber: Integer;

    function GetDisplayRect: TRect;
    procedure SetFrameNumber(Value: Integer);

    procedure SetPosition;
    procedure ClearTransparentArea;
    procedure MakeTransparentArea(ALeft: Integer);

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMWindowPosChanged(var Message: TWMWindowPosChanged); message WM_WINDOWPOSCHANGED;
    procedure WMWindowPosChanging(var Message: TWMWindowPosChanging); message WM_WINDOWPOSCHANGING;
    procedure WMMove(var Message: TWMMove); message WM_MOVE;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
  protected
    { Protected declarations }
    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;

    procedure Paint; override;
    procedure CreateWnd; override;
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
    procedure CreateWnd; override;
    property DisplayRect: TRect read GetDisplayRect;
  published
    { Published declarations }
  end;

  TBottomLineControl = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
  protected
    { Protected declarations }
    procedure Paint; override;

    constructor Create(ATimeLine: TWMTimeLine); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
  public
    { Public declarations }
  published
    { Published declarations }
  end;

  TGroup = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FGroupBar: TGroupBar;
    FVertScrollPosition: Integer;
    FVertScrollRange: Integer;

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
    FBottomLineControl: TBottomLineControl;

    function GetCompositionHeight: Integer; virtual;

    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;
    procedure AdjustComposition; virtual;
    procedure UpdateVertScrollPosition(ADeltaPosition: Integer); virtual;

    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;

    constructor Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
    property VertScrollPosition: Integer read FVertScrollPosition;
    property VertScrollRange: Integer read FVertScrollRange;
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
    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure DrawCompBitmap;
    procedure Paint; override;

    function GetCompositionHeight: Integer; override;
    function GetMinInPoint: Integer; override;
    function GetMaxOutPoint: Integer; override;
  public
    { Public declarations }
    constructor Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar); override;
    destructor Destroy; override;
    procedure Invalidate; override;

    procedure Repaint; override;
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
    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure DrawCompBitmap;
    procedure Paint; override;

    function GetCompositionHeight: Integer; override;
    function GetMinInPoint: Integer; override;
    function GetMaxOutPoint: Integer; override;
  public
    { Public declarations }
    constructor Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar); override;
    destructor Destroy; override;
    procedure Invalidate; override;

    procedure Repaint; override;
    procedure AdjustComposition; override;

    property TimeLine;
    property MinInPoint;
    property MaxOutPoint;
    property DisplayRect;
  published
    { Published declarations }
  end;

  TDataGroup = class(TGroup)
  private
    { Private declarations }
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure DrawCompBitmap;
    procedure Paint; override;

    function GetCompositionHeight: Integer; override;
    function GetMinInPoint: Integer; override;
    function GetMaxOutPoint: Integer; override;
  public
    { Public declarations }
    constructor Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar); override;
    destructor Destroy; override;
    procedure Invalidate; override;

    procedure Repaint; override;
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
  TWaveformCreateProgressEvent = procedure(Sender: TObject; APercent: Word) of object;
  TWaveformCreateCompletedEvent = procedure(Sender: TObject) of object;

  TMediaPropertyType = (mtUnknown, mtSequence, mtVideoAndAudio, mtVideo, mtAudio, mtImage, mtData);
  TMediaProperty = class(TPersistent)
  private
    FFilterGraph: TWMFilterGraph;
    FVideoSampleGrabber: TWMSampleGrabber;
    FMediaSeeking: IMediaSeeking;
    FMediaControl: IMediaControl;

    FMediaDet: IMediaDet;

    FMediaPropertyType: TMediaPropertyType;
    FFileName: String;
    FFileStream: TFileStream;
    FFileSize: Int64;
    FOrgFileName: String;
    FDisplayName: String;
    FWaveformPath: String;
    FWaveformFileName: String;

    FStreamCount: Cardinal;
    FStreamLength: Double;

    FCheckStart: Boolean;
    FStartPos: TReferenceTime;
    FStartFrame: Integer;
    FMediaDuration: TReferenceTime;

    FFrameRate: Double;
    FFrameCount: Integer;
    FFrameAspectRatioX: DWORD;
    FFrameAspectRatioY: DWORD;
    FFrameAspectRatio: Single;
    FDisplayAspectRatioX: DWORD;
    FDisplayAspectRatioY: DWORD;
    FDisplayAspectRatio: Single;
    FPixelAspectRatio: Single;
    FPosterFrame: Integer;
    FPosterImage: TBitmap;
//    FOriginImage: TBitmap;
    FFirstAvailableFrame: Integer;
    FFirstAvailableImage: TBitmap;
    FLastAvailableFrame: Integer;
    FLastAvailableImage: TBitmap;

    FHasVideo: Boolean;
    FHasAudio: Boolean;
    FIsWave: Boolean;

    FVideoMediaType: TAMMediaType;
    FAudioMediaType: TAMMediaType;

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
    procedure SetPixelAspectRatio(Value: Single);
    procedure SetWaveFormatEx(Value: TWaveFormatExtensible);
    procedure SetWaveformPath(Value: String);
    procedure SetWaveformFileName(Value: String);
    procedure SetWaveformFactor(Value: Double);
    procedure SetWaveformFormat(Value: TWaveFormatExtensible);
  public
    FWaveformMaxData: TDoubleArray;
    FThumbnailList: TList;
    FWaveCreateThread: TWaveCreateThread;

    constructor Create; overload;
    constructor Create(AFileName: String; AWaveformAutoCreate: Boolean = True; ACheckStart: Boolean = True); overload;
    constructor Create(AWaveformAutoCreate: Boolean); overload;
//    constructor Create(ATrack: TTrack); overload;
    destructor Destroy; override;

//    procedure Init;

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

    property FileStream: TFileStream read FFileStream;
    property Thumbnails[AHeight, AIndex: Integer]: TBitmap read GetThumbnails write SetThumbnails;
    property WaveformStream: TMemoryStream read FWaveformStream;
    property WaveformDuration: Double read FWaveformDuration;
    property SamplesPerBlock: Integer read FSamplesPerBlock;
  published
    property MediaDet: IMediaDet read FMediaDet;
    property FileName: String read FFileName write SetFileName;
    property FileSize: Int64 read FFileSize;
    property OrgFileName: String read FOrgFileName;
    property DisplayName: String read FDisplayName write SetDisplayName;
    property WaveformFileName: String read FWaveformFileName write SetWaveformFileName;

    property StreamCount: Cardinal read FStreamCount;
    property StreamLength: Double read FStreamLength;

    property CheckStart: Boolean read FCheckStart write FCheckStart;
    property StartPos: TReferenceTime read FStartPos;
    property StartFrame: Integer read FStartFrame;
    property MediaDuration: TReferenceTime read FMediaDuration;

    property FrameRate: Double read FFrameRate write FFrameRate;
    property FrameCount: Integer read FFrameCount write FFrameCount;
    property PosterFrame: Integer read FPosterFrame;
    property PosterImage: TBitmap read FPosterImage;
//    property OriginImage: TBitmap read FOriginImage;
    property FirstAvailableFrame: Integer read FFirstAvailableFrame;
    property FirstAvailableImage: TBitmap read FFirstAvailableImage;
    property LastAvailableFrame: Integer read FLastAvailableFrame;
    property LastAvailableImage: TBitmap read FLastAvailableImage;

    property VideoMediaType: TAMMediaType read FVideoMediaType;
    property AudioMediaType: TAMMediaType read FAudioMediaType;

    property BitmapInfoHeader: TBitmapInfoHeader read FBitmapInfoHeader;
    property FrameAspectRatioX: DWORD read FFrameAspectRatioX;
    property FrameAspectRatioY: DWORD read FFrameAspectRatioY;
    property FrameAspectRatio: Single read FFrameAspectRatio;
    property DisplayAspectRatioX: DWORD read FDisplayAspectRatioX;
    property DisplayAspectRatioY: DWORD read FDisplayAspectRatioY;
    property DisplayAspectRatio: Single read FDisplayAspectRatio;
    property PixelAspectRatio: Single read FPixelAspectRatio write SetPixelAspectRatio;
    property WaveformPath: String read FWaveformPath write SetWaveformPath;
    property WaveformFactor: Double read FWaveformFactor write SetWaveformFactor;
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
    FPercent: Word;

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

    procedure DoStartEvent;
    procedure DoProgressEvent;
    procedure DoCompletedEvent;
    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(AMediaProperty: TMediaProperty); virtual;
    destructor Destroy; override;

    procedure SetProgress(APercent: Word);
  end;

  TTransitionType = (trHead, trTail);
  TTransition = class(TPersistent)
  private
    FTransitionType: TTransitionType;

    FTrack: TTrack;
    FCaption: String;
    FDuration: Integer;
    FDragDuration: Integer;
    FSelected: Boolean;

    function GetDisplayRect: TRect;
    function GetDragRect: TRect;

    function GetOrgDisplayRect: TRect;
    function GetOrgDragRect: TRect;

    procedure SetCaption(Value: String);
    procedure SetDuration(Value: Integer);
    procedure SetSelected(const Value: Boolean);
  public
    constructor Create(ATransitionType: TTransitionType; ATrack: TTrack; ACaption: String; ADuration: Integer);
    destructor Destroy; override;
  public
    property TransitionType: TTransitionType read FTransitionType;
    property Track: TTrack read FTrack;
    property Caption: String read FCaption write SetCaption;
    property Duration: Integer read FDuration write SetDuration;
    property DragDuration: Integer read FDragDuration;

    property DisplayRect: TRect read GetDisplayRect;
    property DragRect: TRect read GetDragRect;

    property OrgDisplayRect: TRect read GetOrgDisplayRect;
    property OrgDragRect: TRect read GetOrgDragRect;

    property Selected: Boolean read FSelected write SetSelected;
  end;

  // Helper class to allow sorting of a TCollection
  {$HINTS OFF}
  TTrackShadowedCollection = class(TPersistent)
  private
    FItemClass: TCollectionItemClass;
    FItems: TList<TCollectionItem>;
  end;
  {$HINTS ON}

  TTrackType = (ttNone, ttVideo, ttAudio, ttData);
  TTrack = class(TCollectionItem)
  private
    FTrackType: TTrackType;
    FTrackGUID: TGUID;

    FMediaProperty: TMediaProperty;

    FCaption: String;

    FColor: TColor;
    FColorCaption: TColor;
    FColorFont: TColor;

    FColorSelected: TColor;
    FColorSelectedCaption: TColor;
    FColorSelectedFont: TColor;

    FFont: TFont;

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

//    FThumbnailThread: TThumbnailThread;

    FLinkedTrackGUID: TGUID;
    FLinkedTrack: TTrack;

    FData: Pointer;

    function GetMediaProperty: TMediaProperty;
    function GetDisplayRect: TRect;
    function GetDragRect: TRect;

    function GetOrgDisplayRect: TRect;
    function GetOrgDragRect: TRect;

    procedure SetTrackType(const Value: TTrackType);
    procedure SetCaption(const Value: String);
    procedure SetColors(Index: Integer; Value: TColor);
    procedure SetFont(Value: TFont);

    procedure SetMediaProperty(Value: TMediaProperty);
    procedure SetInPoint(const Value: Integer);
    procedure SetOutPoint(const Value: Integer);
    procedure SetDuration(const Value: Integer);

    procedure SetSelected(const Value: Boolean);
    procedure SetLinkedTrack(const Value: TTrack);

    procedure FontChanged(Sender: TObject);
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
    procedure AddTransition(ATransitionType: TTransitionType; ACaption: String; ADuration: Integer);
    procedure DeleteTransition(ATransitionType: TTransitionType);

    property Caption: String read FCaption write SetCaption;

    property Color: TColor index 0 read FColor write SetColors;
    property ColorCaption: TColor index 1 read FColorCaption write SetColors;
    property ColorFont: TColor index 2 read FColorFont write SetColors;

    property ColorSelected: TColor index 3 read FColorSelected write SetColors;
    property ColorSelectedCaption: TColor index 4 read FColorSelectedCaption write SetColors;
    property ColorSelectedFont: TColor index 5 read FColorSelectedFont write SetColors;

    property Font: TFont read FFont write SetFont;

    property MediaProperty: TMediaProperty read GetMediaProperty write SetMediaProperty;
    property TimeLine: TWMTimeLine read GetTimeLine;
    property Composition: TComposition read GetComposition;
    property TrackType: TTrackType read FTrackType write SetTrackType;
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

    property Data: Pointer read FData write FData;
  end;

  TTrackClass = class of TTrack;

  TTracks = class(TCollection)
  private
    FTimeLine: TWMTimeLine;
    FComposition: TComposition;
    function GetItem(Index: Integer): TTrack;
    procedure SetItem(Index: Integer; Value: TTrack);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;

    function Compare(Item1, Item2: TTrack): Integer; virtual;
    procedure QuickSort(L, R: Integer);
  public
    constructor Create(ATimeLine: TWMTimeLine; AComposition: TComposition; ATrackClass: TTrackClass);

    procedure BeginUpdate; override;
    procedure EndUpdate; override;

    function Add: TTrack; overload;
    function Add(AMediaProperty: TMediaProperty): TTrack; overload;
    function Add(AMediaProperty: TMediaProperty; ATrackType: TTrackType): TTrack; overload;
    function Add(AMediaProperty: TMediaProperty; AAudioChannel1, AAudioChannel2: Word): TTrack; overload;
    function GetTrackByData(AData: Pointer): TTrack;
//    procedure Clear;
    procedure Delete(Index: Integer);
    procedure Sort;

    property TimeLine: TWMTimeLine read FTimeLine;
    property Composition: TComposition read FComposition;
    property Items[Index: Integer]: TTrack read GetItem write SetItem; Default;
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

    FGapInPoint: Integer;
    FGapOutPoint: Integer;

    FCanvasBitmap: TBitmap;
    FReInvalidated: Boolean;

    function GetDisplayRect: TRect;
    function GetOrgDisplayRect: TRect;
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
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
  protected
    { Protected declarations }
//    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateParams(var params: TCreateParams); override;

    procedure DrawMark(ACanvas: TCanvas); virtual;
    procedure DrawTrack(ACanvas: TCanvas; ATrack: TTrack; ACustomDraw: Boolean = False); virtual;
    procedure DrawCanvasBitmap;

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
    property CanvasBitmap: TBitmap read FCanvasBitmap;
  public
    { Public declarations }
    procedure Repaint; override;

    property Index: Integer read FIndex;
    property DisplayRect: TRect read GetDisplayRect;
    property OrgDisplayRect: TRect read GetOrgDisplayRect;
    property MinInPoint: Integer read GetMinInPoint;
    property MaxOutPoint: Integer read GetMaxOutPoint;
    property GapInPoint: Integer read FGapInPoint write FGapInPoint;
    property GapOutPoint: Integer read FGapOutPoint write FGapOutPoint;
  published
    { Published declarations }
  end;

  TSubHintWindow = class(THintWindow)
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TVideoComposition = class(TComposition)
  private
    { Private declarations }
  protected
    { Protected declarations }
    procedure DrawMark(ACanvas: TCanvas); override;
    procedure DrawTrack(ACanvas: TCanvas; ATrack: TTrack; ACustomDraw: Boolean = False); override;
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
    procedure DrawTrack(ACanvas: TCanvas; ATrack: TTrack; ACustomDraw: Boolean = False); override;
    procedure Paint; override;

    constructor Create(AGroup: TGroup; AIndex: Integer); override;
    destructor Destroy; override;
  public
    { Public declarations }
    property TimeLine;
    property Group;
    property Tracks;
    property SelectedTrack;

    property WaveFormStyle: TWaveFormStyle read FWaveFormStyle write SetWaveFormStyle;
    property WaveFormPenColor: TColor read FWaveFormPenColor write SetWaveFormPenColor;
    property WaveFormBrushColor: TColor read FWaveFormBrushColor write SetWaveFormBrushColor;
  published
    { Published declarations }
  end;

  TDataComposition = class(TComposition)
  private
    { Private declarations }
  protected
    { Protected declarations }
    procedure DrawMark(ACanvas: TCanvas); override;
    procedure DrawTrack(ACanvas: TCanvas; ATrack: TTrack; ACustomDraw: Boolean = False); override;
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
    FBottomLineControl: TBottomLineControl;

    function GetCompositionBarHeight: Integer; virtual;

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
    function GetCompositionBarHeight: Integer; override;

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
    function GetCompositionBarHeight: Integer; override;

    procedure AdjustComposition; override;

    property TimeLine;
    property DisplayRect;
  published
    { Published declarations }
  end;

  TDataGroupBar = class(TGroupBar)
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
    function GetCompositionBarHeight: Integer; override;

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
    FColorSelected: TColor;
    FNameTextColor: TColor;

    FExpandButton: TImage;
    FTrackOutputButton: TImage;
    FLockButton: TImage;
    FDisplayButton: TWMImageSpeedButton;

    function GetDisplayRect: TRect;
    function GetOrgDisplayRect: TRect;

    procedure SetName(Value: String);
    procedure SetTrackOutput(Value: Boolean); virtual;
    procedure SetTrackLock(Value: Boolean);
    procedure SetSelected(Value: Boolean);
    procedure SetCompositionStyle(Value: TCompositionStyle);
    procedure SetHeight(Value: Integer);
    procedure SetColor(Value: TColor);
    procedure SetColorSelected(Value: TColor);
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
    property OrgDisplayRect: TRect read GetOrgDisplayRect;
    property CompositionStyle: TCompositionStyle read FCompositionStyle write SetCompositionStyle;
    property Height: Integer read FHeight write SetHeight;
    property Color: TColor read FColor write SetColor;
    property ColorSelected: TColor read FColorSelected write SetColorSelected;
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

  TDataCompositionBar = class(TCompositionBar)
  private
    { Private declarations }
    FDisplayStyle: TDataDisplayStyle;

    procedure SetTrackOutput(Value: Boolean); override;
    procedure SetDisplayStyle(Value: TDataDisplayStyle);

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
    property DisplayStyle: TDataDisplayStyle read FDisplayStyle write SetDisplayStyle;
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


  TScrollProperty = class(TPersistent)
  private
    FTimeLine: TWMTimeLine;

    FColor: TColor;
    FParentColor: Boolean;
    FThumbColor: TColor;
    FSize: Integer;
    FSizeExt: Integer;

    procedure SetColor(AValue: TColor);
    procedure SetParentColor(AValue: Boolean);
    procedure SetThumbColor(const AValue: TColor);
    procedure SetSize(AValue: Integer);
    procedure SetSizeExt(AValue: Integer);
  public
    constructor Create(AOwner: TWMTimeLine);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property TimeLine: TWMTimeLine read FTimeLine;
  published
    property Color: TColor read FColor write SetColor default clBtnface;
    property ParentColor: Boolean read FParentColor write SetParentColor default True;
    property ThumbColor: TColor read FThumbColor write SetThumbColor default clSilver;
    property Size: Integer read FSize write SetSize default ScrollDelta;
    property SizeExt: Integer read FSizeExt write SetSizeExt default 0;
  end;

  TScrollControl = class(TCustomControl)
  private
    FKind: TScrollBarKind;

    FColor: TColor;
    FThumbColor: TColor;
    FSize: Integer;
    FSizeExt: Integer;
    FDeltaSize: Integer;

    FDownOnScroller: Boolean;
    FDownPos: integer;
    FDownScrollPos: Integer;

    FDownOnClient: Boolean;
    FRepeatTimer: TTimer;

    FCalcRange: Integer;
    FScrollHeight: Integer;
    FScrollRange: Integer;
    FScrollExtra: Integer;
    FScrollPosition: Integer;
    FScrollPageSize: Integer;

    function GetTimeLine: TWMTimeLine; virtual;
    function GetDisplayRect: TRect;

    procedure SetColor(const AValue: TColor);
    procedure SetThumbColor(const AValue: TColor);
    procedure SetScrollBarKind(const AValue: TScrollBarKind);
    procedure SetSize(const AValue: Integer);
    procedure SetScrollRange(const AValue: Integer);
    procedure SetScrollPosition(AValue: Integer);

    procedure TimerExpired(Sender: TObject);
    procedure WMRepeatScroll(var Message: TMessage); message WM_REPEATSCROLL;

    procedure WMEraseBkgnd(var Message: TWmEraseBkgnd); message WM_ERASEBKGND;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
  protected
    procedure CalcAutoRange; virtual;
    procedure UpdateScrollPosition(ADeltaPostion: Integer); virtual;

    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button:TMouseButton; Shift:TShiftState; X,Y:Integer); override;
    procedure MouseUp(Button:TMouseButton; Shift:TShiftState; X,Y:Integer); override;
    procedure Paint; override;

    procedure CMMouseEnter(var Msg: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure UpdateScrollRange(ADeltaSize: Integer = 0);
    procedure ScrollByEx(DeltaX, DeltaY: Integer; AInvalidate: boolean);

    property DisplayRect: TRect read GetDisplayRect;

    property TimeLine: TWMTimeLine read GetTimeLine;
    property ScrollPageSize: Integer read FScrollPageSize;
    property ScrollHeight: Integer read FScrollHeight;
    property ScrollExtra: Integer read FScrollExtra;
  published
    property Color: TColor read FColor write SetColor default clBtnFace;
    property ThumbColor: TColor read FThumbColor write SetThumbColor default clSilver;
    property Kind: TScrollBarKind read FKind write SetScrollBarKind default sbVertical;
    property Size: Integer read FSize write SetSize default ScrollDelta;
    property SizeExt: Integer read FSizeExt write FSizeExt default 0;
    property ScrollRange: Integer read FScrollRange write SetScrollRange;
    property ScrollPosition: Integer read FScrollPosition write SetScrollPosition;
  end;

{  TVertScrollControl = class(TCustomControl)
  private
    FColor: TColor;
    FScrollWidth: integer;
    FDownOnScroller: boolean;
    FDownPos: integer;
    FDownScrollPos: integer;
    FDownScrollSize: integer;
    FDownOnClient: boolean;
    FRepeatTimer: TTimer;

    FScrollPos: Integer;
    FScrollMin: Integer;
    FScrollMax: Integer;

    procedure TimerExpired(Sender: TObject);
    procedure WMRepeatScroll(var Message: TMessage); message WM_REPEATSCROLL;

    procedure WMEraseBkgnd(var Message: TWmEraseBkgnd); message WM_ERASEBKGND;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    function Group: TGroup;
    procedure SetColor(const AValue: TColor);
    procedure GetScrollPos(var APos,ASize: integer);
    function GetScrollSize: integer;
    function GetScrollOffset: integer;
  protected
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);override;
    procedure MouseUp(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  published
    property Color: TColor read FColor write SetColor default clSilver;
    property ScrollWidth: integer read FScrollWidth write FScrollWidth default 4;
  end; }

  TVertScrollControl = class(TScrollControl)
  private
    function GetTimeLine: TWMTimeLine; override;
    function GetGroup: TGroup;
  protected
    procedure CalcAutoRange; override;
    procedure UpdateScrollPosition(ADeltaPostion: Integer); override;
  public
    property Group: TGroup read GetGroup;
  published
    property Color;
    property ThumbColor;
    property Kind;
    property Size;
    property ScrollRange;
    property ScrollPosition;
  end;


{  THorzScrollControl = class(TCustomControl)
  private
    FColor: TColor;
    FScrollWidth: integer;
    FDownOnScroller: boolean;
    FDownPos: integer;
    FDownScrollPos: integer;
    FDownScrollSize: integer;
    FDownOnClient: boolean;
    FRepeatTimer: TTimer;

    FScrollPos: Integer;
    FScrollMin: Integer;
    FScrollMax: Integer;

    function GetDisplayRect: TRect;

    procedure TimerExpired(Sender: TObject);
    procedure WMRepeatScroll(var Message: TMessage); message WM_REPEATSCROLL;

    procedure WMEraseBkgnd(var Message: TWmEraseBkgnd); message WM_ERASEBKGND;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
    function TimeLine: TWMTimeLine;
    procedure SetColor(const AValue: TColor);
    procedure GetScrollPos(var APos,ASize: integer);
    function GetScrollSize: integer;
    function GetScrollOffset: integer;
  protected
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);override;
    procedure MouseUp(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    property DisplayRect: TRect read GetDisplayRect;
  published
    property Color: TColor read FColor write SetColor default clSilver;
    property ScrollWidth: integer read FScrollWidth write FScrollWidth default 4;
  end; }

{  THorzScrollControl = class(TCustomControl)
  private
    FKind: TScrollBarKind;

    FColor: TColor;
    FThumbColor: TColor;
    FSize: Integer;
    FDeltaSize: Integer;

    FDownOnScroller: Boolean;
    FDownPos: integer;
    FDownScrollPos: Integer;

    FDownOnClient: Boolean;
    FRepeatTimer: TTimer;

    FCalcRange: Integer;
    FScrollHeight: Integer;
    FScrollRange: Integer;
    FScrollExtra: Integer;
    FScrollPosition: Integer;
    FScrollPageSize: Integer;

    function GetTimeLine: TWMTimeLine;
    function GetDisplayRect: TRect;

    procedure SetColor(const AValue: TColor);
    procedure SetThumbColor(const AValue: TColor);
    procedure SetScrollBarKind(const AValue: TScrollBarKind);
    procedure SetSize(const AValue: Integer);
    procedure SetScrollRange(const AValue: Integer);
    procedure SetScrollPosition(AValue: Integer);

    procedure TimerExpired(Sender: TObject);
    procedure WMRepeatScroll(var Message: TMessage); message WM_REPEATSCROLL;

    procedure WMEraseBkgnd(var Message: TWmEraseBkgnd); message WM_ERASEBKGND;
    procedure WMPaint(var Message: TWMPaint); message WM_PAINT;
  protected
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button:TMouseButton; Shift:TShiftState; X,Y:Integer); override;
    procedure MouseUp(Button:TMouseButton; Shift:TShiftState; X,Y:Integer); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure CalcAutoRange;
    procedure UpdateScrollRange(ADeltaSize: Integer = 0);
    procedure UpdateScrollPosition(ADeltaPostion: Integer);
    procedure ScrollByEx(DeltaX, DeltaY: Integer; AInvalidate: boolean);

    property DisplayRect: TRect read GetDisplayRect;

    property TimeLine: TWMTimeLine read GetTimeLine;
    property ScrollPageSize: Integer read FScrollPageSize;
  published
    property Color: TColor read FColor write SetColor default clBtnFace;
    property ThumbColor: TColor read FThumbColor write SetThumbColor default clSilver;
    property Kind: TScrollBarKind read FKind write SetScrollBarKind default sbVertical;
    property Size: Integer read FSize write SetSize default 4;
    property ScrollRange: Integer read FScrollRange write SetScrollRange;
    property ScrollPosition: Integer read FScrollPosition write SetScrollPosition;
  end; }


  THorzScrollControl = class(TScrollControl)
  private
    function GetTimeLine: TWMTimeLine; override;
  protected
    procedure CalcAutoRange; override;
    procedure UpdateScrollPosition(ADeltaPosition: Integer); override;

    procedure CMMouseEnter(var Msg: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Msg: TMessage); message CM_MOUSELEAVE;
  public
    procedure UpdateTopPosition;
  published
    property Color;
    property ThumbColor;
    property Kind;
    property Size;
    property ScrollRange;
    property ScrollPosition;
  end;

  THorzScrollBar = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;

    FScrollPosition: Integer;
    FScrollRange: Integer;

    function GetDisplayRect: TRect;

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;

    constructor Create(ATimeLine: TWMTimeLine); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
  public
    { Public declarations }
    property DisplayRect: TRect read GetDisplayRect;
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

  TVideoVertScrollThread = class(TThread)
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

  TAudioVertScrollThread = class(TThread)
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

  TDataVertScrollThread = class(TThread)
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

  TTimeLineHint = class(TBalloonHint)
  public
    procedure PaintHint(HintWindow: TCustomHintWindow); override;
    procedure SetHintSize(HintWindow: TCustomHintWindow); override;
  end;

  TTrackHintThread = class(TThread)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FHint: TTimeLineHint;
    FCheckTime: Cardinal;

    FShowingHint: Boolean;
    FHintPoint: TPoint;

    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TWMTimeLine; AHint: TTimeLineHint; ACheckTime: Cardinal);
    destructor Destroy; override;

    procedure ShowHint(APoint: TPoint; ATrack: TTrack);
    procedure HideHint;
    procedure SetHintPostion(APoint: TPoint);

    property TimeLine: TWMTimeLine read FTimeLine;
    property ShowingHint: Boolean read FShowingHint;
    property HintPoint: TPoint read FHintPoint;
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

function GetFileSize(AFileName: WideString): Int64;
function AddLavSplitterSource(const AFilterGraph: IGraphBuilder; const AFileName: String; var ASplitter: IBaseFilter; var AStreamSelect: IAMStreamSelect; ANo: Integer): HResult;

implementation

uses Types, ImgList, StrUtils{, PTimeLineTest}, Variants;

{$R WMTimeLine.res}

function SelectedTrackListSortProc(AItem1, AItem2: Pointer): Integer;
var
  CompIndex1, CompIndex2: Integer;
  T1, T2: TTrack;
begin
  T1 := AItem1;
  T2 := AItem2;

  if (T1.Composition <> nil) then
    CompIndex1 := T1.Composition.Index
  else
    CompIndex1 := -1;

  if (T2.Composition <> nil) then
    CompIndex2 := T2.Composition.Index
  else
    CompIndex2 := -1;

  if (CompIndex1 > CompIndex2) then Result := 1
  else if (CompIndex1 < CompIndex2) then Result := -1
  else
  begin
    if T1.InPoint > T2.InPoint then Result := 1
    else if T1.InPoint < T2.InPoint then Result := -1
    else if T1.OutPoint > T2.OutPoint then Result := 1
    else if T1.OutPoint < T2.OutPoint then Result := -1
    else Result := 0;
  end;

{  T1 := AItem1;
  T2 := AItem2;
  if (T1.DragSourceComp <> nil) and (T2.DragSourceComp <> nil) then
  begin
    if T1.DragSourceComp.Index > T2.DragSourceComp.Index then Result := 1
    else if T1.DragSourceComp.Index < T2.DragSourceComp.Index then Result := -1
    else Result := 0;
  end
  else if (T1.DragSourceComp <> nil) then Result := 1
  else if (T2.DragSourceComp <> nil) then Result := -1
  else Result := 0; }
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
    grHorizontal: Steps := RectWidth(Rect);
    grVertical: Steps := RectHeight(Rect);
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

function AddLavSplitterSource(const AFilterGraph: IGraphBuilder; const AFileName: String; var ASplitter: IBaseFilter; var AStreamSelect: IAMStreamSelect; ANo: Integer): HResult;
var
  FileSourceAsyncFilter: IBaseFilter;
  FileSource: IFileSourceFilter;
  SourceOutPin: IPin;
  SplitterInPin: IPin;
begin
  ASplitter := nil;
  AStreamSelect := nil;

  // LAV Splitter Source를 직접 사용하면 스토리지(NAS) 속도가 늦는 경우 대용량(1시간 이상) 파일 재생 시 스크래치 나는 현상 발생
  // File Async Source -> LAV Splitter로 연결하면 위 중상은 사라지지만 재생 시 약간의 버벅거림이 생김

  // LAV Splitter
  try
    Result := CoCreateInstance(CLSID_FileSourceAsync, nil, CLSCTX_INPROC, IID_IBaseFilter, FileSourceAsyncFilter);
    if Failed(Result) then exit;

//    Result := CoCreateInstance(CLSID_GSFileSourceAyncFilter, nil, CLSCTX_INPROC, IID_IBaseFilter, FileSourceAsyncFilter);
//    if Failed(Result) then exit;

    Result := AFilterGraph.AddFilter(FileSourceAsyncFilter, PWideChar(Format('FileSourceAsync %d', [ANo])));
    if Failed(Result) then exit;

    Result := FileSourceAsyncFilter.QueryInterface(IID_IFileSourceFilter, FileSource);
    if Failed(Result) then exit;

    Result := FileSource.Load(StringToOleStr(AFileName), nil);
    if Failed(Result) then exit;

    Result := FindPinOnFilter(FileSourceAsyncFilter, PINDIR_OUTPUT, SourceOutPin);
    if Failed(Result) then exit;

    Result := CoCreateInstance(CLSID_LAVSplitter, nil, CLSCTX_INPROC, IID_IBaseFilter, ASplitter);
    if Failed(Result) then exit;

    Result := AFilterGraph.AddFilter(ASplitter, PWideChar(Format('LAVSplitter %d', [ANo])));
    if Failed(Result) then exit;

    Result := FindPinOnFilter(ASplitter, PINDIR_INPUT, SplitterInPin);
    if Failed(Result) then exit;

    Result := AFilterGraph.Connect(SourceOutPin, SplitterInPin);
    if Failed(Result) then exit;


    Result := ASplitter.QueryInterface(IID_IAMStreamSelect, AStreamSelect);
    if Failed(Result) then exit;
  finally
    SourceOutPin  := nil;
    SplitterInPin := nil;

    FileSourceAsyncFilter := nil;
    FileSource := nil;
  end;

{
  // LAV Splitter Source
  try
    Result := CoCreateInstance(CLSID_LAVSplitterSource, nil, CLSCTX_INPROC, IID_IBaseFilter, ASplitter);
    if Failed(Result) then exit;

    Result := AFilterGraph.AddFilter(ASplitter, PWideChar(Format('LAVSplitterSource %d', [ANo])));
    if Failed(Result) then exit;

    Result := ASplitter.QueryInterface(IID_IFileSourceFilter, FileSource);
    if Failed(Result) then exit;

    Result := FileSource.Load(StringToOleStr(AFileName), nil);
    if Failed(Result) then exit;

    Result := ASplitter.QueryInterface(IID_IAMStreamSelect, AStreamSelect);
    if Failed(Result) then exit;
  finally
    FileSource := nil;
  end;
}
end;

class constructor TWMTimeLine.Create;
begin
  TCustomStyleEngine.RegisterStyleHook(TWMTimeLine, TScrollingStyleHook);
end;

constructor TWMTimeLine.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Parent := TWinControl(AOwner);
  ControlStyle := ControlStyle + [csOpaque];

  Screen.Cursors[crTrackHead] := LoadCursor(HInstance, 'TRACKHEAD_CURSOR');
  Screen.Cursors[crTrackTail] := LoadCursor(HInstance, 'TRACKTAIL_CURSOR');

  DragMode := dmManual;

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
  FScrollExt := 0;

  FVideoCompositionList := TList.Create;
  FAudioCompositionList := TList.Create;
  FDataCompositionList := TList.Create;

  FLineDrawed := False;
  FDragDrawed := False;

  FLineXPos := -1;

  FAudioGroupBarVertSplitInnered := False;
  FAudioGroupBarVertSplitEnabled := True;

  FAudioGroupVertSplitEnabled := True;

  FDataGroupBarVertSplitInnered := False;
  FDataGroupBarVertSplitEnabled := True;

  FDataGroupVertSplitEnabled := True;

  FCompVertSplitInnered := False;
  FVideoCompVertSplitEnabled := True;
  FAudioCompVertSplitEnabled := True;
  FDataCompVertSplitEnabled := True;

  FCompHorzSplitInnered := False;
  FCompHorzSplitEnabled := True;


  FHorzScrolling := False;

  FDragTrackPossible := False;
  FDragSelecting := False;
  FDragSelectPossible := False;
  FDragScrolled := False;
  FDragAccept := False;
  FDragStart := False;

  FTrimTrackPossible := False;
  FTrimTracking := False;
  FTrimScrolled := False;

  FTrimTransitionPossible := False;
  FTrimTransitioning := False;

  FFrameNumber := 0;
  FRailInnered := False;
  FMarkIn := -1;
  FMarkOut := -1;
  FFrameSelectEnabled := True;

  FTimeLineHint := TTimeLineHint.Create(Application);
  FTimeLineHint.Style := bhsBalloon;
  FTimeLineHint.HideAfter := 4000;

  FTimeZoneProperty := TTimeZoneProperty.Create(Self);
  FCompositionBarProperty := TCompositionBarProperty.Create(Self);
  FZoomBarProperty := TZoomBarProperty.Create(Self);

  FVideoGroupProperty := TVideoGroupProperty.Create(Self);
  FAudioGroupProperty := TAudioGroupProperty.Create(Self);
  FDataGroupProperty := TDataGroupProperty.Create(Self);

  FVideoTrackProperty := TVideoTrackProperty.Create(Self);
  FAudioTrackProperty := TAudioTrackProperty.Create(Self);
  FDataTrackProperty := TDataTrackProperty.Create(Self);

  FTimecodeBar := TTimecodeBar.Create(Self);
//  FTimecodeBar.Name := 'FTimecodeBar';
  FVideoGroupBar := TVideoGroupBar.Create(Self);
//  FVideoGroupBar.Name := 'FVideoGroupBar';
  FAudioGroupBar := TAudioGroupBar.Create(Self);
//  FAudioGroupBar.Name := 'FAudioGroupBar';
  FDataGroupBar := TDataGroupBar.Create(Self);
//  FDataGroupBar.Name := 'FDataGroupBar';

  FControlBar := TControlBar.Create(Self);
//  FControlBar.Name := 'FControlBar';
  FHorzScrollBar := THorzScrollBar.Create(Self);
//  FHorzScrollBar.Name := 'FHorzScrollBar';

  FTimeZone := TTimeZone.Create(Self);
//  FTimeZone.Name := 'FTimeZone';

  FDragControl := TDragControl.Create(Self);
//  FDragControl.Name := 'FDragControl';
  FVideoGroup := TVideoGroup.Create(Self, FVideoGroupBar);
//  FVideoGroup.Name := 'FVideoGroup';
  FAudioGroup := TAudioGroup.Create(Self, FAudioGroupBar);
//  FAudioGroup.Name := 'FAudioGroup';
  FDataGroup := TDataGroup.Create(Self, FDataGroupBar);
//  FDataGroup.Name := 'FDataGroup';

  FRailControl := TRailControl.Create(Self);
//  FRailControl.Parent := Self;

  FHorzScrollThread := THorzScrollThread.Create(Self, 200);
  FHorzScrollThread.Resume;

  FVideoVertScrollThread := TVideoVertScrollThread.Create(Self, 200);
  FVideoVertScrollThread.Resume;

  FAudioVertScrollThread := TAudioVertScrollThread.Create(Self, 200);
  FAudioVertScrollThread.Resume;

  FDataVertScrollThread := TDataVertScrollThread.Create(Self, 200);
  FDataVertScrollThread.Resume;

  FTrackHintThread := TTrackHintThread.Create(Self, FTimeLineHint, 2000);
  FTrackHintThread.Resume;

//  FSelectedTracks := TTracks.Create(Self, nil, TTrack);
//  FDragTracks := TTracks.Create(Self, nil, TTrack);

  FTrackSelectEnabled := True;
  FTrackTrimEnabled := True;

  FSelectedTrackList := TList.Create;
  FSelectedTransitionList := TList.Create;
  FDragTrackList := TList.Create;

  FLeftClicked := False;
  FClickMoved := False;
  FViewSplitter := False;

  FLeftClickPoint := Point(-1, -1);

  FScrollType := ssNormal;
  FScrollProperty := TScrollProperty.Create(Self);
  FHorzScrollRate      := 0;
  FVideoVertScrollRate := 0;
  FAudioVertScrollRate := 0;
  FDataVertScrollRate  := 0;

  FCnt := 0;

  //Doublebuffered := True;
end;

class destructor TWMTimeLine.Destroy;
begin
  TCustomStyleEngine.UnRegisterStyleHook(TWMTimeLine, TScrollingStyleHook);
end;

destructor TWMTimeLine.Destroy;
var
  I: Integer;
  PComp: PCompositionInfo;
begin
  FHorzScrollThread.Terminate;
  FHorzScrollThread.WaitFor;
  FHorzScrollThread.Free;

  FVideoVertScrollThread.Terminate;
  FVideoVertScrollThread.WaitFor;
  FVideoVertScrollThread.Free;

  FAudioVertScrollThread.Terminate;
  FAudioVertScrollThread.WaitFor;
  FAudioVertScrollThread.Free;

  FDataVertScrollThread.Terminate;
  FDataVertScrollThread.WaitFor;
  FDataVertScrollThread.Free;

  if (FTrackHintThread <> nil) then
  begin
//    FTrackHintThread.HideHint;
    FTrackHintThread.Terminate;
    FTrackHintThread.WaitFor;
    FTrackHintThread.Free;
//    FTrackHintThread := nil;
  end;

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

  for I := FDataCompositionList.Count - 1  downto 0 do
    if Assigned(FDataCompositionList[I]) then
    begin
      PComp := PCompositionInfo(FDataCompositionList[I]);
      if Assigned(PComp^.CompositionBar) then PComp^.CompositionBar.Free;
      if Assigned(PComp^.Composition) then PComp^.Composition.Free;
      Dispose(PComp);
    end;
  FDataCompositionList.Free;

  DestroyMetroScrollers;
  FHorzScrollBar.Free;
  FControlBar.Free;

  FVideoGroupBar.Free;
  FAudioGroupBar.Free;
  FDataGroupBar.Free;
  FTimecodeBar.Free;
  FDragControl.Free;
  FVideoGroup.Free;
  FAudioGroup.Free;
  FDataGroup.Free;
  FTimeZone.Free;
  FTimeZoneProperty.Free;
  FCompositionBarProperty.Free;
  FZoomBarProperty.Free;

  FVideoTrackProperty.Free;
  FAudioTrackProperty.Free;
  FDataTrackProperty.Free;

  FVideoGroupProperty.Free;
  FAudioGroupProperty.Free;
  FDataGroupProperty.Free;

  FRailControl.Free;

//  FTimeLineHint.Free;

  FreeAndNil(FScrollProperty);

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

//--- 2016.11.30, sb lee, begin
//--- Owner Form의 Parent를 변경 시 Owner Form을 Free할 때 'Access Violation' Error가 발생함
//--- Owner Form이 Inactive 발생 시 별도 처리해야하는 기능이 있으면 아래 부분을 살려야 함
{  if not (csDesigning in ComponentState) then
  begin
//    if Application.MainForm = nil then
    begin
      FNewAppProc := MakeObjectInstance(NewAppWndProc);
      FOldAppProc := Pointer(GetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC));
      SetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC, Longint(FNewAppProc));
    end;
  end; }
//--- sb lee, end

//  FTimeZoneProperty.Font.Assign(Font);
//  CreateMetroScrollers;
end;

procedure TWMTimeLine.DestroyWindowHandle;
begin
//--- 2016.11.30, sb lee, begin
//--- Owner Form의 Parent를 변경 시 Owner Form을 Free할 때 'Access Violation' Error가 발생함
//--- Owner Form이 Inactive 발생 시 별도 처리해야하는 기능이 있으면 아래 부분을 살려야 함
{  if not(csDesigning in ComponentState) then
  begin
//    if Application.MainForm = nil then
    begin
      SetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC, Longint(FOldAppProc));
      FreeObjectInstance(FNewAppProc);
    end;
  end;}
//--- sb lee, end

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
  DataGroup.AdjustComposition;
  VideoGroupBar.AdjustComposition;
  AudioGroupBar.AdjustComposition;
  DataGroupBar.AdjustComposition;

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

{              if (TWMActivate(Message).ActiveWindow <> 0) and not (FInActivated) then
              begin
//              FInActivated := True;
              end;  }

//        Style := GetWindowLong(Handle, GWL_STYLE);
//        SetWindowLong(Handle, GWL_STYLE, Style and not WS_CLIPCHILDREN);
            end;
          WA_CLICKACTIVE:
            begin
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WA_CLICKACTIVE');
//              FRailInnered := False;
//        Style := GetWindowLong(Handle, GWL_STYLE);
//        SetWindowLong(Handle, GWL_STYLE, Style and not WS_CLIPCHILDREN);
            end;
          WA_INACTIVE:
            begin
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WA_INACTIVE');
              FRailInnered := False;
              if FDragSelecting then DrawDragSelectRect;
              FDragSelecting := False;
              FDragSelectPossible := False;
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
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WM_NCPAINT');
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

function TWMTimeLine.GetVideoGroupProperty: TVideoGroupProperty;
begin
  Result := FVideoGroupProperty;
end;

function TWMTimeLine.GetAudioGroupProperty: TAudioGroupProperty;
begin
  Result := FAudioGroupProperty;
end;

function TWMTimeLine.GetDataGroupProperty: TDataGroupProperty;
begin
  Result := FDataGroupProperty;
end;

function TWMTimeLine.GetVideoTrackProperty: TVideoTrackProperty;
begin
  Result := FVideoTrackProperty;
end;

function TWMTimeLine.GetAudioTrackProperty: TAudioTrackProperty;
begin
  Result := FAudioTrackProperty;
end;

function TWMTimeLine.GetDataTrackProperty: TDataTrackProperty;
begin
  Result := FDataTrackProperty;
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

function TWMTimeLine.GetDataComposition(Index: Integer): TDataComposition;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FDataCompositionList.Count - 1 then exit;

  with PCompositionInfo(FDataCompositionList[Index])^ do
    Result := TDataComposition(Composition);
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

function TWMTimeLine.GetDataCompositionBar(Index: Integer): TDataCompositionBar;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FDataCompositionList.Count - 1 then exit;

  with PCompositionInfo(FDataCompositionList[Index])^ do
    Result := TDataCompositionBar(CompositionBar);
end;

function TWMTimeLine.GetHorzScrollPosition: Integer;
begin
  if (ScrollType = ssMetro) and (FHorzScrollControl <> nil) then
    Result := FHorzScrollControl.FScrollPosition
  else
    Result := FHorzScrollBar.FScrollPosition;
end;

function TWMTimeLine.GetHorzScrollRange: Integer;
begin
  if (ScrollType = ssMetro) and (FHorzScrollControl <> nil) then
    Result := FHorzScrollControl.FScrollRange
  else
    Result := FHorzScrollBar.FScrollRange;
end;

function TWMTimeLine.GetVideoVertScrollPosition: Integer;
begin
  if (ScrollType = ssMetro) and (FVideoVertScroll <> nil) then
    Result := FVideoVertScroll.FScrollPosition
  else
    Result := FVideoGroup.FVertScrollPosition;
end;

function TWMTimeLine.GetVideoVertScrollRange: Integer;
begin
  if (ScrollType = ssMetro) and (FVideoVertScroll <> nil) then
    Result := FVideoVertScroll.FScrollRange
  else
    Result := FVideoGroup.FVertScrollRange;
end;

function TWMTimeLine.GetAudioVertScrollPosition: Integer;
begin
  if (ScrollType = ssMetro) and (FAudioVertScroll <> nil) then
    Result := FAudioVertScroll.FScrollPosition
  else
    Result := FAudioGroup.FVertScrollPosition;
end;

function TWMTimeLine.GetAudioVertScrollRange: Integer;
begin
  if (ScrollType = ssMetro) and (FAudioVertScroll <> nil) then
    Result := FAudioVertScroll.FScrollRange
  else
    Result := FAudioGroup.FVertScrollRange;
end;

function TWMTimeLine.GetDataVertScrollPosition: Integer;
begin
  if (ScrollType = ssMetro) and (FDataVertScroll <> nil) then
    Result := FDataVertScroll.FScrollPosition
  else
    Result := FDataGroup.FVertScrollPosition;
end;

function TWMTimeLine.GetDataVertScrollRange: Integer;
begin
  if (ScrollType = ssMetro) and (FDataVertScroll <> nil) then
    Result := FDataVertScroll.FScrollRange
  else
    Result := FDataGroup.FVertScrollRange;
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
  Result := GetFrameNumberFromXPos(CompositionBarProperty.Width + TimeZone.Width - 1);
  X := GetXPosFromFrameNumber(Result);
  if X > CompositionBarProperty.Width + TimeZone.Width then
    Result := Result - 1;
end;

function TWMTimeLine.GetMaxFrameNumber: Integer;
begin
{  with TimeZoneProperty do
    if (HorzScrollRange = 0) then
      Result := Round((TimeZone.ClientWidth - 1) / (FrameGap / FrameSkip)) + FrameStart
    else Result := Round((HorzScrollRange) / (FrameGap / FrameSkip)) + FrameStart; }

   with TimeZoneProperty do
    Result := FFrameCount + FFrameStart;




{  with TimeZoneProperty do
    if HorzScrollRange = 0 then
      Result := Trunc((TimeZone.ClientWidth - 1) / (FrameGap / FrameSkip))
    else Result := Trunc((TimeZone.ClientWidth + (HorzScrollRange - HorzScrollBar.ClientWidth) - 1) / (FrameGap / FrameSkip)); }
end;

function TWMTimeLine.GetMinInPoint: Integer;
begin
  Result := Min(VideoGroup.MinInPoint, AudioGroup.MinInPoint);
  Result := Min(Result, DataGroup.MinInPoint);
end;

function TWMTimeLine.GetMaxOutPoint: Integer;
begin
  Result := Max(VideoGroup.MaxOutPoint, AudioGroup.MaxOutPoint);
  Result := Max(Result, DataGroup.MaxOutPoint);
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

function TWMTimeLine.GetScrollProperty: TScrollProperty;
begin
  Result := FScrollProperty;
end;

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

procedure TWMTimeLine.SetVideoGroupProperty(const Value: TVideoGroupProperty);
begin
  FVideoGroupProperty.Assign(Value);
end;

procedure TWMTimeLine.SetAudioGroupProperty(const Value: TAudioGroupProperty);
begin
  FAudioGroupProperty.Assign(Value);
end;

procedure TWMTimeLine.SetDataGroupProperty(const Value: TDataGroupProperty);
begin
  FDataGroupProperty.Assign(Value);
end;

procedure TWMTimeLine.SetVideoTrackProperty(const Value: TVideoTrackProperty);
begin
  FVideoTrackProperty.Assign(Value);
end;

procedure TWMTimeLine.SetAudioTrackProperty(const Value: TAudioTrackProperty);
begin
  FAudioTrackProperty.Assign(Value);
end;

procedure TWMTimeLine.SetDataTrackProperty(const Value: TDataTrackProperty);
begin
  FDataTrackProperty.Assign(Value);
end;

procedure TWMTimeLine.SetFrameNumber(const Value: Integer);
var
  F: Integer;
  NewPos: Integer;
begin
  if (Value < 0) then exit;

  if FFrameNumber <> Value then
  begin
//    if Value <= MaxFrameNumber then F := Value
//    else F := MaxFrameNumber;

    F := Value;

    if (FFrameNumber <> F) then
    begin
      FFrameNumber := F;

      if (FFrameNumber < ViewMinFrameNumber) or (FFrameNumber > ViewMaxFrameNumber) then
        ViewSplitter;

      TimecodeBar.FrameNumber := FFrameNumber;

      if Assigned(FRailControl) then
        FRailControl.FrameNumber := FFrameNumber;

      if Assigned(FOnFrameNumberChangedEvent) then
        FOnFrameNumberChangedEvent(Self, FFrameNumber);
    end;
  end;
end;

procedure TWMTimeLine.SetMarkIn(Value: Integer);
begin
  if FMarkIn <> Value then
  begin
    FMarkIn := Value;
    if (FMarkIn >= FTimeZoneProperty.FFrameStart) and (FMarkIn >= FMarkOut) then FMarkOut := FTimeZoneProperty.FFrameStart + FTimeZoneProperty.FFrameCount
    else if (FMarkIn < FTimeZoneProperty.FFrameStart) and (FMarkOut >= FTimeZoneProperty.FFrameCount) then FMarkOut := -1
    else if (FMarkIn < FTimeZoneProperty.FFrameStart) and (FMarkOut > FTimeZoneProperty.FFrameStart) then FMarkIn := FTimeZoneProperty.FFrameStart;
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
    if (FMarkOut > FTimeZoneProperty.FFrameStart) and (FMarkOut <= FMarkIn) then FMarkIn := FTimeZoneProperty.FFrameStart
    else if (FMarkOut < FTimeZoneProperty.FFrameStart) and (FMarkIn > FTimeZoneProperty.FFrameStart) then FMarkOut := FTimeZoneProperty.FFrameStart + FTimeZoneProperty.FFrameCount;
    ViewAreaRepaint;

    if Assigned(FOnMarkOutSelectedEvent) then FOnMarkOutSelectedEvent(Self, FMarkOut);
//    Invalidate;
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

procedure TWMTimeLine.SetDataComposition(Index: Integer; Value: TDataComposition);
begin
  DataCompositions[Index].Assign(Value);
end;

procedure TWMTimeLine.SetVideoCompositionBar(Index: Integer; Value: TVideoCompositionBar);
begin
  VideoCompositionBars[Index].Assign(Value);
end;

procedure TWMTimeLine.SetAudioCompositionBar(Index: Integer; Value: TAudioCompositionBar);
begin
  AudioCompositionBars[Index].Assign(Value);
end;

procedure TWMTimeLine.SetDataCompositionBar(Index: Integer; Value: TDataCompositionBar);
begin
  DataCompositionBars[Index].Assign(Value);
end;

procedure TWMTimeLine.SetWorkAreaVisible(Value: Boolean);
begin
  if FWorkAreaVisible <> Value then
  begin
    FWorkAreaVisible := Value;
    if FWorkAreaVisible then
    begin
//      FHorzScrollWidth  := GetSystemMetrics(SM_CXHSCROLL);
//      FHorzScrollHeight := GetSystemMetrics(SM_CYHSCROLL);
//      FVertScrollWidth  := GetSystemMetrics(SM_CXVSCROLL);
//      FVertScrollHeight := GetSystemMetrics(SM_CYVSCROLL);

      TimeZoneProperty.Height := TimeZoneProperty.FSaveHeightWorkArea;
//      Height := FSaveHeight;
    end
    else
    begin
//      FHorzScrollWidth  := 0;
//      FHorzScrollHeight := 0;
//      FVertScrollWidth  := 0;
//      FVertScrollHeight := 0;

      TimeZoneProperty.FSaveHeightWorkArea := TimeZoneProperty.Height;
      TimeZoneProperty.Height := ClientHeight;
//      FSaveHeight := Height;
//      Height := TimeZoneProperty.Height;
    end;
    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));

    if (ScrollType = ssMetro) and (FVideoVertScroll <> nil) then
      FVideoVertScroll.FScrollPosition := 0//FVideoVertScroll.FScrollMin
    else
      VideoGroup.FVertScrollPosition := 0;

    if (ScrollType = ssMetro) and (FAudioVertScroll <> nil) then
      FAudioVertScroll.FScrollPosition := 0//FAudioVertScroll.FScrollMin
    else
      AudioGroup.FVertScrollPosition := 0;

    if (ScrollType = ssMetro) and (FDataVertScroll <> nil) then
      FDataVertScroll.FScrollPosition := 0//FDataVertScroll.FScrollMin
    else
      DataGroup.FVertScrollPosition  := 0;

//    GroupDefaultHeight := -1;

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

procedure TWMTimeLine.SetScrollType(const Value: TScrollType);
begin
  if (FScrollType <> Value) then
  begin
    FScrollType := Value;

    if ((HandleAllocated) and (FScrollType = ssMetro)) then
    begin
      CreateMetroScrollers;
    end;

    if (FScrollType <> ssMetro) then
    begin
      if (FHorzScrollBar <> nil) and
         (FHorzScrollControl <> nil) and (FHorzScrollControl.FScrollRange <> 0) then
      begin
        with FHorzScrollControl do
        begin
          if (ScrollPosition < (ScrollRange - ScrollHeight - ScrollExtra)) then
          begin
            FHorzScrollRate := (ScrollPosition / ScrollRange);
            FHorzScrollBar.FScrollPosition := Round(FHorzScrollRate * FHorzScrollBar.FScrollRange);
          end
          else
          begin
            FHorzScrollRate := 1;
            FHorzScrollBar.FScrollPosition := FHorzScrollBar.FScrollRange;
          end;
        end;
      end;

      if (FVideoGroup <> nil) and
         (FVideoVertScroll <> nil) and (FVideoVertScroll.ScrollRange <> 0) then
      begin
        with FVideoVertScroll do
        begin
          if (ScrollPosition < (ScrollRange - ScrollHeight - ScrollExtra)) then
          begin
            FVideoVertScrollRate := (ScrollPosition / ScrollRange);
            FVideoGroup.FVertScrollPosition := Round(FVideoVertScrollRate * FVideoGroup.FVertScrollRange);
          end
          else
          begin
            FVideoVertScrollRate := 1;
            FVideoGroup.FVertScrollPosition := FVideoGroup.FVertScrollRange;
          end;
        end;
      end;

      if (FAudioGroup <> nil) and
         (FAudioVertScroll <> nil) and (FAudioVertScroll.ScrollRange <> 0) then
      begin
        with FAudioVertScroll do
        begin
          if (ScrollPosition < (ScrollRange - ScrollHeight - ScrollExtra)) then
          begin
            FAudioVertScrollRate := (ScrollPosition / ScrollRange);
            FAudioGroup.FVertScrollPosition := Round(FAudioVertScrollRate * FAudioGroup.FVertScrollRange);
          end
          else
          begin
            FAudioVertScrollRate := 1;
            FAudioGroup.FVertScrollPosition := FAudioGroup.FVertScrollRange;
          end;
        end;
      end;

      if (FDataGroup <> nil) and
         (FDataVertScroll <> nil) and (FDataVertScroll.ScrollRange <> 0) then
      begin
        with FDataVertScroll do
        begin
          if (ScrollPosition < (ScrollRange - ScrollHeight - ScrollExtra)) then
          begin
            FDataVertScrollRate := (ScrollPosition / ScrollRange);
            FDataGroup.FVertScrollPosition := Round(FDataVertScrollRate * FDataGroup.FVertScrollRange);
          end
          else
          begin
            FDataVertScrollRate := 1;
            FDataGroup.FVertScrollPosition := FDataGroup.FVertScrollRange;
          end;
        end;
      end;
    end;

//  UpdateScrollRange;
//    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
    RecreateWnd;

    if (FScrollType = ssMetro) then
    begin
      if (FHorzScrollControl <> nil) and
         (FHorzScrollBar <> nil) and (FHorzScrollBar.FScrollRange <> 0) then
      begin
        with FHorzScrollBar do
        begin
          if (FScrollPosition < (FScrollRange - ClientWidth)) then
          begin
            FHorzScrollRate := (FScrollPosition / FScrollRange);
            FHorzScrollControl.ScrollPosition := Round(FHorzScrollRate * FHorzScrollControl.FScrollRange);
          end
          else
          begin
            FHorzScrollRate := 1;
            FHorzScrollControl.ScrollPosition := FHorzScrollControl.ScrollRange - FHorzScrollControl.ScrollHeight - FHorzScrollControl.ScrollExtra;
          end;
          FHorzScrollControl.UpdateScrollPosition(0);
          FHorzScrollControl.Repaint;
        end;
      end;

      if (FVideoVertScroll <> nil) and
         (FVideoGroup <> nil) and (FVideoGroup.FVertScrollRange <> 0) then
      begin
        with FVideoGroup do
        begin
          if (FVertScrollPosition < (FVertScrollRange - ClientHeight)) then
          begin
            FVideoVertScrollRate := (FVertScrollPosition / FVertScrollRange);
            FVideoVertScroll.FScrollPosition := Round(FVideoVertScrollRate * FVideoVertScroll.FScrollRange);
          end
          else
          begin
            FVideoVertScrollRate := 1;
            FVideoVertScroll.FScrollPosition := FVideoVertScroll.ScrollRange - FVideoVertScroll.ScrollHeight - FVideoVertScroll.ScrollExtra;
          end;
          FVideoVertScroll.UpdateScrollPosition(0);
          FVideoVertScroll.Repaint;
        end;
      end;

      if (FAudioVertScroll <> nil) and
         (FAudioGroup <> nil) and (FAudioGroup.FVertScrollRange <> 0) then
      begin
        with FAudioGroup do
        begin
          if (FVertScrollPosition < (FVertScrollRange - ClientHeight)) then
          begin
            FAudioVertScrollRate := (FVertScrollPosition / FVertScrollRange);
            FAudioVertScroll.FScrollPosition := Round(FAudioVertScrollRate * FAudioVertScroll.FScrollRange);
          end
          else
          begin
            FAudioVertScrollRate := 1;
            FAudioVertScroll.FScrollPosition := FAudioVertScroll.ScrollRange - FAudioVertScroll.ScrollHeight - FAudioVertScroll.ScrollExtra;
          end;
          FAudioVertScroll.UpdateScrollPosition(0);
          FAudioVertScroll.Repaint;
        end;
      end;

      if (FDataVertScroll <> nil) and
         (FDataGroup <> nil) and (FDataGroup.FVertScrollRange <> 0) then
      begin
        with FDataGroup do
        begin
          if (FVertScrollPosition < (FVertScrollRange - ClientHeight)) then
          begin
            FDataVertScrollRate := (FVertScrollPosition / FVertScrollRange);
            FDataVertScroll.fScrollPosition := Round(FDataVertScrollRate * FAudioVertScroll.FScrollRange);
          end
          else
          begin
            FDataVertScrollRate := 1;
            FDataVertScroll.fScrollPosition := FDataVertScroll.ScrollRange - FDataVertScroll.ScrollHeight - FDataVertScroll.ScrollExtra;
          end;
          FDataVertScroll.UpdateScrollPosition(0);
          FDataVertScroll.Repaint;
        end;
      end;
    end;

    if (HandleAllocated) and (FScrollType <> ssMetro){ and (FHorzScrollControl <> nil)} then
    begin
      DestroyMetroScrollers;
    end;
  end;
end;

procedure TWMTimeLine.SetScrollProperty(const AValue: TScrollProperty);
begin
  FScrollProperty.Assign(AValue);
end;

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

procedure TWMTimeLine.IndexingDataComposition;
var
  I: Integer;
begin
  for I := 0 to DataCompositionList.Count - 1 do
  begin
    DataCompositionBars[I].FIndex  := I;
    DataCompositions[I].FIndex     := I;
  end;
end;

procedure TWMTimeLine.CreateVideoComposition(ACount: Integer);
var
  I: Integer;
begin
  if ACount < 0 then exit;

  if (VideoGroupProperty.Visible) then
  begin
    VideoGroup.Hide;
    VideoGroupBar.Hide;
  end;
  try
    if VideoCompositionList.Count < ACount then
    begin
      for I := VideoCompositionList.Count to ACount - 1 do
        AddVideoComposition(False);
    end
    else if VideoCompositionList.Count > ACount then
    begin
      for I := VideoCompositionList.Count - 1 downto ACount do
        DeleteVideoComposition(I, False);
    end;

    VideoGroup.AdjustComposition;
    VideoGroupBar.AdjustComposition;
  finally
    if (VideoGroupProperty.Visible) then
    begin
      VideoGroup.Show;
      VideoGroupBar.Show;
    end;
  end;
end;

procedure TWMTimeLine.CreateAudioComposition(ACount: Integer);
var
  I: Integer;
  Panel: TAudioComposition;
begin
  if ACount < 0 then exit;

  if (AudioGroupProperty.Visible) then
  begin
    AudioGroup.Hide;
    AudioGroupBar.Hide;
  end;
  try
    if AudioCompositionList.Count < ACount then
    begin
      for I := AudioCompositionList.Count to ACount - 1 do
        AddAudioComposition(False);
    end
    else if FAudioCompositionList.Count > ACount then
    begin
      for I := AudioCompositionList.Count - 1 downto ACount do
        DeleteAudioComposition(I, False);
    end;

    AudioGroup.AdjustComposition;
    AudioGroupBar.AdjustComposition;
  finally
    if (AudioGroupProperty.Visible) then
    begin
      AudioGroup.Show;
      AudioGroupBar.Show;
    end;
  end;
end;

procedure TWMTimeLine.CreateDataComposition(ACount: Integer);
var
  I: Integer;
begin
  if ACount < 0 then exit;

  if (DataGroupProperty.Visible) then
  begin
    DataGroup.Hide;
    DataGroupBar.Hide;
  end;
  try
    if DataCompositionList.Count < ACount then
    begin
      for I := DataCompositionList.Count to ACount - 1 do
        AddDataComposition(False);
    end
    else if DataCompositionList.Count > ACount then
    begin
      for I := DataCompositionList.Count - 1 downto ACount do
        DeleteDataComposition(I, False);
    end;

    DataGroup.AdjustComposition;
    DataGroupBar.AdjustComposition;
  finally
    if (DataGroupProperty.Visible) then
    begin
      DataGroup.Show;
      DataGroupBar.Show;
    end;
  end;
end;

procedure TWMTimeLine.UpdateScrollControl;
var
  L, T, W, H: Integer;
begin
  if (ScrollType = ssMetro) then
  begin
    // HorzScrollControl
    if (HorzScrollControl <> nil) then
    begin
      HorzScrollControl.FSize := FHorzScrollHeight;//ScrollProperty.Size;
      HorzScrollControl.FSizeExt := FScrollExt;

      L := CompositionBarProperty.Width + 1;
      T := ClientHeight - FHorzScrollHeight - 1;
      W := ClientWidth - CompositionBarProperty.Width - FVertScrollWidth - 2;
      H := FHorzScrollHeight;

      HorzScrollControl.SetBounds(L, T, W, H);
      HorzScrollControl.Visible := True;
    end;

    if (AudioVertScroll <> nil) then
    begin
      AudioVertScroll.FSize := FVertScrollWidth;//ScrollProperty.Size;
      AudioVertScroll.FSizeExt := FScrollExt;
      AudioVertScroll.Width := FVertScrollWidth;
      AudioVertScroll.Visible := True;
    end;

    if (VideoVertScroll <> nil) then
    begin
      VideoVertScroll.FSize := FVertScrollWidth;//ScrollProperty.Size;
      VideoVertScroll.FSizeExt := FScrollExt;
      VideoVertScroll.Width := FVertScrollWidth;
      VideoVertScroll.Visible := True;
    end;

    if (DataVertScroll <> nil) then
    begin
      DataVertScroll.FSize := FVertScrollWidth;//ScrollProperty.Size;
      DataVertScroll.FSizeExt := FScrollExt;
      DataVertScroll.Width := FVertScrollWidth;
      DataVertScroll.Visible := True;
    end;




    if (HorzScrollBar <> nil) then HorzScrollBar.Visible := False;

    if (AudioGroup <> nil) then
    begin
      ShowScrollBar(AudioGroup.Handle, SB_VERT, False);
    end;

    if (VideoGroup <> nil) then ShowScrollBar(VideoGroup.Handle, SB_VERT, False);

    if (DataGroup <> nil) then ShowScrollBar(DataGroup.Handle, SB_VERT, False);
  end
  else
  begin
    // HorzScrollBar
    if (HorzScrollBar <> nil) then
    begin
      L := CompositionBarProperty.Width + 1;
      T := ClientHeight - FHorzScrollHeight - 2;
      W := ClientWidth - CompositionBarProperty.Width - FVertScrollWidth - 2;
      H := FHorzScrollHeight + 1;

      HorzScrollBar.SetBounds(L, T, W, H);
      HorzScrollBar.Visible := True;
    end;

    if (AudioGroup <> nil) then ShowScrollBar(AudioGroup.Handle, SB_VERT, True);

    if (VideoGroup <> nil) then ShowScrollBar(VideoGroup.Handle, SB_VERT, True);

    if (DataGroup <> nil) then ShowScrollBar(DataGroup.Handle, SB_VERT, True);



    if (HorzScrollControl <> nil) then HorzScrollControl.Visible := False;
    if (AudioVertScroll <> nil) then AudioVertScroll.Visible := False;
    if (VideoVertScroll <> nil) then VideoVertScroll.Visible := False;
    if (DataVertScroll <> nil) then DataVertScroll.Visible := False;
  end;
end;

procedure TWMTimeLine.UpdateScrollRange;
var
  IsVideoScrollRange: Boolean;
  ScrollPosRate: Double;

  Pos, Min, Max: Int64;
  HorzSI: TScrollInfo;
  HorzVisible: Boolean;
  ScrollInfo: TScrollInfo;
  I: Integer;
begin
  with FTimeZoneProperty do
  begin
    if (ScrollType = ssMetro) and (FHorzScrollControl <> nil) then
    begin
      with FHorzScrollControl do
      begin
        CalcAutoRange;
        UpdateScrollRange(ScrollDelta);

//        SetScrollPosition(FScrollPosition);
//        FScrollPosition := Round(FHorzScrollRate * FScrollRange);
      end;
    end
    else
    begin
      with FHorzScrollBar do
      begin
        Visible := True;

        if ((FHorzScrollBar.ClientWidth) < Trunc((FFrameCount / FFrameSkip) * FFrameGap){ * 2}) then
        begin
          FScrollRange := Trunc((FFrameCount / FFrameSkip) * FFrameGap);// * 2;// - ClientWidth + 3;
//          FScrollPosition := GetScrollPos(Handle, SB_HORZ);

//          FScrollPosition := Round(FHorzScrollRate * FScrollRange);

          with ScrollInfo do
          begin
            cbSize := sizeof(TScrollInfo);
            fMask := SIF_ALL;
            nPage := ClientWidth;
            nMin := 0;
            nMax := FScrollRange;

            nPos := FScrollPosition;
          end;
          SetScrollInfo(Handle, SB_HORZ, ScrollInfo, true);

  //        SetScrollRange(Handle, SB_HORZ, FHorzScrollMin, FScrollRange, True);
          EnableScrollBar(Handle, SB_HORZ, ESB_ENABLE_BOTH);
  //        FScrollPosition := GetScrollPos(Handle, SB_HORZ);

{          if (not InRange(FFrameNumber, ViewMinFrameNumber, ViewMaxFrameNumber)) then
          begin
            Pos := Trunc((FFrameNumber - FFrameStart - (ViewMaxFrameNumber - ViewMinFrameNumber) div 2) / FrameSkip * FrameGap);
            if Pos < FHorzScrollMin then Pos := FHorzScrollMin;
            if Pos > FScrollRange then Pos := FScrollRange;

            if Pos <> FScrollPosition then
            begin
              SetScrollPos(Handle, SB_HORZ, Pos, True);
              Perform(WM_HSCROLL, MakeLong(SB_THUMBPOSITION, Pos), 0);
            end
            else DrawRail;
          end
          else} DrawRail;
        end
        else
        begin
          FScrollPosition := 0;//FHorzScrollMin;
          FScrollRange := 0;

          SetScrollPos(Handle, SB_HORZ, FScrollPosition, False);
          EnableScrollBar(Handle, SB_HORZ, ESB_DISABLE_BOTH);
        end;
      end;
    end;

    // Data Panel
    with FDataGroup do
    begin
      if (ScrollType = ssMetro) and (FDataVertScroll <> nil) then
      begin
        with FDataVertScroll do
        begin
          CalcAutoRange;
          UpdateScrollRange(ScrollDelta);

//          FScrollPosition := Round(FDataVertScrollRate * FScrollRange);
        end;
      end
      else
      begin
        if FDataGroup.ClientHeight < GetCompositionHeight then
        begin
          FVertScrollRange := GetCompositionHeight;
//          FVertScrollPosition := GetScrollPos(Handle, SB_VERT);
          with ScrollInfo do
          begin
            cbSize := sizeof(TScrollInfo);
            fMask := SIF_ALL;
            nPage := ClientHeight;
            nMin := 0;
            nMax := FVertScrollRange;

            nPos := FVertScrollPosition;
          end;
          SetScrollInfo(Handle, SB_VERT, ScrollInfo, True);

  //        SetScrollRange(Handle, SB_VERT, FVScrollMin, FVertScrollRange, True);
          EnableScrollBar(Handle, SB_VERT, ESB_ENABLE_BOTH);
  //        FVertScrollPosition := GetScrollPos(Handle, SB_VERT);
        end
        else
        begin
          FVertScrollPosition := 0;//FVScrollMin;
          FVertScrollRange := 0;
          SetScrollPos(Handle, SB_VERT, FVertScrollPosition, False);
          EnableScrollBar(Handle, SB_VERT, ESB_DISABLE_BOTH);
        end;
      end;
    end;

    // Audio Panel
    with FAudioGroup do
    begin
      if (ScrollType = ssMetro) and (FAudioVertScroll <> nil) then
      begin
        with FAudioVertScroll do
        begin
          CalcAutoRange;
          UpdateScrollRange(ScrollDelta);

//          FScrollPosition := Round(FAudioVertScrollRate * FScrollRange);
        end;
      end
      else
      begin
        if FAudioGroup.ClientHeight < GetCompositionHeight then
        begin
          FVertScrollRange := GetCompositionHeight;

//          FVertScrollPosition := Round(FAudioVertScrollRate * FVertScrollRange);

          with ScrollInfo do
          begin
            cbSize := sizeof(TScrollInfo);
            fMask := SIF_ALL;
            nPage := ClientHeight;
            nMin := 0;
            nMax := FVertScrollRange;

            nPos := FVertScrollPosition;
          end;
          SetScrollInfo(Handle, SB_VERT, ScrollInfo, True);

  //        SetScrollRange(Handle, SB_VERT, FVScrollMin, FVertScrollRange, True);
          EnableScrollBar(Handle, SB_VERT, ESB_ENABLE_BOTH);
  //        FVertScrollPosition := GetScrollPos(Handle, SB_VERT);
        end
        else
        begin
          FVertScrollPosition := 0;//FVScrollMin;
          FVertScrollRange := 0;
          SetScrollPos(Handle, SB_VERT, FVertScrollPosition, False);
          EnableScrollBar(Handle, SB_VERT, ESB_DISABLE_BOTH);
        end;
//        ShowScrollBar(Handle, SB_VERT, True);

//        if (FAudioVertScroll <> nil) then FAudioVertScroll.Visible := False;
      end;
    end;

    // Video Panel
    with FVideoGroup do
    begin
      if (ScrollType = ssMetro) and (FVideoVertScroll <> nil) then
      begin
        with FVideoVertScroll do
        begin
          if (FScrollPosition >= (FScrollRange - FScrollHeight - FScrollExtra)) then
            IsVideoScrollRange := True
          else
            IsVideoScrollRange := False;

          CalcAutoRange;
          UpdateScrollRange(ScrollDelta);

          if (IsVideoScrollRange) then
          begin
            FScrollPosition := FScrollRange - FScrollHeight - FScrollExtra;
            Repaint;
            UpdateScrollPosition(FScrollPosition);
          end;

          if (FScrollPosition < 0) or (FScrollPosition > (FScrollRange - FScrollHeight - FScrollExtra)) then
          begin
//            FScrollPosition := FScrollRange - FScrollHeight - FScrollExtra;
//            UpdateVertScrollPosition(FScrollPosition - FScrollRange - FScrollHeight - FScrollExtra);
          end;
//      else if (ScrollPos > (FScrollRange - FScrollHeight - FScrollExtra)) then

//          FScrollPosition := Round(FVideoVertScrollRate * FScrollRange);

        end;
      end
      else
      begin
        if (FVideoGroup.ClientHeight < GetCompositionHeight) then
        begin
          ScrollInfo.cbSize := SizeOf(ScrollInfo);
          ScrollInfo.fMask := SIF_ALL;
          GetScrollInfo(Handle, SB_VERT, ScrollInfo);

{          if (FVideoVertScroll <> nil) and
             (FVideoVertScroll.ScrollPosition <> 0) and
             (FVideoVertScroll.ScrollRange <> 0) then
          begin
            ScrollPosRate := (FVideoVertScroll.FScrollPosition / FVideoVertScroll.FScrollRange);
            FVertScrollPosition := Round(ScrollPosRate * FVertScrollRange);
          end
          else
            if (FVertScrollRange = 0) or (FVertScrollPosition + ScrollInfo.nPage = FVertScrollRange + 1) then
              FVertScrollPosition := GetCompositionHeight - FVideoGroup.ClientHeight + 1; }

          if (FVertScrollRange = 0) or (FVertScrollPosition + ScrollInfo.nPage = FVertScrollRange + 1) then
            FVertScrollPosition := GetCompositionHeight - FVideoGroup.ClientHeight + 1;
//          else
//            FVertScrollPosition := Round(FVideoVertScrollRate * GetCompositionHeight);

          FVertScrollRange := GetCompositionHeight;


          with ScrollInfo do
          begin
            cbSize := sizeof(TScrollInfo);
            fMask := SIF_ALL;
            nPage := ClientHeight;
            nMin := 0;
            nMax := FVertScrollRange;

            nPos := FVertScrollPosition;
          end;
  //GetParentForm(Self).Caption := IntToStr(FVertScrollRange) + ': ' + IntToStr(FVertScrollPosition);

          SetScrollInfo(Handle, SB_VERT, ScrollInfo, True);
  //        SetScrollPos(Handle, SB_HORZ, FVertScrollPosition, False);

  //        SetScrollRange(Handle, SB_VERT, FVScrollMin, FVertScrollRange, True);
          EnableScrollBar(Handle, SB_VERT, ESB_ENABLE_BOTH);
  //        FVertScrollPosition := GetScrollPos(Handle, SB_VERT);
        end
        else
        begin
          FVertScrollPosition := 0;//FVertScrollRange;//GetVideoCompositionHeight - FVideoGroup.ClientHeight + 1;
          FVertScrollRange := 0;
          SetScrollPos(Handle, SB_VERT, FVertScrollPosition, False);
          EnableScrollBar(Handle, SB_VERT, ESB_DISABLE_BOTH);
        end;
        ShowScrollBar(Handle, SB_VERT, True);

        if (FVideoVertScroll <> nil) then FVideoVertScroll.Visible := False;
      end;
    end;
  end;
//  ViewSplitter;
end;

procedure TWMTimeLine.UpdateHorzScrollPosition(ADeltaPosition: Integer);
begin
  FViewSplitter := False;
  FHorzScrolling := True;

  if DragTracking then
  begin
    if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
      DrawDragLinePrev;

    Dec(FDragSourcePoint.X, ADeltaPosition);
    Dec(FDragXPos, ADeltaPosition);

    FDragHotSpotX := 0;
    FDragSaveHotSpotX := 0;
      DrawRailPrev;
    if FDragImage <> nil then
    begin
      FDragImage.HideDragImage;
    end;
    FDragScrolled := True;
  end;

  if DragSelecting then
  begin
    DrawDragSelectRect;
    Dec(FDragSelectRect.Left, ADeltaPosition);
    DragTrackSelect(FDragSelectMode);
  end;

  if TrimTracking then
  begin
    if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
      DrawDragLinePrev;
    Dec(FDragSourcePoint.X, ADeltaPosition);
    Dec(FDragXPos, ADeltaPosition);

    FDragHotSpotX := 0;
    FDragSaveHotSpotX := 0;
  end;

  if TrimTransitioning then
  begin
    Dec(FDragSourcePoint.X, ADeltaPosition);
  end;

//    FScrollPosition := AValue;
//          FScrollPos := NewPos;

  VideoGroup.Repaint;
  AudioGroup.Repaint;
  DataGroup.Repaint;

  TimeZone.Repaint;

  if (not FRailInnered) then DrawRail;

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
//      DrawRailNext;
    if FDragImage <> nil then
    begin
//        FDragImage.ShowDragImage;
//        FDragStart := True;
    end;
//        DrawRailNext;
  end;

  FHorzScrolling := False;
  if Assigned(FOnHorzScrollEvent) then FOnHorzScrollEvent(Self, FHorzScrollControl.ScrollPosition);

{      if (Kind = sbHorizontal) then
ScrollByEx(OldPos - AValue, 0, True)
else
ScrollByEx(0, OldPos - AValue, True); }
end;

procedure TWMTimeLine.AllocateLineDC;
begin
//  if FLineDC = 0 then
    FLineDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);
//      or DCX_LOCKWINDOWUPDATE);

  if (FLineBrush = nil) then
  begin
    FLineBrush := TBrush.Create;
    FLineBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FLineBrush.Bitmap := AllocPatternBitmap(clBlack, clGray);
//{$ENDIF}
//{$IFDEF LINUX}
    FLineBrush.Color := clGray;
//{$ENDIF}

    FLinePrevBrush := SelectObject(FLineDC, FLineBrush.Handle);
  end;

  FRailDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if (FRailBrush = nil) and (FTimeZoneProperty <> nil) then
  begin
    FRailBrush := TBrush.Create;
    FRailBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FTimeZoneProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FRailBrush.Color := FTimeZoneProperty.RailBarColor;
//{$ENDIF}

    FRailPrevBrush := SelectObject(FRailDC, FRailBrush.Handle);
  end;

  FDragSelectDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS
    or DCX_LOCKWINDOWUPDATE);

  if (FDragSelectBrush = nil) then
  begin
    FDragSelectBrush := TBrush.Create;
    FDragSelectBrush.Color := clGray;
{$IFDEF MSWINDOWS}
    FDragSelectBrush.Bitmap := AllocPatternBitmap(clBlack, clGray);
{$ENDIF}
{$IFDEF LINUX}
    FDragSelectBrush.Style := bsClear;
    FDragSelectBrush.Color := clGray;
{$ENDIF}

    FDragSelectPrevBrush := SelectObject(FDragSelectDC, FDragSelectBrush.Handle);
  end;

  FDragDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if (FDragBrush = nil) then
  begin
    FDragBrush := TBrush.Create;
//    FDragSelectBrush.Color := clBtnFace;
{$IFDEF MSWINDOWS}
    FDragBrush.Bitmap := AllocPatternBitmap(clBlack, clWhite);
{$ENDIF}
{$IFDEF LINUX}
    FDragBrush.Color := clBlack;
{$ENDIF}

    FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
  end;

  if (FVideoGroup <> nil) then
    FVideoTrimDC := GetDCEx(FVideoGroup.Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if (FVideoTrimBrush = nil) then
  begin
    FVideoTrimBrush := TBrush.Create;
//    FDragSelectBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FTimeZoneProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FVideoTrimBrush.Style := bsClear;
    FVideoTrimBrush.Color := $008F9580;
//{$ENDIF}

    FVideoTrimPrevBrush := SelectObject(FVideoTrimDC, FVideoTrimBrush.Handle);
  end;

  if (FAudioGroup <> nil) then
    FAudioTrimDC := GetDCEx(FAudioGroup.Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if (FAudioTrimBrush = nil) then
  begin
    FAudioTrimBrush := TBrush.Create;
//    FDragSelectBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FTimeZoneProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FAudioTrimBrush.Style := bsClear;
    FAudioTrimBrush.Color := $008F9580;
//{$ENDIF}

    FAudioTrimPrevBrush := SelectObject(FAudioTrimDC, FAudioTrimBrush.Handle);
  end;

  if (FDataGroup <> nil) then
    FDataTrimDC := GetDCEx(FDataGroup.Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if (FDataTrimBrush = nil) then
  begin
    FDataTrimBrush := TBrush.Create;
//    FDragSelectBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FTimeZoneProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FDataTrimBrush.Style := bsClear;
    FDataTrimBrush.Color := $008F9580;
//{$ENDIF}

    FDataTrimPrevBrush := SelectObject(FDataTrimDC, FDataTrimBrush.Handle);
  end;

  FSplitDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);
//    or DCX_LOCKWINDOWUPDATE);
//  if ResizeStyle = rsPattern then
//  begin
    if (FSplitBrush = nil) then
    begin
      FSplitBrush := TBrush.Create;
{$IFDEF MSWINDOWS}
      FSplitBrush.Bitmap := AllocPatternBitmap(clBlack, clWhite);
{$ENDIF}
{$IFDEF LINUX}
      FBrush.Color := clGray;
{$ENDIF}

      FSplitPrevBrush := SelectObject(FSplitDC, FSplitBrush.Handle);
    end;
//  end;

  FLineBitmap := TBitmap.Create;
  FRailBitmap := TBitmap.Create;
  FRailLineBitmap := TBitmap.Create;
  FDragBitmap := TBitmap.Create;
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

  if FVideoTrimPrevBrush <> 0 then
    SelectObject(FVideoTrimDC, FVideoTrimPrevBrush);
  ReleaseDC(Handle, FVideoTrimDC);
  if FVideoTrimBrush <> nil then
  begin
    FVideoTrimBrush.Free;
    FVideoTrimBrush := nil;
  end;

  if FAudioTrimPrevBrush <> 0 then
    SelectObject(FAudioTrimDC, FAudioTrimPrevBrush);
  ReleaseDC(Handle, FAudioTrimDC);
  if FAudioTrimBrush <> nil then
  begin
    FAudioTrimBrush.Free;
    FAudioTrimBrush := nil;
  end;

  if FDataTrimPrevBrush <> 0 then
    SelectObject(FDataTrimDC, FDataTrimPrevBrush);
  ReleaseDC(Handle, FDataTrimDC);
  if FDataTrimBrush <> nil then
  begin
    FDataTrimBrush.Free;
    FDataTrimBrush := nil;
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
  SI: TScrollInfo;
  SB: TScrollBarInfo;
  NewPos: Longint;
  P: TPoint;
  HotSpotX: Integer;
  I, SubScrollLen: Integer;
  F, MovingFrames, TrimFrames: Integer;
  DragTrack, TrimTrack: TTrack;
begin
  if Visible and CanFocus and TabStop and not (csDesigning in ComponentState) then
    SetFocus;

  GetCursorPos(P);
  P := ScreenToClient(P);

  with FHorzScrollBar, FTimeZoneProperty do
  begin
    if (FScrollRange = 0) then exit;

    SB.cbSize := sizeof(SB);
    GetScrollBarInfo(Handle, OBJID_HSCROLL, SB);
    SI.cbSize := sizeof(SI);
    SI.fMask := SIF_ALL;
    GetScrollInfo(Handle, SB_HORZ, SI);

    NewPos := FScrollPosition;
    case Message.ScrollCode of
      SB_LEFT: NewPos := 0;
      SB_RIGHT: NewPos := FScrollRange;
      SB_PAGELEFT: Dec(NewPos, ClientWidth);
      SB_PAGERIGHT: Inc(NewPos, ClientWidth);
      SB_LINELEFT: Dec(NewPos, FFrameGap);
      SB_LINERIGHT: Inc(NewPos, FFrameGap);
      SB_THUMBTRACK, SB_THUMBPOSITION:
      begin
        SI.fMask := SIF_TRACKPOS;
        GetScrollInfo(Handle, SB_HORZ, SI);
        NewPos := SI.nTrackPos;
      end
      else exit;
    end;

    if (NewPos < 0) then NewPos := 0;
    if (NewPos > FScrollRange - SI.nPage + 1) then NewPos := FScrollRange - SI.nPage + 1;
    if (FScrollPosition = NewPos) then exit;

    SubScrollLen := NewPos - FScrollPosition;
    SetScrollPos(Handle, SB_HORZ, NewPos, True);

//    FScrollPosition := NewPos;
    FHorzScrolling := True;

    if DragTracking then
    begin
      if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
        DrawDragLinePrev;

      Dec(FDragSourcePoint.X, SubScrollLen);
      Dec(FDragXPos, SubScrollLen);

      FDragHotSpotX := 0;
      FDragSaveHotSpotX := 0;
        DrawRailPrev;
      if FDragImage <> nil then
      begin
        FDragImage.HideDragImage;
      end;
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
      if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
        DrawDragLinePrev;
      Dec(FDragSourcePoint.X, SubScrollLen);
      Dec(FDragXPos, SubScrollLen);

      FDragHotSpotX := 0;
      FDragSaveHotSpotX := 0;
    end;

    if TrimTransitioning then
    begin
      Dec(FDragSourcePoint.X, SubScrollLen);
    end;

    HorzScrollBar.FScrollPosition := NewPos;
{    if (FrameSelectEnabled) and (FRailInnered) then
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
    end; }

    VideoGroup.Repaint;
    AudioGroup.Repaint;
    DataGroup.Repaint;

    TimeZone.Repaint;

    if (not FRailInnered) then DrawRail;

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
//      DrawRailNext;
      if FDragImage <> nil then
      begin
//        FDragImage.ShowDragImage;
//        FDragStart := True;
      end;
//        DrawRailNext;
    end;

    FHorzScrolling := False;
    if Assigned(FOnHorzScrollEvent) then FOnHorzScrollEvent(Self, FHorzScrollBar.FScrollPosition);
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
  SumHeightRate: Double;

  BarLeft, BarTop, BarWidth, BarHeight: Integer;
  WorkLeft, WorkTop, WorkWidth, WorkHeight: Integer;
  GroupHeight: Integer;
begin
  inherited;

  if (TimeZoneProperty = nil) then exit;
  if (TimeZone = nil) then exit;
  if (TimecodeBar = nil) then exit;

  if (CompositionBarProperty = nil) then exit;

  if (VideoGroupProperty = nil) then exit;
  if (AudioGroupProperty = nil) then exit;
  if (DataGroupProperty = nil) then exit;

  if (VideoGroup = nil) then exit;
  if (VideoGroupBar = nil) then exit;

  if (AudioGroup = nil) then exit;
  if (AudioGroupBar = nil) then exit;

  if (DataGroup = nil) then exit;
  if (DataGroupBar = nil) then exit;

  if (DragControl = nil) then exit;

  if (RailControl = nil) then exit;

  if (ControlBar = nil) then exit;
  
  if (not WorkAreaVisible) and (TimeZoneProperty.Visible) then
  begin
    TimeZoneProperty.Height := Msg.Height;
    FHorzScrollWidth  := 0;
    FHorzScrollHeight := 0;
    FVertScrollWidth  := 0;
    FVertScrollHeight := 0;
    FScrollExt := 0;
  end
  else
  begin
    FScrollExt := 0;

    if (ScrollType = ssMetro) and (FHorzScrollControl <> nil) then
    begin
      FHorzScrollWidth  := ScrollDelta;
      FHorzScrollHeight := ScrollProperty.Size;  //FHorzScrollControl.Height;
    end
    else
    begin
      FHorzScrollWidth  := GetSystemMetrics(SM_CXHSCROLL);
      FHorzScrollHeight := GetSystemMetrics(SM_CYHSCROLL);
    end;

    if (VideoGroupProperty.Visible) or
       (AudioGroupProperty.Visible) or
       (DataGroupProperty.Visible) then
    begin
      if (ScrollType = ssMetro) and
         (FVideoVertScroll <> nil) and
         (FAudioVertScroll <> nil) and
         (FDataVertScroll <> nil) then
      begin
        FVertScrollWidth  := ScrollProperty.Size; //FVideoVertScroll.Width;
        FVertScrollHeight := ScrollDelta;
        FScrollExt := ScrollProperty.SizeExt;
      end
      else
      begin
        FVertScrollWidth  := GetSystemMetrics(SM_CXVSCROLL);
        FVertScrollHeight := GetSystemMetrics(SM_CYVSCROLL);
      end;
    end
    else
    begin
      FVertScrollWidth  := 0;
      FVertScrollHeight := 0;
    end;
  end;

  // Bar
  BarLeft   := 1;
  BarTop    := 1;
  BarWidth  := CompositionBarProperty.Width;
  BarHeight := Msg.Height;
  if (BarWidth > Msg.Width - 1) then BarWidth := Msg.Width - 1;
  if (BarHeight > Msg.Height - 1) then BarHeight := Msg.Height - 1;

//  ShowMessage(Format('%d : %d, %d : %d', [Width, Height, Msg.Width, Msg.Height]));
  // WorkArea
  WorkLeft   := CompositionBarProperty.Width + 1;
  WorkTop    := TimeZoneProperty.Height + 1;
  WorkWidth  := Msg.Width - CompositionBarProperty.Width - 2;
  WorkHeight := Msg.Height - TimeZoneProperty.Height - 2;
  if (WorkWidth > Msg.Width - 1) then WorkWidth := Msg.Width - 1;
  if (WorkHeight > Msg.Height - 1) then WorkHeight := Msg.Height - 1;

  if (WorkWidth < FHorzScrollWidth) then FHorzScrollWidth := 0;
  if (WorkHeight < FHorzScrollHeight) then FHorzScrollHeight := 0;
  if (WorkWidth < FVertScrollWidth) then FVertScrollWidth := 0;
  if (WorkHeight < FVertScrollHeight) then FVertScrollHeight := 0;

  // TimeZone
  L := WorkLeft;
  T := BarTop;
  W := WorkWidth - FVertScrollWidth;
  H := TimeZoneProperty.Height;
  TimeZone.SetBounds(L, T, W, H);

  // TimecodeBar
  L := BarLeft;
  T := BarTop;
  W := BarWidth;
  H := TimeZoneProperty.Height;
  TimecodeBar.SetBounds(L, T, W, H);

//  // HorzScrollBar
//  L := WorkLeft;
//  W := WorkWidth - FVertScrollWidth;
//
//{  if (ScrollType = ssMetro) and (FHorzScrollControl <> nil) then
//  begin
//    T := WorkTop + WorkHeight - FHorzScrollControl.Height;
//    H := FHorzScrollControl.Height;
//    HorzScrollControl.SetBounds(L, T, W, H);
//  end
//  else }
//  begin
//    T := WorkTop + WorkHeight - FHorzScrollHeight - 2;
//    H := FHorzScrollHeight + 2;
//    HorzScrollBar.SetBounds(L, T, W, H);
//  end;
//
  // ControlBar
  L := BarLeft;
  T := BarTop + BarHeight - ControlBarHeight - 2;// FHorzScrollHeight - 2;
  W := BarWidth;
  H := ControlBarHeight + 1;//2;
  ControlBar.SetBounds(L, T, W, H);

  // WorkArea
  SumHeightRate := 0;

  if (VideoGroupProperty.Visible) then
    SumHeightRate := SumHeightRate + VideoGroupProperty.HeightRate;

  if (DataGroupProperty.Visible) then
    SumHeightRate := SumHeightRate + DataGroupProperty.HeightRate;

  if (AudioGroupProperty.Visible) then
    SumHeightRate := SumHeightRate + AudioGroupProperty.HeightRate;

  // VideoGroup
  if (VideoGroupProperty.Visible) then
  begin
    L := WorkLeft;
    T := TimeZoneProperty.Height + 1;
    W := WorkWidth;
    if (DataGroupProperty.Visible) or (AudioGroupProperty.Visible) then
      H := Trunc((WorkHeight - FHorzScrollHeight) * (VideoGroupProperty.HeightRate / SumHeightRate))
    else
      H := WorkHeight - FHorzScrollHeight;

    VideoGroup.SetBounds(L, T, W, H);

    // VideoGroupBar
    L := BarLeft;
    W := BarWidth;
    VideoGroupBar.SetBounds(L, T, W, H);
  end
  else
  begin
    VideoGroup.SetBounds(0, 0, 0, 0);
    VideoGroupBar.SetBounds(0, 0, 0, 0);
  end;

  // DataGroup
  if (DataGroupProperty.Visible) then
  begin
    L := WorkLeft;
    if (VideoGroupProperty.Visible) then
      T := VideoGroup.Top + VideoGroup.Height + GROUP_VERTSPLIT_SIZE
    else
      T := TimeZoneProperty.Height + 1;
    W := WorkWidth;

    if (AudioGroupProperty.Visible) then
      H := Trunc((WorkHeight - FHorzScrollHeight - GROUP_VERTSPLIT_SIZE) * (DataGroupProperty.HeightRate / SumHeightRate))
    else if (VideoGroupProperty.Visible) then
      H := WorkHeight - FHorzScrollHeight - GROUP_VERTSPLIT_SIZE - VideoGroup.Height
    else
      H := WorkHeight - FHorzScrollHeight;

    DataGroup.SetBounds(L, T, W, H);

    // DataGroupBar
    L := BarLeft;
    W := BarWidth;
    DataGroupBar.SetBounds(L, T, W, H);
  end
  else
  begin
    DataGroup.SetBounds(0, 0, 0, 0);
    DataGroupBar.SetBounds(0, 0, 0, 0);
  end;

  // AudioGroup
  if (AudioGroupProperty.Visible) then
  begin
    L := WorkLeft;
    H := WorkHeight - FHorzScrollHeight;
    if (DataGroupProperty.Visible) then
    begin
      T := DataGroup.Top + DataGroup.Height + GROUP_VERTSPLIT_SIZE;
    end
    else if (VideoGroupProperty.Visible) then
    begin
      T := VideoGroup.Top + VideoGroup.Height + GROUP_VERTSPLIT_SIZE;
    end
    else
    begin
      T := TimeZoneProperty.Height + 1;
    end;
    W := WorkWidth;

    H := WorkHeight - FHorzScrollHeight;
    if (VideoGroupProperty.Visible) then
      H := H - GROUP_VERTSPLIT_SIZE - VideoGroup.Height;
    if (DataGroupProperty.Visible) then
      H := H - GROUP_VERTSPLIT_SIZE - DataGroup.Height;

    AudioGroup.SetBounds(L, T, W, H);

    // AudioGroupBar
    L := BarLeft;
    W := BarWidth;
    AudioGroupBar.SetBounds(L, T, W, H);
  end
  else
  begin
    AudioGroup.SetBounds(0, 0, 0, 0);
    AudioGroupBar.SetBounds(0, 0, 0, 0);
  end;

  L := WorkLeft;
  T := TimeZoneProperty.Height + 1;
  W := WorkWidth - FVertScrollWidth;
  H := WorkHeight - FHorzScrollHeight;// - 3;
  DragControl.SetBounds(L, T, W, H);

  L := RailControl.Left;
  T := BarTop;//TimeZoneProperty.Height + 1;
  W := TimeZoneProperty.RailImage.Width;
//  if (TimeZoneProperty.RailImage.Width > 0) then ShowMessage('1');
//  if (TimeZoneProperty.FRailImage.Graphic <> nil) then ShowMessage('1');


  H := BarHeight - FHorzScrollHeight + 1;
  RailControl.SetBounds(L, T, W, H);

  FNowhereTopRect       := TimeZone.DisplayRect;
  FNowhereTopRect.Left  := CompositionBarProperty.Width + TimeZone.Width + 1;
  FNowhereTopRect.Right := ClientWidth;

  if (ScrollType = ssMetro) and (HorzScrollControl <> nil) then
  begin
    FNowhereBottomRect := HorzScrollControl.DisplayRect;
    FNowhereBottomRect.Left  := CompositionBarProperty.Width + HorzScrollControl.Width + 1;
  end
  else
  begin
    FNowhereBottomRect := HorzScrollBar.DisplayRect;
    FNowhereBottomRect.Left  := CompositionBarProperty.Width + HorzScrollBar.Width + 1;
  end;

  FNowhereBottomRect.Right := ClientWidth;

  if (AudioGroupProperty.Visible) then
  begin
    if (DataGroupProperty.Visible) then
    begin
      FAudioGroupBarVertSplitRect := Rect(0, DataGroup.Top + DataGroup.Height, CompositionBarProperty.Width, AudioGroup.Top);
      FAudioGroupVertSplitRect    := Rect(CompositionBarProperty.Width + 1, DataGroup.Top + DataGroup.Height, ClientWidth, AudioGroup.Top);
    end
    else if (VideoGroupProperty.Visible) then
    begin
      FAudioGroupBarVertSplitRect := Rect(0, VideoGroup.Top + VideoGroup.Height, CompositionBarProperty.Width, AudioGroup.Top);
      FAudioGroupVertSplitRect    := Rect(CompositionBarProperty.Width + 1, VideoGroup.Top + VideoGroup.Height, ClientWidth, AudioGroup.Top);
    end
    else
    begin
      FAudioGroupBarVertSplitRect := Rect(0, 0, 0, 0);
      FAudioGroupVertSplitRect    := Rect(0, 0, 0, 0);
    end;
  end
  else
  begin
    FAudioGroupBarVertSplitRect := Rect(0, 0, 0, 0);
    FAudioGroupVertSplitRect    := Rect(0, 0, 0, 0);
  end;

  if (DataGroupProperty.Visible) then
  begin
    if (VideoGroupProperty.Visible) then
    begin
      FDataGroupBarVertSplitRect := Rect(0, VideoGroup.Top + VideoGroup.Height, CompositionBarProperty.Width, DataGroup.Top);
      FDataGroupVertSplitRect    := Rect(CompositionBarProperty.Width + 1, VideoGroup.Top + VideoGroup.Height, ClientWidth, DataGroup.Top);
    end
    else
    begin
      FDataGroupBarVertSplitRect := Rect(0, 0, 0, 0);
      FDataGroupVertSplitRect    := Rect(0, 0, 0, 0);
    end;
  end
  else
  begin
    FDataGroupBarVertSplitRect := Rect(0, 0, 0, 0);
    FDataGroupVertSplitRect    := Rect(0, 0, 0, 0);
  end;

  FCompHorzSplitRect  := Rect(CompositionBarProperty.Width - 3, TimeZoneProperty.Height, CompositionBarProperty.Width + 1, ClientHeight - FHorzScrollHeight);

  UpdateScrollControl;

  UpdateScrollRange;

  if (Msg.SizeType = SIZE_MAXIMIZED) or
     (Msg.SizeType = SIZE_RESTORED) then
  begin
    if (ScrollType = ssMetro) then
    begin
      if (VideoVertScroll <> nil)  then
      begin
        VideoVertScroll.Group.AdjustComposition;
        VideoVertScroll.Group.FGroupBar.AdjustComposition;
      end;
      if (AudioVertScroll <> nil)  then
      begin
        AudioVertScroll.Group.AdjustComposition;
        AudioVertScroll.Group.FGroupBar.AdjustComposition;
      end;
    end
    else
    begin
      VideoGroup.Perform(WM_VSCROLL, MakeWParam(SB_THUMBPOSITION, VideoGroup.FVertScrollPosition), 0);
      AudioGroup.Perform(WM_VSCROLL, MakeWParam(SB_THUMBPOSITION, AudioGroup.FVertScrollPosition), 0);
      DataGroup.Perform(WM_VSCROLL, MakeWParam(SB_THUMBPOSITION, DataGroup.FVertScrollPosition), 0);
    end;
  end;

  DrawRail;

  if Assigned(FOnSizeChangedEvent) then FOnSizeChangedEvent(Self);
end;

procedure TWMTimeLine.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  R: TRect;
begin
//  inherited;
  Message.Result := 1;
exit;
{Canvas.Brush.Color := $003E3E3E;//$0097A3A5;
  R := ClientRect;
  R.Right  := R.Right - FVertScrollWidth;
  R.Bottom := R.Bottom - FHorzScrollHeight;
    FrameRect(Message.DC, R, Canvas.Brush.Handle);}

    R := ClientRect;
    R.Left := R.Left + 1;
    R.Right := R.Right - 1;
    R.Top := FVideoGroup.Top + FVideoGroup.Height - 1;
    R.Bottom := FAudioGroup.Top;
    FillRect(Message.DC, R, Canvas.Brush.Handle);

    R := ClientRect;
    R.Bottom := FTimeZoneProperty.Height;
    R.Left := CompositionBarProperty.Width + FTimeZone.Width + 1;
    FillRect(Message.DC, R, Canvas.Brush.Handle);

    R := ClientRect;
    R.Top := FAudioGroup.Top + FAudioGroup.Height - 1;
    R.Left := CompositionBarProperty.Width + FTimeZone.Width + 1;
    FillRect(Message.DC, R, Canvas.Brush.Handle);

{    R := ClientRect;
    R.Top := R.Bottom - FHorzScrollHeight;
    R.Left := FTimeZone.Width;

    FillRect(Message.DC, R, Canvas.Brush.Handle); }

//    Message.Result := 0;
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
  FDragReCreateImage := True;
  FDragAccept := True;
//  if ((Source as TDragControlObject).Control <> Self) and (FDragImage = nil) then
  begin
//    ShowMessage(TWinControl((Source as TDragControlObject).Control).Name);
//    ShowMessage(TWinControl(Target).Name);
//  DrawRailPrev;
//            if FDragImage <> nil then FDragImage.ShowDragImage;
//  DrawRailPrev;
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
          FDragAccept := False;
//          if FDragImage <> nil then
          begin
//            with ScreenToClient(Pos) do
//              if Pos.X <= 0 then
            if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
            begin
              DrawDragLinePrev;
//              FDragHotSpotX := 0;
              FDragSaveHotSpotX := 0;
            end;

  DrawRailPrev;
            if FDragImage <> nil then FDragImage.HideDragImage;
//          Target
//          ShowMessage(Target.GetName);
//  if ((Source as TDragControlObject).Control <> Self) and (FDragImage <> nil) then
  begin
//    ShowMessage(TWinControl((Source as TDragControlObject).Control).Name);
//    ShowMessage(TWinControl(Target).Name);
          with ScreenToClient(Pos) do
            DoDragLeave(Source, X, Y);
  end;
  DrawRailNExt;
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
//  if (TimeZoneProperty.Snap) and (FDragHotSpotX <> 0) then
//    DrawDragLineNext;
end;

procedure TWMTimeLine.Paint;
var
  L, T, W, H: Integer;
  R: TRect;
  P: TPoint;
begin
//    GetParentForm(Self).Caption := Format('%d, %d, %d, %d', [Canvas.ClipRect.Left, Canvas.ClipRect.Top, Canvas.ClipRect.Right, Canvas.ClipRect.Bottom]);
  inherited;

  R := ClientRect;
  Canvas.Brush.Color := TimeZoneProperty.MarkLineColor;//$003E3E3E;//$00797979;
  Canvas.FrameRect(R);
//  Canvas.FillRect(R);

  // Fill timezone right
  R := ClientRect;
  InflateRect(R, -1, -1);
  R.Bottom := TimeZoneProperty.Height + 1;
  R.Left := CompositionBarProperty.Width + TimeZone.Width + 1;
  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  // fill horzscroll right
  R := ClientRect;
  InflateRect(R, -1, -1);
  if (ScrollType = ssMetro) and (HorzScrollControl <> nil) then
  begin
    R.Top := HorzScrollControl.Top;// + 2;
    R.Left := HorzScrollControl.DisplayRect.Right;
  end
  else
  begin
    R.Top := HorzScrollBar.Top;// + 2;
    R.Left := HorzScrollBar.DisplayRect.Right;
  end;
  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  // Audio Group Division
  if ((VideoGroupProperty.Visible) or (DataGroupProperty.Visible)) and
     (AudioGroupProperty.Visible) then
  begin
    R := ClientRect;
    R.Left := R.Left + 1;
    R.Right := R.Right - 1;

    if (DataGroupProperty.Visible) then
      R.Top := DataGroup.Top + DataGroup.Height
    else if (VideoGroupProperty.Visible) then
      R.Top := VideoGroup.Top + VideoGroup.Height;

    R.Bottom := AudioGroup.Top;
    Canvas.Brush.Color := Color;
    Canvas.FillRect(R);
  end;

  // Data Group Division
  if (VideoGroupProperty.Visible) and
     (DataGroupProperty.Visible) then
  begin
    R := ClientRect;
    R.Left := R.Left + 1;
    R.Right := R.Right - 1;
    R.Top := VideoGroup.Top + VideoGroup.Height;
    R.Bottom := DataGroup.Top;
    Canvas.Brush.Color := Color;
    Canvas.FillRect(R);
  end;

  if (not VideoGroupProperty.Visible) and
     (not AudioGroupProperty.Visible) and
     (not DataGroupProperty.Visible) then
  begin
    R := ClientRect;
    R.Left   := 1;
    R.Right  := CompositionBarProperty.Width + 1;
    R.Top    := TimeZoneProperty.Height + 1;

    if (ScrollType = ssMetro) and (HorzScrollControl <> nil) then
      R.Bottom := HorzScrollControl.Top + 1
    else
      R.Bottom := HorzScrollBar.Top + 1;

    Canvas.Brush.Color := CompositionBarProperty.Color;
    Canvas.FillRect(R);

    R := ClientRect;
    R.Left   := CompositionBarProperty.Width + 1;
    R.Right  := R.Right - 1;
    R.Top    := TimeZoneProperty.Height + 1;

    if (ScrollType = ssMetro) and (HorzScrollControl <> nil) then
      R.Bottom := HorzScrollControl.Top + 2
    else
      R.Bottom := HorzScrollBar.Top + 2;

    Canvas.Brush.Color := Color;
    Canvas.FillRect(R);
  end;


//    GetParentForm(Self).Caption := Format('%d, %d, %d, %d', [Canvas.ClipRect.Left, Canvas.ClipRect.Top, Canvas.ClipRect.Right, Canvas.ClipRect.Bottom]);
{  if (DragSelecting) then
  begin
    R := Canvas.ClipRect;
    GetParentForm(Self).Caption := Format('%d, %d, %d, %d : %d, %d, %d, %d', [Canvas.ClipRect.Left, Canvas.ClipRect.Top, Canvas.ClipRect.Right, Canvas.ClipRect.Bottom,
                                                                              DragSelectRect.Left, DragSelectRect.Top, DragSelectRect.Right, DragSelectRect.Bottom]);
//    if True then

  end; }
end;

procedure TWMTimeLine.ClearTrackGap;
var
  I: Integer;
  Comp: TComposition;
begin
  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    Comp := VideoCompositions[I];
    if (Comp.GapInPoint <> 0) or (Comp.GapOutPoint <> 0) then
    begin
      Comp.GapInPoint := 0;
      Comp.GapOutPoint := 0;
      Comp.DrawCanvasBitmap;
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
      Comp.DrawCanvasBitmap;
      Comp.Repaint;
    end;
  end;

  for I := 0 to DataCompositionList.Count - 1 do
  begin
    Comp := DataCompositions[I];
    if (Comp.GapInPoint <> 0) or (Comp.GapOutPoint <> 0) then
    begin
      Comp.GapInPoint := 0;
      Comp.GapOutPoint := 0;
      Comp.DrawCanvasBitmap;
      Comp.Repaint;
    end;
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
      GapInPoint   := TimeZoneProperty.FrameStart;
      GapOutPoint  := TimeZoneProperty.FrameStart + TimeZoneProperty.FrameCount;
      for I := 0 to Comp.Tracks.Count - 1 do
      begin
        Track := Comp.Tracks[I];
        if (F > Track.OutPoint) and (GapInPoint < Track.OutPoint) then GapInPoint := Track.OutPoint;
        if (F < Track.InPoint) and (GapOutPoint > Track.InPoint) then GapOutPoint := Track.InPoint;
      end;

      if (GapOutPoint = (TimeZoneProperty.FrameStart + TimeZoneProperty.FrameCount)) then GapOutPoint := TimeZoneProperty.FrameStart;

      if (Comp.GapInPoint <> GapInPoint) or (Comp.GapOutPoint <> GapOutPoint) then
      begin
        ClearTrackGap;

        Comp.GapInPoint   := GapInPoint;
        Comp.GapOutPoint  := GapOutPoint;
        Comp.DrawCanvasBitmap;
        Comp.Repaint;
      end
      else
      begin
        ClearTrackGap;

        Comp.DrawCanvasBitmap;
        Comp.Repaint;
      end;
    end;
  end
  else
  begin
    HitTests := GetHitTestInfoAt(X, Y);
    if (htVideoBlank in HitTests) or (htAudioBlank in HitTests) or (htDataBlank in HitTests) or
       (htVideoComp in HitTests) or (htAudioComp in HitTests) or (htDataComp in HitTests) then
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

//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseDown');
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseDown');
  HitTests := GetHitTestInfoAt(X, Y);
  if Button = mbLeft then
  begin
    FLeftClickPoint := Point(X, Y);
    FLeftClicked := True;
    SetFocus;

    if (htAudioGroupBarVertSplit in HitTests) and (FAudioGroupBarVertSplitEnabled) then
    begin
      FAudioGroupBarVertSplitInnered := True;
      FSplitYPos := FAudioGroupBarVertSplitRect.Top;
      DrawVertSplit;
    end
    else if (htAudioGroupVertSplit in HitTests) and (FAudioGroupBarVertSplitEnabled) then
    begin
      FAudioGroupVertSplitInnered := True;
      FSplitYPos := FAudioGroupVertSplitRect.Top;
      DrawVertSplit;
    end
    else if (htDataGroupBarVertSplit in HitTests) and (FDataGroupBarVertSplitEnabled) then
    begin
      FDataGroupBarVertSplitInnered := True;
      FSplitYPos := FDataGroupBarVertSplitRect.Top;
      DrawVertSplit;
    end
    else if (htDataGroupVertSplit in HitTests) and (FDataGroupVertSplitEnabled) then
    begin
      FDataGroupVertSplitInnered := True;
      FSplitYPos := FDataGroupVertSplitRect.Top;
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
//           (PtInRect(VideoCompositionBars[I].OrgDisplayRect, Point(X, Y))) and
           (InRange(X, VideoCompositionBars[I].OrgDisplayRect.Left, VideoCompositionBars[I].OrgDisplayRect.Right)) and
           (InRange(Y, VideoCompositionBars[I].OrgDisplayRect.Top - 3, VideoCompositionBars[I].OrgDisplayRect.Top + 3)) then
        begin
          FCompVertSplitBar := VideoCompositionBars[I];
          break;
        end;

      if FCompVertSplitBar <> nil then
      begin
        FCompVertSplitInnered := True;
        FSplitYPos := FCompVertSplitBar.OrgDisplayRect.Top;
        FNewCompHeight := FCompVertSplitBar.Height;
        DrawVertSplit;
      end;
    end
    else if (htAudioCompSplit in HitTests) and (FAudioCompVertSplitEnabled) then
    begin
      for I := 0 to AudioCompositionList.Count - 1 do
        if (AudioCompositionBars[I] <> nil) and
           (AudioCompositionBars[I].CompositionStyle = csExpand) and
//           (PtInRect(AudioCompositionBars[I].OrgDisplayRect, Point(X, Y))) and
           (InRange(X, AudioCompositionBars[I].OrgDisplayRect.Left, AudioCompositionBars[I].OrgDisplayRect.Right)) and
           (InRange(Y, AudioCompositionBars[I].OrgDisplayRect.Bottom - 3, AudioCompositionBars[I].OrgDisplayRect.Bottom + 3)) then
        begin
          FCompVertSplitBar := AudioCompositionBars[I];
          break;
        end;

      if FCompVertSplitBar <> nil then
      begin
        FCompVertSplitInnered := True;
        FSplitYPos := FCompVertSplitBar.OrgDisplayRect.Bottom - 4;
        FNewCompHeight := FCompVertSplitBar.Height;
        DrawVertSplit;
      end;
    end
    else if (htDataCompSplit in HitTests) and (FDataCompVertSplitEnabled) then
    begin
      for I := 0 to DataCompositionList.Count - 1 do
        if (DataCompositionBars[I] <> nil) and
           (DataCompositionBars[I].CompositionStyle = csExpand) and
//           (PtInRect(DataCompositionBars[I].OrgDisplayRect, Point(X, Y))) and
           (InRange(X, DataCompositionBars[I].OrgDisplayRect.Left, DataCompositionBars[I].OrgDisplayRect.Right)) and
           (InRange(Y, DataCompositionBars[I].OrgDisplayRect.Bottom - 3, DataCompositionBars[I].OrgDisplayRect.Bottom + 3)) then
        begin
          FCompVertSplitBar := DataCompositionBars[I];
          break;
        end;

      if FCompVertSplitBar <> nil then
      begin
        FCompVertSplitInnered := True;
        FSplitYPos := FCompVertSplitBar.OrgDisplayRect.Bottom - 4;
        FNewCompHeight := FCompVertSplitBar.Height;
        DrawVertSplit;
      end;
    end
    else if ((htRailLine in HitTests) or (htRail in HitTests)) and
            not (htTrackHeadSizing in HitTests) and not (htTrackTailSizing in HitTests) and
            not (htTransitionHeadSizing in HitTests) and not (htTransitionTailSizing in HitTests) then
    begin
      FRailInnered := True;
      RailControl.FSplitSaveFrameNumber := FrameNumber;

      FDragTargetPoint := Point(X, Y);
      FDragHotSpotX := 0;

      DrawLinePrev;
    end
    else if (htVideoBlank in HitTests) or
            (htVideoComp in HitTests) or
            (htAudioBlank in HitTests) or
            (htAudioComp in HitTests) or
            (htDataBlank in HitTests) or
            (htDataComp in HitTests) then
    begin
      FDragTrackPossible := False;
      if (htTransitionHeadSizing in HitTests) or (htTransitionTailSizing in HitTests) then
      begin
        FTrimTransitionPossible := True;
      end
      else if (TrackTrimEnabled) and
              ((htTrackHeadSizing in HitTests) or (htTrackTailSizing in HitTests)) then
      begin
        FTrimTrackPossible := True;

        if (htTrackHeadSizing in HitTests) then
          FTrimTrackType := ttHead
        else
          FTrimTrackType := ttTail;

        for I := 0 to 5 do
        begin
          if FTrimTrackType = ttHead then FTrimTrack := GetTrackAt(X + I, Y)
          else FTrimTrack := GetTrackAt(X - I - 1, Y);
          if FTrimTrack <> nil then break;
        end;

        if (FTrimTrack <> nil) then
        begin
          if not (FTrimTrack.Selected) then
          begin
            TrackSeletedAll(False);
            TransitionSeletedAll(False);

            FTrimTrack.Selected := True;
          end;
        end;
        exit;
      end
      else
      begin
//          FDragTrackPossible := True;
        FTrimTrackPossible := False;
        FTrimTransitionPossible := False;
      end;

      // Transition select checking;
      if (htTransitionHead in HitTests) or (htTransitionTail in HitTests) then
      begin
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
          FDragTrackPossible := False;
          exit;
        end;
      end;

      // Track select checking
      if (TrackSelectEnabled) then
      begin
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
          FDragTrackPossible := True;
          FDragSelectPossible := False;
  //          BeginDrag(False);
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
  NewLineXPos, F: Integer;
  NewSize, Split: Integer;
  SplitPos: Integer;
  P: TPoint;
  I, J, V: Integer;
  R, T: TRect;
  Comp: TComposition;
  Track: TTrack;
  HitTests: THitTests;
  NewSelectedTrack: TTrack;
  HitTestStr: String;
  MouseMoved: Boolean;

  procedure DoSplitterMoveRight(X, Y: Integer; ATrack: TTrack);
  var
    R: TRect;
  begin
    R := ATrack.DisplayRect;

    if Inrange(X, R.Left - SnapSize, R.Left - 1) then
    begin
      FDragHotSpotX := R.Left;
    end
    else if Inrange(X, R.Right - SnapSize, R.Right - 1) then
    begin
      FDragHotSpotX := R.Right;
    end
    else if (ATrack.TransitionHead <> nil) and Inrange(X, ATrack.TransitionHead.DisplayRect.Left - SnapSize, ATrack.TransitionHead.DisplayRect.Left - 1) then
    begin
      R := ATrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Left;
    end
    else if (ATrack.TransitionTail <> nil) and Inrange(X, ATrack.TransitionTail.DisplayRect.Left - SnapSize, ATrack.TransitionTail.DisplayRect.Left - 1) then
    begin
      R := ATrack.TransitionTail.DisplayRect;
      FDragHotSpotX := R.Left;
    end
    else if (ATrack.TransitionHead <> nil) and Inrange(X, ATrack.TransitionHead.DisplayRect.Right - SnapSize, ATrack.TransitionHead.DisplayRect.Right - 1) then
    begin
      R := ATrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right;
    end
    else if (ATrack.TransitionTail <> nil) and Inrange(X, ATrack.TransitionTail.DisplayRect.Right - SnapSize, ATrack.TransitionTail.DisplayRect.Right - 1) then
    begin
      R := ATrack.TransitionTail.DisplayRect;
      FDragHotSpotX := R.Right;
    end;
  end;

  procedure DoSplitterMoveLeft(X, Y: Integer; ATrack: TTrack);
  var
    R: TRect;
  begin
    R := ATrack.DisplayRect;

    if Inrange(X, R.Left + 1, R.Left + SnapSize) then
    begin
      FDragHotSpotX := R.Left;
    end
    else if Inrange(X, R.Right + 1, R.Right + SnapSize) then
    begin
      FDragHotSpotX := R.Right;
    end
    else if (ATrack.TransitionHead <> nil) and Inrange(X, ATrack.TransitionHead.DisplayRect.Right + 1, ATrack.TransitionHead.DisplayRect.Right + SnapSize) then
    begin
      R := ATrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right;
    end
    else if (ATrack.TransitionTail <> nil) and Inrange(X, ATrack.TransitionTail.DisplayRect.Left + 1, ATrack.TransitionTail.DisplayRect.Left + SnapSize) then
    begin
      R := ATrack.TransitionTail.DisplayRect;
      FDragHotSpotX := R.Left;
    end
    else if (ATrack.TransitionHead <> nil) and Inrange(X, ATrack.TransitionHead.DisplayRect.Right + 1, ATrack.TransitionHead.DisplayRect.Right + SnapSize) then
    begin
      R := ATrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right;
    end
    else if (ATrack.TransitionTail <> nil) and Inrange(X, ATrack.TransitionTail.DisplayRect.Left + 1, ATrack.TransitionTail.DisplayRect.Left + SnapSize) then
    begin
      R := ATrack.TransitionTail.DisplayRect;
      FDragHotSpotX := R.Left;
    end;
  end;

begin
  inherited MouseMove(Shift, X, Y);
  MouseMoved := (FLeftClickPoint.X <> X) or (FLeftClickPoint.Y <> Y);


//  if not MouseMoved then exit;


  HitTests := GetHitTestInfoAt(X, Y);

  if (FTrackHintThread.HintPoint.X <> X) or (FTrackHintThread.HintPoint.Y <> Y) then
  begin
    if (FTrackHintThread.ShowingHint) then
    begin
      FTrackHintThread.HideHint;
//      FTimeLineHint.Description := '';
    end;
    FTrackHintThread.SetHintPostion(Point(X, Y));
  end;



{  if htVideoBlank in HitTests then HitTestStr := HitTestStr + 'VideoBlank' + ' : ';
  if htAudioBlank in HitTests then HitTestStr := HitTestStr + 'AudioBlank' + ' : ';
  if htDataBlank in HitTests then HitTestStr := HitTestStr + 'DataBlank' + ' : ';
  if htVideoComp in HitTests then HitTestStr := HitTestStr + 'VideoComp' + ' : ';
  if htAudioComp in HitTests then HitTestStr := HitTestStr + 'AudioComp' + ' : ';
  if htDataComp in HitTests then HitTestStr := HitTestStr + 'DataComp' + ' : ';
  if htVideoScroll in HitTests then HitTestStr := HitTestStr + 'VideoScroll' + ' : ';
  if htAudioScroll in HitTests then HitTestStr := HitTestStr + 'AudioScroll' + ' : ';
  if htDataScroll in HitTests then HitTestStr := HitTestStr + 'DataScroll' + ' : ';
  if htVideoBarBlank in HitTests then HitTestStr := HitTestStr + 'VideoBarBlank' + ' : ';
  if htAudioBarBlank in HitTests then HitTestStr := HitTestStr + 'AudioBarBlank' + ' : ';
  if htDataBarBlank in HitTests then HitTestStr := HitTestStr + 'DataBarBlank' + ' : ';
  if htVideoCompBar in HitTests then HitTestStr := HitTestStr + 'VideoCompBar' + ' : ';
  if htAudioCompBar in HitTests then HitTestStr := HitTestStr + 'AudioCompBar' + ' : ';
  if htDataCompBar in HitTests then HitTestStr := HitTestStr + 'DataCompBar' + ' : ';
  if htAudioGroupBarVertSplit in HitTests then HitTestStr := HitTestStr + 'AudioGroupBarVertSplit' + ' : ';
  if htAudioGroupVertSplit in HitTests then HitTestStr := HitTestStr + 'AudioGroupVertSplit' + ' : ';
  if htDataGroupBarVertSplit in HitTests then HitTestStr := HitTestStr + 'DataGroupBarVertSplit' + ' : ';
  if htDataGroupVertSplit in HitTests then HitTestStr := HitTestStr + 'DataGroupVertSplit' + ' : ';
  if htVideoCompSplit in HitTests then HitTestStr := HitTestStr + 'VideoCompSplit' + ' : ';
  if htAudioCompSplit in HitTests then HitTestStr := HitTestStr + 'AudioCompSplit' + ' : ';
  if htDataCompSplit in HitTests then HitTestStr := HitTestStr + 'DataCompSplit' + ' : ';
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
  if htTrackHeadSizing in HitTests then HitTestStr := HitTestStr + 'TrackHeadSizing' + ' : ';
  if htTrackTailSizing in HitTests then HitTestStr := HitTestStr + 'TrackTailSizing' + ' : ';
  if htTransitionHead in HitTests then HitTestStr := HitTestStr + 'TransitionHead' + ' : ';
  if htTransitionHeadSizing in HitTests then HitTestStr := HitTestStr + 'TransitionHeadSizing' + ' : ';
  if htTransitionTail in HitTests then HitTestStr := HitTestStr + 'TransitionTail' + ' : ';
  if htTransitionTailSizing in HitTests then HitTestStr := HitTestStr + 'TransitionTailSizing' + ' : ';

  GetParentForm(Self).Caption := HitTestStr; }
//  OutputDebugString(PChar(HitTestStr));
//  GetParentForm(Self).Caption := HitTestValues[H];
//GetParentForm(Self).Caption := IntToStr(X) + ': ' + IntToStr(Y);
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseMove');
//  GetParentForm(Self).Caption := IntToStr(GetFrameNumberFromXPos(X));
//  if csLoading in ComponentState then exit;

{Inc(FCnt);
GetParentForm(Self).Caption := IntToStr(FCnt); }

  FClickMoved := (ssLeft in Shift);

  if (ssLeft in Shift) and (FFrameSelectEnabled) and (FRailInnered) and (not FViewSplitter) then
  begin
    F := GetFrameNumberFromXPos(X);

    if (TimeZoneProperty.Snap) and (FLeftClickPoint.X <> X) or (FLeftClickPoint.Y <> Y) then
    begin
{      if (X > FDragTargetPoint.X) then
      begin
        FDragHotSpotX := 0;
        for I := 0 to VideoGroupProperty.Count - 1 do
        begin
          Comp := VideoCompositions[I];
          for J := 0 to Comp.Tracks.Count - 1 do
          begin
            DoSplitterMoveRight(X, Y, Comp.Tracks[J]);
            if (FDragHotSpotX <> 0) then break;
          end;
          if (FDragHotSpotX <> 0) then break;
        end;

        if (FDragHotSpotX = 0) then
        begin
          for I := 0 to AudioGroupProperty.Count - 1 do
          begin
            Comp := AudioCompositions[I];
            for J := 0 to Comp.Tracks.Count - 1 do
            begin
              DoSplitterMoveRight(X, Y, Comp.Tracks[J]);
              if (FDragHotSpotX <> 0) then break;
            end;
            if (FDragHotSpotX <> 0) then break;
          end;
        end;

        if (FDragHotSpotX = 0) then
        begin
          for I := 0 to DataGroupProperty.Count - 1 do
          begin
            Comp := DataCompositions[I];
            for J := 0 to Comp.Tracks.Count - 1 do
            begin
              DoSplitterMoveRight(X, Y, Comp.Tracks[J]);
              if (FDragHotSpotX <> 0) then break;
            end;
            if (FDragHotSpotX <> 0) then break;
          end;
        end;
      end
      else if (X < FDragTargetPoint.X) then
      begin
        FDragHotSpotX := 0;
        for I := 0 to VideoGroupProperty.Count - 1 do
        begin
          Comp := VideoCompositions[I];
          for J := 0 to Comp.Tracks.Count - 1 do
          begin
            DoSplitterMoveLeft(X, Y, Comp.Tracks[J]);
            if (FDragHotSpotX <> 0) then break;
          end;
          if (FDragHotSpotX <> 0) then break;
        end;

        if (FDragHotSpotX = 0) then
        begin
          for I := 0 to AudioGroupProperty.Count - 1 do
          begin
            Comp := AudioCompositions[I];
            for J := 0 to Comp.Tracks.Count - 1 do
            begin
              DoSplitterMoveLeft(X, Y, Comp.Tracks[J]);
              if (FDragHotSpotX <> 0) then break;
            end;
            if (FDragHotSpotX <> 0) then break;
          end;
        end;

        if (FDragHotSpotX = 0) then
        begin
          for I := 0 to DataGroupProperty.Count - 1 do
          begin
            Comp := DataCompositions[I];
            for J := 0 to Comp.Tracks.Count - 1 do
            begin
              DoSplitterMoveLeft(X, Y, Comp.Tracks[J]);
              if (FDragHotSpotX <> 0) then break;
            end;
            if (FDragHotSpotX <> 0) then break;
          end;
        end;
      end;

      if (FDragHotSpotX <> 0) then
      begin
        F := GetFrameNumberFromXPos(FDragHotSpotX);
      end;  }

      FDragTargetPoint := Point(X, Y);
    end;

    if (F < ViewMinFrameNumber) then F := ViewMinFrameNumber
    else if (F > ViewMaxFrameNumber) then F := ViewMaxFrameNumber;

    if (FrameNumber <> F) then
    begin
      FrameNumber := F;
      TimecodeBar.FrameNumber := FFrameNumber;

      DrawRail;

      if Assigned(FOnFrameNumberSelectedEvent) then FOnFrameNumberSelectedEvent(Self, FrameNumber);
    end;
  end
  else if (ssLeft in Shift) and ((FAudioGroupBarVertSplitInnered) or (FDataGroupBarVertSplitInnered)) then
  begin
    DrawVertSplit;
    CalcGroupVertSplitSize(Y);
//    FSplitYPos := Y;
    DrawVertSplit;
//    Screen.Cursor := crVSplit
  end
  else if (ssLeft in Shift) and ((FAudioGroupVertSplitInnered) or (FDataGroupVertSplitInnered)) then
  begin
    DrawVertSplit;
    CalcGroupVertSplitSize(Y);
//    FSplitYPos := Y;
    DrawVertSplit;
//    Screen.Cursor := crVSplit
  end
  else if (ssLeft in Shift) and (FCompHorzSplitInnered) then
  begin
    DrawHorzSplit;
    CalcCompHorzSplitSize(X);
//    FSplitYPos := Y;
    DrawHorzSplit;
//    Screen.Cursor := crHSplit
  end
  else if (ssLeft in Shift) and (FCompVertSplitInnered) then
  begin
    DrawVertSplit;
    CalcCompVertSplitSize(Y);
//    FSplitYPos := Y;
    DrawVertSplit;
//    Screen.Cursor := crVSplit;
  end
  else
  begin
    if (ssLeft in Shift) then
    begin
      if FDragTracking then FDragTargetPoint := Point(X, Y)
      else if FTrimTransitionPossible then DoStartTrimTransition(X, Y)
      else if FTrimTransitioning then DoTrimTransitionOver(X, Y)
      else if FTrimTrackPossible then DoStartTrimTrack(X, Y)
      else if FTrimTracking then DoTrimTrackOver(X, Y)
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
          FDragSourceGroup := GetGroupAt(X, Y);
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
      else if FDragTrackPossible and MouseMoved then
      begin
        if (Abs(X - FLeftClickPoint.X) > DRAG_THRESHOLD) or
           (Abs(Y - FLeftClickPoint.Y) > DRAG_THRESHOLD) then
        begin
          FDragSourcePoint := FLeftClickPoint;
//          FDragTargetPoint := Point(X, Y);
          BeginDrag(True);
//        BeginDrag(True);
        end;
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
      if ((htAudioGroupBarVertSplit in HitTests) and (FAudioGroupBarVertSplitEnabled)) or
         ((htAudioGroupVertSplit in HitTests) and (FAudioGroupVertSplitEnabled)) or
         ((htDataGroupBarVertSplit in HitTests) and (FDataGroupBarVertSplitEnabled)) or
         ((htDataGroupVertSplit in HitTests) and (FDataGroupVertSplitEnabled)) or
         ((htVideoCompSplit in HitTests) and (FVideoCompVertSplitEnabled)) or
         ((htAudioCompSplit in HitTests) and (FAudioCompVertSplitEnabled)) or
         ((htDataCompSplit in HitTests) and (FDataCompVertSplitEnabled)) then
        Screen.Cursor := crVSplit
      else if (htTransitionHeadSizing in HitTests) then
        Screen.Cursor := crTrackTail
      else if (htTransitionTailSizing in HitTests) then
        Screen.Cursor := crTrackHead
      else if (TrackTrimEnabled) and (htTrackHeadSizing in HitTests) then
        Screen.Cursor := crTrackHead
      else if (TrackTrimEnabled) and (htTrackTailSizing in HitTests)  then
        Screen.Cursor := crTrackTail
      else if ((FFrameSelectEnabled) and (htRailLine in HitTests)) or
              ((htCompHorzSplit in HitTests) and (FCompHorzSplitEnabled)) then
        Screen.Cursor := crHSplit
      else Screen.Cursor := crDefault;
    end;
  end;

//  NewLineXPos := X;
//  DrawLine;
//  if FLineXPos <> NewLineXPos then
  if //(htTimeZone in HitTests) or
     (htVideoBlank in HitTests) or
     (htAudioBlank in HitTests) or
     (htDataBlank in HitTests) or
     (htVideoComp in HitTests) or
     (htAudioComp in HitTests) or
     (htDataComp in HitTests) or
     (htAudioGroupVertSplit in HitTests) or
     (htDataGroupVertSplit in HitTests) then
  begin
        if X < CompositionBarProperty.Width + 1 then
          NewLineXPos := CompositionBarProperty.Width + 1// + HorzScrollPosition
        else if X > TimeZone.ClientWidth + CompositionBarProperty.Width - 1 then
          NewLineXPos := TimeZone.ClientWidth + CompositionBarProperty.Width - 1
        else NewLineXPos := X;
    if not FRailInnered then DrawLinePrev;
    FLineXPos := NewLineXPos;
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
end;

procedure TWMTimeLine.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  HitTests: THitTests;
  NewSelectedTrack: TTrack;
  NewSelectedTransition: TTransition;
begin
  inherited MouseUp(Button, Shift, X, Y);
//  FLeftClickPoint := Point(X, Y);

  if (Button = mbLeft) and (FLeftClicked) then
  begin
    if FDragSelecting then
    begin
      DrawDragSelectRect;
      FDragSelectPossible := False;
      FDragSelecting := False;
      FDragSourceGroup := nil;
    end
    else if FRailInnered then
    begin
      DrawLineNext;
      FRailInnered := False;

      FDragHotSpotX := 0;
      FDragSaveHotSpotX := 0;
    end
    else if (FAudioGroupBarVertSplitInnered) then
    begin
      DrawVertSplit;
      FAudioGroupBarVertSplitInnered := False;

      if (Y <> FLeftClickPoint.Y) then
        CalcAudioGroupHightRate(FSplitYPos);
    end
    else if (FAudioGroupVertSplitInnered) then
    begin
      DrawVertSplit;
      FAudioGroupVertSplitInnered := False;

      if (Y <> FLeftClickPoint.Y) then
        CalcAudioGroupHightRate(FSplitYPos);
    end
    else if (FDataGroupBarVertSplitInnered) then
    begin
      DrawVertSplit;
      FDataGroupBarVertSplitInnered := False;

      if (Y <> FLeftClickPoint.Y) then
        CalcDataGroupHightRate(FSplitYPos);
    end
    else if (FDataGroupVertSplitInnered) then
    begin
      DrawVertSplit;
      FDataGroupVertSplitInnered := False;

      if (Y <> FLeftClickPoint.Y) then
        CalcDataGroupHightRate(FSplitYPos);
    end
    else if (FCompHorzSplitInnered) then
    begin
      DrawHorzSplit;
      FCompHorzSplitInnered := False;

      if (X <> FLeftClickPoint.X) then
        CompositionBarProperty.Width := FNewCompWidth;
    end
    else if (FCompVertSplitInnered) then
    begin
      DrawVertSplit;
      FCompVertSplitInnered := False;

      if (Y <> FLeftClickPoint.Y) then
        FCompVertSplitBar.Height := FNewCompHeight;

//      FCompVertSplitBar.GroupBar.AdjustComposition;
//      Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
//      ViewAreaRepaint;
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
    else if (TrackSelectEnabled) then //if SelectedTrack = nil then
    begin
      CheckingTrackGap(X, Y);
    end;

//    if Assigned(FHorzScrollThread) and not (FHorzScrollThread.Suspended) then FHorzScrollThread.Suspend;
    FLeftClicked := False;
    FClickMoved := False;
    FViewSplitter := False;

    HitTests := GetHitTestInfoAt(X, Y);
    if ((htAudioGroupBarVertSplit in HitTests) and (FAudioGroupBarVertSplitEnabled)) or
       ((htAudioGroupVertSplit in HitTests) and (FAudioGroupVertSplitEnabled)) or
       ((htDataGroupBarVertSplit in HitTests) and (FDataGroupBarVertSplitEnabled)) or
       ((htDataGroupVertSplit in HitTests) and (FDataGroupVertSplitEnabled)) or
       ((htVideoCompSplit in HitTests) and (FVideoCompVertSplitEnabled)) or
       ((htAudioCompSplit in HitTests) and (FAudioCompVertSplitEnabled)) then
      Screen.Cursor := crVSplit
    else if (htTransitionHeadSizing in HitTests) then
      Screen.Cursor := crTrackTail
    else if (htTransitionTailSizing in HitTests) then
      Screen.Cursor := crTrackHead
    else if (htTrackHeadSizing in HitTests) then
      Screen.Cursor := crTrackHead
    else if (htTrackTailSizing in HitTests)  then
      Screen.Cursor := crTrackTail
    else if ((FFrameSelectEnabled) and (htRailLine in HitTests)) or
            ((htCompHorzSplit in HitTests) and (FCompHorzSplitEnabled)) then
      Screen.Cursor := crHSplit
    else Screen.Cursor := crDefault;
  end
  else if Button = mbRight then
  begin
    HitTests := GetHitTestInfoAt(X, Y);
    if (htVideoBlank in HitTests) or
       (htVideoComp in HitTests) or
       (htAudioBlank in HitTests) or
       (htAudioComp in HitTests) or
       (htDataBlank in HitTests) or
       (htDataComp in HitTests) then
    begin
      FDragTrackPossible := False;
      if (htTrackHeadSizing in HitTests) or (htTrackTailSizing in HitTests) then
      begin
        FTrimTrackPossible := True;
        if (htTrackHeadSizing in HitTests) then
          FTrimTrackType := ttHead
        else
          FTrimTrackType := ttTail;
//          exit;
      end
      else if (htTransitionHead in HitTests) or (htTransitionTail in HitTests) then
      begin
        FTrimTransitionPossible := True;
      end
      else
      begin
//          FDragTrackPossible := True;
        FTrimTrackPossible := False;
        FTrimTransitionPossible := False;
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
        else if not (htTransitionHeadSizing in HitTests) and not (htTransitionTailSizing in HitTests) then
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
        FDragTrackPossible := False;
        exit;
      end;

      // Track select checking
      if (TrackSelectEnabled) then
      begin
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
          FDragTrackPossible := True;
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
{  if not PtInRect(ClientRect, P) then }Screen.Cursor := crDefault;

  FRailInnered := False;

  if (FDragSelecting) then DrawDragSelectRect;
  FDragSelecting := False;
  FDragSelectPossible := False;

  if (FAudioGroupBarVertSplitInnered) then
  begin
    DrawVertSplit;
    FAudioGroupBarVertSplitInnered := False;
  end;

  if (FDataGroupBarVertSplitInnered) then
  begin
    DrawVertSplit;
    FDataGroupBarVertSplitInnered := False;
  end;

  if (FAudioGroupVertSplitInnered) then
  begin
    DrawVertSplit;
    FAudioGroupVertSplitInnered := False;
  end;

  if (FDataGroupVertSplitInnered) then
  begin
    DrawVertSplit;
    FDataGroupVertSplitInnered := False;
  end;

  if (FCompHorzSplitInnered) then DrawHorzSplit;
  FCompHorzSplitInnered := False;

  if (FCompVertSplitInnered) then DrawVertSplit;
  FCompVertSplitInnered := False;
  FVideoCompVertSplitEnabled := True;
  FAudioCompVertSplitEnabled := True;
  FDataCompVertSplitEnabled := True;

//  FDragScrolled := False;
//  FDragTracking := False;
//  FDragStart := False;

  FTrimTracking := False;
  FTrimScrolled := False;

  FTrimTransitioning := False;

  FLeftClicked := False;
  FClickMoved := False;
end;

procedure TWMTimeLine.DragSelectePossibleAll(Value: Boolean);
var
  I, J, V: Integer;
  Track: TTrack;
begin
  for I := 0 to VideoGroupProperty.Count - 1 do
  begin
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      Track.FSelectPossible := Value;
    end;
  end;

  for I := 0 to AudioGroupProperty.Count - 1 do
  begin
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      Track.FSelectPossible := Value;
    end;
  end;

  for I := 0 to DataGroupProperty.Count - 1 do
  begin
    for J := 0 to DataCompositions[I].Tracks.Count - 1 do
    begin
      Track := DataCompositions[I].Tracks[J];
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

  for I := 0 to VideoGroupProperty.Count - 1 do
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

  for I := 0 to AudioGroupProperty.Count - 1 do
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

  for I := 0 to DataGroupProperty.Count - 1 do
  begin
    if DataCompositions[I].CompositionBar.TrackLock then Continue;

    for J := 0 to DataCompositions[I].Tracks.Count - 1 do
    begin
      Track := DataCompositions[I].Tracks[J];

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

    VideoCompositions[I].Tracks.BeginUpdate;
    try
      for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
      begin
        Track := VideoCompositions[I].Tracks[J];
        if (Track.LinkedTrack <> nil) and (Track.LinkedTrack.FDragSelect) {and
          { not (Track.LinkedTrack.Composition.CompositionBar.TrackLock)} then
          Track.FDragSelect := True;
        Track.Selected := Track.FDragSelect;
      end;
    finally
      VideoCompositions[I].Tracks.EndUpdate;
    end;
  end;

  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    if AudioCompositions[I].CompositionBar.TrackLock then Continue;

    AudioCompositions[I].Tracks.BeginUpdate;
    try
      for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
      begin
        Track := AudioCompositions[I].Tracks[J];
        if (Track.LinkedTrack <> nil) and (Track.LinkedTrack.FDragSelect) {and
          { not (Track.LinkedTrack.Composition.CompositionBar.TrackLock)} then
          Track.FDragSelect := True;
        Track.Selected := Track.FDragSelect;
      end;
    finally
      AudioCompositions[I].Tracks.EndUpdate;
    end;
  end;

  for I := 0 to DataCompositionList.Count - 1 do
  begin
    if DataCompositions[I].CompositionBar.TrackLock then Continue;

    DataCompositions[I].Tracks.BeginUpdate;
    try
      for J := 0 to DataCompositions[I].Tracks.Count - 1 do
      begin
        Track := DataCompositions[I].Tracks[J];
        if (Track.LinkedTrack <> nil) and (Track.LinkedTrack.FDragSelect) {and
          { not (Track.LinkedTrack.Composition.CompositionBar.TrackLock)} then
          Track.FDragSelect := True;
        Track.Selected := Track.FDragSelect;
      end;
    finally
      DataCompositions[I].Tracks.EndUpdate;
    end;
  end;
end;

procedure TWMTimeLine.DrawLinePrev;
var
  P: TPoint;
  R: TRect;
begin
  if not TimeZoneProperty.RailBarVisible then exit;

  if not FLineDrawed then exit;

  if FLineDC = 0 then exit;
  if FLineBitmap = nil then exit;

    P.Y := 1;
    P.X := FLineXPos;// else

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
  if not TimeZoneProperty.RailBarVisible then exit;

  if FLineDrawed then exit;
  if FLineDC = 0 then exit;
  if FLineBitmap = nil then exit;
  if TimeZoneProperty.Height <= 0 then exit;

  if (FLineXPos < CompositionBarProperty.Width + 1) then exit;
  if (FLineXPos > CompositionBarProperty.Width + TimeZone.Width - 1) then exit;

    P.Y := 1;
    P.X := FLineXPos;// else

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
  if not TimeZoneProperty.RailBarVisible then exit;

  if not Enabled then exit;
  if not FRailDrawed then exit;

  if FRailDC = 0 then exit;
  if FRailBitmap = nil then exit;
  if FRailLineBitmap = nil then exit;

  P.Y := TimeZoneProperty.Height;
  P.X := GetXPosFromFrameNumber(FRailControl.FrameNumber);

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
//    BitBlt(FRailDC, XPos, P.Y - FRailImage.Height, RailWidth, RailImage.Height, FRailBitmap.Canvas.Handle, 0, 0, SRCCOPY);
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
  if not TimeZoneProperty.RailBarVisible then exit;

  if not Enabled then exit;
  if FRailDrawed then exit;

  if FRailDC = 0 then exit;
  if FRailBitmap = nil then exit;
  if FRailLineBitmap = nil then exit;

  FRailRect := Rect(-1, -1, -1, -1);
  FRailLineRect := Rect(-1, -1, -1, -1);
  P.Y := TimeZoneProperty.Height;
  P.X := GetXPosFromFrameNumber(FRailControl.FrameNumber);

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
//    FRailBitmap.Width := RailWidth;
//    FRailBitmap.Height := RailImage.Height;
//    BitBlt(FRailBitmap.Canvas.Handle, 0, 0, RailWidth, RailImage.Height, Canvas.Handle, XPos, P.Y - RailImage.Height, SRCCOPY);

    if (ClientHeight - P.Y - FHorzScrollHeight - 1 >= 0) then
    begin
      FRailLineBitmap.Width := 1;
      FRailLineBitmap.Height := ClientHeight - P.Y - 1;
      BitBlt(FRailLineBitmap.Canvas.Handle, 0, 0, 1, ClientHeight - P.Y - FHorzScrollHeight - 1, Canvas.Handle, P.X, P.Y, SRCCOPY);
    end;

//    SaveHandle := 0;
//    MaskDC := 0;
//    try
//      MaskDC := CreateCompatibleDC(0);
//      SaveHandle := SelectObject(MaskDC, RailImage.Bitmap.MaskHandle);
//      FRailRect := Rect(XPos, P.Y - RailImage.Height, XPos + RailWidth, P.Y);
//      TransparentStretchBlt(FRailDC, XPos, P.Y - RailImage.Height, RailWidth, RailImage.Height, RailImage.Bitmap.Canvas.Handle, RailImage.Width - RailWidth, 0, RailWidth, RailImage.Height, MaskDC, RailImage.Width - RailWidth, 0);
//    finally
//      if SaveHandle <> 0 then SelectObject(MaskDC, SaveHandle);
//      if MaskDC <> 0 then DeleteDC(MaskDC);
//    end;

    FRailLineRect := Rect(P.X - 5, P.Y, P.X + 5, ClientHeight - FHorzScrollHeight - 1);
    if FRailLineRect.Left < FCompositionBarProperty.Width then FRailLineRect.Left := FCompositionBarProperty.Width;
    if FRailLineRect.Right > ClientWidth - 1 then FRailLineRect.Right := ClientWidth - 1;
    if (ClientHeight - P.Y - FHorzScrollHeight - 1 >= 0) then
      with P do PatBlt(FRailDC, X, Y, 1, ClientHeight - P.Y - FHorzScrollHeight - 1, PATCOPY);
  end;

  FRailDrawed := True;
end;

procedure TWMTimeLine.DrawRail;
begin
  FRailControl.FrameNumber := FFrameNumber;
end;

procedure TWMTimeLine.DrawDragSelectRect(ADrawXPos: Integer = -1);
var
  R, L: TRect;
  V: Integer;
begin
  if FDragSelectDC = 0 then exit;

  R := DragSelectRect;
//  GetParentForm(Self).Caption := IntToStr(R.Left) + ' : ' + IntToStr(R.Right);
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

//    if EqualRect(DragSelectRect, ADrawRect) then

    L := R;
    if L.Top < TimeZoneProperty.Height then
      L.Top := TimeZoneProperty.Height;
    if L.Bottom > ClientHeight - FHorzScrollHeight - 1 then
      L.Bottom := ClientHeight - FHorzScrollHeight - 1;

    if L.Left >= ClientWidth - FVertScrollWidth - 1 then
      L.Left := ClientWidth - FVertScrollWidth - 1;
    if L.Right >= ClientWidth - FVertScrollWidth - 1 then
      L.Right := ClientWidth - FVertScrollWidth - 1;

    if L.Left <= FCompositionBarProperty.Width then
      L.Left := FCompositionBarProperty.Width;

    if L.Right <= FCompositionBarProperty.Width then
      L.Right := FCompositionBarProperty.Width;

    if L.Top >= L.Bottom then exit;
    if L.Left >= L.Right then exit;

    if (ADrawXPos < 0) then
    begin
      // 윗줄
      if Top >= TimeZoneProperty.Height then
      begin
        PatBlt(FDragSelectDC, L.Left + 1, L.Top, L.Right - L.Left - 2, 1, PATINVERT);
      end;

      // 아랫줄
      if (L.Left <> L.Right) and (L.Top <> L.Bottom) and (Bottom <= ClientHeight - FHorzScrollHeight) then
      begin
        PatBlt(FDragSelectDC, L.Left + 1, L.Bottom - 1, L.Right - L.Left - 2, 1, PATINVERT);
      end;

      // 왼줄
      if Left > FCompositionBarProperty.Width then
      begin
        PatBlt(FDragSelectDC, L.Left, L.Top, 1, L.Bottom - L.Top, PATINVERT);
      end;

      // 오른줄
      if (L.Left <> L.Right) and (L.Top <> L.Bottom) and (Right < ClientWidth - FVertScrollWidth) then
      begin
        PatBlt(FDragSelectDC, L.Right - 1, L.Top, 1, L.Bottom - L.Top, PATINVERT);
      end;
    end
    else
    begin
      // 왼줄
      if (ADrawXPos = L.Left) and (Left > FCompositionBarProperty.Width) then
        PatBlt(FDragSelectDC, ADrawXPos, L.Top, 1, L.Bottom - L.Top, PATINVERT)
      // 오른줄
      else if (ADrawXPos = L.Right - 1) and (L.Left <> L.Right) and (L.Top <> L.Bottom) and (Right < ClientWidth - FVertScrollWidth) then
        PatBlt(FDragSelectDC, ADrawXPos, L.Top, 1, L.Bottom - L.Top, PATINVERT)
      else if (InRange(ADrawXPos, L.Left + 1, L.Right - 2)) then
      begin
        // 윗줄
        if Top >= TimeZoneProperty.Height then
          PatBlt(FDragSelectDC, ADrawXPos, L.Top, 1, 1, PATINVERT);

        // 아랫줄
        if (L.Left <> L.Right) and (L.Top <> L.Bottom) and (Bottom <= ClientHeight - FHorzScrollHeight) then
          PatBlt(FDragSelectDC, ADrawXPos, L.Bottom - 1, 1, 1, PATINVERT);
      end;
    end;
  end;
end;

procedure TWMTimeLine.DrawDragLinePrev;
var
  DC: HDC;
  P: TPoint;
  X, iPos: Integer;
  ClipRgn, FullRgn: HRGN;
begin
//  if (not FDragDrawed) then exit;

  if FDragDC = 0 then exit;
  if FDragBitmap = nil then exit;
  if FDragXPos <= CompositionBarProperty.Width then exit;
  if FDragXPos > ClientWidth - FVertScrollWidth then exit;

//  if (FDragImage <> nil) and
//     (FDragImage.Dragging) then
//    FDragImage.HideDragImage;

  P.Y := FTimeZoneProperty.Height;
  P.X := FDragXPos;
//    GetParentForm(Self).Caption := '2 : ' + IntToStr(FDragXPos);

  if TrimTracking then
    DrawTrackTrimRect;

  if TrimTransitioning then
    DrawTransitionTrimRect;

  InvalidateRect(Handle, Rect(P.X - 10, P.Y, P.X + 10, ClientHeight - FHorzScrollHeight - 1), True);
  UpdateWindow(Handle);

  if TrimTracking then
    DrawTrackTrimRect;

  if TrimTransitioning then
    DrawTransitionTrimRect;


//    DrawTrackTrimRect(P.X - 20, 20);

//  if (FDragImage <> nil) and
//     (FDragImage.Dragging) then
//    FDragImage.ShowDragImage;

  FDragDrawed := False;
//  FDragSaveHotSpotX := 0;
//  FDragHotSpotX := 0;
end;

procedure TWMTimeLine.DrawDragLineNext(APrevSave: Boolean);
var
  P: TPoint;
  I, J: Integer;
  Track: TTrack;
  R: TRect;
  X: Integer;
begin
//  if (FDragDrawed) then exit;

  if FDragDC = 0 then exit;
  if FDragBitmap = nil then exit;
  if FDragXPos <= CompositionBarProperty.Width then exit;
  if FDragXPos > ClientWidth - FVertScrollWidth then exit;

//  if (FDragImage <> nil) and
//     (FDragImage.Dragging) then
//  begin
//    FDragImage.HideDragImage;
//    DrawRailPrev;
//  end;

  P.Y := FTimeZoneProperty.Height;
  P.X := FDragXPos;
//    GetParentForm(Self).Caption := '1 : ' + IntToStr(FDragXPos);

  if (APrevSave) then
  begin
//    X := GetXPosFromFrameNumber(FrameNumber);
//    if (InRange(X, FDragXPos - 10, FDragXPos + 10)) then
    begin
//      if (FDragImage <> nil) and (FDragImage.Dragging) then
//        FDragImage.HideDragImage;

//      FRailControl.Hide;
//      UpdateWindow(Handle);

//      if (TrimTracking) then
//        DrawTrackTrimRect;

    end;

    FDragBitmap.Width   := 20;
//    FDragBitmap.Height  := ClientHeight - FHorzScrollHeight - 1;
//    BitBlt(FDragBitmap.Canvas.Handle, 0, 0, FDragBitmap.Width, FDragBitmap.Height, FDragDC, P.X - (FDragBitmap.Width div 2), P.Y, SRCCOPY);

//    if (InRange(X, FDragXPos - 10, FDragXPos + 10)) then
    begin
//      FRailControl.Show;
//      UpdateWindow(Handle);

//      if (TrimTracking) then
//        DrawTrackTrimRect;

//      if (FDragImage <> nil) and (FDragImage.Dragging) then
//        FDragImage.ShowDragImage;
    end;

  end;

  FDragBrush.Color := clBlack;
  FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
  PatBlt(FDragDC, P.X, P.Y, 1, ClientHeight - P.Y - FHorzScrollHeight - 1, PATCOPY);

  if (FDragXPos = FDragSplitXPos) then
  begin
    // Top line
    MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), P.Y, nil);
    LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), P.Y);
  end;

  // Video track
  for I := 0 to VideoGroupProperty.Count - 1 do
  begin
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      R := Track.OrgDisplayRect;

      if (R.Left = P.X) or (R.Right = P.X) then
      begin
        if (R.Top >= VideoGroup.DisplayRect.Top) and
           (R.Top <= VideoGroup.DisplayRect.Bottom) {and
           (R.Top <= FGroupVertSplitRect.Top)} then
        begin
          MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Top, nil);
          LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Top);
        end;

        if (R.Bottom >= VideoGroup.DisplayRect.Top) and
           (R.Bottom <= VideoGroup.DisplayRect.Bottom) {and
           (R.Bottom <= FGroupVertSplitRect.Top)} then
        begin
          MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Bottom - 1, nil);
          LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Bottom - 1);
        end;
      end;
    end;
  end;

  // Audio track
  for I := 0 to AudioGroupProperty.Count - 1 do
  begin
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      R := Track.OrgDisplayRect;

      if (R.Left = P.X) or (R.Right = P.X) then
      begin
        if (R.Top >= AudioGroup.DisplayRect.Top) and
           (R.Top <= AudioGroup.DisplayRect.Bottom) {and
           (R.Top >= FGroupVertSplitRect.Bottom)} then
        begin
          MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Top, nil);
          LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Top);
        end;

        if (R.Bottom >= AudioGroup.DisplayRect.Top) and
           (R.Bottom <= AudioGroup.DisplayRect.Bottom) {and
           (R.Bottom >= FGroupVertSplitRect.Bottom)} then
        begin
          MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Bottom - 1, nil);
          LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Bottom - 1);
        end;
      end;
    end;
  end;

  // Data track
  for I := 0 to DataGroupProperty.Count - 1 do
  begin
    for J := 0 to DataCompositions[I].Tracks.Count - 1 do
    begin
      Track := DataCompositions[I].Tracks[J];
      R := Track.OrgDisplayRect;

      if (R.Left = P.X) or (R.Right = P.X) then
      begin
        if (R.Top >= DataGroup.DisplayRect.Top) and
           (R.Top <= DataGroup.DisplayRect.Bottom) {and
           (R.Top >= FGroupVertSplitRect.Bottom)} then
        begin
          MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Top, nil);
          LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Top);
        end;

        if (R.Bottom >= DataGroup.DisplayRect.Top) and
           (R.Bottom <= DataGroup.DisplayRect.Bottom) {and
           (R.Bottom >= FGroupVertSplitRect.Bottom)} then
        begin
          MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Bottom - 1, nil);
          LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Bottom - 1);
        end;
      end;
    end;
  end;

  if (FDragXPos = FDragSplitXPos) then
  begin
    // Bottom line
    MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), ClientHeight - FHorzScrollHeight - 2, nil);
    LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), ClientHeight - FHorzScrollHeight - 2);
  end;

  // 트랙의 시작점과 만나는 부분은 제외 (지움)
//  for I := 0 to DragTracks.Count - 1 do
  for I := 0 to FDragTrackList.Count - 1 do
  begin
    Track := FDragTrackList[I];
    R := Track.DragRect;

    if R.Left = P.X then
    begin
      if Track.TrackType = ttVideo then
      begin
        if (R.Top < VideoGroup.DisplayRect.Top) then R.Top := VideoGroup.DisplayRect.Top - 1;
        if (R.Bottom > VideoGroup.DisplayRect.Bottom) then R.Bottom := VideoGroup.DisplayRect.Bottom + 1;

        if (InRange(R.Top, VideoGroup.DisplayRect.Top - 1, VideoGroup.DisplayRect.Bottom - 1)) and
           (InRange(R.Bottom, VideoGroup.DisplayRect.Top + 1, VideoGroup.DisplayRect.Bottom + 1)) then
        begin
{          FDragBrush.Color := $00E4E6D7;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Top + 1, 1, R.Bottom - R.Top - 2, PATCOPY);

{
        if (R.Top < VideoGroup.DisplayRect.Top) then R.Top := VideoGroup.DisplayRect.Top - 1;
        if (R.Bottom > VideoGroup.DisplayRect.Bottom) then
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

{          FDragBrush.Color := $00828C8E;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Bottom - 1, 1, 1, PATCOPY); }
        end;
      end
      else if Track.TrackType = ttAudio then
      begin
        if (R.Top < AudioGroup.DisplayRect.Top) then R.Top := AudioGroup.DisplayRect.Top - 1;
        if (R.Bottom > AudioGroup.DisplayRect.Bottom) then R.Bottom := AudioGroup.DisplayRect.Bottom + 1;

        if (InRange(R.Top, AudioGroup.DisplayRect.Top - 1, AudioGroup.DisplayRect.Bottom - 1)) and
           (InRange(R.Bottom, AudioGroup.DisplayRect.Top + 1, AudioGroup.DisplayRect.Bottom + 1)) then
        begin
{          FDragBrush.Color := $00E4E6D7;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Top + 1, 1, R.Bottom - R.Top - 2, PATCOPY);

{        if (R.Top < AudioGroup.DisplayRect.Top) then R.Top := AudioGroup.DisplayRect.Top - 1;
        if (R.Bottom > AudioGroup.DisplayRect.Bottom) then
        begin
          R.Bottom := AudioGroup.DisplayRect.Bottom;

          FDragBrush.Color := $00E4E6D7;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Top + 1, 1, R.Bottom - R.Top - 1, PATCOPY);
        end
        else
        begin
          FDragBrush.Color := $00E4E6D7;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Top + 1, 1, R.Bottom - R.Top - 2, PATCOPY);

{          FDragBrush.Color := $00828C8E;
          FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
          PatBlt(FDragDC, P.X, R.Bottom - 1, 1, 1, PATCOPY); }
        end;
      end;
    end;
  end;

//  if (FDragImage <> nil) and
//     (FDragImage.Dragging) then
//    FDragImage.ShowDragImage;
//  FDragDrawed := True;
end;

procedure TWMTimeLine.DrawTrackTrimRect(ADrawXPos: Integer);
const
  PenWidth = 3;
var
  TrimDC: HDC;
  TrimGroup: TGroup;

  I: Integer;
  Track: TTrack;
  R: TRect;
  DrawPoint: TPoint;
begin
//  if (FDragTracks.Count <= 0) then exit;
  if (FDragTrackList.Count <= 0) then exit;

  if (FVideoTrimDC = 0) or (FAudioTrimDC = 0) or (FDataTrimDC = 0) then exit;

//  for I := 0 to FDragTracks.Count - 1 do
  for I := 0 to FDragTrackList.Count - 1 do
  begin
    Track := FDragTrackList[I];

    if Track.TrackType = ttVideo then
    begin
      TrimDC    := FVideoTrimDC;
      TrimGroup := FVideoGroup;
    end
    else if Track.TrackType = ttAudio then
    begin
      TrimDC    := FAudioTrimDC;
      TrimGroup := FAudioGroup;
    end
    else if Track.TrackType = ttData then
    begin
      TrimDC    := FDataTrimDC;
      TrimGroup := FDataGroup;
    end
    else continue;

    R := Track.OrgDragRect;
    if Abs(R.Right - R.Left) <= PenWidth then continue;

    InflateRect(R, 0, -1);

    R.TopLeft := ClientToScreen(R.TopLeft);
    R.BottomRight := ClientToScreen(R.BottomRight);

    R.TopLeft := TrimGroup.ScreenToClient(R.TopLeft);
    R.BottomRight := TrimGroup.ScreenToClient(R.BottomRight);

    if (ADrawXPos >= 0) then
    begin
      DrawPoint := Point(ADrawXPos, 0);
      DrawPoint := ClientToScreen(DrawPoint);
      DrawPoint := TrimGroup.ScreenToClient(DrawPoint);
    end;

    if (ADrawXPos < 0) then
    begin
      // 윗줄
      PatBlt(TrimDC, R.Left + PenWidth, R.Top, RectWidth(R) - (PenWidth * 2), PenWidth, PATINVERT);

      // 아랫줄
      PatBlt(TrimDC, R.Left + PenWidth, R.Bottom - PenWidth, RectWidth(R) - (PenWidth * 2), PenWidth, PATINVERT);

      // 왼줄
      PatBlt(TrimDC, R.Left, R.Top, 3, RectHeight(R), PATINVERT);

      // 오른줄
      PatBlt(TrimDC, R.Right - 3, R.Top, 3, RectHeight(R), PATINVERT);
    end
    else
    begin
      if (InRange(DrawPoint.X, R.Left + PenWidth, R.Right - PenWidth - 1)) then
      begin
        // 윗줄
        PatBlt(TrimDC, DrawPoint.X, R.Top, 1, PenWidth, PATINVERT);

        // 아랫줄
        PatBlt(TrimDC, DrawPoint.X, R.Bottom - PenWidth, 1, PenWidth, PATINVERT);
      end;

      // 왼줄
      if (InRange(DrawPoint.X, R.Left, R.Left + PenWidth - 1)) then
        PatBlt(TrimDC, DrawPoint.X, R.Top, 1, RectHeight(R), PATINVERT)
      // 오른줄
      else if (InRange(DrawPoint.X, R.Right - PenWidth, R.Right - 1)) then
        PatBlt(TrimDC, DrawPoint.X, R.Top, 1, RectHeight(R), PATINVERT);
    end;
  end;
end;

procedure TWMTimeLine.DrawTransitionTrimRect(ADrawXPos: Integer = -1);
const
  PenWidth = 3;
var
  TrimDC: HDC;
  TrimGroup: TGroup;

  I: Integer;
  Track: TTrack;
  R, L: TRect;
  DrawPoint: TPoint;
begin
  if FTrimTransition = nil then exit;
  if (FVideoTrimDC = 0) or (FAudioTrimDC = 0) or (FDataTrimDC = 0) then exit;

  Track := FTrimTransition.Track;

  if Track.TrackType = ttVideo then
  begin
    TrimDC    := FVideoTrimDC;
    TrimGroup := FVideoGroup;
  end
  else if Track.TrackType = ttAudio then
  begin
    TrimDC    := FAudioTrimDC;
    TrimGroup := FAudioGroup;
  end
  else if Track.TrackType = ttData then
  begin
    TrimDC    := FDataTrimDC;
    TrimGroup := FDataGroup;
  end
  else exit;

  R := FTrimTransition.OrgDragRect;
  if Abs(R.Right - R.Left) <= PenWidth then exit;

  InflateRect(R, 0, -1);

  R.TopLeft := ClientToScreen(R.TopLeft);
  R.BottomRight := ClientToScreen(R.BottomRight);

  R.TopLeft := TrimGroup.ScreenToClient(R.TopLeft);
  R.BottomRight := TrimGroup.ScreenToClient(R.BottomRight);

  if (ADrawXPos >= 0) then
  begin
    DrawPoint := Point(ADrawXPos, 0);
    DrawPoint := ClientToScreen(DrawPoint);
    DrawPoint := TrimGroup.ScreenToClient(DrawPoint);
  end;

  if (ADrawXPos < 0) then
  begin
    // 윗줄
    PatBlt(TrimDC, R.Left + PenWidth, R.Top, RectWidth(R) - (PenWidth * 2), PenWidth, PATINVERT);

    // 아랫줄
    PatBlt(TrimDC, R.Left + PenWidth, R.Bottom - PenWidth, RectWidth(R) - (PenWidth * 2), PenWidth, PATINVERT);

    // 왼줄
    PatBlt(TrimDC, R.Left, R.Top, 3, RectHeight(R), PATINVERT);

    // 오른줄
    PatBlt(TrimDC, R.Right - 3, R.Top, 3, RectHeight(R), PATINVERT);
  end
  else
  begin
    if (InRange(DrawPoint.X, R.Left + PenWidth, R.Right - PenWidth - 1)) then
    begin
      // 윗줄
      PatBlt(TrimDC, DrawPoint.X, R.Top, 1, PenWidth, PATINVERT);

      // 아랫줄
      PatBlt(TrimDC, DrawPoint.X, R.Bottom - PenWidth, 1, PenWidth, PATINVERT);
    end;

    // 왼줄
    if (InRange(DrawPoint.X, R.Left, R.Left + PenWidth - 1)) then
      PatBlt(TrimDC, DrawPoint.X, R.Top, 1, RectHeight(R), PATINVERT)
    // 오른줄
    else if (InRange(DrawPoint.X, R.Right - PenWidth, R.Right - 1)) then
      PatBlt(TrimDC, DrawPoint.X, R.Top, 1, RectHeight(R), PATINVERT);
  end;


exit;
  if FVideoTrimDC = 0 then exit;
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

      if (ADrawXPos < 0) then
      begin
        // 윗줄
        if (Top >= VideoGroup.DisplayRect.Top) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FVideoTrimDC, L.Left + 3, L.Top, L.Right - L.Left - 6, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= VideoGroup.DisplayRect.Bottom) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FVideoTrimDC, L.Left + 3, L.Bottom - 2, L.Right - L.Left - 6, 3, PATINVERT);
      end
      else if (InRange(ADrawXPos, L.Left + 3, L.Right - 4)) then
      begin
        // 윗줄
        if (Top >= VideoGroup.DisplayRect.Top) then
          PatBlt(FVideoTrimDC, ADrawXPos, L.Top, 1, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= VideoGroup.DisplayRect.Bottom) then
          PatBlt(FVideoTrimDC, ADrawXPos, L.Bottom - 2, 1, 3, PATINVERT);
      end;
    end
    else if FTrimTransition.Track.TrackType = ttAudio then
    begin
      if L.Top < AudioGroup.DisplayRect.Top then
        L.Top := AudioGroup.DisplayRect.Top;

      if L.Bottom > AudioGroup.DisplayRect.Bottom - FHorzScrollHeight then
        L.Bottom := AudioGroup.DisplayRect.Bottom - FHorzScrollHeight;

      if (ADrawXPos < 0) then
      begin
        // 윗줄
        if (Top >= AudioGroup.DisplayRect.Top) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FVideoTrimDC, L.Left + 3, L.Top, L.Right - L.Left - 6, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= AudioGroup.DisplayRect.Bottom - FHorzScrollHeight) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FVideoTrimDC, L.Left + 3, L.Bottom - 2, L.Right - L.Left - 6, 3, PATINVERT);
      end
      else if (InRange(ADrawXPos, L.Left + 3, L.Right - 4)) then
      begin
        // 윗줄
        if (Top >= AudioGroup.DisplayRect.Top) then
          PatBlt(FVideoTrimDC, ADrawXPos, L.Top, 1, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= AudioGroup.DisplayRect.Bottom - FHorzScrollHeight) then
          PatBlt(FVideoTrimDC, ADrawXPos, L.Bottom - 2, 1, 3, PATINVERT);
      end;
    end
    else if FTrimTransition.Track.TrackType = ttData then
    begin
      if L.Top < DataGroup.DisplayRect.Top then
        L.Top := DataGroup.DisplayRect.Top;

      if L.Bottom > DataGroup.DisplayRect.Bottom then
        L.Bottom := DataGroup.DisplayRect.Bottom;

      if (ADrawXPos < 0) then
      begin
        // 윗줄
        if (Top >= DataGroup.DisplayRect.Top) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FDataTrimDC, L.Left + 3, L.Top, RectWidth(L) - 6, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= DataGroup.DisplayRect.Bottom) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FDataTrimDC, L.Left + 3, L.Bottom - 2, RectWidth(L) - 6, 3, PATINVERT);
      end
      else if (InRange(ADrawXPos, L.Left + 3, L.Right - 4)) then
      begin
        // 윗줄
        if (Top >= DataGroup.DisplayRect.Top) then
          PatBlt(FDataTrimDC, ADrawXPos, L.Top, 1, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= DataGroup.DisplayRect.Bottom) then
          PatBlt(FDataTrimDC, ADrawXPos, L.Bottom - 2, 1, 3, PATINVERT);
      end;
    end;

    if (ADrawXPos < 0) then
    begin
      // 왼줄
      if (Left > FCompositionBarProperty.Width) and (Left < ClientWidth - FVertScrollWidth - 1) then
        PatBlt(FVideoTrimDC, L.Left, L.Top, 3, RectHeight(L) + 1, PATINVERT);

      // 오른줄
      if (Right < ClientWidth - FVertScrollWidth - 1) then
        PatBlt(FVideoTrimDC, L.Right - 3, L.Top, 3, RectHeight(L) + 1, PATINVERT);
    end
    else
    begin
      // 왼줄
      if (InRange(ADrawXPos, L.Left, L.Left + 2)) and (Left > FCompositionBarProperty.Width) and (Left < ClientWidth - FVertScrollWidth - 1) then
        PatBlt(FVideoTrimDC, ADrawXPos, L.Top, 1, RectHeight(L) + 1, PATINVERT)

      // 오른줄
      else if (InRange(ADrawXPos, L.Right - 3, L.Right - 1)) and (Right < ClientWidth - FVertScrollWidth - 1) then
        PatBlt(FVideoTrimDC, ADrawXPos, L.Top, 1, RectHeight(L) + 1, PATINVERT);
    end;
  end;
end;

procedure TWMTimeLine.DrawVertSplit(ADrawXPos: Integer = -1);
var
  P: TPoint;
begin
  if FSplitYPos <= TimeZoneProperty.Height then exit;
  if FSplitYPos >= ClientHeight - FHorzScrollHeight - 4 then exit;

  P.X := 0;
  P.Y := FSplitYPos;
  if (ADrawXPos < 0) then
    with P do PatBlt(FSplitDC, X, Y, ClientWidth, 4, PATINVERT)
  else if (InRange(ADrawXPos, P.X, P.X + ClientWidth - 1)) then
    with P do PatBlt(FSplitDC, ADrawXPos, Y, 1, 4, PATINVERT);
end;

procedure TWMTimeLine.CalcAudioGroupHightRate(Y: Integer);
var
  WorkHeight: Integer;
  VideoHeight, AudioHeight, DataHeight: Integer;
  SumHeightRate: Double;
begin
  WorkHeight := ClientHeight - TimeZone.Height - FHorzScrollHeight - 2;

  if (DataGroupProperty.Visible) then
  begin
    if (Y < DataGroup.Top + GROUP_VERTSPLIT_SIZE) then
      Y := DataGroup.Top + 1
    else if (Y > ClientHeight - FHorzScrollHeight - GROUP_VERTSPLIT_SIZE) then
      Y := ClientHeight - FHorzScrollHeight - GROUP_VERTSPLIT_SIZE - 2;

    DataHeight := DataGroup.Height + Y - FAudioGroupVertSplitRect.Top;
    if (DataHeight < 0) then DataHeight := 0;

    AudioHeight := AudioGroup.Height + (DataGroup.Height - DataHeight);// - GROUP_VERTSPLIT_SIZE;

    DataGroup.Height  := DataHeight;
    AudioGroup.Top    := DataGroup.Top + DataGroup.Height + GROUP_VERTSPLIT_SIZE;
    AudioGroup.Height := AudioHeight;

    DataGroupBar.Height  := DataHeight;
    AudioGroupBar.Top    := DataGroupBar.Top + DataGroupBar.Height + GROUP_VERTSPLIT_SIZE;
    AudioGroupBar.Height := AudioHeight;

    FAudioGroupBarVertSplitRect := Rect(0, DataGroup.Top + DataGroup.Height, CompositionBarProperty.Width, AudioGroup.Top);
    FAudioGroupVertSplitRect    := Rect(CompositionBarProperty.Width + 1, DataGroup.Top + DataGroup.Height, ClientWidth, AudioGroup.Top);

    UpdateScrollRange;

    DataGroup.Perform(WM_VSCROLL, MakeWParam(SB_THUMBPOSITION, DataVertScrollPosition), 0);// DataGroup.FVertScrollPosition), 0);
    AudioGroup.Perform(WM_VSCROLL, MakeWParam(SB_THUMBPOSITION, AudioVertScrollPosition), 0);// AudioGroup.FVertScrollPosition), 0);
  end
  else if (VideoGroupProperty.Visible) then
  begin
    if (Y > ClientHeight - FHorzScrollHeight - GROUP_VERTSPLIT_SIZE) then
      Y := ClientHeight - FHorzScrollHeight - GROUP_VERTSPLIT_SIZE - 2;

    VideoHeight := VideoGroup.Height + Y - FAudioGroupVertSplitRect.Top;
    if (VideoHeight < 0) then VideoHeight := 0;

    AudioHeight := AudioGroup.Height + (VideoGroup.Height - VideoHeight);// - GROUP_VERTSPLIT_SIZE;

    VideoGroup.Height := VideoHeight;
    AudioGroup.Top    := VideoGroup.Top + VideoGroup.Height + GROUP_VERTSPLIT_SIZE;
    AudioGroup.Height := AudioHeight;

    VideoGroupBar.Height := VideoHeight;
    AudioGroupBar.Top    := VideoGroupBar.Top + VideoGroupBar.Height + GROUP_VERTSPLIT_SIZE;
    AudioGroupBar.Height := AudioHeight;

    FAudioGroupBarVertSplitRect := Rect(0, VideoGroup.Top + VideoGroup.Height, CompositionBarProperty.Width, AudioGroup.Top);
    FAudioGroupVertSplitRect    := Rect(CompositionBarProperty.Width + 1, VideoGroup.Top + VideoGroup.Height, ClientWidth, AudioGroup.Top);

    UpdateScrollRange;

    VideoGroup.Perform(WM_VSCROLL, MakeWParam(SB_THUMBPOSITION, VideoVertScrollPosition), 0);//VideoGroup.FVertScrollPosition), 0);
    AudioGroup.Perform(WM_VSCROLL, MakeWParam(SB_THUMBPOSITION, AudioVertScrollPosition), 0);;//AudioGroup.FVertScrollPosition), 0);
  end;

  SumHeightRate := 0;

  if (VideoGroupProperty.Visible) then
    SumHeightRate := SumHeightRate + VideoGroupProperty.HeightRate;

  if (DataGroupProperty.Visible) then
    SumHeightRate := SumHeightRate + DataGroupProperty.HeightRate;

  if (AudioGroupProperty.Visible) then
    SumHeightRate := SumHeightRate + AudioGroupProperty.HeightRate;

  AudioGroupProperty.FHeightRate := (AudioHeight / WorkHeight) * SumHeightRate;
  DataGroupProperty.FHeightRate  := (DataHeight / WorkHeight) * SumHeightRate;

{  AudioGroup.Height := AudioHeight;
  DataGroup.Top     := AudioGroup.Top + AudioGroup.Height + GROUP_VERTSPLIT_SIZE;
  DataGroup.Height  := DataHeight;

  AudioGroupBar.Height := AudioHeight;
  DataGroupBar.Top     := AudioGroupBar.Top + AudioGroupBar.Height + GROUP_VERTSPLIT_SIZE;
  DataGroupBar.Height  := DataHeight;

  if (DataGroupProperty.Visible) then
  begin
    FAudioGroupBarVertSplitRect := Rect(0, DataGroup.Top + DataGroup.Height, CompositionBarProperty.Width, AudioGroup.Top);
    FAudioGroupVertSplitRect    := Rect(CompositionBarProperty.Width + 1, DataGroup.Top + DataGroup.Height, ClientWidth, AudioGroup.Top);
  end
  else if (VideoGroupProperty.Visible) then
  begin
    FAudioGroupBarVertSplitRect := Rect(0, VideoGroup.Top + VideoGroup.Height, CompositionBarProperty.Width, AudioGroup.Top);
    FAudioGroupVertSplitRect    := Rect(CompositionBarProperty.Width + 1, VideoGroup.Top + VideoGroup.Height, ClientWidth, AudioGroup.Top);
  end  }

//  Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));

{  exit;
  L := VideoGroup.Left;
  T := VideoGroup.Top;
  H := Y - TimeZone.Height;
  W := VideoGroup.Width;
  VideoGroup.SetBounds(L, T, W, H);

  L := AudioGroup.Left;
  T := VideoGroup.Top + VideoGroup.Height + 3;
  H := WorkHeight - VideoGroup.Height - 3;
  W := AudioGroup.Width;
  AudioGroup.SetBounds(L, T, W, H);

  L := VideoGroupBar.Left;
  T := VideoGroupBar.Top;
  H := VideoGroup.Height;
  W := VideoGroupBar.Width;
  VideoGroupBar.SetBounds(L, T, W, H);

  L := AudioGroupBar.Left;
  T := AudioGroup.Top;
  H := AudioGroup.Height;
  W := AudioGroupBar.Width;
  AudioGroupBar.SetBounds(L, T, W, H);

  FGroupBarVertSplitRect := Rect(0, VideoGroup.Top + VideoGroup.Height, CompositionBarProperty.Width, AudioGroup.Top);
  FGroupVertSplitRect    := Rect(CompositionBarProperty.Width + 1, VideoGroup.Top + VideoGroup.Height, ClientWidth, AudioGroup.Top);

  VideoGroupProperty.FHeightRate := VideoGroup.Height / (VideoGroup.Height + AudioGroup.Height);
  AudioGroupProperty.FHeightRate := AudioGroup.Height / (VideoGroup.Height + AudioGroup.Height);

  UpdateScrollRange;}
end;

procedure TWMTimeLine.CalcDataGroupHightRate(Y: Integer);
var
  WorkHeight: Integer;
  VideoHeight, DataHeight: Integer;
  SumHeightRate: Double;
begin
  WorkHeight := ClientHeight - TimeZone.Height - FHorzScrollHeight - 2;

  if (AudioGroupProperty.Visible) and (Y > AudioGroup.Top - GROUP_VERTSPLIT_SIZE * 2 - 1) then
    Y := AudioGroup.Top - GROUP_VERTSPLIT_SIZE * 2 - 1
  else if (Y > ClientHeight - FHorzScrollHeight - GROUP_VERTSPLIT_SIZE) then
    Y := ClientHeight - FHorzScrollHeight - GROUP_VERTSPLIT_SIZE - 1;
  DataHeight := DataGroup.Height + FDataGroupVertSplitRect.Top - Y;
  if (DataHeight < 0) then DataHeight := 0;

  VideoHeight  := VideoGroup.Height + (DataGroup.Height - DataHeight);// - GROUP_VERTSPLIT_SIZE;

  VideoGroup.Height := VideoHeight;
  DataGroup.Top     := VideoGroup.Top + VideoGroup.Height + GROUP_VERTSPLIT_SIZE;
  DataGroup.Height  := DataHeight;

  VideoGroupBar.Height := VideoHeight;
  DataGroupBar.Top     := VideoGroupBar.Top + VideoGroupBar.Height + GROUP_VERTSPLIT_SIZE;
  DataGroupBar.Height  := DataHeight;

  FDataGroupBarVertSplitRect := Rect(0, VideoGroup.Top + VideoGroup.Height, CompositionBarProperty.Width, DataGroup.Top);
  FDataGroupVertSplitRect    := Rect(CompositionBarProperty.Width + 1, VideoGroup.Top + VideoGroup.Height, ClientWidth, DataGroup.Top);

  UpdateScrollRange;

  VideoGroup.Perform(WM_VSCROLL, MakeWParam(SB_THUMBPOSITION, VideoVertScrollPosition), 0);//VideoGroup.FVertScrollPosition), 0);
  DataGroup.Perform(WM_VSCROLL, MakeWParam(SB_THUMBPOSITION, DataVertScrollPosition), 0);;//DataGroup.FVertScrollPosition), 0);

//  Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));

  SumHeightRate := 0;

  if (VideoGroupProperty.Visible) then
    SumHeightRate := SumHeightRate + VideoGroupProperty.HeightRate;

  if (DataGroupProperty.Visible) then
    SumHeightRate := SumHeightRate + DataGroupProperty.HeightRate;

  if (AudioGroupProperty.Visible) then
    SumHeightRate := SumHeightRate + AudioGroupProperty.HeightRate;

  VideoGroupProperty.FHeightRate := (VideoHeight / WorkHeight) * SumHeightRate;
  DataGroupProperty.FHeightRate  := (DataHeight / WorkHeight) * SumHeightRate;
end;

procedure TWMTimeLine.CalcGroupVertSplitSize(Y: Integer);
var
  NewPos: Integer;
begin
  NewPos := Y;
  if NewPos < TimeZoneProperty.Height then
    NewPos := TimeZoneProperty.Height
  else if NewPos > ClientHeight - FHorzScrollHeight - 2 then
    NewPos := ClientHeight - FHorzScrollHeight - 2;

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
  end
  else if FCompVertSplitBar is TDataCompositionBar then
  begin
    if Y - R.Top < CompositionBarProperty.MinHeight then
      NewPos := R.Top + CompositionBarProperty.MinHeight //- 2
    else if Y - R.Top > CompositionBarProperty.MaxHeight then
      NewPos := R.Top + CompositionBarProperty.MaxHeight; //- 2;

    FSplitYPos := NewPos - 4;
    FNewCompHeight := NewPos - R.Top;// + 2;
  end;
end;

procedure TWMTimeLine.DrawHorzSplit(ADrawXPos: Integer = -1);
var
  P: TPoint;
begin
  if FSplitXPos <= 0 then exit;
  if FSplitXPos >= ClientWidth - FVertScrollWidth - 1 then exit;

  P.X := FSplitXPos;
  P.Y := TimeZoneProperty.Height;
  if (ADrawXPos < 0) then
    with P do PatBlt(FSplitDC, X, Y, 4, ClientHeight - TimeZoneProperty.Height - FHorzScrollHeight - 1, PATINVERT)
  else if (InRange(ADrawXPos, P.X, P.X + 3)) then
    with P do PatBlt(FSplitDC, ADrawXPos, Y, 1, ClientHeight - TimeZoneProperty.Height - FHorzScrollHeight - 1, PATINVERT);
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
  R, VideoRect, AudioRect, DataRect: TRect;
  Track: TTrack;
  Comp, VideoComp, AudioComp, DataComp: TComposition;
  VideoDragIndex, AudioDragIndex, DataDragIndex: Integer;
begin
  Result := Rect(MaxInt, MaxInt, 0, 0);

  VideoComp := nil;
  AudioComp := nil;
  DataComp  := nil;
  VideoDragIndex  := VideoGroupProperty.Count;
  AudioDragIndex  := AudioGroupProperty.Count;
  DataDragIndex   := DataGroupProperty.Count;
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

//          Track.DragTargetIndex := VideoDragIndex;

          Comp := VideoCompositions[VideoGroupProperty.Count - 1];
          R := Comp.DisplayRect;

          R.Top    := R.Top - (Track.DragTargetIndex - VideoGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (Track.DragTargetIndex - VideoGroupProperty.Count + 1);
          R.Bottom := R.Top + CompositionBarProperty.CaptionHeight;

          VideoComp := Track.DragSourceComp;
        end
        else if TrackType = ttAudio then
        begin
          if (AudioComp <> nil) and (AudioComp <> DragSourceComp) then
            Inc(AudioDragIndex);

//          Track.DragTargetIndex := AudioDragIndex;

          Comp := AudioCompositions[AudioGroupProperty.Count - 1];
          R := Comp.DisplayRect;

          R.Top    := R.Bottom + (Track.DragTargetIndex - AudioGroupProperty.Count) * CompositionBarProperty.CaptionHeight - (Track.DragTargetIndex - AudioGroupProperty.Count) - 1;
          R.Bottom := R.Top + CompositionBarProperty.CaptionHeight;

          AudioComp := Track.DragSourceComp;
        end
        else if TrackType = ttData then
        begin
          if (DataComp <> nil) and (DataComp <> DragSourceComp) then
            Inc(DataDragIndex);

//          Track.DragTargetIndex := DataDragIndex;

          Comp := DataCompositions[DataGroupProperty.Count - 1];
          R := Comp.DisplayRect;

          R.Top    := R.Bottom + (Track.DragTargetIndex - DataGroupProperty.Count) * CompositionBarProperty.CaptionHeight - (Track.DragTargetIndex - DataGroupProperty.Count) - 1;
          R.Bottom := R.Top + CompositionBarProperty.CaptionHeight;

          DataComp := Track.DragSourceComp;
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

      if TrackType = ttData then
        if R.Top < DataGroup.Top - 1 then R.Top := DataGroup.Top - 1;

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
  Bitmap, TrackBitmap: TBitmap;
  I, W, H, MinXPos, MaxXPos, XOffSet: Integer;
  R, C, O, T, VideoRect, AudioRect, DataRect: TRect;
  Track: TTrack;
  Comp, VideoComp, AudioComp, DataComp: TComposition;
  TrackRect, OrgRect: TRect;
  Flags: DWORD;

  procedure DrawTransition(ATransition: TTransition);
  var
    DR: TRect;
    XPos, DurPos: Integer;
  begin
    if ATransition = nil then exit;

    DR := T;
    case ATransition.TransitionType of
      trHead:
        begin
          DurPos := GetXPosFromFrameNumber(Track.InPoint + ATransition.Duration) - GetXPosFromFrameNumber(Track.InPoint) + 1;
          XPos   := DR.Left + DurPos;
          if DR.Left >= XPos then exit;
          if XPos > T.Right then XPos := T.Right;
          T.Left   := XPos - 1;

          // Caption Left Bar
          if (T.Left < DR.Right) then
          begin
            TrackBitmap.Canvas.Pen.Color := $00E4E6D7;
            TrackBitmap.Canvas.MoveTo(T.Left, T.Top);
            TrackBitmap.Canvas.LineTo(T.Left, T.Bottom);
          end;

          DR.Right := XPos - 1;

          // Right Bar
          TrackBitmap.Canvas.Pen.Color := $00828C8E;//$006A535B;
          TrackBitmap.Canvas.MoveTo(DR.Right - 1, DR.Top);
          TrackBitmap.Canvas.LineTo(DR.Right - 1, DR.Bottom);
        end;
      trTail:
        begin
          DurPos := GetXPosFromFrameNumber(Track.OutPoint) - GetXPosFromFrameNumber(Track.OutPoint - ATransition.Duration);
          XPos := DR.Right - DurPos;
          if XPos >= DR.Right then exit;
          if XPos < T.Left then XPos := T.Left;
          T.Right := XPos;// + 1;

          // Caption Right Bar
          if (T.Right > DR.Left) then
          begin
            TrackBitmap.Canvas.Pen.Color := $00828C8E;
            TrackBitmap.Canvas.MoveTo(T.Right - 1, T.Top);
            TrackBitmap.Canvas.LineTo(T.Right - 1, T.Bottom);
          end;

          DR.Left := XPos + 1;

          // Left Bar
          TrackBitmap.Canvas.Pen.Color := $00E4E6D7;
          TrackBitmap.Canvas.MoveTo(DR.Left - 1, DR.Top);
          TrackBitmap.Canvas.LineTo(DR.Left - 1, DR.Bottom);
        end;
      else exit;
    end;

//    exit;

    // Left Bar
//    TrackBitmap.Canvas.Pen.Color := $00E4E6D7;
//    TrackBitmap.Canvas.MoveTo(DR.Left, DR.Top);
//    TrackBitmap.Canvas.LineTo(DR.Left, DR.Bottom - 1);
//
//    // Top Bar
//    TrackBitmap.Canvas.Pen.Color := $00E4E6D7;//$006A535B;
//    TrackBitmap.Canvas.MoveTo(DR.Left + 1, DR.Top);
//    TrackBitmap.Canvas.LineTo(DR.Right - 1, DR.Top);
//
//    // Right Bar
//    TrackBitmap.Canvas.Pen.Color := $00828C8E;//$006A535B;
//    TrackBitmap.Canvas.MoveTo(DR.Right - 1, DR.Top + 1);
//    TrackBitmap.Canvas.LineTo(DR.Right - 1, DR.Bottom - 1);

//    InflateRect(DR, -1, -1);
//    DR.Left := DR.Left + 1;
//    DR.Top := DR.Top + 1;
    DR.Right := DR.Right - 2;
    if ATransition.Selected then
    begin
      case ATransition.TransitionType of
        trHead: GradientFillRect(grHorizontal, TrackBitmap.Canvas, DR, $00233830, $00497062);
        trTail: GradientFillRect(grHorizontal, TrackBitmap.Canvas, DR, $00497062, $00233830);
      end;
    end
    else
    begin
      case ATransition.TransitionType of
        trHead: GradientFillRect(grHorizontal, TrackBitmap.Canvas, DR, $00B68F9D, $00DCC7CF);
        trTail: GradientFillRect(grHorizontal, TrackBitmap.Canvas, DR, $00DCC7CF, $00B68F9D);
      end;
    end;

    TrackBitmap.Canvas.Brush.Style := bsClear;
    TrackBitmap.Canvas.Font.Assign(Track.Font);
    if ATransition.Selected then
    begin
      TrackBitmap.Canvas.Font.Color  := clWhite;
    end
    else
    begin
      TrackBitmap.Canvas.Font.Color  := clBlack;
    end;

    InflateRect(DR, -2, 0);
    if (DR.Left < 2) then DR.Left := 2;

    Flags := DT_SINGLELINE or DT_LEFT or DT_VCENTER or DT_END_ELLIPSIS;
    DrawText(TrackBitmap.Canvas.Handle, ATransition.Caption, Length(ATransition.Caption), DR, Flags);
  end;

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
    FDragRightOffset := ARect.Right - MaxXPos - ClientWidth - ARect.Left;
  end
  else FDragRightOffset := 0;

  W := RectWidth(ARect) - FDragLeftOffet - FDragRightOffset;
//  if W > ClientWidth * 2 then W := ClientWidth * 2;

  H := RectHeight(ARect);
//  if H > ClientHeight * 2 then H := ClientHeight * 2;


  Bitmap := TBitmap.Create;
  TrackBitmap := TBitmap.Create;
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
      DataComp  := nil;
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
              Comp := VideoCompositions[VideoGroupProperty.Count - 1];
              R := Comp.DisplayRect;
              R.Top    := R.Top - (Track.DragTargetIndex - VideoGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (Track.DragTargetIndex - VideoGroupProperty.Count + 1);
              R.Bottom := R.Top + CompositionBarProperty.CaptionHeight;

              OrgRect := Comp.OrgDisplayRect;
              OrgRect.Top    := OrgRect.Top - (Track.DragTargetIndex - VideoGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (Track.DragTargetIndex - VideoGroupProperty.Count + 1);
              OrgRect.Bottom := OrgRect.Top + CompositionBarProperty.CaptionHeight;
            end
            else if TrackType = ttAudio then
            begin
              Comp := AudioCompositions[AudioGroupProperty.Count - 1];
              R := Comp.DisplayRect;
              R.Top    := R.Bottom + (Track.DragTargetIndex - AudioGroupProperty.Count) * CompositionBarProperty.CaptionHeight - (Track.DragTargetIndex - AudioGroupProperty.Count) - 1;
              R.Bottom := R.Top + CompositionBarProperty.CaptionHeight;

              OrgRect := Comp.OrgDisplayRect;
              OrgRect.Top    := OrgRect.Bottom + (Track.DragTargetIndex - AudioGroupProperty.Count) * CompositionBarProperty.CaptionHeight - (Track.DragTargetIndex - AudioGroupProperty.Count) - 1;
              OrgRect.Bottom := OrgRect.Top + CompositionBarProperty.CaptionHeight;
            end
            else if TrackType = ttData then
            begin
              Comp := DataCompositions[DataGroupProperty.Count - 1];
              R := Comp.DisplayRect;
              R.Top    := R.Bottom + (Track.DragTargetIndex - DataGroupProperty.Count) * CompositionBarProperty.CaptionHeight - (Track.DragTargetIndex - DataGroupProperty.Count) - 1;
              R.Bottom := R.Top + CompositionBarProperty.CaptionHeight;

              OrgRect := Comp.OrgDisplayRect;
              OrgRect.Top    := OrgRect.Bottom + (Track.DragTargetIndex - DataGroupProperty.Count) * CompositionBarProperty.CaptionHeight - (Track.DragTargetIndex - DataGroupProperty.Count) - 1;
              OrgRect.Bottom := OrgRect.Top + CompositionBarProperty.CaptionHeight;
            end
            else Continue;
          end
          else
          begin    
            R := Comp.DisplayRect;
            OrgRect := Comp.OrgDisplayRect;
          end;

          InflateRect(R, -1, -1);
          R.Left  := GetXPosFromFrameNumber(DragInPoint);
          R.Right := GetXPosFromFrameNumber(DragOutPoint);

          if (R.Top >= R.Bottom) then Continue;
          if (R.Left >= R.Right) then Continue;
          

          TrackBitmap.Height := RectHeight(R);
          TrackBitmap.Width  := RectWidth(R);
                               
          InflateRect(OrgRect, -1, -1);
          TrackRect := Rect(0, OrgRect.Top - R.Top, TrackBitmap.Width, TrackBitmap.Height);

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
{            // Track Fill Rect
            if Track.Selected then
            begin
              TrackBitmap.Canvas.Brush.Color := TrackProperty.ColorSelected;//$008F9580;
              TrackBitmap.Canvas.FillRect(TrackRect);
            end
            else
            begin
              TrackBitmap.Canvas.Brush.Color := TrackProperty.Color;//$00D3D7BD;
              TrackBitmap.Canvas.FillRect(TrackRect);
            end; }

            TrackBitmap.Canvas.Brush.Color := Track.Color;//$00D3D7BD;
            TrackBitmap.Canvas.FillRect(TrackRect);
          end;

          // Left Bar
//          TrackBitmap.Canvas.Pen.Color := TrackProperty.ColorHighLight;//$00E4E6D7;
          TrackBitmap.Canvas.Pen.Color := clWhite;
          TrackBitmap.Canvas.MoveTo(TrackRect.Left, TrackRect.Top);
          TrackBitmap.Canvas.LineTo(TrackRect.Left, TrackRect.Bottom);

          // Top Bar
//          TrackBitmap.Canvas.Pen.Color := TrackProperty.ColorHighLight;//$00E4E6D7;
          TrackBitmap.Canvas.Pen.Color := clWhite;
          TrackBitmap.Canvas.MoveTo(TrackRect.Left, TrackRect.Top);
          TrackBitmap.Canvas.LineTo(TrackRect.Right, TrackRect.Top);

          // Right Bar
          TrackBitmap.Canvas.Pen.Color := CompositionBarProperty.LineVertColor;//$00828C8E;
//          TrackBitmap.Canvas.Pen.Color := clDKGray;
          TrackBitmap.Canvas.MoveTo(TrackRect.Right - 1, TrackRect.Top);
          TrackBitmap.Canvas.LineTo(TrackRect.Right - 1, TrackRect.Bottom);

{          // Bottom Bar
          TrackBitmap.Canvas.Pen.Color := TrackProperty.ColorShadow;//$00828C8E;
          TrackBitmap.Canvas.MoveTo(TrackRect.Left, TrackRect.Bottom - 1);
          TrackBitmap.Canvas.LineTo(TrackRect.Right, TrackRect.Bottom - 1); }

          // Clip Name
          T := TrackRect;
  InflateRect(T, 0, -1);
//          InflateRect(T, -1, -1);
//          T.Right := R.Right;
//          T.Bottom := R.Bottom;
          if (DragTargetComp <> nil) and (DragTargetComp.CompositionBar <> nil) and (DragTargetComp.CompositionBar.CompositionStyle = csExpand) then
          begin
            if TimeLine.CompositionBarProperty.MinHeight < TimeLine.CompositionBarProperty.CaptionHeight - 1 then
              T.Bottom := T.Top + TimeLine.CompositionBarProperty.MinHeight
            else T.Bottom := T.Top + TimeLine.CompositionBarProperty.CaptionHeight - 1;
{            T.Bottom := T.Top + 15;//CompositionBarProperty.CaptionHeight - 4;
            if (T.Bottom > R.Bottom) then
              T.Bottom := R.Bottom; }
          end
          else T.Bottom := T.Bottom + 3;

          DrawTransition(Track.TransitionHead);
          if (Track.TransitionHead = nil) or
             (Track.TransitionHead.Duration < Track.Duration) then
            DrawTransition(Track.TransitionTail);

          if (T.Left >= T.Right) then exit;

          InflateRect(T, -1, 0);
          TrackBitmap.Canvas.Font.Assign(Track.Font);
{          if Track.Selected then
          begin
            TrackBitmap.Canvas.Brush.Color := TrackProperty.ColorSelectedCaption;//$00565946;//$005E614D;
            TrackBitmap.Canvas.Font.Color  := clWhite;
          end
          else
          begin
            TrackBitmap.Canvas.Brush.Color := TrackProperty.ColorCaption;//$00BBC19A;
            TrackBitmap.Canvas.Font.Color  := clBlack;
          end;  }

          TrackBitmap.Canvas.Brush.Color := Track.ColorCaption;//$00BBC19A;
          TrackBitmap.Canvas.Font.Color  := Track.ColorFont;
          TrackBitmap.Canvas.FillRect(T);

          // 원본과 In이 동일할 경우 표시
{          if Track.InPoint = Track.OrgInPoint then
          begin
            TrackBitmap.Canvas.Pen.Color := $00595959;
            TrackBitmap.Canvas.MoveTo(R.Left + 1, R.Top + 1);
            TrackBitmap.Canvas.LineTo(R.Left, R.Top + 2);
            TrackBitmap.Canvas.MoveTo(R.Left + 2, R.Top + 1);
            TrackBitmap.Canvas.LineTo(R.Left, R.Top + 3);
            TrackBitmap.Canvas.MoveTo(R.Left + 3, R.Top + 1);
            TrackBitmap.Canvas.LineTo(R.Left, R.Top + 4);
            TrackBitmap.Canvas.MoveTo(R.Left + 4, R.Top + 1);
            TrackBitmap.Canvas.LineTo(R.Left, R.Top + 5);
            TrackBitmap.Canvas.MoveTo(R.Left + 5, R.Top + 1);
            TrackBitmap.Canvas.LineTo(R.Left, R.Top + 6);
          end;

          // 원본과 Out이 동일할 경우 표시
          if Track.OutPoint = Track.OrgOutPoint then
          begin
            TrackBitmap.Canvas.Pen.Color := $00595959;
            TrackBitmap.Canvas.MoveTo(R.Right - 2, R.Top + 1);
            TrackBitmap.Canvas.LineTo(R.Right - 1, R.Top + 2);
            TrackBitmap.Canvas.MoveTo(R.Right - 3, R.Top + 1);
            TrackBitmap.Canvas.LineTo(R.Right - 1, R.Top + 3);
            TrackBitmap.Canvas.MoveTo(R.Right - 4, R.Top + 1);
            TrackBitmap.Canvas.LineTo(R.Right - 1, R.Top + 4);
            TrackBitmap.Canvas.MoveTo(R.Right - 5, R.Top + 1);
            TrackBitmap.Canvas.LineTo(R.Right - 1, R.Top + 5);
            TrackBitmap.Canvas.MoveTo(R.Right - 6, R.Top + 1);
            TrackBitmap.Canvas.LineTo(R.Right - 1, R.Top + 6);
          end; }

          //  Canvas.Font.Size := 7;
          TrackBitmap.Canvas.Brush.Style := bsClear;
          InflateRect(T, -2, 0);
          if (T.Left < 2) then T.Left := 2;

          Flags := DT_SINGLELINE or DT_LEFT or DT_VCENTER or DT_END_ELLIPSIS;
{          if MediaProperty <> nil then
          begin
//            DrawText(TrackBitmap.Canvas.Handle, '전자세금계산서_자동차.html', Length('전자세금계산서_자동차.html'), T, Flags);
            DrawText(TrackBitmap.Canvas.Handle, ExtractFileName(MediaProperty.FileName), Length(ExtractFileName(MediaProperty.FileName)), T, Flags);
//            TrackBitmap.Canvas.TextRect(T, T.Left + 1, T.Top + 1, ExtractFileName(MediaProperty.FileName));
          end
          else
            }DrawText(TrackBitmap.Canvas.Handle, Track.Caption, Length(Track.Caption), T, Flags);

{

          if Comp = nil then
          begin
            if TrackType = ttVideo then
            begin
              Comp := VideoCompositions[VideoGroupProperty.Count - 1];
              R := Comp.OrgDisplayRect;

              R.Top    := R.Top - (Track.DragTargetIndex - VideoGroupProperty.Count + 1) * 19 + (Track.DragTargetIndex - VideoGroupProperty.Count + 1);
              R.Bottom := R.Top + 19;
            end
            else if TrackType = ttAudio then
            begin
              Comp := AudioCompositions[AudioGroupProperty.Count - 1];
              R := Comp.OrgDisplayRect;

              R.Top    := R.Bottom + (Track.DragTargetIndex - AudioGroupProperty.Count) * 19 - (Track.DragTargetIndex - AudioGroupProperty.Count) - 1;
              R.Bottom := R.Top + 19;
            end
            else Continue;
          end
          else
          begin
            R := Comp.OrgDisplayRect;
//            R.TopLeft     := Comp.ClientToParent(R.TopLeft);
//            R.BottomRight := Comp.ClientToParent(R.BottomRight);
          end;

{          if (R.Top >= Comp.Group.DisplayRect.Top) then
            Dec(R.Top, 1);

          if (R.Bottom <= Comp.Group.DisplayRect.Bottom) then
            Dec(R.Bottom, 1);  }

{          InflateRect(R, -1, -1);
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
{          T := R;
          InflateRect(T, -1, -1);
//          T.Right := R.Right;
          T.Bottom := R.Bottom;
          if (DragTargetComp <> nil) and (DragTargetComp.CompositionBar <> nil) and (DragTargetComp.CompositionBar.CompositionStyle = csExpand) then
          begin
            T.Bottom := T.Top + 15;
            if (T.Bottom > R.Bottom) then
              T.Bottom := R.Bottom;
          end;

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

{          //  Canvas.Font.Size := 7;
          Canvas.Brush.Style := bsClear;
          if MediaProperty <> nil then
            Canvas.TextRect(T, T.Left + 1, T.Top + 1, ExtractFileName(MediaProperty.FileName)); }


{          // Left Bar
          DrawBlendLine(TrackBitmap.Canvas, TrackRect.Left, TrackRect.Top, 1, TrackRect.Bottom - TrackRect.Top, clwhite, 0.3);

          // Right Bar
          TrackBitmap.Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;//$00828C8E;
          TrackBitmap.Canvas.MoveTo(TrackRect.Right - 1, TrackRect.Top);
          TrackBitmap.Canvas.LineTo(TrackRect.Right - 1, TrackRect.Bottom);}

          BitBlt(Bitmap.Canvas.Handle, R.Left, R.Top, TrackBitmap.Width, TrackBitmap.Height, TrackBitmap.Canvas.Handle, 0, 0, SRCCOPY);
        end;
      end;
    end;
  finally
    if FDragImage <> nil then FDragImage.Free;
    FDragImage := TImageList.CreateSize(Bitmap.Width, Bitmap.Height);
    FDragImage.AddMasked(Bitmap, clBtnFace);

    TrackBitmap.Free;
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
  CurX: Integer;
begin
  inherited DoStartDrag(DragObject);
//  exit;
//  GetCursorPos(P);
//  P := ScreenToClient(P);
{  GetCursorPos(A);
  A := FDragControl.ScreenToClient(A);  }
  F := GetFrameNumberFromXPos(FDragSourcePoint.X);
  FDragSourcePoint.X := GetXPosFromFrameNumber(F);

//  if FDragTracks.Count <= 0 then
//  begin
//    if SelectedTracks.Count <= 0 then exit;
//    FDragTracks.Assign(SelectedTracks);
    if FSelectedTrackList.Count <= 0 then exit;
    FDragTrackList.Assign(FSelectedTrackList);
//  end;

  FDragOrgRect := GetDragRect;
  CreateDragImage(FDragOrgRect);
  FDragSourceGroup := GetGroupAt(FDragSourcePoint.X, FDragSourcePoint.Y);
  FDragSourceComp := GetCompositionAt(FDragSourcePoint.X, FDragSourcePoint.Y);
  FDragTargetComp := GetCompositionAt(FDragSourcePoint.X, FDragSourcePoint.Y);
  FDragImage.SetDragImage(0, FDragSourcePoint.X - FDragOrgRect.Left - FDragLeftOffet, FDragSourcePoint.Y - FDragOrgRect.Top);

  FDragImage.BeginDrag(FDragControl.Handle, FDragSourcePoint.X, FDragSourcePoint.Y);
//  FDragX := FDragImage.GetHotSpot.X;

//  FDragSourcePoint := P;//Point(X, Y);
  FDragTargetPoint := FDragSourcePoint;//Point(X, Y);
//  Screen.Cursor := crDrag;
//  ShowCursor(True);

    FDragHotSpotX := FDragTargetPoint.X;
    FDragXPos := CompositionBarProperty.Width + FDragOrgRect.Left + 1;
    FDragSplitXPos := 0;
    FDragFrames := 0;
    FDragSaveHotSpotX := 0;

//    DrawDragLineNext;

//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FDragTracking := True;
  FDragTrackPossible := False;
  FDragAccept := True;
          FDragStart := True;
end;

procedure TWMTimeLine.DoDragEnter(Source: TObject; X, Y: Integer);
var
  I, J, F: Integer;
  Track, DragTrack: TTrack;
  R, T, O: TRect;
  Comp: TComposition;
  P, A: TPoint;
  MovingFrames: Integer;
begin
//  if FDragTrackList.Count <= 0 then exit;
    if FSelectedTrackList.Count <= 0 then exit;
    FDragTrackList.Assign(FSelectedTrackList);

{  P := Point(X, Y);
  F := GetFrameNumberFromXPos(P.X);
  P.X := GetXPosFromFrameNumber(F);

      // 스크롤 시 드래깅 중이면 드래깅 프레임 수 조정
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
      end; }

  if (FDragImage = nil) then
  begin
  FDragOrgRect := GetDragRect;
  CreateDragImage(FDragOrgRect);

  FDragSourceGroup := GetGroupAt(P.X, P.Y);
  FDragSourceComp := GetCompositionAt(P.X, P.Y);
  FDragTargetComp := GetCompositionAt(P.X, P.Y);
  DrawRailPrev;
  FDragImage.SetDragImage(0, P.X - FDragOrgRect.Left - FDragLeftOffet, P.Y - FDragOrgRect.Top);
  FDragImage.BeginDrag(FDragControl.Handle, P.X, P.Y);
  DrawRailNext;
//  FDragX := FDragImage.GetHotSpot.X;

  FDragSourcePoint := P;//Point(X, Y);
  FDragTargetPoint := P;//Point(X, Y);
//  Screen.Cursor := crDrag;
//  ShowCursor(True);

    FDragHotSpotX := P.X;
    FDragXPos := CompositionBarProperty.Width + FDragOrgRect.Left + 1;
    FDragSplitXPos := 0;
    FDragFrames := 0;
    FDragSaveHotSpotX := 0;

//    DrawDragLineNext;

//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FDragTracking := True;
  FDragTrackPossible := False;
  FDragAccept := True;
  end;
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
  NewLineXPos: Integer;
  HitTests: THitTests;
  CurX, S: Integer;

  procedure DoDragSplitterRight(X, Y: Integer; ATrack: TTrack);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
  begin
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    for I := 0 to 3 do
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
        3:
          begin
            XPos  := GetXPosFromFrameNumber(0);
            Frame := 0;
          end;
        else exit;
      end;

      if Inrange(D.Left, XPos - SnapSize, XPos - 1) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
        FDragFrames := Frame - ATrack.InPoint;
        FDragXPos := XPos;
        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
          FDragSplitXPos := XPos;
        exit;
      end
      else if Inrange(D.Right, XPos - SnapSize, XPos - 1) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
        FDragFrames := Frame - ATrack.OutPoint;
        FDragXPos := XPos;
        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
          FDragSplitXPos := XPos;
        exit;
      end;
    end;
  end;

  procedure DoDragSplitterLeft(X, Y: Integer; ATrack: TTrack);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
  begin
//      GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(FDragImage.GetHotSpot.X - HorzScrollPosition);

    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    // Chekcking 0 Frame
    XPos := GetXPosFromFrameNumber(0);
    if (D.Left <= XPos) then //FDragImage.GetHotSpot.X - HorzScrollPosition) then
    begin
      FDragHotSpotX := {FDragImage.GetHotSpot.X - HorzScrollPosition;//} XPos + (FDragSourcePoint.X - O.Left);
//      FDragFrames := 0;// - ATrack.InPoint;
      FDragXPos := XPos;
      if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
        FDragSplitXPos := XPos;
  //    GetParentForm(Self).Caption := IntToStr(FDragHotSpotX) + ' : ' + IntToStr(FDragFrames) + ' : ' + IntToStr(FDragXPos);
      exit;
    end;

    for I := 0 to 3 do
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
        3:
          begin
            XPos  := GetXPosFromFrameNumber(0);
            Frame := 0;
          end;
        else exit;
      end;

      if Inrange(D.Left, XPos + 1, XPos + SnapSize) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
        FDragFrames := Frame - ATrack.InPoint;
        FDragXPos := XPos;
        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
          FDragSplitXPos := XPos;
        exit;
      end
      else if Inrange(D.Right, XPos + 1, XPos + SnapSize) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
        FDragFrames := Frame - ATrack.OutPoint;
        FDragXPos := XPos;
        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
          FDragSplitXPos := XPos;
        exit;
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

    if Inrange(D.Left, R.Left - SnapSize, R.Left - 1) then
    begin
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.InPoint - ATrack.InPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Left, R.Right - SnapSize, R.Right - 1) then
    begin
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.OutPoint - ATrack.InPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionHead <> nil) and Inrange(D.Left, BTrack.TransitionHead.DisplayRect.Right - SnapSize, BTrack.TransitionHead.DisplayRect.Right - 1) then
    begin
      R := BTrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.InPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionTail <> nil) and Inrange(D.Left, BTrack.TransitionTail.DisplayRect.Left - SnapSize, BTrack.TransitionTail.DisplayRect.Left - 1) then
    begin
      R := BTrack.TransitionTail.DisplayRect;
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.OutPoint - BTrack.TransitionTail.Duration - ATrack.InPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Right, R.Left - SnapSize, R.Left - 1) then
    begin
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.InPoint - ATrack.OutPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Right, R.Right - SnapSize, R.Right - 1) then
    begin
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.OutPoint - ATrack.OutPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionHead <> nil) and Inrange(D.Right, BTrack.TransitionHead.DisplayRect.Right - SnapSize, BTrack.TransitionHead.DisplayRect.Right - 1) then
    begin
      R := BTrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.OutPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionTail <> nil) and Inrange(D.Right, BTrack.TransitionTail.DisplayRect.Left - SnapSize, BTrack.TransitionTail.DisplayRect.Left - 1) then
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

    if Inrange(D.Left, R.Left + 1, R.Left + SnapSize) then
    begin
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.InPoint - ATrack.InPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Left, R.Right + 1, R.Right + SnapSize) then
    begin
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.OutPoint - ATrack.InPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionHead <> nil) and Inrange(D.Left, BTrack.TransitionHead.DisplayRect.Right + 1, BTrack.TransitionHead.DisplayRect.Right + SnapSize) then
    begin
      R := BTrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.InPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionTail <> nil) and Inrange(D.Left, BTrack.TransitionTail.DisplayRect.Left + 1, BTrack.TransitionTail.DisplayRect.Left + SnapSize) then
    begin
      R := BTrack.TransitionTail.DisplayRect;
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
      FDragFrames := BTrack.OutPoint - BTrack.TransitionTail.Duration - ATrack.InPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Right, R.Left + 1, R.Left + SnapSize) then
    begin
      FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.InPoint - ATrack.OutPoint;
      FDragXPos := R.Left;
    end
    else if Inrange(D.Right, R.Right + 1, R.Right + SnapSize) then
    begin
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.OutPoint - ATrack.OutPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionHead <> nil) and Inrange(D.Right, BTrack.TransitionHead.DisplayRect.Right + 1, BTrack.TransitionHead.DisplayRect.Right + SnapSize) then
    begin
      R := BTrack.TransitionHead.DisplayRect;
      FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
      FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.OutPoint;
      FDragXPos := R.Right;
    end
    else if (BTrack.TransitionTail <> nil) and Inrange(D.Right, BTrack.TransitionTail.DisplayRect.Left + 1, BTrack.TransitionTail.DisplayRect.Left + SnapSize) then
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
  if (FDragTargetPoint.X = X) and (FDragTargetPoint.Y = Y) then exit;

//  if CanDrop then
  begin
{    if (FDragImage <> nil) then
    begin
      DrawRailPrev;
      FDragImage.ShowDragImage;
      DrawRailNext;
    end;}

      F := GetFrameNumberFromXPos(X);
//  GetParentForm(Self).Caption := IntToStr(F) + ' : ' + IntToStr(FDragX) + ' : ' +
//                                                       IntToStr(GetFrameNumberFromXPos(FDragX)) + ' : ' +
//                                                       IntToStr(GetFrameNumberFromXPos(FDragX + FDragLeftOffet)) + ' : ' +
//                                                       IntToStr(GetFrameNumberFromXPos(FDragX - FDragRightOffset));

//    FDragImage.BeginDrag(Handle, X, Y);
//    DrawRailPrev;
//    FDragImage.ShowDragImage;
//    DrawRailNext;
//      if (FDragSaveHotSpotX <> 0) then
//      begin
//      DrawDragLineNext;
//      end;
    Comp := GetCompositionAt(X, Y);
//  GetParentForm(Self).Caption := IntToStr(Comp.Index) + ' : ' + IntToStr(FDragTargetComp.Index);
    if Comp = nil then
    begin
      CompBar := GetCompositionBarAt(X, Y);
      if CompBar <> nil then
        if CompBar.GroupBar is TVideoGroupBar then Comp := VideoCompositions[CompBar.Index]
        else if CompBar.GroupBar is TAudioGroupBar then Comp := AudioCompositions[CompBar.Index]
        else if CompBar.GroupBar is TDataGroupBar then Comp := DataCompositions[CompBar.Index];
    end;
    if (FDragTargetComp <> Comp) then
    begin
      HitTests := GetHitTestInfoAt(X, Y);
      // Video
      if (htVideoBarBlank in HitTests) or (htVideoCompBar in HitTests) or
         (htVideoBlank in HitTests) or (htVideoComp in HitTests) then
      begin
        MinComp := GetDragMinVideoComp;
        if (FDragSourceComp <> nil) and (FDragSourceComp is TVideoComposition) then
          Gap := GetDragGapComp(FDragSourceComp, Comp)
        else
          Gap := GetDragGapComp(MinComp, Comp);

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
        if (FDragSourceComp <> nil) and (FDragSourceComp is TAudioComposition) then
          Gap := GetDragGapComp(FDragSourceComp, Comp)
        else
          Gap := GetDragGapComp(MinComp, Comp);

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
      end
      // Data
      else if (htDataBarBlank in HitTests) or (htDataCompBar in HitTests) or
              (htDataBlank in HitTests) or (htDataComp in HitTests) then
      begin
        MinComp := GetDragMinDataComp;
        if (FDragSourceComp <> nil) and (FDragSourceComp is TDataComposition) then
          Gap := GetDragGapComp(FDragSourceComp, Comp)
        else
          Gap := GetDragGapComp(MinComp, Comp);

        for I := 0 to FDragTrackList.Count - 1 do
        begin
          Track := FDragTrackList[I];
          if Track.TrackType = ttData then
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

    if (Moved) or (FDragReCreateImage) then
    begin
//      FDragImage.HideDragImage;
      if FDragReCreateImage then FDragReCreateImage := False;

//      if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
//        DrawDragLinePrev;

      F := GetFrameNumberFromXPos(X);

        if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX > 0) then
        begin
        DrawDragLinePrev;
        end;

    DrawRailPrev;
      HotSpotX := FDragImage.GetHotSpot.X;
      FDragOrgRect := GetDragRect;

      FDragImage.EndDrag;
      FDragImage.Free;
      FDragImage := nil;

      CreateDragImage(FDragOrgRect);

{      for I := 0 to FDragTrackList.Count - 1 do
      begin
        DragTrack := FDragTrackList[I];
        DragTrack.FDragInPoint   := DragTrack.InPoint + FDragFrames;
        DragTrack.FDragOutPoint  := DragTrack.OutPoint + FDragFrames;

        if DragTrack.FDragInPoint < 0 then
        begin
          DragTrack.FDragInPoint  := 0;
          DragTrack.FDragOutPoint := DragTrack.FDragInPoint + DragTrack.Duration;
        end;
      end; }

      if (FDragLeftOffet <= 0) then
      begin
        FDragImage.SetDragImage(0, HotSpotX, Y - FDragOrgRect.Top);
        FDragImage.BeginDrag(FDragControl.Handle, FDragHotSpotX, Y);
      end
      else
      begin
        FDragImage.SetDragImage(0, GetXPosFromFrameNumber(F) - FDragOrgRect.Left - FDragLeftOffet, Y - FDragOrgRect.Top);
        FDragImage.BeginDrag(FDragControl.Handle, GetXPosFromFrameNumber(F), Y);
      end;
    DrawRailNext;
      if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
      begin
      DrawDragLineNext;
      end;
//      FDragImage.DragMove(FDragHotSpotX, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
//      FDragImage.ShowDragImage;

//      GetParentForm(Self).Caption := IntToStr(X);// + ' : ' + IntToStr(FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPosition);
{      if X <= CompositionBarProperty.Width + HotSpotX then FDragImage.BeginDrag(FDragControl.Handle, CompositionBarProperty.Width + HotSpotX + 1, Y)
      else FDragImage.BeginDrag(FDragControl.Handle, GetXPosFromFrameNumber(F), Y); }
{      if X < FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPosition then
         FDragImage.BeginDrag(FDragControl.Handle, FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPosition, Y)
      else} //FDragImage.BeginDrag(FDragControl.Handle, GetXPosFromFrameNumber(F), Y);
//      FDragHotSpotX := 0;
//      FDragSaveHotSpotX := 0;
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
       (TimeZoneProperty.Snap) and
       {(X - FDragSourcePoint.X >= TimeZoneProperty.FrameGap) and }(X > FDragTargetPoint.X) then
    begin
      if (FDragHotSpotX = 0) or
         ((X >= FDragImage.GetHotSpot.X - HorzScrollPosition - SnapSize) and (X - FDragHotSpotX > SnapSize)) or
         ((X < FDragImage.GetHotSpot.X - HorzScrollPosition) and (FDragSaveHotSpotX <> FDragHotSpotX)) then
      begin
        if FDragSaveHotSpotX > 0 then
        begin
        DrawDragLinePrev;
        end;
        if FDragHotSpotX > 0 then
        begin
          FDragTargetPoint := Point(FDragHotSpotX, Y);
        end;
        FDragHotSpotX := 0;
        for I := 0 to FDragTrackList.Count - 1 do
        begin
          Track := FDragTrackList[I];

          DoDragSplitterRight(X, Y, Track);
          if FDragHotSpotX > 0 then break;

          for J := 0 to VideoGroupProperty.Count - 1 do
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

          for J := 0 to AudioGroupProperty.Count - 1 do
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

          for J := 0 to DataGroupProperty.Count - 1 do
          begin
            Comp := DataCompositions[J];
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
         ((X >= FDragImage.GetHotSpot.X - HorzScrollPosition - SnapSize) and (FDragHotSpotX - X > SnapSize)) or
         ((X < FDragImage.GetHotSpot.X - HorzScrollPosition) and (FDragSaveHotSpotX <> FDragHotSpotX)) then
      begin
        if FDragSaveHotSpotX > 0 then
        begin
        DrawDragLinePrev;
        end;
        if FDragHotSpotX > 0 then
        begin
        FDragTargetPoint := Point(FDragHotSpotX, Y);
        end;
        FDragHotSpotX := 0;
        for I := 0 to FDragTrackList.Count - 1 do
        begin
          Track := FDragTrackList[I];

          DoDragSplitterLeft(X, Y, Track);
          if FDragHotSpotX > 0 then break;

          for J := 0 to VideoGroupProperty.Count - 1 do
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

          for J := 0 to AudioGroupProperty.Count - 1 do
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

          for J := 0 to DataGroupProperty.Count - 1 do
          begin
            Comp := DataCompositions[J];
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

//    GetParentForm(Self).Caption := IntToStr(FDragHotSpotX) + ' : ' + IntToStr(X);
//      GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(FDragTargetPoint.X) + ' : ' + IntToStr(FDragHotSpotX);
{    if X >= FDragImage.GetHotSpot.X then }
//    else F := 1;
    if not (TimeZoneProperty.Snap) or (FDragHotSpotX <= 0) then
    begin
    DrawRailPrev;
      if X <= FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPosition then
      begin
        F := GetFrameNumberFromXPos(FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPosition);
        FDragImage.DragMove(FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPosition, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      end
      else
      begin
        F := GetFrameNumberFromXPos(X);
      FDragImage.DragMove(GetXPosFromFrameNumber(F), FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      end;
      DrawRailNext;
//      MovingFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);
      FDragFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);
//    GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(MovingFrames);



//      F := GetFrameNumberFromXPos(X);
//      MovingFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);

      LeftLimit := False;
      SubFrames := 0;
      for I := 0 to FDragTrackList.Count - 1 do
      begin
//        if (LeftLimit) then Continue;

        DragTrack := FDragTrackList[I];
//        DragTrack.FDragInPoint   := DragTrack.InPoint + MovingFrames - SubFrames;
//        DragTrack.FDragOutPoint  := DragTrack.OutPoint + MovingFrames - SubFrames;
        DragTrack.FDragInPoint   := DragTrack.InPoint + FDragFrames - SubFrames;
        DragTrack.FDragOutPoint  := DragTrack.OutPoint + FDragFrames - SubFrames;
      GetParentForm(Self).Caption := IntToStr(DragTrack.FDragInPoint) + ' : ' + IntToStr(DragTrack.FDragOutPoint);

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
        FDragImage.DragMove(FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPosition, FDragOrgRect.Top + FDragImage.GetHotSpot.Y)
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
    DrawRailPrev;
      // DragMove를 2번 해줘야 맨 왼쪽의 라인이 겹치지 않음
//      if (FDragSaveHotSpotX <> 0) then
//      begin
//        DrawDragLinePrev;
//      end;
{      if FDragHotSpotX < FDragImage.GetHotSpot.X then
      begin
        FDragImage.DragMove(FDragImage.GetHotSpot.X, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
  //      FDragXPos := BarWidth + 1;
      end
      else }FDragImage.DragMove(FDragHotSpotX, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
    DrawRailNext;
      if (FDragHotSpotX <> 0) then
      begin
      DrawDragLineNext;
      end;
//    GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(FDragHotSpotX);
//      if (FDragSaveHotSpotX <> 0) then
//      begin
//        DrawDragLinePrev;
//      end;
{      if FDragHotSpotX < FDragImage.GetHotSpot.X then FDragImage.DragMove(FDragImage.GetHotSpot.X, FDragOrgRect.Top + FDragImage.GetHotSpot.Y)
      else }//FDragImage.DragMove(FDragHotSpotX, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
//      GetParentForm(Self).Caption := IntToStr(FrameNumber) + ' : ' + IntToStr(DragTrack.FDragOutPoint) + ' : ' + IntToStr(FDragHotSpotX);
    end;
    FDragSaveHotSpotX := FDragHotSpotX;
    FDragTargetPoint := Point(X, Y);

//    exit;
//  end
//  else
//  begin
//{    if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX > 0) then
//    begin
//      DrawDragLinePrev;
////      FDragHotSpotX := 0;
//      FDragSaveHotSpotX := 0;
//    end;
//    if FDragImage <> nil then
//    begin
//      DrawRailPrev;
//      FDragImage.HideDragImage;
//      DrawRailNext;
//    end; }
////    FDragReCreateImage := True;
  end;
    FDragTargetPoint := Point(X, Y);

  if X < CompositionBarProperty.Width + 1 then
    NewLineXPos := CompositionBarProperty.Width + 1// + HorzScrollPosition
  else if X > TimeZone.ClientWidth + CompositionBarProperty.Width - 1 then
    NewLineXPos := TimeZone.ClientWidth + CompositionBarProperty.Width - 1
  else NewLineXPos := X;
  DrawLinePrev;
  FLineXPos := NewLineXPos;
  DrawLineNext;
end;

procedure TWMTimeLine.DoDragDrop(Source: TObject; X, Y: Integer);
var
  I, J: Integer;
  TargetTrack, SubTrack, DragTrack: TTrack;
  Comp: TComposition;
begin
  if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX > 0) then
    DrawDragLinePrev;

  BeginUpdateCompositions;
  try
    // 드래그한 트랙 추가
    for I := FDragTrackList.Count - 1 downto 0 do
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
              TargetTrack.Changed(False);

              SubTrack.FInPoint     := DragTrack.DragOutPoint;
              SubTrack.FDragInPoint := DragTrack.DragOutPoint;
              SubTrack.FDuration    := SubTrack.OutPoint - SubTrack.InPoint;
              SubTrack.Changed(False);
            end
            else if (DragTrack.DragInPoint > TargetTrack.InPoint) and
                    (DragTrack.DragInPoint < TargetTrack.OutPoint) then
            begin
              TargetTrack.FOutPoint     := DragTrack.DragInPoint;
              TargetTrack.FDragOutPoint := DragTrack.DragInPoint;
              TargetTrack.FDuration     := TargetTrack.OutPoint - TargetTrack.InPoint;
              TargetTrack.Changed(False);
            end
            else if (DragTrack.DragOutPoint < TargetTrack.OutPoint) and
                    (DragTrack.DragOutPoint > TargetTrack.InPoint) then
            begin
              TargetTrack.FInPoint     := DragTrack.DragOutPoint;
              TargetTrack.FDragInPoint := DragTrack.DragOutPoint;
              TargetTrack.FDuration    := TargetTrack.OutPoint - TargetTrack.InPoint;
              TargetTrack.Changed(False);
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
              SubTrack.Changed(False);
              break;
            end;
          end;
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
          SubTrack.Changed(False);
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
        begin
          if DragTrack.DragTargetIndex > VideoGroupProperty.Count - 1 then
          begin
            for J := VideoGroupProperty.Count to DragTrack.DragTargetIndex do
            begin
{              if (ScrollType = ssMetro) and (FVideoVertScroll <> nil) then
                VideoVertScroll.FScrollPos := VideoVertScroll.FScrollPos + CompositionBarProperty.CaptionHeight - 1
              else }
                VideoGroup.FVertScrollPosition := VideoGroup.FVertScrollPosition + CompositionBarProperty.CaptionHeight - 1;

              SetScrollPos(VideoGroup.Handle, SB_VERT, VideoGroup.FVertScrollPosition, False);
              Comp := AddVideoComposition;
              if Comp.CompositionBar <> nil then
                Comp.CompositionBar.CompositionStyle := csCollapse;
            end;
            Repaint;
          end;
          Comp := VideoCompositions[DragTrack.DragTargetIndex];
        end
        else if DragTrack.TrackType = ttAudio then
        begin
          if DragTrack.DragTargetIndex > AudioGroupProperty.Count - 1 then
          begin
            for J := AudioGroupProperty.Count to DragTrack.DragTargetIndex do
            begin
              Comp := AddAudioComposition;
              if Comp.CompositionBar <> nil then
                Comp.CompositionBar.CompositionStyle := csCollapse;
            end;
            Repaint;
          end;
          Comp := AudioCompositions[DragTrack.DragTargetIndex];
        end
        else if DragTrack.TrackType = ttData then
        begin
          if DragTrack.DragTargetIndex > DataGroupProperty.Count - 1 then
          begin
            for J := DataGroupProperty.Count to DragTrack.DragTargetIndex do
            begin
              Comp := AddDataComposition;
              if Comp.CompositionBar <> nil then
                Comp.CompositionBar.CompositionStyle := csCollapse;
            end;
            Repaint;
          end;
          Comp := DataCompositions[DragTrack.DragTargetIndex];
        end;

        if Comp <> nil then
        begin
  //        if Comp.CompositionBar <> nil then Comp.CompositionBar.CompositionStyle := csCollapse;
          SubTrack := Comp.Tracks.Add;
          SubTrack.Assign(DragTrack);

          SubTrack.FOrgInPoint       := DragTrack.OrgInPoint + (DragTrack.DragInPoint - DragTrack.InPoint);
          SubTrack.FOrgOutPoint      := DragTrack.OrgOutPoint + (DragTrack.DragOutPoint - DragTrack.OutPoint);
          SubTrack.FInPoint          := DragTrack.DragInPoint;
          SubTrack.FOutPoint         := DragTrack.DragOutPoint;
          SubTrack.FDragInPoint      := DragTrack.DragInPoint;
          SubTrack.FDragOutPoint     := DragTrack.DragOutPoint;
          SubTrack.FDragSourceComp   := Comp;
          SubTrack.FDragTargetComp   := Comp;
          SubTrack.FDragTargetIndex  := Comp.Index;
          SubTrack.Changed(False);
  //        SubTrack.Selected          := True;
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

    for I := 0 to VideoGroupProperty.Count - 1 do
    begin
      Comp := VideoCompositions[I];
      for J := 0 to Comp.Tracks.Count - 1 do
      begin
        SubTrack := Comp.Tracks[J];
        if not IsEqualGUID(SubTrack.LinkedTrackGUID, GUID_NULL) then SubTrack.LinkedTrack := FindTrackByGUID(SubTrack.LinkedTrackGUID);
      end;
    end;

    for I := 0 to AudioGroupProperty.Count - 1 do
    begin
      Comp := AudioCompositions[I];
      for J := 0 to Comp.Tracks.Count - 1 do
      begin
        SubTrack := Comp.Tracks[J];
        if not IsEqualGUID(SubTrack.LinkedTrackGUID, GUID_NULL) then SubTrack.LinkedTrack := FindTrackByGUID(SubTrack.LinkedTrackGUID);
      end;
    end;

    for I := 0 to DataGroupProperty.Count - 1 do
    begin
      Comp := DataCompositions[I];
      for J := 0 to Comp.Tracks.Count - 1 do
      begin
        SubTrack := Comp.Tracks[J];
        if not IsEqualGUID(SubTrack.LinkedTrackGUID, GUID_NULL) then SubTrack.LinkedTrack := FindTrackByGUID(SubTrack.LinkedTrackGUID);
      end;
    end;
  finally
    EndUpdateCompositions;
  end;

//  TimeZone.Repaint;
//  Invalidate;
//  ViewAreaRepaint;
//  DrawRailNext;
//DrawRail;
  if Assigned(FOnTrackDragDropEvent) then FOnTrackDragDropEvent(Self, Source, X, Y);
end;

procedure TWMTimeLine.DoDragCancel(Source: TObject; X, Y: Integer);
var
  I: Integer;
  DragTrack: TTrack;
begin
  if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX > 0) then
    DrawDragLinePrev;

  BeginUpdateCompositions;
  try
    for I := 0 to FDragTrackList.Count - 1 do
    begin
      DragTrack := FDragTrackList[I];
      DragTrack.FDragInPoint := DragTrack.InPoint;
      DragTrack.FDragOutPoint := DragTrack.OutPoint;
      DragTrack.Changed(False);
    end;
  finally
    EndUpdateCompositions;
  end;
  
  if Assigned(FOnTrackDragCancelEvent) then FOnTrackDragCancelEvent(Self, Source, X, Y);
end;

procedure TWMTimeLine.DoDragLeave(Source: TObject; X, Y: Integer);
begin
//  FDragTrackPossible := False;

  if (FDragImage <> nil) then
  begin
//    FDragImage.HideDragImage;// EndDrag;
//    FDragImage.Free;
//    FDragImage := nil;
  end;

//  FDragSourceComp := nil;
//  FDragTargetComp := nil;
//  ShowCursor(False);
end;

procedure TWMTimeLine.DoEndDrag(Target: TObject; X, Y: Integer);
var
  I: Integer;
  DragTrack: TTrack;
begin
  inherited DoEndDrag(Target, X, Y);

  for I := 0 to FDragTrackList.Count - 1 do
  begin
    DragTrack := FDragTrackList[I];
    DragTrack.FDragSourceComp := DragTrack.Composition;
    DragTrack.FDragTargetComp := DragTrack.Composition;
  end;
//  if Assigned(FHorzScrollThread) and not (FHorzScrollThread.Suspended) then FHorzScrollThread.Suspend;

//  Invalidate; // Cancel 시 잔상 처리
  FDragTrackPossible := False;

  if FDragImage <> nil then
  begin
    FDragImage.EndDrag;
    FDragImage.Free;
    FDragImage := nil;
  end;

  FDragSourceGroup := nil;
  FDragSourceComp := nil;
  FDragTargetComp := nil;

  FDragTrackList.Clear;
//  ShowCursor(False);

  FDragSaveHotSpotX := 0;
  FDragHotSpotX := 0;
  FDragXPos := 0;
  FDragSplitXPos := 0;
  FDragFrames := 0;

  FLeftClicked := False;

  FDragTracking := False;

  DrawRail;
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
{  Accept := ((Accept) and
            ((htVideoComp in HitTests) or
             (htAudioComp in HitTests) or
             (htVideoBlank in HitTests) or
             (htAudioBlank in HitTests) or
             (htVideoCompBar in HitTests) or
             (htAudioCompBar in HitTests) or
             (htVideoBarBlank in HitTests) or
             (htAudioBarBlank in HitTests) or
             (htGroupBarVertSplit in HitTests) or
             (htGroupVertSplit in HitTests)));// or }
//             (FDragSourceComp <> nil)));
  Accept := (Accept) and
            (FDragSourceComp <> nil) and
            (((FDragSourceComp is TVideoComposition) and (htVideoComp in HitTests) and (DestComp <> nil) and (DestComp.CompositionBar <> nil) and not (DestComp.CompositionBar.TrackLock)) or
             ((FDragSourceComp is TAudioComposition) and (htAudioComp in HitTests) and (DestComp <> nil) and (DestComp.CompositionBar <> nil) and not (DestComp.CompositionBar.TrackLock)) or
             ((FDragSourceComp is TDataComposition) and (htDataComp in HitTests) and (DestComp <> nil) and (DestComp.CompositionBar <> nil) and not (DestComp.CompositionBar.TrackLock)) or
             ((FDragSourceComp is TVideoComposition) and (htVideoBlank in HitTests)) or
             ((FDragSourceComp is TAudioComposition) and (htAudioBlank in HitTests)) or
             ((FDragSourceComp is TDataComposition) and (htDataBlank in HitTests)) or
             ((FDragSourceComp is TVideoComposition) and (htVideoCompBar in HitTests) and (DestCompBar <> nil) and not (DestCompBar.TrackLock)) or
             ((FDragSourceComp is TAudioComposition) and (htAudioCompBar in HitTests) and (DestCompBar <> nil) and not (DestCompBar.TrackLock)) or
             ((FDragSourceComp is TDataComposition) and (htDataCompBar in HitTests) and (DestCompBar <> nil) and not (DestCompBar.TrackLock)) or
             ((FDragSourceComp is TVideoComposition) and (htVideoBarBlank in HitTests)) or
             ((FDragSourceComp is TAudioComposition) and (htAudioBarBlank in HitTests)) or
             ((FDragSourceComp is TDataComposition) and (htDataBarBlank in HitTests)) or
             (htToLeft in HitTests) or (htToRight in HitTests));

  FDragAccept := Accept;           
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
    for I := 0 to VideoGroupProperty.Count - 1 do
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
    for I := 0 to AudioGroupProperty.Count - 1 do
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
    for I := 0 to DataGroupProperty.Count - 1 do
    begin
      Comp := DataCompositions[I];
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
end;

procedure TWMTimeLine.DoStartTrimTrack(X, Y: Integer);
var
  I, F: Integer;
  P: TPoint;
begin
{  for I := 0 to 5 do
  begin
    if FTrimTrackType = ttHead then FTrimTrack := GetTrackAt(X + I, Y)
    else FTrimTrack := GetTrackAt(X - I - 1, Y);
    if FTrimTrack <> nil then break;
  end; }

  P := Point(X, Y);
  if (FTrimTrack <> nil) then
  begin
{    if not (FTrimTrack.Selected) then
    begin
      TrackSeletedAll(False);
      TransitionSeletedAll(False);

      FTrimTrack.Selected := True;
    end; }
    if FTrimTrackType = ttHead then P.X := FTrimTrack.DisplayRect.Left
    else P.X := FTrimTrack.DisplayRect.Right;
  end;

  if FSelectedTrackList.Count <= 0 then exit;

  FDragTrackList.Assign(FSelectedTrackList);

  FDragSourceGroup := GetGroupAt(P.X, P.Y);
  FDragSourcePoint := P;
  FDragTargetPoint := P;

  FDragHotSpotX := P.X;
  FDragXPos := P.X;
    FDragSplitXPos := 0;
    FDragFrames := 0;
    FDragSaveHotSpotX :=0; //FDragHotSpotX;

//    if (TimeZoneProperty.Snap) then
//      DrawDragLineNext;

//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FTrimTracking := True;
  FTrimTrackPossible := False;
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
    HeadFrames, TailFrames, DragFrames: Integer;
  begin
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    if FTrimTrackType = ttHead then
    begin
{      // Chekcking 0 Frame
      XPos := GetXPosFromFrameNumber(0);
      if (X <= XPos + SnapSize) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
        FDragFrames := 0 - ATrack.InPoint;
        FDragXPos := XPos;
        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
          FDragSplitXPos := XPos;
        exit;
      end; }

{      // 2015-06-01 start, sb lee
      // 트랙의 길이를 줄일때 트랜지션의 총길이 보다 적게 줄일 수 없도록 검사
      HeadFrames := 0;
      if (ATrack.TransitionHead <> nil) then
        HeadFrames := ATrack.TransitionHead.Duration;

      TailFrames := 0;
      if (ATrack.TransitionTail <> nil) then
        TailFrames := ATrack.TransitionTail.Duration;

      DragFrames := GetFrameNumberFromXPos(X + SnapSize) - GetFrameNumberFromXPos(FDragSourcePoint.X);
      if ((ATrack.Duration - DragFrames) <= (HeadFrames + TailFrames)) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.OutPoint - (HeadFrames + TailFrames)) + (FDragSourcePoint.X - O.Left);;
        FDragFrames := ATrack.Duration - (HeadFrames + TailFrames);
        FDragXPos := GetXPosFromFrameNumber(ATrack.OutPoint - (HeadFrames + TailFrames));
        exit;
      end;
      // end }
    end
    else if (FTrimTrackType = ttTail) then
    begin
{      XPos := GetXPosFromFrameNumber(0);
      if (X <= XPos + SnapSize) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
        FDragFrames := 0 - ATrack.OutPoint;
        FDragXPos := XPos;
        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
          FDragSplitXPos := XPos;
        exit;
      end;  }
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
        if Inrange(X, XPos - SnapSize, XPos - 1) {and (ATrack.OrgInPoint <= FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
          FDragFrames := Frame - ATrack.InPoint;
          FDragXPos := XPos;
          if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
            FDragSplitXPos := XPos;
          break;
        end;
      end
      else if FTrimTrackType = ttTail then
      begin
        if Inrange(X, XPos - SnapSize, XPos - 1) {and (ATrack.OrgOutPoint > FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
          FDragFrames := Frame - ATrack.OutPoint;
          FDragXPos := XPos;
          if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
            FDragSplitXPos := XPos;
          break;
        end;
      end;
    end;
  end;

  procedure DoTrimSplitterLeft(X, Y: Integer; ATrack: TTrack);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
    HeadFrames, TailFrames, DragFrames: Integer;
  begin
    O := ATrack.DisplayRect;
    D := ATrack.DragRect;

    if FTrimTrackType = ttHead then
    begin
      // Chekcking 0 Frame
//      XPos := GetXPosFromFrameNumber(0);
//      if (X <= XPos + SnapSize) then
//      begin
//        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
//        FDragFrames := 0 - ATrack.InPoint;
//        FDragXPos := XPos;
//        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
//          FDragSplitXPos := XPos;
//        exit;
//      end;

      // 2015-06-01 start, sb lee
      // 트랙의 길이를 줄일때 트랜지션의 총길이 보다 적게 줄일 수 없도록 검사
//      HeadFrames := 0;
//      if (ATrack.TransitionHead <> nil) then
//        HeadFrames := ATrack.TransitionHead.Duration;
//
//      TailFrames := 0;
//      if (ATrack.TransitionTail <> nil) then
//        TailFrames := ATrack.TransitionTail.Duration;
//
//      DragFrames := GetFrameNumberFromXPos(FDragSourcePoint.X) - GetFrameNumberFromXPos(X - SnapSize);
//      if ((ATrack.Duration - DragFrames) <= (HeadFrames + TailFrames)) then
//      begin
//        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.InPoint + (HeadFrames + TailFrames)) + (FDragSourcePoint.X - O.Right);
//        FDragFrames := (HeadFrames + TailFrames) - ATrack.Duration;
//        FDragXPos := GetXPosFromFrameNumber(ATrack.InPoint + (HeadFrames + TailFrames));
//        exit;
//      end;
//      // end
    end
    else if (FTrimTrackType = ttTail) then
    begin
      // Chekcking 0 Frame
//      XPos := GetXPosFromFrameNumber(0);
//      if (X <= XPos + SnapSize) then
//      begin
//        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
//        FDragFrames := 0 - ATrack.OutPoint;
//        FDragXPos := XPos;
//        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
//          FDragSplitXPos := XPos;
//        exit;
//      end;

{      // 2015-06-01 start, sb lee
      // 트랙의 길이를 줄일때 트랜지션의 총길이 보다 적게 줄일 수 없도록 검사
      HeadFrames := 0;
      if (ATrack.TransitionHead <> nil) then
        HeadFrames := ATrack.TransitionHead.Duration;

      TailFrames := 0;
      if (ATrack.TransitionTail <> nil) then
        TailFrames := ATrack.TransitionTail.Duration;

      DragFrames := GetFrameNumberFromXPos(FDragSourcePoint.X) - GetFrameNumberFromXPos(X - SnapSize);
      if ((ATrack.Duration - DragFrames) <= (HeadFrames + TailFrames)) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.InPoint + (HeadFrames + TailFrames)) + (FDragSourcePoint.X - O.Right);
        FDragFrames := (HeadFrames + TailFrames) - ATrack.Duration;
        FDragXPos := GetXPosFromFrameNumber(ATrack.InPoint + (HeadFrames + TailFrames));
        exit;
      end;
      // end  }
    end;

    for I := 0 to 3 do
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
        3:
          begin
            XPos  := GetXPosFromFrameNumber(0);
            Frame := 0;
          end;
      end;

      if FTrimTrackType = ttHead then
      begin
        if Inrange(X, XPos + 1, XPos + SnapSize) {and (ATrack.OrgInPoint <= FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
          FDragFrames := Frame - ATrack.InPoint;
          FDragXPos := XPos;
          if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
            FDragSplitXPos := XPos;
          exit;
        end;
      end
      else if FTrimTrackType = ttTail then
      begin
        if Inrange(X, XPos + 1, XPos + SnapSize) {and (ATrack.OrgOutPoint > FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
          FDragFrames := Frame - ATrack.OutPoint;
          FDragXPos := XPos;
          if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
            FDragSplitXPos := XPos;
          exit;
        end;
      end;
    end;

    if FTrimTrackType = ttHead then
    begin
      // Chekcking 0 Frame
      XPos := GetXPosFromFrameNumber(0);
      if (X <= XPos) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
        FDragFrames := 0 - ATrack.InPoint;
        FDragXPos := XPos;
        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
          FDragSplitXPos := XPos;
        exit;
      end;
    end
    else if (FTrimTrackType = ttTail) then
    begin
      // Chekcking 0 Frame
      XPos := GetXPosFromFrameNumber(0);
      if (X <= XPos) then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
        FDragFrames := 0 - ATrack.OutPoint;
        FDragXPos := XPos;
        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
          FDragSplitXPos := XPos;
        exit;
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
        (ATrack = FTrimTrack) and InRange(X, GetXPosFromFrameNumber(ATrack.OrgInPoint) - SnapSize, GetXPosFromFrameNumber(ATrack.OrgInPoint) - 1) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.OrgInPoint) + (FDragSourcePoint.X - O.Left);
        FDragFrames := ATrack.OrgInPoint - ATrack.InPoint;
        FDragXPos := GetXPosFromFrameNumber(ATrack.OrgInPoint);
      end
      else if Assigned(ATrack.MediaProperty) and (ATrack.MediaProperty.MediaPropertyType <> mtImage) and
        (ATrack = FTrimTrack) and (X >= GetXPosFromFrameNumber(ATrack.OutPoint) - SnapSize) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.OutPoint) + (FDragSourcePoint.X - O.Left);
        FDragFrames := ATrack.OutPoint - ATrack.InPoint;
        FDragXPos := GetXPosFromFrameNumber(ATrack.OutPoint);
      end
      else if Inrange(X, R.Left - SnapSize, R.Left - 1) {and (ATrack.OrgInPoint <= BTrack.InPoint) }then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.InPoint - ATrack.InPoint;
        FDragXPos := R.Left;
      end
      else if Inrange(X, R.Right - SnapSize, R.Right - 1) {or ((ATrack = FTrimTrack) and (X >= R.Right - SnapSize))} {and (ATrack.OrgInPoint <= BTrack.OutPoint) }then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.OutPoint - ATrack.InPoint;
        FDragXPos := R.Right;
      end
      else if {(ATrack <> BTrack) and }(BTrack.TransitionHead <> nil) and Inrange(X, BTrack.TransitionHead.DisplayRect.Right - SnapSize, BTrack.TransitionHead.DisplayRect.Right - 1) then
      begin
        R := BTrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.InPoint;
        FDragXPos := R.Right;
      end
      else if {(ATrack <> BTrack) and }(BTrack.TransitionTail <> nil) and Inrange(X, BTrack.TransitionTail.DisplayRect.Left - SnapSize, BTrack.TransitionTail.DisplayRect.Left - 1) then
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
        (ATrack = FTrimTrack) and InRange(X, GetXPosFromFrameNumber(ATrack.OrgOutPoint) - SnapSize, GetXPosFromFrameNumber(ATrack.OrgOutPoint) - 1) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.OrgOutPoint) + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATrack.OrgOutPoint - ATrack.OutPoint;
        FDragXPos := GetXPosFromFrameNumber(ATrack.OrgOutPoint);
      end
      else if Inrange(X, R.Left - SnapSize, R.Left - 1) {and (ATrack.OrgOutPoint >= BTrack.InPoint) }then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.InPoint - ATrack.OutPoint;
        FDragXPos := R.Left;
      end
      else if Inrange(X, R.Right - SnapSize, R.Right - 1) {and (ATrack.OrgOutPoint >= BTrack.OutPoint) }then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.OutPoint - ATrack.OutPoint;
        FDragXPos := R.Right;
      end
      else if {(ATrack <> BTrack) and }(BTrack.TransitionHead <> nil) and Inrange(X, BTrack.TransitionHead.DisplayRect.Right - SnapSize, BTrack.TransitionHead.DisplayRect.Right - 1) then
      begin
        R := BTrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.OutPoint;
        FDragXPos := R.Right;
      end
      else if {(ATrack <> BTrack) and }(BTrack.TransitionTail <> nil) and Inrange(X, BTrack.TransitionTail.DisplayRect.Left - SnapSize, BTrack.TransitionTail.DisplayRect.Left - 1) then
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
{      if Assigned(ATrack.MediaProperty) and (ATrack.MediaProperty.MediaPropertyType <> mtImage) and
        (ATrack = FTrimTrack) and InRange(X, GetXPosFromFrameNumber(ATrack.OrgInPoint) + 1, GetXPosFromFrameNumber(ATrack.OrgInPoint) + SnapSize) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.OrgInPoint) + (FDragSourcePoint.X - O.Left);
        FDragFrames := ATrack.OrgInPoint - ATrack.InPoint;
        FDragXPos := GetXPosFromFrameNumber(ATrack.OrgInPoint);
      end
      else} if Inrange(X, R.Left + 1, R.Left + SnapSize) {and (ATrack.OrgInPoint <= BTrack.InPoint) }then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.InPoint - ATrack.InPoint;
        FDragXPos := R.Left;
      end
      else if Inrange(X, R.Right + 1, R.Right + SnapSize) {and (ATrack.OrgInPoint <= BTrack.OutPoint) }then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.OutPoint - ATrack.InPoint;
        FDragXPos := R.Right;
      end
      else if {(ATrack <> BTrack) and }(BTrack.TransitionHead <> nil) and Inrange(X, BTrack.TransitionHead.DisplayRect.Right + 1, BTrack.TransitionHead.DisplayRect.Right + SnapSize) then
      begin
        R := BTrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.InPoint;
        FDragXPos := R.Right;
      end
      else if {(ATrack <> BTrack) and }(BTrack.TransitionTail <> nil) and Inrange(X, BTrack.TransitionTail.DisplayRect.Left + 1, BTrack.TransitionTail.DisplayRect.Left + SnapSize) then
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
        (ATrack = FTrimTrack) and InRange(X, GetXPosFromFrameNumber(ATrack.OrgOutPoint) + 1, GetXPosFromFrameNumber(ATrack.OrgOutPoint) + SnapSize) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.OrgOutPoint) + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATrack.OrgOutPoint - ATrack.OutPoint;
        FDragXPos := GetXPosFromFrameNumber(ATrack.OrgOutPoint);
      end
      else if Assigned(ATrack.MediaProperty) and (ATrack.MediaProperty.MediaPropertyType <> mtImage) and
        (ATrack = FTrimTrack) and (X <= GetXPosFromFrameNumber(ATrack.InPoint) + SnapSize) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATrack.InPoint) + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATrack.InPoint - ATrack.OutPoint;
        FDragXPos := GetXPosFromFrameNumber(ATrack.InPoint);
      end
      else if Inrange(X, R.Left + 1, R.Left + SnapSize) {and (ATrack.OrgOutPoint >= BTrack.InPoint) }then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.InPoint - ATrack.OutPoint;
        FDragXPos := R.Left;
      end
      else if Inrange(X, R.Right + 1, R.Right + SnapSize) {and (ATrack.OrgOutPoint >= BTrack.OutPoint) }then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.OutPoint - ATrack.OutPoint;
        FDragXPos := R.Right;
      end
      else if {(ATrack <> BTrack) and }(BTrack.TransitionHead <> nil) and Inrange(X, BTrack.TransitionHead.DisplayRect.Right + 1, BTrack.TransitionHead.DisplayRect.Right + SnapSize) then
      begin
        R := BTrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := BTrack.InPoint + BTrack.TransitionHead.Duration - ATrack.OutPoint;
        FDragXPos := R.Right;
      end
      else if {(ATrack <> BTrack) and }(BTrack.TransitionTail <> nil) and Inrange(X, BTrack.TransitionTail.DisplayRect.Left + 1, BTrack.TransitionTail.DisplayRect.Left + SnapSize) then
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
//    if X <= CompositionBarProperty.Width then exit;
//    if X >= ClientWidth - FVertScrollWidth then exit;

{    if Abs(X - FDragSourcePoint.X) < TimeZoneProperty.FrameGap then
    else} if TimeZoneProperty.Snap and
       (X > FDragTargetPoint.X) then
    begin
      if (FDragHotSpotX = 0) or
         ((X >= CompositionBarProperty.Width) and (X - FDragHotSpotX > 1)) or
         ((FDragSaveHotSpotX <> FDragHotSpotX)) then
      begin
        if FDragSaveHotSpotX > 0 then
        begin
        DrawDragLinePrev;
        end;
        if FDragHotSpotX > 0 then
        begin
          FDragTargetPoint := Point(FDragHotSpotX, Y);
        end;
        FDragHotSpotX := 0;

//        DoTrimTrackRight(X, Y, FTrimTrack, FTrimTrack);
//        if FDragHotSpotX <= 0 then
          for I := 0 to FDragTrackList.Count - 1 do
          begin
            Track := FDragTrackList[I];

            for J := 0 to VideoGroupProperty.Count - 1 do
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

            for J := 0 to AudioGroupProperty.Count - 1 do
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

            for J := 0 to DataGroupProperty.Count - 1 do
            begin
              Comp := DataCompositions[J];
              for K := 0 to Comp.Tracks.Count - 1 do
              begin
  //              if not Comp.Tracks[K].Selected then
                DoTrimTrackRight(X, Y, Track, Comp.Tracks[K]);
                if FDragHotSpotX > 0 then break;
              end;
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;

            DoTrimSplitterRight(X, Y, Track);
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
         ((X >= CompositionBarProperty.Width) and (FDragHotSpotX - X > 1)) or
         ((FDragSaveHotSpotX <> FDragHotSpotX)) then
      begin
        if FDragSaveHotSpotX > 0 then
        begin
        DrawDragLinePrev;
        end;
        if FDragHotSpotX > 0 then
        begin
        FDragTargetPoint := Point(FDragHotSpotX, Y);
        end;
        FDragHotSpotX := 0;

//        DoTrimTrackLeft(X, Y, FTrimTrack, FTrimTrack);
//        if FDragHotSpotX <= 0 then
          for I := 0 to FDragTrackList.Count - 1 do
          begin
            Track := FDragTrackList[I];

            for J := 0 to VideoGroupProperty.Count - 1 do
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

            for J := 0 to AudioGroupProperty.Count - 1 do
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

            for J := 0 to DataGroupProperty.Count - 1 do
            begin
              Comp := DataCompositions[J];
              for K := 0 to Comp.Tracks.Count - 1 do
              begin
  //              if not Comp.Tracks[K].Selected then
                DoTrimTrackLeft(X, Y, Track, Comp.Tracks[K]);
                if FDragHotSpotX > 0 then break;
              end;
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;

            DoTrimSplitterLeft(X, Y, Track);
            if FDragHotSpotX > 0 then break;
          end;
      end;
//      else exit;
    end;

//    GetParentForm(Self).Caption := IntToStr(FDragHotSpotX) + ' : ' + IntToStr(X);

    if not (TimeZoneProperty.Snap) or (FDragHotSpotX <= 0) then
    begin
      F := GetFrameNumberFromXPos(X);
      FDragFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);
//    GetParentForm(Self).Caption := IntToStr(F) + ' : ' + IntToStr(GetFrameNumberFromXPos(FDragSourcePoint.X));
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
    end
//    GetParentForm(Self).Caption := IntToStr(FDragFrames) + ' : ' + IntToStr(GetFrameNumberFromXPos(FDragSourcePoint.X));
    else if TimeZoneProperty.Snap and (FDragHotSpotX <> FDragSaveHotSpotX) then
    begin
      DrawTrackTrimRect;
//      FDragXPos := NewTrimXPos;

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

      if (FDragHotSpotX <> 0) then
        DrawDragLineNext;
      DrawTrackTrimRect;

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
  if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX > 0) then
    DrawDragLinePrev;

  DrawTrackTrimRect;

  BeginUpdateCompositions;
  try
    for I := 0 to FDragTrackList.Count - 1 do
    begin
      TrimTrack := FDragTrackList[I];
      for J := TrimTrack.DragSourceComp.Tracks.Count - 1 downto 0 do
      begin
        SubTrack := TrimTrack.DragSourceComp.Tracks[J];
        if (SubTrack <> nil) and
           (SubTrack.Selected) and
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
        end;
      end;
    end;
  finally
    EndUpdateCompositions;
  end;

//  ViewAreaRepaint;
//  DrawRailNext;
//  Invalidate;
  if Assigned(FOnTrackTrimDropEvent) then FOnTrackTrimDropEvent(Self, X, Y);
end;

procedure TWMTimeLine.DoTrimTrackCancel(X, Y: Integer);
var
  I, J: Integer;
  TrimTrack, SubTrack: TTrack;
  HeadDuration, TailDuration: Integer;
begin
  if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX > 0) then
    DrawDragLinePrev;

  DrawTrackTrimRect;

  BeginUpdateCompositions;
  try
    for I := 0 to FDragTrackList.Count - 1 do
    begin
      TrimTrack := FDragTrackList[I];
      TrimTrack.FDragInPoint := TrimTrack.InPoint;
      TrimTrack.FDragOutPoint := TrimTrack.OutPoint;
      TrimTrack.Changed(False);
    end;
  finally
    EndUpdateCompositions;
  end;
  
  if Assigned(FOnTrackTrimCancelEvent) then FOnTrackTrimCancelEvent(Self, X, Y);
end;

procedure TWMTimeLine.DoEndTrimTrack(X, Y: Integer);
begin
  FDragSourceGroup := nil;

  FDragSaveHotSpotX := 0;
  FDragHotSpotX := 0;
  FDragXPos := 0;
  FDragSplitXPos := 0;
  FDragFrames := 0;

  FTrimTrackPossible := False;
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

  FDragSourceGroup := GetGroupAt(P.X, P.Y);
  FDragSourcePoint := P;
  FDragTargetPoint := P;

  FDragHotSpotX := P.X;
  FDragXPos := P.X;
    FDragSplitXPos := 0;
    FDragFrames := 0;
    FDragSaveHotSpotX := FDragHotSpotX;

    if (TimeZoneProperty.Snap) then
      DrawDragLineNext;

//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FTrimTransitioning := True;
  FTrimTransitionPossible := False;
  DrawTransitionTrimRect;
end;

procedure TWMTimeLine.DoTrimTransitionOver(X, Y: Integer);
var
  I, J, K: Integer;
  Comp: TComposition;
  Track, TrimTrack: TTrack;
  F: Integer;

  procedure DoTrimSplitterRight(X, Y: Integer; ATransition: TTransition);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
    HeadFrames, TailFrames, DragFrames: Integer;
  begin
    O := ATransition.DisplayRect;
    D := ATransition.DragRect;

{    if ATransition.TransitionType = trHead then
    begin
      // 2015-06-02 start, sb lee
      // Head 트랜지션의 길이를 늘릴때 트랙의 총길이 보다 많게 늘릴 수 없도록 검사
      TailFrames := 0;
      if (ATransition.Track.TransitionTail <> nil) then
        TailFrames := ATransition.Track.TransitionTail.Duration;

      DragFrames := GetFrameNumberFromXPos(X) - GetFrameNumberFromXPos(FDragSourcePoint.X);
      if ((ATransition.Track.Duration - TailFrames) <= DragFrames) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATransition.Track.OutPoint - TailFrames) + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATransition.Track.Duration - TailFrames;
        FDragXPos := GetXPosFromFrameNumber(ATransition.Track.OutPoint - TailFrames);
        exit;
      end;
    end
    else if ATransition.TransitionType = trTail then
    begin
      // 2015-06-02 start, sb lee
      // Tail 트랜지션의 길이를 줄일때 1 Frame 보다 작게 줄일 수 없도록 검사
      DragFrames := GetFrameNumberFromXPos(X) - GetFrameNumberFromXPos(FDragSourcePoint.X);
      if ((ATransition.Duration - DragFrames) <= 0) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATransition.Track.OutPoint - 1) + (FDragSourcePoint.X - O.Right);
        FDragFrames := 1 - ATransition.Duration;
        FDragXPos := GetXPosFromFrameNumber(ATransition.Track.OutPoint - 1);
        exit;
      end;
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

      if ATransition.TransitionType = trHead then
      begin
        if Inrange(X, XPos - SnapSize, XPos - 1) {and (ATransition.Track.OrgOutPoint > FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
          FDragFrames := Frame - (ATransition.Track.InPoint + ATransition.Duration);
          FDragXPos := XPos;
          if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
            FDragSplitXPos := XPos;
          break;
        end;
      end
      else if ATransition.TransitionType = trTail then
      begin
        if Inrange(X, XPos - SnapSize, XPos - 1) {and (ATransition.Track.OrgInPoint <= FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
          FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) - Frame;
          FDragXPos := XPos;
          if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
            FDragSplitXPos := XPos;
          break;
        end;
      end;
    end;
  end;

  procedure DoTrimSplitterLeft(X, Y: Integer; ATransition: TTransition);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
    HeadFrames, TailFrames, DragFrames: Integer;
  begin
    O := ATransition.DisplayRect;
    D := ATransition.DragRect;

    if ATransition.TransitionType = trHead then
    begin
      // Chekcking 0 Frame
      XPos := GetXPosFromFrameNumber(0);
      if (X <= XPos + SnapSize) {and (ATrack.OrgInPoint = 0) }then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
        FDragFrames := Frame - (ATransition.Track.InPoint + ATransition.Duration);
        FDragXPos := XPos;
        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
          FDragSplitXPos := XPos;
        exit;
      end;
    end
    else if ATransition.TransitionType = trTail then
    begin
      // Chekcking 0 Frame
      XPos := GetXPosFromFrameNumber(0);
      if (X <= XPos + SnapSize) {and (ATrack.OrgInPoint = 0) }then
      begin
        FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
        FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) - Frame;
        FDragXPos := XPos;
        if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
          FDragSplitXPos := XPos;
      end;
    end;

{    if ATransition.TransitionType = trHead then
    begin
      // 2015-06-02 start, sb lee
      // Head 트랜지션의 길이를 줄일때 1 Frame 보다 작게 줄일 수 없도록 검사
      DragFrames := GetFrameNumberFromXPos(FDragSourcePoint.X) - GetFrameNumberFromXPos(X);
      if ((ATransition.Duration - DragFrames) <= 0) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATransition.Track.InPoint + 1) + (FDragSourcePoint.X - O.Right);
        FDragFrames := 1 - ATransition.Duration;
        FDragXPos := GetXPosFromFrameNumber(ATransition.Track.InPoint + 1);
        exit;
      end;
    end
    else if ATransition.TransitionType = trTail then
    begin
      // 2015-06-02 start, sb lee
      // Tail 트랜지션의 길이를 늘릴때 트랙의 총길이 보다 많게 늘릴 수 없도록 검사
      HeadFrames := 0;
      if (ATransition.Track.TransitionHead <> nil) then
        HeadFrames := ATransition.Track.TransitionHead.Duration;

      DragFrames := GetFrameNumberFromXPos(FDragSourcePoint.X) - GetFrameNumberFromXPos(X);
      if ((ATransition.Track.Duration - HeadFrames) <= DragFrames) then
      begin
        FDragHotSpotX := GetXPosFromFrameNumber(ATransition.Track.InPoint + HeadFrames) + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATransition.Track.Duration - TailFrames;
        FDragXPos := GetXPosFromFrameNumber(ATransition.Track.InPoint + HeadFrames);
        exit;
      end;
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

      if ATransition.TransitionType = trHead then
      begin
        if Inrange(X, XPos + 1, XPos + SnapSize) {and (ATransition.Track.OrgOutPoint > FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
          FDragFrames := Frame - (ATransition.Track.InPoint + ATransition.Duration);
          FDragXPos := XPos;
          if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
            FDragSplitXPos := XPos;
          break;
        end;
      end
      else if ATransition.TransitionType = trTail then
      begin
        if Inrange(X, XPos + 1, XPos + SnapSize) {and (ATransition.Track.OrgInPoint <= FrameNumber)} then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
          FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) - Frame;
          FDragXPos := XPos;
          if (XPos = GetXPosFromFrameNumber(FrameNumber)) then
            FDragSplitXPos := XPos;
          break;
        end;
      end;
    end;
  end;

  procedure DoTrimTransitionRight(X, Y: Integer; ATransition: TTransition; ATrack: TTrack);
  var
    R, D, O: TRect;
  begin
    R := ATrack.DisplayRect;
    O := ATransition.DisplayRect;
    D := ATransition.DragRect;

    if ATransition.TransitionType = trHead then
    begin
      if Inrange(X, R.Left - SnapSize, R.Left - 1) then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATrack.InPoint - (ATransition.Track.InPoint + ATransition.Duration);
        FDragXPos := R.Left;
      end
      else if Inrange(X, R.Right - SnapSize, R.Right - 1) then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATrack.OutPoint - (ATransition.Track.InPoint + ATransition.Duration);
        FDragXPos := R.Right;
      end
      else if (ATrack.TransitionHead <> nil) and Inrange(X, ATrack.TransitionHead.DisplayRect.Right - SnapSize, ATrack.TransitionHead.DisplayRect.Right - 1) then
      begin
        R := ATrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := (ATrack.InPoint + ATrack.TransitionHead.Duration) -
                       (ATransition.Track.InPoint + ATransition.Duration);
        FDragXPos := R.Right;
      end
      else if (ATrack.TransitionTail <> nil) and Inrange(X, ATrack.TransitionTail.DisplayRect.Left - SnapSize, ATrack.TransitionTail.DisplayRect.Left - 1) then
      begin
        R := ATrack.TransitionTail.DisplayRect;
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := (ATrack.OutPoint - ATrack.TransitionTail.Duration) -
                       (ATransition.Track.InPoint + ATransition.Duration);
        FDragXPos := R.Left;
      end;
    end
    else if ATransition.TransitionType = trTail then
    begin
      if Inrange(X, R.Left - SnapSize, R.Left - 1) then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
        FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) - ATrack.InPoint;
        FDragXPos := R.Left;
      end
      else if Inrange(X, R.Right - SnapSize, R.Right - 1) then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) - ATrack.OutPoint;
        FDragXPos := R.Right;
      end
      else if (ATrack.TransitionHead <> nil) and Inrange(X, ATrack.TransitionHead.DisplayRect.Right - SnapSize, ATrack.TransitionHead.DisplayRect.Right - 1) then
      begin
        R := ATrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) -
                       (ATrack.InPoint + ATrack.TransitionHead.Duration);
        FDragXPos := R.Right;
      end
      else if (ATrack.TransitionTail <> nil) and Inrange(X, ATrack.TransitionTail.DisplayRect.Left - SnapSize, ATrack.TransitionTail.DisplayRect.Left - 1) then
      begin
        R := ATrack.TransitionTail.DisplayRect;
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
        FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) -
                       (ATrack.OutPoint - ATrack.TransitionTail.Duration);
        FDragXPos := R.Left;
      end;
    end;
  end;

  procedure DoTrimTransitionLeft(X, Y: Integer; ATransition: TTransition; ATrack: TTrack);
  var
    R, D, O: TRect;
  begin
    R := ATrack.DisplayRect;
    O := ATransition.DisplayRect;
    D := ATransition.DragRect;

    if ATransition.TransitionType = trHead then
    begin
      if Inrange(X, R.Left + 1, R.Left + SnapSize) then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATrack.InPoint - (ATransition.Track.InPoint + ATransition.Duration);
        FDragXPos := R.Left;
      end
      else if Inrange(X, R.Right + 1, R.Right + SnapSize) then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := ATrack.OutPoint - (ATransition.Track.InPoint + ATransition.Duration);
        FDragXPos := R.Right;
      end
      else if (ATrack.TransitionHead <> nil) and Inrange(X, ATrack.TransitionHead.DisplayRect.Right + 1, ATrack.TransitionHead.DisplayRect.Right + SnapSize) then
      begin
        R := ATrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Right);
        FDragFrames := (ATrack.InPoint + ATrack.TransitionHead.Duration) -
                       (ATransition.Track.InPoint + ATransition.Duration);
        FDragXPos := R.Right;
      end
      else if (ATrack.TransitionTail <> nil) and Inrange(X, ATrack.TransitionTail.DisplayRect.Left + 1, ATrack.TransitionTail.DisplayRect.Left + SnapSize) then
      begin
        R := ATrack.TransitionTail.DisplayRect;
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := (ATrack.OutPoint - ATrack.TransitionHead.Duration) -
                       (ATransition.Track.InPoint + ATransition.Duration);
        FDragXPos := R.Left;
{      end
      // 자신 트랙의 트랜지션 tail일 경우
      else if (ATransition.Track = ATrack) and (ATrack.TransitionTail <> nil) and Inrange(D.Right, ATrack.TransitionTail.DisplayRect.Left + 1, ATrack.TransitionTail.DisplayRect.Left + SnapSize) then
      begin
        R := ATrack.TransitionTail.DisplayRect;
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Right);
        FDragFrames := (ATrack.OutPoint - ATrack.TransitionHead.Duration) -
                       (ATransition.Track.InPoint + ATransition.Duration);
        FDragXPos := R.Left; }
      end;
    end
    else if ATransition.TransitionType = trTail then
    begin
      if Inrange(X, R.Left + 1, R.Left + SnapSize) then
      begin
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
        FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) - ATrack.InPoint;
        FDragXPos := R.Left;
      end
      else if Inrange(X, R.Right + 1, R.Right + SnapSize) then
      begin
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) - ATrack.OutPoint;
        FDragXPos := R.Right;
      end
      else if (ATrack.TransitionHead <> nil) and Inrange(X, ATrack.TransitionHead.DisplayRect.Right + 1, ATrack.TransitionHead.DisplayRect.Right + SnapSize) then
      begin
        R := ATrack.TransitionHead.DisplayRect;
        FDragHotSpotX := R.Right + (FDragSourcePoint.X - O.Left);
        FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) -
                       (ATrack.InPoint + ATrack.TransitionHead.Duration);
        FDragXPos := R.Right;
      end
      else if (ATrack.TransitionTail <> nil) and Inrange(X, ATrack.TransitionTail.DisplayRect.Left + 1, ATrack.TransitionTail.DisplayRect.Left + SnapSize) then
      begin
        R := ATrack.TransitionTail.DisplayRect;
        FDragHotSpotX := R.Left + (FDragSourcePoint.X - O.Left);
        FDragFrames := (ATransition.Track.OutPoint - ATransition.Duration) -
                       (ATrack.OutPoint - ATrack.TransitionHead.Duration);
        FDragXPos := R.Left;
      end;
    end;
  end;

begin
  // Left -> Right
  if (TimeZoneProperty.Snap) and (X > FDragTargetPoint.X) then
  begin
    if (FDragHotSpotX = 0) or
       ((X >= CompositionBarProperty.Width - SnapSize) and (X - FDragHotSpotX > SnapSize)) or
       ((FDragSaveHotSpotX <> FDragHotSpotX)) then
    begin
      if (FDragSaveHotSpotX > 0) then
      begin
      DrawDragLinePrev;
      end;
      if (FDragHotSpotX > 0) then
      begin
        FDragTargetPoint := Point(FDragHotSpotX, Y);
      end;
      FDragHotSpotX := 0;

      DoTrimSplitterRight(X, Y, FTrimTransition);

      if (FDragHotSpotX <= 0) then
      begin
        for I := 0 to VideoGroupProperty.Count - 1 do
        begin
          Comp := VideoCompositions[I];
          for J := 0 to Comp.Tracks.Count - 1 do
          begin
            DoTrimTransitionRight(X, Y, FTrimTransition, Comp.Tracks[J]);
            if FDragHotSpotX > 0 then break;
          end;
          if FDragHotSpotX > 0 then break;
        end;
      end;

      if (FDragHotSpotX <= 0) then
      begin
        for I := 0 to AudioGroupProperty.Count - 1 do
        begin
          Comp := AudioCompositions[I];
          for J := 0 to Comp.Tracks.Count - 1 do
          begin
            DoTrimTransitionRight(X, Y, FTrimTransition, Comp.Tracks[J]);
            if FDragHotSpotX > 0 then break;
          end;
          if FDragHotSpotX > 0 then break;
        end;
      end;

      if (FDragHotSpotX <= 0) then
      begin
        for I := 0 to DataGroupProperty.Count - 1 do
        begin
          Comp := DataCompositions[I];
          for J := 0 to Comp.Tracks.Count - 1 do
          begin
            DoTrimTransitionRight(X, Y, FTrimTransition, Comp.Tracks[J]);
            if FDragHotSpotX > 0 then break;
          end;
          if FDragHotSpotX > 0 then break;
        end;
      end;
    end;
  end
  // Right -> Left
  else if (TimeZoneProperty.Snap) and (X < FDragTargetPoint.X) then
  begin
    if (FDragHotSpotX = 0) or
       ((X >= CompositionBarProperty.Width - SnapSize) and (FDragHotSpotX - X > SnapSize)) or
       ((FDragSaveHotSpotX <> FDragHotSpotX)) then
    begin
      if (FDragSaveHotSpotX > 0) then
      begin
        DrawDragLinePrev;
      end;
      if (FDragHotSpotX > 0) then
      begin
        FDragTargetPoint := Point(FDragHotSpotX, Y);
      end;
      FDragHotSpotX := 0;

      DoTrimSplitterLeft(X, Y, FTrimTransition);

      if (FDragHotSpotX <= 0) then
      begin
        for I := 0 to VideoGroupProperty.Count - 1 do
        begin
          Comp := VideoCompositions[I];
          for J := 0 to Comp.Tracks.Count - 1 do
          begin
//              if not Comp.Tracks[K].Selected then
            DoTrimTransitionLeft(X, Y, FTrimTransition, Comp.Tracks[J]);
            if FDragHotSpotX > 0 then break;
          end;
          if FDragHotSpotX > 0 then break;
        end;
      end;

      if (FDragHotSpotX <= 0) then
      begin
        for I := 0 to AudioGroupProperty.Count - 1 do
        begin
          Comp := AudioCompositions[I];
          for J := 0 to Comp.Tracks.Count - 1 do
          begin
            DoTrimTransitionLeft(X, Y, FTrimTransition, Comp.Tracks[J]);
            if FDragHotSpotX > 0 then break;
          end;
          if FDragHotSpotX > 0 then break;
        end;
      end;

      if (FDragHotSpotX <= 0) then
      begin
        for I := 0 to DataGroupProperty.Count - 1 do
        begin
          Comp := DataCompositions[I];
          for J := 0 to Comp.Tracks.Count - 1 do
          begin
            DoTrimTransitionLeft(X, Y, FTrimTransition, Comp.Tracks[J]);
            if FDragHotSpotX > 0 then break;
          end;
          if FDragHotSpotX > 0 then break;
        end;
      end;
    end;
  end;

  if not (TimeZoneProperty.Snap) or (FDragHotSpotX <= 0) then
  begin
    F := GetFrameNumberFromXPos(X);
    if FTrimTransition.TransitionType = trHead then
      FDragFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X)
    else
      FDragFrames := GetFrameNumberFromXPos(FDragSourcePoint.X) - F;

    DrawTransitionTrimRect;
    try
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
    finally
      DrawTransitionTrimRect;
    end;
  end
  else if (TimeZoneProperty.Snap) and (FDragHotSpotX <> FDragSaveHotSpotX) then
  begin
    DrawTransitionTrimRect;
    try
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

      if (FDragHotSpotX <> 0) then
        DrawDragLineNext;
    finally
      DrawTransitionTrimRect;
    end;
  end;

  FDragSaveHotSpotX := FDragHotSpotX;
  FDragTargetPoint := Point(X, Y);

  if Assigned(FOnTransitionTrimOverEvent) then FOnTransitionTrimOverEvent(Self, X, Y);

exit;
//    if X <= CompositionBarProperty.Width then exit;
//    if X >= ClientWidth - FVertScrollWidth then exit;

  F := GetFrameNumberFromXPos(X);
    if FTrimTransition.TransitionType = trHead then
    FDragFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X)
    else FDragFrames := GetFrameNumberFromXPos(FDragSourcePoint.X) - F;
//    GetParentForm(Self).Caption := IntToStr(F) + ' : ' + IntToStr(GetFrameNumberFromXPos(FDragSourcePoint.X));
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

  if Assigned(FOnTransitionTrimOverEvent) then FOnTransitionTrimOverEvent(Self, X, Y);
end;

procedure TWMTimeLine.DoTrimTransitionDrop(X, Y: Integer);
var
  I, J: Integer;
  TrimTrack, SubTrack: TTrack;
  HeadDuration, TailDuration: Integer;
begin
  if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX > 0) then
    DrawDragLinePrev;

  DrawTransitionTrimRect;

  FTrimTransition.Duration := FTrimTransition.DragDuration;

  if Assigned(FOnTransitionTrimDropEvent) then FOnTransitionTrimDropEvent(Self, X, Y);
end;

procedure TWMTimeLine.DoTrimTransitionCancel(X, Y: Integer);
var
  I, J: Integer;
  TrimTrack, SubTrack: TTrack;
  HeadDuration, TailDuration: Integer;
begin
  if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX > 0) then
    DrawDragLinePrev;

  DrawTransitionTrimRect;

  FTrimTransition.FDragDuration := FTrimTransition.Duration;

  if Assigned(FOnTransitionTrimCancelEvent) then FOnTransitionTrimCancelEvent(Self, X, Y);
end;

procedure TWMTimeLine.DoEndTrimTransition(X, Y: Integer);
begin
  FDragSourceGroup := nil;

  FDragSaveHotSpotX := 0;
  FDragHotSpotX := 0;
  FDragXPos := 0;
  FDragSplitXPos := 0;
  FDragFrames := 0;

  FTrimTransitionPossible := False;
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
    if (Key = VK_MENU) then
    begin
      // First "Alt Key" press then flick and repainting
      if (FDragSelecting) or
         (FTrimTracking) or
         (FTrimTransitioning) then
      Key := 0;
    end
    else if (Key = VK_ESCAPE) then
    begin
      FLeftClicked := False;
      if FRailInnered then
      begin
        FrameNumber := RailControl.FSplitSaveFrameNumber;
        FRailInnered := False;
      end
      else if FDragSelecting then
      begin
        DrawDragSelectRect;
        FDragSelectPossible := False;
        FDragSelecting := False;
      end
      else if FTrimTracking then
      begin
        GetCursorPos(P);
        P := ScreenToClient(P);
        DoTrimTrackCancel(P.X, P.Y);
        DoEndTrimTrack(P.X, P.Y);
      end
      else if FTrimTransitioning then
      begin
        GetCursorPos(P);
        P := ScreenToClient(P);
        DoTrimTransitionCancel(P.X, P.Y);
        DoEndTrimTransition(P.X, P.Y);
      end
      else if (FAudioGroupBarVertSplitInnered) then
      begin
        DrawVertSplit;
        FAudioGroupBarVertSplitInnered := False;
      end
      else if (FAudioGroupVertSplitInnered) then
      begin
        DrawVertSplit;
        FAudioGroupVertSplitInnered := False;
      end
      else if (FDataGroupBarVertSplitInnered) then
      begin
        DrawVertSplit;
        FDataGroupBarVertSplitInnered := False;
      end
      else if (FDataGroupVertSplitInnered) then
      begin
        DrawVertSplit;
        FDataGroupVertSplitInnered := False;
      end
      else if FCompVertSplitInnered then
      begin
        DrawVertSplit;
        FCompVertSplitInnered := False;
      end
      else if FCompHorzSplitInnered then
      begin
        DrawHorzSplit;
        FCompHorzSplitInnered := False;
      end;
      Screen.Cursor := crDefault;
    end;
  end;
end;

procedure TWMTimeLine.CreateMetroScrollers;
begin
  if (FHorzScrollControl = nil) then
  begin
    FHorzScrollControl := THorzScrollControl.Create(Self);
//    FHorzScrollControl.Name := 'FHorzScrollControl';
    FHorzScrollControl.Parent := Self;
    FHorzScrollControl.Kind := sbHorizontal;
    FHorzScrollControl.Height := ScrollDelta;
    FHorzScrollControl.Color := ScrollProperty.Color;
    FHorzScrollControl.ThumbColor := ScrollProperty.ThumbColor;
//    FHorzScrollControl.Align := alBottom;
    FHorzScrollControl.Visible := True;
  end;

  if (FVideoVertScroll = nil) then
  begin
    FVideoVertScroll := TVertScrollControl.Create(VideoGroup);
//    FVideoVertScroll.Name := 'FVideoVertScroll';
    FVideoVertScroll.Parent := VideoGroup;
    FVideoVertScroll.Kind := sbVertical;
    FVideoVertScroll.DoubleBuffered := True;
    FVideoVertScroll.Width := ScrollDelta;
    FVideoVertScroll.Color := ScrollProperty.Color;
    FVideoVertScroll.ThumbColor := ScrollProperty.ThumbColor;
    FVideoVertScroll.Align := alRight;
    FVideoVertScroll.Visible := True;
  end;

  if (FAudioVertScroll = nil) then
  begin
    FAudioVertScroll := TVertScrollControl.Create(AudioGroup);
//    FAudioVertScroll.Name := 'FAudioVertScroll';
    FAudioVertScroll.Parent := AudioGroup;
    FAudioVertScroll.Kind := sbVertical;
    FAudioVertScroll.DoubleBuffered := True;
    FAudioVertScroll.Width := ScrollDelta;
    FAudioVertScroll.Color := ScrollProperty.Color;
    FAudioVertScroll.ThumbColor := ScrollProperty.ThumbColor;
    FAudioVertScroll.Align := alRight;
    FAudioVertScroll.Visible := True;
  end;

  if (FDataVertScroll = nil) then
  begin
    FDataVertScroll := TVertScrollControl.Create(DataGroup);
//    FDataVertScroll.Name := 'FDataVertScroll';
    FDataVertScroll.Parent := DataGroup;
    FDataVertScroll.Kind := sbVertical;
    FDataVertScroll.DoubleBuffered := True;
    FDataVertScroll.Width := ScrollDelta;
    FDataVertScroll.Color := ScrollProperty.Color;
    FDataVertScroll.ThumbColor := ScrollProperty.ThumbColor;
    FDataVertScroll.Align := alRight;
    FDataVertScroll.Visible := True;
  end;
end;

procedure TWMTimeLine.DestroyMetroScrollers;
begin
  if (FHorzScrollControl <> nil) then
    FreeAndNil(FHorzScrollControl);

  if (FVideoVertScroll <> nil) then
    FreeAndNil(FVideoVertScroll);

  if (FAudioVertScroll <> nil) then
    FreeAndNil(FAudioVertScroll);

  if (FDataVertScroll <> nil) then
    FreeAndNil(FDataVertScroll);
end;

procedure TWMTimeLine.Invalidate;
begin
  inherited;
end;

procedure TWMTimeLine.BeginUpdateCompositions;
var
  I: Integer;
begin
  for I := 0 to VideoCompositionList.Count - 1 do
    VideoCompositions[I].Tracks.BeginUpdate;

  for I := 0 to AudioCompositionList.Count - 1 do
    AudioCompositions[I].Tracks.BeginUpdate;

  for I := 0 to DataCompositionList.Count - 1 do
    DataCompositions[I].Tracks.BeginUpdate;
end;
  
procedure TWMTimeLine.EndUpdateCompositions;
var
  I: Integer;
begin
  for I := 0 to VideoCompositionList.Count - 1 do
    VideoCompositions[I].Tracks.EndUpdate;

  for I := 0 to AudioCompositionList.Count - 1 do
    AudioCompositions[I].Tracks.EndUpdate;

  for I := 0 to DataCompositionList.Count - 1 do
    DataCompositions[I].Tracks.EndUpdate;
end;
  
function TWMTimeLine.AddVideoComposition(AAdjust: Boolean): TComposition;
var
  CompBar: TCompositionBar;
  PComp: PCompositionInfo;
begin
  if (AAdjust) and (VideoGroupProperty.Visible) then
  begin
    VideoGroup.Hide;
    VideoGroupBar.Hide;
  end;
  try
    with VideoCompositionList do
    begin
      CompBar := TVideoCompositionBar.Create(VideoGroupBar, Count);
//      CompBar.Name := 'TVideoCompositionBar';
      Result := TVideoComposition.Create(VideoGroup, Count);
//      Result.Name := 'TVideoComposition';

      CompBar.FComposition := Result;
      Result.FCompositionBar := CompBar;

      PComp := New(PCompositionInfo);
      PComp^.CompositionBar := CompBar;
      PComp^.Composition    := Result;
      Add(PComp);

      FVideoGroupProperty.FCount := Count;
    end;

    if (AAdjust) then
    begin
      VideoGroup.AdjustComposition;
      VideoGroupBar.AdjustComposition;
    end;
  finally
    if (AAdjust) and (VideoGroupProperty.Visible) then
    begin
      VideoGroup.Show;
      VideoGroupBar.Show;
    end;
  end;
end;

function TWMTimeLine.AddAudioComposition(AAdjust: Boolean): TComposition;
var
  CompBar: TCompositionBar;
  PComp: PCompositionInfo;
begin
  if (AAdjust) and (AudioGroupProperty.Visible) then
  begin
    AudioGroup.Hide;
    AudioGroupBar.Hide;
  end;
  try
    with AudioCompositionList do
    begin
      CompBar := TAudioCompositionBar.Create(AudioGroupBar, Count);
//      CompBar.Name := 'TAudioCompositionBar';
      Result := TAudioComposition.Create(AudioGroup, Count);
//      Result.Name := 'TAudioComposition';

      CompBar.FComposition := Result;
      Result.FCompositionBar := CompBar;

      PComp := New(PCompositionInfo);
      PComp^.CompositionBar := CompBar;
      PComp^.Composition    := Result;
      Add(PComp);

      FAudioGroupProperty.FCount := Count;
    end;

    if (AAdjust) then
    begin
      AudioGroup.AdjustComposition;
      AudioGroupBar.AdjustComposition;
    end;
  finally
    if (AAdjust) and (AudioGroupProperty.Visible) then
    begin
      AudioGroup.Show;
      AudioGroupBar.Show;
    end;
  end;
end;

function TWMTimeLine.AddDataComposition(AAdjust: Boolean): TComposition;
var
  CompBar: TCompositionBar;
  PComp: PCompositionInfo;
begin
  if (AAdjust) and (DataGroupProperty.Visible) then
  begin
    DataGroup.Hide;
    DataGroupBar.Hide;
  end;
  try
    with DataCompositionList do
    begin
      CompBar := TDataCompositionBar.Create(DataGroupBar, Count);
//      CompBar.Name := 'TDataCompositionBar';
      Result := TDataComposition.Create(DataGroup, Count);
//      Result.Name := 'TDataComposition';

      CompBar.FComposition := Result;
      Result.FCompositionBar := CompBar;

      PComp := New(PCompositionInfo);
      PComp^.CompositionBar := CompBar;
      PComp^.Composition    := Result;
      Add(PComp);

      FDataGroupProperty.FCount := Count;
    end;

    if (AAdjust) then
    begin
      DataGroup.AdjustComposition;
      DataGroupBar.AdjustComposition;
    end;
  finally
    if (AAdjust) and (DataGroupProperty.Visible) then
    begin
      DataGroup.Show;
      DataGroupBar.Show;
    end;
  end;
end;

function TWMTimeLine.InsertVideoComposition(AIndex: Integer; AAdjust: Boolean): TComposition;
var
  CompBar: TCompositionBar;
  PComp: PCompositionInfo;
begin
  if (AAdjust) and (VideoGroupProperty.Visible) then
  begin
    VideoGroup.Hide;
    VideoGroupBar.Hide;
  end;
  try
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

      FVideoGroupProperty.Count := Count;
      IndexingVideoComposition;
    end;

    if (AAdjust) then
    begin
      VideoGroup.AdjustComposition;
      VideoGroupBar.AdjustComposition;
    end;
  finally
    if (AAdjust) and (VideoGroupProperty.Visible) then
    begin
      VideoGroup.Show;
      VideoGroupBar.Show;
    end;
  end;
end;

function TWMTimeLine.InsertAudioComposition(AIndex: Integer; AAdjust: Boolean): TComposition;
var
  CompBar: TCompositionBar;
  PComp: PCompositionInfo;
begin
  if (AAdjust) and (AudioGroupProperty.Visible) then
  begin
    AudioGroup.Hide;
    AudioGroupBar.Hide;
  end;
  try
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

      FAudioGroupProperty.Count := Count;
      IndexingAudioComposition;
    end;

    if (AAdjust) then
    begin
      AudioGroup.AdjustComposition;
      AudioGroupBar.AdjustComposition;
    end;
  finally
    if (AAdjust) and (AudioGroupProperty.Visible) then
    begin
      AudioGroup.Show;
      AudioGroupBar.Show;
    end;
  end;
end;

function TWMTimeLine.InsertDataComposition(AIndex: Integer; AAdjust: Boolean): TComposition;
var
  CompBar: TCompositionBar;
  PComp: PCompositionInfo;
begin
  if (AAdjust) and (DataGroupProperty.Visible) then
  begin
    DataGroup.Hide;
    DataGroupBar.Hide;
  end;
  try
    with DataCompositionList do
    begin
      CompBar := TDataCompositionBar.Create(DataGroupBar, AIndex);
      Result := TDataComposition.Create(DataGroup, AIndex);

      CompBar.FComposition := Result;
      Result.FCompositionBar := CompBar;

      PComp := New(PCompositionInfo);
      PComp^.CompositionBar := CompBar;
      PComp^.Composition    := Result;
      Insert(AIndex, PComp);

      FDataGroupProperty.Count := Count;
      IndexingDataComposition;
    end;

    if (AAdjust) then
    begin
      DataGroup.AdjustComposition;
      DataGroupBar.AdjustComposition;
    end;
  finally
    if (AAdjust) and (DataGroupProperty.Visible) then
    begin
      DataGroup.Show;
      DataGroupBar.Show;
    end;
  end;
end;

procedure TWMTimeLine.DeleteVideoComposition(AIndex: Integer; AAdjust: Boolean);
var
  P: PCompositionInfo;
begin
  if (AAdjust) and (VideoGroupProperty.Visible) then
  begin
    VideoGroup.Hide;
    VideoGroupBar.Hide;
  end;
  try
    with VideoCompositionList do
      if AIndex <= Count - 1 then
      begin
        P := VideoCompositionList[AIndex];
        FVideoGroupProperty.FCount := Count - 1;
        Delete(AIndex);

        P^.CompositionBar.FComposition := nil;
        P^.Composition.FCompositionBar := nil;

        P^.CompositionBar.Free;
        P^.Composition.Free;
        Dispose(P);

        IndexingVideoComposition;
      end;

    if (AAdjust) then
    begin
      VideoGroup.AdjustComposition;
      VideoGroupBar.AdjustComposition;
    end;
  finally
    if (AAdjust) and (VideoGroupProperty.Visible) then
    begin
      VideoGroup.Show;
      VideoGroupBar.Show;
    end;
  end;
end;

procedure TWMTimeLine.DeleteAudioComposition(AIndex: Integer; AAdjust: Boolean);
var
  P: PCompositionInfo;
begin
  if (AAdjust) and (AudioGroupProperty.Visible) then
  begin
    AudioGroup.Hide;
    AudioGroupBar.Hide;
  end;
  try
    with AudioCompositionList do
      if AIndex <= Count - 1 then
      begin
        P := AudioCompositionList[AIndex];
        FAudioGroupProperty.FCount := Count - 1;
        Delete(AIndex);

        P^.CompositionBar.FComposition := nil;
        P^.Composition.FCompositionBar := nil;

        P^.CompositionBar.Free;
        P^.Composition.Free;
        Dispose(P);

        IndexingVideoComposition;
      end;

    if (AAdjust) then
    begin
      AudioGroup.AdjustComposition;
      AudioGroupBar.AdjustComposition;
    end;
  finally
    if (AAdjust) and (AudioGroupProperty.Visible) then
    begin
      AudioGroup.Show;
      AudioGroupBar.Show;
    end;
  end;
end;

procedure TWMTimeLine.DeleteDataComposition(AIndex: Integer; AAdjust: Boolean);
var
  P: PCompositionInfo;
begin
  if (AAdjust) and (DataGroupProperty.Visible) then
  begin
    DataGroup.Hide;
    DataGroupBar.Hide;
  end;
  try
    with DataCompositionList do
      if AIndex <= Count - 1 then
      begin
        P := DataCompositionList[AIndex];
        FDataGroupProperty.FCount := Count - 1;
        Delete(AIndex);

        P^.CompositionBar.FComposition := nil;
        P^.Composition.FCompositionBar := nil;

        P^.CompositionBar.Free;
        P^.Composition.Free;
        Dispose(P);

        IndexingDataComposition;
      end;

    if (AAdjust) then
    begin
      DataGroup.AdjustComposition;
      DataGroupBar.AdjustComposition;
    end;
  finally
    if (AAdjust) and (DataGroupProperty.Visible) then
    begin
      DataGroup.Show;
      DataGroupBar.Show;
    end;
  end;
end;

function TWMTimeLine.GetFrameNumberFromXPos(X: Integer): Integer;
begin
  with FTimeZoneProperty do
  begin
    Result := Round((X - FCompositionBarProperty.Width + HorzScrollPosition - 1) / (FrameGap / FrameSkip)) + FrameStart;
//    if (Result < 0) then Result := 0;
  end;
end;

function TWMTimeLine.GetXPosFromFrameNumber(F: Integer): Integer;
begin
  with FTimeZoneProperty do
  begin
    Result := Round((F - FrameStart) * (FrameGap / FrameSkip)) + FCompositionBarProperty.Width - HorzScrollPosition + 1;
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
  if (PtInRect(FRailRect, P)) then Include(Result, htRail);
  if (PtInRect(FRailLineRect, P)) then Include(Result, htRailLine);
  if (PtInRect(TimeZone.DisplayRect, P)) then Include(Result, htTimeZone);
  if (PtInRect(TimecodeBar.DisplayRect, P)) then Include(Result, htTimecodeBar);
  if (PtInRect(ControlBar.DisplayRect, P)) then Include(Result, htControlBar);

  if (ScrollType = ssMetro) and (HorzScrollControl <> nil) then
  begin
    if (PtInRect(HorzScrollControl.DisplayRect, P)) then Include(Result, htHorzScroll);
  end
  else
  begin
    if (PtInRect(HorzScrollBar.DisplayRect, P)) then Include(Result, htHorzScroll);
  end;

  if (PtInRect(FNowhereTopRect, P)) or
     (PtInRect(FNowhereBottomRect, P)) then Include(Result, htNowhere);

  if (InRange(P.Y, VideoGroup.DisplayRect.Top, VideoGroup.DisplayRect.Bottom)) and
     (P.X >= (VideoGroup.DisplayRect.Right - FVertScrollWidth)) then
    Include(Result, htVideoScroll)
  else if PtInRect(VideoGroup.DisplayRect, P) then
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

  if (InRange(P.Y, AudioGroup.DisplayRect.Top, AudioGroup.DisplayRect.Bottom)) and
     (P.X >= (AudioGroup.DisplayRect.Right - FVertScrollWidth)) then
    Include(Result, htAudioScroll)
  else if PtInRect(AudioGroup.DisplayRect, P) then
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

  if (InRange(P.Y, DataGroup.DisplayRect.Top, DataGroup.DisplayRect.Bottom)) and
     (P.X >= (DataGroup.DisplayRect.Right - FVertScrollWidth)) then
    Include(Result, htDataScroll)
  else if PtInRect(DataGroup.DisplayRect, P) then
  begin
    for I := 0 to DataCompositionList.Count - 1 do
      if (DataCompositions[I] <> nil) and
         (PtInRect(DataCompositions[I].DisplayRect, P)) then
      begin
        Include(Result, htDataComp);
        break;
      end;

    if not (htDataComp in Result) then Include(Result, htDataBlank);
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
//         (PtInRect(VideoCompositionBars[I].OrgDisplayRect, P)) and
         (InRange(P.X, VideoCompositionBars[I].OrgDisplayRect.Left, VideoCompositionBars[I].OrgDisplayRect.Right)) and
         (InRange(P.Y, VideoCompositionBars[I].OrgDisplayRect.Top - 3, VideoCompositionBars[I].OrgDisplayRect.Top + 3)) then
      begin
        Include(Result, htVideoCompSplit);
        break;
      end;
  end;

  if PtInRect(AudioGroupBar.DisplayRect, P) then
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
//         (PtInRect(AudioCompositionBars[I].DisplayRect, P)) and
         (InRange(P.X, AudioCompositionBars[I].OrgDisplayRect.Left, AudioCompositionBars[I].OrgDisplayRect.Right)) and
         (InRange(P.Y, AudioCompositionBars[I].OrgDisplayRect.Bottom - 3, AudioCompositionBars[I].OrgDisplayRect.Bottom + 3)) then
      begin
        Include(Result, htAudioCompSplit);
        break;
      end;
  end;

  if PtInRect(DataGroupBar.DisplayRect, P) then
  begin
    for I := 0 to DataCompositionList.Count - 1 do
      if (DataCompositionBars[I] <> nil) and
         (PtInRect(DataCompositionBars[I].DisplayRect, P)) then
      begin
        Include(Result, htDataCompBar);
        break;
      end;

    if not (htDataCompBar in Result) then Include(Result, htDataBarBlank);

    for I := 0 to DataCompositionList.Count - 1 do
      if (DataCompositionBars[I] <> nil) and
         (DataCompositionBars[I].CompositionStyle = csExpand) and
//         (PtInRect(DataCompositionBars[I].OrgDisplayRect, P)) and
         (InRange(P.X, DataCompositionBars[I].OrgDisplayRect.Left, DataCompositionBars[I].OrgDisplayRect.Right)) and
         (InRange(P.Y, DataCompositionBars[I].OrgDisplayRect.Bottom - 3, DataCompositionBars[I].OrgDisplayRect.Bottom + 3)) then
      begin
        Include(Result, htDataCompSplit);
        break;
      end;
  end;

  if PtInRect(FAudioGroupBarVertSplitRect, P) then Include(Result, htAudioGroupBarVertSplit);
  if PtInRect(FAudioGroupVertSplitRect, P) then Include(Result, htAudioGroupVertSplit);
  if PtInRect(FDataGroupBarVertSplitRect, P) then Include(Result, htDataGroupBarVertSplit);
  if PtInRect(FDataGroupVertSplitRect, P) then Include(Result, htDataGroupVertSplit);

  if (CompositionBarProperty.Visible) then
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
      if (GetTrackAt(X, Y) = nil) then
        TrackHeadRect.Left  := TrackHeadRect.Left - 5;
      if TrackHeadRect.Right > Track.DisplayRect.Right then
        TrackHeadRect.Right := Track.DisplayRect.Right;

      TrackTailRect := Track.DisplayRect;
      TrackTailRect.Left := TrackTailRect.Right - 5;
      if (GetTrackAt(X, Y) = nil) then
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

      if PtInRect(TrackHeadRect, P) then Include(Result, htTrackHeadSizing);
      if PtInRect(TrackTailRect, P) then Include(Result, htTrackTailSizing);

      if Track.TransitionHead <> nil then
      begin
        TrackHeadRect := Track.TransitionHead.DisplayRect;
        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);

//        TrackHeadRect.Right := TrackHeadRect.Left + 10;
//        if TrackHeadRect.Right > Track.TransitionHead.DisplayRect.Right then
//          TrackHeadRect.Right := Track.TransitionHead.DisplayRect.Right;

        TrackTailRect := Track.TransitionHead.DisplayRect;
//        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);

        TrackTailRect.Left := TrackTailRect.Right - 10;
        if TrackTailRect.Left < Track.TransitionHead.DisplayRect.Left then
          TrackTailRect.Left := Track.TransitionHead.DisplayRect.Left;

{        for K := 0 to VideoCompositions[I].Tracks.Count - 1 do
        begin
          if Track = VideoCompositions[I].Tracks[K] then Continue;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackHeadRect) then
            TrackHeadRect.Left := VideoCompositions[I].Tracks[K].DisplayRect.Right;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackTailRect) then
            TrackTailRect.Right := VideoCompositions[I].Tracks[K].DisplayRect.Left;
        end; }

//        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);
//        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);
        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionHeadSizing);
      end;
      if Track.TransitionTail <> nil then
      begin
        TrackHeadRect := Track.TransitionTail.DisplayRect;
//        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);

        TrackHeadRect.Right := TrackHeadRect.Left + 10;
        if TrackHeadRect.Right > Track.TransitionTail.DisplayRect.Right then
          TrackHeadRect.Right := Track.TransitionTail.DisplayRect.Right;

        TrackTailRect := Track.TransitionTail.DisplayRect;
        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);

//        TrackTailRect.Left := TrackTailRect.Right - 10;
//        if TrackTailRect.Left < Track.TransitionTail.DisplayRect.Left then
//          TrackTailRect.Left := Track.TransitionTail.DisplayRect.Left;

{        for K := 0 to VideoCompositions[I].Tracks.Count - 1 do
        begin
          if Track = VideoCompositions[I].Tracks[K] then Continue;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackHeadRect) then
            TrackHeadRect.Left := VideoCompositions[I].Tracks[K].DisplayRect.Right;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackTailRect) then
            TrackTailRect.Right := VideoCompositions[I].Tracks[K].DisplayRect.Left;
        end; }

//        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);
//        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);
        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionTailSizing);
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
      if (GetTrackAt(X, Y) = nil) then
        TrackHeadRect.Left := TrackHeadRect.Left - 5;
      if TrackHeadRect.Right > Track.DisplayRect.Right then
        TrackHeadRect.Right := Track.DisplayRect.Right;

      TrackTailRect := Track.DisplayRect;
      TrackTailRect.Left := TrackTailRect.Right - 5;
      if (GetTrackAt(X, Y) = nil) then
        TrackTailRect.Right := TrackTailRect.Right + 5;
      if TrackTailRect.Left < Track.DisplayRect.Left then
        TrackTailRect.Left := Track.DisplayRect.Left;

      if PtInRect(TrackHeadRect, P) then Include(Result, htTrackHeadSizing);
      if PtInRect(TrackTailRect, P) then Include(Result, htTrackTailSizing);

      if Track.TransitionHead <> nil then
      begin
        TrackHeadRect := Track.TransitionHead.DisplayRect;
        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);

//        TrackHeadRect.Right := TrackHeadRect.Left + 10;
//        if TrackHeadRect.Right > Track.TransitionHead.DisplayRect.Right then
//          TrackHeadRect.Right := Track.TransitionHead.DisplayRect.Right;

        TrackTailRect := Track.TransitionHead.DisplayRect;
//        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);

        TrackTailRect.Left := TrackTailRect.Right - 10;
        if TrackTailRect.Left < Track.TransitionHead.DisplayRect.Left then
          TrackTailRect.Left := Track.TransitionHead.DisplayRect.Left;

//        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);
//        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);
        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionHeadSizing);
      end;
      if Track.TransitionTail <> nil then
      begin
        TrackHeadRect := Track.TransitionTail.DisplayRect;
//        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);

        TrackHeadRect.Right := TrackHeadRect.Left + 10;
        if TrackHeadRect.Right > Track.TransitionTail.DisplayRect.Right then
          TrackHeadRect.Right := Track.TransitionTail.DisplayRect.Right;

        TrackTailRect := Track.TransitionTail.DisplayRect;
        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);

//        TrackTailRect.Left := TrackTailRect.Right - 10;
//        if TrackTailRect.Left < Track.TransitionTail.DisplayRect.Left then
//          TrackTailRect.Left := Track.TransitionTail.DisplayRect.Left;

//        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);
//        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);
        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionTailSizing);
      end;
    end;
  end;

  // Data track/transition head/tail
  for I := 0 to DataCompositionList.Count - 1 do
  begin
    if (DataCompositions[I] = nil) then Continue;
    if (DataCompositions[I].CompositionBar <> nil) and (DataCompositions[I].CompositionBar.TrackLock) then Continue;
    if (DataCompositions[I] <> nil) and not (PtInRect(DataCompositions[I].DisplayRect, P)) then Continue;

    for J := 0 to DataCompositions[I].Tracks.Count - 1 do
    begin
      Track := DataCompositions[I].Tracks[J];
      TrackHeadRect := Track.DisplayRect;
      TrackHeadRect.Right := TrackHeadRect.Left + 5;
      if (GetTrackAt(X, Y) = nil) then
        TrackHeadRect.Left  := TrackHeadRect.Left - 5;
      if TrackHeadRect.Right > Track.DisplayRect.Right then
        TrackHeadRect.Right := Track.DisplayRect.Right;

      TrackTailRect := Track.DisplayRect;
      TrackTailRect.Left := TrackTailRect.Right - 5;
      if (GetTrackAt(X, Y) = nil) then
        TrackTailRect.Right := TrackTailRect.Right + 5;
      if TrackTailRect.Left < Track.DisplayRect.Left then
        TrackTailRect.Left := Track.DisplayRect.Left;

      for K := 0 to DataCompositions[I].Tracks.Count - 1 do
      begin
        if Track = DataCompositions[I].Tracks[K] then Continue;

        if TrackInRect(DataCompositions[I].Tracks[K], TrackHeadRect) then
          TrackHeadRect.Left := DataCompositions[I].Tracks[K].DisplayRect.Right;

        if TrackInRect(DataCompositions[I].Tracks[K], TrackTailRect) then
          TrackTailRect.Right := DataCompositions[I].Tracks[K].DisplayRect.Left;
      end;

      if PtInRect(TrackHeadRect, P) then Include(Result, htTrackHeadSizing);
      if PtInRect(TrackTailRect, P) then Include(Result, htTrackTailSizing);

      if Track.TransitionHead <> nil then
      begin
        TrackHeadRect := Track.TransitionHead.DisplayRect;
        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);

//        TrackHeadRect.Right := TrackHeadRect.Left + 10;
//        if TrackHeadRect.Right > Track.TransitionHead.DisplayRect.Right then
//          TrackHeadRect.Right := Track.TransitionHead.DisplayRect.Right;

        TrackTailRect := Track.TransitionHead.DisplayRect;
//        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);

        TrackTailRect.Left := TrackTailRect.Right - 10;
        if TrackTailRect.Left < Track.TransitionHead.DisplayRect.Left then
          TrackTailRect.Left := Track.TransitionHead.DisplayRect.Left;

{        for K := 0 to VideoCompositions[I].Tracks.Count - 1 do
        begin
          if Track = VideoCompositions[I].Tracks[K] then Continue;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackHeadRect) then
            TrackHeadRect.Left := VideoCompositions[I].Tracks[K].DisplayRect.Right;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackTailRect) then
            TrackTailRect.Right := VideoCompositions[I].Tracks[K].DisplayRect.Left;
        end; }

//        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);
//        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);
        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionHeadSizing);
      end;
      if Track.TransitionTail <> nil then
      begin
        TrackHeadRect := Track.TransitionTail.DisplayRect;
//        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);

        TrackHeadRect.Right := TrackHeadRect.Left + 10;
        if TrackHeadRect.Right > Track.TransitionTail.DisplayRect.Right then
          TrackHeadRect.Right := Track.TransitionTail.DisplayRect.Right;

        TrackTailRect := Track.TransitionTail.DisplayRect;
        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);

//        TrackTailRect.Left := TrackTailRect.Right - 10;
//        if TrackTailRect.Left < Track.TransitionTail.DisplayRect.Left then
//          TrackTailRect.Left := Track.TransitionTail.DisplayRect.Left;

{        for K := 0 to VideoCompositions[I].Tracks.Count - 1 do
        begin
          if Track = VideoCompositions[I].Tracks[K] then Continue;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackHeadRect) then
            TrackHeadRect.Left := VideoCompositions[I].Tracks[K].DisplayRect.Right;

          if TrackInRect(VideoCompositions[I].Tracks[K], TrackTailRect) then
            TrackTailRect.Right := VideoCompositions[I].Tracks[K].DisplayRect.Left;
        end; }

//        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionHead);
//        if PtInRect(TrackTailRect, P) then Include(Result, htTransitionTail);
        if PtInRect(TrackHeadRect, P) then Include(Result, htTransitionTailSizing);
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

function TWMTimeLine.GetGroupAt(X, Y: Integer): TGroup;
begin
  Result := nil;

  if (PtInRect(VideoGroup.DisplayRect, Point(X, Y))) then
  begin
    Result := VideoGroup;
    exit;
  end;

  if (PtInRect(AudioGroup.DisplayRect, Point(X, Y))) then
  begin
    Result := AudioGroup;
    exit;
  end;

  if (PtInRect(DataGroup.DisplayRect, Point(X, Y))) then
  begin
    Result := DataGroup;
    exit;
  end;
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

  for I := 0 to DataCompositionList.Count - 1 do
  begin
    if (DataCompositions[I] <> nil) and
       (PtInRect(DataCompositions[I].DisplayRect, Point(X, Y))) then
    begin
      Result := DataCompositions[I];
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
    if (AudioCompositionBars[I] <> nil) and
       (PtInRect(AudioCompositionBars[I].DisplayRect, Point(X, Y))) then
    begin
      Result := AudioCompositionBars[I];
      exit;
    end;
  end;

  for I := 0 to DataCompositionList.Count - 1 do
  begin
    if (DataCompositionBars[I] <> nil) and
       (PtInRect(DataCompositionBars[I].DisplayRect, Point(X, Y))) then
    begin
      Result := DataCompositionBars[I];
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
      if (SourceComp.Index >= 0) and (SourceComp.Index + ACount < VideoGroupProperty.Count) then
      begin
        TargetComp := VideoCompositions[SourceComp.Index + ACount];
        if ATrack.DragTargetComp <> TargetComp then
        begin
          ATrack.DragTargetComp := TargetComp;
          if TargetComp <> nil then
            ATrack.DragTargetIndex  := TargetComp.Index
          else ATrack.DragTargetIndex  := SourceComp.Index + ACount; //-1;
          Result := True;
        end;
      end
      else
      begin
        ATrack.DragTargetComp   := nil;
        ATrack.DragTargetIndex  := SourceComp.Index + ACount; //-1;
        Result := True;
      end;
    end
    else if SourceComp is TAudioComposition then
    begin
      if (SourceComp.Index >= 0) and (SourceComp.Index + ACount < AudioGroupProperty.Count) then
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
            else ATrack.DragTargetIndex  := SourceComp.Index + ACount; //-1;
            Result := True;
          end;
        end;
      end
      else
      begin
        ATrack.DragTargetComp   := nil;
        ATrack.DragTargetIndex  := SourceComp.Index + ACount; //-1;
        Result := True;
      end;
    end
    else if SourceComp is TDataComposition then
    begin
      if (SourceComp.Index >= 0) and (SourceComp.Index + ACount < DataGroupProperty.Count) then
      begin
        TargetComp := DataCompositions[SourceComp.Index + ACount];
        if ATrack.DragTargetComp <> TargetComp then
        begin
          ATrack.DragTargetComp := TargetComp;
          if TargetComp <> nil then
            ATrack.DragTargetIndex  := TargetComp.Index
          else ATrack.DragTargetIndex  := SourceComp.Index + ACount; //-1;
          Result := True;
        end;
      end
      else
      begin
        ATrack.DragTargetComp   := nil;
        ATrack.DragTargetIndex  := SourceComp.Index + ACount; //-1;
        Result := True;
      end;
    end;
  end
  else
  begin
    if ATrack.TrackType = ttVideo then
    begin
      if (VideoGroupProperty.Count + ACount >= 0) then
      begin
        TargetComp := VideoCompositions[VideoGroupProperty.Count + ACount];
        if ATrack.DragTargetComp <> TargetComp then
        begin
          ATrack.DragTargetComp := TargetComp;
          if TargetComp <> nil then
            ATrack.DragTargetIndex  := TargetComp.Index
          else ATrack.DragTargetIndex  := SourceComp.Index + ACount; //-1;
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
      if (AudioGroupProperty.Count + ACount >= 0) then
      begin
        TargetComp := AudioCompositions[AudioGroupProperty.Count + ACount];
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
            else ATrack.DragTargetIndex  := SourceComp.Index + ACount; //-1;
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
    end
    else if ATrack.TrackType = ttData then
    begin
      if (DataGroupProperty.Count + ACount >= 0) then
      begin
        TargetComp := DataCompositions[DataGroupProperty.Count + ACount];
        if ATrack.DragTargetComp <> TargetComp then
        begin
          ATrack.DragTargetComp := TargetComp;
          if TargetComp <> nil then
            ATrack.DragTargetIndex  := TargetComp.Index
          else ATrack.DragTargetIndex  := SourceComp.Index + ACount; //-1;
          Result := True;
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
  else if (ASrcComp is TAudioComposition) then DestIndex := AudioCompositionList.Count
  else if (ASrcComp is TDataComposition) then DestIndex := DataCompositionList.Count;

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

function TWMTimeLine.GetDragMinDataComp: TComposition;
var
  I: Integer;
  Track: TTrack;
begin
  Result := nil;

  for I := 0 to FDragTrackList.Count - 1 do
  begin
    Track := FDragTrackList[I];
    if (Track.TrackType = ttData) and (Track.DragSourceComp <> nil) then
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
    if (ASrcComp is TVideoComposition) then SrcIndex := VideoGroupProperty.Count
    else if (ASrcComp is TAudioComposition) then SrcIndex := AudioGroupProperty.Count
    else if (ASrcComp is TDataComposition) then SrcIndex := DataGroupProperty.Count;
  end
  else SrcIndex := ASrcComp.Index;
{  else if (ASrcComp is TVideoComposition) then SrcIndex := ASrcComp.Index
  else SrcIndex := 0; }

  if ADestComp = nil then
  begin
    if (ASrcComp is TVideoComposition) then DestIndex := VideoGroupProperty.Count
    else if (ASrcComp is TAudioComposition) then DestIndex := AudioGroupProperty.Count
    else if (ASrcComp is TDataComposition) then DestIndex := DataGroupProperty.Count;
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

  for I := 0 to DataCompositionList.Count - 1 do
  begin
    for J := 0 to DataCompositions[I].Tracks.Count - 1 do
    begin
      Track := DataCompositions[I].Tracks[J];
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

  for I := 0 to DataCompositionList.Count - 1 do
    DataCompositions[I].TrackSeletedAll(Value);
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
//          R.Left := R.Left + 5;
          if (PtInRect(R, Point(X, Y))) then
          begin
            Result := Track.TransitionHead;
            exit;
          end;
        end;

        if (Track.TransitionTail <> nil) then
        begin
          R := Track.TransitionTail.DisplayRect;
//          R.Right := R.Right - 5;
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
//          R.Left := R.Left + 5;
          if (PtInRect(R, Point(X, Y))) then
          begin
            Result := Track.TransitionHead;
            exit;
          end;
        end;

        if (Track.TransitionTail <> nil) then
        begin
          R := Track.TransitionTail.DisplayRect;
//          R.Right := R.Right - 5;
          if (PtInRect(R, Point(X, Y))) then
          begin
            Result := Track.TransitionTail;
            exit;
          end;
        end;
      end;
    end;
  end;

  for I := 0 to DataCompositionList.Count - 1 do
  begin
    for J := 0 to DataCompositions[I].Tracks.Count - 1 do
    begin
      Track := DataCompositions[I].Tracks[J];
//      if PtInRect(Track.DisplayRect, Point(X, Y)) then
      begin
        if (Track.TransitionHead <> nil) then
        begin
          R := Track.TransitionHead.DisplayRect;
//          R.Left := R.Left + 5;
          if (PtInRect(R, Point(X, Y))) then
          begin
            Result := Track.TransitionHead;
            exit;
          end;
        end;

        if (Track.TransitionTail <> nil) then
        begin
          R := Track.TransitionTail.DisplayRect;
//          R.Right := R.Right - 5;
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

  for I := 0 to DataCompositionList.Count - 1 do
    DataCompositions[I].TransitionSeletedAll(Value);
end;

procedure TWMTimeLine.ZoomToFit;
var
  I, J: Integer;
  Max: Integer;
  W: Integer;
begin
{  // 트랙 최대 Outpoint 압축
  Max := MaxOutPoint;
  if (Max <= 0) then Max := TimeZoneProperty.FFrameCount;

  TimeZoneProperty.FFrameCount := Max;  }


  if (ScrollType = ssMetro) and (FHorzScrollControl <> nil) then
    W := FHorzScrollControl.Width
  else
    W := FHorzScrollBar.ClientWidth;

  // 전체 타임라인 압축
  with FTimeZoneProperty do
  begin
    try
      BeginUpdate;
  //    DrawPrev;
  //    FFrameCount := 100;
      FrameGap := 7;
      FrameStep := 15;
//      FrameSkip := Round((FrameCount) / (FHorzScrollBar.ClientWidth - 2) * FrameGap);
      FrameSkip := Round((FrameCount) / (W - 2) * FrameGap);

      if FrameSkip <= 1 then
      begin
//        FrameGap := (FHorzScrollBar.ClientWidth - 2) div FrameCount;
        FrameGap := (W - 2) div FrameCount;
        FrameSkip := 1;
      end
      else
      begin
//        if ((FHorzScrollBar.ClientWidth - 2) < ((FrameCount div FrameSkip) * FrameGap)) then
        if ((W - 2) < ((FrameCount div FrameSkip) * FrameGap)) then
        begin
          FrameGap := Trunc((W - 2) / (FrameCount / FrameSkip));
        end
      end;

  //    UpdateScrollRange;
  //    FTimeZone.DrawTime;
  //    FControl.VideoCompositions[0].DrawPanel;
  //    FControl.AudioCompositions[0].DrawPanel;
  //    DrawNext;

  {    VideoGroup.Repaint;
      AudioGroup.Repaint; }
  //    ViewAreaRepaint;
  //    Invalidate;
  //    FControl.UpdateScrollRange;
  //    VideoCompositions[0].Paint;
  //    AudioCompositions[0].Paint;
  //    FTimeZone.Paint;
    finally
      EndUpdate;
    end;
  end;
//  ShowMessage(IntToStr(GetFrameNumberFromXPos(ClientWidth - 1)));
end;

procedure TWMTimeLine.ViewSplitter;
var
  ScrollUnit: Integer;
  SplitPos, NewPos, DivPos: Integer;
  SubScrollLen: Integer;
begin
//  FRailInnered := True;

  if (ScrollType = ssMetro) and (FHorzScrollControl <> nil) then
  begin
    with FHorzScrollControl, FTimeZoneProperty do
    begin
      SplitPos := Trunc((FFrameNumber - FFrameStart) / FrameSkip * FrameGap);
      if (FScrollRange > 0) then
      begin
        ScrollUnit := FrameSkip * FrameGap;
        NewPos := SplitPos;

        if (NewPos < 0) then NewPos := 0;
        if (NewPos > FScrollRange) then NewPos := FScrollRange;

        if (NewPos <> FScrollPosition) and (not FDownOnScroller) then
        begin
          SetScrollPosition(NewPos);
{
          SubScrollLen := NewPos - FScrollPos;

          FHorzScrolling := True;

          if DragTracking then
          begin
            if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
              DrawDragLinePrev;

            Dec(FDragSourcePoint.X, SubScrollLen);
            Dec(FDragXPos, SubScrollLen);

            FDragHotSpotX := 0;
            FDragSaveHotSpotX := 0;
              DrawRailPrev;
            if FDragImage <> nil then
            begin
              FDragImage.HideDragImage;
            end;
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
            if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
              DrawDragLinePrev;
            Dec(FDragSourcePoint.X, SubScrollLen);
            Dec(FDragXPos, SubScrollLen);

            FDragHotSpotX := 0;
            FDragSaveHotSpotX := 0;
          end;

          if TrimTransitioning then
          begin
            Dec(FDragSourcePoint.X, SubScrollLen);
          end;

          FScrollPos := NewPos;

          VideoGroup.Repaint;
          AudioGroup.Repaint;
          DataGroup.Repaint;

          TimeZone.Repaint;

          Repaint;

          if (not FRailInnered) then DrawRail;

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
      //      DrawRailNext;
            if FDragImage <> nil then
            begin
      //        FDragImage.ShowDragImage;
      //        FDragStart := True;
            end;
      //        DrawRailNext;
          end;

          FHorzScrolling := False; }
        end
        else DrawRail;
      end
      else DrawRail;
    end;
  end
  else
  begin
    with FHorzScrollBar, FTimeZoneProperty do
    begin
      SplitPos := Trunc((FFrameNumber - FFrameStart) / FrameSkip * FrameGap);
      if (FScrollRange > 0) then //and not (InRange(SplitPos, FXScrollPos, FXScrollPos + ClientWidth - 4)) then
      begin
        ScrollUnit := FrameSkip * FrameGap;
        NewPos := SplitPos;// - (ClientWidth div 2);//(FFrameNumber div ScrollUnit) * ScrollUnit;
  //      DivPos := ((NewPos div ClientWidth)) * ClientWidth;// + ((ClientWidth) div 2);
  //      NewPos := NewPos - ((NewPos - DivPos) div 2);
  //      NewPos := NewPos - (ScrollUnit div 2);
        if (NewPos < 0) then NewPos := 0;
        if (NewPos > FScrollRange) then NewPos := FScrollRange;

        if NewPos <> FScrollPosition then
        begin
          SetScrollPos(Handle, SB_HORZ, NewPos, True);
          Perform(WM_HSCROLL, MakeLong(SB_THUMBPOSITION, NewPos), 0);
        end
        else DrawRail;
      end
      else DrawRail;
    end;
  end;
end;

procedure TWMTimeLine.ViewAreaRepaint;
begin
//  DrawLinePrev;
//  VideoGroupBar.Repaint;
  VideoGroup.Repaint;
//  AudioGroupBar.Repaint;
  AudioGroup.Repaint;
  DataGroup.Repaint;
  TimeZone.Repaint;
  DrawRail;
end;

procedure TWMTimeLine.ExternalDragTracksImport;
var
  I, J: Integer;
  TargetTrack, SubTrack, DragTrack: TTrack;
  Comp: TComposition;
begin
  // 드래그한 트랙 추가
  for I := 0 to FDragTrackList.Count - 1 do
  begin
{    DragTrack := FDragTrackList[I];
    if (DragTrack.TrackType = ttVideo) and (SelectedVideoCompositionBar <> nil) then
      DragTrack.DragTargetComp := SelectedVideoCompositionBar.Composition
    else if (DragTrack.TrackType = ttAudio) and (SelectedAudioCompositionBar <> nil) then
      DragTrack.DragTargetComp := SelectedAudioCompositionBar.Composition
    else if (DragTrack.TrackType = ttData) and (SelectedDataCompositionBar <> nil) then
      DragTrack.DragTargetComp := SelectedDataCompositionBar.Composition; }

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
    end;
  end;

  for I := 0 to VideoGroupProperty.Count - 1 do
  begin
    Comp := VideoCompositions[I];
    for J := 0 to Comp.Tracks.Count - 1 do
    begin
      SubTrack := Comp.Tracks[J];
      if not IsEqualGUID(SubTrack.LinkedTrackGUID, GUID_NULL) then SubTrack.LinkedTrack := FindTrackByGUID(SubTrack.LinkedTrackGUID);
    end;
  end;

  for I := 0 to AudioGroupProperty.Count - 1 do
  begin
    Comp := AudioCompositions[I];
    for J := 0 to Comp.Tracks.Count - 1 do
    begin
      SubTrack := Comp.Tracks[J];
      if not IsEqualGUID(SubTrack.LinkedTrackGUID, GUID_NULL) then SubTrack.LinkedTrack := FindTrackByGUID(SubTrack.LinkedTrackGUID);
    end;
  end;

  for I := 0 to DataGroupProperty.Count - 1 do
  begin
    Comp := DataCompositions[I];
    for J := 0 to Comp.Tracks.Count - 1 do
    begin
      SubTrack := Comp.Tracks[J];
      if not IsEqualGUID(SubTrack.LinkedTrackGUID, GUID_NULL) then SubTrack.LinkedTrack := FindTrackByGUID(SubTrack.LinkedTrackGUID);
    end;
  end;

//  Invalidate;
end;

{ TTimeZoneProperty}

constructor TTimeZoneProperty.Create(ATimeLine: TWMTimeLine);
begin
  FTimeLine := ATimeLine;

  FHeight     := 32;
  FSaveHeightWorkArea := FHeight;
  FSaveHeightVisible := FHeight;
  FFrameStart := 0;
  FFrameCount := 180000;
  FFrameRate  := FrameRate29_97;
  FFrameStep  := 15;
  FFrameGap   := 7;
  FFrameSkip  := 30;

  FFrameDayReset := False;

  FBarGap   := 14;
  FBarLarge := 20;
  FBarSmall := 10;
  FBarColor := clGray;

  FColor      := clSilver;
  FColorTo    := clGray;
  FMarkColor  := clNavy;
  FMarkLineColor := $00828C8E;

  FFont := TFont.Create;
  FFont.Assign(FTimeLine.Font);
  FFont.OnChange := FontChanged;

  FRailImage := TPicture.Create;
  FRailBarColor := clRed;
  FRailBarVisible := True;

  FSnap := True;
  FUpdating := False;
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
    FFrameStart := TimeZoneProperty.FrameStart;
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

procedure TTimeZoneProperty.BeginUpdate;
begin
  FUpdating := True;
end;

procedure TTimeZoneProperty.EndUpdate;
begin
  Update;
  FUpdating := False;
end;

procedure TTimeZoneProperty.Update;
begin
  with TimeLine do
  begin
  BeginUpdateCompositions;
{    UpdateScrollRange;
//    ViewSplitter;

    VideoGroup.Repaint;
    AudioGroup.Repaint;
    DataGroup.Repaint; }
    TimeZone.Repaint;

//    DrawRail;
  EndUpdateCompositions;
  end;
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

procedure TTimeZoneProperty.SetFrameStart(Value: Integer);
begin
  if FFrameStart<> Value then
  begin
//    TimeLine.DrawLinePrev;

    FFrameStart := Value;
    if not FUpdating then Update;
//    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetFrameCount(Value: Integer);
begin
  if FFrameCount <> Value then
  begin
//    TimeLine.DrawLinePrev;

    FFrameCount := Value;
    if not FUpdating then Update;
//    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetFrameRate(Value: Double);
begin
  if FFrameRate <> Value then
  begin
//    TimeLine.DrawLinePrev;

    FFrameRate := Value;
    if not FUpdating then Update;
//    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetFrameStep(Value: Integer);
begin
  if FFrameStep <> Value then
  begin
//    TimeLine.DrawLinePrev;

    FFrameStep := Value;
    if not FUpdating then Update;
//    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetFrameGap(Value: Integer);
begin
  if FFrameGap <> Value then
  begin
//    TimeLine.DrawLinePrev;

    FFrameGap := Value;
    if not FUpdating then Update;
//    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetFrameSkip(Value: Integer);
begin
  if FFrameSkip <> Value then
  begin
//    TimeLine.DrawLinePrev;

    FFrameSkip := Value;
    if not FUpdating then Update;
//    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetFrameDayReset(Value: Boolean);
begin
  if FFrameDayReset <> Value then
  begin
//    TimeLine.DrawLinePrev;

    FFrameDayReset := Value;
    if not FUpdating then Update;
//    TimeLine.TimeZone.Invalidate;
//    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TTimeZoneProperty.SetBarGap(Value: Integer);
begin
  if FBarGap  <> Value then
  begin
//    TimeLine.DrawLinePrev;

    FBarGap  := Value;
    if not FUpdating then Update;
//    FControl.TimeZone.DrawTime;
//    FControl.DrawNext;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetBarLarge(Value: Integer);
begin
  if FBarLarge  <> Value then
  begin
//    FControl.DrawPrev;
    FBarLarge  := Value;
    TimeLine.TimeZone.Repaint;
//    FControl.TimeZone.DrawTime;
//    FControl.DrawNext;
//    TimeLine.ViewAreaRepaint;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetBarSmall(Value: Integer);
begin
  if FBarSmall  <> Value then
  begin
//    FControl.DrawPrev;
    FBarSmall  := Value;
    TimeLine.TimeZone.Repaint;
//    FControl.TimeZone.DrawTime;
//    FControl.DrawNext;
//    TimeLine.ViewAreaRepaint;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetBarColor(Value: TColor);
begin
  if FBarColor <> Value then
  begin
//    FControl.DrawPrev;
    FBarColor := Value;
    TimeLine.TimeZone.Repaint;
//    FControl.TimeZone.DrawTime;
//    FControl.DrawNext;
//    TimeLine.ViewAreaRepaint;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    TimeLine.TimeZone.Repaint;
//    TimeLine.ViewAreaRepaint;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetColorTo(Value: TColor);
begin
  if FColorTo <> Value then
  begin
    FColorTo := Value;
    TimeLine.TimeZone.Repaint;
//    TimeLine.ViewAreaRepaint;
//    TimeLine.Invalidate;
  end;
end;

procedure TTimeZoneProperty.SetMarkColor(Value: TColor);
begin
  if (FMarkColor <> Value) then
  begin
    FMarkColor := Value;
    TimeLine.TimeZone.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetMarkLineColor(Value: TColor);
begin
  if (FMarkLineColor <> Value) then
  begin
    FMarkLineColor := Value;
    TimeLine.TimeZone.Repaint;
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
//  if (TimeZoneProperty.RailImage.Width > 0) then ShowMessage('1');

  TimeLine.VideoGroup.Repaint;
  TimeLine.AudioGroup.Repaint;
  TimeLine.DataGroup.Repaint;
  TimeLine.TimeZone.Repaint;// Repaint;
  TimeLine.DrawRail;
//  FControl.TimeZone.DrawTime;
//  DrawNext;
//  TimeLine.ViewAreaRepaint;
//  TimeLine.Invalidate;
end;

procedure TTimeZoneProperty.SetRailBarColor(Value: TColor);
begin
  if (FRailBarColor <> Value) then
  begin
    FRailBarColor := Value;
    TimeLine.VideoGroup.Repaint;
    TimeLine.AudioGroup.Repaint;
    TimeLine.DataGroup.Repaint;
    TimeLine.DrawRail;
  end;
end;

procedure TTimeZoneProperty.SetRailBarVisible(Value: Boolean);
begin
  FRailBarVisible := Value;
  TimeLine.RailControl.Visible := Value;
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

  FCaptionHeight := 20;

  FMinWidth := 120;
  FMaxWidth := 240;

  FMinHeight := 48;
  FMaxHeight := 480;

  FWidth := 120;
  FSaveWidth := FWidth;

  FColor := $00D8E9EC;
  FColorSelected := $00C2D2D4;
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
    FColorSelected := CompositionBarProperty.ColorSelected;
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

procedure TCompositionBarProperty.SetColorSelected(Value: TColor);
begin
  if FColorSelected <> Value then
  begin
    FColorSelected := Value;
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
  if Source is TZoomBarProperty then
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

{ TGroupProperty }

constructor TGroupProperty.Create(ATimeLine: TWMTimeLine);
begin
  FTimeLine := ATimeLine;

  FCount := 0;
  FHeightRate := 0.45;
  FVisible := True;
end;

destructor TGroupProperty.Destroy;
begin
  inherited;
end;

procedure TGroupProperty.Assign(Source: TPersistent);
var
  GroupProperty: TGroupProperty;
begin
  if (Source is TGroupProperty) then
  begin
    GroupProperty := TGroupProperty(Source);
    FCount        := GroupProperty.Count;
    FHeightRate   := GroupProperty.HeightRate;
    FVisible      := GroupProperty.Visible;
  end
  else inherited Assign(Source);
end;

procedure TGroupProperty.SetCount(Value: Integer);
begin
  if (Value < 0) then exit;

  if (FCount <> Value) then
  begin
    FCount := Value;
  end;
end;

procedure TGroupProperty.SetHeightRate(Value: Double);
begin
  if (Value < 0) or (Value > 1) then exit;

  if (FHeightRate <> Value) then
  begin
    FHeightRate := Value;
  end;
end;

procedure TGroupProperty.SetVisible(Value: Boolean);
begin
  if (FVisible <> Value) then
  begin
    FVisible := Value;
  end;
end;

{ TVideoGroupProperty}

constructor TVideoGroupProperty.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);

  FCount := 0;
  FHeightRate := 0.45;
  FVisible := True;
end;

procedure TVideoGroupProperty.SetCount(Value: Integer);
begin
  inherited;

  with TimeLine do
  begin
//    VideoGroup.FVertScrollPosition := VideoGroup.FVertScrollRange;
    CreateVideoComposition(Value);
    UpdateScrollRange;
  end;
end;

procedure TVideoGroupProperty.SetHeightRate(Value: Double);
begin
  inherited;

  with TimeLine do
  begin
    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
  end;
end;

procedure TVideoGroupProperty.SetVisible(Value: Boolean);
begin
  inherited;

  with TimeLine do
  begin
    VideoGroup.Visible := Value;
    VideoGroupBar.Visible := Value;
    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight))
  end;
end;

{ TAudioGroupProperty }

constructor TAudioGroupProperty.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);

  FCount := 0;
  FDefaultChannelStereo := True;
  FHeightRate := 0.45;
  FVisible := True;
end;

procedure TAudioGroupProperty.Assign(Source: TPersistent);
var
  AudioGroupProperty: TAudioGroupProperty;
begin
  inherited Assign(Source);

  if (Source is TAudioGroupProperty) then
  begin
    AudioGroupProperty    := TAudioGroupProperty(Source);
    FDefaultChannelStereo := AudioGroupProperty.DefaultChannelStereo;
  end;
end;

procedure TAudioGroupProperty.SetDefaultChannelStereo(Value: Boolean);
begin
  if (FDefaultChannelStereo <> Value) then
    FDefaultChannelStereo := Value;
end;

procedure TAudioGroupProperty.SetCount(Value: Integer);
begin
  inherited;

  with TimeLine do
  begin
//    AudioGroup.FVertScrollPosition := AudioGroup.FVScrollMin;
    CreateAudioComposition(Value);
    UpdateScrollRange;
  end;
end;

procedure TAudioGroupProperty.SetHeightRate(Value: Double);
begin
  inherited;

  with TimeLine do
  begin
    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
  end;
end;

procedure TAudioGroupProperty.SetVisible(Value: Boolean);
begin
  inherited;

  with TimeLine do
  begin
    AudioGroup.Visible := Value;
    AudioGroupBar.Visible := Value;
    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight))
  end;
end;

{ TDataGroupProperty }

constructor TDataGroupProperty.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);

  FCount := 0;
  FHeightRate := 0.1;
  FVisible := True;
end;

procedure TDataGroupProperty.SetCount(Value: Integer);
begin
  inherited;

  with TimeLine do
  begin
//    DataGroup.FVertScrollPosition := DataGroup.FVertScrollRange;
    CreateDataComposition(Value);
    UpdateScrollRange;
  end;
end;

procedure TDataGroupProperty.SetHeightRate(Value: Double);
begin
  inherited;

  with TimeLine do
  begin
    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
  end;
end;

procedure TDataGroupProperty.SetVisible(Value: Boolean);
begin
  inherited;

  with TimeLine do
  begin
    DataGroup.Visible := Value;
    DataGroupBar.Visible := Value;
    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight))
  end;
end;

{ TTrackProperty }

constructor TTrackProperty.Create(ATimeLine: TWMTimeLine);
begin
  FTimeLine := ATimeLine;

  FFont := TFont.Create;
  FFont.Assign(FTimeLine.Font);
  FFont.OnChange := FontChanged;

  FColor                := $00CC9A72;
  FColorCaption         := $00CC9A72;
  FColorFont            := clBlack;

  FColorSelected        := $00D1D1D1;
  FColorSelectedCaption := $00D1D1D1;
  FColorSelectedFont    := clBlack;
end;

destructor TTrackProperty.Destroy;
begin
  FFont.Free;

  inherited;
end;

procedure TTrackProperty.Assign(Source: TPersistent);
var
  TrackProperty: TTrackProperty;
begin
  if (Source is TTrackProperty) then
  begin
    TrackProperty := TTrackProperty(Source);
    FFont.Assign(TrackProperty.Font);
    FColor                := TrackProperty.Color;
    FColorCaption         := TrackProperty.ColorCaption;
    FColorFont            := TrackProperty.ColorFont;

    FColorSelected        := TrackProperty.ColorSelected;
    FColorSelectedCaption := TrackProperty.ColorSelectedCaption;
    FColorSelectedFont    := TrackProperty.ColorSelectedFont;
  end
  else inherited Assign(Source);
end;

procedure TTrackProperty.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
end;

procedure TTrackProperty.FontChanged(Sender: TObject);
begin

end;

procedure TTrackProperty.SetColors(Index: Integer; Value: TColor);
begin
  case Index of
    0: FColor := Value;
    1: FColorCaption := Value;
    2: FColorFont := Value;
    3: FColorSelected := Value;
    4: FColorSelectedCaption := Value;
    5: FColorSelectedFont := Value;
  end;
end;

{ TVideoTrackProperty }

procedure TVideoTrackProperty.FontChanged(Sender: TObject);
begin
  inherited;
  with TimeLine do
    VideoGroup.Repaint;
end;

procedure TVideoTrackProperty.SetColors(Index: Integer; Value: TColor);
begin
  inherited;
  with TimeLine do
    VideoGroup.Repaint;
end;

{ TAudioTrackProperty }

procedure TAudioTrackProperty.FontChanged(Sender: TObject);
begin
  inherited;
  with TimeLine do
    AudioGroup.Repaint;
end;

procedure TAudioTrackProperty.SetColors(Index: Integer; Value: TColor);
begin
  inherited;
  with TimeLine do
    AudioGroup.Repaint;
end;

{ TDataTrackProperty }

procedure TDataTrackProperty.FontChanged(Sender: TObject);
begin
  inherited;
  with TimeLine do
    DataGroup.Repaint;
end;

procedure TDataTrackProperty.SetColors(Index: Integer; Value: TColor);
begin
  inherited;
  with TimeLine do
    DataGroup.Repaint;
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
  FLeftClicked := False;

//  Height := AControl.TimeZoneProperty.Height;
//  Align := alTop;
//  inherited Create(AOwner);
//  FControl := AControl;

//  ControlStyle := [csOpaque];

//  ControlStyle := ControlStyle + [csNoStdEvents	];
  //Doublebuffered := True;
end;

destructor TTimeZone.Destroy;
begin
  inherited Destroy;
end;

procedure TTimeZone.DrawTime;
var
  I, DisplayFrame: Integer;
  HorzScrollPos: Integer;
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
    F := Abs(AFrame);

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
//      R.Bottom := TimeLine.TimeZoneProperty.Height - 1;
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

      if (TimeLine.MarkIn >= FrameStart) and (TimeLine.MarkOut >= FrameStart) and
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
          Canvas.Brush.Color := MarkColor;
          Canvas.FillRect(Rect(L, T, L + W, T + H));
        end;
      end;

      Canvas.Pen.Color := BarColor;

      Canvas.Font.Assign(TimeLine.TimeZoneProperty.Font);
      Canvas.Font.Color := TimeLine.TimeZoneProperty.Font.Color;
//      ShowMessage(ColorToString(FTimeLine.TimeZoneProperty.Font.Color));
//      SetTextColor(Canvas.Handle, clSilver);
      if not TimeLine.Enabled then Canvas.Font.Color := clSilver;

      if (TimeLine.ScrollType = ssMetro) and (TimeLine.FHorzScrollControl <> nil) then
        HorzScrollPos := TimeLine.FHorzScrollControl.FScrollPosition
      else
        HorzScrollPos := TimeLine.HorzScrollBar.FScrollPosition;

      XPos := 0;
      I := TimeLine.GetFrameNumberFromXPos(TimeLine.CompositionBarProperty.Width + 1);

      SetBkMode(Canvas.Handle, Windows.TransParent);
//      SetBkColor(Canvas.Handle, TransParent);

      I := (((I - FrameStart) div (FrameSkip * FrameStep)) - 1) * (FrameSkip * FrameStep);
//      if (I < FrameStart) then I := FrameStart;

      StartFrameNumber := I;
      SkipCount := 0;
      DropFrameGap := 0;
      TCLeft  := 0;
      TCRight := 0;
      while True do //(XPos <= ClientWidth - 1) do
      begin
//        XPos := Trunc((I{ - FrameStart}) * (FrameGap / FrameSkip)) - TimeLine.FHorzScrollBar.FScrollPosition;//// (I / FrameSkip) * FrameGap - FControl.FAudioGroup.FScrollPosition + 1;
        XPos := Trunc((I{ - FrameStart}) * (FrameGap / FrameSkip)) - HorzScrollPos;//// (I / FrameSkip) * FrameGap - FControl.FAudioGroup.FScrollPosition + 1;

//        DropFrameGap := GetDropFrameGap(I - 1, FrameRate);
        DropFrameGap := GetDropFrameGap(I - 1 + DropFrameGap, FrameRate);
//        if (FrameSkip > FrameRate) then
        begin
          if (DropFrameGap > 0) then
            I := StartFrameNumber + FrameSkip * SkipCount - DropFrameGap
          else I := I;

          DisplayFrame := I + FrameStart;
          if (FFrameDayReset) then
          begin
            DisplayFrame := (DisplayFrame mod Round(FrameRate * SecsPerDay));
            if (DisplayFrame < 0) then
              DisplayFrame := DisplayFrame + Round(FrameRate * SecsPerDay);
          end;
        end;

          TCStr := FrameToTimeCode(DisplayFrame, FrameRate);
          if TCStr = '01:00:56:00' then
            TCStr := '01:00:56:00';
          if TCStr = '00:11:00:02' then
            TCStr := '00:11:00:02';
        if ((I + DropFrameGap) mod (FrameSkip * FrameStep) = 0) then
        begin
          TCStr := FrameToTimeCode(Abs(DisplayFrame), FrameRate);
          if (DisplayFrame < 0) then
            TCStr := '-' + TCStr;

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
        end
        else //if ((I + DropFrameGap) mod FrameSkip) = 0 then
        begin
          Canvas.MoveTo(XPos, BarGap + BarLarge - BarSmall);
          Canvas.LineTo(XPos, BarGap + BarLarge);
        end;

          if (XPos > ClientWidth - 1) then break;
        Inc(I, FrameSkip);
        Inc(SkipCount);
      end;

      Canvas.Pen.Color := MarkLineColor;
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

    if (TimeLine.VideoGroupProperty.Visible) then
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
////  FScrollPosition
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
//      iPos := Trunc(I * (FrameGap / FrameSkip)) - TimeLine.FAudioGroup.FScrollPosition;//// (I / FrameSkip) * FrameGap - FControl.FAudioGroup.FScrollPosition + 1;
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
//        TC := FrameToTimeCode(I, FrameRate);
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
//        TC := FrameToTimeCode(I, FrameRate);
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

procedure TTimeZone.Paint;
begin
  inherited;
  DrawTime;
end;

function TTimeZone.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
  Result.Bottom := TimeLine.TimeZoneProperty.Height - 1;
end;

procedure TTimeZone.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
  F: Integer;
begin
//  if GetParentForm(Self).Active then GetParentForm(Self).Caption := 'Active'
//  else GetParentForm(Self).Caption := 'Not Active';
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseDown1 ');
  inherited MouseDown(Button, Shift, X, Y);

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseDown(Button, Shift, P.X, P.Y);

  if (Button = mbLeft) and (TimeLine.FrameSelectEnabled) then
  begin
    FLeftClicked := True;
    TimeLine.FLeftClicked := True;
    TimeLine.SetFocus;
    TimeLine.FRailInnered := True;
    TimeLine.RailControl.FSplitSaveFrameNumber := TimeLine.FrameNumber;

    TimeLine.DrawLinePrev;

{    F := TimeLine.GetFrameNumberFromXPos(X + TimeLine.CompositionBarProperty.Width + 1);
    if (F > TimeLine.ViewMaxFrameNumber) then TimeLine.ViewSplitter;  }

    TimeLine.FrameNumber := TimeLine.GetFrameNumberFromXPos(X + TimeLine.CompositionBarProperty.Width + 1);
    TimeLine.TimecodeBar.FrameNumber := FTimeLine.FrameNumber;
    if (TimeLine.FrameNumber < TimeLine.ViewMinFrameNumber) or
       (TimeLine.FrameNumber > TimeLine.ViewMaxFrameNumber) then
    begin
      TimeLine.ViewSplitter;
      TimeLine.FViewSplitter := True;
    end;

//    TimeLine.DrawRail;

    if Assigned(TimeLine.FOnFrameNumberSelectedEvent) then
    begin
      TimeLine.FOnFrameNumberSelectedEvent(TimeLine, TimeLine.FrameNumber);
    end;
  end;
end;

procedure TTimeZone.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewLineXPos: Integer;
  F: Integer;
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);

  with TimeLine do
  begin
    if not (ssLeft in Shift) then
    begin
      F := GetFrameNumberFromXPos(X + CompositionBarProperty.Width + 1);
      with TimeZoneProperty do
      begin
        if X < 0 then
          NewLineXPos := GetFrameNumberFromXPos(CompositionBarProperty.Width + 1)
        else if X >= Self.ClientWidth then
          NewLineXPos := GetFrameNumberFromXPos(Self.ClientWidth + CompositionBarProperty.Width)
        else NewLineXPos := GetXPosFromFrameNumber(F);
      end;
      if FLineXPos <> NewLineXPos then
      begin
        DrawLinePrev;
        FLineXPos := NewLineXPos;
        DrawLineNext;
      end;
    end;
  end;

  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseMove(Shift, P.X, P.Y);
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
  begin
    if TimeLine.FRailInnered then
      if InRange(X, 0, ClientWidth - 1) then
        TimeLine.DrawLineNext;

    TimeLine.FRailInnered := False;
    TimeLine.FLeftClicked := False;

    FLeftClicked := False;
  end;
end;

procedure TTimeZone.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  R: TRect;
begin
//  inherited;
  Message.Result := 1;
exit;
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
end;

{ TRailControl }

constructor TRailControl.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := FTimeLine;

  FFrameNumber := -1;
  FSplitSaveFrameNumber := FFrameNumber;

//  ParentColor := True;
  //Doublebuffered := True;
end;

destructor TRailControl.Destroy;
begin
  inherited Destroy;
end;

procedure TRailControl.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
var
  P: TPoint;
begin
  inherited DragOver(Source, X, Y, State, Accept);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.DragOver(Source, P.X, P.Y, State, Accept);
end;

procedure TRailControl.Paint;
var
  XPos, YPos: Integer;
begin
  inherited;
  with TimeLine.TimeZoneProperty do
  begin
    XPos := (RailImage.Width div 2);
    YPos := (Height - RailImage.Height);

    Canvas.Draw(0, YPos, RailImage.Graphic);

    Canvas.Brush.Color := RailBarColor;
    Canvas.Brush.Style := bsSolid;
    PatBlt(Canvas.Handle, XPos, YPos + RailImage.Height, 1, ClientHeight - 1, PATCOPY);
  end;
end;

procedure TRailControl.CreateWnd;
begin
  inherited;
end;

procedure TRailControl.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
//  Params.Style := Params.Style or WS_CHILD;
//  Params.ExStyle := Params.ExStyle or WS_EX_TOPMOST;
//  with Params do
//  begin
//    WindowClass.style := WindowClass.style and (not CS_HREDRAW) and (not CS_VREDRAW);
//  end;
end;

function TRailControl.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure TRailControl.SetFrameNumber(Value: Integer);
var
  SaveFrameNumber: Integer;
  SaveDragSelecting: Boolean;
  PreX, CurX: Integer;
  L: Integer;
begin
  SaveFrameNumber := FFrameNumber;

//  if (FFrameNumber <> Value) then
  begin
    if (not TimeLine.FHorzScrolling) and
       ((TimeLine.DragSelecting) or
        (TimeLine.TrimTracking) or
        (TimeLine.TrimTransitioning) or
        (TimeLine.FAudioGroupBarVertSplitInnered) or
        (TimeLine.FAudioGroupVertSplitInnered) or
        (TimeLine.FDataGroupBarVertSplitInnered) or
        (TimeLine.FDataGroupVertSplitInnered) or
        (TimeLine.FCompVertSplitInnered) or
        (TimeLine.FCompHorzSplitInnered)) then
    begin
      PreX := TimeLine.GetXPosFromFrameNumber(FFrameNumber);

//      GetParentForm(Self).Caption := Format('%d, %d', [PreX, TimeLine.FDragXPos]);
    end;

    if (TimeLine.FDragTracking) then
    begin
      TimeLine.DrawRailPrev;
      if TimeLine.FDragStart then
      begin
        TimeLine.FDragImage.HideDragImage;
      end;
    end;

    FFrameNumber := Value;
    SetPosition;
//    Repaint;

    if (TimeLine.FDragTracking) then
    begin
      if TimeLine.FDragStart then
      begin
        TimeLine.FDragImage.ShowDragImage;
        TimeLine.FDragStart := False;
      end;
      TimeLine.DrawRailNext;
    end;

    if (TimeLine.TimeZoneProperty.Snap) and (TimeLine.FDragSaveHotSpotX <> 0) then //= TimeLine.FDragSplitXPos) then
    begin
//      Repaint;
      TimeLine.DrawDragLineNext(False);
    end;

    if (not TimeLine.FHorzScrolling) and
       ((TimeLine.DragSelecting) or
        (TimeLine.TrimTracking) or
        (TimeLine.TrimTransitioning) or
        (TimeLine.FAudioGroupBarVertSplitInnered) or
        (TimeLine.FAudioGroupVertSplitInnered) or
        (TimeLine.FDataGroupBarVertSplitInnered) or
        (TimeLine.FDataGroupVertSplitInnered) or
        (TimeLine.FCompVertSplitInnered) or
        (TimeLine.FCompHorzSplitInnered)) then
    begin
      CurX := TimeLine.GetXPosFromFrameNumber(FFrameNumber);
      if PreX <> CurX then
      begin
//        Repaint;

        if (TimeLine.DragSelecting) then
        begin
          TimeLine.DrawDragSelectRect(PreX);
          TimeLine.DrawDragSelectRect(CurX);
        end
        else if (TimeLine.TrimTracking) then
        begin
          TimeLine.DrawTrackTrimRect(PreX);
          TimeLine.DrawTrackTrimRect(CurX);
        end
        else if (TimeLine.TrimTransitioning) then
        begin
          TimeLine.DrawTransitionTrimRect(PreX);
          TimeLine.DrawTransitionTrimRect(CurX);
        end
        else if (TimeLine.FAudioGroupBarVertSplitInnered) or
                (TimeLine.FAudioGroupVertSplitInnered) or
                (TimeLine.FDataGroupBarVertSplitInnered) or
                (TimeLine.FDataGroupVertSplitInnered) or
                (TimeLine.FCompVertSplitInnered) then
        begin
          TimeLine.DrawVertSplit(PreX);
          TimeLine.DrawVertSplit(CurX);
        end
        else if (TimeLine.FCompHorzSplitInnered) then
        begin
          TimeLine.DrawHorzSplit(PreX);
          TimeLine.DrawHorzSplit(CurX);
        end;
      end;
    end;
  end;
end;

procedure TRailControl.SetPosition;
var
  X, L: Integer;
  MinX, MaxX: Integer;
  hd: HDWP;
begin
  inherited;
  // Setting Left Position
  TimeLine.DrawLinePrev;
  X := TimeLine.GetXPosFromFrameNumber(Self.FrameNumber);


  L := X - (TimeLine.TimeZoneProperty.RailImage.Width div 2);

  if (TimeLine.FDragImage <> nil) and
     (TimeLine.FDragImage.Dragging) and
     (TimeLine.FDragAccept) then
  begin
//    if InRange(X, TimeLine.GetDragRect.Left, TimeLine.GetDragRect.Right + 10) then
    begin
  TimeLine.Canvas.Lock;
//    TimeLine.FDragImage.BeginUpdate;
//    TimeLine.FDragImage.EndDrag;
//    TimeLine.FDragImage.HideDragImage;
    end;
  end;
//  if TimeLine.TrimTracking then TimeLine.DrawTrackTrimRect;

//ImageList_DragShowNoLock(False);
  MakeTransparentArea(L);
//  SetWindowPos(Handle, HWND_TOPMOST, X, 0, Width, Height, SWP_NOZORDER);// or SWP_NOSIZE or SWP_NOACTIVATE or SWP_NOZORDER);
//SetWindowPos(Handle, HWND_TOPMOST, L, 0, 0, 0, SWP_NOSIZE or SWP_NOZORDER);
//    if TimeLine.FDragImage <> nil then
//      TimeLine.FDragImage.HideDragImage;
  MoveWindow(Handle, L, 0, Width, Height, True);
  UpdateWindow(TimeLine.Handle);
//  TimeLine.Perform(WM_PAINT, TimeLine.Canvas.Handle, 0);
  Repaint;
  if (TimeLine.FDragAccept) and
     (TimeLine.FDragImage <> nil) and
     (TimeLine.FDragImage.Dragging) then
  begin
//    if InRange(X, TimeLine.GetDragRect.Left, TimeLine.GetDragRect.Right + 10) then
    begin
//  Repaint;
//    TimeLine.FDragImage.ShowDragImage;
//    TimeLine.FDragImage.BeginDrag(FTimeLine.FDragControl.Handle, 0, 0);;
//    TimeLine.FDragImage.EndUpdate;
  TimeLine.Canvas.Unlock;
    end;
  end;
//  if TimeLine.TrimTracking then TimeLine.DrawTrackTrimRect;
//ImageList_DragShowNoLock(True);
//  Repaint;
//    if TimeLine.FDragImage <> nil then
//      TimeLine.FDragImage.ShowDragImage;
//  TimeLine.DrawDragLineNext;
//  if (TimeLine.TimeZoneProperty.Snap) and (TimeLine.FDragXPos = X) then
//    TimeLine.DrawDragLineNext;
//  if (TimeLine.TimeZoneProperty.Snap) and (TimeLine.FDragXPos = X) then
//    TimeLine.DrawDragLineNext;
end;

procedure TRailControl.ClearTransparentArea;
var
  X: Integer;
  TransColor: TColor;
  XPos, YPos: Integer;
  FullRgn: HRGN;
  ExtractRgn: HRGN;
  LineRgn: HRGN;
begin
  inherited;
    FullRgn := CreateRectRgn(0, 0, 0, 0);
    SetWindowRgn(Handle, FullRgn, True);
    DeleteObject(FullRgn);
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
  RailBitmap := TBitmap.Create;
  try
  RailBitmap.Assign(TimeLine.TimeZoneProperty.RailImage.Graphic);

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

  if (not TimeLine.FDragTracking) then
  begin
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
  end;

  SetWindowRgn(Handle, FullRgn, True);
  DeleteObject(ExtractRgn);
  DeleteObject(LineRgn);
  DeleteObject(FullRgn);
  finally
    RailBitmap.Free;
  end;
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
//  inherited;
  Message.Result := 1;
//inherited;
exit;
  R := ClientRect;
{  Canvas.Pen.Color := $0097A3A5;
  Canvas.MoveTo(R.Left, R.Top);
  Canvas.LineTo(R.Right, R.Top); }

  Message.Result := 0;
end;

procedure TRailControl.WMWindowPosChanged(var Message: TWMWindowPosChanged);
begin
//  UpdateWindow(TimeLine.Handle);
  inherited;
end;

procedure TRailControl.WMWindowPosChanging(var Message: TWMWindowPosChanging);
begin
  inherited;
//  UpdateWindow(TimeLine.Handle);
end;

procedure TRailControl.WMMove(var Message: TWMMove);
begin
//  UpdateWindow(TimeLine.Handle);
  inherited;
end;

procedure TRailControl.CMDrag(var Message: TCMDrag);
begin
  inherited;
  TimeLine.CMDrag(Message);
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
//  Canvas.FillRect(ClientRect);
end;

procedure TDragControl.CreateWnd;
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
//  inherited;
  Message.Result := 1;
exit;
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

{ TBottomLineControl }

constructor TBottomLineControl.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;
end;

destructor TBottomLineControl.Destroy;
begin
  inherited Destroy;
end;

procedure TBottomLineControl.Paint;
var
  R: TRect;
begin
  inherited;

  R := ClientRect;
  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
  Canvas.MoveTo(R.Left, R.Bottom - 1);
  Canvas.LineTo(R.Right, R.Bottom - 1);
end;

{ TGroup }

constructor TGroup.Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  FGroupBar := AGroupBar;
  Parent := ATimeLine;

  FBottomLineControl := TBottomLineControl.Create(ATimeLine);
//  FBottomLineControl.Name := 'FBottomLineControl';
  FBottomLineControl.Parent := Self;

  FVertScrollRange := 0;
  FVertScrollPosition := 0;

  //Doublebuffered := True;
end;

destructor TGroup.Destroy;
begin
  FreeAndNil(FBottomLineControl);

  inherited Destroy;
end;

function TGroup.GetCompositionHeight: Integer;
begin
end;

procedure TGroup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
//  if TimeLine.WorkAreaVisible then
    Params.Style := Params.Style or WS_VSCROLL{ or WS_BORDER};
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

procedure TGroup.UpdateVertScrollPosition(ADeltaPosition: Integer);
begin
  FVertScrollPosition := FVertScrollPosition + ADeltaPosition;

  if (TimeLine <> nil) then
  begin
    with TimeLine do
    begin
      if DragTracking then
      begin
        if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
          DrawDragLinePrev;

        FDragSaveHotSpotX := 0;

        if FDragImage <> nil then
        begin
          DrawRailPrev;
          FDragImage.HideDragImage;
          DrawRailNext;
        end;
        FDragScrolled := True;
      end;

      if DragSelecting then
      begin
        DrawDragSelectRect;
        Dec(FDragSelectRect.Top, ADeltaPosition);
        DrawDragSelectRect;
        DragTrackSelect(FDragSelectMode);
        DrawDragSelectRect;
      end;

      if TrimTracking then
      begin
        if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
          DrawDragLinePrev;
        FDragSaveHotSpotX := 0;
        Dec(FDragSourcePoint.Y, ADeltaPosition);
      end;

      if TrimTransitioning then
      begin
        Dec(FDragSourcePoint.Y, ADeltaPosition);
      end;
    end;
  end;

  AdjustComposition;
  FGroupBar.AdjustComposition;

  if (TimeLine <> nil) then
  begin
    with TimeLine do
    begin
      DrawRail;

      if DragTracking then
      begin
        FDragReCreateImage := True;
      end;

      if DragSelecting then
      begin
        DrawDragSelectRect;
      end;

      if TrimTracking then
      begin
        DrawTrackTrimRect;
      end;

      if TrimTransitioning then
      begin
        DrawTransitionTrimRect;
      end;
    end;
  end;

  if (Self is TVideoGroup) and (Assigned(TimeLine.FOnVideoGroupVertScrollEvent)) then
    TimeLine.FOnVideoGroupVertScrollEvent(TimeLine, TimeLine.VideoVertScroll.ScrollPosition)
  else if (Self is TAudioGroup) and (Assigned(TimeLine.FOnAudioGroupVertScrollEvent)) then
    TimeLine.FOnAudioGroupVertScrollEvent(TimeLine, TimeLine.AudioVertScroll.ScrollPosition)
  else if (Self is TDataGroup) and (Assigned(TimeLine.FOnDataGroupVertScrollEvent)) then
    TimeLine.FOnDataGroupVertScrollEvent(TimeLine, TimeLine.DataVertScroll.ScrollPosition);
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
  if (FVertScrollRange = 0) then exit;

  ScrollUnit := 8;

  SI.cbSize := sizeof(SI);
  SI.fMask := SIF_ALL;
  GetScrollInfo(Handle, SB_VERT, SI);

  NewPos := FVertScrollPosition;
  case Message.ScrollCode of
    SB_TOP: NewPos := 0;
    SB_BOTTOM: NewPos := FVertScrollRange;
    SB_PAGEUP: Dec(NewPos, (ClientHeight div ScrollUnit) * ScrollUnit);
    SB_PAGEDOWN: Inc(NewPos, (ClientHeight div ScrollUnit) * ScrollUnit);
    SB_LINEUP: Dec(NewPos, ScrollUnit);
    SB_LINEDOWN: Inc(NewPos, ScrollUnit);
    SB_THUMBTRACK, SB_THUMBPOSITION: NewPos := SI.nTrackPos;
  end;
  if (NewPos < 0) then NewPos := 0;
  if (NewPos > FVertScrollRange - SI.nPage + 1) then NewPos := FVertScrollRange - SI.nPage + 1;

//  if FVertScrollPosition = NewPos then exit;

  SetScrollPos(Handle, SB_VERT, NewPos, True);
  FVertScrollPosition := NewPos;
  AdjustComposition;
  FGroupBar.AdjustComposition;
//  TimeLine.DrawRail;

//  Repaint;
//  TimeLine.TimeZone.Repaint;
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
//  inherited;
  Message.Result := 1;
exit;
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

procedure TVideoGroup.Invalidate;
begin
  DrawCompBitmap;
  inherited;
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

procedure TVideoGroup.WMVScroll(var Message: TWMVScroll);
begin
  inherited;
  if (TimeLine = nil) then exit;

  if Assigned(TimeLine.FOnVideoGroupVertScrollEvent) then TimeLine.FOnVideoGroupVertScrollEvent(TimeLine, FVertScrollPosition);
end;

procedure TVideoGroup.DrawCompBitmap;
var
  I: Integer;
begin
  with TimeLine do
    for I := 0 to VideoCompositionList.Count - 1 do
      VideoCompositions[I].DrawCanvasBitmap;
end;

procedure TVideoGroup.Paint;
var
  R: TRect;
  I: Integer;
  Panel: TVideoComposition;
begin
  inherited;
  R := ClientRect;
//  Canvas.Rectangle(R);
//  InflateRect(R, -1, -1);
  with TimeLine do
    if VideoCompositionList.Count > 0 then
      if VideoCompositions[VideoCompositionList.Count - 1] <> nil then
        R.Bottom := VideoCompositions[VideoCompositionList.Count - 1].Top;

  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  if (TimeLine.VideoCompositionList.Count <= 0) then
  begin
    if (TimeLine.DataGroupProperty.Visible) or (TimeLine.AudioGroupProperty.Visible) then
    begin
      R := ClientRect;
      Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
      Canvas.MoveTo(R.Left, R.Bottom - 1);
      Canvas.LineTo(R.Right, R.Bottom - 1);
    end;
  end;
end;

function TVideoGroup.GetCompositionHeight: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
  begin
    Inc(Result, TimeLine.VideoCompositions[I].Height);
    if (I > 0) then Dec(Result, 1);
  end;
//  Dec(Result, 2);
//  Inc(Result, CompositionBarProperty.CaptionHeight - 1);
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

procedure TVideoGroup.Repaint; 
begin
  DrawCompBitmap;
  inherited;
end;

procedure TVideoGroup.AdjustComposition;
var
  I: Integer;
  Panel: TVideoComposition;
  PanelTop: Integer;
  L, T, W, H: Integer;
begin
  if TimeLine.VideoCompositionList.Count <= 0 then exit;

{  PanelTop := -VertScrollPosition + 30;//(VertScrollRange - TimeLine.GetVideoCompositionHeight);

  for I := TimeLine.VideoCompositionList.Count - 1 downto 0 do
  begin
    if TimeLine.VideoCompositions[I] = nil then Continue;

    Panel := TimeLine.VideoCompositions[I];
    L := 0;
    T := PanelTop;
    W := ClientWidth;
    H := Panel.Height;
    Panel.SetBounds(L, T, W, H);
    PanelTop := Panel.Top + Panel.Height - 1;
  end;
  UpdateWindow(Handle);

  exit; }
  if ClientHeight > GetCompositionHeight then
    PanelTop := ClientHeight {- VertScrollPosition }- 1
  else
  begin
//    if (TimeLine.ScrollType = ssMetro) and (TimeLine.FVideoVertScroll <> nil) then
//      PanelTop := GetCompositionHeight - TimeLine.FVideoVertScroll.FScrollPosition// - 1;
//    else
      PanelTop := GetCompositionHeight - TimeLine.VideoVertScrollPosition;// - 1;
  end;

  FBottomLineControl.SetBounds(0, PanelTop, ClientWidth, 1);

  for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
  begin
    if TimeLine.VideoCompositions[I] = nil then Continue;

    Panel := TimeLine.VideoCompositions[I];
    L := 0;
    T := PanelTop - Panel.Height + 1;
    W := Width - TimeLine.FVertScrollWidth;
    H := Panel.Height;
    Panel.SetBounds(L, T, W, H);
    PanelTop := Panel.Top;
  end;

{  for I := TimeLine.VideoCompositionList.Count - 1 downto 0 do
  begin
    if TimeLine.VideoCompositions[I] = nil then Continue;

    Panel := TimeLine.VideoCompositions[I];
    Panel.BringToFront;
  end;  }

//  FBottomLineControl.BringToFront;

  UpdateWindow(Handle);
end;

{ TAudioGroup }

constructor TAudioGroup.Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar);
begin
  inherited Create(ATimeLine, AGroupBar);
  //Doublebuffered := True;
end;

destructor TAudioGroup.Destroy;
begin
  inherited Destroy;
end;

procedure TAudioGroup.Invalidate;
begin
  DrawCompBitmap;
  inherited;
end;

procedure TAudioGroup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
//  if TimeLine.WorkAreaVisible then
//    Params.Style := Params.Style or WS_HSCROLL;
//  else
//    Params.Style := Params.Style or not WS_HSCROLL
end;

procedure TAudioGroup.DrawCompBitmap;
var
  I: Integer;
begin
  with TimeLine do
    for I := 0 to AudioCompositionList.Count - 1 do
      AudioCompositions[I].DrawCanvasBitmap;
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
      if AudioCompositions[AudioCompositionList.Count - 1] <> nil then
        R.Top := AudioCompositions[AudioCompositionList.Count - 1].Top + AudioCompositions[AudioCompositionList.Count - 1].Height;

  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  if (TimeLine.AudioCompositionList.Count <= 0) then
  begin
    if (TimeLine.VideoGroupProperty.Visible) or (TimeLine.DataGroupProperty.Visible) then
    begin
      R := ClientRect;
      Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
      Canvas.MoveTo(R.Left, R.Top);
      Canvas.LineTo(R.Right, R.Top);
    end;
  end;
end;

function TAudioGroup.GetCompositionHeight: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
  begin
    Inc(Result, TimeLine.AudioCompositions[I].Height);
    if (I > 0) then Dec(Result, 1);
  end;
//  Dec(Result, 2);
//  Inc(Result, CompositionBarProperty.CaptionHeight - 1);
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

procedure TAudioGroup.Repaint; 
begin
  DrawCompBitmap;
  inherited;
end;

procedure TAudioGroup.AdjustComposition;
var
  I: Integer;
  Panel: TAudioComposition;
  PanelTop: Integer;
  L, T, W, H: Integer;
begin
  if TimeLine.AudioCompositionList.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoGroup.ClientHeight + FVideoCompositionList.Count - 1) div FVideoCompositionList.Count;
  PanelTop := -VertScrollPosition;

  for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
  begin
    if TimeLine.AudioCompositions[I] = nil then Continue;

    Panel := TimeLine.AudioCompositions[I];
    L := 0;
    T := PanelTop;
    W := ClientWidth;
    H := Panel.Height;
    Panel.SetBounds(L, T, W, H);
    PanelTop := Panel.Top + Panel.Height - 1;
  end;

  FBottomLineControl.SetBounds(0, PanelTop, ClientWidth, 1);

  UpdateWindow(Handle);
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

procedure TAudioGroup.WMVScroll(var Message: TWMVScroll);
begin
  inherited;
  if (TimeLine = nil) then exit;

  if Assigned(TimeLine.FOnAudioGroupVertScrollEvent) then TimeLine.FOnAudioGroupVertScrollEvent(TimeLine, FVertScrollPosition);
end;

{ TDataGroup }

constructor TDataGroup.Create(ATimeLine: TWMTimeLine; AGroupBar: TGroupBar);
begin
  inherited Create(ATimeLine, AGroupBar);
end;

destructor TDataGroup.Destroy;
begin
  inherited Destroy;
end;

procedure TDataGroup.Invalidate;
begin
  DrawCompBitmap;
  inherited;
end;

procedure TDataGroup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
end;

procedure TDataGroup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
  I: Integer;
  Panel: TVideoComposition;
begin
//  inherited;
  Message.Result := 1;
end;

procedure TDataGroup.WMVScroll(var Message: TWMVScroll);
begin
  inherited;
  if (TimeLine = nil) then exit;

  if Assigned(TimeLine.FOnDataGroupVertScrollEvent) then TimeLine.FOnDataGroupVertScrollEvent(TimeLine, FVertScrollPosition);
end;

procedure TDataGroup.DrawCompBitmap;
var
  I: Integer;
begin
  with TimeLine do
    for I := 0 to DataCompositionList.Count - 1 do
      DataCompositions[I].DrawCanvasBitmap;
end;

procedure TDataGroup.Paint;
var
  R: TRect;
  I: Integer;
  Panel: TDataComposition;
begin
  inherited;
  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if DataCompositionList.Count > 0 then
      if DataCompositions[DataCompositionList.Count - 1] <> nil then
        R.Top := DataCompositions[DataCompositionList.Count - 1].Top + DataCompositions[DataCompositionList.Count - 1].Height;

  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  if TimeLine.DataCompositionList.Count <= 0 then
  begin
    R := ClientRect;
    Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;

    if (TimeLine.VideoGroupProperty.Visible) then
    begin
      Canvas.MoveTo(R.Left, R.Top);
      Canvas.LineTo(R.Right, R.Top);
    end;

    if (TimeLine.AudioGroupProperty.Visible) then
    begin
      Canvas.MoveTo(R.Left, R.Bottom - 1);
      Canvas.LineTo(R.Right, R.Bottom - 1);
    end;
  end;
end;

function TDataGroup.GetCompositionHeight: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to TimeLine.DataCompositionList.Count - 1 do
  begin
    Inc(Result, TimeLine.DataCompositions[I].Height);
    if (I > 0) then Dec(Result, 1);
  end;
//  Dec(Result, 2);
//  Inc(Result, CompositionBarProperty.CaptionHeight - 1);
end;

function TDataGroup.GetMinInPoint: Integer;
var
  I: Integer;
begin
  Result := MaxInt;
  for I := 0 to TimeLine.DataCompositionList.Count - 1 do
    Result := Min(Result, TimeLine.DataCompositions[I].MinInPoint);
end;

function TDataGroup.GetMaxOutPoint: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
    Result := Max(Result, TimeLine.DataCompositions[I].MaxOutPoint);
end;

procedure TDataGroup.Repaint;
begin
  DrawCompBitmap;
  inherited;
end;

procedure TDataGroup.AdjustComposition;
var
  I: Integer;
  Panel: TDataComposition;
  PanelTop: Integer;
  L, T, W, H: Integer;
begin
  if TimeLine.DataCompositionList.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoGroup.ClientHeight + FVideoCompositionList.Count - 1) div FVideoCompositionList.Count;
  PanelTop := -VertScrollPosition;

  for I := 0 to TimeLine.DataCompositionList.Count - 1 do
  begin
    if TimeLine.DataCompositions[I] = nil then Continue;

    Panel := TimeLine.DataCompositions[I];
    L := 0;
    T := PanelTop;
    W := ClientWidth;
    H := Panel.Height;
    Panel.SetBounds(L, T, W, H);
    PanelTop := Panel.Top + Panel.Height - 1;
  end;

  FBottomLineControl.SetBounds(0, PanelTop, ClientWidth, 1);

  UpdateWindow(Handle);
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


  FFilterGraph := TWMFilterGraph.Create(nil);

  FVideoSampleGrabber := TWMSampleGrabber.Create(nil);
  FVideoSampleGrabber.FilterGraph          := FFilterGraph;
//  FVideoSampleGrabber.MediaType.MajorType  := MEDIATYPE_Video;
//  FVideoSampleGrabber.MediaType.SubType    := MEDIASUBTYPE_PCM;
//  FVideoSampleGrabber.MediaType.FormatType := FORMAT_WaveFormatEx;

  FFilterGraph.Active := True;

//  CoCreateInstance(CLSID_MediaDet, nil, CLSCTX_INPROC_SERVER, IID_IMediaDet, FMediaDet);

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
  FLastAvailableFrame := -1;

  FHasVideo := False;
  FHasAudio := False;

  FFrameAspectRatioX := 16;
  FFrameAspectRatioY := 9;
  FFrameAspectRatio := 1.0;

  FDisplayAspectRatioX := 16;
  FDisplayAspectRatioY := 9;
  FDisplayAspectRatio := 1.0;

  FPixelAspectRatio := 1.0;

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

constructor TMediaProperty.Create(AWaveformAutoCreate: Boolean);
begin
  Create;
  FWaveformAutoCreate := AWaveformAutoCreate;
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

  if Assigned(FFileStream) then
    FreeAndNil(FFileStream);

  if Assigned(FWaveformStream) then
    FreeAndNil(FWaveformStream);

  ClearThumbnailList;
  if Assigned(FPosterImage) then FreeAndNil(FPosterImage);
//  if Assigned(FOriginImage) then FreeAndNil(FOriginImage);
  if Assigned(FFirstAvailableImage) then FreeAndNil(FFirstAvailableImage);
  if Assigned(FLastAvailableImage) then FreeAndNil(FLastAvailableImage);

  if (FMediaControl <> nil) then FMediaControl := nil;
  if (FMediaSeeking <> nil) then FMediaSeeking := nil;

  if (FFilterGraph <> nil) then
  begin
    FFilterGraph.Stop;
    FFilterGraph.ClearGraph;
    FFilterGraph.Active := False;
    FreeAndNil(FFilterGraph);
  end;

  if (FVideoSampleGrabber <> nil) then
  begin
    FVideoSampleGrabber.FilterGraph := nil;
    FreeAndNil(FVideoSampleGrabber);
  end;

  if (FMediaSeeking <> nil) then
    FMediaSeeking := nil;

//  FMediaDet := nil;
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
    FFileStream := TFileStream.Create(FFileName, fmOpenRead or fmShareDenyNone);
    FFileSize := MediaProperty.FileSize;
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

//    if Assigned(MediaProperty.OriginImage) then
//    begin
//      FOriginImage := TBitmap.Create;
//      FOriginImage.Assign(MediaProperty.OriginImage);
//    end;

    FFirstAvailableFrame := MediaProperty.FirstAvailableFrame;
    if Assigned(MediaProperty.FirstAvailableImage) then
    begin
      FFirstAvailableImage := TBitmap.Create;
      FFirstAvailableImage.Assign(MediaProperty.FirstAvailableImage);
    end;

    FLastAvailableFrame := MediaProperty.LastAvailableFrame;
    if Assigned(MediaProperty.LastAvailableImage) then
    begin
      FLastAvailableImage := TBitmap.Create;
      FLastAvailableImage.Assign(MediaProperty.LastAvailableImage);
    end;

    FHasVideo := MediaProperty.HasVideo;
    FHasAudio := MediaProperty.HasAudio;

    FFrameAspectRatioX := MediaProperty.FrameAspectRatioX;
    FFrameAspectRatioY := MediaProperty.FrameAspectRatioY;
    FFrameAspectRatio  := MediaProperty.FrameAspectRatio;

    FDisplayAspectRatioX := MediaProperty.DisplayAspectRatioX;
    FDisplayAspectRatioY := MediaProperty.DisplayAspectRatioY;
    FDisplayAspectRatio  := MediaProperty.DisplayAspectRatio;

    FPixelAspectRatio := MediaProperty.PixelAspectRatio;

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
    if (FWaveformPath = '') then
      FWaveformPath := ExtractFilePath(Value);

    FWaveformPath := IncludeTrailingPathDelimiter(FWaveformPath);
    FWaveformFileName := Format('%s%s.wfm1', [FWaveformPath, ExtractFileName(Value)]);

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

procedure TMediaProperty.SetProperties;
var
  LAVSplitter: IBaseFilter;
  LAVVideo: IBaseFilter;
  LAVAudio: IBaseFilter;
  VideoNullRenderer: IBaseFilter;

  StreamSelect: IAMStreamSelect;

  PriorStmGroup: Integer;
  StmPMT: PAMMediaType;
  StmFlags: DWORD;
  StmLCID: LCID;
  StmGroup: DWORD;
  StmName: PWideChar;
  StmObject: IUnknown;
  StmUnk: IUnknown;

  SplitterInPinCount, SplitterOutPinCount: Cardinal;
  SplitterOutPin: IPin;
  VideoInPin, VideoOutPin: IPin;
  VideoGrabberInPin, VideoGrabberOutPin: IPin;
  VideoNullRendererInPin: IPin;

  AudioInPin, AudioOutPin: IPin;

  AudioDMOFilter: IBaseFilter;
  AudioDMOWrapper: IDMOWrapperFilter;

  EnumMT: IEnumMediaTypes;
  pmt: PAMMediaType;

  PBmi: PBitmapInfoHeader;
  PWfx: PWaveFormatExtensible;
  MediaFilter: IMediaFilter;

  State: TFilterState;
  SeekPos: TReferenceTime;


  a: Int64;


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

  function GetFrameRate(const MediaType: TAMMediaType): Double;
  var
    AvgTimePerFrame: Int64;
  begin
    Result := 1;
    if (MediaType.pbFormat = nil) then exit;

    if ((IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo)) or
        (IsEqualGUID(MediaType.formattype, FORMAT_MPEGVideo))) and
       (MediaType.cbFormat >= Sizeof(TVideoInfoHeader)) then
      AvgTimePerFrame := PVideoInfoHeader(MediaType.pbFormat)^.AvgTimePerFrame
    else if ((IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo2)) or
             (IsEqualGUID(MediaType.formattype, FORMAT_MPEG2Video))) and
            (MediaType.cbFormat >= Sizeof(TVideoInfoHeader2)) then
      AvgTimePerFrame := PVideoInfoHeader2(MediaType.pbFormat)^.AvgTimePerFrame
    else exit;

    Result := Trunc((UNITS / AvgTimePerFrame) * 100) / 100;
  end;

  procedure GetPictAspectRatio(const MediaType: TAMMediaType; var APictAspectRatioX, APictAspectRatioY: DWORD; var APictAspectRatio: Single);
  begin
    APictAspectRatioX := FFrameAspectRatioX;
    APictAspectRatioY := FFrameAspectRatioY;

    if (MediaType.pbFormat = nil) then exit;

    if ((IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo2)) or
        (IsEqualGUID(MediaType.formattype, FORMAT_MPEG2Video))) and
       (MediaType.cbFormat >= Sizeof(TVideoInfoHeader2)) then
    begin
      APictAspectRatioX := PVideoInfoHeader2(MediaType.pbFormat)^.dwPictAspectRatioX;
      APictAspectRatioY := PVideoInfoHeader2(MediaType.pbFormat)^.dwPictAspectRatioY;
    end;

    APictAspectRatio := APictAspectRatioX / APictAspectRatioY;
  end;

  function GetBmiHeader(const MediaType: TAMMediaType): PBitmapInfoHeader;
  begin
    Result := nil;
    if (MediaType.pbFormat = nil) then exit;

//    ShowMessage(GetGUIDString(MediaType.subtype));
//    ShowMessage(GUIDToString(MediaType.subtype));
    if ((IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo)) or
        (IsEqualGUID(MediaType.formattype, FORMAT_MPEGVideo))) and
       (MediaType.cbFormat >= Sizeof(TMPEG1VideoInfo)) then
      Result := @PVideoInfoHeader(MediaType.pbFormat)^.bmiHeader
    else if ((IsEqualGUID(MediaType.formattype, FORMAT_VideoInfo2)) or
             (IsEqualGUID(MediaType.formattype, FORMAT_MPEG2Video))) and
            (MediaType.cbFormat >= Sizeof(TVideoInfoHeader2)) then
      Result := @PVideoInfoHeader2(MediaType.pbFormat)^.bmiHeader;
  end;

  function GetWaveFormatEx(const MediaType: TAMMediaType): PWaveFormatExtensible;
  begin
    Result := nil;
    if (MediaType.pbFormat = nil) then exit;

//    ShowMessage(GUIDToString(MediaType.subtype));
    if (IsEqualGUID(MediaType.formattype, FORMAT_WaveFormatEx)) and
       (MediaType.cbFormat > 0) and
       (MediaType.pbFormat <> nil) then
    begin
      Result := PWaveFormatExtensible(MediaType.pbFormat);
{      if (Result^.Format.wFormatTag <> WAVE_FORMAT_EXTENSIBLE) then
      begin
        ZeroMemory(@Result^.Samples, SizeOf(TWaveFormatExtensibleSamples));
        Result^.dwChannelMask := 0;
        Result^.SubFormat := GUID_NULL;
      end; }
    end;
  end;

begin
  FMediaPropertyType := mtUnknown;
  FHasVideo := False;
  FHasAudio := False;
  FFileSize := 0;
  FStreamCount := 0;
  FStreamLength := 0;
  FStartPos := 0;
  FStartFrame := 0;
  FMediaDuration := 0;
  FFrameRate := 0;
  FFrameCount := 0;
  FFrameAspectRatioX := 0;
  FFrameAspectRatioY := 0;
  FFrameAspectRatio := 1.0;
  FDisplayAspectRatioX := 0;
  FDisplayAspectRatioY := 0;
  FDisplayAspectRatio := 1.0;
  FPixelAspectRatio := 1.0;
  FPosterFrame := -1;
  FPosterImage.FreeImage;
  FWaveformDuration := 0;
  FImportWaveCompleted := False;
  FImportWaveFailed := False;
//  if Assigned(FOriginImage) then FreeAndNil(FOriginImage);
  FFirstAvailableFrame := -1;
  if Assigned(FFirstAvailableImage) then FreeAndNil(FFirstAvailableImage);
  FLastAvailableFrame := -1;
  if Assigned(FLastAvailableImage) then FreeAndNil(FLastAvailableImage);

  if not FileExists(FFileName) then exit;

  try
    FFileStream := TFileStream.Create(FFileName, fmOpenRead or fmShareDenyNone);
    FFileSize := FFileStream.Size;
  except
    FFileSize := 0;
  end;

  try
    SaveGraphFile(FFilterGraph.FilterGraph, ExtractFilePath(Application.ExeName) + '00.grf');
    // Load Media File
    I := 0;
    HR := AddLavSplitterSource(FFilterGraph.FilterGraph, FFileName, LAVSplitter, StreamSelect, I);
    if Failed(HR) then exit;

    HR := CountFilterPins(LAVSplitter, SplitterInPinCount, SplitterOutPinCount);
    if Failed(HR) then exit;

    if (SplitterOutPinCount <= 0) then exit;

    HR := StreamSelect.Count(FStreamCount);
    if Failed(HR) then exit;

    if (FStreamCount <= 0) then exit;

    SaveGraphFile(FFilterGraph.FilterGraph, ExtractFilePath(Application.ExeName) + '01.grf');
    try
      PriorStmGroup := -1;
      while (I < FStreamCount) do
      begin
{        if (I > 0) and (I < SplitterOutPinCount) then
        begin
          HR := AddLavSplitterSource(FFilterGraph.FilterGraph, FFileName, LAVSplitter, StreamSelect, I);
          if Failed(HR) then exit;
        end;  }

        HR := StreamSelect.Info(I, StmPMT, StmFlags, StmLCID, StmGroup, StmName, StmObject, StmUnk);
        if Failed(HR) then break;

        HR := StreamSelect.Enable(I, AMSTREAMSELECTENABLE_ENABLE);
        if Failed(HR) then break;

        if (IsEqualGUID(StmPMT^.majortype, MEDIATYPE_Video)) then
        begin
          if (StmPMT <> nil) then
            CopyMemory(@FVideoMediaType, StmPMT, SizeOf(TAMMediaType))
          else FillChar(FVideoMediaType, SizeOf(TAMMediaType), #0);

          PBmi := GetbmiHeader(StmPMT^);
          if (PBmi <> nil) then
            CopyMemory(@FBitmapInfoHeader, PBmi, SizeOf(TBitmapInfoHeader))
          else FillChar(FBitmapInfoHeader, SizeOf(TBitmapInfoHeader), #0);

          with FBitmapInfoHeader do
          begin
            // Frame Aspect Ratio
            CalcAspectRatio(biWidth, biHeight, FFrameAspectRatioX, FFrameAspectRatioY, FFrameAspectRatio);
          end;

          // Display Aspect Ratio
          GetPictAspectRatio(StmPMT^, FDisplayAspectRatioX, FDisplayAspectRatioY, FDisplayAspectRatio);

          // Pixel Aspect Ratio (PAR)
          FPixelAspectRatio := FDisplayAspectRatio / FFrameAspectRatio;

          // Get frame rate
          FFrameRate := GetFrameRate(StmPMT^);

          if (PriorStmGroup <> StmGroup) then
          begin
            HR := FindPinOnFilter(LAVSplitter, PINDIR_OUTPUT, MEDIATYPE_Video, SplitterOutPin);
            if Failed(HR) then break;

            // Lav Video Decoder
            HR := CoCreateInstance(CLSID_LAVVideo, nil, CLSCTX_INPROC, IID_IBaseFilter, LAVVideo);
            if Failed(HR) then exit;

            HR := FFilterGraph.FilterGraph.AddFilter(LAVVideo, 'LAVVideo');
            if Failed(HR) then exit;

            HR := FindPinOnFilter(LAVVideo, PINDIR_INPUT, VideoInPin);
            if Failed(HR) then exit;

            HR := FFilterGraph.FilterGraph.Connect(SplitterOutPin, VideoInPin);
            if Failed(HR) then exit;

            HR := FindPinOnFilter(LAVVideo, PINDIR_OUTPUT, VideoOutPin);
            if Failed(HR) then exit;

            // Video Samplegrabber
            HR := FindPinOnFilter(FVideoSampleGrabber.Filter, PINDIR_INPUT, VideoGrabberInPin);
            if Failed(HR) then exit;

            HR := FFilterGraph.FilterGraph.Connect(VideoOutPin, VideoGrabberInPin);
            if Failed(HR) then exit;

            HR := FindPinOnFilter(FVideoSampleGrabber.Filter, PINDIR_OUTPUT, VideoGrabberOutPin);
            if Failed(HR) then exit;

            // Video Null Renderer
            HR := CoCreateInstance(CLSID_NullRenderer, nil, CLSCTX_INPROC, IID_IBaseFilter, VideoNullRenderer);
            if Failed(HR) then exit;

            HR := FFilterGraph.FilterGraph.AddFilter(VideoNullRenderer, 'VideoNullRenderer');
            if Failed(HR) then exit;

            HR := FindPinOnFilter(VideoNullRenderer, PINDIR_INPUT, VideoNullRendererInPin);
            if Failed(HR) then exit;

            HR := FFilterGraph.FilterGraph.Connect(VideoGrabberOutPin, VideoNullRendererInPin);
            if Failed(HR) then exit;
          end;

          FHasVideo := True;
    SaveGraphFile(FFilterGraph.FilterGraph, ExtractFilePath(Application.ExeName) + '02.grf');
        end
        else if (IsEqualGUID(StmPMT^.majortype, MEDIATYPE_Audio)) then
        begin
          if (PriorStmGroup <> StmGroup) then
          begin
            HR := FindPinOnFilter(LAVSplitter, PINDIR_OUTPUT, MEDIATYPE_Audio, SplitterOutPin);
            if Failed(HR) then break;

            if (IsEqualGUID(StmPMT^.subtype, MEDIASUBTYPE_WMAUDIO2)) then
            begin
              // WM Audio DMO
              HR := CoCreateInstance(CLSID_DMOWrapperFilter, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter, AudioDMOFilter);
              if (Succeeded(HR)) then
              begin
                // IDMOWrapperFilter 를 문의한다.
                HR := AudioDMOFilter.QueryInterface(IID_IDMOWrapperFilter, AudioDMOWrapper);
                if Failed(HR) then exit;

                if (Succeeded(HR)) then
                begin
                  // 필터를 초기화한다.
                  HR := AudioDMOWrapper.Init(CLSID_WMAudioDecoderDMO, CLSID_LegacyAmFilterCategory);
                  if Failed(HR) then exit;

                  AudioDMOWrapper := nil;

                  if (Succeeded(HR)) then
                  begin
                    // 그래프에 필터를 추가한다.
                    HR := FFilterGraph.FilterGraph.AddFilter(AudioDMOFilter, 'AudioDMOFilter');
                    if Failed(HR) then exit;

                    HR := FindPinOnFilter(AudioDMOFilter, PINDIR_INPUT, AudioInPin);
                    if Failed(HR) then exit;

                    HR := FindPinOnFilter(AudioDMOFilter, PINDIR_OUTPUT, AudioOutPin);
                    if Failed(HR) then exit;
                  end;
                end;
              end;
            end
            else
            begin
              // Lav Audio Decoder
              HR := CoCreateInstance(CLSID_LAVAudio, nil, CLSCTX_INPROC, IID_IBaseFilter, LAVAudio);
              if Failed(HR) then exit;

              HR := FFilterGraph.FilterGraph.AddFilter(LAVAudio, 'LAVAudio');
              if Failed(HR) then exit;

              HR := FindPinOnFilter(LAVAudio, PINDIR_INPUT, AudioInPin);
              if Failed(HR) then exit;

              HR := FindPinOnFilter(LAVAudio, PINDIR_OUTPUT, AudioOutPin);
              if Failed(HR) then exit;
            end;

            HR := FFilterGraph.FilterGraph.Connect(SplitterOutPin, AudioInPin);
            if Failed(HR) then exit;
          end;

          // First Wave Format
          if (not FHasAudio) then
          begin
            if (StmPMT <> nil) then
              CopyMemory(@FAudioMediaType, StmPMT, SizeOf(TAMMediaType))
            else FillChar(FAudioMediaType, SizeOf(TAMMediaType), #0);
          end;

          AudioOutPin.EnumMediaTypes(EnumMT);
          while (S_OK = EnumMT.Next(1, pmt, nil)) do
            if IsEqualGUID(pmt^.subtype, MEDIASUBTYPE_PCM) then
            begin
              PWfx := GetWaveFormatEx(pmt^);

              // First Wave Format
              if (not FHasAudio) then
              begin
                if (PWfx <> nil) then
                  CopyMemory(@FWaveFormatEx, PWfx, SizeOf(TWaveFormatExtensible))
                else FillChar(FWaveFormatEx, SizeOf(PWfx), #0);
              end
              else
              begin
                if (PWfx <> nil) then
                  FWaveFormatEx.Format.nChannels := FWaveFormatEx.Format.nChannels + PWfx^.Format.nChannels;
              end;

              break;
            end;

          FHasAudio := True;
    SaveGraphFile(FFilterGraph.FilterGraph, ExtractFilePath(Application.ExeName) + '03.grf');
        end;
        PriorStmGroup := StmGroup;

        Inc(I);
      end;
    finally
      LAVSplitter := nil;
      StreamSelect := nil;
    end;

    SaveGraphFile(FFilterGraph.FilterGraph, ExtractFilePath(Application.ExeName) + '04.grf');
    if (not FHasVideo) and (FHasAudio) then FFrameRate := 1;

    SaveGraphFile(FFilterGraph.FilterGraph, ExtractFilePath(Application.ExeName) + '05.grf');

    HR := FFilterGraph.QueryInterface(IID_IMediaFilter, MediaFilter);
    if Failed(HR) then exit;

    HR := MediaFilter.SetSyncSource(nil);
    if Failed(HR) then exit;

    // MediaSeeking
    HR := FFilterGraph.QueryInterface(IID_IMediaSeeking, FMediaSeeking);
    if Failed(HR) then exit;

    // Media Duration
    HR := FMediaSeeking.GetDuration(FMediaDuration);
    if Failed(HR) then exit;

    // Media Control
    HR := FFilterGraph.QueryInterface(IID_IMediaControl, FMediaControl);
    if Failed(HR) then exit;

    // Stream Length
    FStreamLength := FMediaDuration / UNITS;

    // Stream Count
    FFrameCount := SampleTimeToFrame(FStreamLength, FFrameRate);// Round(FStreamLength * FFrameRate);

    if (FHasVideo) and (FHasAudio) then FMediaPropertyType := mtVideoAndAudio
    else if (FHasVideo) and (FStreamLength > 0) then FMediaPropertyType := mtVideo
    else if (FHasVideo) and (FStreamLength = 0) then FMediaPropertyType := mtImage
    else if (FHasAudio) then FMediaPropertyType := mtAudio
    else if (FStreamLength = 0) then FMediaPropertyType := mtData;

    if (FHasAudio) then
    begin
      SetWaveFormatEx(FWaveFormatEx);
      if (FWaveformAutoCreate) then
      begin
        FWaveCreateThread := TWaveCreateThread.Create(Self);
        FWaveCreateThread.Resume;
      end
      else
      begin
        if (FileExists(FWaveformFileName)) then
          ImportWaveformData;
      end;
    end;

    if (FHasVideo) then
    begin
      FLastAvailableFrame := FFrameCount - 1;
      FLastAvailableImage := TBitmap.Create;

      for I := FFrameCount - 1 downto 0 do
      begin
        HR := FMediaControl.StopWhenReady;
        if (Failed(HR)) then exit;

        SeekPos := Trunc((I / FrameRate) * UNITS);
        HR := FMediaSeeking.SetPositions(SeekPos, AM_SEEKING_AbsolutePositioning, FMediaDuration, AM_SEEKING_AbsolutePositioning);
        if (Failed(HR)) then exit;

        HR := FMediaControl.GetState(INFINITE, State);
        if (Failed(HR)) then exit;

        if (FVideoSampleGrabber.GetBitmap(FLastAvailableImage, FBitmapInfoHeader.biWidth, FBitmapInfoHeader.biHeight)) then
        begin
          FLastAvailableFrame := I;

//          FStreamLength := SeekPos / UNITS;
//          FFrameCount := I + 1;
          break;
        end;
      end;

      FFirstAvailableImage := TBitmap.Create;

      for I := 0 to FFrameCount - 1 do
      begin
        HR := FMediaControl.StopWhenReady;
        if (Failed(HR)) then exit;

        SeekPos := Trunc((I / FrameRate) * UNITS);
        HR := FMediaSeeking.SetPositions(SeekPos, AM_SEEKING_AbsolutePositioning, FMediaDuration, AM_SEEKING_AbsolutePositioning);
        if (Failed(HR)) then exit;

        HR := FMediaControl.GetState(INFINITE, State);
        if (Failed(HR)) then exit;

        if (FVideoSampleGrabber.GetBitmap(FFirstAvailableImage, FBitmapInfoHeader.biWidth, FBitmapInfoHeader.biHeight)) then
        begin
          FFirstAvailableFrame := I;
          break;
        end;
      end;
    end;
  finally
    LAVSplitter := nil;
    LAVVideo := nil;
    LAVAudio := nil;
    VideoNullRenderer := nil;

    StreamSelect := nil;;

    SplitterOutPin := nil;
    VideoInPin := nil;
    VideoOutPin := nil;
    VideoGrabberInPin := nil;
    VideoGrabberOutPin := nil;
    VideoNullRendererInPin := nil;

    AudioDMOFilter  := nil;
    AudioDMOWrapper := nil;

    AudioInPin := nil;
    AudioOutPin := nil;

    MediaFilter := nil;
  end;





//  exit;
//
//  FFileStream := TFileStream.Create(FFileName, fmOpenRead or fmShareDenyNone);
//
//  // XDCAM MXF 인 경우 Start Position을 구함
//  FStartPos := 0;
//  if FCheckStart then
//  begin
//    HR := GetSonyXDCAMStartMediaTime(FFileName, FStartPos, FMediaDuration, FFrameRate);
//    if Succeeded(HR) then
//    begin
//      FStreamLength := FMediaDuration / UNITS;
//      FStartFrame := SampleTimeToFrame((FStartPos / UNITS), FFrameRate);
//      FFrameCount := Round(FStreamLength * FFrameRate);
//      FHasVideo := True;
//    end;
//  end
//  else FStartPos := 0;
//
//  if MediaDet <> nil then
//  begin
//    HR := MediaDet.put_Filename(FFileName);
//    if Succeeded(HR) then
//    begin
//      HR := MediaDet.get_OutputStreams(FStreamCount);
//      if Succeeded(HR) then
//      begin
//        for I := 0 to FStreamCount - 1 do
//        begin
//          HR := MediaDet.put_CurrentStream(I);
//          if Succeeded(HR) then
//          begin
//            HR := MediaDet.get_StreamType(StreamType);
//            if Succeeded(HR) then
//            begin
//              if IsEqualGUID(StreamType, MEDIATYPE_Video) then
//              begin
//                FHasVideo := True;
//
//                FillChar(MediaType, SizeOf(TAMMediaType), #0);
//                HR := MediaDet.get_StreamMediaType(MediaType);
//                if Succeeded(HR) then
//                begin
//                  pbFormat := GetbmiHeader(MediaType);
//                  if pbFormat <> nil then
//                    CopyMemory(@FBitmapInfoHeader, pbFormat, SizeOf(TBitmapInfoHeader))
//                  else FillChar(FBitmapInfoHeader, SizeOf(TBitmapInfoHeader), #0);
//                end;
//
//                HR := MediaDet.get_StreamLength(FStreamLength);
////                  if Failed(HR) then exit;
//
//                // 현재의 스트림의 frame rate를 얻어온다.
//                HR := MediaDet.get_FrameRate(FFrameRate);
////                  if Failed(HR) then exit;
//
//                if FFrameRate <= 0 then FFrameRate := 1//FrameRate29_97; // Default
//                else FFrameRate := Trunc(FFrameRate * 100) / 100;
//
//                // Asf/Wmv인 경우 초수로 제한
////                ShowMessage(GUIDToString(MediaType.subtype));
//                if IsEqualGUID(MediaType.subtype, MEDIASUBTYPE_Asf) or
//                   IsEqualGUID(MediaType.subtype, WMMEDIASUBTYPE_WMV1) or
//                   IsEqualGUID(MediaType.subtype, WMMEDIASUBTYPE_WMV2) or
//                   IsEqualGUID(MediaType.subtype, WMMEDIASUBTYPE_WMV3) or
//                   IsEqualGUID(MediaType.subtype, MEDIASUBTYPE_WVC1) then
//                  FStreamLength := Trunc(FStreamLength);// - (1 / FFrameRate);
//
//                if FCheckStart then
//                  FStartFrame := Round((FStartPos / UNITS) * FFrameRate)
//                else
//                  FStartFrame := 0;
//
//                FMediaDuration := Round(FStreamLength * UNITS);
//
//                FFrameCount := Round(FStreamLength * FFrameRate);// - FStartFrame;
////                FFrameCount := SampleTimeToFrame(FStreamLength, FFrameRate);
//              end
//              else if IsEqualGUID(StreamType, MEDIATYPE_Audio) then
//              begin
//                FHasAudio := True;
//
//                FillChar(MediaType, SizeOf(TAMMediaType), #0);
//                HR := MediaDet.get_StreamMediaType(MediaType);
//                if Succeeded(HR) then
//                begin
//                  pbFormat := GetWaveFormatEx(MediaType);
//                  if pbFormat <> nil then
//                    CopyMemory(@FWaveFormatEx, pbFormat, SizeOf(TWaveFormatEx))
//                  else FillChar(FWaveFormatEx, SizeOf(TWaveFormatEx), #0);
//                  SetWaveFormatEx(FWaveFormatEx);
//                end;
//
//                if not FHasVideo then
//                begin
//                  FFrameRate := 0;
//                  HR := MediaDet.get_StreamLength(FStreamLength);
//
//                  if (WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_AUDIO) or
//                     (WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_AUDIO9_PRO) or
//                     (WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_AUDIO9_LOSS) or
//                     (WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_GSM_AMR) or
//                     (WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_GSM_AMR_SID) then
//                    FStreamLength := Trunc(FStreamLength);
//
//                  FFrameCount := 0;
//                end;
//
//{                if FWaveFormatEx.wFormatTag <> WAVE_FORMAT_PCM then
//                begin
//                  FWaveformFileName := Format('%s_wtl', [FFileName]);
//                  TWaveCreateThread.Create(Self).Resume;
//                end
//                else
//                begin
//                  FWaveformFileName := FFileName;
//                  CopyMemory(@FWaveformFormat, @FWaveFormatEx, SizeOf(TWaveFormatEx));
//                  ImportWaveformData;
//                end; }
//                // WAVE 파일 검사
//                // RIFF 파일을 연다.
//                FIsWave := False;
//                try
//                  H := mmioOpen(PChar(FFileName), nil, MMIO_READ or MMIO_ALLOCBUF);
//                  if H <> 0 then
//                  try
//                    // RIFF 파일의 선두에서 seek한다.
//                    mmioSeek(H, 0, SEEK_SET);
//
//                    // 부모 정크를 찾기 위해서
//                    ParentChunk.fccType := mmioStringToFOURCC('WAVE', 0);
//                    // 현재 위치에서 하위 정크로 내려간다.
//                    MR := mmioDescend(H, @ParentChunk, nil, MMIO_FINDRIFF);
//                    if MR = MMSYSERR_NOERROR then FIsWave := True;
//                  finally
//                    mmioClose(H, 0);
//                  end;
//                finally
//{                  if Iswave then
//                  begin
//                    FWaveformFileName := FFileName;
//                    CopyMemory(@FWaveformFormat, @FWaveFormatEx, SizeOf(TWaveFormatEx));
//                    ImportWaveformData;
//                  end
//                  else }
//                  begin
//                    if FWaveformAutoCreate then
//                    begin
////                      FWaveformFileName := Format('%s.wfm1', [FFileName]);
//                      if FileExists(FWaveformFileName) then
//                        ImportWaveformData
//                      else
//                      begin
//                        FWaveCreateThread := TWaveCreateThread.Create(Self);
//                        FWaveCreateThread.Resume;
//                      end;
//                    end;
//                  end;
//                end;
//              end;
//            end;
//          end;
//        end;
//
//        if FHasVideo and FHasAudio then FMediaPropertyType := mtVideoAndAudio
//        else if FHasVideo and (FStreamLength > 0) then FMediaPropertyType := mtVideo
//        else if FHasVideo and (FStreamLength = 0) then FMediaPropertyType := mtImage
//        else if FHasAudio then FMediaPropertyType := mtAudio;
//
//        if (FMediaPropertyType in [mtVideoAndAudio, mtVideo]) then
//        begin
//          // Animation GIF 포맷일 경우 PixelAspectRatio = 1
//          F := TFileStream.Create(FFileName, fmOpenRead or fmShareDenyNone);
//          try
//            F.ReadBuffer(H, SizeOf(H));
//            if (H = GIFHeader) then FPixelAspectRatio := 1
//            else
//              with FBitmapInfoHeader do FPixelAspectRatio := GetPixelAspectRatio(biWidth, biHeight);
//          finally
//            F.Free;
//          end;
//        end
//        else if (FMediaPropertyType in [mtImage]) then FPixelAspectRatio := 1;
//      end;
//    end
//    else
//    begin
//      // Mediadet가 파일확장자 오류시 put_filename 오류 처리 및 이미지 처리
//      F := TFileStream.Create(FFileName, fmOpenRead or fmShareDenyNone);
//      try
//        try
//        F.ReadBuffer(H, SizeOf(H));
//        if (H = BMPHeader) or (H = JPGHeader) or (H = GIFHeader) then
//        begin
//          FHasVideo := True;
//
//          FMediaPropertyType := mtImage;
//          Bitmap := TBitmap.Create;
//          try
//            if (H = BMPHeader) then
//            begin
//              Bitmap.LoadFromFile(FFileName);
//
//              FOrgFileName := ChangeFileExt(FFileName, '.bmp');
//              Bitmap.SaveToFile(FOrgFileName);
//            end
//            else if (H = JPGHeader) then
//            begin
//              Jpeg := TJPEGImage.Create;
//              try
//                Jpeg.LoadFromFile(FFileName);
//
//                FOrgFileName := ChangeFileExt(FFileName, '.jpg');
//                Jpeg.SaveToFile(FOrgFileName);
//                Bitmap.Assign(Jpeg);
//              finally
//                Jpeg.Free;
//              end;
//            end
//            else if (H = GIFHeader) then
//            begin
//              GIF := TGIFImage.Create;
//              try
//                GIF.LoadFromFile(FFileName);
//
//                FOrgFileName := ChangeFileExt(FFileName, '.gif');
//                GIF.SaveToFile(FOrgFileName);
//                Bitmap.Assign(GIF);
//              finally
//                GIF.Free;
//              end;
//            end;
//
//            FillChar(FBitmapInfoHeader, SizeOf(TBitmapInfoHeader), #0);
//            with FBitmapInfoHeader do
//            begin
//              biWidth := Bitmap.Width;
//              biHeight := Bitmap.Height;
//              case Bitmap.PixelFormat of
//                pf1bit: biBitCount := 1;
//                pf4bit: biBitCount := 4;
//                pf8bit: biBitCount := 8;
//                pf15bit: biBitCount := 15;
//                pf16bit: biBitCount := 16;
//                pf24bit: biBitCount := 24;
//                pf32bit: biBitCount := 32;
//                else biBitCount := 0;
//              end;
//              biSizeImage := (biWidth * biHeight * biBitCount) div 8;
//            end;
//          finally
//            FOriginImage := TBitmap.Create;
//            FOriginImage.Assign(Bitmap);
//            Bitmap.Free;
//          end;
//
//          FStreamCount := 1;
//          FStreamLength := 0;
//          FFrameRate := 1;
//          FFrameCount := 1;
//          FPixelAspectRatio := 1;
//        end;
//        except
//        end;
//      finally
//        F.Free;
//      end;
//    end;
//  end;

{  if FTrack <> nil then
  begin
    FTrack.ImportMediaProperty;
  end;  }
end;

procedure TMediaProperty.SetThumbnails(AHeight, AFrameNumber: Integer; Value: TBitmap);
begin
  Thumbnails[AHeight, AFrameNumber].Assign(Value);
end;

procedure TMediaProperty.SetPixelAspectRatio(Value: Single);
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

procedure TMediaProperty.SetWaveformPath(Value: String);
begin
  if (FWaveformPath <> Value) then
  begin
    FWaveformPath := Value;
    FWaveformFileName := Format('%s%s%s.wfm1', [FWaveformPath, SysUtils.PathDelim, ExtractFileName(FOrgFileName)]);
  end;
end;

procedure TMediaProperty.SetWaveformFileName(Value: String);
begin
  if (FWaveformFileName <> Value) then
  begin
    FWaveformFileName := Value;
    ImportWaveformData;
  end;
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
  Pos: TReferenceTime;
  State: TFilterState;


  StreamTime: Double;
  BufferSize: Integer;
  Buffer: Pointer;
  BitmapHandle: HBITMAP;
  BMIHeader: PBITMAPINFOHEADER;
  BMPInfo: TBitmapInfo;
  Data: Pointer;
  HDCDest: HDC;
begin
  if (ABitmap = nil) then exit;
  if (FrameRate <= 0) then exit;

  if (FMediaControl = nil) then exit;
  if (FMediaSeeking = nil) then exit;

  if (FLastAvailableFrame >= 0) and (AFrameNumber > FLastAvailableFrame) and
     (FLastAvailableImage <> nil) then
  begin
    ABitmap.Width  := AWidth;
    ABitmap.Height := AHeight;
    ABitmap.Canvas.Brush.Color := clBlack;
    ABitmap.Canvas.FillRect(Rect(0, 0, AWidth, AHeight));

    ABitmap.Canvas.StretchDraw(Rect(0, 0, AWidth, AHeight), FLastAvailableImage);
  end
  else if (FFirstAvailableFrame >= 0) and (AFrameNumber <= FFirstAvailableFrame) and
          (FFirstAvailableImage <> nil) then
  begin
    ABitmap.Width  := AWidth;
    ABitmap.Height := AHeight;
    ABitmap.Canvas.Brush.Color := clBlack;
    ABitmap.Canvas.FillRect(Rect(0, 0, AWidth, AHeight));

    ABitmap.Canvas.StretchDraw(Rect(0, 0, AWidth, AHeight), FFirstAvailableImage);
  end
  else
  begin
    HR := FMediaControl.StopWhenReady;
    if (Failed(HR)) then exit;

    Pos := Trunc((AFrameNumber / FrameRate) * UNITS);
    HR := FMediaSeeking.SetPositions(Pos, AM_SEEKING_AbsolutePositioning, FMediaDuration, AM_SEEKING_AbsolutePositioning);
    if (Failed(HR)) then exit;

    HR := FMediaControl.GetState(INFINITE, State);
    if (Failed(HR)) then exit;

    FVideoSampleGrabber.GetBitmap(ABitmap, AWidth, AHeight);
  end;

  exit;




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
  Bitmap: TBitmap;

  StreamTime: Double;
begin
  Bitmap := TBitmap.Create;
  try
    GetBitmap(Bitmap, AFrameNumber, AWidth, AHeight);
    Bitmap.SaveToFile(AFileName);
  finally
    FreeAndNil(Bitmap);
  end;

  exit;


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
{    if Assigned(FOriginImage) then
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
    end; }

    FPosterFrame := APosterFrame;
    GetBitmap(FPosterImage, FPosterFrame, IW, IH);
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
    ReadSize := FWaveformStream.ReadData(@DataBuf, BytesPerSample);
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
  Result := FWaveformStream.WriteData(ADataBuf, ADataSize);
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
{        if Assigned(OriginImage) then
        begin
          Thumb.Bitmap.Width  := AWidth;
          Thumb.Bitmap.Height := AHeight;
          Thumb.Bitmap.Canvas.StretchDraw(Rect(0, 0, AWidth, AHeight), OriginImage);
        end
        else }GetBitmap(Thumb.Bitmap, AFrameNumber, AWidth, AHeight);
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
  FMediaProperty := AMediaProperty;
  if Assigned(AMediaProperty.FOnWaveformCreateStartEvent) then
    Synchronize(DoStartEvent);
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

begin
  DoControl;//Synchronize(DoControl);
  exit;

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

            FMediaProperty.FOnWaveformCreateProgressEvent(FMediaProperty, Percent);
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
            FMediaProperty.FOnWaveformCreateProgressEvent(FMediaProperty, Percent);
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
        FMediaProperty.FOnWaveformCreateProgressEvent(FMediaProperty, 100);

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

procedure TWaveCreateThread.SetProgress(APercent: Word);
begin
  FPercent := APercent;
  if Assigned(FMediaProperty.FOnWaveformCreateProgressEvent) then
    Synchronize(DoProgressEvent);
end;

procedure TWaveCreateThread.DoStartEvent;
begin
  FMediaProperty.FOnWaveformCreateStartEvent(FMediaProperty);
end;

procedure TWaveCreateThread.DoProgressEvent;
begin
  FMediaProperty.FOnWaveformCreateProgressEvent(FMediaProperty, FPercent);
end;

procedure TWaveCreateThread.DoCompletedEvent;
begin
  FMediaProperty.FOnWaveformCreateCompletedEvent(FMediaProperty);
end;

procedure TWaveCreateThread.DoControl;
var
  HR: HRESULT;

  AudioMultiplxer: IBaseFilter;

  FileSource: IBaseFilter;
  LAVSplitterSource: IBaseFilter;
  LAVAudio: IBaseFilter;
  VideoNullRenderer: IBaseFilter;

  StreamCount: Cardinal;
  StreamSelect: IAMStreamSelect;

  StmPMT: PAMMediaType;
  StmFlags: DWORD;
  StmLCID: LCID;
  StmGroup: DWORD;
  StmName: PWideChar;
  StmObject: IUnknown;
  StmUnk: IUnknown;

  SplitterOutPin: IPin;
  AudioInPin, AudioOutPin: IPin;
  AudioMultiplxerInPin, AudioMultiplxerOutPin: IPin;
  WaveDestInPin, WaveDestOutPin, FileWriterInPin: IPin;

  AudioDMOFilter: IBaseFilter;
  AudioDMOWrapper: IDMOWrapperFilter;

  EnumMT: IEnumMediaTypes;

  MediaFilter: IMediaFilter;





  DMOWrapper: IDMOWrapperFilter;

  I: Integer;
  StopPos, CurrentPos: Int64;
  Event: Longint;
  Param1, Param2: LONG_PTR;
  PinList: TPinList;
  SourceOutPin: IPin;
  Percent: Word;
  FrameNumber: Integer;
  A: TPinInfo;
  SourceFilter: IBaseFilter;
  Splitter: IBaseFilter;
  SplitterInPin: IPin;

  Enum: IEnumPins;
  pmt: PAMMediaType;
  Found: Cardinal;
  Pin: IPin;
  PinDir: TPinDirection;

//  VideoNullRenderer: IBaseFilter;
  TimecodeNullRenderer: IBaseFilter;
  WavformDest: IBaseFilter;

  FilterGraph2: IFilterGraph2;
  EnumPins: IEnumPins;
begin
  { Place thread code here }
  HR := NOERROR;
  try
    if FMediaProperty = nil then exit;
    if not FMediaProperty.HasAudio then exit;
    if FMediaProperty.StreamLength <= 0 then exit;

    FFilterGraph              := TWMFilterGraph.Create(nil);
//    FFilterGraph.Mode         := fgmNormal;
    FFilterGraph.Mode         := fgmCapture;
    FFilterGraph.GraphEdit    := True;

  //  FFileSourceAsync          := TWMFilter.Create(Application);
  //  FFileSourceAsync.Name := 'FFileSourceAsync';
  //  FACMWrapper               := TWMFilter.Create(Application);
    FWavformDest                  := TWMFilter.Create(nil);
  //  FWavformDest.Name := 'FWavformDest';
    FFileWriter               := TWMFilter.Create(nil);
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

{    if (FMediaProperty.WaveFormatEx.Format.wFormatTag = WAVE_FORMAT_ASF_AUDIO) or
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
{    end;  }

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
      HR := RenderStream(nil, nil, SourceFilter, FWavformDest.Filter, FFileWriter.Filter);
//      if Failed(HR) then exit;
    end;  }
//--- 2010.07.06


    // Load Media File
    // Audio Multiplexer
    HR := CoCreateInstance(CLSID_GSAudioMultiplexerFilter, nil, CLSCTX_INPROC, IID_IBaseFilter, AudioMultiplxer);
    if Failed(HR) then exit;

    HR := FFilterGraph.FilterGraph.AddFilter(AudioMultiplxer, 'AudioMultiplxer');
    if Failed(HR) then exit;

    I := 0;
    HR := AddLavSplitterSource(FFilterGraph.FilterGraph, FMediaProperty.FileName, LAVSplitterSource, StreamSelect, I);
    if Failed(HR) then exit;

    HR := StreamSelect.Count(StreamCount);
    if Failed(HR) then exit;

    if (StreamCount <= 0) then exit;

    while (I < StreamCount) do
    begin
      if (I > 0) then
      begin
        HR := AddLavSplitterSource(FFilterGraph.FilterGraph, FMediaProperty.FileName, LAVSplitterSource, StreamSelect, I);
        if Failed(HR) then exit;
      end;

      try
        HR := StreamSelect.Info(I, StmPMT, StmFlags, StmLCID, StmGroup, StmName, StmObject, StmUnk);
        if Failed(HR) then break;

        HR := StreamSelect.Enable(I, AMSTREAMSELECTENABLE_ENABLE);
        if Failed(HR) then break;

        if (IsEqualGUID(StmPMT^.majortype, MEDIATYPE_Audio)) then
        begin
          try
            HR := FindPinOnFilter(LAVSplitterSource, PINDIR_OUTPUT, MEDIATYPE_Audio, SplitterOutPin);
            if Failed(HR) then break;

            if (IsEqualGUID(StmPMT^.subtype, MEDIASUBTYPE_WMAUDIO2)) then
            begin
              // WM Audio DMO
              HR := CoCreateInstance(CLSID_DMOWrapperFilter, nil, CLSCTX_INPROC_SERVER, IID_IBaseFilter, AudioDMOFilter);
              if (Succeeded(HR)) then
              begin
                // IDMOWrapperFilter 를 문의한다.
                HR := AudioDMOFilter.QueryInterface(IID_IDMOWrapperFilter, AudioDMOWrapper);
                if Failed(HR) then exit;

                if (Succeeded(HR)) then
                begin
                  // 필터를 초기화한다.
                  HR := AudioDMOWrapper.Init(CLSID_WMAudioDecoderDMO, CLSID_LegacyAmFilterCategory);
                  if Failed(HR) then exit;

                  AudioDMOWrapper := nil;

                  if (Succeeded(HR)) then
                  begin
                    // 그래프에 필터를 추가한다.
                    HR := FFilterGraph.FilterGraph.AddFilter(AudioDMOFilter, 'AudioDMOFilter');
                    if Failed(HR) then exit;

                    HR := FindPinOnFilter(AudioDMOFilter, PINDIR_INPUT, AudioInPin);
                    if Failed(HR) then exit;

                    HR := FindPinOnFilter(AudioDMOFilter, PINDIR_OUTPUT, AudioOutPin);
                    if Failed(HR) then exit;
                  end;
                end;
              end;
            end
            else
            begin
              // LAV Audio
              HR := CoCreateInstance(CLSID_LAVAudio, nil, CLSCTX_INPROC, IID_IBaseFilter, LAVAudio);
              if Failed(HR) then exit;

              HR := FFilterGraph.FilterGraph.AddFilter(LAVAudio, PWideChar(Format('LAVAudio %d', [I])));
              if Failed(HR) then exit;

              HR := FindPinOnFilter(LAVAudio, PINDIR_INPUT, AudioInPin);
              if Failed(HR) then break;

              HR := FindPinOnFilter(LAVAudio, PINDIR_OUTPUT, AudioOutPin);
              if Failed(HR) then break;
            end;

            HR := FFilterGraph.FilterGraph.Connect(SplitterOutPin, AudioInPin);
            if Failed(HR) then break;

            AudioOutPin.EnumMediaTypes(EnumMT);
            while (S_OK = EnumMT.Next(1, pmt, nil)) do
              if IsEqualGUID(pmt^.subtype, MEDIASUBTYPE_PCM) then
              begin
                HR := FindPinOnFilter(AudioMultiplxer, PINDIR_INPUT, AudioMultiplxerInPin);
                if Failed(HR) then break;

                HR := FFilterGraph.FilterGraph.ConnectDirect(AudioOutPin, AudioMultiplxerInPin, pmt);
                if Failed(HR) then break;

                break;
              end;
          finally
            SplitterOutPin := nil;
            AudioInPin := nil;
            AudioOutPin := nil;
            AudioMultiplxerInPin := nil;
          end;
        end
        else
        begin
          HR := FFilterGraph.FilterGraph.RemoveFilter(LAVSplitterSource);
          if Failed(HR) then break;

          HR := FFilterGraph.FilterGraph.FindFilterByName(PWideChar(Format('FileSourceAsync %d', [I])), FileSource);
          if Failed(HR) then break;

          HR := FFilterGraph.FilterGraph.RemoveFilter(FileSource);
          if Failed(HR) then break;
        end;
      finally
        LAVSplitterSource := nil;
        StreamSelect := nil;
      end;
      Inc(I);
    end;

    // Audio Multiplexer Out pin
    HR := FindPinOnFilter(AudioMultiplxer, PINDIR_OUTPUT, AudioMultiplxerOutPin);
    if Failed(HR) then exit;

    HR := FindPinOnFilter(FWavformDest.Filter, PINDIR_INPUT, WaveDestInPin);
    if Failed(HR) then exit;

    HR := FFilterGraph.FilterGraph.Connect(AudioMultiplxerOutPin, WaveDestInPin);
    if Failed(HR) then exit;

    HR := FindPinOnFilter(FWavformDest.Filter, PINDIR_OUTPUT, WaveDestOutPin);
    if Failed(HR) then exit;

    HR := FindPinOnFilter(FFileWriter.Filter, PINDIR_INPUT, FileWriterInPin);
    if Failed(HR) then exit;

    HR := FFilterGraph.FilterGraph.Connect(WaveDestOutPin, FileWriterInPin);
    if Failed(HR) then exit;

    SaveGraphFile(FFilterGraph.FilterGraph, 'C:\A4.grf');

{    HR := FFilterGraph.FilterGraph.AddSourceFilter(StringToOleStr(FMediaProperty.FileName), nil, SourceFilter);
    if Failed(HR) then exit;

    HR := FindPinOnFilter(SourceFilter, PINDIR_OUTPUT, MEDIATYPE_Audio, AudioOutPin);
    if Failed(HR) then
    begin
      HR := FindPinOnFilter(SourceFilter, PINDIR_OUTPUT, SourceOutPin);
      if Failed(HR) then exit;

      // Wave File
      if FMediaProperty.FIsWave then
      begin
        HR := CoCreateInstance(CLSID_WavParser, nil, CLSCTX_INPROC, IID_IBaseFilter, Splitter);
        if Failed(HR) then exit;
      end
      else
      begin
        SourceOutPin.EnumMediaTypes(EnumMT);
        while (S_OK = EnumMT.Next(1, pmt, nil)) do
        begin
          // Sony XDCAM MXF
          if IsEqualGUID(pmt^.subtype, MEDIASUBTYPE_SonyMXF) then
          begin
            HR := CoCreateInstance(CLSID_SonyMXFSplitter, nil, CLSCTX_INPROC, IID_IBaseFilter, Splitter);
            if Failed(HR) then exit;

            break;
          end;
        end;
      end;

      if Assigned(Splitter) then
      begin
        HR := FFilterGraph.FilterGraph.AddFilter(Splitter, 'Splitter');
        if Failed(HR) then exit;

        HR := FindPinOnFilter(Splitter, PINDIR_INPUT, SplitterInPin);
        if Failed(HR) then exit;

        HR := FFilterGraph.FilterGraph.Connect(SourceOutPin, SplitterInPin);
        if Failed(HR) then exit;

        HR := FindPinOnFilter(Splitter, PINDIR_OUTPUT, MEDIATYPE_Audio, AudioOutPin);
        if Failed(HR) then exit;
      end
      else
        with FFilterGraph as ICaptureGraphBuilder2 do
        begin
          HR := RenderStream(nil, nil, SourceFilter, FWavformDest.Filter, FFileWriter.Filter);
          if Failed(HR) then exit;
        end;
    end;

    if Assigned(AudioOutPin) then
    begin
      HR := FindPinOnFilter(FWavformDest.Filter, PINDIR_INPUT, WaveDestInPin);
      if Failed(HR) then exit;

      HR := FFilterGraph.FilterGraph.Connect(AudioOutPin, WaveDestInPin);
      if Failed(HR) then exit;

      HR := FindPinOnFilter(FWavformDest.Filter, PINDIR_OUTPUT, WaveDestOutPin);
      if Failed(HR) then exit;

      HR := FindPinOnFilter(FFileWriter.Filter, PINDIR_INPUT, FileWriterInPin);
      if Failed(HR) then exit;

      HR := FFilterGraph.FilterGraph.Connect(WaveDestOutPin, FileWriterInPin);
      if Failed(HR) then exit;
    end;  }


//  WaveDestInPin, WaveDestOutPin, FileWriterInPin: IPin;

//    HR := FFilterGraph.FilterGraph.Render(AudioOutPin);
//    if Failed(HR) then exit;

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

    HR := FFilterGraph.QueryInterface(IID_IMediaFilter, MediaFilter);
    if Failed(HR) then exit;

    HR := MediaFilter.SetSyncSource(nil);
    if Failed(HR) then exit;

    HR := FFilterGraph.QueryInterface(IMediaSeeking, FMediaSeeking);
    if Failed(HR) then exit;

    HR := FFilterGraph.QueryInterface(IMediaEvent, FMediaEvent);
    if Failed(HR) then exit;

    HR := E_FAIL;

    if Assigned(FMediaProperty.FOnWaveformCreateProgressEvent) then
      with FMediaProperty.WaveformFormat.Format do
        StopPos := Trunc(((wBitsPerSample * nChannels * nSamplesPerSec) / 8) * FMediaProperty.StreamLength);// + 44; // Wave header size added

    FFilterGraph.Play;
    try
      while not Terminated do
      begin
//            DoStatus;
//        FMediaProperty.ImportWaveformData;
        if Succeeded(FMediaEvent.GetEvent(Event, Param1, Param2, 1000)) then// WaitForCompletion(1000, Event)) then
        begin
          FMediaEvent.FreeEventParams(Event, Param1, Param2);

          if Event in [EC_COMPLETE, 0] then
          begin
            if GetFileSize(FMediaProperty.WaveformFileName) <= 0 then break;
            HR := S_OK;
            break;
          end
          else if Event in [EC_ERRORABORT, EC_USERABORT] then break;
        end;

        if Assigned(FMediaProperty.FOnWaveformCreateProgressEvent) then
        begin
{          try
            Percent := 0;
            if Succeeded(FMediaSeeking.GetPositions(CurrentPos, StopPos)) then
            begin
              Percent := Round((CurrentPos / StopPos) * 100);
              FrameNumber := SampleTimeToFrame(RefTimeToSampleTime(CurrentPos), FMediaProperty.FrameRate);
            end;
          except
            Percent := 0;
            FrameNumber := 0;
          end;

          SetProgress(Percent);  }

          CurrentPos := GetFileSize(FMediaProperty.WaveformFileName);
          Percent := Round((CurrentPos / StopPos) * 100);
          FrameNumber := SampleTimeToFrame(FMediaProperty.FWaveformDuration, FMediaProperty.FrameRate);
          SetProgress(Percent);
        end;
      end;
    finally
      FFilterGraph.Stop;
    end;
  finally
    FMediaEvent := nil;
    FMediaSeeking := nil;

    SplitterOutPin := nil;
    AudioMultiplxerInPin := nil;
    AudioMultiplxerOutPin := nil;
    WaveDestInPin := nil;
    WaveDestOutPin := nil;
    FileWriterInPin := nil;

    MediaFilter := nil;

    AudioDMOFilter  := nil;
    AudioDMOWrapper := nil;

{    SourceOutPin := nil;
    SourceFilter := nil;
    Splitter := nil;
    SplitterInPin := nil;

//    FCurPosSeeking := nil;
//    FDurationSeeking := nil;  }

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

      SetProgress(100);

      if Assigned(FMediaProperty.FOnWaveformCreateCompletedEvent) then
        Synchronize(DoCompletedEvent);// FMediaProperty.FOnWaveformCreateCompletedEvent(FMediaProperty);
    end;

    if (FFileWriter <> nil) then
    begin
      FFileWriter.FilterGraph := nil;
//      FFileWriter := nil;
      FFileWriter.Free;
    end;

    if (FWavformDest <> nil) then
    begin
      FWavformDest.FilterGraph := nil;
//      FWavformDest := nil;
      FWavformDest.Free;
    end;
  //  FFileSourceAsync.FilterGraph  := nil;

    FACMWrapper := nil;
  //  FFileSourceAsync.Free;

    if (FFilterGraph <> nil) then
    begin
      FFilterGraph.Stop;
      FFilterGraph.Active := False;
      FFilterGraph.ClearGraph;

//      FFilterGraph := nil;  // 이 문장이 없으면 System error 1400 에러 남
      FFilterGraph.Free;
    end;
  end;
end;

{ TTransition }

constructor TTransition.Create(ATransitionType: TTransitionType; ATrack: TTrack; ACaption: String; ADuration: Integer);
begin
  inherited Create;
  FTransitionType := ATransitionType;
  FTrack := ATrack;
  FCaption := ACaption;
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
      if FTrack.TimeLine.CompositionBarProperty.MinHeight < FTrack.TimeLine.CompositionBarProperty.CaptionHeight then
        Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.MinHeight
      else Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.CaptionHeight;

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
      if FTrack.TimeLine.CompositionBarProperty.MinHeight < FTrack.TimeLine.CompositionBarProperty.CaptionHeight then
        Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.MinHeight
      else Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.CaptionHeight;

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
      if FTrack.TimeLine.CompositionBarProperty.MinHeight < FTrack.TimeLine.CompositionBarProperty.CaptionHeight then
        Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.MinHeight
      else Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.CaptionHeight;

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
      if FTrack.TimeLine.CompositionBarProperty.MinHeight < FTrack.TimeLine.CompositionBarProperty.CaptionHeight then
        Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.MinHeight
      else Result.Bottom := Result.Top + FTrack.TimeLine.CompositionBarProperty.CaptionHeight;

//  if Result.Left = Result.Right then Result.Right := Result.Right + 1;
end;

procedure TTransition.SetCaption(Value: String);
begin
  if (FCaption <> Value) then
  begin
    FCaption := Value;

    FTrack.Changed(False);
{    FTrack.TimeLine.VideoGroup.Repaint;
    FTrack.TimeLine.AudioGroup.Repaint;
    FTrack.TimeLine.TimeZone.Repaint;  }
  end;
end;

procedure TTransition.SetDuration(Value: Integer);
begin
  if (FDuration <> Value) then
  begin
    FDuration := Value;
    FDragDuration := FDuration;

    FTrack.Changed(False);
{    FTrack.TimeLine.VideoGroup.Repaint;
    FTrack.TimeLine.AudioGroup.Repaint;
    FTrack.TimeLine.TimeZone.Repaint; }
  end;
end;

procedure TTransition.SetSelected(const Value: Boolean);
begin
  if (FSelected <> Value) then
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
  FTrackType := ttNone;
  CoCreateGUID(FTrackGUID);

//  FMediaProperty := TMediaProperty.Create;

  FCaption        := '';

  FColor                := $00CC9A72;
  FColorCaption         := $00CC9A72;
  FColorFont            := clBlack;

  FColorSelected        := $00D1D1D1;
  FColorSelectedCaption := $00D1D1D1;
  FColorSelectedFont    := clBlack;

  FFont := TFont.Create;
  FFont.Assign(TimeLine.Font);
  FFont.OnChange := FontChanged;

  FAudioChannelStereo := TimeLine.AudioGroupProperty.DefaultChannelStereo;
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

  FData := nil;

//  FThumbnailThread := TThumbnailThread.Create(Self);
//  FThumbnailThread.Resume;
end;

destructor TTrack.Destroy;
begin
  with TimeLine do
  begin
    if {not FSelected and }(FSelectedTrackList.IndexOf(Self) >= 0) then
      FSelectedTrackList.Remove(Self);
    FSelectedTrackList.Sort(@SelectedTrackListSortProc);
  end;

//  FThumbnailThread.Terminate;
  DeleteTransition(trHead);
  DeleteTransition(trTail);
//  FMediaProperty.Free;

  FreeAndNil(FFont);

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

      FCaption    := TTrack(Source).Caption;

      FColor                := TTrack(Source).Color;
      FColorCaption         := TTrack(Source).ColorCaption;
      FColorFont            := TTrack(Source).ColorFont;

      FColorSelected        := TTrack(Source).ColorSelected;
      FColorSelectedCaption := TTrack(Source).ColorSelectedCaption;
      FColorSelectedFont    := TTrack(Source).ColorSelectedFont;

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

      FDragSourceComp  := TTrack(Source).DragSourceComp;
      FDragTargetComp  := TTrack(Source).DragTargetComp;
      FDragTargetIndex := TTrack(Source).DragTargetIndex;

      FDragInPoint  := TTrack(Source).DragInPoint;
      FDragOutPoint := TTrack(Source).DragOutPoint;

      if TTrack(Source).TransitionHead <> nil then
        AddTransition(TTrack(Source).TransitionHead.TransitionType, TTrack(Source).TransitionHead.Caption, TTrack(Source).TransitionHead.Duration);

      if TTrack(Source).TransitionTail <> nil then
        AddTransition(TTrack(Source).TransitionTail.TransitionType, TTrack(Source).TransitionTail.Caption, TTrack(Source).TransitionTail.Duration);

      FLinkedTrackGUID := TTrack(Source).LinkedTrackGUID;
      FLinkedTrack := TTrack(Source).LinkedTrack;

      Selected  := TTrack(Source).Selected;

      FData := TTrack(Source).Data;
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

procedure TTrack.AddTransition(ATransitionType: TTransitionType; ACaption: String; ADuration: Integer);
var
  T: TTransition;
begin
  case ATransitionType of
    trHead:
      if FTransitionHead = nil then
        FTransitionHead := TTransition.Create(ATransitionType, Self, ACaption, ADuration)
      else
      begin
        FTransitionHead.Caption  := ACaption;
        FTransitionHead.Duration := ADuration;
      end;
    trTail:
      if FTransitionTail = nil then
        FTransitionTail := TTransition.Create(ATransitionType, Self, ACaption, ADuration)
      else
      begin
        FTransitionHead.Caption  := ACaption;
        FTransitionHead.Duration := ADuration;
      end
    else exit;
  end;
  Changed(False);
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
    if Result.Bottom < GroupRect.Top then Result.Bottom := GroupRect.Top - 1;

    if Result.Top > GroupRect.Bottom + 1 then Result.Top := GroupRect.Bottom + 1;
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
        Comp := VideoCompositions[VideoGroupProperty.Count - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Top - (DragTargetIndex - VideoGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (DragTargetIndex - VideoGroupProperty.Count + 1);
        Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
      end
      else if TrackType = ttAudio then
      begin
        Comp := AudioCompositions[AudioGroupProperty.Count - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Bottom + (DragTargetIndex - AudioGroupProperty.Count) * CompositionBarProperty.CaptionHeight - (DragTargetIndex - AudioGroupProperty.Count) - 1;
        Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
      end
      else if TrackType = ttData then
      begin
        Comp := DataCompositions[DataGroupProperty.Count - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Top - (DragTargetIndex - DataGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (DragTargetIndex - DataGroupProperty.Count + 1);
        Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
      end;

      GroupRect := Comp.Group.DisplayRect;
      if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top - 1;
      if Result.Bottom < GroupRect.Top then Result.Bottom := GroupRect.Top - 1;

      if Result.Top > GroupRect.Bottom + 1 then Result.Top := GroupRect.Bottom + 1;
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
          Comp := VideoCompositions[VideoGroupProperty.Count - 1];
          Result := Comp.DisplayRect;

          Result.Top    := Result.Top - (DragTargetIndex - VideoGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (DragTargetIndex - VideoGroupProperty.Count + 1);
          Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
        end
        else if TrackType = ttAudio then
        begin
          Comp := AudioCompositions[AudioGroupProperty.Count - 1];
          Result := Comp.DisplayRect;

          Result.Top    := Result.Bottom + (DragTargetIndex - AudioGroupProperty.Count) * CompositionBarProperty.CaptionHeight - (DragTargetIndex - AudioGroupProperty.Count) - 1;
          Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
        end
        else if TrackType = ttData then
        begin
          Comp := DataCompositions[DataGroupProperty.Count - 1];
          Result := Comp.DisplayRect;

          Result.Top    := Result.Top - (DragTargetIndex - DataGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (DragTargetIndex - DataGroupProperty.Count + 1);
          Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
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
        Comp := VideoCompositions[VideoGroupProperty.Count - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Top - (DragTargetIndex - VideoGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (DragTargetIndex - VideoGroupProperty.Count + 1);
        Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
      end
      else if TrackType = ttAudio then
      begin
        Comp := AudioCompositions[AudioGroupProperty.Count - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Bottom + (DragTargetIndex - AudioGroupProperty.Count) * CompositionBarProperty.CaptionHeight - (DragTargetIndex - AudioGroupProperty.Count) - 1;
        Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
      end
      else if TrackType = ttVideo then
      begin
        Comp := DataCompositions[DataGroupProperty.Count - 1];
        Result := Comp.DisplayRect;

        Result.Top    := Result.Top - (DragTargetIndex - DataGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (DragTargetIndex - DataGroupProperty.Count + 1);
        Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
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
          Comp := VideoCompositions[VideoGroupProperty.Count - 1];
          Result := Comp.DisplayRect;// ClientRect;

          Result.Top    := Result.Top - (DragTargetIndex - VideoGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (DragTargetIndex - VideoGroupProperty.Count + 1);
          Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
        end
        else if TrackType = ttAudio then
        begin
          Comp := AudioCompositions[AudioGroupProperty.Count - 1];
          Result := Comp.DisplayRect;//ClientRect;

          Result.Top    := Result.Bottom + (DragTargetIndex - AudioGroupProperty.Count) * CompositionBarProperty.CaptionHeight - (DragTargetIndex - AudioGroupProperty.Count) - 1;
          Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
        end
        else if TrackType = ttData then
        begin
          Comp := DataCompositions[DataGroupProperty.Count - 1];
          Result := Comp.DisplayRect;// ClientRect;

          Result.Top    := Result.Top - (DragTargetIndex - DataGroupProperty.Count + 1) * CompositionBarProperty.CaptionHeight + (DragTargetIndex - DataGroupProperty.Count + 1);
          Result.Bottom := Result.Top + CompositionBarProperty.CaptionHeight;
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

procedure TTrack.SetTrackType(const Value: TTrackType);
var
  TrackProperty: TTrackProperty;
begin
  if (FTrackType <> Value) then
  begin
    FTrackType := Value;
    case FTrackType of
      ttVideo: TrackProperty := TimeLine.VideoTrackProperty;
      ttAudio: TrackProperty := TimeLine.AudioTrackProperty;
      ttData: TrackProperty := TimeLine.DataTrackProperty;
      else
        TrackProperty := nil;
    end;

    if (TrackProperty <> nil) then
    begin
      FFont.Assign(TrackProperty.Font);

      FColor                := TrackProperty.Color;
      FColorCaption         := TrackProperty.ColorCaption;
      FColorFont            := TrackProperty.ColorFont;

      FColorSelected        := TrackProperty.ColorSelected;
      FColorSelectedCaption := TrackProperty.ColorSelectedCaption;
      FColorSelectedFont    := TrackProperty.ColorSelectedFont;
    end;

    Changed(False);
  end;
end;

procedure TTrack.SetCaption(const Value: String);
begin
  if (FCaption <> Value) then
  begin
    FCaption := Value;
    Changed(False);
  end;
end;

procedure TTrack.SetColors(Index: Integer; Value: TColor);
var
  CompareColor: TColor;
begin
  case Index of
    0: CompareColor := FColor;
    1: CompareColor := FColorCaption;
    2: CompareColor := FColorFont;
    3: CompareColor := FColorSelected;
    4: CompareColor := FColorSelectedCaption;
    5: CompareColor := FColorSelectedFont;
  end;

  if (CompareColor <> Value) then
  begin
    case Index of
      0: FColor := Value;
      1: FColorCaption := Value;
      2: FColorFont := Value;
      3: FColorSelected := Value;
      4: FColorSelectedCaption := Value;
      5: FColorSelectedFont := Value;
    end;

    Changed(False);
  end;
end;

procedure TTrack.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
  Changed(False);
end;

procedure TTrack.SetMediaProperty(Value: TMediaProperty);
begin
//  FMediaProperty.Assign(Value);
  if FMediaProperty <> Value then
  begin
    FMediaProperty := Value;
    FCaption := ExtractFileName(FMediaProperty.FileName);

    ImportMediaProperty;
    Changed(False);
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
    end
    else FDuration := FOutPoint - FInPoint;

    Changed(False);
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
    end
    else FDuration := FOutPoint - FInPoint;

    Changed(False);
  end;
end;

procedure TTrack.SetDuration(const Value: Integer);
begin
  if FDuration <> Value then
  begin
    FDuration := Value;
    FOutPoint := FInPoint + FDuration;
    FDragOutPoint := FOutPoint;
    Changed(False);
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

procedure TTrack.FontChanged(Sender: TObject);
begin
  Changed(False);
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
      FOrgDuration  := SampleTimeToFrame(StreamLength, TimeLine.TimeZoneProperty.FrameRate) - 1;
//      FOrgDuration  := Round(StreamLength * TimeLine.TimeZoneProperty.FrameRate) - StartFrame;
//      FOrgDuration  := SampleTimeToFrame(StreamLength, TimeLine.TimeZoneProperty.FrameRate) - StartFrame;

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

procedure TTracks.BeginUpdate;
begin
  inherited;
end;

procedure TTracks.EndUpdate;
begin
  inherited;
  if (UpdateCount = 0) then Sort;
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
    else if Composition is TAudioComposition then Result.TrackType := ttAudio
    else if Composition is TDataComposition then Result.TrackType := ttData;
  end
  else Result.DragTargetIndex  := -1;
  Changed;

  if (UpdateCount = 0) then Sort;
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
    else if Composition is TAudioComposition then Result.TrackType := ttAudio
    else if Composition is TDataComposition then Result.TrackType := ttData;
  end
  else Result.DragTargetIndex  := -1;

  Result.MediaProperty := AMediaProperty;
  Changed;

  if (UpdateCount = 0) then Sort;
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
    else if Composition is TAudioComposition then Result.TrackType := ttAudio
    else if Composition is TDataComposition then Result.TrackType := ttData;
  end
  else
  begin
    if ATrackType = ttVideo then Result.DragTargetIndex := TimeLine.VideoGroupProperty.Count
    else if ATrackType = ttAudio then Result.DragTargetIndex := TimeLine.AudioGroupProperty.Count
    else if ATrackType = ttData then Result.DragTargetIndex := TimeLine.DataGroupProperty.Count
    else Result.DragTargetIndex  := -1;
    Result.TrackType := ATrackType;
  end;

  Result.MediaProperty := AMediaProperty;
  Changed;

  if (UpdateCount = 0) then Sort;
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
    Result.DragTargetIndex := TimeLine.AudioGroupProperty.Count;
  end;

  Result.MediaProperty := AMediaProperty;
  Changed;

  if (UpdateCount = 0) then Sort;
end;

function TTracks.GetTrackByData(AData: Pointer): TTrack;
var
  I: Integer;
begin
  Result := nil;

  for I := 0 to Count - 1 do
  begin
    if (Items[I].Data = AData) then
    begin
      Result := Items[I];
      break;
    end;
  end;

{  // This cast allows us to get at the private elements in the base class
  ItemList := TTrackShadowedCollection(Self).FItems;
  for I := 0 to ItemList.Count - 1 do
  begin
    if (TTrack(ItemList[I]).Data = AData) then
    begin
      Result := TTrack(ItemList[I]);
      break;
    end;
  end; }
end;

{procedure TTracks.Clear;
var
  ItemList: TList<TCollectionItem>;
  T: TTrack;
begin
  // This cast allows us to get at the private elements in the base class
  ItemList := TTrackShadowedCollection(Self).FItems;

  if ItemList.Count > 0 then
  begin
    BeginUpdate;
    try
      while ItemList.Count > 0 do
      begin
        T := TTrack(ItemList[ItemList.Count - 1]);
        FreeAndNil(T);
      end;
    finally
      EndUpdate;
    end;
  end;

  inherited Clear;
end; }

procedure TTracks.Delete(Index: Integer);
var
  ItemList: TList<TCollectionItem>;
begin
{  // This cast allows us to get at the private elements in the base class
  ItemList := TTrackShadowedCollection(Self).FItems;

  if (Index >= 0) and (Index < ItemList.Count) then
  begin
    TTrack(ItemList[Index]).Free;
  end;

  inherited Delete(Index); }

  with TimeLine do
    if FSelectedTrackList.IndexOf(Items[Index]) >= 0 then
      FSelectedTrackList.Remove(Items[Index]);

  inherited Delete(Index);

  Changed;
end;

procedure TTracks.Sort;
begin
  if (Count > 1) then QuickSort(0, pred(Count));
end;

function TTracks.GetItem(Index: Integer): TTrack;
begin
  Result := TTrack(inherited GetItem(Index));
end;

procedure TTracks.SetItem(Index: Integer; Value: TTrack);
begin
  inherited SetItem(Index, Value);
end;

function TTracks.GetOwner: TPersistent;
begin
  Result := FComposition;
end;

procedure TTracks.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
//  if Item <> nil then
  if (Composition <> nil) and (UpdateCount = 0) then
  begin
    with Composition do
    begin
      if TimeLine.DragSelecting then TimeLine.DrawDragSelectRect;

      if (TimeLine.FDragTracking) then
      begin
        TimeLine.DrawRailPrev;
  //      if TimeLine.FDragStart then
        begin
          TimeLine.FDragImage.HideDragImage;
        end;
      end;

      Composition.DrawCanvasBitmap;

//  if (UpdateCount = 0) then
      Composition.Repaint;

      if (TimeLine.FDragTracking) then
      begin
  //      if TimeLine.FDragStart then
        begin
          TimeLine.FDragImage.ShowDragImage;
  //        TimeLine.FDragStart := False;
        end;
        TimeLine.DrawRailNext;
      end;

      if not TimeLine.DragSelecting and (Item <> nil) and (TTrack(Item).TrackType = ttVideo) then
      begin
        TimeLine.TimeZone.Repaint;
      end;

      if TimeLine.DragSelecting then TimeLine.DrawDragSelectRect;
    end;
  end;


  if (UpdateCount = 0) then Sort;
  exit;

  if Composition <> nil then
    with Composition.TimeLine do
      if DragSelecting then Refresh
      else Invalidate;
end;

function TTracks.Compare(Item1, Item2: TTrack): Integer;
begin
(*
Descendant classes would override this method and cast Item1
and Item2 to the
decendant class's collection item type perform the field
comparisions
*)
  if Item1.InPoint > Item2.InPoint then Result := 1
  else if Item1.InPoint < Item2.InPoint then Result := -1
  else if Item1.OutPoint > Item2.OutPoint then Result := 1
  else if Item1.OutPoint < Item2.OutPoint then Result := -1
  else Result := 0;
end;

procedure TTracks.QuickSort(L, R: Integer);
var
  I, J, P: Integer;
  Save: TCollectionItem;
  SortList: TList<TCollectionItem>;
begin
  // This cast allows us to get at the private elements in the base class
  SortList := TTrackShadowedCollection(Self).FItems;
  repeat
    I := L;
    J := R;
    P := (L + R) shr 1;
    repeat
      while Compare(Items[I], Items[P]) < 0 do
        Inc(I);
      while Compare(Items[J], Items[P]) > 0 do
        Dec(J);
      if I <= J then
      begin
        Save             := SortList.List[I];
        SortList.List[I] := SortList.List[J];
        SortList.List[J] := Save;
        if P = I then
          P := J
        else if P = J then
          P := I;
        Inc(I);
        Dec(J);
      end;
    until I > J;
    if L < J then
      QuickSort(L, J);
    L := I;
  until I >= R;
end;

{ TComposition }

constructor TComposition.Create(AGroup: TGroup; AIndex: Integer);
begin
  inherited Create(AGroup);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := AGroup.TimeLine;

  FGroup := AGroup;
  Height := FTimeLine.CompositionBarProperty.MinHeight;

  FCanvasBitmap := TBitmap.Create;
  FCanvasBitmap.PixelFormat := pf24bit;

  FTracks := TTracks.Create(FTimeLine, Self, TTrack);
  FSelectedTrack := nil;

  FGapInPoint   := 0;
  FGapOutPoint  := 0;

  FReInvalidated := False;

  Parent := AGroup;
  FIndex := AIndex;
  //Doublebuffered := True;
end;

destructor TComposition.Destroy;
begin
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
  Tracks.BeginUpdate;
  try
    for I := 0 to Tracks.Count - 1 do
      Tracks[I].Selected := Value;
  finally
    Tracks.EndUpdate;
  end;
end;

procedure TComposition.TransitionSeletedAll(Value: Boolean);
var
  I: Integer;
begin
  Tracks.BeginUpdate;
  try
    for I := 0 to Tracks.Count - 1 do
    begin
      if Tracks[I].TransitionHead <> nil then Tracks[I].TransitionHead.Selected := Value;
      if Tracks[I].TransitionTail <> nil then Tracks[I].TransitionTail.Selected := Value;
    end;
  finally
    Tracks.EndUpdate;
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
  if Result.Bottom < GroupRect.Top then Result.Bottom := GroupRect.Top;

  if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;
  if Result.Top > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;
end;

function TComposition.GetOrgDisplayRect: TRect;
begin
  Result := ClientRect;
  Result.TopLeft := ClientToScreen(Result.TopLeft);
  Result.BottomRight := ClientToScreen(Result.BottomRight);

  Result.TopLeft := TimeLine.ScreenToClient(Result.TopLeft);
  Result.BottomRight := TimeLine.ScreenToClient(Result.BottomRight);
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

procedure TComposition.CreateParams(var params: TCreateParams);
begin
inherited CreateParams(Params);
//  with Params.WindowClass do
//    style := style and not (CS_HREDRAW or CS_VREDRAW);
end;

procedure TComposition.Repaint;
begin
//  DrawCanvasBitmap;
  inherited;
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

procedure TComposition.DrawTrack(ACanvas: TCanvas; ATrack: TTrack; ACustomDraw: Boolean);
var
  R, T: TRect;
  I: Integer;
  Flags: DWORD;

  procedure DrawTransition(ATransition: TTransition);
  var
    XPos: Integer;
    DR: TRect;
    Bitmap: TBitmap;
  begin
    if (ATransition = nil) then exit;

    DR := T;
    case ATransition.TransitionType of
      trHead:
        begin
          XPos := TimeLine.GetXPosFromFrameNumber(ATrack.InPoint + ATransition.Duration) - TimeLine.CompositionBarProperty.Width;
          if (DR.Left >= XPos) then exit;
          if (XPos > T.Right) then XPos := T.Right;
          T.Left := XPos - 1;

          // Caption Left Bar
          if (T.Left < DR.Right) then
          begin
            ACanvas.Pen.Color := $00E4E6D7;
            ACanvas.MoveTo(T.Left, T.Top);
            ACanvas.LineTo(T.Left, T.Bottom);
          end;

          DR.Right := XPos - 1;

          // Right Bar
          ACanvas.Pen.Color := $00828C8E;//$006A535B;
          ACanvas.MoveTo(DR.Right - 1, DR.Top);
          ACanvas.LineTo(DR.Right - 1, DR.Bottom);
        end;
      trTail:
        begin
          XPos := TimeLine.GetXPosFromFrameNumber(ATrack.OutPoint - ATransition.Duration) - TimeLine.CompositionBarProperty.Width - 1;
          if (XPos >= DR.Right) then exit;
          if (XPos < T.Left) then XPos := T.Left;
          T.Right := XPos;// + 1;

          // Caption Right Bar
          if (T.Right > DR.Left) then
          begin
            ACanvas.Pen.Color := $00828C8E;
            ACanvas.MoveTo(T.Right - 1, T.Top);
            ACanvas.LineTo(T.Right - 1, T.Bottom);
          end;

          DR.Left := XPos + 1;

          // Left Bar
          ACanvas.Pen.Color := $00E4E6D7;
          ACanvas.MoveTo(DR.Left - 1, DR.Top);
          ACanvas.LineTo(DR.Left - 1, DR.Bottom);
        end;
      else exit;
    end;

//    exit;

//    // Left Bar
//    ACanvas.Pen.Color := $00E4E6D7;
//    ACanvas.MoveTo(DR.Left, DR.Top);
//    ACanvas.LineTo(DR.Left, DR.Bottom - 1);
//
//    // Top Bar
//    ACanvas.Pen.Color := $00E4E6D7;//$006A535B;
//    ACanvas.MoveTo(DR.Left + 1, DR.Top);
//    ACanvas.LineTo(DR.Right - 1, DR.Top);
//
//    // Right Bar
//    ACanvas.Pen.Color := $00828C8E;//$006A535B;
//    ACanvas.MoveTo(DR.Right - 1, DR.Top);
//    ACanvas.LineTo(DR.Right - 1, DR.Bottom - 1);

//    InflateRect(DR, -1, -1);
//    DR.Left := DR.Left + 1;
//    DR.Top := DR.Top + 1;
    DR.Right := DR.Right - 2;
    if ATransition.Selected then
    begin
      case ATransition.TransitionType of
        trHead: GradientFillRect(grHorizontal, ACanvas, DR, $00233830, $00497062);
        trTail: GradientFillRect(grHorizontal, ACanvas, DR, $00497062, $00233830);
      end;
    end
    else
    begin
      case ATransition.TransitionType of
        trHead: GradientFillRect(grHorizontal, ACanvas, DR, $00B68F9D, $00DCC7CF);
        trTail: GradientFillRect(grHorizontal, ACanvas, DR, $00DCC7CF, $00B68F9D);
      end;
    end;

    ACanvas.Font.Assign(ATrack.Font);
    ACanvas.Brush.Style := bsClear;
    if ATransition.Selected then
    begin
      ACanvas.Font.Color  := clWhite;
    end
    else
    begin
      ACanvas.Font.Color  := clBlack;
    end;

    InflateRect(DR, -2, 0);
    if (DR.Left < 2) then DR.Left := 2;

    Flags := DT_SINGLELINE or DT_LEFT or DT_VCENTER or DT_END_ELLIPSIS;
    DrawText(ACanvas.Handle, ATransition.Caption, Length(ATransition.Caption), DR, Flags);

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
  if (ATrack = nil) then exit;
  if (ATrack.InPoint >= ATrack.OutPoint) then exit;

  R := ClientRect;
  InflateRect(R, -1, -1);
//  R.Bottom := R.Bottom - 1;
  R.Left  := TimeLine.GetXPosFromFrameNumber(ATrack.InPoint) - TimeLine.CompositionBarProperty.Width - 1;
  R.Right := TimeLine.GetXPosFromFrameNumber(ATrack.OutPoint) - TimeLine.CompositionBarProperty.Width - 1;
  if (R.Left >= R.Right) then R.Right := R.Left + 1;

  if (Assigned(TimeLine.FOnTrackCustomDrawEvent)) then
  begin
    TimeLine.FOnTrackCustomDrawEvent(Self, ATrack, ACanvas, R, ACustomDraw);
    if (ACustomDraw) then exit;
  end;

  // Fill track
  ACanvas.Brush.Style := bsSolid;
  if (CompositionBar <> nil) {and (CompositionBar.CompositionStyle = csExpand)} then
  begin
    // Track Fill Rect
    if ATrack.Selected then
    begin
      ACanvas.Brush.Color := ATrack.ColorSelected; //$008F9580;
      ACanvas.FillRect(R);
    end
    else
    begin
      ACanvas.Brush.Color := ATrack.Color; // $00D3D7BD;
      ACanvas.FillRect(R);
    end;
  end;

  // Caption
  T := R;
  InflateRect(T, 0, -1);

          if (CompositionBar <> nil) and (CompositionBar.CompositionStyle = csExpand) then
          begin
            if TimeLine.CompositionBarProperty.MinHeight < TimeLine.CompositionBarProperty.CaptionHeight - 1 then
              T.Bottom := T.Top + TimeLine.CompositionBarProperty.MinHeight
            else
              T.Bottom := T.Top + TimeLine.CompositionBarProperty.CaptionHeight - 1;
{            T.Bottom := T.Top + 15;//CompositionBarProperty.CaptionHeight - 4;
            if (T.Bottom > R.Bottom) then
              T.Bottom := R.Bottom; }
          end
          else T.Bottom := T.Bottom + 3;

  DrawTransition(ATrack.TransitionHead);
  if (ATrack.TransitionHead = nil) or
     (ATrack.TransitionHead.Duration < ATrack.Duration) then
    DrawTransition(ATrack.TransitionTail);

//  exit;
  if (T.Left >= T.Right) then
  begin
    exit;
  end;

  InflateRect(T, -1, 0);
//  T.Right := T.Right - 1;
  ACanvas.Font.Assign(ATrack.Font);
  ACanvas.Brush.Style := bsSolid;
  if ATrack.Selected then
  begin
    ACanvas.Brush.Color := ATrack.ColorSelectedCaption;//$005E614D;
    ACanvas.Font.Color  := ATrack.ColorSelectedFont;
  end
  else
  begin
    ACanvas.Brush.Color := ATrack.ColorCaption;//$00BBC19A;
    ACanvas.Font.Color  := ATrack.ColorFont;
  end;
  ACanvas.FillRect(T);
//  exit;


//  Canvas.Font.Size := 7;
  ACanvas.Brush.Style := bsClear;
  InflateRect(T, -2, 0);
  if (T.Left < 2) then T.Left := 2;
  Flags := DT_SINGLELINE or DT_LEFT or DT_VCENTER or DT_END_ELLIPSIS;// or DT_NOCLIP;
{  if ATrack.MediaProperty <> nil then
  begin
//    DrawText(ACanvas.Handle, '전자세금계산서_자동차qqq.html', Length('전자세금계산서_자동차qqq.html'), T, Flags);
    DrawText(ACanvas.Handle, ExtractFileName(ATrack.MediaProperty.FileName), Length(ExtractFileName(ATrack.MediaProperty.FileName)), T, Flags);
//    ACanvas.TextRect(T, T.Left + 1, T.Top, 'asdasdaqweqwfxcaeqwe');//ExtractFileName(ATrack.MediaProperty.FileName));
  end
  else
    }DrawText(ACanvas.Handle, ATrack.Caption, Length(ATrack.Caption), T, Flags);

{  ACanvas.Pen.Color := $00E4E6D7;
  ACanvas.MoveTo(T.Left, T.Top);
  ACanvas.LineTo(T.Left, T.Bottom - 1);
  ACanvas.MoveTo(T.Left, T.Top);
  ACanvas.LineTo(T.Right - 1, T.Top);
  ACanvas.Pen.Color := $00828C8E;
  ACanvas.MoveTo(T.Right - 1, T.Top);
  ACanvas.LineTo(T.Right - 1, T.Bottom - 1); }

//  // Caption
//  if (ATrack.TransitionHead <> nil) then
//  begin
//    // Left Bar
//    ACanvas.Pen.Color := $00E4E6D7;
//    ACanvas.MoveTo(T.Left, T.Top);
//    ACanvas.LineTo(T.Left, T.Bottom);
//
////    T.Left := T.Left + 1;
//  end;
//
//  if (ATrack.TransitionTail <> nil) then
//  begin
//    // Right Bar
//    ACanvas.Pen.Color := $00828C8E;
//    ACanvas.MoveTo(T.Right - 1, T.Top);
//    ACanvas.LineTo(T.Right - 1, T.Bottom);
//
////    T.Right := T.Right - 1;
//  end;

{  ACanvas.Brush.Color := clGray;
  ACanvas.Brush.Style := bsSolid;
//  ACanvas.Pen.Color := clWhite;// TrackProperty.ColorSelected; // $00E4E6D7;
      with R do PatBlt(ACanvas.Handle, Left, Top, 1, R.Bottom - R.Top, PATINVERT);
  exit; }

//  ACanvas.TextOut(R.Left + 2, R.Top + 30, IntToStr(ATrack.InPoint));
//  ACanvas.TextOut(R.Left + 2, R.Top + 50, IntToStr(ATrack.OutPoint));
{  ACanvas.Pen.Style := psSolid;
  ACanvas.Pen.Mode := pmMerge;//MaskPenNot;

  // Left Bar
  ACanvas.Pen.Color := clWhite;// TrackProperty.ColorSelected; // $00E4E6D7;
  ACanvas.Pen.Width := 10;
  ACanvas.MoveTo(R.Left, R.Top);
  ACanvas.LineTo(R.Left, R.Bottom); }

  // Left Bar
//  if (R.Right - R.Left > 2) then
  begin
    DrawBlendLine(ACanvas, R.Left, R.Top, 1, R.Bottom - R.Top, clWhite, 0.3);
//    ACanvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor; // $00828C8E;
//    ACanvas.MoveTo(R.Left, R.Top);
//    ACanvas.LineTo(R.Left, R.Bottom);

    // Right Bar
    ACanvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor; // $00828C8E;
    ACanvas.MoveTo(R.Right - 1, R.Top);
    ACanvas.LineTo(R.Right - 1, R.Bottom);
  end;

  // 스틸이미지가 아닐 경우 원본 정보 표시
  if (Assigned(ATrack.MediaProperty)) and (ATrack.MediaProperty.MediaPropertyType <> mtImage) then
  begin
    // 원본과 In이 동일할 경우 표시
    if {(ATrack.TransitionHead = nil) and} (ATrack.InPoint = ATrack.OrgInPoint) then
    begin
      ACanvas.Pen.Color := $00595959;
      ACanvas.Brush.Color := $00595959;
      ACanvas.Polygon([Point(R.Left, R.Top), Point(R.Left, R.Top + 5), Point(R.Left + 5, R.Top), Point(R.Left, R.Top)]);
      ACanvas.FloodFill(R.Left, R.Top, $00595959, fsBorder);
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
    if {(ATrack.TransitionTail = nil) and} (ATrack.OutPoint = ATrack.OrgOutPoint) then
    begin
      ACanvas.Pen.Color := $00595959;
      ACanvas.Brush.Color := $00595959;
      ACanvas.Polygon([Point(R.Right - 1, R.Top), Point(R.Right - 1, R.Top + 5), Point(R.Right - 6, R.Top), Point(R.Right - 1, R.Top)]);
      ACanvas.FloodFill(R.Right - 1, R.Top, $00595959, fsBorder);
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
end;

procedure TComposition.DrawCanvasBitmap;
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
//    Width   := ClientWidth;
//    Height  := ClientHeight;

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
      else if (Group is TDataGroup) and (Index > 0) and
              (TimeLine.DataCompositionBars[Index - 1] <> nil) and
              (TimeLine.DataCompositionBars[Index - 1].Selected) and
              (not TimeLine.DataCompositionBars[Index - 1].TrackLock) then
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
      if (InRange(Tracks[I].InPoint, TimeLine.ViewMinFrameNumber, TimeLine.ViewMaxFrameNumber)) or
         (InRange(Tracks[I].OutPoint, TimeLine.ViewMinFrameNumber, TimeLine.ViewMaxFrameNumber)) or
         ((Tracks[I].InPoint <= TimeLine.ViewMinFrameNumber) and
          (Tracks[I].OutPoint >= TimeLine.ViewMaxFrameNumber)) then
        DrawTrack(Canvas, Tracks[I]);
    end;

    // TrackLock
    if (CompositionBar <> nil) and (CompositionBar.TrackLock) then
    begin
      R.Top := R.Top + 1;
//      Canvas.Brush.Style := bsClear;
      Canvas.Brush.Style := bsBDiagonal;
      Canvas.Brush.Color := clGray;
      Canvas.Pen.Style := psClear;
      Canvas.Rectangle(R);
    end;
  end;
end;

procedure TComposition.Paint;
var
  R: TRect;
begin
  inherited;
  R := Canvas.ClipRect;
  BitBlt(Canvas.Handle, R.Left, R.Top, RectWidth(R), RectHeight(R), FCanvasBitmap.Canvas.Handle, R.Left, R.Top, SRCCOPY);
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
//  inherited;
  Message.Result := 1;
exit;
//  inherited;
//  Message.Result := 0;
end;

procedure TComposition.WMSize(var Message: TWMSize);
begin
  inherited;
  with FCanvasBitmap do
  begin
    Width   := ClientWidth;
    Height  := ClientHeight;
  end;

  DrawCanvasBitmap;
end;

procedure TComposition.CMDrag(var Message: TCMDrag);
begin
  inherited;
  Group.CMDrag(Message);
end;

constructor TSubHintWindow.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  with Canvas.Font do begin
    Name := '궁서체';
    Size := 30;
  end;

  Canvas.Brush.Color := $00A6A6A6;
end;

{ TVideoComposition }

constructor TVideoComposition.Create(AGroup: TGroup; AIndex: Integer);
begin
  inherited Create(AGroup, AIndex);
  StyleElements := [];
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
            BitBlt(Self.Canvas.Handle, X, Y, W, H, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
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

procedure TVideoComposition.DrawTrack(ACanvas: TCanvas; ATrack: TTrack; ACustomDraw: Boolean);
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

  if (ACustomDraw) then exit;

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
  if R.Left < 0 then R.Left := 0;
  if R.Right > ClientWidth then R.Right := ClientWidth - 1;
//  if R.Left >= R.Right then R.Right := R.Left + 1;
  if R.Left >= R.Right then exit;

  InflateRect(R, -1, -1);
  R.Top := R.Top + TimeLine.CompositionBarProperty.CaptionHeight;

  H := RectHeight(R);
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
            end
//            else ATrack.FThumbnailThread.CreateThumbnail(F, IW, IH);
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
            end
//            else ATrack.FThumbnailThread.CreateThumbnail(F, IW, H);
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
            end
            else
            begin
//              ATrack.FThumbnailThread.CreateThumbnail(F, IW, H);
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
        ACanvas.Pen.Color := TimeZoneProperty.RailBarColor;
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
  //Doublebuffered := True;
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
    Repaint;
  end;
end;

procedure TAudioComposition.SetWaveFormPenColor(Value: TColor);
begin
  if FWaveFormPenColor <> Value then
  begin
    FWaveFormPenColor := Value;
    Repaint;
  end;
end;

procedure TAudioComposition.SetWaveFormBrushColor(Value: TColor);
begin
  if FWaveFormBrushColor <> Value then
  begin
    FWaveFormBrushColor := Value;
    Repaint;
  end;
end;

procedure TAudioComposition.DrawMark(ACanvas: TCanvas);
begin
  inherited;
end;

procedure TAudioComposition.DrawTrack(ACanvas: TCanvas; ATrack: TTrack; ACustomDraw: Boolean);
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
    TextWidth: Integer;
    Scale: Double;

    StartFrame: Integer;
  begin
//    if AChannel >= ATrack.Mediaproperty.WaveformFormat.Format.nChannels then
//      exit;

    if (ATrack.Mediaproperty <> nil) then
      StartFrame := ATrack.Mediaproperty.StartFrame
    else
      StartFrame := 0;

    S := ARect;
    D := ARect;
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
    ACanvas.LineTo(D.Right - 1, CenterY);

    // Draw waveform
    ACanvas.Pen.Color   := WaveFormPenColor;
    ACanvas.Brush.Color := WaveFormBrushColor;

    if (ATrack.Mediaproperty = nil) then exit;

    if AChannel >= ATrack.Mediaproperty.WaveformFormat.Format.nChannels then
      exit;

    SamplesPerBlock := ATrack.Mediaproperty.SamplesPerBlock;
    with ATrack.Mediaproperty do
    begin
      with FWaveformFormat.Format, TimeLine do
      begin
        TotalWaveformDuration := FrameToSampleTime(MaxFrameNumber, TimeZoneProperty.FFrameRate);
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
            DrawPoints[AWidth + 1] := Point(D.Right - 1, CenterY);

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
            DrawPoints[AWidth + 1] := Point(D.Right - 1, CenterY);

            if WaveFormStyle = wfVerticalFill then
              ACanvas.Polygon(DrawPoints);
          end;
        // Mirrored line, fill
        wfMirroredLine, wfMirroredFill:
          begin
            ACanvas.MoveTo(D.Left + StartX, CenterY);
            ACanvas.LineTo(D.Left + StartX + AWidth, CenterY);

            if WaveFormStyle = wfMirroredFill then
            begin
              SetLength(DrawPoints, (AWidth * 2) + 2);
              DrawPoints[0] := Point(D.Left, CenterY);
            end;

            for I := 0 to AWidth - 1 do
            begin
              V := ReadWaveformStream(AChannel, Round(TotalSamplesPerBlock / TotalWidth * (I + StartBlockX + StartX)));
              Y := Trunc(V / WaveformMaxData[AChannel] * (AHeight div 2));
              X := D.Left + StartX + I;

              if WaveFormStyle = wfMirroredFill then
              begin
                DrawPoints[(I * 2) + 1] := Point(X, CenterY - Y);
                DrawPoints[(I * 2) + 2] := Point(X, CenterY + Y);
              end;

              ACanvas.MoveTo(X, CenterY - Y);
              ACanvas.LineTo(X, CenterY + Y);
            end;

            if WaveFormStyle = wfMirroredFill then
            begin
              DrawPoints[(AWidth * 2) + 1] := Point(D.Right - 1, CenterY);
              ACanvas.Polygon(DrawPoints);
            end;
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
      if (RectHeight(TextRect) >= ACanvas.TextHeight(TextStr)) then
      begin
        InflateRect(TextRect, -2, 0);
        if (TextRect.Left < 2) then TextRect.Left := 2;

        TextWidth := ACanvas.TextWidth(TextStr);
        TextRect.Right := TextRect.Left + TextWidth;

        if (TextRect.Right > (ARect.Right - 2)) then
          TextRect.Right := ARect.Right - 2;

//        if ((TextRect.Right - TextRect.Left) >= TextWidth) then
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

  if (ACustomDraw) then exit;

  if ATrack = nil then exit;
//  if ATrack.Mediaproperty = nil then exit;
  if ATrack.InPoint >= ATrack.OutPoint then exit;

  if CompositionBar = nil then exit;
  if CompositionBar.CompositionStyle = csCollapse then exit;
  with (CompositionBar as TAudioCompositionBar) do
    if DisplayStyle = asNameOnly then exit;

//  with ATrack.Mediaproperty.WaveformFormat.Format do
//    if ((wFormatTag <> WAVE_FORMAT_PCM) and (wFormatTag <> WAVE_FORMAT_EXTENSIBLE)) or
//       (nChannels <= 0) then exit;

  R := ClientRect;
  InflateRect(R, -1, -1);
  with ATrack.Mediaproperty do
    with TimeLine do
    begin
      R.Left  := GetXPosFromFrameNumber(ATrack.InPoint) - CompositionBarProperty.Width - 1;
      R.Right := GetXPosFromFrameNumber(ATrack.OutPoint) - CompositionBarProperty.Width - 1;
    end;
  if R.Left < 0 then R.Left := 0;
  if R.Right > ClientWidth then R.Right := ClientWidth - 1;
//  if R.Left >= R.Right then R.Right := R.Left + 1;
  if R.Left >= R.Right then exit;

  R.Top := R.Top + TimeLine.CompositionBarProperty.CaptionHeight - 2;
  InflateRect(R, -1, -1);

{  if R.Left >= R.Right then exit; }

//  InflateRect(R, -1, -1);
//  R.Top := R.Top + TimeLine.CompositionBarProperty.CaptionHeight;

  W := (R.Right - R.Left);// - 1;
  if (W <= 0) then exit;

  if ATrack.AudioChannelStereo then
  begin
    H := RectHeight(R) div 2;//WaveFormatEx.nChannels;
    if (H < 2) then exit;

    DrawWave(ATrack.AudioChannel1, R, W, H);
    DrawWave(ATrack.AudioChannel2, R, W, RectHeight(R) - H);
  end
  else
  begin
    H := RectHeight(R);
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

{ TDataComposition }

constructor TDataComposition.Create(AGroup: TGroup; AIndex: Integer);
begin
  inherited Create(AGroup, AIndex);
end;

destructor TDataComposition.Destroy;
//var
//  ItemIndex: Integer;
begin
{  ItemIndex := TimeLine.VideoCompositionList.IndexOf(Self);
  if ItemIndex >= 0 then
    TimeLine.VideoCompositionList.Delete(ItemIndex); }

  inherited Destroy;
end;

procedure TDataComposition.WndProc(var Message: TMessage);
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
            BitBlt(Self.Canvas.Handle, X, Y, W, H, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
          end;
        Dispose(PInfo);
      end;
  end;
  inherited WndProc(Message);
end;

procedure TDataComposition.DrawMark(ACanvas: TCanvas);
begin
  inherited;
end;

procedure TDataComposition.DrawTrack(ACanvas: TCanvas; ATrack: TTrack; ACustomDraw: Boolean);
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

  if (ACustomDraw) then exit;

  exit;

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
  if R.Left < 0 then R.Left := 0;
  if R.Right > ClientWidth then R.Right := ClientWidth - 1;
//  if R.Left >= R.Right then R.Right := R.Left + 1;
  if R.Left >= R.Right then exit;

  InflateRect(R, -1, -1);
  R.Top := R.Top + TimeLine.CompositionBarProperty.CaptionHeight;

  H := RectHeight(R);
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
            end
//            else ATrack.FThumbnailThread.CreateThumbnail(F, IW, IH);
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
            end
//            else ATrack.FThumbnailThread.CreateThumbnail(F, IW, H);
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
            end
            else
            begin
//              ATrack.FThumbnailThread.CreateThumbnail(F, IW, H);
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
        ACanvas.Pen.Color := TimeZoneProperty.RailBarColor;
        ACanvas.MoveTo(GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, Self.ClientRect.Top);
        ACanvas.LineTo(GetXPosFromFrameNumber(FrameNumber) - CompositionBarProperty.Width - 1, Self.ClientRect.Bottom);
        ATrack.Composition.FReInvalidated := False;
      end;
    end;
  end;
end;

procedure TDataComposition.Paint;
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
//  FTimecodePanel.Name := 'FTimecodePanel';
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
//  FTimecodeEdit.Name := 'FTimecodeEdit';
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
//  FSnapButton.Name := 'FSnapButton';
  FSnapButton.Parent := Self;
  FSnapButton.AutoSize := True;
  FSnapButton.AllowAllUp := True;
  FSnapButton.GroupIndex := 1;
  FSnapButton.Transparent := True;
  FSnapButton.Hint := '|' + LoadResString(@SSnapHint);
  FSnapButton.CustomHint := FTimeLine.TimeLineHint;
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
    FTimecodePanel.Caption  := FrameToTimeCode(Value, TimeLine.TimeZoneProperty.FrameRate);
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
//  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
  Canvas.Pen.Color := TimeLine.TimeZoneProperty.BarColor;
  Canvas.MoveTo(R.Left, R.Bottom - 1);
  Canvas.LineTo(R.Right, R.Bottom - 1);

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom);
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
            FrameNumber := TimeCodeToFrame(FTimecodeEdit.Text, TimeZoneProperty.FrameRate)
          else
          begin
            Hour   := StrToInt(Copy(FTimecodeEdit.Text, 1, 2));
            Minute := StrToInt(Copy(FTimecodeEdit.Text, 4, 2));
            Second := StrToInt(Copy(FTimecodeEdit.Text, 7, 2));
            Frame  := StrToInt(Copy(FTimecodeEdit.Text, 10, 2));

            FrameNumber := TimeCodeToFrame(FTimecodeEdit.Text, TimeZoneProperty.FrameRate);
          end;
          if Assigned(FOnFrameNumberSelectedEvent) then FOnFrameNumberSelectedEvent(TimeLine, FrameNumber);
        except
        end;
        FTimecodeEdit.Text := FrameToTimeCode(FrameNumber, TimeZoneProperty.FrameRate);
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
//  inherited;
  Message.Result := 1;
exit;
  Message.Result := 0;
end;

{ TGroupBar }

constructor TGroupBar.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;

  FBottomLineControl := TBottomLineControl.Create(ATimeLine);
//  FBottomLineControl.Name := 'FBottomLineControl111';
  FBottomLineControl.Parent := Self;
end;

destructor TGroupBar.Destroy;
begin
  FreeAndNil(FBottomLineControl);

  inherited Destroy;
end;

function TGroupBar.GetCompositionBarHeight: Integer;
begin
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
//  inherited;
  Message.Result := 1;
exit;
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
//  inherited;
  Message.Result := 1;
exit;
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


  if (TimeLine.VideoCompositionList.Count <= 0) then
  begin
    if (TimeLine.DataGroupProperty.Visible) or (TimeLine.AudioGroupProperty.Visible) then
    begin
      R := ClientRect;
      Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
      Canvas.MoveTo(R.Left, R.Bottom - 1);
      Canvas.LineTo(R.Right, R.Bottom - 1);
    end;
  end;

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
//  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom);
end;

function TVideoGroupBar.GetCompositionBarHeight: Integer;
var
  I: Integer;
begin
  inherited;

  Result := 0;
  for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
  begin
    Inc(Result, TimeLine.VideoCompositionBars[I].Height);
    if (I > 0) then Dec(Result, 1);
  end;
//  Dec(Result, 2);
//  Inc(Result, CompositionBarProperty.CaptionHeight - 1);
end;

procedure TVideoGroupBar.AdjustComposition;
var
  I: Integer;
  Panel: TVideoCompositionBar;
  L, T, W, H: Integer;
  R: TRect;
  PanelTop, PanelHeight: Integer;
begin
  if TimeLine.VideoCompositionList.Count <= 0 then exit;

  if ClientHeight > GetCompositionBarHeight then
    PanelTop := ClientHeight {- TimeLine.VideoGroup.VertScrollPosition} - 1
  else PanelTop := GetCompositionBarHeight - TimeLine.VideoVertScrollPosition;//TimeLine.VideoGroup.VertScrollPosition;// - 1;

  FBottomLineControl.SetBounds(0, PanelTop, ClientWidth, 1);

  for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
  begin
    if TimeLine.VideoCompositionBars[I] = nil then Continue;

    Panel := TimeLine.VideoCompositionBars[I];
    L := 0;
    T := PanelTop - Panel.Height + 1;
    W := Width;
    H := Panel.Height;
    Panel.SetBounds(L, T, W, H);
    PanelTop := Panel.Top;

    R := Panel.ClientRect;
    Panel.AdjustClientRect(R);
  end;

  for I := TimeLine.VideoCompositionList.Count - 1 downto 0 do
  begin
    if TimeLine.VideoCompositionBars[I] = nil then Continue;

    Panel := TimeLine.VideoCompositionBars[I];
    Panel.BringToFront;
  end;

  FBottomLineControl.BringToFront;

  UpdateWindow(Handle);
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

  if (TimeLine.AudioCompositionList.Count <= 0) then
  begin
    if (TimeLine.VideoGroupProperty.Visible) or (TimeLine.DataGroupProperty.Visible) then
    begin
      R := ClientRect;
      Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;
      Canvas.MoveTo(R.Left, R.Top);
      Canvas.LineTo(R.Right, R.Top);
    end;
  end;

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
//  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom);
end;

function TAudioGroupBar.GetCompositionBarHeight: Integer;
var
  I: Integer;
begin
  inherited;

  Result := 0;
  for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
  begin
    Inc(Result, TimeLine.AudioCompositionBars[I].Height);
    if (I > 0) then Dec(Result, 1);
  end;
//  Dec(Result, 2);
//  Inc(Result, CompositionBarProperty.CaptionHeight - 1);
end;

procedure TAudioGroupBar.AdjustComposition;
var
  R: TRect;
  I: Integer;
  Panel: TAudioCompositionBar;
  PanelTop: Integer;
  L, T, W, H: Integer;
begin
  if TimeLine.AudioCompositionList.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoGroup.ClientHeight + FVideoCompositionList.Count - 1) div FVideoCompositionList.Count;
  PanelTop := -TimeLine.AudioGroup.VertScrollPosition;

  for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
  begin
    if TimeLine.AudioCompositionBars[I] = nil then Continue;

    Panel := TimeLine.AudioCompositionBars[I];
    L := 0;
    T := PanelTop;
    W := ClientWidth;
    H := Panel.Height;
    Panel.SetBounds(L, T, W, H);
    PanelTop := Panel.Top + Panel.Height - 1;

    R := Panel.ClientRect;
    Panel.AdjustClientRect(R);
  end;

  FBottomLineControl.SetBounds(0, PanelTop, ClientWidth, 1);
  FBottomLineControl.BringToFront;

  UpdateWindow(Handle);
end;

procedure TAudioGroupBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
begin
//  inherited;
  Message.Result := 1;
exit;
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

{ TDataGroupBar }

constructor TDataGroupBar.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
end;

destructor TDataGroupBar.Destroy;
begin
  inherited Destroy;
end;

procedure TDataGroupBar.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
end;

procedure TDataGroupBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
begin
//  inherited;
  Message.Result := 1;
end;

procedure TDataGroupBar.Paint;
var
  R: TRect;
begin
  inherited;
  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if DataCompositionList.Count > 0 then
      if DataCompositionBars[AudioCompositionList.Count - 1] <> nil then
        R.Top := DataCompositionBars[AudioCompositionList.Count - 1].Top + DataCompositionBars[AudioCompositionList.Count - 1].Height;

  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

  if TimeLine.DataCompositionList.Count <= 0 then
  begin
    R := ClientRect;
    Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineHorzColor;

    if (TimeLine.VideoGroupProperty.Visible) then
    begin
      Canvas.MoveTo(R.Left, R.Top);
      Canvas.LineTo(R.Right, R.Top);
    end;

    if (TimeLine.AudioGroupProperty.Visible) then
    begin
      Canvas.MoveTo(R.Left, R.Bottom - 1);
      Canvas.LineTo(R.Right, R.Bottom - 1);
    end;
  end;

  Canvas.Pen.Color := TimeLine.CompositionBarProperty.LineVertColor;
//  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom);
end;

function TDataGroupBar.GetCompositionBarHeight: Integer;
var
  I: Integer;
begin
  inherited;

  Result := 0;
  for I := 0 to TimeLine.DataCompositionList.Count - 1 do
  begin
    Inc(Result, TimeLine.DataCompositionBars[I].Height);
    if (I > 0) then Dec(Result, 1);
  end;
//  Dec(Result, 2);
//  Inc(Result, CompositionBarProperty.CaptionHeight - 1);
end;

procedure TDataGroupBar.AdjustComposition;
var
  R: TRect;
  I: Integer;
  Panel: TDataCompositionBar;
  PanelTop: Integer;
  L, T, W, H: Integer;
begin
  if TimeLine.DataCompositionList.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoGroup.ClientHeight + FVideoCompositionList.Count - 1) div FVideoCompositionList.Count;
  PanelTop := -TimeLine.DataGroup.VertScrollPosition;

  for I := 0 to TimeLine.DataCompositionList.Count - 1 do
  begin
    if TimeLine.DataCompositionBars[I] = nil then Continue;

    Panel := TimeLine.DataCompositionBars[I];
    L := 0;
    T := PanelTop;
    W := ClientWidth;
    H := Panel.Height;
    Panel.SetBounds(L, T, W, H);
    PanelTop := Panel.Top + Panel.Height - 1;

    R := Panel.ClientRect;
    Panel.AdjustClientRect(R);
  end;

  FBottomLineControl.SetBounds(0, PanelTop, ClientWidth, 1);
  FBottomLineControl.BringToFront;

  UpdateWindow(Handle);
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

  FHeight := FTimeLine.CompositionBarProperty.MinHeight;

  if (FGroupBar is TVideoGroupBar) then FName := Format('비디오 %d', [AIndex + 1])
  else if (FGroupBar is TAudioGroupBar) then FName := Format('오디오 %d', [AIndex + 1])
  else if (FGroupBar is TDataGroupBar) then FName := Format('데이터 %d', [AIndex + 1]);
  FTrackOutput := True;
  FTrackLock := False;
  FSelected := False;
  FCompositionStyle := csExpand;
  FSaveHeight := Height;
  FColor := FTimeLine.CompositionBarProperty.Color;
  FColorSelected := FTimeLine.CompositionBarProperty.ColorSelected;
  FNameTextColor := FTimeLine.CompositionBarProperty.Font.Color;

  FExpandButton := TImage.Create(Self);
//  FExpandButton.Name := 'FExpandButton';
  FExpandButton.Parent := Self;
  FExpandButton.AutoSize := True;
  FExpandButton.Transparent := True;
  FExpandButton.Hint := '|' + LoadResString(@SExpandHint);
  FExpandButton.CustomHint := FTimeLine.TimeLineHint;
  FExpandButton.Picture.Bitmap.LoadFromResourceName(HInstance, 'EXPAND_BUTTON');
  FExpandButton.OnMouseDown := ExpandButtonMouseDown;
  FExpandButton.OnMouseMove := ExpandButtonMouseMove;
  FExpandButton.OnMouseUp := ExpandButtonMouseUp;

  FTrackOutputButton := TImage.Create(Self);
//  FTrackOutputButton.Name := 'FTrackOutputButton';
  FTrackOutputButton.Parent := Self;
  FTrackOutputButton.AutoSize := True;
  FTrackOutputButton.Transparent := True;
  FTrackOutputButton.Hint := '|' + LoadResString(@STrackOutputHint);
  FTrackOutputButton.CustomHint := FTimeLine.TimeLineHint;
//  FTrackOutputButton.Picture.Bitmap.LoadFromResourceName(HInstance, 'TRACKOUTPUT_ENABLE');
  FTrackOutputButton.OnMouseDown := TrackOutputButtonMouseDown;
  FTrackOutputButton.OnMouseMove := TrackOutputButtonMouseMove;
  FTrackOutputButton.OnMouseUp := TrackOutputButtonMouseUp;

  FLockButton := TImage.Create(Self);
//  FLockButton.Name := 'FLockButton';
  FLockButton.Parent := Self;
  FLockButton.AutoSize := True;
  FLockButton.Transparent := True;
  FLockButton.Hint := '|' + LoadResString(@STrackLockHint);
  FLockButton.CustomHint := FTimeLine.TimeLineHint;
  FLockButton.Picture.Bitmap.LoadFromResourceName(HInstance, 'TRACKLOCK_DISABLE');
  FLockButton.OnMouseDown := LockButtonMouseDown;
  FLockButton.OnMouseMove := LockButtonMouseMove;
  FLockButton.OnMouseUp := LockButtonMouseUp;

  FDisplayButton := TWMImageSpeedButton.Create(Self);
//  FDisplayButton.Name := 'FDisplayButton';
  FDisplayButton.Parent := Self;
  FDisplayButton.AutoSize := True;
//  FDisplayButton.PushStyle := psCheck;
  FDisplayButton.Transparent := True;
  FDisplayButton.Hint := '|' + LoadResString(@SDisplayStyleHint);
  FDisplayButton.CustomHint := FTimeLine.TimeLineHint;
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
      else if (GroupBar is TAudioGroupBar) then FName := Format('오디오 %d', [Index + 1])
      else if (GroupBar is TDataGroupBar) then FName := Format('데이터 %d', [Index + 1]);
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

{    if FSelected then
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
      end
      else if GroupBar is TDataGroupBar then
      begin
        TimeLine.FSelectedDataCompositionBar := Self;
        for I := 0 to TimeLine.DataCompositionList.Count - 1 do
          if (TimeLine.DataCompositionBars[I] <> nil) and
             (TimeLine.DataCompositionBars[I] <> Self) then
            TimeLine.DataCompositionBars[I].Selected := False;
      end;
    end
    else
    begin
      if GroupBar is TVideoGroupBar then
        TimeLine.FSelectedVideoCompositionBar := nil;

      if GroupBar is TAudioGroupBar then
        TimeLine.FSelectedAudioCompositionBar := nil;

      if GroupBar is TDataGroupBar then
        TimeLine.FSelectedDataCompositionBar := nil;
    end; }

    Repaint;
    Composition.Repaint;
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
      TimeLine.UpdateScrollRange;

      FComposition.Group.AdjustComposition;
      GroupBar.AdjustComposition;
    end;
//    TimeLine.Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(TimeLine.ClientWidth, TimeLine.ClientHeight));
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

procedure TCompositionBar.SetColorSelected(Value: TColor);
begin
  if FColorSelected <> Value then
  begin
    FColorSelected := Value;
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

  exit;
  GroupRect := GroupBar.DisplayRect;
  if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top;
  if Result.Bottom < GroupRect.Top then Result.Bottom := GroupRect.Top;
  
  if Result.Top > GroupRect.Bottom + 1 then Result.Top := GroupRect.Bottom + 1;
  if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;
end;

function TCompositionBar.GetOrgDisplayRect: TRect;
begin
  Result := ClientRect;
  Result.TopLeft := ClientToScreen(Result.TopLeft);
  Result.BottomRight := ClientToScreen(Result.BottomRight);

  Result.TopLeft := TimeLine.ScreenToClient(Result.TopLeft);
  Result.BottomRight := TimeLine.ScreenToClient(Result.BottomRight);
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
  if Selected then Canvas.Brush.Color := ColorSelected// TimeLine.CompositionBarProperty.ColorSelected// $00C2D2D4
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
    if not (htVideoCompSplit in HT) and not (htAudioCompSplit in HT) and not (htDataCompSplit in HT) then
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
    if not (htVideoCompSplit in HT) and not (htAudioCompSplit in HT) and not (htDataCompSplit in HT) then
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
    if not (htVideoCompSplit in HT) and not (htAudioCompSplit in HT) and not (htDataCompSplit in HT) then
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

  if not (TimeLine.FAudioGroupBarVertSplitInnered) and
     not (TimeLine.FAudioGroupVertSplitInnered) and
     not (TimeLine.FDataGroupBarVertSplitInnered) and
     not (TimeLine.FDataGroupVertSplitInnered) and
     not (TimeLine.FCompVertSplitInnered) and
     not (TimeLine.FCompHorzSplitInnered) then
    if (TimeLine.FLeftClicked) and (Button = mbLeft) and (PtInRect(ClientRect, Point(X, Y))) then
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
//  inherited;
  Message.Result := 1;
exit;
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

  if Assigned(TimeLine.FOnAudioTrackOutputEvent) then
    TimeLine.FOnAudioTrackOutputEvent(TimeLine, Index, Value);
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

{ TDataCompositionBar }

constructor TDataCompositionBar.Create(AGroupBar: TGroupBar; AIndex: Integer);
begin
  inherited Create(AGroupBar, AIndex);

  FTrackOutputButton.Picture.Bitmap.LoadFromResourceName(HInstance, 'TRACKOUTPUT_VIDEO_ENABLE');

  FDisplayButton.EnableBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_VIDEO_HEADONLY_ENABLE');
  FDisplayButton.OverBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_VIDEO_HEADONLY_OVER');
  FDisplayButton.DownBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_VIDEO_HEADONLY_DOWN');
  FDisplayButton.DisableBitmap.Bitmap.LoadFromResourceName(HInstance, 'DISP_VIDEO_HEADONLY_DISABLE');
  FDisplayButton.Picture.Assign(FDisplayButton.EnableBitmap);
end;

destructor TDataCompositionBar.Destroy;
//var
//  ItemIndex: Integer;
begin
{  ItemIndex := TimeLine.VideoCompositionList.IndexOf(Self);
  if ItemIndex >= 0 then
    TimeLine.VideoCompositionList.Delete(ItemIndex); }

  inherited Destroy;
end;

procedure TDataCompositionBar.SetTrackOutput(Value: Boolean);
var
  ResName: String;
begin
  inherited;
  case FTrackOutput of
    True: ResName := 'TRACKOUTPUT_VIDEO_ENABLE';
    False: ResName := 'TRACKOUTPUT_VIDEO_DISABLE';
  end;
  FTrackOutputButton.Picture.Bitmap.LoadFromResourceName(HInstance, ResName);

  TimeLine.TimeZone.Repaint;
//      TimeLine.TimeZone.DrawVideoTrackOutput(TimeLine.TimeZone.Canvas);
//  TimeLine.ViewAreaRepaint;
end;

procedure TDataCompositionBar.SetDisplayStyle(Value: TDataDisplayStyle);
var
  ResName: String;
begin
  if FDisplayStyle <> Value then
  begin
    FDisplayStyle := Value;
    case Value of
      dsHeadOnly: ResName := 'DISP_VIDEO_HEADONLY';
      dsHeadTail: ResName := 'DISP_VIDEO_HEADTAIL';
      dsFrames: ResName := 'DISP_VIDEO_FRAMES';
      dsNameOnly: ResName := 'DISP_NAMEONLY';
    end;
    FDisplayButton.EnableBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'ENABLE']));
    FDisplayButton.OverBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'OVER']));
    FDisplayButton.DownBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'DOWN']));
    FDisplayButton.DisableBitmap.Bitmap.LoadFromResourceName(HInstance, Format('%s_%s', [ResName, 'DISABLE']));

    TimeLine.ViewAreaRepaint;
  end;
end;

procedure TDataCompositionBar.DisplayButtonClick(Sender: TObject);
begin
//  ShowMessage('1');
end;

procedure TDataCompositionBar.Paint;
begin
  inherited;
end;

{ TControlBar }

constructor TControlBar.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;

  FZoomBar := TWMTrackBar.Create(Self);
//  FZoomBar.Name := 'FZoomBar';
  FZoomBar.Parent := Self;
  FZoomBar.Min := 0;
  FZoomBar.Max := 100;
  FZoomBar.TransParent := False;
//  FZoomBar.Color := TimeLine.CompositionBarProperty.Color;
  FZoomBar.BarBorderEnableColor := $00232323;//$00AC7E61;
  FZoomBar.BarBorderDisableColor := clGray;
  FZoomBar.BarBorderWidth := 1;
  FZoomBar.BarEnable.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_ENABLE');
  FZoomBar.BarDisable.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_DISABLE');
  FZoomBar.BarProgress.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_PROGRESS');
  FZoomBar.Rail.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_RAIL');
  FZoomBar.OnChange := ZoomBarChange;

  FSliderPrevButton := TWMImageSpeedButton.Create(Self);
//  FSliderPrevButton.Name := 'FSliderPrevButton';
  FSliderPrevButton.Parent := Self;
  FSliderPrevButton.AutoSize := True;
  FSliderPrevButton.AllowAllUp := False;
  FSliderPrevButton.Transparent := True;
  FSliderPrevButton.Hint := '|' + LoadResString(@SSnapHint);
  FSliderPrevButton.CustomHint := FTimeLine.TimeLineHint;
  FSliderPrevButton.EnableBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_PREV_ENABLE');
  FSliderPrevButton.OverBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_PREV_OVER');
  FSliderPrevButton.DownBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_PREV_DOWN');
  FSliderPrevButton.DisableBitmap.Bitmap.LoadFromResourceName(HInstance, 'ZOOMBAR_PREV_DISABLE');
  FSliderPrevButton.Picture.Assign(FSliderPrevButton.EnableBitmap);
  FSliderPrevButton.Down := ATimeLine.TimeZoneProperty.Snap;
  FSliderPrevButton.OnClick := SliderPrevButtonClick;

  FSliderNextButton := TWMImageSpeedButton.Create(Self);
//  FSliderNextButton.Name := 'FSliderNextButton';
  FSliderNextButton.Parent := Self;
  FSliderNextButton.AutoSize := True;
  FSliderNextButton.AllowAllUp := False;
  FSliderNextButton.Transparent := True;
  FSliderNextButton.Hint := '|' + LoadResString(@SSnapHint);
  FSliderNextButton.CustomHint := FTimeLine.TimeLineHint;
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

  W := RectWidth(Rect) - FSliderPrevButton.Width - FSliderNextButton.Width - 4;
  H := RectHeight(Rect) - 5;
  L := Rect.Left + FSliderPrevButton.Width + 2;
  T := Rect.Top + 3;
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

{  Canvas.MoveTo(R.Left, R.Bottom - 1);
  Canvas.LineTo(R.Right, R.Bottom - 1); }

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
//  inherited;
  Message.Result := 1;
exit;
  Message.Result := 0;
end;

{ TScrollProperty }

constructor TScrollProperty.Create(AOwner: TWMTimeLine);
begin
  FTimeLine := AOwner;

  FColor := clBtnFace;
  FSize := ScrollDelta;
  FSizeExt := 0;

  FParentColor := True;
  FThumbColor := clSilver;
end;

destructor TScrollProperty.Destroy;
begin
  inherited;
end;

procedure TScrollProperty.Assign(Source: TPersistent);
begin
  if (Source is TScrollProperty) then
  begin
    Color := TScrollProperty(Source).Color;
    Size := TScrollProperty(Source).Size;
  end
  else inherited Assign(Source);
end;

procedure TScrollProperty.SetColor(AValue: TColor);
begin
  if (FColor <> AValue) then
  begin
    FColor := AValue;

    if (TimeLine <> nil) then
    begin
      with TimeLine do
      begin
        if (HorzScrollControl <> nil) then HorzScrollControl.Color := FColor;
        if (VideoVertScroll <> nil) then VideoVertScroll.Color := FColor;
        if (AudioVertScroll <> nil) then AudioVertScroll.Color := FColor;
        if (DataVertScroll <> nil) then DataVertScroll.Color := FColor;
      end;
    end;

    FParentColor := False;
  end;
end;

procedure TScrollProperty.SetParentColor(AValue: Boolean);
begin
  if (FParentColor <> AValue) then
  begin
    if (AValue) then Color := TimeLine.CompositionBarProperty.Color;

    FParentColor := AValue;
  end;
end;

procedure TScrollProperty.SetThumbColor(const AValue: TColor);
begin
  if (FThumbColor <> AValue) then
  begin
    FThumbColor := AValue;

    if (TimeLine <> nil) then
    begin
      with TimeLine do
      begin
        if (HorzScrollControl <> nil) then HorzScrollControl.ThumbColor := FThumbColor;
        if (VideoVertScroll <> nil) then VideoVertScroll.ThumbColor := FThumbColor;
        if (AudioVertScroll <> nil) then AudioVertScroll.ThumbColor := FThumbColor;
        if (DataVertScroll <> nil) then DataVertScroll.ThumbColor := FThumbColor;
      end;
    end;
  end;
end;

procedure TScrollProperty.SetSize(AValue: Integer);
begin
  if (FSize <> AValue) then
  begin
    if (AValue <= 0) then
      AValue := ScrollDelta;

    FSize := AValue;

{    if (TimeLine.ScrollType = ssMetro) then
    begin
      TimeLine.FHorzScrollWidth  := ScrollDelta;
      TimeLine.FHorzScrollHeight := FSize;

      TimeLine.FVertScrollWidth  := FSize;
      TimeLine.FVertScrollHeight := ScrollDelta;

//      TimeLine.FScrollExt := FSizeExt;
    end;

    TimeLine.UpdateScrollControl; }
    TimeLine.RecreateWnd;
  end;
end;

procedure TScrollProperty.SetSizeExt(AValue: Integer);
begin
  if (FSizeExt <> AValue) then
  begin
    if (AValue <= 0) then
      AValue := 0;

    FSizeExt := AValue;

    TimeLine.FScrollExt := FSizeExt;
    TimeLine.UpdateScrollControl;
  end;
end;

{ TScrollControl }

constructor TScrollControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FKind := sbVertical;

  FColor := clSilver;
  FSize := ScrollDelta;
  FSizeExt := 0;
  FDeltaSize := 0;

  FDownOnScroller := False;
  FDownPos := 0;
  FDownScrollPos := 0;

  FDownOnClient := False;

  FScrollRange := 0;
  FScrollExtra := 0;
  FScrollPosition := 0;
  FScrollPageSize := 0;

  Width := FSize;

  if (AOwner is TWinControl) then
    Parent := TWinControl(AOwner);

//  SetWindowPos(Handle, HWND_TOP, 0, 0, 0, 0,
//    SWP_NOMOVE or SWP_NOSIZE or SWP_FRAMECHANGED or SWP_NOACTIVATE);
end;

destructor TScrollControl.Destroy;
begin
  if (FRepeatTimer <> nil) then
    FreeAndNil(FRepeatTimer);

  inherited Destroy;
end;

function TScrollControl.GetTimeLine: TWMTimeLine;
begin
  Result := nil;
end;

function TScrollControl.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure TScrollControl.SetColor(const AValue: TColor);
begin
  if (AValue <> FColor) then
  begin
    FColor := AValue;
    Repaint;
  end;
end;

procedure TScrollControl.SetThumbColor(const AValue: TColor);
begin
  if (AValue <> FThumbColor) then
  begin
    FThumbColor := AValue;
    Repaint;
  end;
end;

procedure TScrollControl.SetScrollBarKind(const AValue: TScrollBarKind);
begin
  if (AValue <> FKind) then
  begin
    FKind := AValue;

    if (FKind = sbVertical) then
      Width := FSize
    else
      Height := FSize;

//    TimeLine.UpdateScrollControl;
    TimeLine.RecreateWnd;
  end;
end;

procedure TScrollControl.SetSize(const AValue: Integer);
begin
  if (AValue <> FSize) then
  begin
    FSize := AValue;

    if (FKind = sbVertical) then
      Width := FSize
    else
      Height := FSize;

//    TimeLine.UpdateScrollControl;
    TimeLine.RecreateWnd;
  end;
end;

procedure TScrollControl.SetScrollRange(const AValue: Integer);
begin
  if (AValue <> FScrollRange) then
  begin
    FScrollRange := AValue;

    TimeLine.UpdateScrollRange;
  end;
end;

procedure TScrollControl.SetScrollPosition(AValue: Integer);
var
  Form: TCustomForm;
  DeltaPosition: Integer;
begin
  if (csReading in TimeLine.ComponentState) then
    FScrollPosition := AValue
  else
  begin
    if (AValue > FCalcRange) then AValue := FCalcRange
    else if (AValue < 0) then AValue := 0;

    if (AValue <> FScrollPosition) then
    begin
      DeltaPosition := AValue - FScrollPosition;
      FScrollPosition := AValue;

      UpdateScrollPosition(DeltaPosition);

      if (csDesigning in TimeLine.ComponentState) then
      begin
        Form := GetParentForm(TimeLine, False);
        if (Form <> nil) and (Form.Designer <> nil) then Form.Designer.Modified;
      end;

      Repaint;
    end;
  end;
end;

procedure TScrollControl.UpdateScrollPosition(ADeltaPostion: Integer);
begin
  inherited;
end;

procedure TScrollControl.CalcAutoRange;
begin
  UpdateScrollRange(ScrollDelta);
end;

procedure TScrollControl.UpdateScrollRange(ADeltaSize: Integer);
var
  W: Integer;
  ExtraSize: Integer;
begin
  FDeltaSize := ADeltaSize;

  FScrollHeight := 0;
  FCalcRange := 0;

  if (FScrollRange > 0) then
  begin
//    FScrollRange := FScrollRange + FDeltaSize;

    if (Kind = sbVertical) then
      FScrollHeight := ClientHeight - 1//TimeLine.ClientHeight - FDeltaSize
    else
      FScrollHeight := ClientWidth - 1;//TimeLine.ClientWidth - TimeLine.CompositionBarProperty.Width - 2 - FDeltaSize;

    FCalcRange := FScrollRange - FScrollHeight;
    if (FCalcRange < 0) then FCalcRange := 0;

    if (FScrollHeight > 0) and (FScrollRange > FScrollHeight) then
    begin
//      FScrollPageSize := Round((FScrollHeight - TimeLine.CompositionBarProperty.Width - FDeltaSize) * ((FScrollHeight - TimeLine.CompositionBarProperty.Width - FDeltaSize) / (FScrollRange - TimeLine.CompositionBarProperty.Width - FDeltaSize)));
      FScrollPageSize := Round((FScrollHeight * FScrollHeight) / FScrollRange);

      if (FScrollPageSize < 20) {and (ScrollBox.AutoScroll)} then
      begin
        FScrollExtra := Round(((20 - FScrollPageSize{ + Size}) / FScrollHeight) * FScrollRange);
        FScrollRange := FScrollRange + FScrollExtra;

//      FScrollPageSize := Round(H * (H / FScrollRange));
        FScrollPageSize := 20;

        ExtraSize := Round(((FScrollRange - FScrollHeight - FScrollExtra) / FScrollRange) * FScrollHeight) - 1;

        if ((ExtraSize + FScrollPageSize) > FScrollHeight) then
          FScrollPageSize := FScrollHeight - ExtraSize;
      end
      else
        FScrollExtra := 0;

      if ((FScrollPosition + FScrollHeight) > FScrollRange) then
      begin
{        if (Kind = sbVertical) then
          ScrollByEx(0, (FScrollPosition + ScrollHeight - FScrollRange), True)
        else
          ScrollByEx((FScrollPosition + ScrollHeight - FScrollRange), 0, True);

        FScrollPosition := FScrollRange - ScrollHeight;  }

        SetScrollPosition(FScrollRange - FScrollHeight);
      end{
      else if ((FScrollPosition + FScrollPageSize) > FScrollRange) then
//        FScrollPosition := Max(0, FScrollRange - FScrollPageSize);
        SetScrollPosition(Max(0, FScrollRange - FScrollPageSize)); }
    end
    else
    begin
      if (FScrollPosition > 0) then
      begin
{        if (Kind = sbVertical) then
          ScrollByEx(0, FScrollPosition, True)
        else
          ScrollByEx(FScrollPosition, 0, True);  }
        SetScrollPosition(FScrollPosition);
      end;

//      FScrollPosition := 0;
      FScrollPageSize := 0;
    end;
  end;

  Repaint;
end;

procedure TScrollControl.ScrollByEx(DeltaX, DeltaY: Integer; AInvalidate: boolean);
var
  I: Integer;
  Control: TControl;
begin
  if (TimeLine <> nil) then
  begin
    with TimeLine do
    begin
      for I := 0 to ControlCount - 1 do
      begin
        Control := Controls[I];
        if (Control is TScrollControl) then continue;

         if not (Control is TWinControl) or (TWinControl(Control).Handle = 0) then
        begin
          Control.Left := Control.Left + DeltaX;
          Control.Top := Control.Top + DeltaY;
        end
        else
        begin
          with Control as TWinControl do
          begin
            SetWindowPos(Handle, HWND_TOPMOST, Left + DeltaX, Top + DeltaY,
              Width, Height, SWP_NOZORDER + SWP_NOACTIVATE);
          end;
        end;
      end;
//      Realign;

      Repaint;
    end;
  end;
end;

procedure TScrollControl.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  ScrollPos: Integer;

  Delta: integer;
begin
  inherited;

  if (TimeLine <> nil) and (ssLeft in Shift) then
  begin
    if (FDownOnScroller) and (FScrollRange > 0) then
    begin
      if (Kind = sbVertical) then
      begin
        Delta := Y - FDownPos;
        FDownPos := Y;
      end
      else
      begin
        Delta := X - FDownPos;
        FDownPos := X;
      end;

      FDownScrollPos := FDownScrollPos + Delta;

      ScrollPos := Round((FDownScrollPos / FScrollHeight) * FScrollRange);

      if (ScrollPos < 0) then
        ScrollPos := 0
      else if (ScrollPos > (FScrollRange - FScrollHeight - FScrollExtra)) then
        ScrollPos := FScrollRange - FScrollHeight - FScrollExtra;

      if (ScrollPos <> FScrollPosition) then
      begin
{        if (Kind = sbVertical) then
          ScrollByEx(0, -(ScrollPos - FScrollPosition), True)
        else
          ScrollByEx(-(ScrollPos - FScrollPosition), 0, True);

        FScrollPosition := ScrollPos;
        Repaint;}

        SetScrollPosition(ScrollPos);

//        GetParentForm(Self).Caption := Format('%d : %d: %d : %d', [FScrollPosition, H, FScrollRange, FScrollPageSize]);
      end;
    end;
  end;
end;

procedure TScrollControl.MouseDown(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
var
  APos: integer;
begin
  inherited;

  if (TimeLine <> nil) and (Button = mbLeft) then
  begin
    if (Kind = sbVertical) then
    begin
      APos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (Y >= APos) and (Y <= APos + FScrollPageSize) then
      begin
        FDownOnScroller := True;
        FDownPos := Y;
        FDownScrollPos := APos;
      end
      else
      begin
        FDownOnClient := True;
        PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(X, Y));

        if (FRepeatTimer = nil) then
          FRepeatTimer := TTimer.Create(Self);

        FRepeatTimer.OnTimer := TimerExpired;
        FRepeatTimer.Interval := ScrollInitRepeatPause;
        FRepeatTimer.Enabled  := True;
      end;
    end
    else
    begin
      APos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (X >= APos) and (X <= APos + FScrollPageSize) then
      begin
        FDownOnScroller := True;
        FDownPos := X;
        FDownScrollPos := APos;
      end
      else
      begin
        FDownOnClient := True;
        PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(X, Y));

        if (FRepeatTimer = nil) then
          FRepeatTimer := TTimer.Create(Self);

        FRepeatTimer.OnTimer := TimerExpired;
        FRepeatTimer.Interval := ScrollInitRepeatPause;
        FRepeatTimer.Enabled  := True;
      end;
    end;
  end;
end;

procedure TScrollControl.MouseUp(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
begin
  inherited;

  if (Button = mbLeft) then
  begin
    FDownOnScroller := false;
    FDownOnClient := False;

    if (FRepeatTimer <> nil) then
      FRepeatTimer.Enabled := False;
  end;
end;

procedure TScrollControl.Paint;
var
  APos: Integer;
begin
  if (TimeLine <> nil) and (FScrollRange > 0) then
  begin
    Canvas.Brush.Color := Color;
    Canvas.FillRect(ClientRect);

    Canvas.Pen.Color := ThumbColor;
    Canvas.Brush.Color := Canvas.Pen.Color;

    if (Kind = sbVertical) then
    begin
      APos := Round((FScrollPosition / FScrollRange) * (ClientHeight));
      Canvas.Rectangle(0, APos, FSize, APos + FScrollPageSize);
    end
    else
    begin
      APos := Round((FScrollPosition / FScrollRange) * ClientWidth);
      Canvas.Rectangle(APos, 0, APos + FScrollPageSize, FSize);
    end;
  end;
end;

procedure TScrollControl.CMMouseEnter(var Msg: TMessage);
begin
  inherited;

  if (FCalcRange > 0) and (FSizeExt > 0) then
  begin
    FSize := FSize + FSizeExt;
    if (FKind = sbVertical) then
    begin
      Width := FSize;
    end
    else
    begin
      Height := FSize;
    end;
  end;
end;

procedure TScrollControl.CMMouseLeave(var Msg: TMessage);
begin
  inherited;

  if (FCalcRange > 0) and (FSizeExt > 0) then
  begin
    FSize := FSize - FSizeExt;
    if (FSize <= 0) then FSize := 1;
    
    if (FKind = sbVertical) then
    begin
      Width := FSize;
    end
    else
    begin
      Height := FSize;
    end;
  end;
end;

procedure TScrollControl.TimerExpired(Sender: TObject);
var
  P: TPoint;
begin
  FRepeatTimer.Interval := ScrollRepeatPause;
  if (FDownOnClient) and (MouseCapture) then
  begin
    try
      GetCursorPos(P);
      P := ScreenToClient(P);
      PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(P.X, P.Y));
    except
      FRepeatTimer.Enabled := False;
      raise;
    end;
  end;
end;

procedure TScrollControl.WMRepeatScroll(var Message: TMessage);
var
  X, Y: Integer;
  YPos: integer;
  ScrollPos: Integer;

  Delta: integer;
begin
  inherited;

  ScrollPos := FScrollPosition;

  if (TimeLine <> nil) and (FDownOnClient) and (FScrollRange > 0) then
  begin
    X := LoWord(Message.LParam);
    Y := HiWord(Message.LParam);

    if (Kind = sbVertical) then
    begin
      YPos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (Y >= 0) and (Y < FScrollHeight) and
         (not ((Y >= YPos) and (Y <= YPos + FScrollPageSize))) then
      begin
        if (Y < YPos) then
          Delta := YPos - FScrollPageSize
        else
          Delta := YPos + FScrollPageSize;

        ScrollPos := Round((Delta / FScrollHeight) * FScrollRange);
      end;
    end
    else
    begin
      YPos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (X >= 0) and (X < FScrollHeight) and
         (not ((X >= YPos) and (X <= YPos + FScrollPageSize))) then
      begin
        if (X < YPos) then
          Delta := YPos - FScrollPageSize
        else
          Delta := YPos + FScrollPageSize;

        ScrollPos := Round((Delta / FScrollHeight) * FScrollRange);
      end;
    end;

    if (ScrollPos < 0) then
      ScrollPos := 0
    else if (ScrollPos > (FScrollRange - FScrollHeight - FScrollExtra)) then
      ScrollPos := FScrollRange - FScrollHeight - FScrollExtra;

    if (ScrollPos <> FScrollPosition) then
    begin
{          ScrollByEx(0, -(ScrollPos - FScrollPosition), True);

      FScrollPosition := ScrollPos;
      Repaint; }

      SetScrollPosition(ScrollPos);

//        GetParentForm(Self).Caption := Format('%d : %d: %d : %d', [FScrollPosition, H, FScrollRange, FScrollPageSize]);
    end;
  end;
end;

procedure TScrollControl.WMEraseBkgnd(var Message: TWmEraseBkgnd);
begin
//  Message.Result := 1;
  inherited;
end;

procedure TScrollControl.WMPaint(var Message: TWMPaint);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  dbl: boolean;
  p: TPoint;
  i: integer;
begin
  inherited;
  exit;
  if Assigned(Parent) then
  begin
    DC := Message.DC;
    if DC <> 0 then
    begin
      dbl := Parent.DoubleBuffered;
      {$IFDEF DELPHI_UNICODE}
      if (Parent is TCustomForm) then
      {$ENDIF}
        Parent.DoubleBuffered := false;

      i := SaveDC(DC);
      p := ClientOrigin;
      Windows.ScreenToClient(Parent.Handle, p);
      p.x := -p.x;
      p.y := -p.y;
      MoveWindowOrg(DC, p.x, p.y);
      SendMessage(Parent.Handle, WM_ERASEBKGND, DC, 0);
      SendMessage(Parent.Handle, WM_PAINT, DC, 0);
      //if (Parent is TAdvStringGrid) then
      //  (Parent as TAdvStringGrid).PaintCtrls(DC, nil);
      RestoreDC(DC, i);
      Parent.DoubleBuffered := dbl;
    end;
  end;

  if not FDoubleBuffered or (Message.DC <> 0) then
  begin
    if not (csCustomPaint in ControlState) and (ControlCount = 0) then
      inherited
    else
      PaintHandler(Message);
  end
  else
  begin
    DC := GetDC(0);
    MemBitmap := CreateCompatibleBitmap(DC, ClientRect.Right, ClientRect.Bottom);
    ReleaseDC(0, DC);
    MemDC := CreateCompatibleDC(0);
    OldBitmap := SelectObject(MemDC, MemBitmap);
    try
      DC := BeginPaint(Handle, PS);
      Perform(WM_ERASEBKGND, MemDC, 0);
      Message.DC := MemDC;
      WMPaint(Message);
      Message.DC := 0;
      BitBlt(DC, 0, 0, ClientRect.Right, ClientRect.Bottom, MemDC, 0, 0, SRCCOPY);
      EndPaint(Handle, PS);
    finally
      SelectObject(MemDC, OldBitmap);
      DeleteDC(MemDC);
      DeleteObject(MemBitmap);
    end;
  end;
end;

{ TVertScrollControl }

{constructor TVertScrollControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FColor := clSilver;
  FScrollWidth := 4;
end;

destructor TVertScrollControl.Destroy;
begin
  if (FRepeatTimer <> nil) then
    FreeAndNil(FRepeatTimer);

  inherited Destroy;
end;

function TVertScrollControl.Group: TGroup;
begin
  Result := nil;
  if (Assigned(Parent)) and (Parent is TGroup) then
    Result := (Parent as TGroup);
end;

procedure TVertScrollControl.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  delta, nr: integer;
begin
  inherited;

  if (Group <> nil) and (ssLeft in Shift) then
  begin
    if (FDownOnScroller) then
    begin
      delta := FDownScrollPos + Y - FDownPos;

      if ((delta + FDownScrollSize) > Height) then
        delta := Height - FDownScrollSize;

      nr := Trunc(((delta) / Height) * (FScrollMax - FScrollMin));

      if (nr < FScrollMin) then nr := FScrollMin
      else if (nr > FScrollMax) then nr := FScrollMax;

      FScrollPos := nr;

      Group.AdjustComposition;
      Group.FGroupBar.AdjustComposition;

      Repaint;
    end;
  end;
end;

procedure TVertScrollControl.MouseDown(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
var
  APos,ASize: integer;
begin
  inherited;

  if (Group <> nil) and (Button = mbLeft) then
  begin
    GetScrollPos(APos, ASize);

    if (Y >= APos) and (Y <= APos + ASize) then
    begin
      FDownOnScroller := true;
      FDownPos := Y;
      FDownScrollPos := APos;
    end
    else
    begin
      FDownOnClient := True;
      PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(X, Y));

      if (FRepeatTimer = nil) then
        FRepeatTimer := TTimer.Create(Self);

      FRepeatTimer.OnTimer := TimerExpired;
      FRepeatTimer.Interval := ScrollInitRepeatPause;
      FRepeatTimer.Enabled  := True;
    end;
  end;
end;

procedure TVertScrollControl.MouseUp(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
begin
  inherited;

  if (Button = mbLeft) then
  begin
    FDownOnScroller := false;
    FDownOnClient := False;

    if (FRepeatTimer <> nil) then
      FRepeatTimer.Enabled := False;
  end;
end;

function TVertScrollControl.GetScrollSize: integer;
begin
  Result := 0;

  Result := Height;
end;

function TVertScrollControl.GetScrollOffset: integer;
begin
  Result := 0;
end;

procedure TVertScrollControl.GetScrollPos(var APos,ASize: integer);
var
  sz: integer;
  perc,stop: double;
begin
  APos := 0;
  ASize := 0;

  if (Group = nil) then exit;

  if (FScrollMin >= FScrollMax) then exit;

  sz := GetScrollSize;

  perc := (Height / (FScrollMax - FScrollMin));
  stop := (FScrollPos / (FScrollMax - FScrollMin));

  APos := Trunc(stop * sz) + GetScrollOffset;
  ASize := Trunc(perc * sz);

  if (ASize < 20) then
    ASize := 20;

  if ((APos + ASize) > Height) then
    APos := Height - ASize;

  FDownScrollSize := ASize;
end;

procedure TVertScrollControl.Paint;
var
  hght,vstop: integer;
begin

  if (Group = nil) then exit;

  GetScrollPos(vstop,hght);

  Canvas.Brush.Color := Group.Color;
  Canvas.FillRect(ClientRect);

  Canvas.Pen.Color := FColor;
  Canvas.Brush.Color := Canvas.Pen.Color;

  if (Height < (FScrollMax - FScrollMin)) then
    Canvas.Rectangle(0, vstop, FScrollWidth,vstop + hght);
end;

procedure TVertScrollControl.SetColor(const AValue: TColor);
begin
  if (AValue <> FColor) then
  begin
    FColor := AValue;
    Invalidate;
  end;
end;

procedure TVertScrollControl.TimerExpired(Sender: TObject);
var
  P: TPoint;
begin
  FRepeatTimer.Interval := ScrollRepeatPause;
  if (FDownOnClient) and (MouseCapture) then
  begin
    try
      GetCursorPos(P);
      P := ScreenToClient(P);
      PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(P.X, P.Y));
    except
      FRepeatTimer.Enabled := False;
      raise;
    end;
  end;
end;

procedure TVertScrollControl.WMRepeatScroll(var Message: TMessage);
var
  delta, nr: integer;

  APos,ASize: integer;
  X, Y: Integer;
begin
  inherited;

  if (Group <> nil) and (FDownOnClient) then
  begin
    GetScrollPos(APos, ASize);

    X := LoWord(Message.LParam);
    Y := HiWord(Message.LParam);

    if (Y >= 0) and (Y < Height) and
       (not ((Y >= APos) and (Y <= APos + ASize))) then
    begin
      if (Y < APos) then
        nr := FScrollPos - Height
      else
        nr := FScrollPos + Height;

      delta := Trunc((ASize / Height) * (FScrollMax - FScrollMin));

      if (nr < FScrollMin) then nr := FScrollMin
      else if (nr > (FScrollMax - delta)) then
        nr := FScrollMax - delta;

      FScrollPos := nr;

      Group.AdjustComposition;
      Group.FGroupBar.AdjustComposition;

      Repaint;
    end;
  end;
end;

procedure TVertScrollControl.WMEraseBkgnd(var Message: TWmEraseBkgnd);
begin
//  Message.Result := 1;
  inherited;
end;

procedure TVertScrollControl.WMPaint(var Message: TWMPaint);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  dbl: boolean;
  p: TPoint;
  i: integer;
begin
  if Assigned(Parent) then
  begin
    DC := Message.DC;
    if DC <> 0 then
    begin
      dbl := Parent.DoubleBuffered;
      {$IFDEF DELPHI_UNICODE}
{      if (Parent is TCustomForm) then
      {$ENDIF}
{        Parent.DoubleBuffered := false;

      i := SaveDC(DC);
      p := ClientOrigin;
      Windows.ScreenToClient(Parent.Handle, p);
      p.x := -p.x;
      p.y := -p.y;
      MoveWindowOrg(DC, p.x, p.y);
      SendMessage(Parent.Handle, WM_ERASEBKGND, DC, 0);
      SendMessage(Parent.Handle, WM_PAINT, DC, 0);
      //if (Parent is TAdvStringGrid) then
      //  (Parent as TAdvStringGrid).PaintCtrls(DC, nil);
      RestoreDC(DC, i);
      Parent.DoubleBuffered := dbl;
    end;
  end;

  if not FDoubleBuffered or (Message.DC <> 0) then
  begin
    if not (csCustomPaint in ControlState) and (ControlCount = 0) then
      inherited
    else
      PaintHandler(Message);
  end
  else
  begin
    DC := GetDC(0);
    MemBitmap := CreateCompatibleBitmap(DC, ClientRect.Right, ClientRect.Bottom);
    ReleaseDC(0, DC);
    MemDC := CreateCompatibleDC(0);
    OldBitmap := SelectObject(MemDC, MemBitmap);
    try
      DC := BeginPaint(Handle, PS);
      Perform(WM_ERASEBKGND, MemDC, 0);
      Message.DC := MemDC;
      WMPaint(Message);
      Message.DC := 0;
      BitBlt(DC, 0, 0, ClientRect.Right, ClientRect.Bottom, MemDC, 0, 0, SRCCOPY);
      EndPaint(Handle, PS);
    finally
      SelectObject(MemDC, OldBitmap);
      DeleteDC(MemDC);
      DeleteObject(MemBitmap);
    end;
  end;
end; }

function TVertScrollControl.GetGroup: TGroup;
begin
  Result := nil;
  if (Assigned(Parent)) and (Parent is TGroup) then
    Result := (Parent as TGroup);
end;

function TVertScrollControl.GetTimeLine: TWMTimeLine;
begin
  inherited;

  if (Assigned(Group)) then
    Result := Group.TimeLine;
end;

procedure TVertScrollControl.CalcAutoRange;
begin
  FScrollRange := Group.GetCompositionHeight;

  inherited;
end;

procedure TVertScrollControl.UpdateScrollPosition(ADeltaPostion: Integer);
begin
  inherited;

  if (Group <> nil) then
  begin
    Group.UpdateVertScrollPosition(ADeltaPostion);
  end;
end;

{ THorzScrollControl }

{constructor THorzScrollControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FColor := clSilver;
  FScrollWidth := 4;
end;

destructor THorzScrollControl.Destroy;
begin
  if (FRepeatTimer <> nil) then
    FreeAndNil(FRepeatTimer);

  inherited Destroy;
end;

function THorzScrollControl.TimeLine: TWMTimeLine;
begin
  Result := nil;
  if (Assigned(Parent)) and (Parent is TWMTimeLine) then
    Result := (Parent as TWMTimeLine);
end;

procedure THorzScrollControl.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  delta, nr: integer;

  APos,ASize: integer;
begin
  inherited;

  if (TimeLine <> nil) and (ssLeft in Shift) then
  begin
    if (FDownOnScroller) then
    begin
      delta := FDownScrollPos + X - FDownPos;

      if ((delta + FDownScrollSize) > Width) then
        delta := Width - FDownScrollSize;

      nr := Round(((delta) / Width) * (FScrollMax - FScrollMin));

      if (nr < FScrollMin) then nr := FScrollMin
      else if (nr > FScrollMax) then nr := FScrollMax;

      FScrollPos := nr;

      TimeLine.VideoGroup.Repaint;
      TimeLine.AudioGroup.Repaint;
      TimeLine.DataGroup.Repaint;

      TimeLine.TimeZone.Repaint;

      Repaint;

      if (not TimeLine.FRailInnered) then TimeLine.DrawRail;

      TimeLine.FHorzScrolling := False;
    end;
  end;
end;

procedure THorzScrollControl.MouseDown(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
var
  APos,ASize: integer;
begin
  inherited;

  if (TimeLine <> nil) and (Button = mbLeft) then
  begin
    GetScrollPos(APos, ASize);

    if (X >= APos) and (X <= APos + ASize) then
    begin
      FDownOnScroller := true;
      FDownPos := X;
      FDownScrollPos := APos;
    end
    else
    begin
      FDownOnClient := True;
      PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(X, Y));

      if (FRepeatTimer = nil) then
        FRepeatTimer := TTimer.Create(Self);

      FRepeatTimer.OnTimer := TimerExpired;
      FRepeatTimer.Interval := ScrollInitRepeatPause;
      FRepeatTimer.Enabled  := True;
    end;
  end;
end;

procedure THorzScrollControl.MouseUp(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
begin
  inherited;

  if (Button = mbLeft) then
  begin
    FDownOnScroller := false;
    FDownOnClient := False;

    if (FRepeatTimer <> nil) then
      FRepeatTimer.Enabled := False;
  end;
end;

function THorzScrollControl.GetScrollSize: integer;
begin
  Result := 0;

  Result := Width;
end;

function THorzScrollControl.GetScrollOffset: integer;
begin
  Result := 0;
end;

procedure THorzScrollControl.GetScrollPos(var APos,ASize: integer);
var
  sz: integer;
  perc,stop: double;
begin
  APos := 0;
  ASize := 0;

  if (TimeLine = nil) then exit;

  if (FScrollMin >= FScrollMax) then exit;

  sz := GetScrollSize;

  perc := (Width / (FScrollMax - FScrollMin));
  stop := (FScrollPos / (FScrollMax - FScrollMin));

  APos := Trunc(stop * sz) + GetScrollOffset;
  ASize := Trunc(perc * sz);

  if (ASize < 20) then
    ASize := 20;

  if ((APos + ASize) > Width) then
    APos := Width - ASize;

  FDownScrollSize := ASize;
end;

procedure THorzScrollControl.Paint;
var
  hght,vstop: integer;
begin

  if (TimeLine = nil) then exit;

  GetScrollPos(vstop,hght);

  Canvas.Brush.Color := TimeLine.Color;
  Canvas.FillRect(ClientRect);

  Canvas.Pen.Color := FColor;
  Canvas.Brush.Color := Canvas.Pen.Color;

  if (Width < (FScrollMax - FScrollMin)) then
    Canvas.Rectangle(vstop, 0, vstop + hght, FScrollWidth);
end;

procedure THorzScrollControl.SetColor(const AValue: TColor);
begin
  if (AValue <> FColor) then
  begin
    FColor := AValue;
    Invalidate;
  end;
end;

function THorzScrollControl.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure THorzScrollControl.TimerExpired(Sender: TObject);
var
  P: TPoint;
begin
  FRepeatTimer.Interval := ScrollRepeatPause;
  if (FDownOnClient) and (MouseCapture) then
  begin
    try
      GetCursorPos(P);
      P := ScreenToClient(P);
      PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(P.X, P.Y));
    except
      FRepeatTimer.Enabled := False;
      raise;
    end;
  end;
end;

procedure THorzScrollControl.WMRepeatScroll(var Message: TMessage);
var
  delta, nr: integer;

  APos,ASize: integer;
  X, Y: Integer;
begin
  inherited;

  if (TimeLine <> nil) and (FDownOnClient) then
  begin
    GetScrollPos(APos, ASize);

    X := LoWord(Message.LParam);
    Y := HiWord(Message.LParam);

    if (X >= 0) and (X < Width) and
       (not ((X >= APos) and (X <= APos + ASize))) then
    begin
      if (X < APos) then
        nr := FScrollPos - Width
      else
        nr := FScrollPos + Width;

      delta := Trunc((ASize / Width) * (FScrollMax - FScrollMin));

      if (nr < FScrollMin) then nr := FScrollMin
      else if (nr > (FScrollMax - delta)) then
        nr := FScrollMax - delta;

      FScrollPos := nr;

      TimeLine.VideoGroup.Repaint;
      TimeLine.AudioGroup.Repaint;
      TimeLine.DataGroup.Repaint;

      TimeLine.TimeZone.Repaint;

      Repaint;

      if (not TimeLine.FRailInnered) then TimeLine.DrawRail;

      TimeLine.FHorzScrolling := False;
    end;
  end;
end;

procedure THorzScrollControl.WMEraseBkgnd(var Message: TWmEraseBkgnd);
begin
//  Message.Result := 1;
  inherited;
end;

procedure THorzScrollControl.WMPaint(var Message: TWMPaint);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  dbl: boolean;
  p: TPoint;
  i: integer;
begin
  if Assigned(Parent) then
  begin
    DC := Message.DC;
    if DC <> 0 then
    begin
      dbl := Parent.DoubleBuffered;
      {$IFDEF DELPHI_UNICODE} {
      if (Parent is TCustomForm) then
      {$ENDIF} {
        Parent.DoubleBuffered := false;

      i := SaveDC(DC);
      p := ClientOrigin;
      Windows.ScreenToClient(Parent.Handle, p);
      p.x := -p.x;
      p.y := -p.y;
      MoveWindowOrg(DC, p.x, p.y);
      SendMessage(Parent.Handle, WM_ERASEBKGND, DC, 0);
      SendMessage(Parent.Handle, WM_PAINT, DC, 0);
      //if (Parent is TAdvStringGrid) then
      //  (Parent as TAdvStringGrid).PaintCtrls(DC, nil);
      RestoreDC(DC, i);
      Parent.DoubleBuffered := dbl;
    end;
  end;

  if not FDoubleBuffered or (Message.DC <> 0) then
  begin
    if not (csCustomPaint in ControlState) and (ControlCount = 0) then
      inherited
    else
      PaintHandler(Message);
  end
  else
  begin
    DC := GetDC(0);
    MemBitmap := CreateCompatibleBitmap(DC, ClientRect.Right, ClientRect.Bottom);
    ReleaseDC(0, DC);
    MemDC := CreateCompatibleDC(0);
    OldBitmap := SelectObject(MemDC, MemBitmap);
    try
      DC := BeginPaint(Handle, PS);
      Perform(WM_ERASEBKGND, MemDC, 0);
      Message.DC := MemDC;
      WMPaint(Message);
      Message.DC := 0;
      BitBlt(DC, 0, 0, ClientRect.Right, ClientRect.Bottom, MemDC, 0, 0, SRCCOPY);
      EndPaint(Handle, PS);
    finally
      SelectObject(MemDC, OldBitmap);
      DeleteDC(MemDC);
      DeleteObject(MemBitmap);
    end;
  end;
end; }

{constructor THorzScrollControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FKind := sbVertical;

  FColor := clSilver;
  FSize := ScrollDelta;
  FDeltaSize := ScrollDelta;

  FDownOnScroller := False;
  FDownPos := 0;
  FDownScrollPos := 0;

  FDownOnClient := False;

  FScrollRange := 0;
  FScrollExtra := 0;
  FScrollPosition := 0;
  FScrollPageSize := 0;

  Width := FSize;

  if (AOwner is TWinControl) then
    Parent := TWinControl(AOwner);

//  SetWindowPos(Handle, HWND_TOP, 0, 0, 0, 0,
//    SWP_NOMOVE or SWP_NOSIZE or SWP_FRAMECHANGED or SWP_NOACTIVATE);
end;

destructor THorzScrollControl.Destroy;
begin
  if (FRepeatTimer <> nil) then
    FreeAndNil(FRepeatTimer);

  inherited Destroy;
end;

function THorzScrollControl.GetTimeLine: TWMTimeLine;
begin
  Result := nil;
  if (Assigned(Parent)) and (Parent is TWMTimeLine) then
    Result := (Parent as TWMTimeLine);
end;

function THorzScrollControl.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure THorzScrollControl.SetColor(const AValue: TColor);
begin
  if (AValue <> FColor) then
  begin
    FColor := AValue;
    Repaint;
  end;
end;

procedure THorzScrollControl.SetThumbColor(const AValue: TColor);
begin
  if (AValue <> FThumbColor) then
  begin
    FThumbColor := AValue;
    Repaint;
  end;
end;

procedure THorzScrollControl.SetScrollBarKind(const AValue: TScrollBarKind);
begin
  if (AValue <> FKind) then
  begin
    FKind := AValue;

    if (FKind = sbVertical) then
      Width := FSize
    else
      Height := FSize;

    TimeLine.UpdateScrollControl;
  end;
end;

procedure THorzScrollControl.SetSize(const AValue: Integer);
begin
  if (AValue <> FSize) then
  begin
    FSize := AValue;

    if (FKind = sbVertical) then
      Width := FSize
    else
      Height := FSize;

    TimeLine.UpdateScrollControl;
  end;
end;

procedure THorzScrollControl.SetScrollRange(const AValue: Integer);
begin
  if (AValue <> FScrollRange) then
  begin
    FScrollRange := AValue;

    TimeLine.UpdateScrollRange;
  end;
end;

procedure THorzScrollControl.SetScrollPosition(AValue: Integer);
var
  Form: TCustomForm;
  DeltaPosition: Integer;
begin
  if (csReading in TimeLine.ComponentState) then
    FScrollPosition := AValue
  else
  begin
    if (AValue > FCalcRange) then AValue := FCalcRange
    else if (AValue < 0) then AValue := 0;

    if (AValue <> FScrollPosition) then
    begin
      DeltaPosition := AValue - FScrollPosition;
      FScrollPosition := AValue;

      UpdateScrollPosition(DeltaPosition);

      if (csDesigning in TimeLine.ComponentState) then
      begin
        Form := GetParentForm(TimeLine, False);
        if (Form <> nil) and (Form.Designer <> nil) then Form.Designer.Modified;
      end;

      Repaint;
    end;
  end;
end;

procedure THorzScrollControl.CalcAutoRange;
var
  I: Integer;
  NewRange: Integer;
  AlignMargin: Integer;

  ScrollHeight: Integer;
  ExtraSize: Integer;

  procedure CalcVert(Control: TControl);
  begin
    if (Control.Visible) and (not (Control is THorzScrollControl)) then
      case Control.Align of
        alTop, alNone:
          if (Control.Align = alTop) or (Control.Anchors * [akTop, akBottom] = [akTop]) then
            FScrollRange := Max(FScrollRange, FScrollPosition + Control.Top + Control.Height);
        alBottom: Inc(AlignMargin, Control.Height);
      end;
  end;

  procedure CalcHorz(Control: TControl);
  begin
    if (Control.Visible) and (not (Control is THorzScrollControl)) then
      case Control.Align of
        alLeft, alNone:
          if (Control.Align = alLeft) or (Control.Anchors * [akLeft, akRight] = [akLeft]) then
            FScrollRange := Max(FScrollRange, FScrollPosition + Control.Left + Control.Width);
        alRight: Inc(AlignMargin, Control.Width);
      end;
  end;

begin
  FScrollRange := 0;
  with TimeLine.TimeZoneProperty do
    if ((ClientWidth) < Trunc((FFrameCount / FFrameSkip) * FFrameGap)) then
    begin
      FScrollRange := Trunc((FrameCount / FrameSkip) * FrameGap);
    end;

  UpdateScrollRange(ScrollDelta);
end;

procedure THorzScrollControl.UpdateScrollRange(ADeltaSize: Integer);
var
  W: Integer;
  ExtraSize: Integer;
begin
  FDeltaSize := ADeltaSize;

  FScrollHeight := 0;
  FCalcRange := 0;

  if (FScrollRange > 0) then
  begin
//    FScrollRange := FScrollRange + FDeltaSize;

    if (Kind = sbVertical) then
      FScrollHeight := TimeLine.ClientHeight - FDeltaSize
    else
      FScrollHeight := ClientWidth - 1;//TimeLine.ClientWidth - TimeLine.CompositionBarProperty.Width - 2 - FDeltaSize;

    FCalcRange := FScrollRange - FScrollHeight;
    if (FCalcRange < 0) then FCalcRange := 0;

    if (FScrollHeight > 0) and (FScrollRange > FScrollHeight) then
    begin
//      FScrollPageSize := Round((FScrollHeight - TimeLine.CompositionBarProperty.Width - FDeltaSize) * ((FScrollHeight - TimeLine.CompositionBarProperty.Width - FDeltaSize) / (FScrollRange - TimeLine.CompositionBarProperty.Width - FDeltaSize)));
      FScrollPageSize := Round((FScrollHeight * FScrollHeight) / FScrollRange);

      if (FScrollPageSize < 20) then
      begin
        FScrollExtra := Round(((20 - FScrollPageSize) / FScrollHeight) * FScrollRange);
        FScrollRange := FScrollRange + FScrollExtra;

//      FScrollPageSize := Round(H * (H / FScrollRange));
        FScrollPageSize := 20;

        ExtraSize := Round(((FScrollRange - FScrollHeight - FScrollExtra) / FScrollRange) * FScrollHeight);

        if ((ExtraSize + FScrollPageSize) > FScrollHeight) then
          FScrollPageSize := FScrollHeight - ExtraSize;
      end
      else
        FScrollExtra := 0;

      if ((FScrollPosition + FScrollHeight) > FScrollRange) then
      begin
        SetScrollPosition(FScrollRange - FScrollHeight);
      end{
      else if ((FScrollPosition + FScrollPageSize) > FScrollRange) then
//        FScrollPosition := Max(0, FScrollRange - FScrollPageSize);
        SetScrollPosition(Max(0, FScrollRange - FScrollPageSize));
    end
    else
    begin
      if (FScrollPosition > 0) then
      begin
        SetScrollPosition(0);
      end;

//      FScrollPosition := 0;
      FScrollPageSize := 0;
    end;
  end;

  Repaint;
end;

procedure THorzScrollControl.UpdateScrollPosition(ADeltaPostion: Integer);
begin
  inherited;

  if (TimeLine <> nil) then
  begin
    with TimeLine do
    begin
      FHorzScrolling := True;

      if DragTracking then
      begin
        if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
          DrawDragLinePrev;

        Dec(FDragSourcePoint.X, ADeltaPostion);
        Dec(FDragXPos, ADeltaPostion);

        FDragHotSpotX := 0;
        FDragSaveHotSpotX := 0;
          DrawRailPrev;
        if FDragImage <> nil then
        begin
          FDragImage.HideDragImage;
        end;
        FDragScrolled := True;
      end;

      if DragSelecting then
      begin
        DrawDragSelectRect;
        Dec(FDragSelectRect.Left, ADeltaPostion);
        DragTrackSelect(FDragSelectMode);
      end;

      if TrimTracking then
      begin
        if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> 0) then
          DrawDragLinePrev;
        Dec(FDragSourcePoint.X, ADeltaPostion);
        Dec(FDragXPos, ADeltaPostion);

        FDragHotSpotX := 0;
        FDragSaveHotSpotX := 0;
      end;

      if TrimTransitioning then
      begin
        Dec(FDragSourcePoint.X, ADeltaPostion);
      end;

//    FScrollPosition := AValue;
//          FScrollPos := NewPos;

      VideoGroup.Repaint;
      AudioGroup.Repaint;
      DataGroup.Repaint;

      TimeZone.Repaint;

      if (not FRailInnered) then DrawRail;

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
  //      DrawRailNext;
        if FDragImage <> nil then
        begin
  //        FDragImage.ShowDragImage;
  //        FDragStart := True;
        end;
  //        DrawRailNext;
      end;

      FHorzScrolling := False;

    end;
  end;
end;

procedure THorzScrollControl.ScrollByEx(DeltaX, DeltaY: Integer; AInvalidate: boolean);
var
  I: Integer;
  Control: TControl;
begin
  if (TimeLine <> nil) then
  begin
    with TimeLine do
    begin
      for I := 0 to ControlCount - 1 do
      begin
        Control := Controls[I];
        if (Control is THorzScrollControl) then continue;

         if not (Control is TWinControl) or (TWinControl(Control).Handle = 0) then
        begin
          Control.Left := Control.Left + DeltaX;
          Control.Top := Control.Top + DeltaY;
        end
        else
        begin
          with Control as TWinControl do
          begin
            SetWindowPos(Handle, HWND_TOPMOST, Left + DeltaX, Top + DeltaY,
              Width, Height, SWP_NOZORDER + SWP_NOACTIVATE);
          end;
        end;
      end;
//      Realign;

      Repaint;
    end;
  end;
end;

procedure THorzScrollControl.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  ScrollPos: Integer;

  Delta: integer;
begin
  inherited;

  if (TimeLine <> nil) and (ssLeft in Shift) then
  begin
    if (FDownOnScroller) and (FScrollRange > 0) then
    begin
      if (Kind = sbVertical) then
      begin
        Delta := Y - FDownPos;
        FDownPos := Y;
      end
      else
      begin
        Delta := X - FDownPos;
        FDownPos := X;
      end;

      FDownScrollPos := FDownScrollPos + Delta;

      ScrollPos := Round((FDownScrollPos / FScrollHeight) * FScrollRange);

      if (ScrollPos < 0) then
        ScrollPos := 0
      else if (ScrollPos > (FScrollRange - FScrollHeight - FScrollExtra)) then
        ScrollPos := FScrollRange - FScrollHeight - FScrollExtra;

      if (ScrollPos <> FScrollPosition) then
      begin
        SetScrollPosition(ScrollPos);

//        GetParentForm(Self).Caption := Format('%d : %d: %d : %d', [FScrollPosition, H, FScrollRange, FScrollPageSize]);
      end;
    end;
  end;
end;

procedure THorzScrollControl.MouseDown(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
var
  APos: integer;
begin
  inherited;

  if (TimeLine <> nil) and (Button = mbLeft) then
  begin
    if (Kind = sbVertical) then
    begin
      APos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (Y >= APos) and (Y <= APos + FScrollPageSize) then
      begin
        FDownOnScroller := True;
        FDownPos := Y;
        FDownScrollPos := APos;
      end
      else
      begin
        FDownOnClient := True;
        PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(X, Y));

        if (FRepeatTimer = nil) then
          FRepeatTimer := TTimer.Create(Self);

        FRepeatTimer.OnTimer := TimerExpired;
        FRepeatTimer.Interval := ScrollInitRepeatPause;
        FRepeatTimer.Enabled  := True;
      end;
    end
    else
    begin
      APos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (X >= APos) and (X <= APos + FScrollPageSize) then
      begin
        FDownOnScroller := True;
        FDownPos := X;
        FDownScrollPos := APos;
      end
      else
      begin
        FDownOnClient := True;
        PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(X, Y));

        if (FRepeatTimer = nil) then
          FRepeatTimer := TTimer.Create(Self);

        FRepeatTimer.OnTimer := TimerExpired;
        FRepeatTimer.Interval := ScrollInitRepeatPause;
        FRepeatTimer.Enabled  := True;
      end;
    end;
  end;
end;

procedure THorzScrollControl.MouseUp(Button:TMouseButton; Shift:TShiftState; X,Y:Integer);
begin
  inherited;

  if (Button = mbLeft) then
  begin
    FDownOnScroller := false;
    FDownOnClient := False;

    if (FRepeatTimer <> nil) then
      FRepeatTimer.Enabled := False;
  end;
end;

procedure THorzScrollControl.Paint;
var
  APos: Integer;
begin
  if (TimeLine <> nil) and (FScrollRange > 0) then
  begin
    Canvas.Brush.Color := Color;
    Canvas.FillRect(ClientRect);

    Canvas.Pen.Color := ThumbColor;
    Canvas.Brush.Color := Canvas.Pen.Color;

    if (Kind = sbVertical) then
    begin
      APos := Round((FScrollPosition / FScrollRange) * (ClientHeight));
      Canvas.Rectangle(0, APos, FSize, APos + FScrollPageSize);
    end
    else
    begin
      APos := Round((FScrollPosition / FScrollRange) * ClientWidth);
      Canvas.Rectangle(APos, 0, APos + FScrollPageSize, FSize);
    end;
  end;
end;

procedure THorzScrollControl.TimerExpired(Sender: TObject);
var
  P: TPoint;
begin
  FRepeatTimer.Interval := ScrollRepeatPause;
  if (FDownOnClient) and (MouseCapture) then
  begin
    try
      GetCursorPos(P);
      P := ScreenToClient(P);
      PostMessage(Handle, WM_REPEATSCROLL, WParam(MK_LBUTTON), MakeLParam(P.X, P.Y));
    except
      FRepeatTimer.Enabled := False;
      raise;
    end;
  end;
end;

procedure THorzScrollControl.WMRepeatScroll(var Message: TMessage);
var
  X, Y: Integer;
  YPos: integer;
  ScrollPos: Integer;

  Delta: integer;
begin
  inherited;

  ScrollPos := FScrollPosition;

  if (TimeLine <> nil) and (FDownOnClient) and (FScrollRange > 0) then
  begin
    X := LoWord(Message.LParam);
    Y := HiWord(Message.LParam);

    if (Kind = sbVertical) then
    begin
      YPos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (Y >= 0) and (Y < FScrollHeight) and
         (not ((Y >= YPos) and (Y <= YPos + FScrollPageSize))) then
      begin
        if (Y < YPos) then
          Delta := YPos - FScrollPageSize
        else
          Delta := YPos + FScrollPageSize;

        ScrollPos := Round((Delta / FScrollHeight) * FScrollRange);
      end;
    end
    else
    begin
      YPos := Round((FScrollPosition / FScrollRange) * FScrollHeight);

      if (X >= 0) and (X < FScrollHeight) and
         (not ((X >= YPos) and (X <= YPos + FScrollPageSize))) then
      begin
        if (X < YPos) then
          Delta := YPos - FScrollPageSize
        else
          Delta := YPos + FScrollPageSize;

        ScrollPos := Round((Delta / FScrollHeight) * FScrollRange);
      end;
    end;

    if (ScrollPos < 0) then
      ScrollPos := 0
    else if (ScrollPos > (FScrollRange - FScrollHeight - FScrollExtra)) then
      ScrollPos := FScrollRange - FScrollHeight - FScrollExtra;

    if (ScrollPos <> FScrollPosition) then
    begin
      SetScrollPosition(ScrollPos);

//        GetParentForm(Self).Caption := Format('%d : %d: %d : %d', [FScrollPosition, H, FScrollRange, FScrollPageSize]);
    end;
  end;
end;

procedure THorzScrollControl.WMEraseBkgnd(var Message: TWmEraseBkgnd);
begin
//  Message.Result := 1;
  inherited;
end;

procedure THorzScrollControl.WMPaint(var Message: TWMPaint);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  dbl: boolean;
  p: TPoint;
  i: integer;
begin
  if Assigned(Parent) then
  begin
    DC := Message.DC;
    if DC <> 0 then
    begin
      dbl := Parent.DoubleBuffered;
      {$IFDEF DELPHI_UNICODE}
{      if (Parent is TCustomForm) then
      {$ENDIF}
{        Parent.DoubleBuffered := false;

      i := SaveDC(DC);
      p := ClientOrigin;
      Windows.ScreenToClient(Parent.Handle, p);
      p.x := -p.x;
      p.y := -p.y;
      MoveWindowOrg(DC, p.x, p.y);
      SendMessage(Parent.Handle, WM_ERASEBKGND, DC, 0);
      SendMessage(Parent.Handle, WM_PAINT, DC, 0);
      //if (Parent is TAdvStringGrid) then
      //  (Parent as TAdvStringGrid).PaintCtrls(DC, nil);
      RestoreDC(DC, i);
      Parent.DoubleBuffered := dbl;
    end;
  end;

  if not FDoubleBuffered or (Message.DC <> 0) then
  begin
    if not (csCustomPaint in ControlState) and (ControlCount = 0) then
      inherited
    else
      PaintHandler(Message);
  end
  else
  begin
    DC := GetDC(0);
    MemBitmap := CreateCompatibleBitmap(DC, ClientRect.Right, ClientRect.Bottom);
    ReleaseDC(0, DC);
    MemDC := CreateCompatibleDC(0);
    OldBitmap := SelectObject(MemDC, MemBitmap);
    try
      DC := BeginPaint(Handle, PS);
      Perform(WM_ERASEBKGND, MemDC, 0);
      Message.DC := MemDC;
      WMPaint(Message);
      Message.DC := 0;
      BitBlt(DC, 0, 0, ClientRect.Right, ClientRect.Bottom, MemDC, 0, 0, SRCCOPY);
      EndPaint(Handle, PS);
    finally
      SelectObject(MemDC, OldBitmap);
      DeleteDC(MemDC);
      DeleteObject(MemBitmap);
    end;
  end;
end; }

function THorzScrollControl.GetTimeLine: TWMTimeLine;
begin
  inherited;

  if (Assigned(Parent)) and (Parent is TWMTimeLine) then
    Result := (Parent as TWMTimeLine);
end;

procedure THorzScrollControl.CalcAutoRange;
begin
  FScrollRange := 0;
  with TimeLine.TimeZoneProperty do
    if ((ClientWidth) < Trunc((FFrameCount / FFrameSkip) * FFrameGap){ * 2}) then
    begin
      FScrollRange := Trunc((FrameCount / FrameSkip) * FrameGap);
    end;

  inherited;
end;

procedure THorzScrollControl.UpdateScrollPosition(ADeltaPosition: Integer);
begin
  inherited;

  if (TimeLine <> nil) then
  begin
    TimeLine.UpdateHorzScrollPosition(ADeltaPosition);
  end;
end;

procedure THorzScrollControl.UpdateTopPosition;
begin
  if (TimeLine <> nil) then
  begin
    Top := TimeLine.ClientHeight - Height - 1;
  end;
end;

procedure THorzScrollControl.CMMouseEnter(var Msg: TMessage);
begin
  inherited;

  UpdateTopPosition;
end;

procedure THorzScrollControl.CMMouseLeave(var Msg: TMessage);
begin
  inherited;

  UpdateTopPosition;
end;

{ THorzScrollBar }

constructor THorzScrollBar.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;
end;

destructor THorzScrollBar.Destroy;
begin
  inherited Destroy;
end;

procedure THorzScrollBar.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or WS_HSCROLL;
end;

function THorzScrollBar.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure THorzScrollBar.Paint;
begin
  inherited;
end;

procedure THorzScrollBar.WMHScroll(var Message: TWMHScroll);
begin
  inherited;
  TimeLine.WMHScroll(Message);
end;

procedure THorzScrollBar.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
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
  NewPos, NewSize: Longint;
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
    if (not (FRailInnered) or not (FClickMoved)) and
       not (FDragSelecting) and
       not (FDragTracking) and not (FTrimTracking) and
       not (FTrimTransitioning) then exit;

    LXPos := CompositionBarProperty.Width + HORZSCROLL_DETECT_SIZE;// + 5;
    RXPos := TimeLine.ClientWidth - FVertScrollWidth - HORZSCROLL_DETECT_SIZE;// - 5;

    GetCursorPos(P);
    P := TimeLine.ScreenToClient(P);

    if (P.Y < 0) or (P.Y > ClientHeight) then exit;
    if (P.X >= LXPos) and (P.X < RXPos) then exit;

    if (ScrollType = ssMetro) and (FHorzScrollControl <> nil) then
    begin
      with HorzScrollControl do
      begin
        if (FScrollRange <= 0) then exit;

        NewPos := FScrollPosition;
  //  GetParentForm(TimeLine).Caption := IntToStr(NewPos);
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

        NewSize := Round((FScrollPageSize / (ClientWidth)) * (FScrollRange));

        if (NewPos < 0) then
          NewPos := 0
        else if (NewPos > FScrollRange) then
          NewPos := FScrollRange - NewSize;

        if (FScrollPosition = NewPos) then exit;

        SetScrollPosition(NewPos);
      end;
    end
    else
    begin
      with HorzScrollBar do
      begin
        if (FScrollRange = 0) then exit;

        SI.cbSize := sizeof(SI);
        SI.fMask := SIF_ALL;
        GetScrollInfo(Handle, SB_HORZ, SI);

        NewPos := FScrollPosition;
  //  GetParentForm(TimeLine).Caption := IntToStr(NewPos);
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

        if (NewPos < 0) then NewPos := 0;
        if (NewPos > FScrollRange - SI.nPage + 1) then NewPos := FScrollRange - SI.nPage + 1;

        if FScrollPosition = NewPos then exit;

        SubScrollLen := NewPos - FScrollPosition;
  //      FScrollPosition := NewPos;

  //    if not FRailInnered then
        SetScrollPos(Handle, SB_HORZ, NewPos, True);
        FScrollPosition := NewPos;

        UpdateHorzScrollPosition(SubScrollLen);
      end;
    end;
  end;
end;

{ TVideoVertScrollThread }

constructor TVideoVertScrollThread.Create(AOwner: TWMTimeLine; AScrollTerm: Integer);
begin
  FTimeLine := AOwner;
  FScrollTerm := AScrollTerm;

  FreeOnTerminate := False;
  inherited Create(True);
end;

destructor TVideoVertScrollThread.Destroy;
begin
  inherited Destroy;
end;

procedure TVideoVertScrollThread.Execute;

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
  end;
end;

procedure TVideoVertScrollThread.DoControl;
var
  SI: TScrollInfo;
  ScrollUnit: Integer;
  NewPos: Longint;
  SubScrollLen: Integer;
  P: TPoint;
  HotSpotX: Integer;
  I, F, MovingFrames, TrimFrames: Integer;
  DragTrack, TrimTrack: TTrack;
  TYPos, BYPos: Integer;
begin
  if TimeLine = nil then exit;

  with TimeLine do
  begin
    if not (FDragSourceGroup is TVideoGroup) then exit;

    if not (FDragSelecting) and
       not (FDragTracking) and not (FTrimTracking) and
       not (FTrimTransitioning) then exit;

    TYPos := VideoGroup.DisplayRect.Top + HORZSCROLL_DETECT_SIZE;
    BYPos := VideoGroup.DisplayRect.Bottom - HORZSCROLL_DETECT_SIZE;

    GetCursorPos(P);
    P := ScreenToClient(P);

    if (P.X < 0) or (P.X > ClientWidth) then exit;
    if (P.Y >= TYPos) and (P.Y < BYPos) then exit;

    if (ScrollType = ssMetro) and (VideoVertScroll <> nil) then
    begin
      with VideoVertScroll do
      begin
        if (FScrollRange <= 0) then exit;

        NewPos := FScrollPosition;
  //  GetParentForm(TimeLine).Caption := IntToStr(NewPos);
        if (P.Y < TYPos) then
        begin
          ScrollUnit := Abs(TYPos - P.Y);
          Dec(NewPos, ScrollUnit);
        end
        else if (P.Y >= BYPos) then
        begin
          ScrollUnit := Abs(BYPos - P.Y);
          Inc(NewPos, ScrollUnit);
        end;

//        NewSize := Round((FScrollPageSize / (ClientWidth)) * (FScrollRange));

        if (NewPos < 0) then
          NewPos := 0
        else if (NewPos > FScrollRange) then
//          NewPos := FScrollRange - NewSize;
          NewPos := FScrollRange - FScrollPageSize;

        if (FScrollPosition = NewPos) then exit;

        SetScrollPosition(NewPos);
      end;
    end
    else
    begin
      with VideoGroup do
      begin
        if (FVertScrollRange = 0) then exit;

        SI.cbSize := sizeof(SI);
        SI.fMask := SIF_ALL;
        GetScrollInfo(Handle, SB_VERT, SI);

        NewPos := FVertScrollPosition;
        if (P.Y < TYPos) then
        begin
          ScrollUnit := Abs(TYPos - P.Y);
          Dec(NewPos, ScrollUnit);
        end
        else if (P.Y >= BYPos) then
        begin
          ScrollUnit := Abs(BYPos - P.Y);
          Inc(NewPos, ScrollUnit);
        end;

        if (NewPos < 0) then NewPos := 0;
        if (NewPos > FVertScrollRange - SI.nPage + 1) then NewPos := FVertScrollRange - SI.nPage + 1;

        if FVertScrollPosition = NewPos then exit;

        SubScrollLen := NewPos - FVertScrollPosition;

        SetScrollPos(Handle, SB_VERT, NewPos, True);
        UpdateVertScrollPosition(SubScrollLen);
      end;
    end;
  end;
end;

{ TAudioVertScrollThread }

constructor TAudioVertScrollThread.Create(AOwner: TWMTimeLine; AScrollTerm: Integer);
begin
  FTimeLine := AOwner;
  FScrollTerm := AScrollTerm;

  FreeOnTerminate := False;
  inherited Create(True);
end;

destructor TAudioVertScrollThread.Destroy;
begin
  inherited Destroy;
end;

procedure TAudioVertScrollThread.Execute;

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
  end;
end;

procedure TAudioVertScrollThread.DoControl;
var
  SI: TScrollInfo;
  ScrollUnit: Integer;
  NewPos, NewSize: Longint;
  SubScrollLen: Integer;
  P: TPoint;
  TYPos, BYPos: Integer;
begin
  if (TimeLine = nil) then exit;

  with TimeLine do
  begin
    if not (FDragSourceGroup is TAudioGroup) then exit;

    if not (FDragSelecting) and
       not (FDragTracking) and not (FTrimTracking) and
       not (FTrimTransitioning) then exit;

    TYPos := AudioGroup.DisplayRect.Top + HORZSCROLL_DETECT_SIZE;
    BYPos := AudioGroup.DisplayRect.Bottom - HORZSCROLL_DETECT_SIZE;

    GetCursorPos(P);
    P := ScreenToClient(P);

    if (P.X < 0) or (P.X > ClientWidth) then exit;
    if (P.Y >= TYPos) and (P.Y < BYPos) then exit;

    if (ScrollType = ssMetro) and (AudioVertScroll <> nil) then
    begin
      with AudioVertScroll do
      begin
        if (FScrollRange <= 0) then exit;

        NewPos := FScrollPosition;
  //  GetParentForm(TimeLine).Caption := IntToStr(NewPos);
        if (P.Y < TYPos) then
        begin
          ScrollUnit := Abs(TYPos - P.Y);
          Dec(NewPos, ScrollUnit);
        end
        else if (P.Y >= BYPos) then
        begin
          ScrollUnit := Abs(BYPos - P.Y);
          Inc(NewPos, ScrollUnit);
        end;

//        NewSize := Round((FScrollPageSize / (ClientWidth)) * (FScrollRange));

        if (NewPos < 0) then
          NewPos := 0
        else if (NewPos > FScrollRange) then
//          NewPos := FScrollRange - NewSize;
          NewPos := FScrollRange - FScrollPageSize;

        if (FScrollPosition = NewPos) then exit;

        SetScrollPosition(NewPos);
      end;
    end
    else
    begin
      with AudioGroup do
      begin
        if (FVertScrollRange = 0) then exit;

        SI.cbSize := sizeof(SI);
        SI.fMask := SIF_ALL;
        GetScrollInfo(Handle, SB_VERT, SI);

        NewPos := FVertScrollPosition;
        if (P.Y < TYPos) then
        begin
          ScrollUnit := Abs(TYPos - P.Y);
          Dec(NewPos, ScrollUnit);
        end
        else if (P.Y >= BYPos) then
        begin
          ScrollUnit := Abs(BYPos - P.Y);
          Inc(NewPos, ScrollUnit);
        end;

        if (NewPos < 0) then NewPos := 0;
        if (NewPos > FVertScrollRange - SI.nPage + 1) then NewPos := FVertScrollRange - SI.nPage + 1;

        if FVertScrollPosition = NewPos then exit;

        SubScrollLen := NewPos - FVertScrollPosition;

        SetScrollPos(Handle, SB_VERT, NewPos, True);
        UpdateVertScrollPosition(SubScrollLen);
//        FVertScrollPosition := NewPos;
      end;
    end;
  end;
end;

{ TDataVertScrollThread }

constructor TDataVertScrollThread.Create(AOwner: TWMTimeLine; AScrollTerm: Integer);
begin
  FTimeLine := AOwner;
  FScrollTerm := AScrollTerm;

  FreeOnTerminate := False;
  inherited Create(True);
end;

destructor TDataVertScrollThread.Destroy;
begin
  inherited Destroy;
end;

procedure TDataVertScrollThread.Execute;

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
  end;
end;

procedure TDataVertScrollThread.DoControl;
var
  SI: TScrollInfo;
  ScrollUnit: Integer;
  NewPos: Longint;
  SubScrollLen: Integer;
  P: TPoint;
  HotSpotX: Integer;
  I, F, MovingFrames, TrimFrames: Integer;
  DragTrack, TrimTrack: TTrack;
  TYPos, BYPos: Integer;
begin
  if TimeLine = nil then exit;

  with TimeLine do
  begin
    if not (FDragSourceGroup is TDataGroup) then exit;

    if not (FDragSelecting) and
       not (FDragTracking) and not (FTrimTracking) and
       not (FTrimTransitioning) then exit;

    TYPos := DataGroup.DisplayRect.Top + HORZSCROLL_DETECT_SIZE;
    BYPos := DataGroup.DisplayRect.Bottom - HORZSCROLL_DETECT_SIZE;

    GetCursorPos(P);
    P := ScreenToClient(P);

    if (P.X < 0) or (P.X > ClientWidth) then exit;
    if (P.Y >= TYPos) and (P.Y < BYPos) then exit;

    if (ScrollType = ssMetro) and (DataVertScroll <> nil) then
    begin
      with DataVertScroll do
      begin
        if (FScrollRange <= 0) then exit;

        NewPos := FScrollPosition;
  //  GetParentForm(TimeLine).Caption := IntToStr(NewPos);
        if (P.Y < TYPos) then
        begin
          ScrollUnit := Abs(TYPos - P.Y);
          Dec(NewPos, ScrollUnit);
        end
        else if (P.Y >= BYPos) then
        begin
          ScrollUnit := Abs(BYPos - P.Y);
          Inc(NewPos, ScrollUnit);
        end;

//        NewSize := Round((FScrollPageSize / (ClientWidth)) * (FScrollRange));

        if (NewPos < 0) then
          NewPos := 0
        else if (NewPos > FScrollRange) then
//          NewPos := FScrollRange - NewSize;
          NewPos := FScrollRange - FScrollPageSize;

        if (FScrollPosition = NewPos) then exit;

        SetScrollPosition(NewPos);
      end;
    end
    else
    begin
      with DataGroup do
      begin
        if (FVertScrollRange = 0) then exit;

        SI.cbSize := sizeof(SI);
        SI.fMask := SIF_ALL;
        GetScrollInfo(Handle, SB_VERT, SI);

        NewPos := FVertScrollPosition;
        if (P.Y < TYPos) then
        begin
          ScrollUnit := Abs(TYPos - P.Y);
          Dec(NewPos, ScrollUnit);
        end
        else if (P.Y >= BYPos) then
        begin
          ScrollUnit := Abs(BYPos - P.Y);
          Inc(NewPos, ScrollUnit);
        end;

        if (NewPos < 0) then NewPos := 0;
        if (NewPos > FVertScrollRange - SI.nPage + 1) then NewPos := FVertScrollRange - SI.nPage + 1;

        if FVertScrollPosition = NewPos then exit;

        SubScrollLen := NewPos - FVertScrollPosition;

        SetScrollPos(Handle, SB_VERT, NewPos, True);
        UpdateVertScrollPosition(SubScrollLen);
      end;
    end;
  end;
end;

{ TTimeLineHint }

//procedure TTimeLineHint.ShowHint(Point: TPoint);
//begin
//
//end;

procedure TTimeLineHint.PaintHint(HintWindow: TCustomHintWindow);
begin
  inherited PaintHint(HintWindow);
end;

procedure TTimeLineHint.SetHintSize(HintWindow: TCustomHintWindow);
begin
  inherited SetHintSize(HintWindow);
end;

{ TTrackHintThread }

constructor TTrackHintThread.Create(AOwner: TWMTimeLine; AHint: TTimeLineHint; ACheckTime: Cardinal);
begin
  FTimeLine  := AOwner;
  FHint      := AHint;
  FCheckTime := ACheckTime;

  FShowingHint := False;
  FHintPoint := Point(-1, -1);

  FreeOnTerminate := False;
  inherited Create(True);
end;

destructor TTrackHintThread.Destroy;
begin
//  HideHint;

  if (not FHint.WorkComplete) and (Application.Terminated) then
  begin
    FHint.HideHint;
{    while not FHint.WorkComplete do
    begin
//      Application.ProcessMessages;
      Sleep(30);
    end; }
  end;
//    ShowMessage('1');

  inherited Destroy;
end;

procedure TTrackHintThread.ShowHint(APoint: TPoint; ATrack: TTrack);
var
  HintStr: String;
begin
  HintStr := ATrack.Caption;
  if Assigned(TimeLine.FOnTrackHintEvent) then
    TimeLine.FOnTrackHintEvent(Self, ATrack, HintStr);

  FHint.Description := HintStr;
  FHint.ShowHint(APoint);

  FShowingHint := True;

//  if (not FHint.WorkComplete) and (not Application.Terminated) then
//  begin
//    ResetEvent(FWaitEvent);
//  end;
end;

procedure TTrackHintThread.HideHint;
begin
  FHint.HideHint;
  FShowingHint := False;

//  SetEvent(FWaitEvent);
end;

procedure TTrackHintThread.SetHintPostion(APoint: TPoint);
begin
  FHintPoint := APoint;
end;

procedure TTrackHintThread.Execute;
var
  R: Integer;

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
  while not Terminated do
  begin
    Synchronize(DoControl);
    Delay(FCheckTime);
  end;
end;

procedure TTrackHintThread.DoControl;
var
  P: TPoint;
  Track: TTrack;
begin
  if (TimeLine = nil) then exit;
  if (not TimeLine.HandleAllocated) then exit;

  GetCursorPos(P);
  P := TimeLine.ScreenToClient(P);

  if (not FShowingHint) and (P.X = FHintPoint.X) and (P.Y = FHintPoint.Y) then
  begin
    Track := TimeLine.GetTrackAt(P.X, P.Y);
    if (Track <> nil) then
    begin
      P := TimeLine.ClientToScreen(P);
      ShowHint(P, Track);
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
