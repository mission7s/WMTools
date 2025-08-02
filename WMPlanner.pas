{
    TWMPlanner - planner timeline management
    Copyright (C) 2013  Gemini soft Co., LTD.

    This library is license software;

    Web:   http://www.gemini-sofot.co.kr
    Email: mission7s@naver.com
}

{$I WMTools.inc}
unit WMPlanner;

interface

uses
  Controls, Math, Classes, Windows, Messages, SysUtils, Dialogs, Graphics,
  Forms, ActiveX, WMUtils;

const
  crBandHead = 101;
  crBandTail = 102;

type
  TGradientOrientation = (grHorizontal, grVertical);
  TDisplayType = (dtYear, dtMonth, dtDay, dtHour, dtMinute);
  TTrimBandType = (tbHead, tbTail);

  THitTest = (htBlank, htGroup, //htHorzScroll, htVertScroll,
              htBandHead, htBandTail,
              htTimeZone,
              htToLeft, htToRight, htToTop, htToBottom, htNowhere);

  THitTests = set of THitTest;

  TCycleType = (ctYear, ctMonth, ctWeek, ctDay);
  TCycleWeek = (
    cwMon = 1,
    cwTue = 2,
    cwWed = 3,
    cwThu = 4,
    ceFri = 5,
    cwSat = 6,
    cwSun = 7
    );
  TCycleWeeks = set of TCycleWeek;

  TTimeZoneProperty = class;
  TGroupProperty = class;
  TBandProperty = class;
  TBandAttribute = class;

  TDragControl = class;

  TTimeZone = class;

  TGroupPanel = class;
  TGroup = class;

  TBand = class;
  TBands = class;

  TBandDisplay = class;
  TBandDisplays = class;

  TWMPlanner = class;

  TBandDragOverEvent = procedure(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean) of object;
  TBandDragDropEvent = procedure(Sender, Source: TObject; X, Y: Integer) of object;

  TBandTrimOverEvent = procedure(Sender: TObject; X, Y: Integer) of object;
  TBandTrimDropEvent = procedure(Sender: TObject; X, Y: Integer) of object;

  THorzScrollThread = class;

  {$IFDEF DELPHIXE2}
  [ComponentPlatformsAttribute(pidWin32 or pidWin64)]
  {$ENDIF}
  TWMPlanner = class(TCustomControl)
  private
    { Private declarations }
    FDragControl: TDragControl;
    FHorzScrollThread: THorzScrollThread;

    FTimeZone: TTimeZone;
    FTimeZoneProperty: TTimeZoneProperty;
    FTimeZonePainted: Boolean;

    FUnitNumber: Integer;

    FGroupProperty: TGroupProperty;
    FGroupPanel: TGroupPanel;
    FGroupCount: Integer;
    FGroupList: TList;

    FBandProperty: TBandProperty;

    FActivated: Boolean;
    FInActivated: Boolean;
    FClickActivated: Boolean;
//    FDrawCompleted: Boolean;

    FClicked: Boolean;

    FNewAppProc, FOldAppProc: TFarProc;

    FMousePoint: TPoint;

    FHorzScrollWidth: Integer;
    FHorzScrollHeight: Integer;
    FVertScrollWidth: Integer;
    FVertScrollHeight: Integer;

    FHorzScrollPos: Integer;
    FHorzScrollMin: Integer;
    FHorzScrollMax: Integer;

    FVertScrollPos: Integer;
    FVertScrollMin: Integer;
    FVertScrollMax: Integer;

    FSelectedGroup: TGroup;

    FSelectedBandList: TList;
    FSelectedBands: TBands;

//    FSelectBandDisplay: TBandDisplay;
    FSelectShifting: Boolean;
    FSelectShiftingGrpoup: TGroup;
    FSelectShiftingDisplayStart: TDateTime;
    FSelectShiftingDisplayEnd: TDateTime;

    FTrimBand: TBand;
    FTrimBandPassible: Boolean;
    FTrimBandType: TTrimBandType;
    FTrimBanding: Boolean;
    FTrimScrolled: Boolean;

    FDragBandPassible: Boolean;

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

    FDragBands: TBands;
    FDragOrgRect: TRect;
    FDragSourceGroup: TGroup;
    FDragTargetGroup: TGroup;
    FDragSourcePoint: TPoint;
    FDragTargetPoint: TPoint;
    FDragHotSpotX: Integer;
    FDragSaveHotSpotX: Integer;
    FDragMoveUnits: Integer;
    FDragXPos: Integer;
    FDragImage: TDragImageList;
    FDragLeftOffet: Integer;
    FDragRightOffset: Integer;
    FDragScrolled: Boolean;
    FDragX: Integer;
    FDragBanding: Boolean;

    FTrimDC: HDC;
    FTrimBrush: TBrush;
    FTrimPrevBrush: HBrush;
    FTrimBitmap: TBitmap;
    FTrimDrawed: Boolean;

    FNowhereRect: TRect;

    FOnBandDragOverEvent: TBandDragOverEvent;
    FOnBandDragDropEvent: TBandDragDropEvent;

    FOnBandTrimOverEvent: TBandTrimOverEvent;
    FOnBandTrimDropEvent: TBandTrimDropEvent;

    function GetTimeZoneProperty: TTimeZoneProperty;
    function GetGroupProperty: TGroupProperty;
    function GetBandProperty: TBandProperty;

    function GetGroup(Index: Integer): TGroup;

    function GetViewMinUnitNumber: Integer;
    function GetViewMaxUnitNumber: Integer;
    function GetMaxUnitNumber: Integer;

    function GetViewMinDateTime: TDateTime;
    function GetViewMaxDateTime: TDateTime;

    function GetSelectedBands: TBands;

    procedure SetTimeZoneProperty(const Value: TTimeZoneProperty);
    procedure SetGroupProperty(const Value: TGroupProperty);
    procedure SetBandProperty(const Value: TBandProperty);

    procedure SetGroup(Index: Integer; Value: TGroup);

    procedure SetUnitNumber(const Value: Integer);
    procedure SetGroupCount(const Value: Integer);

    procedure SetSelectedBands(Value: TBands);
    procedure SetDragSelectRect(Value: TRect);

    procedure UpdateScrollRange;

    procedure AllocateLineDC;
    procedure ReleaseLineDC;

    procedure WMCreate(var Message: TWMCreate); message WM_CREATE;
    procedure WMDestroy(var Message: TWMDestroy); message WM_DESTROY;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
    procedure CMExit(var Message: TCMExit); message CM_EXIT;
  protected
    { Protected declarations }
    procedure Paint; override;

    procedure AdjustClientRect(var Rect: TRect); override;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure CreateWnd; override;
    procedure DestroyWindowHandle; override;
    procedure NewAppWndProc(var Message: TMessage);

    procedure ShiftBandSelect(ABand: TBand; AStart, AEnd: TDateTime);
    procedure ControlBandSelect(ABand: TBand; AStart, AEnd: TDateTime; ASelected: Boolean);

    procedure DragSelectePossibleAll(Value: Boolean);
    procedure DragBandSelect(ANewSelect: Boolean);
    procedure DrawDragSelectRect;

    procedure DrawDragLinePrev;
    procedure DrawDragLineNext;

    procedure DrawTrimBandRect;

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

    procedure DoStartTrimBand(X, Y: Integer);
    procedure DoTrimBandOver(X, Y: Integer);
    procedure DoTrimBandDrop(X, Y: Integer);
    procedure DoEndTrimBand(X, Y: Integer);

    procedure CMEnabledChanged(var Message: TMessage); message CM_ENABLEDCHANGED;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;

    property GroupList: TList read FGroupList;
    property SelectedBandList: TList read FSelectedBandList;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    function GetUnitNumberFromXPos(X: Integer): Integer;
    function GetXPosFromUnitNumber(U: Integer): Integer;

    function GetUnitNumberFromDateTime(ADateTime: TDateTime): Integer;
    function GetXPosFromDateTime(ADateTime: TDateTime): Integer;
    function GetDateTimeFromUnitNumber(U: Integer): TDateTime;
    function GetDateTimeAddUnitNumber(ADateTime: TDateTime; U: Integer): TDateTime;
    function GetUnitCountStartToEnd(AStart, AEnd: TDateTime): Integer;

    function GetHitTestInfoAt(X, Y: Integer): THitTests;
    function GetGroupAt(X, Y: Integer): TGroup;

    function GetGroupHeight: Integer;
    function AddGroup: TGroup;
    procedure DeleteGroup(AIndex: Integer);
    procedure IndexingGroup;
    procedure CreateGroup(ACount: Integer);

    function GetBandAt(X, Y: Integer): TBand; overload;
    function GetBandAt(X, Y: Integer; ABandDisplay: TBandDisplay): TBand; overload;
    function BandInRect(ABand: TBand; ARect: TRect): Boolean; overload;
    function BandInRect(ARect: TRect; ABandDisplay: TBandDisplay): Boolean; overload;
    procedure BandSeletedAll(Value: Boolean);

    function MoveDragGroup(ABand: TBand; ACount: Integer): Boolean;
    function GetDragMinGroup: TGroup;
    function GetDragMaxGroup: TGroup;
    function GetDragGapGroup(ASrcGroup, ADestGroup: TGroup): Integer;

    function FindBandByGUID(ABandGUID: TGUID): TBand;

    property TimeZone: TTimeZone read FTimeZone;
    property UnitNumber: Integer read FUnitNumber write SetUnitNumber;

    property GroupPanel: TGroupPanel read FGroupPanel;
    property Groups[Index: Integer]: TGroup read GetGroup write SetGroup; default;

    property HorzScrollPos: Integer read FHorzScrollPos;
    property HorzScrollMin: Integer read FHorzScrollMin;
    property HorzScrollMax: Integer read FHorzScrollMax;

    property VertScrollPos: Integer read FVertScrollPos;
    property VertScrollMin: Integer read FVertScrollMin;
    property VertScrollMax: Integer read FVertScrollMax;

    property ViewMinUnitNumber: Integer read GetViewMinUnitNumber;
    property ViewMaxUnitNumber: Integer read GetViewMaxUnitNumber;
    property MaxUnitNumber: Integer read GetMaxUnitNumber;

    property ViewMinDateTime: TDateTime read GetViewMinDateTime;
    property ViewMaxDateTime: TDateTime read GetViewMaxDateTime;

    property SelectedGroup: TGroup read FSelectedGroup;
    property SelectedBands: TBands read GetSelectedBands;// write SetSelectedBands;
    property DragBands: TBands read FDragBands;

    property DragSelecting: Boolean read FDragSelecting;
    property DragSelectRect: TRect read FDragSelectRect write SetDragSelectRect;
    property DragBanding: Boolean read FDragBanding;
    property TrimBanding: Boolean read FTrimBanding;

    property NowhereRect: TRect read FNowhereRect;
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
    property OnDragOver;
    property OnDragDrop;

    property TimeZoneProperty: TTimeZoneProperty read GetTimeZoneProperty write SetTimeZoneProperty;
    property GroupProperty: TGroupProperty read GetGroupProperty write SetGroupProperty;
    property GroupCount: Integer read FGroupCount write SetGroupCount;// default 1;
    property BandProperty: TBandProperty read GetBandProperty write SetBandProperty;

    property OnBandDragOverEvent: TBandDragOverEvent read FOnBandDragOverEvent write FOnBandDragOverEvent;
    property OnBandDragDropEvent: TBandDragDropEvent read FOnBandDragDropEvent write FOnBandDragDropEvent;
  end;

  TDragControl = class(TCustomControl)
  private
    { Private declarations }
    FPlanner: TWMPlanner;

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

    constructor Create(APlanner: TWMPlanner); virtual;
    destructor Destroy; override;

    property Planner: TWMPlanner read FPlanner;
  public
    { Public declarations }
    property DisplayRect: TRect read GetDisplayRect;
  published
    { Published declarations }
  end;

  TTimeZoneProperty = class(TPersistent)
  private
    FPlanner: TWMPlanner;

    FHeight: Integer;
    FSaveHeight: Integer;

    FUnitCount: Integer;

    FDisplayStart: TDateTime;
    FDisplayEnd: TDateTime;

    FDisplayType: TDisplayType;
    FDisplayLargeUnit: Integer;
    FDisplaySmallUnit: Integer;

    FDelimiterIntervalWidth: Integer;
    FDelimiterDisplayTop: Integer;
    FDelimiterLargeHeight: Integer;
    FDelimiterSmallHeight: Integer;
    FDelimiterLineColor: TColor;

    FColor: TColor;
    FColorTo: TColor;
    FSnap: Boolean;

    FFont: TFont;

    procedure SetHeight(Value: Integer);

    procedure SetDisplayStart(Value: TDateTime);
    procedure SetDisplayEnd(Value: TDateTime);

    procedure SetDisplayType(Value: TDisplayType);
    procedure SetDisplayLargeUnit(Value: Integer);
    procedure SetDisplaySmallUnit(Value: Integer);

    procedure SetDelimiterIntervalWidth(Value: Integer);
    procedure SetDelimiterDisplayTop(Value: Integer);
    procedure SetDelimiterLargeHeight(Value: Integer);
    procedure SetDelimiterSmallHeight(Value: Integer);
    procedure SetDelimiterLineColor(Value: TColor);

    procedure SetColor(Value: TColor);
    procedure SetColorTo(Value: TColor);
    procedure SetSnap(Value: Boolean);

    procedure SetFont(Value: TFont);
    procedure FontChanged(Sender: TObject);
  public
    constructor Create(APlanner: TWMPlanner);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;
    procedure CalcUnitCount;

    property Planner: TWMPlanner read FPlanner;
    property UnitCount: Integer read FUnitCount;
  published
    property Height: Integer read FHeight write SetHeight;

    property DisplayStart: TDateTime read FDisplayStart write SetDisplayStart;
    property DisplayEnd: TDateTime read FDisplayEnd write SetDisplayEnd;

    property DisplayType: TDisplayType read FDisplayType write SetDisplayType;
    property DisplayLargeUnit: Integer read FDisplayLargeUnit write SetDisplayLargeUnit;
    property DisplaySmallUnit: Integer read FDisplaySmallUnit write SetDisplaySmallUnit;

    property DelimiterIntervalWidth: Integer read FDelimiterIntervalWidth write SetDelimiterIntervalWidth;
    property DelimiterDisplayTop: Integer read FDelimiterDisplayTop write SetDelimiterDisplayTop;
    property DelimiterLargeHeight: Integer read FDelimiterLargeHeight write SetDelimiterLargeHeight;
    property DelimiterSmallHeight: Integer read FDelimiterSmallHeight write SetDelimiterSmallHeight;
    property DelimiterLineColor: TColor read FDelimiterLineColor write SetDelimiterLineColor;

    property Color: TColor read FColor write SetColor;
    property ColorTo: TColor read FColorTo write SetColorTo;
    property Font: TFont read FFont write SetFont;

    property Snap: Boolean read FSnap write SetSnap default True;
  end;

  TGroupProperty = class(TPersistent)
  private
    FPlanner: TWMPlanner;

    FMinHeight: Integer;
    FMaxHeight: Integer;
    FDefaultHeight: Integer;

    FColor: TColor;
    FSelectedColor: TColor;
    FFont: TFont;

    FLineHorzColor: TColor;
    FLineVertColor: TColor;

    procedure SetMinHeight(Value: Integer);
    procedure SetMaxHeight(Value: Integer);
    procedure SetDefaultHeight(Value: Integer);

    procedure SetColor(Value: TColor);
    procedure SetSelectedColor(Value: TColor);
    procedure SetFont(Value: TFont);

    procedure SetLineHorzColor(Value: TColor);
    procedure SetLineVertColor(Value: TColor);

    procedure FontChanged(Sender: TObject);
  public
    constructor Create(APlanner: TWMPlanner);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property Planner: TWMPlanner read FPlanner;
  published
    property MinHeight: Integer read FMinHeight write SetMinHeight;
    property MaxHeight: Integer read FMaxHeight write SetMaxHeight;
    property DefaultHeight: Integer read FDefaultHeight write SetDefaultHeight;

    property Color: TColor read FColor write SetColor;
    property SelectedColor: TColor read FSelectedColor write SetSelectedColor;
    property Font: TFont read FFont write SetFont;

    property LineHorzColor: TColor read FLineHorzColor write SetLineHorzColor;
    property LineVertColor: TColor read FLineVertColor write SetLineVertColor;
  end;

  TBandProperty = class(TPersistent)
  private
    FPlanner: TWMPlanner;

    FColor: TColor;
    FSelectedColor: TColor;
    FFont: TFont;

    FCaptionHeight: Integer;
    FCaptionColor: TColor;
    FCaptionSelectedColor: TColor;
    FCaptionFont: TFont;

    procedure SetColor(Value: TColor);
    procedure SetSelectedColor(Value: TColor);
    procedure SetFont(Value: TFont);
    procedure FontChanged(Sender: TObject);

    procedure SetCaptionHeight(Value: Integer);
    procedure SetCaptionColor(Value: TColor);
    procedure SetCaptionSelectedColor(Value: TColor);
    procedure SetCaptionFont(Value: TFont);
    procedure CaptionFontChanged(Sender: TObject);
  public
    constructor Create(APlanner: TWMPlanner);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property Planner: TWMPlanner read FPlanner;
  published
    property Color: TColor read FColor write SetColor;
    property SelectedColor: TColor read FSelectedColor write SetSelectedColor;
    property Font: TFont read FFont write SetFont;

    property CaptionHeight: Integer read FCaptionHeight write SetCaptionHeight;
    property CaptionColor: TColor read FCaptionColor write SetCaptionColor;
    property CaptionSelectedColor: TColor read FCaptionSelectedColor write SetCaptionSelectedColor;
    property CaptionFont: TFont read FCaptionFont write SetCaptionFont;
  end;

  TBandAttribute = class(TPersistent)
  private
    FBand: TBand;

    FStartTime: TDateTime;
    FEndTime: TDateTime;
    FCaption: String;
    FTitle: String;
    FCycle: Boolean;
    FCycleType: TCycleType;
    FCycleWeeks: TCycleWeeks;
    FCycleExpireDate: TDateTime;

    procedure SetStartTime(Value: TDateTime);
    procedure SetEndTime(Value: TDateTime);
    procedure SetCaption(Value: String);
    procedure SetTitle(Value: String);

    procedure SetCycle(Value: Boolean);
    procedure SetCycleType(Value: TCycleType);
    procedure SetCycleWeeks(Value: TCycleWeeks);
    procedure SetCycleExpireDate(Value: TDateTime);
  public
    constructor Create(ABand: TBand);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property Band: TBand read FBand;
  published
    property StartTime: TDateTime read FStartTime write SetStartTime;
    property EndTime: TDateTime read FEndTime write SetEndTime;
    property Caption: String read FCaption write SetCaption;
    property Title: String read FTitle write SetTitle;
    property Cycle: Boolean read FCycle write SetCycle;
    property CycleType: TCycleType read FCycleType write SetCycleType;
    property CycleWeeks: TCycleWeeks read FCycleWeeks write SetCycleWeeks;
    property CycleExpireDate: TDateTime read FCycleExpireDate write SetCycleExpireDate;
  end;

  TTimeZone = class(TCustomControl)
  private
    { Private declarations }
    FPlanner: TWMPlanner;
    FTimeZoneProperty: TTimeZoneProperty;
    FClicked: Boolean;

    function GetDisplayRect: TRect;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    procedure DrawTime;
    procedure Paint; override;
  public
    { Public declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    constructor Create(APlanner: TWMPlanner);
    destructor Destroy; override;

    property Planner: TWMPlanner read FPlanner;
    property DisplayRect: TRect read GetDisplayRect;
  published
    { Published declarations }
  end;

  TGroupPanel = class(TCustomControl)
  private
    { Private declarations }
    FPlanner: TWMPlanner;

{    FHorzScrollPos: Integer;
    FHorzScrollMin: Integer;
    FHorzScrollMax: Integer;
    FVertScrollPos: Integer;
    FVertScrollMin: Integer;
    FVertScrollMax: Integer; }

    FCanvasBitmap: TBitmap;
//    FReInvalidated: Boolean;

    function GetDisplayRect: TRect;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
  protected
    { Protected declarations }
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
    procedure SetBounds(ALeft, ATop, AWidth, AHeight: Integer); override;
    procedure AdjustGroup; virtual;

    constructor Create(APlanner: TWMPlanner); virtual;
    destructor Destroy; override;

    property Planner: TWMPlanner read FPlanner;
  public
    { Public declarations }
    property DisplayRect: TRect read GetDisplayRect;
  published
    { Published declarations }
  end;

  TGroup = class(TCustomControl)
  private
    { Private declarations }
    FPlanner: TWMPlanner;
    FGroupPanel: TGroupPanel;
    FGroupProperty: TGroupProperty;
    FIndex: Integer;

    FSelected: Boolean;

    FBands: TBands;
    FSelectedBand: TBand;

//    FBands: TBands;
//    FSelectedBand: TBand;

//    FMinBandInUnit: Integer;
//    FMaxBandOutUnit: Integer;

//    FGapInUnit: Integer;
//    FGapOutUnit: Integer;

    FCanvasBitmap: TBitmap;
//    FReInvalidated: Boolean;

    function GetDisplayRect: TRect;

    procedure SetSelected(Value: Boolean);

    procedure SetBands(Value: TBands);
    procedure SetSelectedBand(Value: TBand);
    procedure BandSelectedAll(Value: Boolean);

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
    procedure DrawBand(ACanvas: TCanvas; ABand: TBand; AStart, AEnd: TDateTime); overload;
    procedure DrawBand(ACanvas: TCanvas; ABand: TBand; AInUnit, AOutUnit: Integer); overload;
    procedure Paint; override;
//    procedure CalcBandPoint;

    constructor Create(AGroupPanel: TGroupPanel; AIndex: Integer); virtual;
    destructor Destroy; override;

    property Planner: TWMPlanner read FPlanner;
    property GroupPanel: TGroupPanel read FGroupPanel;
    property SelectedBand: TBand read FSelectedBand write SetSelectedBand;
    property CanvasBitmap: TBitmap read FCanvasBitmap;
  public
    { Public declarations }
    property Index: Integer read FIndex;
    property Selected: Boolean read FSelected write SetSelected;
    property DisplayRect: TRect read GetDisplayRect;

    property Bands: TBands read FBands write SetBands;
{    property MinBandInUnit: Integer read FMinBandInUnit;
    property MaxBandOutUnit: Integer read FMaxBandOutUnit;
    property GapInUnit: Integer read FGapInUnit write FGapInUnit;
    property GapOutUnit: Integer read FGapOutUnit write FGapOutUnit;  }
  published
    { Published declarations }
  end;

  TBand = class(TCollectionItem)
  private
    // Unit is timezone displaytype
    FBandGUID: TGUID;
    FAttribute: TBandAttribute;

//    FInUnit: Integer;
//    FOutUnit: Integer;
//    FDuration: Integer;

    FSelected: Boolean;

    FSelectPossible: Boolean;
    FDragSelect: Boolean;

    FDragSourceGroup: TGroup;
    FDragTargetGroup: TGroup;
    FDragTargetIndex: Integer;

//    FDragInUnit: Integer;
//    FDragOutUnit: Integer;

    FDisplays: TBandDisplays;
    FSelectedDisplays: TBandDisplays;
    FDragDisplays: TBandDisplays;

    function GetAttribute: TBandAttribute;

    function GetDisplayRect: TRect;
    function GetOrgDisplayRect: TRect;

    function GetDisplayRectFromTime(AStart, AEnd: TDateTime): TRect;
    function GetOrgDisplayRectFromTime(AStart, AEnd: TDateTime): TRect;

    function GetDisplayAt(X, Y: Integer): TBandDisplay;
    function GetSelectedDisplayByTime(AStart, AEnd: TDateTime): TBandDisplay;

    procedure SetAttribute(Value: TBandAttribute);
    procedure SetDisplays(Value: TBandDisplays);
    procedure SetSelectedDisplays(Value: TBandDisplays);
    procedure SetDragDisplays(Value: TBandDisplays);


{    procedure SetInUnit(const Value: Integer);
    procedure SetOutUnit(const Value: Integer);
    procedure SetDuration(const Value: Integer); }

    procedure SetSelected(const Value: Boolean);
  protected
    function GetPlanner: TWMPlanner;
    function GetGroup: TGroup;

    procedure SetIndex(Value: Integer); override;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    procedure DisplayUpdates;
    procedure SelectedDisplayUpdates;
    procedure DragDisplayUpdates;

    function GetFirstCycleTime(var ACycleStart, ACycleEnd: TDateTime; AStart, AEnd: TDateTime): Integer;
    function GetNextCycleTime(var ACycleStart, ACycleEnd: TDateTime; AStart, AEnd: TDateTime; ACount: Integer = 1): Integer;


    property DragSourceGroup: TGroup read FDragSourceGroup write FDragSourceGroup;
    property DragTargetGroup: TGroup read FDragTargetGroup write FDragTargetGroup;
    property DragTargetIndex: Integer read FDragTargetIndex write FDragTargetIndex;

    property Planner: TWMPlanner read GetPlanner;
    property Group: TGroup read GetGroup;

    property BandGUID: TGUID read FBandGUID;
    property Attribute: TBandAttribute read GetAttribute write SetAttribute;

    property Selected: Boolean read FSelected write SetSelected;

    property Displays: TBandDisplays read FDisplays write SetDisplays;
    property SelectedDisplays: TBandDisplays read FSelectedDisplays write SetSelectedDisplays;
    property DragDisplays: TBandDisplays read FDragDisplays write SetDragDisplays;

    property DisplayRect: TRect read GetDisplayRect;
    property OrgDisplayRect: TRect read GetOrgDisplayRect;
  end;

  TBandClass = class of TBand;

  TBands = class(TCollection)
  private
    FPlanner: TWMPlanner;
    FGroup: TGroup;

    function GetBand(Index: Integer): TBand;
    procedure SetBand(Index: Integer; Value: TBand);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(APlanner: TWMPlanner; AGroup: TGroup; ABandClass: TBandClass);
    destructor Destroy; override;
    function Add: TBand; overload;
    function Add(AAttribute: TBandAttribute): TBand; overload;
//    function Add(AMediaProperty: TMediaProperty; ABandType: TBandType): TBand; overload;
    procedure Delete(Index: Integer);

    property Planner: TWMPlanner read FPlanner;
    property Group: TGroup read FGroup;
    property Items[Index: Integer]: TBand read GetBand write SetBand; Default;
  end;

{  TBandDisplay = record
    DisplayStart: TDateTime;
    DisplayEnd: TDateTime;
    DisplayRect: TRect;
//    DragStart: TDateTime;
//    DragEnd: TDateTime;
  end;
  PBandDisplay = ^TBandDisplay; }

  TBandDisplay = class(TCollectionItem)
  private
    FBand: TBand;
    FDisplayStart: TDateTime;
    FDisplayEnd: TDateTime;
    FDisplayRect: TRect;

    procedure SetDisplayStart(const Value: TDateTime);
    procedure SetDisplayEnd(const Value: TDateTime);
    procedure SetDisplayRect(const Value: TRect);
  protected
    function GetBand: TBand;
    procedure SetIndex(Value: Integer); override;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    procedure Update;

    property Band: TBand read GetBand;

    property DisplayStart: TDateTime read FDisplayStart write SetDisplayStart;
    property DisplayEnd: TDateTime read FDisplayEnd write SetDisplayEnd;
    property DisplayRect: TRect read FDisplayRect write SetDisplayRect;
  end;

  TBandDisplayClass = class of TBandDisplay;

  TBandDisplays = class(TCollection)
  private
    FBand: TBand;
//    FSortedBandDisplayList: TList;

    function GetBandDisplay(Index: Integer): TBandDisplay;
    procedure SetBandDisplay(Index: Integer; Value: TBandDisplay);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(ABand: TBand; ABandDisplayClass: TBandDisplayClass);
    destructor Destroy; override;
    function Add: TBandDisplay; overload;
    function Add(AStart, AEnd: TDateTime): TBandDisplay; overload;
    procedure Delete(Index: Integer);

    property Band: TBand read FBand;
    property Items[Index: Integer]: TBandDisplay read GetBandDisplay write SetBandDisplay; Default;
  end;

  THorzScrollThread = class(TThread)
  private
    { Private declarations }
    FPlanner: TWMPlanner;
    FScrollTerm: Integer;
    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TWMPlanner; AScrollTerm: Integer);
    destructor Destroy; override;

    property Planner: TWMPlanner read FPlanner;
  end;

implementation

uses DateUtils, Types;

{$R WMPlanner.res}

function SelectedBandListSortProc(AItem1, AItem2: Pointer): Integer;
var
  T1, T2: TBand;
begin
  T1 := AItem1;
  T2 := AItem2;
  if (T1.DragSourceGroup <> nil) and (T2.DragSourceGroup <> nil) then
  begin
    if T1.DragSourceGroup.Index > T2.DragSourceGroup.Index then Result := 1
    else if T1.DragSourceGroup.Index < T2.DragSourceGroup.Index then Result := -1
    else Result := 0;
  end
  else if (T1.DragSourceGroup <> nil) then Result := 1
  else if (T2.DragSourceGroup <> nil) then Result := -1
  else Result := 0;
end;

function SelectedBandDisplayListSortProc(AItem1, AItem2: Pointer): Integer;
var
  T1, T2: TBandDisplay;
begin
  T1 := AItem1;
  T2 := AItem2;
  if Assigned(T1) and Assigned(T2) then
  begin
    if T1.DisplayStart > T2.DisplayStart then Result := 1
    else if T1.DisplayStart < T2.DisplayStart then Result := -1
    else if T1.DisplayEnd > T2.DisplayEnd then Result := 1
    else if T1.DisplayEnd < T2.DisplayEnd then Result := -1
    else Result := 0;
  end
  else
    Result := 0;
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

{ TWMPlanner }

constructor TWMPlanner.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque];

  Screen.Cursors[crBandHead] := LoadCursor(HInstance, 'BANDHEAD_CURSOR');
  Screen.Cursors[crBandTail] := LoadCursor(HInstance, 'BANDTAIL_CURSOR');

  FHorzScrollWidth  := GetSystemMetrics(SM_CXHSCROLL);
  FHorzScrollHeight := GetSystemMetrics(SM_CYHSCROLL);
  FVertScrollWidth  := GetSystemMetrics(SM_CXVSCROLL);
  FVertScrollHeight := GetSystemMetrics(SM_CYVSCROLL);

  FUnitNumber := 0;

  FDragControl := TDragControl.Create(Self);

  FTimeZoneProperty := TTimeZoneProperty.Create(Self);
  FGroupProperty := TGroupProperty.Create(Self);
  FBandProperty := TBandProperty.Create(Self);

  FTimeZone := TTimeZone.Create(Self);

  FGroupPanel := TGroupPanel.Create(Self);

  FGroupList := TList.Create;
  FGroupCount := 1;
  CreateGroup(FGroupCount);

  FHorzScrollThread := THorzScrollThread.Create(Self, 200);
  FHorzScrollThread.Resume;

  FSelectedBands := TBands.Create(Self, nil, TBand);
  FDragBands := TBands.Create(Self, nil, TBand);

  FSelectedBandList := TList.Create;

  FActivated := False;
  FInActivated := False;
  FClickActivated := False;

  FClicked := False;

  FDragMoveUnits := 0;
end;

destructor TWMPlanner.Destroy;
var
  I: Integer;
  G: TGroup;
begin
  FHorzScrollThread.Terminate;
  FHorzScrollThread.WaitFor;
  FHorzScrollThread.Free;

  FSelectedBands.Clear;
  FreeAndNil(FSelectedBands);

  FDragBands.Clear;
  FreeAndNil(FDragBands);

  for I := FGroupList.Count - 1 downto 0 do
    if Assigned(FGroupList[I]) then
    begin
      G := FGroupList[I];
      FreeAndNil(G);
    end;
  FGroupList.Free;

  FSelectedBandList.Clear;
  FreeAndNil(FSelectedBandList);

  FreeAndNil(FGroupPanel);
  FreeAndNil(FTimeZone);

  FreeAndNil(FBandProperty);
  FreeAndNil(FGroupProperty);
  FreeAndNil(FTimeZoneProperty);

  FreeAndNil(FDragControl);
  inherited Destroy;
end;

procedure TWMPlanner.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
//  Params.ExStyle := Params.ExStyle or WS_EX_TRANSPARENT;
{  with Params do
  begin
    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);
  end; }
end;

procedure TWMPlanner.CreateWnd;
begin
  inherited;
  if not (csDesigning in ComponentState) then
  begin
    FNewAppProc := MakeObjectInstance(NewAppWndProc);
    FOldAppProc := Pointer(GetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC));
    SetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC, LONG_PTR(FNewAppProc));
  end;

  FTimeZoneProperty.Font.Assign(Font);
end;

procedure TWMPlanner.DestroyWindowHandle;
begin
  if not(csDesigning in ComponentState) then
  begin
    SetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC, LONG_PTR(FOldAppProc));
    FreeObjectInstance(FNewAppProc);
  end;

  inherited;
end;

procedure TWMPlanner.AdjustClientRect(var Rect: TRect);
begin
  inherited AdjustClientRect(Rect);
  UpdateScrollRange;
end;

procedure TWMPlanner.NewAppWndProc(var Message: TMessage);
var
  Form: TCustomForm;
begin
  with Message do
  begin
    case Msg of
      WM_ACTIVATE:
//      WM_ACTIVATEAPP:
      begin
        case TWMActivate(Message).Active of
          WA_ACTIVE:
            begin
              FClickActivated := False;
              FActivated := True;
            end;
          WA_CLICKACTIVE:
            begin
              FClickActivated := True;
              FActivated := True;
            end;
          WA_INACTIVE:
            begin
              FActivated := False;
              FInActivated := False;
            end;
        end;
      end;
      WM_NCPAINT:
      begin
//        FDrawCompleted := False;
      end;
    end;
    Result := CallWindowProc(FOldAppProc, GetParentForm(Self).Handle, Msg, wParam, lParam);
  end;
end;

procedure TWMPlanner.ShiftBandSelect(ABand: TBand; AStart, AEnd: TDateTime);
var
  I: Integer;
  D: TBandDisplay;
  BandStart, BandEnd: TDateTime;
  CycleStart, CycleEnd: TDateTime;
  Day1, Day2: Word;
  SaveSelectedCount: Integer;
begin
  if ABand = nil then exit;
  if not FSelectShifting then exit;

  with ABand do
  begin
//    SaveSelectedCount := FSelectedList.Count;
    SelectedBands.Clear;
    if Attribute.Cycle then
    begin
      BandStart := Attribute.StartTime;
      BandEnd   := Attribute.EndTime;

      case Attribute.CycleType of
        ctYear,
        ctMonth: Day1 := DayOf(BandStart);
      end;

      CycleStart := BandStart;
      CycleEnd   := BandEnd;
      if (FSelectShiftingDisplayStart < AStart) then
      begin
        I := 0;
        while (CycleStart <= IncDay(FAttribute.CycleExpireDate, 1)) and (CycleStart <= AStart) do
        begin
          D := GetSelectedDisplayByTime(CycleStart, CycleEnd);
          if (CycleStart >= FSelectShiftingDisplayStart) then
          begin
            if not Assigned(D) then
            begin
              case Attribute.CycleType of
                ctYear,
                ctMonth:
                  begin
                    Day2 := DayOf(BandStart);
                    if Day1 = Day2 then
                      SelectedDisplays.Add(CycleStart, CycleEnd);
                  end;
                else
                  SelectedDisplays.Add(CycleStart, CycleEnd);
              end;
            end;
          end
          else
          begin
  //                ShowMessage(Format('%d, %s, %s', [Index, DateTimeToStr(CycleStart), DateTimeToStr(CycleEnd)]));
            if Assigned(D) then
            begin
              SelectedDisplays.Delete(D.Index);
//              FSelectedList.Remove(D);
//              Dispose(P);
            end;
          end;

          Inc(I);
          GetNextCycleTime(CycleStart, CycleEnd, BandStart, BandEnd, I);
        end;
      end
      else
      begin
        I := 0;
        while (CycleStart <= IncDay(FAttribute.CycleExpireDate, 1)) and (CycleStart <= FSelectShiftingDisplayStart) do
        begin
          D := GetSelectedDisplayByTime(CycleStart, CycleEnd);
          if (CycleStart >= AStart) then
          begin
            if not Assigned(D) then
            begin
              case Attribute.CycleType of
                ctYear,
                ctMonth:
                  begin
                    Day2 := DayOf(BandStart);
                    if Day1 = Day2 then
                    begin
                      D := SelectedDisplays.Add(CycleStart, CycleEnd);
                    end;
                  end;
                else
                begin
                  D := SelectedDisplays.Add(CycleStart, CycleEnd);
                end;
              end;
            end;
          end
          else
          begin
            if Assigned(D) then
            begin
              SelectedDisplays.Delete(D.Index);
//              FSelectedList.Remove(D);
//              Dispose(P);
            end;
          end;

          Inc(I);
          GetNextCycleTime(CycleStart, CycleEnd, BandStart, BandEnd, I);
        end;
      end;
    end
    else
    begin
      BandStart := Attribute.StartTime;
      BandEnd   := Attribute.EndTime;
      if (FSelectShiftingDisplayStart < AStart) and (BandStart <= AStart) then
      begin
        D := GetSelectedDisplayByTime(BandStart, BandEnd);
        if (BandStart >= FSelectShiftingDisplayStart) then
        begin
          if not Assigned(D) then
          begin
            SelectedDisplays.Add(BandStart, BandEnd);
          end;
        end
        else
        begin
          if Assigned(D) then
          begin
            SelectedDisplays.Delete(D.Index);
          end;
        end;
      end
      else if BandStart <= FSelectShiftingDisplayStart then
      begin
        D := GetSelectedDisplayByTime(BandStart, BandEnd);
        if (BandStart >= AStart) then
        begin
//          ShowMessage(Format('%d, %s, %s', [Index, DateTimeToStr(BandStart), DateTimeToStr(AStart)]));
          if not Assigned(D) then
          begin
            SelectedDisplays.Add(BandStart, BandEnd);
          end;
        end
        else
        begin
          if Assigned(D) then
          begin
            SelectedDisplays.Delete(D.Index);
          end;
        end;
      end;
    end;

//    if SaveSelectedCount <> FSelectedList.Count then
    begin

      Selected := SelectedDisplays.Count > 0;
      Changed(False);
    end;
  end;
end;

procedure TWMPlanner.ControlBandSelect(ABand: TBand; AStart, AEnd: TDateTime; ASelected: Boolean);
var
  D: TBandDisplay;
  I, J, S, E: Integer;
  BandStart, BandEnd: TDateTime;
  CycleStart, CycleEnd: TDateTime;
  Day1, Day2: Word;
  SaveSelectedCount: Integer;
begin
  if ABand = nil then exit;

  if ASelected and FSelectShifting then
  begin
//    ShiftBandSelect(ABand, AStart, AEnd);
    if (Assigned(FSelectShiftingGrpoup)) then
    begin
      if FSelectShiftingGrpoup.Index < ABand.Group.Index then
      begin
        S := FSelectShiftingGrpoup.Index;
        E := ABand.Group.Index;
      end
      else
      begin
        S := ABand.Group.Index;
        E := FSelectShiftingGrpoup.Index;
      end;
    end
    else
    begin
        S := ABand.Group.Index;
        E := ABand.Group.Index;
    end;

    for I := 0 to GroupCount - 1 do
    begin
      if InRange(I, S, E) then
      begin
        for J := 0 to Groups[I].Bands.Count - 1 do
        begin
//            if (Groups[I].Bands[J] = ABand) then Continue;
          ShiftBandSelect(Groups[I].Bands[J], AStart, AEnd);
        end;
      end
      else Groups[I].BandSelectedAll(False);
    end;
  end
  else
  begin
//    SaveSelectedCount := ABand.FSelectedList.Count;
    D := ABand.GetSelectedDisplayByTime(AStart, AEnd);
    if ASelected then
    begin
      if not Assigned(D) then
      begin
        ABand.SelectedDisplays.Add(AStart, AEnd);
{        ABand.AddSelectedList(AStart, AEnd);
      ABand.SelectedList.Sort(@BandSelectedListSortProc); }
      ABand.Selected := ABand.SelectedDisplays.Count > 0;
      ABand.Changed(False);
      end;
    end
    else
    begin
      if Assigned(D) then
      begin
        ABand.SelectedDisplays.Delete(D.Index);
//        ABand.FSelectedList.Remove(D);
//        Dispose(P);
//      ABand.SelectedList.Sort(@BandSelectedListSortProc);
      ABand.Selected := ABand.SelectedDisplays.Count > 0;
      ABand.Changed(False);
      end;
    end;

//    if SaveSelectedCount <> ABand.FSelectedList.Count then
{    begin
      ABand.FSelectedList.Sort(@BandSelectedListSortProc);
      ABand.FSelected := ABand.FSelectedList.Count > 0;
      ABand.Changed(False);
    end; }
  end;
end;

procedure TWMPlanner.DragSelectePossibleAll(Value: Boolean);
var
  I, J, V: Integer;
  Band: TBand;
begin
  for I := 0 to GroupCount - 1 do
  begin
    for J := 0 to Groups[I].Bands.Count - 1 do
    begin
      Band := Groups[I].Bands[J];
      Band.FSelectPossible := Value;
    end;
  end;
end;

procedure TWMPlanner.DragBandSelect(ANewSelect: Boolean);
var
  R: TRect;
  DragStart, DragEnd: TDateTime;
  I, J, K, V, N: Integer;
  BandStart, BandEnd: TDateTime;
  CycleStart, CycleEnd: TDateTime;
  Day1, Day2: Word;
  Band: TBand;
  D: TBandDisplay;
  Selected: Boolean;
  BandDisplay: TBandDisplay;
  SaveSelectedCount: Integer;
  SelectFlag: Boolean;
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

  DragStart := GetDateTimeFromUnitNumber(GetUnitNumberFromXPos(R.Left));
  DragEnd   := GetDateTimeFromUnitNumber(GetUnitNumberFromXPos(R.Right));

//    DrawDragSelectRect;
  for I := 0 to GroupCount - 1 do
  begin
    for J := 0 to Groups[I].Bands.Count - 1 do
    begin
      Band := Groups[I].Bands[J];
      SaveSelectedCount := Band.SelectedDisplays.Count;
      Band.SelectedDisplays.Clear;

      SelectFlag := InRange(Groups[I].DisplayRect.Top, R.Top, R.Bottom) or
                    InRange(Groups[I].DisplayRect.Bottom, R.Top, R.Bottom) or
                    InRange(R.Top, Groups[I].DisplayRect.Top, Groups[I].DisplayRect.Bottom) or
                    InRange(R.Bottom, Groups[I].DisplayRect.Top, Groups[I].DisplayRect.Bottom);

      with Band do
      begin
        BandStart := Attribute.StartTime;
        BandEnd   := Attribute.EndTime;

        if Attribute.Cycle then
        begin
          case Attribute.CycleType of
            ctYear,
            ctMonth: Day1 := DayOf(BandStart);
          end;

          CycleStart := BandStart;
          CycleEnd   := BandEnd;

          N := 0;
          while (CycleStart <= IncDay(FAttribute.CycleExpireDate, 1)) and (CycleStart <= DragEnd) do
          begin
            D := GetSelectedDisplayByTime(CycleStart, CycleEnd);
            if (CycleEnd > DragStart) then
            begin
              if not Assigned(D) and SelectFlag then
              begin
                case Attribute.CycleType of
                  ctYear,
                  ctMonth:
                    begin
                      Day2 := DayOf(BandStart);
                      if Day1 = Day2 then
                        SelectedDisplays.Add(CycleStart, CycleEnd);
                    end;
                  else
                    SelectedDisplays.Add(CycleStart, CycleEnd);
                end;
              end;
            end
            else
            begin
    //                ShowMessage(Format('%d, %s, %s', [Index, DateTimeToStr(CycleStart), DateTimeToStr(CycleEnd)]));
              if Assigned(D) then
              begin
                SelectedDisplays.Delete(D.Index);
  //              FSelectedList.Remove(D);
  //              Dispose(P);
              end;
            end;

            Inc(N);
            GetNextCycleTime(CycleStart, CycleEnd, BandStart, BandEnd, N);
          end;
        end
        else
        begin
          if (BandStart <= DragEnd) then
          begin
            D := GetSelectedDisplayByTime(BandStart, BandEnd);
            if (BandEnd > DragStart) then
            begin
              if not Assigned(D) and SelectFlag then
              begin
                D := SelectedDisplays.Add(BandStart, BandEnd);
              end;
            end
            else
            begin
              if Assigned(D) then
              begin
                SelectedDisplays.Delete(D.Index);
              end;
            end;
          end;
        end;
      end;

      Band.Selected := Band.SelectedDisplays.Count > 0;
      if SaveSelectedCount <> Band.SelectedDisplays.Count then Band.Changed(False);
  //        Changed(False);
    end;
//    Groups[I].Repaint;
  end;
//    DrawDragSelectRect;

exit;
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

  for I := 0 to GroupCount - 1 do
  begin
    for J := 0 to Groups[I].Bands.Count - 1 do
    begin
      Band := Groups[I].Bands[J];
//      Band.ClearSelectedList;

      for K := 0 to Band.Displays.Count - 1 do
      begin
        Selected := BandInRect(R, Band.Displays[K]);
        if ANewSelect then
        begin
          Band.FDragSelect := Selected;
          ControlBandSelect(Band, Band.Displays[K].DisplayStart, Band.Displays[K].DisplayEnd, Selected);
        end
        else
        begin
          if not Band.FSelectPossible and Band.Selected then
            begin
              if Selected then
              begin
                Band.FSelectPossible := True;
              end
              else
              begin
                Band.FDragSelect := True;
                ControlBandSelect(Band, Band.Displays[K].DisplayStart, Band.Displays[K].DisplayEnd, Selected);
              end;
              Continue;
            end
          else if Band.FSelectPossible then
          begin
            Band.FDragSelect := Selected;
            ControlBandSelect(Band, Band.Displays[K].DisplayStart, Band.Displays[K].DisplayEnd, Selected);
          end;
        end;
      end;
    end;
  end;

{  for I := 0 to GroupCount - 1 do
  begin
    for J := 0 to Groups[I].Bands.Count - 1 do
    begin
      Band := Groups[I].Bands[J];
      Band.Selected := Band.FDragSelect;
    end;
  end; }
end;

procedure TWMPlanner.DrawDragSelectRect;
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

    if L.Top = L.Bottom then exit;
    if L.Left = L.Right then exit;

    // 윗줄
    if Top >= TimeZoneProperty.Height then
    begin
      PatBlt(FDragSelectDC, L.Left + 1, L.Top, L.Right - L.Left - 1, 1, PATINVERT);
    end;

    // 아랫줄
    if Bottom < ClientHeight - FHorzScrollHeight - 1 then
    begin
      PatBlt(FDragSelectDC, L.Left + 1, L.Bottom - 1, L.Right - L.Left - 1, 1, PATINVERT);
    end;

    // 오른줄
    if Right < ClientWidth - FVertScrollWidth - 1 then
    begin
      PatBlt(FDragSelectDC, L.Right, L.Top, 1, L.Bottom - L.Top, PATINVERT);
    end;

    // 왼줄
    if Left >= 0 then
      PatBlt(FDragSelectDC, L.Left, L.Top, 1, L.Bottom - L.Top, PATINVERT);
  end;
end;

procedure TWMPlanner.DrawDragLinePrev;
var
  P: TPoint;
  X, iPos: Integer;
begin
  if not FDragDrawed then exit;

  if FDragDC = 0 then exit;
  if FDragBitmap = nil then exit;
  if FDragXPos < 0 then exit;
  if FDragXPos > ClientWidth - FVertScrollWidth then exit;

  P.Y := FTimeZoneProperty.Height;
  P.X := FDragXPos;
//    GetParentForm(Self).Caption := '2 : ' + IntToStr(FDragXPos);

  BitBlt(FDragDC, P.X - (20 div 2), P.Y, 20, ClientHeight - P.Y - FHorzScrollHeight, FDragBitmap.Canvas.Handle, 0, 0, SRCCOPY);

  FDragDrawed := False;
end;

procedure TWMPlanner.DrawDragLineNext;
var
  P: TPoint;
  I, J, K: Integer;
  Band: TBand;
  R: TRect;
begin
  if FDragDrawed then exit;

  if FDragDC = 0 then exit;
  if FDragBitmap = nil then exit;
  if FDragXPos < 0 then exit;
  if FDragXPos > ClientWidth - FVertScrollWidth then exit;

  P.Y := FTimeZoneProperty.Height;
  P.X := FDragXPos;
//    GetParentForm(Self).Caption := '1 : ' + IntToStr(FDragXPos);

  FDragBitmap.Width   := 20;
  FDragBitmap.Height  := ClientHeight - FHorzScrollHeight;
  BitBlt(FDragBitmap.Canvas.Handle, 0, 0, FDragBitmap.Width, FDragBitmap.Height, Canvas.Handle, P.X - (FDragBitmap.Width div 2), P.Y, SRCCOPY);

  FDragBrush.Color := clBlack;
  FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);
  PatBlt(FDragDC, P.X, P.Y, 1, ClientHeight - P.Y - FHorzScrollHeight - 1, PATCOPY);

  if FDragXPos = GetXPosFromUnitNumber(UnitNumber) then
  begin
    // Top line
    MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), P.Y, nil);
    LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), P.Y);
  end;

  // Band
  for I := 0 to GroupCount - 1 do
  begin
    for J := 0 to Groups[I].Bands.Count - 1 do
    begin
      Band := Groups[I].Bands[J];
      for K := 0 to Band.Displays.Count - 1 do
      begin
        R := Band.Displays[K].DisplayRect;

        if (R.Left = P.X + 1) or (R.Right = P.X) then
        begin
          if R.Top >= GroupPanel.DisplayRect.Top then
          begin
            MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Top, nil);
            LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Top);
          end;

          if (R.Bottom < ClientHeight - P.Y - FHorzScrollHeight - 1) and
             (R.Bottom <= GroupPanel.DisplayRect.Bottom) then
          begin
            MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Bottom, nil);
            LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Bottom);
          end;
        end;
      end;
    end;
  end;

  if FDragXPos = GetXPosFromUnitNumber(UnitNumber) then
  begin
    // Bottom line
    MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), ClientHeight - FHorzScrollHeight - 1, nil);
    LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), ClientHeight - FHorzScrollHeight - 1);
  end;

{  // 밴드의 시작점과 만나는 부분은 제외 (지움)
  for I := 0 to DragBands.Count - 1 do
  begin
    Band := DragBands[I];
    for J := 0 to Band.Displays.Count - 1 do
    begin
      R := Band.Displays[J].DisplayRect;

      if R.Left = P.X + 1 then
      begin
        if R.Top < GroupPanel.DisplayRect.Top then R.Top := GroupPanel.DisplayRect.Top - 1;
        if R.Bottom > GroupPanel.DisplayRect.Bottom then
        begin
          R.Bottom := GroupPanel.DisplayRect.Bottom;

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
  end; }

  FDragDrawed := True;
end;

procedure TWMPlanner.DrawTrimBandRect;
var
  I, J: Integer;
  Band: TBand;
  R, L: TRect;
  V: Integer;
begin
  if FTrimDC = 0 then exit;
  if FDragBands.Count <= 0 then exit;

  for I := 0 to FDragBands.Count - 1 do
  begin
    Band := FDragBands[I];
    for J := 0 to Band.DragDisplays.Count - 1 do
    begin
      R := Band.DragDisplays[J].DisplayRect;
//    GetParentForm(Self).Caption := IntToStr(R.Top);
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
        if L.Top < TimeZoneProperty.Height then
          L.Top := TimeZoneProperty.Height;
        if L.Bottom > ClientHeight - FHorzScrollHeight - 1 then
          L.Bottom := ClientHeight - FHorzScrollHeight - 1;

        if L.Left >= ClientWidth - FVertScrollWidth then
          L.Left := ClientWidth - FVertScrollWidth;
        if L.Right >= ClientWidth - FVertScrollWidth - 1 then
          L.Right := ClientWidth - FVertScrollWidth - 1;

        if L.Top = L.Bottom then Continue;
        if L.Left = L.Right then Continue;

{        L := R;

        if L.Right >= ClientWidth - FVertScrollWidth then
          L.Right := ClientWidth - FVertScrollWidth + 2;

        if L.Left >= ClientWidth - FVertScrollWidth then
          L.Left := ClientWidth - FVertScrollWidth + 2;

        if L.Left <= 1 then
          L.Left := 1;

        if L.Right <= 1 then
          L.Right := 1;

        if Abs(L.Left - L.Right) <= 5 then Continue;

        if L.Top < GroupPanel.DisplayRect.Top then
          L.Top := GroupPanel.DisplayRect.Top;

        if L.Bottom > GroupPanel.DisplayRect.Bottom then
          L.Bottom := GroupPanel.DisplayRect.Bottom; }

        // 윗줄
        if (Top >= GroupPanel.DisplayRect.Top) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FTrimDC, L.Left + 3, L.Top, L.Right - L.Left - 6, 3, PATINVERT);

        // 아랫줄
        if (Bottom <= GroupPanel.DisplayRect.Bottom) {and
           ((Left > FCompositionBarProperty.Width) or (Right < ClientWidth - FVertScrollWidth - 2))} then
          PatBlt(FTrimDC, L.Left + 3, L.Bottom - 3, L.Right - L.Left - 6, 3, PATINVERT);

        // 오른줄
        if Right < ClientWidth - FVertScrollWidth - 1 then
          PatBlt(FTrimDC, L.Right - 3, L.Top, 3, L.Bottom - L.Top, PATINVERT);

        // 왼줄
        if (Left > 0) and (Left < ClientWidth - FVertScrollWidth - 1) then
          PatBlt(FTrimDC, L.Left, L.Top, 3, L.Bottom - L.Top, PATINVERT);
      end;
    end;
  end;
end;

function TWMPlanner.GetDragRect: TRect;
var
  I, J: Integer;
  R: TRect;
  Band: TBand;
  TempGroup, DragGroup: TGroup;
  DragIndex: Integer;
begin
  Result := Rect(MaxInt, MaxInt, 0, 0);

  TempGroup := nil;
  DragIndex := GroupCount;
  for I := 0 to DragBands.Count - 1 do
  begin
    Band := DragBands[I];
    with Band do
    begin
      DragGroup := DragTargetGroup;
      if DragGroup = nil then
      begin
        if (Group <> nil) and (Group <> DragSourceGroup) then
          Inc(DragIndex);

        Band.DragTargetIndex := DragIndex;

        DragGroup := Groups[GroupCount - 1];
        R := DragGroup.DisplayRect;

        R.Top    := R.Top - (Band.DragTargetIndex - GroupCount + 1) * 19 + (Band.DragTargetIndex - GroupCount + 1);
        R.Bottom := R.Top + 19;

        TempGroup := Band.DragSourceGroup;
      end
      else
      begin
        R := DragGroup.ClientRect;
        R.TopLeft     := DragGroup.ClientToParent(R.TopLeft);
        R.BottomRight := DragGroup.ClientToParent(R.BottomRight);
      end;

      if R.Bottom > GroupPanel.Top + GroupPanel.ClientHeight + 1 then R.Bottom := GroupPanel.Top + GroupPanel.ClientHeight + 1;

      InflateRect(R, -1, -1);
//      Result := R;
      for J := 0 to DragDisplays.Count - 1 do
      begin
        R.Left  := GetXPosFromDateTime(DragDisplays[J].DisplayStart);
        R.Right := GetXPosFromDateTime(DragDisplays[J].DisplayEnd);

        if Result.Left > R.Left then Result.Left := R.Left;
        if Result.Top > R.Top then Result.Top := R.Top;
        if Result.Right < R.Right then Result.Right := R.Right;
        if Result.Bottom < R.Bottom then Result.Bottom := R.Bottom;
      end;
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

procedure TWMPlanner.CreateDragImage(ARect: TRect);
var
  Bitmap: TBitmap;
  I, J, W, H, MinXPos, MaxXPos, XOffSet: Integer;
  R, C, O, T, VideoRect, AudioRect: TRect;
  Band: TBand;
  Group, DragGroup: TGroup;
begin
  O := ARect;
  FDragLeftOffet := 0;
  MinXPos := GetXPosFromUnitNumber(ViewMinUnitNumber);
  if (ARect.Left < MinXPos - ClientWidth) then
  begin
    FDragLeftOffet := MinXPos - ClientWidth - ARect.Left;
  end
  else FDragLeftOffet := 0;

  FDragRightOffset := 0;
  MaxXPos := GetXPosFromUnitNumber(ViewMaxUnitNumber);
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
      if (W > 4096) or (H > 4096) then //exit;
        ShowMessage('Large !!!');
      if (W <= 0) or (H <= 0) then //exit;
        ShowMessage('Small !!!');
      Width  := W;//ARect.Right - ARect.Left;
      Height := H;//ARect.Bottom - ARect.Top;

      Canvas.Brush.Color := clBtnFace;
      Canvas.FillRect(Rect(0, 0, Width, Height));

      Group := nil;
      for I := 0 to DragBands.Count - 1 do
      begin
        Band := DragBands[I];
        with Band do
        begin
          DragGroup := DragTargetGroup;
          for J := 0 to Band.DragDisplays.Count - 1 do
          begin
            if DragGroup = nil then
            begin
              DragGroup := Groups[GroupCount - 1];
              R := DragGroup.DisplayRect;

              R.Top    := R.Bottom + (Band.DragTargetIndex - GroupCount) * 19 - (Band.DragTargetIndex - GroupCount) - 1;
              R.Bottom := R.Top + 19;
            end
            else
            begin
              R := DragGroup.ClientRect;
              R.TopLeft     := DragGroup.ClientToParent(R.TopLeft);
              R.BottomRight := DragGroup.ClientToParent(R.BottomRight);
            end;

            InflateRect(R, -1, -1);

            R.Left  := GetXPosFromDateTime(Band.DragDisplays[J].DisplayStart);
            R.Right := GetXPosFromDateTime(Band.DragDisplays[J].DisplayEnd);

            R.TopLeft := ClientToScreen(R.TopLeft);
            R.BottomRight := ClientToScreen(R.BottomRight);

            R.TopLeft := FDragControl.ScreenToClient(R.TopLeft);
            R.BottomRight := FDragControl.ScreenToClient(R.BottomRight);

            R.Left    := R.Left - O.Left - FDragLeftOffet;
            R.Top     := R.Top - O.Top;
            R.Right   := R.Right - O.Left - FDragLeftOffet;
            R.Bottom  := R.Bottom - O.Top;

            if (DragTargetGroup <> nil) then
            begin
              // Band Fill Rect
              Canvas.Brush.Color := $008F9580;
              Canvas.FillRect(R);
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

            Canvas.Font.Assign(Font);
            if Band.Selected then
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
  {          if Band.InPoint = Band.OrgInPoint then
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
            if Band.OutPoint = Band.OrgOutPoint then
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
            Canvas.TextRect(T, T.Left + 1, T.Top + 1, Attribute.Caption);
          end;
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

procedure TWMPlanner.DoStartDrag(var DragObject: TDragObject);
var
  I, J, F: Integer;
  Band, DragBand: TBand;
  R, T, O: TRect;
  Group: TGroup;
  P, A: TPoint;
begin
  inherited DoStartDrag(DragObject);
  GetCursorPos(P);
  P := ScreenToClient(P);
{  GetCursorPos(A);
  A := FDragControl.ScreenToClient(A);  }
  F := GetUnitNumberFromXPos(P.X);
  P.X := GetXPosFromUnitNumber(F);

//  if FDragBands.Count <= 0 then
//  begin
    if SelectedBands.Count <= 0 then exit;
    FDragBands.Assign(SelectedBands);
    for I := 0 to FDragBands.Count - 1 do
      FDragBands[I].DragDisplays.Assign(FDragBands[I].SelectedDisplays);

//      for I := 0 to FDragBands[0].SelectedList.Count - 1 do
//        ShowMessage(DatetimeToStr(PBandDisplay(FDragBands[0].SelectedList[I])^.displayStart));
//  end;

  FDragOrgRect := GetDragRect;
  FDragX := P.X;// - FDragOrgRect.Left;
  CreateDragImage(FDragOrgRect);

  FDragHotSpotX := P.X;
  FDragXPos := FDragOrgRect.Left;// + 1;
  FDragMoveUnits := 0;
  FDragSaveHotSpotX := 0;
  if TimeZoneProperty.Snap then DrawDragLineNext;

  FDragSourceGroup := GetGroupAt(P.X, P.Y);
  FDragTargetGroup := GetGroupAt(P.X, P.Y);
  FDragImage.SetDragImage(0, P.X - FDragOrgRect.Left - FDragLeftOffet, P.Y - FDragOrgRect.Top);
  FDragImage.BeginDrag(FDragControl.Handle, P.X, P.Y);
//  FDragX := FDragImage.GetHotSpot.X;

  FDragSourcePoint := P;//Point(X, Y);
  FDragTargetPoint := P;//Point(X, Y);
//  Screen.Cursor := crDrag;
  ShowCursor(True);


//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FDragBandPassible := False;
end;

procedure TWMPlanner.DoDragEnter(Source: TObject; X, Y: Integer);
var
  I, J, F: Integer;
  Band, DragBand: TBand;
  R, T, O: TRect;
  Group: TGroup;
  P, A: TPoint;
begin
  if FDragBands.Count <= 0 then exit;

  P := Point(X, Y);
  F := GetUnitNumberFromXPos(P.X);
  P.X := GetXPosFromUnitNumber(F);

  FDragOrgRect := GetDragRect;
  FDragX := P.X;// - FDragOrgRect.Left;
  CreateDragImage(FDragOrgRect);

  FDragHotSpotX := 0;
  FDragXPos := FDragOrgRect.Left;// + 1;
  FDragMoveUnits := 0;
  FDragSaveHotSpotX := 0;

  if TimeZoneProperty.Snap then DrawDragLineNext;

  FDragSourceGroup := GetGroupAt(P.X, P.Y);
  FDragTargetGroup := GetGroupAt(P.X, P.Y);
  FDragImage.SetDragImage(0, P.X - FDragOrgRect.Left - FDragLeftOffet, P.Y - FDragOrgRect.Top);
  FDragImage.BeginDrag(FDragControl.Handle, P.X, P.Y);
//  FDragX := FDragImage.GetHotSpot.X;

  FDragSourcePoint := P;//Point(X, Y);
  FDragTargetPoint := P;//Point(X, Y);
//  Screen.Cursor := crDrag;
  ShowCursor(True);

//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FDragBandPassible := False;
end;

procedure TWMPlanner.DoDragOver(Source: TDragObject; X, Y: Integer; CanDrop: Boolean);
var
  I, J, K, HotSpotX, Gap: Integer;
  Group, MaxGroup, MinGroup: TGroup;
  Band, DragBand: TBand;
  Moved: Boolean;
  U: Integer;
  MovingUnits, SubUnits, Dur, DragUnit: Integer;
  R, T: TRect;
  A: TPoint;
  AAA: Integer;
  LeftLimit: Boolean;
  NewRailXPos: Integer;
  HitTests: THitTests;

{  procedure DoDragSplitterRight(X, Y: Integer; ABand: TBand);
  var
    XPos, Units, I, J: Integer;
    D, O: TRect;
  begin
    for I := 0 to ABand.DisplayCount - 1 do
    begin
      O := ABand.Displays[I].DisplayRect;

      // Chekcking 0 Frame
      XPos := GetXPosFromUnitNumber(0);
    //    GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(FDragImage.GetHotSpot.X - HorzScrollPos) + ' : ' + IntToStr(SplitPos) + ' : ' + IntToStr(D.Left) + ' : ' + IntToStr(ABand.FDragInPoint);
      if (X < FDragImage.GetHotSpot.X - HorzScrollPos) and (D.Left = XPos) then
      begin
        FDragHotSpotX := FDragImage.GetHotSpot.X - HorzScrollPos;
        FDragUnits := 0 - GetUnitNumberFromDateTime(ABand.Displays[I].DisplayStart);
        FDragXPos := XPos;
        exit;
      end;

      // Chekcking 0 Frame
    {    SplitPos := GetXPosFromUnitNumber(0);
      if D.Left < SplitPos then
      begin
        FDragHotSpotX := XPos + (SplitPos - D.Left);
        FDragUnits := 0 - ABand.InPoint;
        FDragXPos := SplitPos;
        exit;
      end; }

{      XPos  := GetXPosFromUnitNumber(UnitNumber);
      Units := UnitNumber;

      for J := 0 to ABand.DragDisplayCount - 1 do
      begin
        D := ABand.DragDisplays[J].DisplayRect;

        if Inrange(D.Left, XPos - 20, XPos - 1) then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
          FDragUnits := Units - GetUnitNumberFromDateTime(ABand.Displays[I].DisplayStart);
          FDragXPos := XPos;
          break;
        end
        else if Inrange(D.Right, XPos - 20, XPos - 1) then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
          FDragUnits := Units - GetUnitNumberFromDateTime(ABand.Displays[I].DisplayEnd);
          FDragXPos := XPos;
          break;
        end;
      end;
    end;
  end;

  procedure DoDragSplitterLeft(X, Y: Integer; ABand: TBand);
  var
    XPos, Units, I, J: Integer;
    D, O: TRect;
  begin
    for I := 0 to ABand.DisplayCount - 1 do
    begin
      O := ABand.Displays[I].DisplayRect;

      // Chekcking 0 Frame
      XPos := GetXPosFromUnitNumber(0);
      if D.Left <= XPos + 20 then
      begin
        FDragHotSpotX := FDragImage.GetHotSpot.X - HorzScrollPos;// XPos + (XPos - D.Left);
        FDragUnits := 0 - GetUnitNumberFromDateTime(ABand.Displays[I].DisplayStart);
        FDragXPos := XPos;
    //    GetParentForm(Self).Caption := IntToStr(FDragHotSpotX) + ' : ' + IntToStr(FDragUnits) + ' : ' + IntToStr(FDragXPos);
        exit;
      end;

      XPos  := GetXPosFromUnitNumber(UnitNumber);
      Units := UnitNumber;

      for J := 0 to ABand.DragDisplayCount - 1 do
      begin
        D := ABand.DragDisplays[J].DisplayRect;

        if Inrange(D.Left, XPos + 1, XPos + 20) then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
          FDragUnits := Units - GetUnitNumberFromDateTime(ABand.Displays[I].DisplayStart);
          FDragXPos := XPos;
          break;
        end
        else if Inrange(D.Right, XPos + 1, XPos + 20) then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
          FDragUnits := Units - GetUnitNumberFromDateTime(ABand.Displays[I].DisplayEnd);
          FDragXPos := XPos;
          break;
        end;
      end;
    end;

  //    GetParentForm(Self).Caption := IntToStr(FDragHotSpotX) + ' : ' + IntToStr(FDragUnits) + ' : ' + IntToStr(FDragXPos);
  //    if (FDragHotSpotX <> 0) and (FDragHotSpotX <= FDragImage.GetHotSpot.X) then
  //      FDragHotSpotX := FDragImage.GetHotSpot.X + 1;
  end; }

  procedure DoDragBandRight(X, Y: Integer; ABand, BBand: TBand);
  var
    I, J, K: Integer;
    R, O, D: TRect;
  begin
    for I := 0 to BBand.Displays.Count - 1 do
    begin
      R := BBand.Displays[I].DisplayRect;

      for J := 0 to ABand.SelectedDisplays.Count - 1 do
      begin
        O := ABand.SelectedDisplays[J].DisplayRect;

        for K := 0 to ABand.DragDisplays.Count - 1 do
        begin
          D := ABand.DragDisplays[K].DisplayRect;

          if Inrange(D.Left, R.Left - 20, R.Left - 1) then
          begin
            FDragHotSpotX  := R.Left + (FDragSourcePoint.X - O.Left);
            FDragMoveUnits := GetUnitNumberFromDateTime(BBand.Displays[I].DisplayStart) - GetUnitNumberFromDateTime(ABand.SelectedDisplays[J].DisplayStart);
            FDragXPos      := R.Left - 1;
            exit;
          end
          else if Inrange(D.Left, R.Right - 20, R.Right - 1) then
          begin
            FDragHotSpotX  := R.Right + (FDragSourcePoint.X - O.Left);
            FDragMoveUnits := GetUnitNumberFromDateTime(BBand.Displays[I].DisplayEnd) - GetUnitNumberFromDateTime(ABand.SelectedDisplays[J].DisplayStart);
            FDragXPos      := R.Right;
            exit;
          end
          else if Inrange(D.Right, R.Left - 20, R.Left - 1) then
          begin
            FDragHotSpotX  := R.Left + (FDragSourcePoint.X - O.Right);
            FDragMoveUnits := GetUnitNumberFromDateTime(BBand.Displays[I].DisplayStart) - GetUnitNumberFromDateTime(ABand.SelectedDisplays[J].DisplayEnd);
            FDragXPos      := R.Left - 1;
            exit;
          end
          else if Inrange(D.Right, R.Right - 20, R.Right - 1) then
          begin
            FDragHotSpotX  := R.Right + (FDragSourcePoint.X - O.Right);
            FDragMoveUnits := GetUnitNumberFromDateTime(BBand.Displays[I].DisplayEnd) - GetUnitNumberFromDateTime(ABand.SelectedDisplays[J].DisplayEnd);
            FDragXPos      := R.Right;
            exit;
          end;
        end;
      end;
    end;
  end;

  procedure DoDragBandLeft(X, Y: Integer; ABand, BBand: TBand);
  var
    I, J, K: Integer;
    R, D, O: TRect;
  begin
    for I := 0 to BBand.Displays.Count - 1 do
    begin
      R := BBand.Displays[I].DisplayRect;

      for J := 0 to ABand.SelectedDisplays.Count - 1 do
      begin
        O := ABand.SelectedDisplays[J].DisplayRect;

        for K := 0 to ABand.DragDisplays.Count - 1 do
        begin
          D := ABand.DragDisplays[K].DisplayRect;

          if Inrange(D.Left, R.Left + 1, R.Left + 20) then
          begin
            FDragHotSpotX  := R.Left + (FDragSourcePoint.X - O.Left);
            FDragMoveUnits := GetUnitNumberFromDateTime(BBand.Displays[I].DisplayStart) - GetUnitNumberFromDateTime(ABand.SelectedDisplays[J].DisplayStart);
            FDragXPos      := R.Left - 1;
            exit;
          end
          else if Inrange(D.Left, R.Right + 1, R.Right + 20) then
          begin
            FDragHotSpotX  := R.Right + (FDragSourcePoint.X - O.Left);
            FDragMoveUnits := GetUnitNumberFromDateTime(BBand.Displays[I].DisplayEnd) - GetUnitNumberFromDateTime(ABand.SelectedDisplays[J].DisplayStart);
            FDragXPos      := R.Right;
            exit;
          end
          else if Inrange(D.Right, R.Left + 1, R.Left + 20) then
          begin
            FDragHotSpotX  := R.Left + (FDragSourcePoint.X - O.Right);
            FDragMoveUnits := GetUnitNumberFromDateTime(BBand.Displays[I].DisplayStart) - GetUnitNumberFromDateTime(ABand.SelectedDisplays[J].DisplayEnd);
            FDragXPos      := R.Left - 1;
            exit;
          end
          else if Inrange(D.Right, R.Right + 1, R.Right + 20) then
          begin
            FDragHotSpotX  := R.Right + (FDragSourcePoint.X - O.Right);
            FDragMoveUnits := GetUnitNumberFromDateTime(BBand.Displays[I].DisplayEnd) - GetUnitNumberFromDateTime(ABand.SelectedDisplays[J].DisplayEnd);
            FDragXPos      := R.Right;
            exit;
          end;
        end;
      end;
    end;
  end;

begin
//      FDragImage.DragMove(X, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
//      exit;
//  GetParentForm(Self).Caption := IntToStr(Y);// + ' : ' + IntToStr(FDragOrgRect.Top);
  Moved := False;
  if CanDrop then
  begin
      U := GetUnitNumberFromXPos(X);
//  GetParentForm(Self).Caption := IntToStr(F) + ' : ' + IntToStr(FDragX) + ' : ' +
//                                                       IntToStr(GetUnitNumberFromXPos(FDragX)) + ' : ' +
//                                                       IntToStr(GetUnitNumberFromXPos(FDragX + FDragLeftOffet)) + ' : ' +
//                                                       IntToStr(GetUnitNumberFromXPos(FDragX - FDragRightOffset));

//    FDragImage.BeginDrag(Handle, X, Y);
    FDragImage.ShowDragImage;
    Group := GetGroupAt(X, Y);
//  GetParentForm(Self).Caption := IntToStr(Group.Index) + ' : ' + IntToStr(FDragTargetGroup.Index);
    if (FDragTargetGroup <> Group) then
    begin
      HitTests := GetHitTestInfoAt(X, Y);
      if (htBlank in HitTests) or (htGroup in HitTests) then
      begin
        MinGroup := GetDragMinGroup;
        Gap := GetDragGapGroup(FDragSourceGroup, Group);
        for I := 0 to DragBands.Count - 1 do
        begin
          Band := DragBands[I];
          if (MinGroup = nil) or ((MinGroup <> nil) and (MinGroup.Index + Gap >= 0)) then
          begin
            if MoveDragGroup(Band, Gap) then Moved := True;
          end;
        end;
      end;
      FDragTargetGroup := Group;
    end;

    if Moved then
    begin
      DrawDragLinePrev;
      HotSpotX := FDragImage.GetHotSpot.X;
      FDragOrgRect := GetDragRect;
      FDragImage.EndDrag;
      FDragImage.Free;
      FDragImage := nil;

      CreateDragImage(FDragOrgRect);

      U := GetUnitNumberFromXPos(X);
      if FDragLeftOffet <= 0 then
        FDragImage.SetDragImage(0, HotSpotX, Y - FDragOrgRect.Top)
      else
        FDragImage.SetDragImage(0, GetXPosFromUnitNumber(U) - FDragOrgRect.Left - FDragLeftOffet, Y - FDragOrgRect.Top);
      FDragImage.BeginDrag(FDragControl.Handle, GetXPosFromUnitNumber(U), Y);
      FDragSaveHotSpotX := 0;
    end;

{    if Abs(X - FDragSourcePoint.X) < TimeZoneProperty.DelimiterIntervalWidth then
    else }if TimeZoneProperty.Snap and (X > FDragTargetPoint.X) then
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
        for I := 0 to DragBands.Count - 1 do
        begin
          Band := DragBands[I];

//          DoDragSplitterRight(X, Y, Track);
//          if FDragHotSpotX > 0 then break;

          for J := 0 to GroupCount - 1 do
          begin
            Group := Groups[J];
            for K := 0 to Group.Bands.Count - 1 do
            begin
//              if not Group.Bands[K].Selected then
              DoDragBandRight(X, Y, Band, Group.Bands[K]);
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
    else if TimeZoneProperty.Snap and (X < FDragTargetPoint.X) then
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
        for I := 0 to DragBands.Count - 1 do
        begin
          Band := DragBands[I];

//          DoDragSplitterLeft(X, Y, Track);
//          if FDragHotSpotX > 0 then break;

          for J := 0 to GroupCount - 1 do
          begin
            Group := Groups[J];
            for K := 0 to Group.Bands.Count - 1 do
            begin
//              if not Group.Bands[K].Selected then
              DoDragBandLeft(X, Y, Band, Group.Bands[K]);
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
    if not (TimeZoneProperty.Snap) or (FDragHotSpotX <= 0) then
    begin
      if X <= FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPos then
      begin
        U := GetUnitNumberFromXPos(FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPos);
        FDragImage.DragMove(FDragImage.GetHotSpot.X + FDragLeftOffet - HorzScrollPos, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      end
      else
      begin
        U := GetUnitNumberFromXPos(X);
        FDragImage.DragMove(GetXPosFromUnitNumber(U), FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      end;
      MovingUnits := U - GetUnitNumberFromXPos(FDragSourcePoint.X);



//      F := GetUnitNumberFromXPos(X);
//      MovingFrames := F - GetUnitNumberFromXPos(FDragSourcePoint.X);

      LeftLimit := False;
      SubUnits := 0;
      for I := 0 to DragBands.Count - 1 do
      begin
        DragBand := DragBands[I];
        for J := 0 to DragBand.DragDisplays.Count - 1 do
        begin
          with DragBand.DragDisplays[J] do
          begin
            DisplayStart := GetDateTimeAddUnitNumber(DragBand.SelectedDisplays[J].DisplayStart, MovingUnits);
            DisplayEnd   := GetDateTimeAddUnitNumber(DragBand.SelectedDisplays[J].DisplayEnd, MovingUnits);
//      GetParentForm(Self).Caption := IntToStr(MovingUnits) + ' : ' + IntToStr(U) + ' : ' + IntToStr(GetUnitNumberFromXPos(FDragSourcePoint.X)) + ' : ' + DateTimeToStr(DisplayStart);

{            if DisplayStart < TimeZoneProperty.DisplayStart then
            begin
              DisplayStart := DragBand.Attribute.StartTime;
              DisplayEnd   := DragBand.Attribute.EndTime;
            end;

            if (DisplayRect.Left <= GetXPosFromUnitNumber(0)) then
            begin
              SubUnits := GetUnitNumberFromDateTime(DisplayStart);
              DisplayStart := GetDateTimeFromUnitNumber(GetUnitNumberFromDateTime(DisplayStart) - SubUnits);
              DisplayEnd   := GetDateTimeFromUnitNumber(GetUnitNumberFromDateTime(DisplayEnd) - SubUnits);
            end; }
          end;
        end;
        DragBand.DragDisplayUpdates;
      end;
    end
    else if (TimeZoneProperty.Snap) and (FDragSaveHotSpotX <> FDragHotSpotX) then
    begin
      for I := 0 to DragBands.Count - 1 do
      begin
        DragBand := DragBands[I];
        for J := 0 to DragBand.DragDisplays.Count - 1 do
        begin
          with DragBand.DragDisplays[J] do
          begin
            DisplayStart := GetDateTimeAddUnitNumber(DragBand.SelectedDisplays[J].DisplayStart, FDragMoveUnits);
            DisplayEnd   := GetDateTimeAddUnitNumber(DragBand.SelectedDisplays[J].DisplayEnd, FDragMoveUnits);
//      GetParentForm(Self).Caption := IntToStr(FDragMoveUnits) + ' : ' + DateTimeToStr(DisplayStart);

{            if DisplayStart < TimeZoneProperty.DisplayStart then
            begin
              DisplayStart := DragBand.Attribute.StartTime;
              DisplayEnd   := DragBand.Attribute.EndTime;
            end; }
          end;
        end;
        DragBand.DragDisplayUpdates;
      end;
      // DragMove를 2번 해줘야 맨 왼쪽의 라인이 겹치지 않음
      FDragImage.DragMove(FDragHotSpotX, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      DrawDragLineNext;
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
end;

procedure TWMPlanner.DoDragDrop(Source: TObject; X, Y: Integer);
var
  I, J, K: Integer;
  TargetBand, SubBand, DragBand: TBand;
  Group: TGroup;
  R: TRect;
  UnitStart, UnitEnd: Integer;
begin
  DrawDragLinePrev;
//  DrawRailPrev;
//  FRailPainted := False;
  if Assigned(FOnBandDragDropEvent) then FOnBandDragDropEvent(Self, Source, X, Y);
  // 드래그한 밴드 추가
{  for I := 0 to DragBands.Count - 1 do
  begin
    DragBand := DragBands[I];
    if (DragBand.DragTargetGroup <> nil) then
    begin
      // 드래그한 트랙에 원본 트랙이 존재할 경우 처리
      for J := 0 to DragBand.Displays.Count - 1 do
      begin

      UnitStart := GetUnitNumberFromDateTime(DragBand.Displays[J].DisplayStart);
      UnitEnd   := GetUnitNumberFromDateTime(DragBand.Displays[J].DisplayEnd);

      R := DragBand.Displays[J].DisplayRect;
      R.Left  := GetXPosFromUnitNumber(UnitStart + FDragMoveUnits);
      R.Right := GetXPosFromUnitNumber(UnitEnd + FDragMoveUnits);
      for K := DragBand.DragTargetGroup.Bands.Count - 1  downto 0 do
      begin
        TargetBand := DragBand.DragTargetGroup.Bands[K];

        if (not (DragBand.Selected) or not (TargetBand.Selected)) and
           (BandInRect(TargetBand, R)){ and
           (DragBand.InPoint <> TargetBand.InPoint) and
           (DragBand.OutPoint <> TargetBand.OutPoint)} {then
        begin
        end;
      end;
      end;

      // 드래그한 트랙과 원본 트랙이 같으면 이동, 같지 않으면 삭제 처리
      if (DragBand.DragSourceGroup <> nil) and
         (DragBand.DragSourceGroup = DragBand.DragTargetGroup) then
      begin
        for J := DragBand.DragSourceGroup.Bands.Count - 1 downto 0 do
        begin
          SubBand := DragBand.DragSourceGroup.Bands[J];

{          if {(SubBand.Selected) and}
{             (SubBand.InPoint = DragBand.InPoint) and
             (SubBand.OutPoint = DragBand.OutPoint) then }
{          begin
            SubBand.Attribute.StartTime := GetDateTimeFromUnitNumber( OrgInPoint   := SubBand.OrgInPoint + (DragBand.DragInPoint - SubBand.InPoint);
            SubBand.OrgOutPoint  := SubBand.OrgOutPoint + (DragBand.DragOutPoint - SubBand.OutPoint);
            SubBand.InPoint      := DragBand.DragInPoint;
            SubBand.OutPoint     := DragBand.DragOutPoint;
            break;
          end;
        end;
//  DrawRailPrev;
//        DragBand.DragSourceGroup.Repaint;
//  DrawRailNext;
      end
      else
      begin
        if (DragBand.DragSourceGroup <> nil) then
          for J := DragBand.DragSourceGroup.Bands.Count - 1 downto 0 do
          begin
            SubBand := DragBand.DragSourceGroup.Bands[J];
            if {(SubBand.Selected) and}
{               (SubBand.InPoint = DragBand.InPoint) and
               (SubBand.OutPoint = DragBand.OutPoint) then
            begin
              DragBand.DragSourceGroup.Bands.Delete(J);
              break;
            end;
          end;

        SubBand := DragBand.DragTargetGroup.Bands.Add;
        SubBand.Assign(DragBand);
        SubBand.OrgInPoint       := DragBand.OrgInPoint + (DragBand.DragInPoint - DragBand.InPoint);
        SubBand.OrgOutPoint      := DragBand.OrgOutPoint + (DragBand.DragOutPoint - DragBand.OutPoint);
        SubBand.InPoint          := DragBand.DragInPoint;
        SubBand.OutPoint         := DragBand.DragOutPoint;
        SubBand.DragSourceGroup   := DragBand.DragTargetGroup;
        SubBand.DragTargetGroup   := DragBand.DragTargetGroup;
        SubBand.DragTargetIndex  := DragBand.DragTargetGroup.Index;
//        SubBand.Selected         := True;

//  DrawRailPrev;
//        if (DragBand.DragSourceGroup <> nil) then DragBand.DragSourceGroup.Repaint;
//        DragBand.DragTargetGroup.Repaint;
//  DrawRailNext;
      end;

{      SubBand := DragBand.DragTargetGroup.Bands.Add;
      SubBand.Assign(DragBand);
      SubBand.DragSourceGroup   := DragBand.DragTargetGroup;
      SubBand.DragTargetGroup   := DragBand.DragTargetGroup;
      SubBand.DragTargetIndex  := DragBand.DragTargetGroup.Index; }
{    end
    else
    begin
      Group := nil;
      // 드래그한 Grouposition이 nil 이면 새로운 Grouposition 생성
      if DragBand.BandType = ttVideo then
        if DragBand.DragTargetIndex > VideoCount - 1 then
          Group := AddGrouposition
        else Group := Groupositions[DragBand.DragTargetIndex]
      else if DragBand.BandType = ttAudio then
        if DragBand.DragTargetIndex > AudioCount - 1 then
          Group := AddAudioGrouposition
        else Group := AudioGroupositions[DragBand.DragTargetIndex];

      // 원본트랙 삭제
      if DragBand.DragSourceGroup <> nil then
        for J := DragBand.DragSourceGroup.Bands.Count - 1 downto 0 do
        begin
          SubBand := DragBand.DragSourceGroup.Bands[J];
          if {(SubBand.Selected) and}
{             (SubBand.InPoint = DragBand.InPoint) and
             (SubBand.OutPoint = DragBand.OutPoint) then
          begin
            DragBand.DragSourceGroup.Bands.Delete(J);
            break;
          end;
        end;

      if Group <> nil then
      begin
        if Group.GroupositionBar <> nil then Group.GroupositionBar.GroupositionStyle := csCollapse;
        SubBand := Group.Bands.Add;
        SubBand.Assign(DragBand);

        SubBand.OrgInPoint       := DragBand.OrgInPoint + (DragBand.DragInPoint - DragBand.InPoint);
        SubBand.OrgOutPoint      := DragBand.OrgOutPoint + (DragBand.DragOutPoint - DragBand.OutPoint);
        SubBand.InPoint          := DragBand.DragInPoint;
        SubBand.OutPoint         := DragBand.DragOutPoint;
        SubBand.DragSourceGroup   := Group;
        SubBand.DragTargetGroup   := Group;
        SubBand.DragTargetIndex  := Group.Index;
//        SubBand.Selected         := True;

//  DrawRailPrev;
//        if (DragBand.DragSourceGroup <> nil) then DragBand.DragSourceGroup.Repaint;
//        Group.Repaint;
//  DrawRailNext;
      end;
    end;
  end;

  for I := 0 to VideoCount - 1 do
  begin
    Group := Groupositions[I];
    for J := 0 to Group.Bands.Count - 1 do
    begin
      SubBand := Group.Bands[J];
      if not IsEqualGUID(SubBand.LinkedBandGUID, GUID_NULL) then SubBand.LinkedBand := FindBandByGUID(SubBand.LinkedBandGUID);
    end;
  end;

  for I := 0 to AudioCount - 1 do
  begin
    Group := AudioGroupositions[I];
    for J := 0 to Group.Bands.Count - 1 do
    begin
      SubBand := Group.Bands[J];
      if not IsEqualGUID(SubBand.LinkedBandGUID, GUID_NULL) then SubBand.LinkedBand := FindBandByGUID(SubBand.LinkedBandGUID);
    end;
  end;

  Invalidate;
//  ViewAreaRepaint;
//  DrawRailNext;
  if Assigned(FOnBandDragDropEvent) then FOnBandDragDropEvent(Self, Source, X, Y);

//  ShowCursor(False);
//  VideoGroup.Repaint;
//  AudioGroup.Repaint;
//  TimeZone.Repaint;


{  for I := SelectedBands.Count - 1 downto 0 do
  begin
    Band := SelectedBands[I];
    if Track.TrackType = ttVideo then
    begin
      for J := 0 to GroupositionList.Count - 1 to
        if Track = Groupositions[J].Tracks..
    ShowMessage(SelectedTracks[I].Grouposition.Name);
//    SelectedTracks[I].Grouposition;
  end;  }

//  SelectedTracks.Assign(DragTracks);

//  if FDragImage <> nil then ShowMessage('1');
end;

procedure TWMPlanner.DoDragCancel(Source: TObject; X, Y: Integer);
begin
  FDragBandPassible := False;

  if (FDragImage <> nil) then
  begin
    FDragImage.EndDrag;
    FDragImage.Free;
    FDragImage := nil;
  end;

  FDragSourceGroup := nil;
  FDragTargetGroup := nil;

  FDragBands.Clear;
//  ShowCursor(False);
end;

procedure TWMPlanner.DoDragLeave(Source: TObject; X, Y: Integer);
begin
  FDragBandPassible := False;

  if (FDragImage <> nil) then
  begin
    FDragImage.EndDrag;
    FDragImage.Free;
    FDragImage := nil;
  end;

  FDragSourceGroup := nil;
  FDragTargetGroup := nil;
  ShowCursor(False);
end;

procedure TWMPlanner.DoEndDrag(Target: TObject; X, Y: Integer);
begin
  inherited DoEndDrag(Target, X, Y);
//  if Assigned(FHorzScrollThread) and not (FHorzScrollThread.Suspended) then FHorzScrollThread.Suspend;

//  Invalidate; // Cancel 시 잔상 처리
  FDragBandPassible := False;

  if FDragImage <> nil then
  begin
    FDragImage.EndDrag;
    FDragImage.Free;
    FDragImage := nil;
  end;
  FDragSourceGroup := nil;
  FDragTargetGroup := nil;

  FDragBands.Clear;
  ShowCursor(False);

  FClicked := False;

  DrawDragLinePrev;
end;

procedure TWMPlanner.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
{const
  HitTestValues: array[htVideoBlank.. htNowhere] of String = ('VideoBlank', 'AudioBlank', 'Group', 'AudioGroup', 'VideoScroll', 'AudioScroll',
  'VideoBarBlank', 'AudioBarBlank', 'GroupBar', 'AudioGroupBar',
  'GroupVertSplit', 'GroupSplit', 'AudioGroupSplit', 'GroupHorzSplit',
  'HorzScroll', 'TimecodeBar', 'TimeZone', 'Rail', 'RailLine', 'ToLeft', 'ToRight', 'Nowhere'); }
var
{  THitTest = (htVideoBlank, htAudioBlank, htGroup, htAudioGroup, htVideoScroll, htAudioScroll,
              htVideoBarBlank, htAudioBarBlank, htGroupBar, htAudioGroupBar,
              htGroupBarVertSplit, htGroupSplit, htAudioGroupSplit, htGroupHorzSplit,
              htHorzScroll, htTimecodeBar, htTimeZone, htRail, htRailLine, htToLeft, htToRight, htNowhere); }


  P: TPoint;
//  B: TBitmap;
  I, XSub, HotSpotX, Gap: Integer;
  Group, DestGroup, MinGroup: TGroup;
  Band: TBand;
  HitTests: THitTests;
  ReDraw: Boolean;
  HitTestStr: String;
begin
//  FDragImage.HideDragImage;
{  FDragImage.SetDragImage(0, 2, 2);
  P := ClientToScreen(Point(X, Y));
  FDragImage.DragMove(P.X, P.Y); }
  inherited DragOver(Source, X, Y, State, Accept);
  if Assigned(FOnBandDragOverEvent) then FOnBandDragOverEvent(Self, Source, X, Y, State, Accept);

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

  DestGroup := GetGroupAt(X, Y);
//  Accept := True;
//  exit;
  Accept := (Accept and
            ((htGroup in HitTests) {or
             (htBlank in HitTests)}));// or
//             (FDragSourceGroup <> nil)));
{  Accept := (FDragSourceGroup <> nil) and
            (((FDragSourceGroup is TGrouposition) and (htGroup in HitTests) and (DestGroup <> nil) and (DestGroup.GroupositionBar <> nil) and not (DestGroup.GroupositionBar.BandLock)) or
             ((FDragSourceGroup is TAudioGrouposition) and (htAudioGroup in HitTests) and (DestGroup <> nil) and (DestGroup.GroupositionBar <> nil) and not (DestGroup.GroupositionBar.BandLock)) or
             ((FDragSourceGroup is TGrouposition) and (htVideoBlank in HitTests)) or
             ((FDragSourceGroup is TAudioGrouposition) and (htAudioBlank in HitTests)) or
             ((FDragSourceGroup is TGrouposition) and (htGroupBar in HitTests) and (DestGroupBar <> nil) and not (DestGroupBar.BandLock)) or
             ((FDragSourceGroup is TAudioGrouposition) and (htAudioGroupBar in HitTests) and (DestGroupBar <> nil) and not (DestGroupBar.BandLock)) or
             ((FDragSourceGroup is TGrouposition) and (htVideoBarBlank in HitTests)) or
             ((FDragSourceGroup is TAudioGrouposition) and (htAudioBarBlank in HitTests)) or
             (htToLeft in HitTests) or (htToRight in HitTests)); }
end;

procedure TWMPlanner.DoStartTrimBand(X, Y: Integer);
var
  I, F: Integer;
  P: TPoint;
  NewDisplay, SelectedDisplay: TBandDisplay;
  NewStart, NewEnd: TDateTime;
begin
  for I := 0 to 5 do
  begin
    if FTrimBandType = tbHead then FTrimBand := GetBandAt(X + I, Y)
    else FTrimBand := GetBandAt(X - I - 1, Y);
    if FTrimBand <> nil then break;
  end;

  P := Point(X, Y);
  if (FTrimBand <> nil) then
  begin
    for I := 0 to 5 do
    begin
      if FTrimBandType = tbHead then NewDisplay := FTrimBand.GetDisplayAt(X + I, Y)
      else NewDisplay := FTrimBand.GetDisplayAt(X - I - 1, Y);
      if NewDisplay <> nil then break;
    end;

    NewStart   := NewDisplay.DisplayStart;
    NewEnd     := NewDisplay.DisplayEnd;

    SelectedDisplay := FTrimBand.GetSelectedDisplayByTime(NewStart, NewEnd);
    if not (FTrimBand.Selected) or not Assigned(SelectedDisplay) then
    begin
      BandSeletedAll(False);
      ControlBandSelect(FTrimBand, NewStart, NewEnd, True);
      FTrimBand.Group.SelectedBand := FTrimBand;
    end;

    if FTrimBandType = tbHead then P.X := NewDisplay.DisplayRect.Left
    else P.X := NewDisplay.DisplayRect.Right;
  end;

  if SelectedBands.Count <= 0 then exit;

  FDragBands.Assign(SelectedBands);
  for I := 0 to FDragBands.Count - 1 do
    FDragBands[I].DragDisplays.Assign(FDragBands[I].SelectedDisplays);

  FDragSourcePoint := P;
  FDragTargetPoint := P;

  FDragHotSpotX := P.X;
  FDragXPos := P.X;
  FDragMoveUnits := 0;
  FDragSaveHotSpotX := 0;


//    DrawDragLineNext;

//  if Assigned(FHorzScrollThread) and (FHorzScrollThread.Suspended) then FHorzScrollThread.Resume;
  FTrimBanding := True;
  FTrimBandPassible := False;
  DrawTrimBandRect;
end;

procedure TWMPlanner.DoTrimBandOver(X, Y: Integer);
var
  I, J, K: Integer;
  Group: TGroup;
  Band, TrimBand: TBand;
  U: Integer;
  MovingUnits: Integer;

{  procedure DoTrimSplitterRight(X, Y: Integer; ABand: TBand);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
  begin
    O := ABand.DisplayRect;
    D := ABand.DragRect;

    if FTrimBandType = ttHead then
    begin
      // Chekcking 0 Frame
      XPos := GetXPosFromFrameNumber(0);
    //    GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(FDragImage.GetHotSpot.X - HorzScrollPos) + ' : ' + IntToStr(XPos) + ' : ' + IntToStr(D.Left) + ' : ' + IntToStr(ABand.FDragInPoint);
  //    if (D.Left <= XPos + 20) and (ABand.OrgInPoint = 0) then
      if (X < XPos) and (D.Left = XPos) then
      begin
        FDragHotSpotX := XPos;
        FDragFrames := 0 - ABand.InPoint;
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

      if FTrimBandType = ttHead then
      begin
        if Inrange(D.Left, XPos - 20, XPos - 1) {and (ABand.OrgInPoint <= FrameNumber)} {then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
          FDragFrames := Frame - ABand.InPoint;
          FDragXPos := XPos;
          break;
        end;
      end
      else if FTrimBandType = ttTail then
      begin
        if Inrange(D.Right, XPos - 20, XPos - 1) {and (ABand.OrgOutPoint > FrameNumber)} {then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
          FDragFrames := Frame - ABand.OutPoint;
          FDragXPos := XPos;
          break;
        end;
      end;
    end;
  end;

  procedure DoTrimSplitterLeft(X, Y: Integer; ABand: TBand);
  var
    XPos, Frame, I: Integer;
    D, O: TRect;
  begin
    O := ABand.DisplayRect;
    D := ABand.DragRect;

    if FTrimBandType = ttHead then
    begin
      // Chekcking 0 Frame
      XPos := GetXPosFromFrameNumber(0);
      if (D.Left <= XPos + 20) {and (ABand.OrgInPoint = 0) }{then
      begin
        FDragHotSpotX := XPos;
        FDragFrames := 0 - ABand.InPoint;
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

      if FTrimBandType = ttHead then
      begin
        if Inrange(D.Left, XPos + 1, XPos + 20) {and (ABand.OrgInPoint <= FrameNumber)} {then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Left);
          FDragFrames := Frame - ABand.InPoint;
          FDragXPos := XPos;
          break;
        end;
      end
      else if FTrimBandType = ttTail then
      begin
        if Inrange(D.Right, XPos + 1, XPos + 20) {and (ABand.OrgOutPoint > FrameNumber)} {then
        begin
          FDragHotSpotX := XPos + (FDragSourcePoint.X - O.Right);
          FDragFrames := Frame - ABand.OutPoint;
          FDragXPos := XPos;
          break;
        end;
      end;
    end;

//    GetParentForm(Self).Caption := IntToStr(FDragHotSpotX) + ' : ' + IntToStr(FDragFrames) + ' : ' + IntToStr(FDragXPos);
//    if (FDragHotSpotX <> 0) and (FDragHotSpotX <= FDragImage.GetHotSpot.X) then
//      FDragHotSpotX := FDragImage.GetHotSpot.X + 1;
  end; }

  procedure DoTrimBandRight(X, Y: Integer; ABand, BBand: TBand);
  var
    I, J, K: Integer;
    R, D, O: TRect;
  begin
    for I := 0 to BBand.Displays.Count - 1 do
    begin
      R := BBand.Displays[I].DisplayRect;

      for J := 0 to ABand.SelectedDisplays.Count - 1 do
      begin
        O := ABand.SelectedDisplays[J].DisplayRect;

        for K := 0 to ABand.DragDisplays.Count - 1 do
        begin
          D := ABand.DragDisplays[K].DisplayRect;

          if FTrimBandType = tbHead then
          begin
            if (ABand = FTrimBand) and (X >= GetXPosFromDateTime(ABand.SelectedDisplays[J].DisplayEnd) - 20) then
            begin
              FDragHotSpotX  := GetXPosFromDateTime(ABand.SelectedDisplays[J].DisplayEnd) + (FDragSourcePoint.X - O.Left);
              FDragMoveUnits := GetUnitNumberFromDateTime(ABand.SelectedDisplays[J].DisplayEnd) - GetUnitNumberFromDateTime(ABand.SelectedDisplays[J].DisplayStart);
              FDragXPos      := GetXPosFromDateTime(ABand.SelectedDisplays[J].DisplayEnd);
              exit;
            end
            else if Inrange(D.Left, R.Left - 20, R.Left - 1) then
            begin
              FDragHotSpotX  := R.Left + (FDragSourcePoint.X - O.Left);
              FDragMoveUnits := GetUnitNumberFromXPos(R.Left) - GetUnitNumberFromXPos(O.Left);
              FDragXPos      := R.Left - 1;
              exit;
            end
            else if Inrange(D.Left, R.Right - 20, R.Right - 1) or ((ABand = FTrimBand) and (X >= R.Right - 20)) then
            begin
              FDragHotSpotX  := R.Right + (FDragSourcePoint.X - O.Left);
              FDragMoveUnits := GetUnitNumberFromXPos(R.Right) - GetUnitNumberFromXPos(O.Left);
              FDragXPos      := R.Right;
              exit;
            end;
          end
          else
          begin
            if Inrange(D.Right, R.Left - 20, R.Left - 1) then
            begin
              FDragHotSpotX  := R.Left + (FDragSourcePoint.X - O.Right);
              FDragMoveUnits := GetUnitNumberFromXPos(R.Left) - GetUnitNumberFromXPos(O.Right);
              FDragXPos      := R.Left - 1;
              exit;
            end
            else if Inrange(D.Right, R.Right - 20, R.Right - 1) then
            begin
              FDragHotSpotX  := R.Right + (FDragSourcePoint.X - O.Right);
              FDragMoveUnits := GetUnitNumberFromXPos(R.Right) - GetUnitNumberFromXPos(O.Right);
              FDragXPos      := R.Right;
              exit;
            end;
          end;
        end;
      end;
    end;
  end;

  procedure DoTrimBandLeft(X, Y: Integer; ABand, BBand: TBand);
  var
    I, J, K: Integer;
    R, D, O: TRect;
  begin
    for I := 0 to BBand.Displays.Count - 1 do
    begin
      R := BBand.Displays[I].DisplayRect;

      for J := 0 to ABand.SelectedDisplays.Count - 1 do
      begin
        O := ABand.SelectedDisplays[J].DisplayRect;

        for K := 0 to ABand.DragDisplays.Count - 1 do
        begin
          D := ABand.DragDisplays[K].DisplayRect;

          if FTrimBandType = tbHead then
          begin
            if Inrange(D.Left, R.Left + 1, R.Left + 20) then
            begin
              FDragHotSpotX  := R.Left + (FDragSourcePoint.X - O.Left);
              FDragMoveUnits := GetUnitNumberFromXPos(R.Left) - GetUnitNumberFromXPos(O.Left);
              FDragXPos      := R.Left - 1;
              exit;
            end
            else if Inrange(D.Left, R.Right + 1, R.Right + 20) then
            begin
              FDragHotSpotX  := R.Right + (FDragSourcePoint.X - O.Left);
              FDragMoveUnits := GetUnitNumberFromXPos(R.Right) - GetUnitNumberFromXPos(O.Left);
              FDragXPos      := R.Right;
              exit;
            end
          end
          else
          begin
            if (ABand = FTrimBand) and (X <= GetXPosFromDateTime(ABand.SelectedDisplays[J].DisplayStart) + 20) then
            begin
              FDragHotSpotX  := GetXPosFromDateTime(ABand.SelectedDisplays[J].DisplayStart) + (FDragSourcePoint.X - O.Right);
              FDragMoveUnits := GetXPosFromDateTime(ABand.SelectedDisplays[J].DisplayStart) - GetXPosFromDateTime(ABand.SelectedDisplays[J].DisplayEnd);
              FDragXPos      := GetXPosFromDateTime(ABand.SelectedDisplays[J].DisplayStart) - 1;
              exit;
            end
            else if Inrange(D.Right, R.Left + 1, R.Left + 20) then
            begin
              FDragHotSpotX  := R.Left + (FDragSourcePoint.X - O.Right);
              FDragMoveUnits := GetUnitNumberFromXPos(R.Left) - GetUnitNumberFromXPos(O.Right);
              FDragXPos      := R.Left - 1;
              exit;
            end
            else if Inrange(D.Right, R.Right + 1, R.Right + 20) then
            begin
              FDragHotSpotX  := R.Right + (FDragSourcePoint.X - O.Right);
              FDragMoveUnits := GetUnitNumberFromXPos(R.Right) - GetUnitNumberFromXPos(O.Right);
              FDragXPos      := R.Right;
              exit;
            end;
          end;
        end;
      end;
    end;
  end;

begin
  if X <= 0 then exit;
  if X >= ClientWidth - FVertScrollWidth then exit;

{    if Abs(X - FDragSourcePoint.X) < TimeZoneProperty.DelimiterIntervalWidth then
  else }if TimeZoneProperty.Snap and (X > FDragTargetPoint.X) then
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

//        DoTrimBandRight(X, Y, FTrimBand, FTrimBand);
      if FDragHotSpotX <= 0 then
        for I := 0 to DragBands.Count - 1 do
        begin
          Band := DragBands[I];

//            DoTrimSplitterRight(X, Y, Band);
//            if FDragHotSpotX > 0 then break;

          for J := 0 to GroupCount - 1 do
          begin
            Group := Groups[J];
            for K := 0 to Group.Bands.Count - 1 do
            begin
//              if not Comp.Bands[K].Selected then
              DoTrimBandRight(X, Y, Band, Group.Bands[K]);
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
  else if TimeZoneProperty.Snap and (X < FDragTargetPoint.X) then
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

//        DoTrimBandLeft(X, Y, FTrimBand, FTrimBand);
      if FDragHotSpotX <= 0 then
        for I := 0 to DragBands.Count - 1 do
        begin
          Band := DragBands[I];

//            DoTrimSplitterLeft(X, Y, Band);
//            if FDragHotSpotX > 0 then break;

          for J := 0 to GroupCount - 1 do
          begin
            Group := Groups[J];
            for K := 0 to Group.Bands.Count - 1 do
            begin
//              if not Comp.Bands[K].Selected then
              DoTrimBandLeft(X, Y, Band, Group.Bands[K]);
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
    U := GetUnitNumberFromXPos(X);
    FDragMoveUnits := U - GetUnitNumberFromXPos(FDragSourcePoint.X);
//    GetParentForm(Self).Caption := IntToStr(U) + ' : ' + IntToStr(GetUnitNumberFromXPos(FDragSourcePoint.X));
  end;
  begin
    DrawTrimBandRect;
    for I := 0 to DragBands.Count - 1 do
    begin
      TrimBand := DragBands[I];
      for J := 0 to TrimBand.DragDisplays.Count - 1 do
      begin
        with TrimBand.DragDisplays[J] do
        begin
          if FTrimBandType = tbHead then
          begin
            DisplayStart := GetDateTimeFromUnitNumber(GetUnitNumberFromDateTime(TrimBand.SelectedDisplays[J].DisplayStart) + FDragMoveUnits);
            if DisplayStart >= DisplayEnd then
              DisplayStart := GetDateTimeFromUnitNumber(GetUnitNumberFromDateTime(DisplayEnd) - 1);
          end
          else
          begin
            DisplayEnd := GetDateTimeFromUnitNumber(GetUnitNumberFromDateTime(TrimBand.SelectedDisplays[J].DisplayEnd) + FDragMoveUnits);
            if GetUnitNumberFromDateTime(DisplayEnd) - GetUnitNumberFromDateTime(DisplayStart) < TimeZoneProperty.DisplaySmallUnit then
              DisplayEnd := GetDateTimeFromUnitNumber(GetUnitNumberFromDateTime(DisplayStart) + 1);//TimeZoneProperty.DisplaySmallUnit);
          end;
//    GetParentForm(Self).Caption := DateTimeToStr(DisplayStart) + ' : ' + DateTimeToStr(DisplayEnd);
        end;
      end;
      TrimBand.DragDisplayUpdates;
    end;
    DrawTrimBandRect;
  end;

  if TimeZoneProperty.Snap and (FDragHotSpotX <> 0) then
  begin
      DrawDragLineNext;
  end;
  FDragSaveHotSpotX := FDragHotSpotX;
  FDragTargetPoint := Point(X, Y);

  if Assigned(FOnBandTrimOverEvent) then FOnBandTrimOverEvent(Self, X, Y);
//GetParentForm(Self).Caption := IntToStr(FDragHotSpotX);
//exit;
end;

procedure TWMPlanner.DoTrimBandDrop(X, Y: Integer);
var
  I, J: Integer;
  TrimBand, SubBand: TBand;
  HeadDuration, TailDuration: Integer;
begin
  DrawDragLinePrev;
  DrawTrimBandRect;
{//  DrawRailPrev;
  for I := 0 to DragTracks.Count - 1 do
  begin
    TrimTrack := DragTracks[I];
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
  if Assigned(FOnTrackTrimDropEvent) then FOnTrackTrimDropEvent(Self, X, Y);}
end;

procedure TWMPlanner.DoEndTrimBand(X, Y: Integer);
begin
  FTrimBandPassible := False;
  FTrimBanding := False;

  FDragBands.Clear;
  FTrimBand := nil;
end;

procedure TWMPlanner.UpdateScrollRange;
var
  Pos, Min, Max: Int64;
  HorzSI: TScrollInfo;
  HorzVisible: Boolean;
  ScrollInfo: TScrollInfo;
begin
  with FGroupPanel, FTimeZoneProperty do
  begin
    if (ClientWidth < Trunc((UnitCount / DisplaySmallUnit) * DelimiterIntervalWidth)) then
    begin
      FHorzScrollMin := 0;
      FHorzScrollMax := Trunc((UnitCount / DisplaySmallUnit) * DelimiterIntervalWidth);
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
      SetScrollInfo(Handle, SB_HORZ, ScrollInfo, False);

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

    if ClientHeight < GetGroupHeight then
    begin
      FVertScrollMin := 0;
      FVertScrollMax := GetGroupHeight;
      FVertScrollPos := GetScrollPos(Handle, SB_VERT);
      with ScrollInfo do
      begin
        cbSize := sizeof(TScrollInfo);
        fMask := SIF_ALL;
        nPage := ClientHeight;
        nMin := FVertScrollMin;
        nMax := FVertScrollMax;

        nPos := FVertScrollPos;
      end;
      SetScrollInfo(Handle, SB_VERT, ScrollInfo, False);

//        SetScrollRange(Handle, SB_VERT, FVScrollMin, FVScrollMax, True);
      EnableScrollBar(Handle, SB_VERT, ESB_ENABLE_BOTH);
    end
    else
    begin
      FVertScrollPos := FVertScrollMin;
      FVertScrollMin := 0;
      FVertScrollMax := 0;
      SetScrollPos(Handle, SB_VERT, FVertScrollPos, False);
      EnableScrollBar(Handle, SB_VERT, ESB_DISABLE_BOTH);
    end;
  end;
end;

function TWMPlanner.GetUnitNumberFromXPos(X: Integer): Integer;
begin
  with TimeZoneProperty do
  begin
    Result := Round((X {- GroupositionBarProperty.Width} + HorzScrollPos - 1) / (DelimiterIntervalWidth / DisplaySmallUnit));
    if (Result < 0) then Result := 0;
  end;
end;

function TWMPlanner.GetXPosFromUnitNumber(U: Integer): Integer;
begin
  with TimeZoneProperty do
  begin
    Result := Round(U * (DelimiterIntervalWidth / DisplaySmallUnit)){ + GroupositionBarProperty.Width} - HorzScrollPos + 1;
  end;
end;

function TWMPlanner.GetUnitNumberFromDateTime(ADateTime: TDateTime): Integer;
begin
//  ShowMessage(IntToStr(DaysBetween(StrToDateTime('2013-02-25 오전 12:00:00.000'), StrToDateTime('2013-02-25 오전 12:00:00.000'))));
  Result := 0;
  with TimeZoneProperty do
  begin
    case DisplayType of
      dtYear: Result := YearsBetween(DisplayStart, ADateTime);// + 1;
      dtMonth: Result := MonthsBetween(DisplayStart, ADateTime);// + 1;
      dtDay: Result := DaysBetween(DisplayStart, ADateTime);// + 1;
      dtHour: Result := HoursBetween(ADateTime, DisplayStart);// + 1;
      dtMinute: Result := MinutesBetween(DisplayStart, ADateTime);// + 1;
    end;
{    ShowMessage(DateTimeToStr(DisplayStart));
    ShowMessage(DateTimeToStr(ADateTime));
    ShowMessage(IntToStr(Result)); }
    if DisplayStart > ADateTime then Result := Result * (-1);
  end;
end;

function TWMPlanner.GetXPosFromDateTime(ADateTime: TDateTime): Integer;
var
  U: Integer;
begin
  U := GetUnitNumberFromDateTime(ADateTime);
  Result := GetXPosFromUnitNumber(U);
end;

function TWMPlanner.GetDateTimeFromUnitNumber(U: Integer): TDateTime;
begin
  Result := MinDateTime;
  with TimeZoneProperty do
    case TimeZoneProperty.DisplayType of
      dtYear: Result := IncYear(DisplayStart, U);
      dtMonth: Result := IncMonth(DisplayStart, U);
      dtDay: Result := IncDay(DisplayStart, U);
      dtHour: Result := IncHour(DisplayStart, U);
      dtMinute: Result := IncMinute(DisplayStart, U);
    end;
end;

function TWMPlanner.GetDateTimeAddUnitNumber(ADateTime: TDateTime; U: Integer): TDateTime;
begin
  Result := MinDateTime;
  with TimeZoneProperty do
    case TimeZoneProperty.DisplayType of
      dtYear: Result := IncYear(ADateTime, U);
      dtMonth: Result := IncMonth(ADateTime, U);
      dtDay: Result := IncDay(ADateTime, U);
      dtHour: Result := IncHour(ADateTime, U);
      dtMinute: Result := IncMinute(ADateTime, U);
    end;
end;

function TWMPlanner.GetUnitCountStartToEnd(AStart, AEnd: TDateTime): Integer;
begin
  Result := 0;
  with TimeZoneProperty do
  begin
    case DisplayType of
      dtYear: Result := YearsBetween(AStart, AEnd);
      dtMonth: Result := MonthsBetween(AStart, AEnd);
      dtDay: Result := DaysBetween(AStart, AEnd);
      dtHour: Result := HoursBetween(AStart, AEnd);
      dtMinute: Result := MinutesBetween(AStart, AEnd);
    end;
    if AStart > AEnd then Result := Result * (-1);
  end;
end;

function TWMPlanner.GetHitTestInfoAt(X, Y: Integer): THitTests;
var
  I, J, K, L, M: Integer;
  P, C: TPoint;
  GroupRect, ScrollRect, HeadRect, TailRect: TRect;

  Band: TBand;
  StartTime, EndTime: TDateTime;
  CycleStart, CycleEnd: TDateTime;
  YY1, MM1, DD1: Word;
  YY2, MM2, DD2: Word;
  NextCount: Integer;

{  function IsBandHead(ABand: : Boolean;
  begin
    Result :=
  end; }
begin
  Result := [];

  P := Point(X, Y);
  if PtInRect(TimeZone.DisplayRect, P) then Include(Result, htTimeZone);
  if PtInRect(NowhereRect, P) then Include(Result, htNowhere);
  if PtInRect(GroupPanel.DisplayRect, P) then
  begin
{    if P.Y >= GroupPanel.DisplayRect.Bottom - FHorzScrollHeight then
      Include(Result, htHorzScroll)
    else if P.X >= GroupPanel.DisplayRect.Right - FVertScrollWidth then
      Include(Result, htVertScroll)
    else }
    begin
      for I := 0 to GroupList.Count - 1 do
        if (Groups[I] <> nil) and
           (PtInRect(Groups[I].DisplayRect, P)) then
        begin
          Include(Result, htGroup);
          break;
        end;

      if not (htGroup in Result) then Include(Result, htBlank);
    end;
  end;

  // Band head/tail
  for I := 0 to GroupList.Count - 1 do
  begin
    if (Groups[I] = nil) then Continue;
    if (Groups[I] <> nil) and not (PtInRect(Groups[I].DisplayRect, P)) then Continue;

    for J := 0 to Groups[I].Bands.Count - 1 do
    begin
      Band := Groups[I].Bands[J];

      for K := 0 to Band.Displays.Count - 1 do
      begin
        HeadRect := Band.Displays[K].DisplayRect;
        HeadRect.Right := HeadRect.Left + 5;
//        HeadRect.Left  := HeadRect.Left - 5;
        if HeadRect.Right > Band.Displays[K].DisplayRect.Right then
          HeadRect.Right := Band.Displays[K].DisplayRect.Right;

        TailRect := Band.Displays[K].DisplayRect;
        TailRect.Left := TailRect.Right - 5;
//        TailRect.Right := TailRect.Right + 5;
        if TailRect.Left < Band.Displays[K].DisplayRect.Left then
          TailRect.Left := Band.Displays[K].DisplayRect.Left;

{        for L := 0 to Groups[I].Bands.Count - 1 do
        begin
          if Band = Groups[I].Bands[L] then Continue;

          if BandInRect(Groups[I].Bands[L], HeadRect) then
            for M := 0 to Groups[I].Bands[L].DisplayCount - 1
            HeadRect.Left := Groups[I].Bands[L].DisplayRect.Right;

          if BandInRect(Groups[I].Bands[L], TailRect) then
            TailRect.Right := Groups[I].Bands[L].DisplayRect.Left;
        end; }

        if PtInRect(HeadRect, P) then Include(Result, htBandHead);
        if PtInRect(TailRect, P) then Include(Result, htBandTail);
      end;
    end;
  end;

  if (P.X < 0) then Include(Result, htToLeft);
  if (P.X > ClientWidth) then Include(Result, htToRight);
  if (P.Y < 0) then Include(Result, htToTop);
  if (P.Y > ClientHeight) then Include(Result, htToBottom);
//  else
end;

function TWMPlanner.GetGroupAt(X, Y: Integer): TGroup;
var
  P: TPoint;
  I: Integer;
  R: TRect;
begin
  Result := nil;

  for I := 0 to GroupCount - 1 do
  begin
    if (Groups[I] <> nil) and
       (PtInRect(Groups[I].DisplayRect, Point(X, Y))) then
    begin
      Result := Groups[I];
      exit;
    end;
  end;
end;

function TWMPlanner.GetGroupHeight: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to GroupList.Count - 1 do
  begin
    Inc(Result, TGroup(GroupList[I]).Height);
  end;
  Dec(Result, 2);
end;

function TWMPlanner.AddGroup: TGroup;
begin
  with GroupList do
  begin
    Result := TGroup.Create(GroupPanel, Count);
    Add(Result);
    FGroupCount := Count;
  end;
end;

procedure TWMPlanner.DeleteGroup(AIndex: Integer);
var
  G: TGroup;
begin
  with GroupList do
    if AIndex <= Count - 1 then
    begin
      G := GroupList[AIndex];
      Delete(AIndex);
      FGroupCount := Count;

      if Assigned(G) then FreeAndNil(G);

      IndexingGroup;
    end;
end;

procedure TWMPlanner.IndexingGroup;
var
  I: Integer;
begin
  for I := 0 to GroupList.Count - 1 do
  begin
    Groups[I].FIndex := I;
  end;
end;

procedure TWMPlanner.CreateGroup(ACount: Integer);
var
  I: Integer;
begin
  if ACount < 0 then exit;

  if GroupList.Count < ACount then
  begin
    for I := GroupList.Count to ACount - 1 do
      AddGroup;
  end
  else if GroupList.Count > ACount then
  begin
    for I := GroupList.Count - 1 downto ACount do
      DeleteGroup(I);
  end;
end;

function TWMPlanner.GetBandAt(X, Y: Integer): TBand;
var
  P: TPoint;
  I, J, K: Integer;
  R: TRect;
  Band: TBand;
begin
  Result := nil;

  for I := 0 to GroupList.Count - 1 do
  begin
    for J := 0 to Groups[I].Bands.Count - 1 do
    begin
      Band := Groups[I].Bands[J];
      for K := 0 to Band.Displays.Count - 1 do
      begin
        R := Band.Displays[K].DisplayRect;
        if R.Left = R.Right then R.Right := R.Left + 1;
        if PtInRect(R, Point(X, Y)) then
        begin
          Result := Band;
          exit;
        end;
      end;
    end;
  end;
end;

function TWMPlanner.GetBandAt(X, Y: Integer; ABandDisplay: TBandDisplay): TBand;
var
  P: TPoint;
  I, J, K: Integer;
  R: TRect;
  Band: TBand;
begin
  Result := nil;
  if ABandDisplay = nil then exit;

  ABandDisplay.DisplayStart := MinDateTime;
  ABandDisplay.DisplayEnd   := MinDateTime;
  ABandDisplay.DisplayRect  := Rect(0, 0, 0, 0);

  for I := 0 to GroupList.Count - 1 do
  begin
    for J := 0 to Groups[I].Bands.Count - 1 do
    begin
      Band := Groups[I].Bands[J];
      for K := 0 to Band.Displays.Count - 1 do
      begin
        R := Band.Displays[K].DisplayRect;
        if R.Left = R.Right then R.Right := R.Left + 1;
        if PtInRect(R, Point(X, Y)) then
        begin
          Result := Band;
          ABandDisplay.Assign(Band.Displays[K]);
          exit;
        end;
      end;
    end;
  end;
end;

function TWMPlanner.BandInRect(ABand: TBand; ARect: TRect): Boolean;
var
  R: TRect;
  I: Integer;
begin
  Result := False;
  if ABand = nil then exit;

  for I := 0 to ABand.Displays.Count - 1 do
  begin
    R := ABand.Displays[I].DisplayRect;
    if ((InRange(ARect.Top, R.Top, R.Bottom) or InRange(ARect.Bottom, R.Top, R.Bottom)) and (InRange(ARect.Left, R.Left, R.Right) or InRange(ARect.Right, R.Left, R.Right) or
                                                                                             InRange(R.Left, ARect.Left, ARect.Right) or InRange(R.Right, ARect.Left, ARect.Right))) or
       ((InRange(R.Top, ARect.Top, ARect.Bottom) or InRange(R.Bottom, ARect.Top, ARect.Bottom)) and (InRange(ARect.Left, R.Left, R.Right) or InRange(ARect.Right, R.Left, R.Right) or
                                                                                                     InRange(R.Left, ARect.Left, ARect.Right) or InRange(R.Right, ARect.Left, ARect.Right))) then
    begin
      Result := True;
      exit;
    end;
  end;
end;

function TWMPlanner.BandInRect(ARect: TRect; ABandDisplay: TBandDisplay): Boolean;
var
  R: TRect;
  I: Integer;
begin
  Result := False;

  R := ABandDisplay.DisplayRect;
  if ((InRange(ARect.Top, R.Top, R.Bottom) or InRange(ARect.Bottom, R.Top, R.Bottom)) and (InRange(ARect.Left, R.Left, R.Right) or InRange(ARect.Right, R.Left, R.Right) or
                                                                                           InRange(R.Left, ARect.Left, ARect.Right) or InRange(R.Right, ARect.Left, ARect.Right))) or
     ((InRange(R.Top, ARect.Top, ARect.Bottom) or InRange(R.Bottom, ARect.Top, ARect.Bottom)) and (InRange(ARect.Left, R.Left, R.Right) or InRange(ARect.Right, R.Left, R.Right) or
                                                                                                   InRange(R.Left, ARect.Left, ARect.Right) or InRange(R.Right, ARect.Left, ARect.Right))) then
  begin
    Result := True;
    exit;
  end;
end;

procedure TWMPlanner.BandSeletedAll(Value: Boolean);
var
  I: Integer;
begin
  for I := 0 to GroupList.Count - 1 do
    Groups[I].BandSelectedAll(Value);
end;

function TWMPlanner.MoveDragGroup(ABand: TBand; ACount: Integer): Boolean;
var
  SourceGroup, TargetGroup: TGroup;
begin
  Result := False;
  if ABand = nil then exit;
//  if ABand.DragSourceGroup = nil then exit;

  SourceGroup := ABand.DragSourceGroup;
  if SourceGroup <> nil then
  begin
    if (SourceGroup.Index >= 0) and (SourceGroup.Index + ACount < GroupCount) then
    begin
      TargetGroup := Groups[SourceGroup.Index + ACount];
      if ABand.DragTargetGroup <> TargetGroup then
      begin
        ABand.DragTargetGroup := TargetGroup;
        if TargetGroup <> nil then
          ABand.DragTargetIndex  := TargetGroup.Index
        else ABand.DragTargetIndex  := -1;
        Result := True;
      end;
    end
    else
    begin
      ABand.DragTargetGroup   := nil;
      ABand.DragTargetIndex  := -1;//SourceGroup.Index + ACount;
      Result := True;
    end;
  end
  else
  begin
    if (GroupCount + ACount >= 0) then
    begin
      TargetGroup := Groups[GroupCount + ACount];
      if ABand.DragTargetGroup <> TargetGroup then
      begin
        ABand.DragTargetGroup := TargetGroup;
        if TargetGroup <> nil then
          ABand.DragTargetIndex  := TargetGroup.Index
        else ABand.DragTargetIndex  := -1;
        Result := True;
      end;
    end
    else
    begin
//        ABand.DragTargetGroup   := nil;
//        ABand.DragTargetIndex  := -1;
      Result := True;
    end;
  end;
end;

function TWMPlanner.GetDragMinGroup: TGroup;
var
  I: Integer;
  Band: TBand;
begin
  Result := nil;

  for I := 0 to DragBands.Count - 1 do
  begin
    Band := DragBands[I];
    if (Band.DragSourceGroup <> nil) then
    begin
      if Result = nil then Result := Band.DragSourceGroup
      else if Result.Index > Band.DragSourceGroup.Index then
        Result := Band.DragSourceGroup;
    end;
  end;
end;

function TWMPlanner.GetDragMaxGroup: TGroup;
var
  I: Integer;
  Band: TBand;
begin
  Result := nil;

  for I := 0 to DragBands.Count - 1 do
  begin
    Band := DragBands[I];
    if (Band.DragSourceGroup <> nil) then
    begin
      if Result = nil then Result := Band.DragSourceGroup
      else if Result.Index > Band.DragSourceGroup.Index then
        Result := Band.DragSourceGroup;
    end;
  end;
end;

function TWMPlanner.GetDragGapGroup(ASrcGroup, ADestGroup: TGroup): Integer;
var
  SrcIndex, DestIndex: Integer;
begin
  Result := 0;
  if ASrcGroup = nil then SrcIndex := GroupCount
  else SrcIndex := ASrcGroup.Index;

  if ADestGroup = nil then DestIndex := GroupCount
  else DestIndex := ADestGroup.Index;

  Result := DestIndex - SrcIndex;
end;

function TWMPlanner.FindBandByGUID(ABandGUID: TGUID): TBand;
var
  I, J: Integer;
  Group: TGroup;
  Band: TBand;
begin
  Result := nil;
//  if IsEqualGUID(ABandGUID, GUID_NULL) then exit;

  for I := 0 to GroupCount - 1 do
  begin
    Group := Groups[I];
    for J := 0 to Group.Bands.Count - 1 do
    begin
      Band := Group.Bands[J];
      if IsEqualGUID(ABandGUID, Band.BandGUID) then
      begin
        Result := Band;
        exit;
      end;
    end;
  end;
end;

function TWMPlanner.GetTimeZoneProperty: TTimeZoneProperty;
begin
  Result := FTimeZoneProperty;
end;

function TWMPlanner.GetGroupProperty: TGroupProperty;
begin
  Result := FGroupProperty;
end;

function TWMPlanner.GetBandProperty: TBandProperty;
begin
  Result := FBandProperty;
end;

function TWMPlanner.GetGroup(Index: Integer): TGroup;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FGroupList.Count - 1 then exit;

  Result := FGroupList[Index];
end;

function TWMPlanner.GetViewMinUnitNumber: Integer;
var
  X: Integer;
begin
  Result := GetUnitNumberFromXPos({GroupositionBarProperty.Width + }1);
  X := GetXPosFromUnitNumber(Result);
  if X < {GroupositionBarProperty.Width + }1 then
    Result := Result + 1;
end;

function TWMPlanner.GetViewMaxUnitNumber: Integer;
var
  X: Integer;
begin
  Result := GetUnitNumberFromXPos({GroupositionBarProperty.Width + }TimeZone.Width);
  X := GetXPosFromUnitNumber(Result);
  if X > {GroupositionBarProperty.Width + }TimeZone.Width then
    Result := Result - 1;
end;

function TWMPlanner.GetMaxUnitNumber: Integer;
begin
  with TimeZoneProperty do
    if HorzScrollMax = 0 then
      Result := Round((TimeZone.ClientWidth - 1) / (DelimiterIntervalWidth / DisplaySmallUnit))
    else Result := Round((TimeZone.ClientWidth + (HorzScrollMax - ClientWidth) - 1) / (DelimiterIntervalWidth / DisplaySmallUnit));
end;

function TWMPlanner.GetViewMinDateTime: TDateTime;
var
  U: Integer;
begin
  U := GetUnitNumberFromXPos({GroupositionBarProperty.Width + }1);
  Result := GetDateTimeFromUnitNumber(U);
end;

function TWMPlanner.GetViewMaxDateTime: TDateTime;
var
  U: Integer;
begin
  U := GetUnitNumberFromXPos({GroupositionBarProperty.Width + }TimeZone.Width);
  Result := GetDateTimeFromUnitNumber(U);
//  ShowMessage(DateTimeToStr(Result));
end;

function TWMPlanner.GetSelectedBands: TBands;
var
  I, J: Integer;
  Band, SelectedBand: TBand;
begin
  FSelectedBands.Clear;

  for I := 0 to FSelectedBandList.Count - 1 do
  begin
    SelectedBand := TBand.Create(FSelectedBands);
    SelectedBand.Assign(FSelectedBandList[I]);
  end;
  Result := FSelectedBands;
end;

procedure TWMPlanner.SetTimeZoneProperty(const Value: TTimeZoneProperty);
begin
  FTimeZoneProperty.Assign(Value);
end;

procedure TWMPlanner.SetGroupProperty(const Value: TGroupProperty);
begin
  FGroupProperty.Assign(Value);
end;

procedure TWMPlanner.SetBandProperty(const Value: TBandProperty);
begin
  FBandProperty.Assign(Value);
end;

procedure TWMPlanner.SetGroup(Index: Integer; Value: TGroup);
begin
  Groups[Index].Assign(Value);
end;

procedure TWMPlanner.SetUnitNumber(const Value: Integer);
var
  U: Integer;
  NewPos: Integer;
begin
  if FUnitNumber <> Value then
  begin
    if Value <= MaxUnitNumber then U := Value
    else U := MaxUnitNumber;

    if FUnitNumber <> U then
    begin
      FUnitNumber := U;
{      if (FUnitNumber < ViewMinFrameNumber) or (FUnitNumber > ViewMaxFrameNumber) then ViewSplitter
      else DrawRailNext;

      if Assigned(FOnFrameNumberChangedEvent) then FOnFrameNumberChangedEvent(Self, FFrameNumber); }
    end;
  end;
end;

procedure TWMPlanner.SetGroupCount(const Value: Integer);
begin
  if Value <= 0 then exit;

  if FGroupCount <> Value then
  begin
    FGroupCount := Value;
    CreateGroup(FGroupCount);
    GroupPanel.AdjustGroup;
  end;
end;

procedure TWMPlanner.SetSelectedBands(Value: TBands);
begin
  FSelectedBands.Assign(Value);
end;

procedure TWMPlanner.SetDragSelectRect(Value: TRect);
begin
  if not EqualRect(FDragSelectRect, Value) then
    FDragSelectRect := Value;
end;

procedure TWMPlanner.AllocateLineDC;
begin
  FDragSelectDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS
    or DCX_LOCKWINDOWUPDATE);

  if FDragSelectBrush = nil then
  begin
    FDragSelectBrush := TBrush.Create;
    FDragSelectBrush.Style := bsClear;
    FDragSelectBrush.Color := clGray;
  end;
  FDragSelectPrevBrush := SelectObject(FDragSelectDC, FDragSelectBrush.Handle);

  FDragDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if FDragBrush = nil then
  begin
    FDragBrush := TBrush.Create;
    FDragBrush.Color := clBlack;
  end;
  FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);

  FTrimDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if FTrimBrush = nil then
  begin
    FTrimBrush := TBrush.Create;
    FTrimBrush.Style := bsClear;
    FTrimBrush.Color := $008F9580;
  end;
  FTrimPrevBrush := SelectObject(FTrimDC, FTrimBrush.Handle);

  FDragBitmap := TBitmap.Create;
  FTrimBitmap := TBitmap.Create;
end;

procedure TWMPlanner.ReleaseLineDC;
begin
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

  FreeAndNil(FDragBitmap);
  FreeAndNil(FTrimBitmap);
end;

procedure TWMPlanner.WMCreate(var Message: TWMCreate);
begin
  inherited;
  AllocateLineDC;
end;

procedure TWMPlanner.WMDestroy(var Message: TWMDestroy);
begin
  inherited;
  ReleaseLineDC;
end;

procedure TWMPlanner.WMSize(var Msg: TWMSize);
var
  I: Integer;
  L, T, W, H: Integer;
  GroupSumHeight, GroupHeight: Integer;

  A: Integer;
FullRgn, ClientRgn, ButtonRgn: THandle;
Margin, X, Y: Integer;
NewGroupHeight: Integer;

  VL, VT, VW, VH: Integer;
  AL, AT, AW, AH: Integer;
begin
  inherited;
{  L := 1;
  T := 1;
  W := 0;//FGroupositionBarProperty.Width;
  H := TimeZoneProperty.Height - 1;
  if H > ClientHeight - 1 then H := ClientHeight - 1;
  FTimecodeBar.SetBounds(L, T, W, H); }

  L := 1;//GroupositionBarProperty.Width + 1;
  T := 1;
  W := Msg.Width - FVertScrollWidth - 2{- GroupositionBarProperty.Width - FVertScrollWidth - 2};
//  H := TimeZoneProperty.Height - 1;//Msg.Height {- FHorzScrollHeight }- 2;
  H := Msg.Height - FHorzScrollHeight - 1;
  if H > ClientHeight - 1 then H := ClientHeight - 1;

  FTimeZone.SetBounds(L, T, W, H);

  FNowhereRect := TimeZone.ClientRect;
  FNowhereRect.Left   := TimeZone.ClientWidth + 1;
  FNowhereRect.Right  := ClientWidth;

  L := 1;
  T := TimeZoneProperty.Height;
  W := Msg.Width - FVertScrollWidth - 2;
  H := Msg.Height - TimeZoneProperty.Height - 1;
  if H < 0 then H := 0;

  FDragControl.SetBounds(L, T, W, H);

  L := 1;//GroupositionBarProperty.Width + 1;
  T := TimeZoneProperty.Height;
  W := Msg.Width - 2;// - FVertScrollWidth - 2{- GroupositionBarProperty.Width - 2 - FVertScrollWidth};
//  H := Msg.Height - FHorzScrollHeight - 1;
  H := Msg.Height - TimeZoneProperty.Height - 1;//FHorzScrollHeight - 2;
  if H < 0 then H := 0;

  FGroupPanel.SetBounds(L, T, W, H);

  exit;

  if GroupList.Count > 0 then
  begin
    GroupHeight := 0;
    GroupSumHeight := 0;
    for I := 0 to GroupList.Count - 1 do
    begin
      Inc(GroupSumHeight, 216);
      if (I >= 1 - 1) and
         (GroupSumHeight + 216 > Msg.Height - H) then
      begin
        GroupHeight := H div (I + 1);
        break;
      end;
    end;

    if (GroupHeight = 0) and (GroupSumHeight < H) then
    begin
      GroupHeight := H div GroupList.Count;
    end;

    if GroupHeight > 0 then
    begin
      for I := 0 to GroupList.Count - 1 do
      begin
        if Assigned(GroupList[I]) then
        begin
          TGroup(GroupList[I]).SetBounds(L, T, W, GroupHeight);
          Inc(T, GroupHeight);
        end;
      end;
    end;
  end;

{  FNowhereRect := FTimeZone.ClientRect;
  FNowhereRect.Left   := FGroupositionBarProperty.Width + FTimeZone.ClientWidth + 1;
  FNowhereRect.Right  := ClientWidth; }

{  L := 1;//GroupositionBarProperty.Width + 1;
  T := TimeZoneProperty.Height;
  W := Msg.Width {- GroupositionBarProperty.Width}{ - 2 - FVertScrollWidth;
  H := Msg.Height - TimeZoneProperty.Height - HorzScrollHeight - 2;
  if H < 0 then H := 0;

  FDragControl.SetBounds(L, T, W, H); }

{  NewGroupHeight := (Msg.Height - FTimeZoneProperty.Height - FHorzScrollHeight - 2) div 2;
//  if NewGroupHeight < 0 then NewGroupHeight := 0;

  if FGroupDefaultHeight < 0 then
  begin
    FGroupDefaultHeight := NewGroupHeight;
  end
  else FGroupDefaultHeight := Round((Msg.Height - FTimeZoneProperty.Height - FHorzScrollHeight - 2) * FGroupHeightRate);
  if FGroupDefaultHeight < 0 then FGroupDefaultHeight := 0;

    FGroupHeightRate := FGroupDefaultHeight / (Msg.Height - FTimeZoneProperty.Height - FHorzScrollHeight - 2);
  if FGroupHeightRate < 0 then FGroupHeightRate := 0;

  VL := FGroupositionBarProperty.Width + 1;
  VT := FTimeZoneProperty.Height;
  VW := ClientWidth - FGroupositionBarProperty.Width - 2;
  VH := FGroupDefaultHeight;

  AL := FGroupositionBarProperty.Width + 1;
  AT := FTimeZoneProperty.Height + FGroupDefaultHeight + 2;
  AW := ClientWidth - FGroupositionBarProperty.Width - 2;
  AH := ClientHeight - FTimeZoneProperty.Height - FGroupDefaultHeight - 3;//2;
  if AH < 0 then AH := 0;

  FVideoGroup.SetBounds(VL, VT, VW, VH);
//  FVideoGroup.AdjusTGroup;
  FAudioGroup.SetBounds(AL, AT, AW, AH);
//  FAudioGroup.AdjusTGroup;

  VL := 1;
  VW := FGroupositionBarProperty.Width;

  AL := 1;
  AW := FGroupositionBarProperty.Width;
  AH := AH - FHorzScrollHeight - 1;
  if AH < 0 then AH := 0;

  FVideoGroupBar.SetBounds(VL, VT, VW, VH);
//  FVideoGroupBar.AdjusTGroup;
  FAudioGroupBar.SetBounds(AL, AT, AW, AH);
//  FAudioGroupBar.AdjusTGroup;

  FControlBar.SetBounds(AL, AT + AH, AW, FVertScrollWidth + 1);}



{  FGroupBarVertSplitRect := Rect(0, FVideoGroup.Top + FVideoGroup.Height, FGroupositionBarProperty.Width, FAudioGroup.Top);
  FGroupVertSplitRect := Rect(FGroupositionBarProperty.Width + 1, FVideoGroup.Top + FVideoGroup.Height, ClientWidth, FAudioGroup.Top);
  FGroupHorzSplitRect  := Rect(FGroupositionBarProperty.Width - 3, FTimeZoneProperty.Height, FGroupositionBarProperty.Width + 1, ClientHeight - FHorzScrollHeight);
}

//  if Assigned(FOnSizeChangedEvent) then FOnSizeChangedEvent(Self);
end;

procedure TWMPlanner.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  inherited;
  Message.Result := 1;
end;

procedure TWMPlanner.CMDrag(var Message: TCMDrag);
begin
  inherited;
  with Message, DragRec^ do
    case DragMessage of
      dmDragMove:
        with ScreenToClient(Pos) do DoDragOver(Source, X, Y, Message.Result <> 0);
      dmDragEnter:
        begin
          FDragBanding := True;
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
            FDragBanding := False;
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

procedure TWMPlanner.CMExit(var Message: TCMExit);
begin
  inherited;
end;

procedure TWMPlanner.Paint;
var
  L, T, W, H: Integer;
  R: TRect;
  P: TPoint;
begin
  inherited;
  GetCursorPos(P);
  P := ScreenToClient(P);
  R := ClientRect;
  Canvas.Brush.Color := $003E3E3E;//$00797979;
  Canvas.FrameRect(R);

  R := ClientRect;
  InflateRect(R, -1, -1);
  R.Bottom := TimeZoneProperty.Height;
  R.Left := {GroupositionBarProperty.Width + }TimeZone.Width + 1;
  Canvas.Brush.Color := Color;
  Canvas.FillRect(R);

{  R := ClientRect;
  R.Left := R.Left + 1;
  R.Right := R.Right - 1;
  R.Top := Group.Top + Group.ClientHeight;
  R.Bottom := AudioGroup.Top;
  Canvas.Brush.Color := Color;
  Canvas.FillRect(R); }
end;

procedure TWMPlanner.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  Repaint;
end;

procedure TWMPlanner.CMMouseEnter(var Message: TMessage);
begin
  inherited;
//  Screen.Cursor := crDefault;
end;

procedure TWMPlanner.CMMouseLeave(var Message: TMessage);
var
  P: TPoint;
begin
  inherited;
  GetCursorPos(P);
  P := ScreenToClient(P);
  if not PtInRect(ClientRect, P) then Screen.Cursor := crDefault;
end;

procedure TWMPlanner.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  SplitPos: Integer;
  I, J, V, InXPos, OutXPos: Integer;
  R: TRect;
  Band: TBand;
  NewBand: TBand;
  NewDisplay, SelectedDisplay: TBandDisplay;
  NewStart, NewEnd: TDateTime;
  HitTests: THitTests;
begin
  inherited MouseDown(Button, Shift, X, Y);

  FMousePoint := Point(X, Y);
  HitTests := GetHitTestInfoAt(X, Y);
  if Button = mbLeft then
  begin
    FClicked := True;
    SetFocus;

    if (htBlank in HitTests) or
       (htGroup in HitTests) then
    begin
      FDragBandPassible := False;
      if (htBandHead in HitTests) or (htBandTail in HitTests) then
      begin
        FTrimBandPassible := True;
        if (htBandHead in HitTests) then
          FTrimBandType := tbHead
        else
          FTrimBandType := tbTail;
//        exit;
      end
      else
      begin
//        FDragBandPassible := True;
        FTrimBandPassible := False;
      end;

      // Band select checking
      NewBand := GetBandAt(X, Y);//, NewSelectDisplay);
      if NewBand <> nil then
      begin
        NewDisplay := NewBand.GetDisplayAt(X, Y);
        NewStart   := NewDisplay.DisplayStart;
        NewEnd     := NewDisplay.DisplayEnd;

        SelectedDisplay := NewBand.GetSelectedDisplayByTime(NewStart, NewEnd);
        if (ssCtrl in Shift) then
        begin
          FSelectShifting := False;
          if NewBand.Selected and Assigned(SelectedDisplay) then
          begin
            ControlBandSelect(NewBand, NewStart, NewEnd, False);
//            NewSelectedBand.Selected := False;
          end

          else
          begin
            if SelectedBands.Count <= 0 then
            begin
//              FSelectShiftingDisplay := FSelectBandDisplay;
              FSelectShiftingGrpoup       := NewBand.Group;
              FSelectShiftingDisplayStart := NewStart;
              FSelectShiftingDisplayEnd   := NewEnd;
            end;
            ControlBandSelect(NewBand, NewStart, NewEnd, True);
            NewBand.Group.SelectedBand := NewBand;
          end;
        end
        else if (ssShift in Shift) then
        begin
          FSelectShifting := True;
          ControlBandSelect(NewBand, NewStart, NewEnd, True);
{          if NewSelectedBand.Selected and Assigned(P) then
          begin
            NewSelectedBand.Selected := False;
          end

          else} NewBand.Group.SelectedBand := NewBand;
        end
        else
        begin
          FSelectShifting := False;
          if not (NewBand.Selected) or not Assigned(SelectedDisplay) then
          begin
            BandSeletedAll(False);
          end;
          if SelectedBands.Count <= 0 then
          begin
            FSelectShiftingGrpoup       := NewBand.Group;
            FSelectShiftingDisplayStart := NewStart;
            FSelectShiftingDisplayEnd   := NewEnd;
          end;
          ControlBandSelect(NewBand, NewStart, NewEnd, True);
          NewBand.Group.SelectedBand := NewBand;
        end;

        FDragBandPassible := True;
        FDragSelectPossible := False;
//        BeginDrag(False);
      end
      else
      begin
        BandSeletedAll(False);
//        if not (ssShift in Shift) then
        begin
        FSelectShifting             := False;
        FSelectShiftingGrpoup       := nil;
        FSelectShiftingDisplayStart := MinDateTime;
        FSelectShiftingDisplayEnd   := MinDateTime;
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

procedure TWMPlanner.MouseMove(Shift: TShiftState; X, Y: Integer);
const
  HitTestValues: array[htBlank.. htNowhere] of String = ('Blank', 'Group', //'HorzScroll', 'VertScroll',
  'BandHead', 'BandTail', 'TimeZone', 'ToLeft', 'ToRight', 'ToTop', 'ToBottom', 'Nowhere');
var
  NewRailXPos, F: Integer;
  NewSize, Split: Integer;
  SplitPos: Integer;
  P: TPoint;
  I, J, V: Integer;
  R, T: TRect;
  Band: TBand;
  HitTests: THitTests;
  NewSelectedBand: TBand;
  HitTestStr: String;
  MouseMoved: Boolean;
begin
  inherited MouseMove(Shift, X, Y);
  MouseMoved := (FMousePoint.X <> X) or (FMousePoint.Y <> Y);

  HitTests := GetHitTestInfoAt(X, Y);

  if htBlank in HitTests then HitTestStr := HitTestStr + HitTestValues[htBlank] + ' : ';
  if htGroup in HitTests then HitTestStr := HitTestStr + HitTestValues[htGroup] + ' : ';
//  if htHorzScroll in HitTests then HitTestStr := HitTestStr + HitTestValues[htHorzScroll] + ' : ';
//  if htVertScroll in HitTests then HitTestStr := HitTestStr + HitTestValues[htVertScroll] + ' : ';
  if htBandHead in HitTests then HitTestStr := HitTestStr + HitTestValues[htBandHead] + ' : ';
  if htBandTail in HitTests then HitTestStr := HitTestStr + HitTestValues[htBandTail] + ' : ';
  if htTimeZone in HitTests then HitTestStr := HitTestStr + HitTestValues[htTimeZone] + ' : ';
  if htToLeft in HitTests then HitTestStr := HitTestStr + HitTestValues[htToLeft] + ' : ';
  if htToRight in HitTests then HitTestStr := HitTestStr + HitTestValues[htToRight] + ' : ';
  if htToTop in HitTests then HitTestStr := HitTestStr + HitTestValues[htToTop] + ' : ';
  if htToBottom in HitTests then HitTestStr := HitTestStr + HitTestValues[htToBottom] + ' : ';
  if htNowhere in HitTests then HitTestStr := HitTestStr + HitTestValues[htNowhere] + ' : ';

//  GetParentForm(Self).Caption := HitTestStr;

  if FClicked and MouseMoved{(ssLeft in Shift)} then
  begin
    if FTrimBandPassible then DoStartTrimBand(X, Y)
    else if FTrimBanding then DoTrimBandOver(X, Y)
    else if FDragSelectPossible then
    begin
      if DragSelecting then
      begin
        DrawDragSelectRect;
        DragSelectRect := Rect(DragSelectRect.Left, DragSelectRect.Top, X, Y);
      end
      else
      begin
        FDragSelecting := True;
        DragSelectRect := Rect(X, Y, X, Y);
        Screen.Cursor := crCross;
        if FDragSelectMode then
        begin
          BandSeletedAll(False);
        end;
        DragSelectePossibleAll(False);
      end;

      DrawDragSelectRect;

      DragBandSelect(FDragSelectMode);
    end
    else if FDragBandPassible then
    begin
      BeginDrag(False);
    end;

{      else
    begin
      NewSelectedBand := GetBandAt(X, Y);
      if NewSelectedBand <> nil then
        BeginDrag(False);
//        else
//        DraggingBand(X, Y);
    end; }
  end
  else
  begin
    if (htBandHead in HitTests) then
      Screen.Cursor := crBandHead
    else if (htBandTail in HitTests)  then
      Screen.Cursor := crBandTail
    else Screen.Cursor := crDefault;
  end;

  FMousePoint := Point(X, Y);
end;

procedure TWMPlanner.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  HitTests: THitTests;
  NewSelectedBand: TBand;
begin
  inherited MouseUp(Button, Shift, X, Y);
  FMousePoint := Point(X, Y);
  if Button = mbLeft then
  begin
    FClicked := False;
    if FDragSelecting then
    begin
      DrawDragSelectRect;
      FDragSelectPossible := False;
      FDragSelecting := False;
    end
    else if FTrimBanding then
    begin
      DoTrimBandDrop(X, Y);
      DoEndTrimBand(X, Y);
    end
    else //if SelectedBand = nil then
    begin
//      CheckingBandGap(X, Y); 
    end;
  end
  else if Button = mbRight then
  begin
    HitTests := GetHitTestInfoAt(X, Y);
    if (htBlank in HitTests) or
       (htGroup in HitTests) then
    begin
      FDragBandPassible := False;
      if (htBandHead in HitTests) or (htBandTail in HitTests) then
      begin
        FTrimBandPassible := True;
        if (htBandHead in HitTests) then
          FTrimBandType := tbHead
        else
          FTrimBandType := tbTail;
//          exit;
      end
      else
      begin
//          FDragBandPassible := True;
        FTrimBandPassible := False;
      end;

      // Band select checking
      NewSelectedBand := GetBandAt(X, Y);
      if NewSelectedBand <> nil then
      begin
        if not (ssShift in Shift) then
        begin
          if not NewSelectedBand.Selected then
          begin
            BandSeletedAll(False);
          end;
          NewSelectedBand.Group.SelectedBand := NewSelectedBand;
        end
        else
        begin
          if NewSelectedBand.Selected then
          begin
            NewSelectedBand.Selected := False;
          end
          else NewSelectedBand.Group.SelectedBand := NewSelectedBand;
        end;

//        ClearBandGap;
        FDragBandPassible := True;
        FDragSelectPossible := False;
      end
      else
      begin
        BandSeletedAll(False);
        FDragSelectPossible := True;
//        CheckingBandGap(X, Y);
      end;
    end;
  end;
  Screen.Cursor := crDefault;
end;

{ TDragControl }

constructor TDragControl.Create(APlanner: TWMPlanner);
begin
  inherited Create(APlanner);
  ControlStyle := ControlStyle + [csOpaque];

  FPlanner := APlanner;
  Parent := APlanner;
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
  P := Planner.ScreenToClient(P);
  Planner.DragOver(Source, P.X, P.Y, State, Accept);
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
  P := Planner.ScreenToClient(P);
  Planner.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TDragControl.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Planner.ScreenToClient(P);
  Planner.MouseMove(Shift, P.X, P.Y);
end;

procedure TDragControl.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Planner.ScreenToClient(P);
  Planner.MouseUp(Button, Shift, P.X, P.Y);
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
  Planner.CMDrag(Message);
end;

{ TTimeZoneProperty }

constructor TTimeZoneProperty.Create(APlanner: TWMPlanner);
begin
  FPlanner := APlanner;

  FHeight     := 32;
  FSaveHeight := FHeight;

  FDisplayType       := dtMinute;
  FDisplayLargeUnit  := 10;    // Minute
  FDisplaySmallUnit  := 1;     // Minute

  FDisplayStart := Now;
  FDisplayEnd   := IncYear(FDisplayStart);
  CalcUnitCount;

  FDelimiterIntervalWidth        := 7; // pixel
  FDelimiterDisplayTop         := 14;
  FDelimiterLargeHeight := 20;
  FDelimiterSmallHeight := 10;
  FDelimiterLineColor   := $00717171;

  FColor    := $00232323;
  FColorTo  := $003E3E3E;
  FSnap := True;

  FFont     := TFont.Create;
  FFont.Assign(FPlanner.Font);
  FFont.OnChange := FontChanged;
end;

destructor TTimeZoneProperty.Destroy;
begin
  FreeAndNil(FFont);
  inherited;
end;

procedure TTimeZoneProperty.Assign(Source: TPersistent);
var
  TimeZoneProperty: TTimeZoneProperty;
begin
  if Source is TTimeZoneProperty then
  begin
    TimeZoneProperty := TTimeZoneProperty(Source);
    FHeight                 := TimeZoneProperty.Height;
    FDisplayType            := TimeZoneProperty.DisplayType;
    FDisplayLargeUnit       := TimeZoneProperty.DisplayLargeUnit;
    FDisplaySmallUnit       := TimeZoneProperty.DisplaySmallUnit;
    FDisplayStart           := TimeZoneProperty.DisplayStart;
    FDisplayEnd             := TimeZoneProperty.DisplayEnd;
    FDelimiterIntervalWidth := TimeZoneProperty.DelimiterIntervalWidth;
    FDelimiterDisplayTop    := TimeZoneProperty.DelimiterDisplayTop;
    FDelimiterLargeHeight   := TimeZoneProperty.DelimiterLargeHeight;
    FDelimiterSmallHeight   := TimeZoneProperty.DelimiterSmallHeight;
    FDelimiterLineColor     := TimeZoneProperty.DelimiterLineColor;

    FColor    := TimeZoneProperty.Color;
    FColorTo  := TimeZoneProperty.ColorTo;
    FSnap     := TimeZoneProperty.Snap;

    FFont.Assign(TimeZoneProperty.Font);
  end
  else inherited Assign(Source);
end;

procedure TTimeZoneProperty.CalcUnitCount;
begin
  case DisplayType of
    dtYear: FUnitCount := YearsBetween(DisplayStart, DisplayEnd);
    dtMonth: FUnitCount := MonthsBetween(DisplayStart, DisplayEnd);
    dtDay: FUnitCount := DaysBetween(DisplayStart, DisplayEnd);
    dtHour: FUnitCount := HoursBetween(DisplayStart, DisplayEnd);
    dtMinute: FUnitCount := MinutesBetween(DisplayStart, DisplayEnd);
  end;
  if DisplayStart > DisplayEnd then FUnitCount := FUnitCount * (-1);
end;

procedure TTimeZoneProperty.SetHeight(Value: Integer);
begin
  if FHeight <> Value then
  begin
    FSaveHeight := FHeight;
    FHeight := Value;
    with FPlanner do Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
  end;
end;

procedure TTimeZoneProperty.SetDisplayStart(Value: TDateTime);
begin
  if FDisplayStart <> Value then
  begin
    FDisplayStart := Value;
    if FDisplayStart > DisplayEnd then FDisplayStart := DisplayEnd;

    CalcUnitCount;
    Planner.UpdateScrollRange;
    Planner.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetDisplayEnd(Value: TDateTime);
begin
  if FDisplayEnd <> Value then
  begin
    FDisplayEnd := Value;
    if FDisplayEnd < DisplayStart then FDisplayEnd := DisplayStart;

    CalcUnitCount;
    Planner.UpdateScrollRange;
    Planner.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetDisplayType(Value: TDisplayType);
begin
  if FDisplayType <> Value then
  begin
    FDisplayType := Value;
    CalcUnitCount;
    Planner.UpdateScrollRange;
    Planner.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetDisplayLargeUnit(Value: Integer);
begin
  if FDisplayLargeUnit  <> Value then
  begin
    FDisplayLargeUnit  := Value;
    Planner.UpdateScrollRange;
    Planner.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetDisplaySmallUnit(Value: Integer);
begin
  if FDisplaySmallUnit  <> Value then
  begin
    FDisplaySmallUnit  := Value;
    Planner.UpdateScrollRange;
    Planner.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetDelimiterIntervalWidth(Value: Integer);
begin
  if FDelimiterIntervalWidth  <> Value then
  begin
    FDelimiterIntervalWidth  := Value;
    Planner.UpdateScrollRange;
    Planner.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetDelimiterDisplayTop(Value: Integer);
begin
  if FDelimiterDisplayTop  <> Value then
  begin
    FDelimiterDisplayTop  := Value;
    Planner.TimeZone.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetDelimiterLargeHeight(Value: Integer);
begin
  if FDelimiterLargeHeight  <> Value then
  begin
    FDelimiterLargeHeight  := Value;
    Planner.TimeZone.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetDelimiterSmallHeight(Value: Integer);
begin
  if FDelimiterSmallHeight  <> Value then
  begin
    FDelimiterSmallHeight  := Value;
    Planner.TimeZone.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetDelimiterLineColor(Value: TColor);
begin
  if FDelimiterLineColor <> Value then
  begin
    FDelimiterLineColor := Value;
    Planner.TimeZone.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    Planner.TimeZone.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetColorTo(Value: TColor);
begin
  if FColorTo <> Value then
  begin
    FColorTo := Value;
    Planner.TimeZone.Repaint;
  end;
end;

procedure TTimeZoneProperty.SetSnap(Value: Boolean);
begin
  if FSnap <> Value then
  begin
    FSnap := Value;
  end;
end;

procedure TTimeZoneProperty.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
end;

procedure TTimeZoneProperty.FontChanged(Sender: TObject);
begin
  Planner.Repaint;
end;

{ TGroupProperty}

constructor TGroupProperty.Create(APlanner: TWMPlanner);
begin
  FPlanner := APlanner;

  FMinHeight := 48;
  FMaxHeight := 480;
  FDefaultHeight := 120;

  FColor := $00505050;
  FSelectedColor := $007A7A7A;

  FFont := TFont.Create;
  FFont.Assign(FPlanner.Font);
  FFont.OnChange := FontChanged;

  FLineHorzColor := $00353535;
  FLineVertColor := $00353535;
end;

destructor TGroupProperty.Destroy;
begin
  FreeAndNil(FFont);
  inherited;
end;

procedure TGroupProperty.Assign(Source: TPersistent);
var
  GroupProperty: TGroupProperty;
begin
  if Source is TGroupProperty then
  begin
    GroupProperty := TGroupProperty(Source);
    FMinHeight := GroupProperty.MinHeight;
    FMaxHeight := GroupProperty.MaxHeight;
    FColor := GroupProperty.Color;
    FSelectedColor := GroupProperty.SelectedColor;
    FFont.Assign(GroupProperty.Font);
  end
  else inherited Assign(Source);
end;

procedure TGroupProperty.SetMinHeight(Value: Integer);
begin
  if Value < 0 then exit;
  if FMinHeight <> Value then
  begin
    FMinHeight := Value;
  end;
end;

procedure TGroupProperty.SetMaxHeight(Value: Integer);
begin
  if Value < 0 then exit;
  if FMaxHeight <> Value then
  begin
    FMaxHeight := Value;
  end;
end;

procedure TGroupProperty.SetDefaultHeight(Value: Integer);
begin
  if Value < 0 then exit;
  if FDefaultHeight <> Value then
  begin
    FDefaultHeight := Value;
  end;
end;

procedure TGroupProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    Planner.Repaint;
  end;
end;

procedure TGroupProperty.SetSelectedColor(Value: TColor);
begin
  if FSelectedColor <> Value then
  begin
    FSelectedColor := Value;
    Planner.Repaint;
  end;
end;

procedure TGroupProperty.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
end;

procedure TGroupProperty.SetLineHorzColor(Value: TColor);
begin
  if FLineHorzColor <> Value then
  begin
    FLineHorzColor := Value;
    Planner.Repaint;
  end;
end;

procedure TGroupProperty.SetLineVertColor(Value: TColor);
begin
  if FLineVertColor <> Value then
  begin
    FLineVertColor := Value;
    Planner.Repaint;
  end;
end;

procedure TGroupProperty.FontChanged(Sender: TObject);
begin
  Planner.Repaint;
end;

{ TBandProperty}

constructor TBandProperty.Create(APlanner: TWMPlanner);
begin
  FPlanner := APlanner;

  FSelectedColor := $008F9580;
  FColor := $00D3D7BD;

  FFont := TFont.Create;
  FFont.Assign(FPlanner.Font);
  FFont.OnChange := FontChanged;

  FCaptionHeight := 18;
  FCaptionColor := $00BBC19A;
  FCaptionSelectedColor := $005E614D;

  FCaptionFont := TFont.Create;
  FCaptionFont.Assign(FPlanner.Font);
  FCaptionFont.OnChange := CaptionFontChanged;
end;

destructor TBandProperty.Destroy;
begin
  FreeAndNil(FFont);
  FreeAndNil(FCaptionFont);
  inherited;
end;

procedure TBandProperty.Assign(Source: TPersistent);
var
  BandProperty: TBandProperty;
begin
  if Source is TBandProperty then
  begin
    BandProperty := TBandProperty(Source);
    FColor := BandProperty.Color;
    FSelectedColor := BandProperty.SelectedColor;
    FFont.Assign(BandProperty.Font);

    FCaptionColor := BandProperty.CaptionColor;
    FCaptionSelectedColor := BandProperty.CaptionSelectedColor;
    FCaptionFont.Assign(BandProperty.CaptionFont);
  end
  else inherited Assign(Source);
end;

procedure TBandProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    Planner.Repaint;
  end;
end;

procedure TBandProperty.SetSelectedColor(Value: TColor);
begin
  if FSelectedColor <> Value then
  begin
    FSelectedColor := Value;
    Planner.Repaint;
  end;
end;

procedure TBandProperty.SetFont(Value: TFont);
begin
  FFont.Assign(Value);
end;

procedure TBandProperty.SetCaptionHeight(Value: Integer);
begin
  if FCaptionHeight <> Value then
  begin
    FCaptionHeight := Value;
    Planner.Repaint;
  end;
end;

procedure TBandProperty.SetCaptionColor(Value: TColor);
begin
  if FCaptionColor <> Value then
  begin
    FCaptionColor := Value;
    Planner.Repaint;
  end;
end;

procedure TBandProperty.SetCaptionSelectedColor(Value: TColor);
begin
  if FCaptionSelectedColor <> Value then
  begin
    FCaptionSelectedColor := Value;
    Planner.Repaint;
  end;
end;

procedure TBandProperty.SetCaptionFont(Value: TFont);
begin
  FCaptionFont.Assign(Value);
end;

procedure TBandProperty.FontChanged(Sender: TObject);
begin
  Planner.Repaint;
end;

procedure TBandProperty.CaptionFontChanged(Sender: TObject);
begin
  Planner.Repaint;
end;

{ TBandAttribute }

constructor TBandAttribute.Create(ABand: TBand);
begin
  FBand := ABand;

  FStartTime := MinDateTime;
  FEndTime   := MinDateTime;
  FCaption   := '';
  FTitle     := '';

  FCycle           := False;
  FCycleType       := ctDay;
  FCycleWeeks      := [];
  FCycleExpireDate := MinDateTime;
end;

destructor TBandAttribute.Destroy;
begin
  inherited;
end;

procedure TBandAttribute.Assign(Source: TPersistent);
var
  BandAttribute: TBandAttribute;
begin
  if Source is TBandAttribute then
  begin
    BandAttribute := TBandAttribute(Source);

    FStartTime := BandAttribute.StartTime;
    FEndTime   := BandAttribute.FEndTime;
    FCaption   := BandAttribute.Caption;
    FTitle     := BandAttribute.Title;

    FCycle           := BandAttribute.Cycle;
    FCycleType       := BandAttribute.CycleType;
    FCycleWeeks      := BandAttribute.CycleWeeks;
    FCycleExpireDate := BandAttribute.CycleExpireDate;
  end
  else inherited Assign(Source);
end;

procedure TBandAttribute.SetStartTime(Value: TDateTime);
begin
  if FStartTime <> Value then
  begin
    FStartTime := Value;
    if Assigned(Band) then Band.Changed(False);
  end;
end;

procedure TBandAttribute.SetEndTime(Value: TDateTime);
begin
  if FEndTime <> Value then
  begin
    FEndTime := Value;
    if Assigned(Band) then Band.Changed(False);
  end;
end;

procedure TBandAttribute.SetCaption(Value: String);
begin
  if FCaption <> Value then
  begin
    FCaption := Value;
    if Assigned(Band) then Band.Changed(False);
  end;
end;

procedure TBandAttribute.SetTitle(Value: String);
begin
  if FTitle <> Value then
  begin
    FTitle := Value;
    if Assigned(Band) then Band.Changed(False);
  end;
end;

procedure TBandAttribute.SetCycle(Value: Boolean);
begin
  if FCycle <> Value then
  begin
    FCycle := Value;
    if Assigned(Band) then Band.Changed(False);
  end;
end;

procedure TBandAttribute.SetCycleType(Value: TCycleType);
begin
  if FCycleType <> Value then
  begin
    FCycleType := Value;
    if Assigned(Band) and Cycle then Band.Changed(False);
  end;
end;

procedure TBandAttribute.SetCycleWeeks(Value: TCycleWeeks);
begin
  if FCycleWeeks <> Value then
  begin
    FCycleWeeks := Value;
    if Assigned(Band) and Cycle then Band.Changed(False);
  end;
end;

procedure TBandAttribute.SetCycleExpireDate(Value: TDateTime);
begin
  if FCycleExpireDate <> Value then
  begin
    FCycleExpireDate := Value;
    if Assigned(Band) and Cycle then Band.Changed(False);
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

constructor TTimeZone.Create(APlanner: TWMPlanner);
begin
  inherited Create(APlanner);

  ControlStyle := ControlStyle + [csOpaque];
  FPlanner          := APlanner;
  FTimeZoneProperty := APlanner.TimeZoneProperty;
  Parent            := APlanner;
  FClicked := False;
end;

destructor TTimeZone.Destroy;
begin
  inherited Destroy;
end;

procedure TTimeZone.DrawTime;
var
  I, J: Integer;
  iLine, iStep, iPos, iLength: Integer;
  UpperTimeString, TimeString: String;
  P: TPoint;
  L, T, W, H, F: Integer;

  R: TRect;
  Bitmap, B: TBitmap;

  function GetUpperTimeString(AUnit: Integer): String;
  begin
    case Planner.TimeZoneProperty.DisplayType of
      dtYear: Result := '';
      dtMonth: Result := FormatDateTime('YYYY', IncMonth(FTimeZoneProperty.DisplayStart, AUnit));
      dtDay: Result := FormatDateTime('YYYY' + FormatSettings.DateSeparator + 'MM', IncDay(FTimeZoneProperty.DisplayStart, AUnit));
      dtHour: Result := FormatDateTime(FormatSettings.ShortDateFormat, IncHour(FTimeZoneProperty.DisplayStart, AUnit));
      dtMinute: Result := FormatDateTime(FormatSettings.ShortDateFormat, IncMinute(FTimeZoneProperty.DisplayStart, AUnit));
    end;
  end;

  function GetTimeString(AUnit: Integer): String;
  begin
    case Planner.TimeZoneProperty.DisplayType of
      dtYear: Result := FormatDateTime('YYYY', IncYear(FTimeZoneProperty.DisplayStart, AUnit));
      dtMonth: Result := FormatDateTime('MM', IncMonth(FTimeZoneProperty.DisplayStart, AUnit));
      dtDay: Result := FormatDateTime('DD', IncDay(FTimeZoneProperty.DisplayStart, AUnit));
      dtHour: Result := FormatDateTime('hh', IncHour(FTimeZoneProperty.DisplayStart, AUnit));
      dtMinute: Result := FormatDateTime('hh:mm', IncMinute(FTimeZoneProperty.DisplayStart, AUnit));
    end;
  end;

begin
  inherited;
  Bitmap := TBitmap.Create;
  try
    Bitmap.Width := ClientWidth;
    Bitmap.Height := Planner.TimeZoneProperty.Height;
    with FTimeZoneProperty, Bitmap do
    begin
      R := ClientRect;
      R.Bottom := FTimeZoneProperty.Height - 1;
      if Planner.Enabled then
      begin
        Canvas.Brush.Color := Color;
        GradientFillRect(grVertical, Canvas, R, ColorTo, Color);
      end
      else
      begin
        Canvas.Brush.Color := clGray;
        GradientFillRect(grVertical, Canvas, R, clDkGray, clDkGray);
      end;

      Canvas.Pen.Color := DelimiterLineColor;
      Canvas.Font.Assign(Planner.TimeZoneProperty.Font);
      if not Planner.Enabled then Canvas.Font.Color := clSilver;

      iPos := 0;
  //    I := Planner.GetUnitNumberFromXPos(Planner.GroupositionBarProperty.Width + 1);
      I := Planner.GetUnitNumberFromXPos(1);

  //    FScrollMax := (FDisplayPeriodDay div FFrameSkip) * FFrameGap;
  //    SetScrollRange(Handle, SB_HORZ, FScrollMin, FScrollMax, True);


      while (iPos <= ClientWidth - 1) do
      begin
        iPos := Round(I * (DelimiterIntervalWidth / DisplaySmallUnit)) - Planner.HorzScrollPos;
        if ((I mod (DisplaySmallUnit * DisplayLargeUnit)) = 0) then
        begin
          SetBkMode(Canvas.Handle, Windows.TransParent);
          if UpperTimeString <> GetUpperTimeString(I) then
          begin
            UpperTimeString := GetUpperTimeString(I);
            Canvas.TextOut(iPos, DelimiterDisplayTop - Canvas.TextHeight(UpperTimeString) * 2, UpperTimeString);
          end;
          TimeString := GetTimeString(I);
          Canvas.TextOut(iPos{ - Canvas.TextWidth(TimeString) div 2}, DelimiterDisplayTop - Canvas.TextHeight(TimeString), TimeString);
          Canvas.MoveTo(iPos, DelimiterDisplayTop);
          Canvas.LineTo(iPos, DelimiterDisplayTop + DelimiterLargeHeight);
        end
        else if ((I mod DisplaySmallUnit) = 0) then
        begin
          Canvas.MoveTo(iPos, DelimiterDisplayTop + DelimiterLargeHeight - DelimiterSmallHeight);
          Canvas.LineTo(iPos, DelimiterDisplayTop + DelimiterLargeHeight);
        end;
        Inc(I, 1);
      end;

      Canvas.Pen.Color := $00828C8E;
      Canvas.MoveTo(R.Right - 1, R.Top);
      Canvas.LineTo(R.Right - 1, R.Bottom);
      Canvas.MoveTo(R.Left, R.Bottom - 1);
      Canvas.LineTo(R.Right - 1, R.Bottom - 1);
    end;
    BitBlt(Canvas.Handle, 0, 0, Bitmap.Width, Bitmap.Height, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
  finally
    FreeAndNil(Bitmap);
  end;
end;

procedure TTimeZone.Paint;
begin
  inherited;
  DrawTime;
  Planner.FTimeZonePainted := True;
end;

function TTimeZone.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
  Result.Bottom := Planner.TimeZoneProperty.Height - 1;
end;

procedure TTimeZone.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if (Button = mbLeft) then
  begin
    FClicked := True;
    Planner.SetFocus;
  end;
end;

procedure TTimeZone.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Planner.ScreenToClient(P);
  Planner.MouseMove(Shift, P.X, P.Y);
end;

procedure TTimeZone.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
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
  inherited;
  Message.Result := 1;
end;

{ TGroupPanel }

constructor TGroupPanel.Create(APlanner: TWMPlanner);
begin
  inherited Create(APlanner);
  ControlStyle := ControlStyle + [csOpaque];

  FPlanner := APlanner;
  Parent := APlanner;

{  FHorzScrollPos := 0;
  FHorzScrollMin := 0;
  FHorzScrollMax := 0;
  FVertScrollPos := 0;
  FVertScrollMin := 0;
  FVertScrollMax := 0; }
end;

destructor TGroupPanel.Destroy;
begin
  inherited Destroy;
end;

procedure TGroupPanel.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or WS_HSCROLL or WS_VSCROLL;
end;

procedure TGroupPanel.Paint;
begin
  inherited;
//  Canvas.Brush.Color := Color;
//  Canvas.FillRect(ClientRect);
end;

procedure TGroupPanel.SetBounds(ALeft, ATop, AWidth, AHeight: Integer);
begin
  inherited SetBounds(ALeft, ATop, AWidth, AHeight);
  AdjustGroup;
end;

procedure TGroupPanel.AdjustGroup;
var
  I: Integer;
  L, T, W, H: Integer;
  Group: TGroup;
  GroupSumHeight, GroupHeight: Integer;
begin
  if Planner.GroupList.Count <= 0 then exit;

  L := 0;
  T := 0;
  W := ClientWidth;
  H := ClientHeight;
  if H < 0 then H := 0;

  GroupHeight := 0;
  GroupSumHeight := 0;
  for I := 0 to Planner.GroupList.Count - 1 do
  begin
    Inc(GroupSumHeight, Planner.GroupProperty.MinHeight);
    if //(I >= 1 - 1) and
       (GroupSumHeight + Planner.GroupProperty.MinHeight > H) then
    begin
      GroupHeight := H div (I + 1);
      break;
    end;
  end;

  if (GroupHeight = 0) and (GroupSumHeight < H) then
  begin
    GroupHeight := H div Planner.GroupList.Count;
  end;

{  if GroupHeight > 0 then
  begin
    for I := 0 to Planner.GroupList.Count - 1 do
    begin
      if Assigned(GroupList[I]) then
      begin
        TGroup(GroupList[I]).SetBounds(L, T, W, GroupHeight);
        Inc(T, GroupHeight);
      end;
    end;
  end; }

  T := - Planner.VertScrollPos;

  for I := 0 to Planner.GroupList.Count - 1 do
  begin
    if Planner.Groups[I] = nil then Continue;
    
    Group := Planner.Groups[I];
//    Group.Width := ClientWidth;
//    Group.Height := GroupHeight;
//    Group.Left := 0;
//    Group.Top := T;// - Group.Height + 1;// - I;
    Group.SetBounds(L, T, W, GroupHeight);
    T := Group.Top + Group.Height - 1;
  end;
end;

function TGroupPanel.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
  Result.Top    := Planner.TimeZoneProperty.Height;
  Result.Bottom := Result.Bottom + Planner.TimeZoneProperty.Height;
end;

procedure TGroupPanel.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Planner.ScreenToClient(P);
  Planner.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TGroupPanel.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Planner.ScreenToClient(P);
  Planner.MouseMove(Shift, P.X, P.Y);
end;

procedure TGroupPanel.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Planner.ScreenToClient(P);
  Planner.MouseUp(Button, Shift, P.X, P.Y);
end;

procedure TGroupPanel.WMHScroll(var Message: TWMHScroll);
var
//  Key: TDBCtrlGridKey;
  SI: TScrollInfo;
  ScrollUnit: Integer;
  NewPos: Longint;
  P: TPoint;
  HotSpotX: Integer;
  I: Integer;
begin
  inherited;
  with Planner, TimeZoneProperty do
  begin
    if (HorzScrollMin = 0) and (HorzScrollMax = 0) then exit;

    SI.cbSize := sizeof(SI);
    SI.fMask := SIF_ALL;
    GetScrollInfo(Self.Handle, SB_HORZ, SI);
    ScrollUnit := DisplayLargeUnit * DelimiterIntervalWidth;

    NewPos := HorzScrollPos;
    case Message.ScrollCode of
      SB_LEFT: NewPos := HorzScrollMin;
      SB_RIGHT: NewPos := HorzScrollMax;
      SB_PAGELEFT: Dec(NewPos, (ClientWidth div ScrollUnit) * ScrollUnit);
      SB_PAGERIGHT: Inc(NewPos, (ClientWidth div ScrollUnit) * ScrollUnit);
      SB_LINELEFT: Dec(NewPos, ScrollUnit);
      SB_LINERIGHT: Inc(NewPos, ScrollUnit);
      SB_THUMBTRACK, SB_THUMBPOSITION: NewPos := SI.nTrackPos;
    end;

//    ShowMessage(IntToStr(SI.nPage));
    if NewPos < HorzScrollMin then NewPos := HorzScrollMin;
    if NewPos > HorzScrollMax - SI.nPage + 1 then NewPos := HorzScrollMax - SI.nPage + 1;

    if HorzScrollPos = NewPos then exit;

    SetScrollPos(Self.Handle, SB_HORZ, NewPos, True);
    FHorzScrollPos := NewPos;

    for I := 0 to Planner.GroupCount - 1 do
      Planner.Groups[I].Repaint;
    TimeZone.Repaint;

{    if Assigned(FOnScrollEvent) then
      FOnScrollEvent(Self, Message); }
  end;
end;

procedure TGroupPanel.WMVScroll(var Message: TWMVScroll);
var
  SI: TScrollInfo;
  ScrollUnit: Integer;
  NewPos: Longint;
begin
  with Planner, TimeZoneProperty do
  begin
    if (VertScrollMin = 0) and (VertScrollMax = 0) then exit;

    ScrollUnit := 8;

    SI.cbSize := sizeof(SI);
    SI.fMask := SIF_ALL;
    GetScrollInfo(Self.Handle, SB_VERT, SI);

    NewPos := FVertScrollPos;
    case Message.ScrollCode of
      SB_TOP: NewPos := FVertScrollMin;
      SB_BOTTOM: NewPos := FVertScrollMax;
      SB_PAGEUP: Dec(NewPos, (ClientHeight div ScrollUnit) * ScrollUnit);
      SB_PAGEDOWN: Inc(NewPos, (ClientHeight div ScrollUnit) * ScrollUnit);
      SB_LINEUP: Dec(NewPos, ScrollUnit);
      SB_LINEDOWN: Inc(NewPos, ScrollUnit);
      SB_THUMBTRACK, SB_THUMBPOSITION: NewPos := SI.nTrackPos;
    end;
    if NewPos < FVertScrollMin then NewPos := FVertScrollMin;
    if NewPos > FVertScrollMax - SI.nPage + 1 then NewPos := FVertScrollMax - SI.nPage + 1;

    if FVertScrollPos = NewPos then exit;

    SetScrollPos(Self.Handle, SB_VERT, NewPos, True);
    FVertScrollPos := NewPos;
    AdjustGroup;
//    Self.Repaint;
//    Planner.TimeZone.Repaint;
  end;
end;

procedure TGroupPanel.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
begin
  R := ClientRect;
{  Canvas.Pen.Color := $0097A3A5;
  Canvas.MoveTo(R.Left, R.Top);
  Canvas.LineTo(R.Right, R.Top); }

  Message.Result := 0;
end;

procedure TGroupPanel.CMDrag(var Message: TCMDrag);
begin
  inherited;
  Planner.CMDrag(Message);
end;

{ TGroup }

constructor TGroup.Create(AGroupPanel: TGroupPanel; AIndex: Integer);
begin
  inherited Create(AGroupPanel);
  ControlStyle := ControlStyle + [csOpaque];

  FGroupPanel := AGroupPanel;
  FPlanner    := FGroupPanel.Planner;
  FGroupProperty := FGroupPanel.Planner.GetGroupProperty;
  Parent      := FGroupPanel;
  FIndex      := AIndex;

  Height      := FPlanner.GroupProperty.MinHeight;

  FBands := TBands.Create(FPlanner, Self, TBand);
  FSelectedBand := nil;

{  FMinBandInUnit   := -1;
  FMaxBandOutUnit  := -1;

  FGapInUnit   := 0;
  FGapOutUnit  := 0; }

  FCanvasBitmap := TBitmap.Create;
end;

destructor TGroup.Destroy;
begin
  FreeAndNil(FBands);

  FCanvasBitmap.Free;
  inherited Destroy;
end;

{procedure TGroup.BandSeletedAll(Value: Boolean);
var
  I: Integer;
begin
  for I := 0 to Bands.Count - 1 do
    Bands[I].Selected := Value;
end;

procedure TGroup.TransitionSeletedAll(Value: Boolean);
var
  I: Integer;
begin
  for I := 0 to Bands.Count - 1 do
  begin
    if Bands[I].TransitionHead <> nil then Bands[I].TransitionHead.Selected := Value;
    if Bands[I].TransitionTail <> nil then Bands[I].TransitionTail.Selected := Value;
  end;
end; }

function TGroup.GetDisplayRect: TRect;
begin
  Result := ClientRect;

  Result.TopLeft := ClientToScreen(Result.TopLeft);
  Result.BottomRight := ClientToScreen(Result.BottomRight);

  Result.TopLeft := Planner.ScreenToClient(Result.TopLeft);
  Result.BottomRight := Planner.ScreenToClient(Result.BottomRight);
end;

procedure TGroup.SetSelected(Value: Boolean);
var
  I: Integer;
begin
  if FSelected <> Value then
  begin
    FSelected := Value;

    if FSelected then
    begin
      Planner.FSelectedGroup := Self;
      for I := 0 to Planner.GroupList.Count - 1 do
        if (Planner.Groups[I] <> nil) and
           (Planner.Groups[I] <> Self) then
          Planner.Groups[I].Selected := False;
    end
    else
    begin
      Planner.FSelectedGroup := nil;
    end;

    Repaint;
  end;
end;

procedure TGroup.SetBands(Value: TBands);
begin
  Bands.Assign(Value);
end;

procedure TGroup.SetSelectedBand(Value: TBand);
begin
  Value.Selected := True;
  FSelectedBand := Value;
end;

procedure TGroup.BandSelectedAll(Value: Boolean);
var
  I: Integer;
begin
  for I := 0 to Bands.Count - 1 do
  begin
    if not Value then Bands[I].SelectedDisplays.Clear;
    Bands[I].Selected := Value;
  end;
end;

procedure TGroup.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Planner.ScreenToClient(P);
  Planner.MouseDown(Button, Shift, P.X, P.Y);
end;

procedure TGroup.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := GroupPanel.ScreenToClient(P);
  GroupPanel.MouseMove(Shift, P.X, P.Y);
end;

procedure TGroup.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseUp(Button, Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Planner.ScreenToClient(P);
  Planner.MouseUp(Button, Shift, P.X, P.Y);
end;

procedure TGroup.DrawBand(ACanvas: TCanvas; ABand: TBand; AStart, AEnd: TDateTime);
var
  R, T: TRect;
  I, Len: Integer;
  Flags: Longint;
  TimeString: String;

  D: TBandDisplay;
begin
  if ABand = nil then exit;
  if AStart >= AEnd then exit;

{  InUnit  := ABand.InUnit;
  OutUnit := ABand.OutUnit }

  D := ABand.GetSelectedDisplayByTime(AStart, AEnd);

  R := ClientRect;//Rect(0, 0, ClientWidth, ClientHeight);
  InflateRect(R, -1, -1);
  R.Left  := Planner.GetXPosFromDateTime(AStart){ - Planner.GroupositionBarProperty.Width} - 1;
  R.Right := Planner.GetXPosFromDateTime(AEnd){ - Planner.GroupositionBarProperty.Width} - 1;
  if R.Left >= R.Right then R.Right := R.Left + 1;

  ACanvas.Brush.Style := bsSolid;

  // Band Fill Rect
  if ABand.Selected and Assigned(D) then
  begin
    ACanvas.Brush.Color := Planner.BandProperty.SelectedColor;
    ACanvas.FillRect(R);
  end
  else
  begin
    ACanvas.Brush.Color := Planner.BandProperty.Color;
    ACanvas.FillRect(R);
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
  if Planner.GroupProperty.MinHeight < Planner.BandProperty.CaptionHeight then
    T.Bottom := T.Top + Planner.GroupProperty.MinHeight
  else T.Bottom := T.Top + Planner.BandProperty.CaptionHeight;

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
  ACanvas.Font.Assign(Planner.BandProperty.CaptionFont);
  if ABand.Selected and Assigned(D) then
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

//  Canvas.Font.Size := 7;
  ACanvas.Brush.Style := bsClear;
  InflateRect(T, -1, -1);
//  ACanvas.TextRect(T, T.Left + 1, T.Top + 1, String(ABand.BandAttribute.Caption));

  Flags := DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOCLIP or DT_VCENTER or DT_LEFT;
  DrawText(ACanvas.Handle, PChar(ABand.Attribute.Caption), Length(ABand.Attribute.Caption), T, Flags);

  ACanvas.Font.Assign(Planner.BandProperty.Font);
  T.Top := T.Bottom + 2;
  T.Bottom := R.Bottom;

  case Planner.TimeZoneProperty.DisplayType of
    dtYear: TimeString := Format('%s~%s', [FormatDateTime('YYYY', AStart), FormatDateTime('YYYY', AEnd)]);
    dtMonth: TimeString := Format('%s~%s', [FormatDateTime('MM', AStart), FormatDateTime('MM', AEnd)]);
    dtDay: TimeString := Format('%s~%s', [FormatDateTime('DD', AStart), FormatDateTime('DD', AEnd)]);
    dtHour: TimeString := Format('%s~%s', [FormatDateTime('hh', AStart), FormatDateTime('hh', AEnd)]);
    dtMinute: TimeString := Format('%s~%s', [FormatDateTime('hh:mm', AStart), FormatDateTime('hh:mm', AEnd)]);
    else TimeString := '';
  end;

  TimeString := TimeString + #13#10 +
                SampleTimeToTimeCode(SecondsBetween(AStart, AEnd)) + #13#10 +
                String(ABand.Attribute.Title);

  Flags := DT_WORDBREAK or DT_WORD_ELLIPSIS or DT_END_ELLIPSIS or DT_EDITCONTROL or DT_LEFT;
  DrawText(ACanvas.Handle, PChar(TimeString), Length(TimeString), T, Flags);


//  ACanvas.TextOut(R.Left + 2, R.Top + 30, IntToStr(ABand.InUnit));
//  ACanvas.TextOut(R.Left + 2, R.Top + 50, IntToStr(ABand.OutUnit));

  ABand.Displays.Add(AStart, AEnd);
end;

procedure TGroup.DrawBand(ACanvas: TCanvas; ABand: TBand; AInUnit, AOutUnit: Integer);
var
  R, T: TRect;
  I: Integer;
  InUnit, OutUnit: Integer;
begin
  if ABand = nil then exit;
  if InUnit >= OutUnit then exit;

{  InUnit  := ABand.InUnit;
  OutUnit := ABand.OutUnit }

  R := ClientRect;//Rect(0, 0, ClientWidth, ClientHeight);
  InflateRect(R, -1, -1);
  R.Left  := Planner.GetXPosFromUnitNumber(AInUnit){ - Planner.GroupositionBarProperty.Width} - 1;
  R.Right := Planner.GetXPosFromUnitNumber(AOutUnit){ - Planner.GroupositionBarProperty.Width} - 1;
  if R.Left >= R.Right then R.Right := R.Left + 1;

  ACanvas.Brush.Style := bsSolid;

  // Band Fill Rect
  if ABand.Selected then
  begin
    ACanvas.Brush.Color := Planner.BandProperty.SelectedColor;
    ACanvas.FillRect(R);
  end
  else
  begin
    ACanvas.Brush.Color := Planner.BandProperty.Color;
    ACanvas.FillRect(R);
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
  if Planner.GroupProperty.MinHeight < 16 then
    T.Bottom := T.Top + Planner.GroupProperty.MinHeight
  else T.Bottom := T.Top + 16;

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
  ACanvas.Font.Assign(Planner.GroupProperty.Font);
  if ABand.Selected then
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

//  Canvas.Font.Size := 7;
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextRect(T, T.Left + 1, T.Top + 1, String(ABand.Attribute.Caption));

//  ACanvas.TextOut(R.Left + 2, R.Top + 30, IntToStr(ABand.InUnit));
//  ACanvas.TextOut(R.Left + 2, R.Top + 50, IntToStr(ABand.OutUnit));
end;

procedure TGroup.Paint;
var
  R: TRect;
  I, Count: Integer;
  Flags: Cardinal;
  TextRect: TRect;

  Bitmap: TBitmap;

  Band: TBand;
  StartTime, EndTime: TDateTime;
  CycleStart, CycleEnd: TDateTime;
  YY1, MM1, DD1: Word;
  YY2, MM2, DD2: Word;
  InUnit, OutUnit: Integer;
  NextCount: Integer;
begin
  inherited;
  Bitmap := TBitmap.Create;
  try
    Bitmap.Width  := ClientWidth;
    Bitmap.Height := ClientHeight;
    with Bitmap do
    begin

  R := ClientRect;

  Canvas.Brush.Style := bsSolid;

  // Panel Fill Rect
  InflateRect(R, 0, -1);
  if Selected then Canvas.Brush.Color := Planner.GroupProperty.SelectedColor// $00C2D2D4
  else Canvas.Brush.Color := Planner.GroupProperty.Color;//$00D8E9EC;
  Canvas.FillRect(R);

  InflateRect(R, 0, 1);
  Canvas.Pen.Color := Planner.GroupProperty.LineHorzColor;
//  Canvas.Pen.Color := $00828C8E;
  Canvas.MoveTo(R.Left, R.Top);
  Canvas.LineTo(R.Right, R.Top);
  Canvas.MoveTo(R.Left, R.Bottom - 1);
  Canvas.LineTo(R.Right, R.Bottom - 1);

  Canvas.Pen.Color := Planner.GroupProperty.LineVertColor;
  Canvas.MoveTo(R.Right - 1, R.Top);
  Canvas.LineTo(R.Right - 1, R.Bottom - 1);

  // Band 처리
  if Bands.Count > 0 then
  begin
    with Planner do
    begin
      for I := 0 to Bands.Count - 1 do
      begin
        Band := Bands[I];
        Band.Displays.Clear;

        StartTime := Band.Attribute.StartTime;
        EndTime   := Band.Attribute.EndTime;

        case Band.Attribute.CycleType of
          ctYear,
          ctMonth: DecodeDate(StartTime, YY1, MM1, DD1);
        end;

        CycleStart := StartTime;
        CycleEnd   := EndTime;

        NextCount := Band.GetFirstCycleTime(CycleStart, CycleEnd, Planner.ViewMinDateTime, Planner.ViewMaxDateTime);
        if NextCount < 0 then Continue;

        case Band.Attribute.CycleType of
          ctWeek:
            begin
              StartTime := CycleStart;
              EndTime   := CycleEnd;
            end;
        end;
//        GetParentForm(Planner).Caption := DateTimeToStr(CycleStart) + ' : ' + DateTimeToStr(CycleEnd);
        while True do
        begin
          case Bands[I].Attribute.CycleType of
            ctYear,
            ctMonth:
              begin
                DecodeDate(CycleStart, YY2, MM2, DD2);
                if DD1 = DD2 then
                  DrawBand(Bitmap.Canvas, Band, CycleStart, CycleEnd);
              end;
            ctWeek:
              begin
//                ShowMessage(DateTimeToStr(CycleStart));
//                ShowMessage(IntToStr(DayOfTheWeek(CycleStart)));

                if (TCycleWeek(DayOfTheWeek(CycleStart)) in Band.Attribute.CycleWeeks) then
                  DrawBand(Bitmap.Canvas, Band, CycleStart, CycleEnd);
              end;
            else
              DrawBand(Bitmap.Canvas, Band, CycleStart, CycleEnd);
           end;

           if Band.Attribute.Cycle then
           begin
             Band.GetNextCycleTime(CycleStart, CycleEnd, StartTime, EndTime, NextCount + 1);

             if CycleStart >= IncDay(Band.Attribute.CycleExpireDate, 1) then
               break;

             if not InRange(CycleStart, Planner.ViewMinDateTime, Planner.ViewMaxDateTime) and
                not InRange(CycleEnd, ViewMinDateTime, ViewMaxDateTime) then
               break;
           end
           else break;
           Inc(NextCount);
         end;
       Band.SelectedDisplayUpdates;
       Band.DragDisplayUpdates;
     end;
    end;
  end;
    end;
    BitBlt(Self.Canvas.Handle, 0, 0, Bitmap.Width, Bitmap.Height, Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
  finally
    FreeAndNil(Bitmap);
  end;

{  Canvas.Font.Assign(Planner.GroupProperty.Font);
  TextRect := Rect(R.Left + 20, R.Top + 4, R.Right - 34, R.Top + 14);
  Flags := DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOCLIP or DT_VCENTER or DT_LEFT;
  DrawText(Canvas.Handle, PChar(Name), Length(Name), TextRect, Flags); }
end;

procedure TGroup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 0;
end;

procedure TGroup.CMDrag(var Message: TCMDrag);
begin
  inherited;
  GroupPanel.CMDrag(Message);
end;

{ TBand }

constructor TBand.Create(ACollection: TCollection);
begin
  inherited Create(ACollection);

  CoCreateGUID(FBandGUID);
  FAttribute := TBandAttribute.Create(Self);
  FDisplays  := TBandDisplays.Create(Self, TBandDisplay);
  FSelectedDisplays := TBandDisplays.Create(Self, TBandDisplay);
  FDragDisplays := TBandDisplays.Create(Self, TBandDisplay);

//  FInUnit := 0;
//  FOutUnit := 0;
//  FDuration := 0;

  FSelected := False;
  FDragSelect := False;

  FDragSourceGroup := nil;
  FDragTargetGroup := nil;
  FDragTargetIndex := -1;
end;

destructor TBand.Destroy;
begin
  with Planner do
  begin
    if not Selected and (SelectedBandList.IndexOf(Self) >= 0) then
      SelectedBandList.Remove(Self);
    SelectedBandList.Sort(@SelectedBandListSortProc);
  end;

  FreeAndNil(FDragDisplays);
  FreeAndNil(FSelectedDisplays);
  FreeAndNil(FDisplays);
  FreeAndNil(FAttribute);
  inherited Destroy;
end;

procedure TBand.Assign(Source: TPersistent);
var
  Band: TBand;
  I: Integer;
begin
  if Source is TBand then
  begin
    if Assigned(Collection) then Collection.BeginUpdate;
    try
      Band := TBand(Source);

      FBandGUID := Band.BandGUID;
      FAttribute.Assign(Band.Attribute);
      FDisplays.Assign(Band.Displays);
      FSelectedDisplays.Assign(Band.SelectedDisplays);
      FDragDisplays.Assign(Band.DragDisplays);

      FSelected  := Band.Selected;

      FDragSourceGroup := Band.DragSourceGroup;
      FDragTargetGroup := Band.DragTargetGroup;
      FDragTargetIndex := Band.DragTargetIndex;
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

procedure TBand.DisplayUpdates;
var
  I: Integer;
begin
  for I := 0 to Displays.Count - 1 do
    Displays[I].Update;
end;

procedure TBand.SelectedDisplayUpdates;
var
  I: Integer;
begin
  for I := 0 to SelectedDisplays.Count - 1 do
    SelectedDisplays[I].Update;
end;

procedure TBand.DragDisplayUpdates;
var
  I: Integer;
begin
  for I := 0 to DragDisplays.Count - 1 do
    DragDisplays[I].Update;
end;

function TBand.GetFirstCycleTime(var ACycleStart, ACycleEnd: TDateTime; AStart, AEnd: TDateTime): Integer;
var
  I: Integer;
  WeekDateTime: TDateTime;
begin
  Result := 0;
  with Planner do
  begin
    case FAttribute.CycleType of
      ctYear: Result := YearsBetween(ACycleStart, AStart);
      ctMonth: Result := MonthsBetween(ACycleStart, AStart);
      ctWeek:
        begin
          if (FAttribute.CycleWeeks = []) then
          begin
            Result := -1;
            exit;
          end
          else
          begin
            WeekDateTime := AStart;
            while True do
            begin
              I := DayOfTheWeek(WeekDateTime);
              if (TCycleWeek(I) in FAttribute.CycleWeeks) then
              begin
                Result := DaysBetween(ACycleStart, WeekDateTime);
                ACycleStart := IncDay(ACycleStart, Result);
                ACycleEnd   := IncDay(ACycleEnd, Result);
                Result := 0;
                break;
              end
              else WeekDateTime := IncDay(WeekDateTime, 1);
            end;
          end;
//          ShowMessage(DateTimeToStr(WeekDateTime));
  //          if FAttribute.CycleWeeks
//            Result := WeeksBetween(ACycleStart, AStart);
        end;
      ctDay: Result := DaysBetween(ACycleStart, AStart);
    end;
//    ShowMessage(DateTimeToStr(ACycleStart));
//    ShowMessage(DateTimeToStr(AStart));
    if ACycleStart > AStart then
      Result := 0;

    case FAttribute.CycleType of
      ctYear:
        begin
          ACycleStart := IncYear(ACycleStart, Result);
          ACycleEnd   := IncYear(ACycleEnd, Result);
        end;
      ctMonth:
        begin
          ACycleStart := IncMonth(ACycleStart, Result);
          ACycleEnd   := IncMonth(ACycleEnd, Result);
        end;
      ctWeek:
        begin
          ACycleStart := IncWeek(ACycleStart, Result);
          ACycleEnd   := IncWeek(ACycleEnd, Result);
        end;
      ctDay:
        begin
          ACycleStart := IncDay(ACycleStart, Result);
          ACycleEnd   := IncDay(ACycleEnd, Result);
        end;
    end;

    if ACycleStart >= IncDay(FAttribute.CycleExpireDate, 1) then
    begin
      Result := -1;
    end;
  end;
end;

function TBand.GetNextCycleTime(var ACycleStart, ACycleEnd: TDateTime; AStart, AEnd: TDateTime; ACount: Integer = 1): Integer;
begin
  Result := ACount;

  case FAttribute.CycleType of
    ctYear: ACycleStart := IncYear(AStart, ACount);
    ctMonth: ACycleStart := IncMonth(AStart, ACount);
    ctWeek,
    ctDay: ACycleStart := IncDay(AStart, ACount);
  end;

  case FAttribute.CycleType of
    ctYear: ACycleEnd := IncYear(AEnd, ACount);
    ctMonth: ACycleEnd := IncMonth(AEnd, ACount);
    ctWeek,
    ctDay: ACycleEnd := IncDay(AEnd, ACount);
  end;
end;

function TBand.GetAttribute: TBandAttribute;
begin
  Result := FAttribute;
end;

function TBand.GetDisplayRectFromTime(AStart, AEnd: TDateTime): TRect;
var
  G: TGroup;
  R: TRect;
begin
  G := Group;
  if G <> nil then
  begin
    Result := G.ClientRect;
    Result.TopLeft := G.ClientToScreen(Result.TopLeft);
    Result.BottomRight := G.ClientToScreen(Result.BottomRight);

    Result.TopLeft := G.Planner.ScreenToClient(Result.TopLeft);
    Result.BottomRight := G.Planner.ScreenToClient(Result.BottomRight);

    R := G.GroupPanel.DisplayRect;
    if Result.Top < R.Top then Result.Top := R.Top - 1;
    if Result.Bottom > R.Bottom + 1 then Result.Bottom := R.Bottom + 1;

    Result.Left  := G.Planner.GetXPosFromDateTime(AStart);
    Result.Right := G.Planner.GetXPosFromDateTime(AEnd);
  end
  else if DragSourceGroup <> nil then
  begin
    Result := DragSourceGroup.ClientRect;
    Result.TopLeft := DragSourceGroup.ClientToScreen(Result.TopLeft);
    Result.BottomRight := DragSourceGroup.ClientToScreen(Result.BottomRight);

    Result.TopLeft := DragSourceGroup.Planner.ScreenToClient(Result.TopLeft);
    Result.BottomRight := DragSourceGroup.Planner.ScreenToClient(Result.BottomRight);

    Result.Left  := DragSourceGroup.Planner.GetXPosFromDateTime(AStart);
    Result.Right := DragSourceGroup.Planner.GetXPosFromDateTime(AEnd);
  end
  else
  begin
    with Planner do
    begin
      if GroupCount <= 0 then
      begin
        Result := GroupPanel.BoundsRect;
        exit;
      end;

      G := Groups[GroupCount - 1];
      Result := G.DisplayRect;

      Result.Top    := Result.Top - (DragTargetIndex - GroupCount + 1) * 19 + (DragTargetIndex - GroupCount + 1);
      Result.Bottom := Result.Top + 19;

      R := G.GroupPanel.DisplayRect;
      if Result.Top < R.Top then Result.Top := R.Top - 1;
      if Result.Bottom > R.Bottom + 1 then Result.Bottom := R.Bottom + 1;

      Result.Left  := G.Planner.GetXPosFromDateTime(AStart);
      Result.Right := G.Planner.GetXPosFromDateTime(AEnd);
    end;
  end;
end;

function TBand.GetOrgDisplayRectFromTime(AStart, AEnd: TDateTime): TRect;
var
  G: TGroup;
begin
  G := Group;
  if G <> nil then
  begin
    Result := G.ClientRect;
    Result.TopLeft := G.ClientToScreen(Result.TopLeft);
    Result.BottomRight := G.ClientToScreen(Result.BottomRight);

    Result.TopLeft := G.Planner.ScreenToClient(Result.TopLeft);
    Result.BottomRight := G.Planner.ScreenToClient(Result.BottomRight);

    Result.Left  := G.Planner.GetXPosFromDateTime(AStart);
    Result.Right := G.Planner.GetXPosFromDateTime(AEnd);
  end
  else if DragSourceGroup <> nil then
  begin
    Result := DragSourceGroup.ClientRect;
    Result.TopLeft := DragSourceGroup.ClientToScreen(Result.TopLeft);
    Result.BottomRight := DragSourceGroup.ClientToScreen(Result.BottomRight);

    Result.TopLeft := DragSourceGroup.Planner.ScreenToClient(Result.TopLeft);
    Result.BottomRight := DragSourceGroup.Planner.ScreenToClient(Result.BottomRight);

    Result.Left  := DragSourceGroup.Planner.GetXPosFromDateTime(AStart);
    Result.Right := DragSourceGroup.Planner.GetXPosFromDateTime(AEnd);
  end
  else
  begin
    with Planner do
    begin
      if GroupCount <= 0 then
      begin
        Result := GroupPanel.BoundsRect;
        exit;
      end;

      G := Groups[GroupCount - 1];
      Result := G.DisplayRect;

      Result.Top    := Result.Top - (DragTargetIndex - GroupCount + 1) * 19 + (DragTargetIndex - GroupCount + 1);
      Result.Bottom := Result.Top + 19;

      Result.Left  := G.Planner.GetXPosFromDateTime(AStart);
      Result.Right := G.Planner.GetXPosFromDateTime(AEnd);
    end;
  end;
end;

function TBand.GetDisplayRect: TRect;
var
  G: TGroup;
  R: TRect;
begin
  G := Group;
  if G <> nil then
  begin
    Result := G.ClientRect;
    Result.TopLeft := G.ClientToScreen(Result.TopLeft);
    Result.BottomRight := G.ClientToScreen(Result.BottomRight);

    Result.TopLeft := G.Planner.ScreenToClient(Result.TopLeft);
    Result.BottomRight := G.Planner.ScreenToClient(Result.BottomRight);

    R := G.GroupPanel.DisplayRect;
    if Result.Top < R.Top then Result.Top := R.Top - 1;
    if Result.Bottom > R.Bottom + 1 then Result.Bottom := R.Bottom + 1;

    Result.Left  := G.Planner.GetXPosFromDateTime(Attribute.StartTime);
    Result.Right := G.Planner.GetXPosFromDateTime(Attribute.EndTime);
  end
  else
  begin
    with Planner do
    begin
      if GroupCount <= 0 then
      begin
        Result := GroupPanel.BoundsRect;
        exit;
      end;

      G := Groups[GroupCount - 1];
      Result := G.DisplayRect;

      Result.Top    := Result.Top - (DragTargetIndex - GroupCount + 1) * 19 + (DragTargetIndex - GroupCount + 1);
      Result.Bottom := Result.Top + 19;

      R := G.GroupPanel.DisplayRect;
      if Result.Top < R.Top then Result.Top := R.Top - 1;
      if Result.Bottom > R.Bottom + 1 then Result.Bottom := R.Bottom + 1;

      Result.Left  := G.Planner.GetXPosFromDateTime(Attribute.StartTime);
      Result.Right := G.Planner.GetXPosFromDateTime(Attribute.EndTime);
    end;
  end;
end;

function TBand.GetOrgDisplayRect: TRect;
var
  G: TGroup;
begin
  G := Group;
  if G <> nil then
  begin
    Result := G.ClientRect;
    Result.TopLeft := G.ClientToScreen(Result.TopLeft);
    Result.BottomRight := G.ClientToScreen(Result.BottomRight);

    Result.TopLeft := G.Planner.ScreenToClient(Result.TopLeft);
    Result.BottomRight := G.Planner.ScreenToClient(Result.BottomRight);

    Result.Left  := G.Planner.GetXPosFromDateTime(Attribute.StartTime);
    Result.Right := G.Planner.GetXPosFromDateTime(Attribute.EndTime);
  end
  else
  begin
    with Planner do
    begin
      if GroupCount <= 0 then
      begin
        Result := GroupPanel.BoundsRect;
        exit;
      end;

      G := Groups[GroupCount - 1];
      Result := G.DisplayRect;

      Result.Top    := Result.Top - (DragTargetIndex - GroupCount + 1) * 19 + (DragTargetIndex - GroupCount + 1);
      Result.Bottom := Result.Top + 19;

      Result.Left  := G.Planner.GetXPosFromDateTime(Attribute.StartTime);
      Result.Right := G.Planner.GetXPosFromDateTime(Attribute.EndTime);
    end;
  end;
end;

function TBand.GetDisplayAt(X, Y: Integer): TBandDisplay;
var
  I: Integer;
  BandDisplay: TBandDisplay;
begin
  Result := nil;

  for I := 0 to Displays.Count - 1 do
  begin
    BandDisplay := Displays[I];
    if PtInRect(BandDisplay.DisplayRect, Point(X, Y)) then
    begin
      Result := BandDisplay;
      break;
    end;
  end;
end;

function TBand.GetSelectedDisplayByTime(AStart, AEnd: TDateTime): TBandDisplay;
var
  I: Integer;
  BandDisplay: TBandDisplay;
begin
  Result := nil;
  for I := 0 to SelectedDisplays.Count - 1 do
  begin
    BandDisplay := SelectedDisplays[I];
    if (BandDisplay.DisplayStart = AStart) and
       (BandDisplay.DisplayEnd = AEnd) then
    begin
      Result := BandDisplay;
      break;
    end;
  end;
end;

procedure TBand.SetAttribute(Value: TBandAttribute);
begin
  FAttribute.Assign(Value);
end;

procedure TBand.SetDisplays(Value: TBandDisplays);
begin
  FDisplays.Assign(Value);
end;

{procedure TBand.SetInUnit(const Value: Integer);
begin
  if (FInUnit <> Value) then
  begin
    FInUnit := Value;
    FDragInUnit := FInUnit;
    if (FInUnit > FOutUnit) then
    begin
      FOutUnit := FInUnit;
      FDragOutUnit := FInUnit;
    end;
//    else FDuration := FOutUnit - FInUnit;
//    if Group <> nil then Group.CalcBandPoint;

    Changed(False);
  end;
end;

procedure TBand.SetOutUnit(const Value: Integer);
begin
  if (FOutUnit <> Value) then
  begin
    FOutUnit := Value;
    FDragOutUnit := FOutUnit;
    if (FOutUnit < FInUnit) then
    begin
      FInUnit := FOutUnit;
      FDragInUnit := FOutUnit;
    end;
//    else FDuration := FOutUnit - FInUnit;
//    if Group <> nil then Group.CalcBandPoint;

    Changed(False);
  end;
end;

procedure TBand.SetDuration(const Value: Integer);
begin
  if FDuration <> Value then
  begin
    FDuration := Value;

    Changed(False);
  end;
end; }

procedure TBand.SetSelected(const Value: Boolean);
begin
  if FSelected <> Value then
  begin
    FSelected := Value;
    Changed(False);
  end;

  with Planner do
  begin
    if FSelected and (SelectedBandList.IndexOf(Self) < 0) then
      SelectedBandList.Add(Self)
    else if not FSelected and (SelectedBandList.IndexOf(Self) >= 0) then
      SelectedBandList.Remove(Self);

    SelectedBandList.Sort(@SelectedBandListSortProc);
  end;
end;

procedure TBand.SetSelectedDisplays(Value: TBandDisplays);
begin
  FSelectedDisplays.Assign(Value);
end;

procedure TBand.SetDragDisplays(Value: TBandDisplays);
begin
  FDragDisplays.Assign(Value);
end;

function TBand.GetPlanner: TWMPlanner;
begin
  if Assigned(Collection) and (Collection is TBands) then
    Result := TBands(Collection).Planner
  else
    Result := nil;
end;

function TBand.GetGroup: TGroup;
begin
  if Assigned(Collection) and (Collection is TBands) then
    Result := TBands(Collection).Group
  else
    Result := nil;
end;

procedure TBand.SetIndex(Value: Integer);
begin
  inherited SetIndex(Value);
end;

{ TBands }

constructor TBands.Create(APlanner: TWMPlanner; AGroup: TGroup; ABandClass: TBandClass);
begin
  inherited Create(ABandClass);
  FPlanner := APlanner;
  FGroup := AGroup;
end;

destructor TBands.Destroy;
begin
  inherited Destroy;
end;

function TBands.Add: TBand;
begin
  Result := TBand(inherited Add);
  Result.DragSourceGroup := Group;
  Result.DragTargetGroup := Group;
  if Group <> nil then
  begin
    Result.DragTargetIndex  := Group.Index;

//    Group.CalcBandPoint;
  end
  else Result.DragTargetIndex  := -1;
end;

function TBands.Add(AAttribute: TBandAttribute): TBand;
begin
  Result := TBand(inherited Add);
  Result.DragSourceGroup := Group;
  Result.DragTargetGroup := Group;
  if Group <> nil then
  begin
    Result.DragTargetIndex  := Group.Index;

//    Group.CalcBandPoint;
  end
  else Result.DragTargetIndex  := -1;

  Result.Attribute.Assign(AAttribute);
end;

procedure TBands.Delete(Index: Integer);
begin
  with Planner do
    if SelectedBandList.IndexOf(Items[Index]) >= 0 then
      SelectedBandList.Remove(Items[Index]);

  inherited Delete(Index);

//  if Group <> nil then Group.CalcBandPoint;
end;

function TBands.GetBand(Index: Integer): TBand;
begin
  Result := TBand(inherited Items[Index]);
end;

procedure TBands.SetBand(Index: Integer; Value: TBand);
begin
  Items[Index].Assign(Value);
end;

function TBands.GetOwner: TPersistent;
begin
  Result := FGroup;
end;

procedure TBands.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if Item <> nil then
  if Group <> nil then
  begin
    with Group do
    begin
      if Planner.DragSelecting then Planner.DrawDragSelectRect;
      Group.Repaint;
      if Planner.DragSelecting then Planner.DrawDragSelectRect;
    end;
  end;
end;

{ TBandDisplay }

constructor TBandDisplay.Create(ACollection: TCollection);
begin
  inherited Create(ACollection);

  FDisplayStart := MinDateTime;
  FDisplayEnd   := MinDateTime;
  FDisplayRect  := Rect(0, 0, 0, 0);
end;

destructor TBandDisplay.Destroy;
begin
  inherited Destroy;
end;

procedure TBandDisplay.Assign(Source: TPersistent);
var
  BandDisplay: TBandDisplay;
  I: Integer;
begin
  if Source is TBandDisplay then
  begin
    if Assigned(Collection) then Collection.BeginUpdate;
    try
      BandDisplay := TBandDisplay(Source);

      FDisplayStart := BandDisplay.DisplayStart;
      FDisplayEnd   := BandDisplay.DisplayEnd;
      FDisplayRect  := BandDisplay.DisplayRect;
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

procedure TBandDisplay.Update;
begin
  if Band <> nil then
    DisplayRect := Band.GetDisplayRectFromTime(DisplayStart, DisplayEnd);
end;

procedure TBandDisplay.SetDisplayStart(const Value: TDateTime);
begin
  if (FDisplayStart <> Value) then
  begin
    FDisplayStart := Value;
    Changed(False);
  end;
end;

procedure TBandDisplay.SetDisplayEnd(const Value: TDateTime);
begin
  if (FDisplayEnd <> Value) then
  begin
    FDisplayEnd := Value;
    Changed(False);
  end;
end;

procedure TBandDisplay.SetDisplayRect(const Value: TRect);
begin
  if (FDisplayRect.Left <> Value.Left) or
     (FDisplayRect.Top <> Value.Top) or
     (FDisplayRect.Right <> Value.Right) or
     (FDisplayRect.Bottom <> Value.Bottom) then
  begin
    FDisplayRect := Value;
    Changed(False);
  end;
end;

function TBandDisplay.GetBand: TBand;
begin
  if Assigned(Collection) and (Collection is TBandDisplays) then
    Result := TBandDisplays(Collection).Band
  else
    Result := nil;
end;

procedure TBandDisplay.SetIndex(Value: Integer);
begin
  inherited SetIndex(Value);
end;

{ TBandDisplays }

constructor TBandDisplays.Create(ABand: TBand; ABandDisplayClass: TBandDisplayClass);
begin
  inherited Create(ABandDisplayClass);
  FBand := ABand;

//  FSortedBandDisplayList := TList.Create;
end;

destructor TBandDisplays.Destroy;
begin
//  FSortedBandDisplayList.Clear;
//  FreeAndNil(FSortedBandDisplayList);

  inherited Destroy;
end;

function TBandDisplays.Add: TBandDisplay;
begin
  Result := TBandDisplay(inherited Add);
end;

function TBandDisplays.Add(AStart, AEnd: TDateTime): TBandDisplay;
begin
  Result := TBandDisplay(inherited Add);
  Result.DisplayStart := AStart;
  Result.DisplayEnd   := AEnd;
  if Band <> nil then
    Result.DisplayRect := Band.GetDisplayRectFromTime(AStart, AEnd)
  else
    Result.DisplayRect := Rect(0, 0, 0, 0);
end;

procedure TBandDisplays.Delete(Index: Integer);
begin
  inherited Delete(Index);
end;

function TBandDisplays.GetBandDisplay(Index: Integer): TBandDisplay;
begin
  Result := TBandDisplay(inherited Items[Index]);
end;

procedure TBandDisplays.SetBandDisplay(Index: Integer; Value: TBandDisplay);
begin
  Items[Index].Assign(Value);
end;

function TBandDisplays.GetOwner: TPersistent;
begin
  Result := FBand;
end;

procedure TBandDisplays.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
  if Item <> nil then
  if Band <> nil then
  begin
    with Band do
    begin
//      if FSortedBandDisplayList.IndexOf(Item) >= 0 then
//        FSortedBandDisplayList.Remove(Item);
    end;
  end;
end;

{ THorzScrollThread }

constructor THorzScrollThread.Create(AOwner: TWMPlanner; AScrollTerm: Integer);
begin
  FPlanner := AOwner;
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
//      Application.ProcessMessages;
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
  I, J, U, MoveUnits, TrimUnits: Integer;
  DragBand, TrimBand: TBand;
  LXPos, RXPos: Integer;
begin
  if Planner = nil then exit;

  with Planner do
  begin
    if not (DragSelecting) and
       not (DragBanding) and
       not (TrimBanding) then exit;

    LXPos := 1;// + 5;
    RXPos := Planner.ClientWidth - GetSystemMetrics(SM_CXVSCROLL) - 1;// - 5;

    GetCursorPos(P);
    P := Planner.ScreenToClient(P);

    if (P.Y < 0) or (P.Y > ClientHeight) then exit;
    if (P.X >= LXPos) and (P.X < RXPos) then exit;

    with GroupPanel do
    begin
      if (FHorzScrollMin = 0) and (FHorzScrollMax = 0) then exit;

      SI.cbSize := sizeof(SI);
      SI.fMask := SIF_ALL;
      GetScrollInfo(Handle, SB_HORZ, SI);

      NewPos := FHorzScrollPos;
      if (P.X < LXPos) then
      begin
        ScrollUnit := Abs(LXPos - P.X) * TimeZoneProperty.DelimiterIntervalWidth;
        Dec(NewPos, ScrollUnit);
      end
      else if (P.X >= RXPos) then
      begin
        ScrollUnit := Abs(RXPos - P.X) * TimeZoneProperty.DelimiterIntervalWidth;
        Inc(NewPos, ScrollUnit);
      end;

      if NewPos < FHorzScrollMin then NewPos := FHorzScrollMin;
      if NewPos > FHorzScrollMax - SI.nPage + 1 then NewPos := FHorzScrollMax - SI.nPage + 1;

      if FHorzScrollPos = NewPos then exit;

      SubScrollLen := NewPos - FHorzScrollPos;
//      FHorzScrollPos := NewPos;

//    if not FRailInnered then
//      DrawRailPrev;
      SetScrollPos(Handle, SB_HORZ, NewPos, True);
    end;

    if DragSelecting then
    begin
      DrawDragSelectRect;
      Dec(FDragSelectRect.Left, SubScrollLen);
      DragBandSelect(FDragSelectMode);
    end;

    if TrimBanding then
    begin
      if TimeZoneProperty.Snap then DrawDragLinePrev;
      Dec(FDragSourcePoint.X, SubScrollLen);
      Dec(FDragXPos, SubScrollLen);
    end;

    if DragBanding then
    begin
      Dec(FDragSourcePoint.X, SubScrollLen);
      Dec(FDragXPos, SubScrollLen);
//      Dec(FDragHotSpotX, NewPos - FHorzScrollPos);
//      Dec(FDragXPos, NewPos - FHorzScrollPos);
      // 스크롤 시 드래깅 중이면 드래깅 프레임 수 조정
//      GetCursorPos(P);
//      P := ScreenToClient(P);
      U := GetUnitNumberFromXPos(P.X);
      MoveUnits := U - GetUnitNumberFromXPos(FDragSourcePoint.X);

      for I := 0 to DragBands.Count - 1 do
      begin
        DragBand := DragBands[I];
        for J := 0 to DragBand.DragDisplays.Count - 1 do
        begin
          with DragBand.DragDisplays[J] do
          begin
            DisplayStart := GetDateTimeFromUnitNumber(GetUnitNumberFromDateTime(DragBand.SelectedDisplays[J].DisplayStart) + MoveUnits);
            DisplayEnd   := GetDateTimeFromUnitNumber(GetUnitNumberFromDateTime(DragBand.SelectedDisplays[J].DisplayEnd) + MoveUnits);

{            if DisplayStart < DragBand.SelectedDisplays[J].DisplayStart then
            begin
              DisplayStart := DragBand.SelectedDisplays[J].DisplayStart;
              DisplayEnd   := DragBand.SelectedDisplays[J].DisplayEnd;
            end; }
          end;
        end;
//        DragBand.DragDisplayUpdates;
//        DragBand.SelectedDisplayUpdates;
      end;

      FDragSaveHotSpotX := 0;
      if FDragImage <> nil then FDragImage.HideDragImage;
      FDragScrolled := True;
    end;

    FHorzScrollPos := NewPos;

      for I := 0 to DragBands.Count - 1 do
      begin
        DragBands[I].DragDisplayUpdates;
        DragBands[I].SelectedDisplayUpdates;
      end;

    for I := 0 to GroupCount - 1 do
      Groups[I].Repaint;
//    TimeLine.TimecodeBar.Repaint;
    TimeZone.Repaint;
//    TimeLine.Repaint;

    if DragSelecting then
    begin
      DrawDragSelectRect;
    end;

    if TrimBanding then
    begin
      DrawTrimBandRect;
//      TimeLine.FTrimScrolled := False;
    end;
  end;
end;

end.
