{
    TWMPlanner - planner timeline management
    Copyright (C) 2013  Gemini soft Co., LTD.

    This library is license software;

    Web:   http://www.gemini-sofot.co.kr
    Email: mission7s@naver.com
}

unit WMPlanner;

interface

uses
  Controls, Math, Classes, Windows, Messages, SysUtils, Dialogs, Graphics,
  Forms, WMUtils;

const
  MINUTE_PER_DAY = 60 * 24;

type
  TGradientOrientation = (grHorizontal, grVertical);
  TDisplayType = (dtYear, dtMonth, dtDay, dtHour, dtMinute);
  TTrimBandType = (tbHead, tbTail);

  THitTest = (htBlank, htGroup, //htHorzScroll, htVertScroll,
              htBandHead, htBandTail,
              htTimeZone,
              htToLeft, htToRight, htToTop, htToBottom, htNowhere);

  THitTests = set of THitTest;

  TBandType = (btMain, btCycle);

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

  TTimeZone = class;

  TGroupPanel = class;
  TGroup = class;

  TBand = class;
  TBands = class;

  TWMPlanner = class;

  TWMPlanner = class(TCustomControl)
  private
    { Private declarations }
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

    FNowhereRect: TRect;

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
    function GetUnitCountStartToEnd(AStart, AEnd: TDateTime): Integer;

    function GetHitTestInfoAt(X, Y: Integer): THitTests;

    function GetGroupHeight: Integer;
    function AddGroup: TGroup;
    procedure DeleteGroup(AIndex: Integer);
    procedure IndexingGroup;
    procedure CreateGroup(ACount: Integer);

    function GetBandAt(X, Y: Integer): TBand;
    function BandInRect(ABand: TBand; ARect: TRect): Boolean;
    procedure BandSeletedAll(Value: Boolean);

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

    property DragSelecting: Boolean read FDragSelecting;
    property DragSelectRect: TRect read FDragSelectRect write SetDragSelectRect;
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

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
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
  protected
    { Protected declarations }
//    procedure CreateParams(var Params: TCreateParams); override;
    procedure DrawBand(ACanvas: TCanvas; ABand: TBand); overload;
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
    FBandType: TBandType;
    FBandAttribute: TBandAttribute;
    FParentBand: TBand;

    FDisplayStart: TDateTime;
    FDisplayEnd: TDateTime;

    FInUnit: Integer;
    FOutUnit: Integer;
    FDuration: Integer;

    FSelected: Boolean;

    FSelectPossible: Boolean;
    FDragSelect: Boolean;

    FDragSourceGroup: TGroup;
    FDragTargetGroup: TGroup;
    FDragTargetIndex: Integer;

    FDragInUnit: Integer;
    FDragOutUnit: Integer;

    function GetBandAttribute: TBandAttribute;
    function GetDisplayRect: TRect;

    function GetRectFromTime(AStart, AEnd: TDateTime): TRect;

    function GetDragRect: TRect;

    procedure SetBandAttribute(const Value: TBandAttribute);
    procedure SetDisplayStart(const Value: TDateTime);
    procedure SetDisplayEnd(const Value: TDateTime);

    procedure SetInUnit(const Value: Integer);
    procedure SetOutUnit(const Value: Integer);
    procedure SetDuration(const Value: Integer);

    procedure SetSelected(const Value: Boolean);
  protected
    function GetPlanner: TWMPlanner;
    function GetGroup: TGroup;
    procedure SetIndex(Value: Integer); override;

    property DragSourceGroup: TGroup read FDragSourceGroup write FDragSourceGroup;
    property DragTargetGroup: TGroup read FDragTargetGroup write FDragTargetGroup;
    property DragTargetIndex: Integer read FDragTargetIndex write FDragTargetIndex;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;

    function GetFirstCycleTime(var AStart, AEnd: TDateTime): Integer;
    function GetNextCycleTime(var ACycleStart, ACycleEnd: TDateTime; AStart, AEnd: TDateTime; ACount: Integer = 1): Integer;

    property Planner: TWMPlanner read GetPlanner;
    property Group: TGroup read GetGroup;

    property BandAttribute: TBandAttribute read GetBandAttribute write SetBandAttribute;

    property DisplayStart: TDateTime read FDisplayStart write SetDisplayStart;
    property DisplayEnd: TDateTime read FDisplayEnd write SetDisplayEnd;

    property InUnit: Integer read FInUnit write SetInUnit;
    property OutUnit: Integer read FOutUnit write SetOutUnit;
    property Duration: Integer read FDuration write SetDuration;

    property Selected: Boolean read FSelected write SetSelected;

    property DragInUnit: Integer read FDragInUnit;
    property DragOutUnit: Integer read FDragOutUnit;

    property DisplayRect: TRect read GetDisplayRect;
    property DragRect: TRect read GetDragRect;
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
    function Add: TBand; overload;
    function Add(ABandAttribute: TBandAttribute): TBand; overload;
//    function Add(AMediaProperty: TMediaProperty; ABandType: TBandType): TBand; overload;
    procedure Delete(Index: Integer);

    property Planner: TWMPlanner read FPlanner;
    property Group: TGroup read FGroup;
    property Items[Index: Integer]: TBand read GetBand write SetBand; Default;
  end;

implementation

uses DateUtils, Types;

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

//  Screen.Cursors[crBandHead] := LoadCursor(HInstance, 'BandHEAD_CURSOR');
//  Screen.Cursors[crBandTail] := LoadCursor(HInstance, 'BandTAIL_CURSOR');

  FHorzScrollWidth  := GetSystemMetrics(SM_CXHSCROLL);
  FHorzScrollHeight := GetSystemMetrics(SM_CYHSCROLL);
  FVertScrollWidth  := GetSystemMetrics(SM_CXVSCROLL);
  FVertScrollHeight := GetSystemMetrics(SM_CYVSCROLL);

  FUnitNumber := 0;

  FTimeZoneProperty := TTimeZoneProperty.Create(Self);
  FGroupProperty := TGroupProperty.Create(Self);
  FBandProperty := TBandProperty.Create(Self);

  FTimeZone := TTimeZone.Create(Self);

  FGroupPanel := TGroupPanel.Create(Self);

  FGroupList := TList.Create;
  FGroupCount := 1;
  CreateGroup(FGroupCount);

  FSelectedBands := TBands.Create(Self, nil, TBand);

  FSelectedBandList := TList.Create;

  FActivated := False;
  FInActivated := False;
  FClickActivated := False;

  FClicked := False;
end;

destructor TWMPlanner.Destroy;
var
  I: Integer;
  G: TGroup;
begin
  FSelectedBands.Clear;
  FSelectedBands.Free;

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
    SetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC, Longint(FNewAppProc));
  end;

  FTimeZoneProperty.Font.Assign(Font);
end;

procedure TWMPlanner.DestroyWindowHandle;
begin
  if not(csDesigning in ComponentState) then
  begin
    SetWindowLong(GetParentForm(Self).Handle, GWL_WNDPROC, Longint(FOldAppProc));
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
    Result := Trunc((X {- CompositionBarProperty.Width} + HorzScrollPos - 1) / (DelimiterIntervalWidth / DisplaySmallUnit));
    if (Result < 0) then Result := 0;
  end;
end;

function TWMPlanner.GetXPosFromUnitNumber(U: Integer): Integer;
begin
  with TimeZoneProperty do
  begin
    Result := Trunc(U * (DelimiterIntervalWidth / DisplaySmallUnit)){ + CompositionBarProperty.Width} - HorzScrollPos + 1;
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
  I, J, K: Integer;
  P, C: TPoint;
  CompRect, ScrollRect, HeadRect, TailRect: TRect;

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

      HeadRect := Band.DisplayRect;
      HeadRect.Right := HeadRect.Left + 5;
      HeadRect.Left  := HeadRect.Left - 5;
      if HeadRect.Right > Band.DisplayRect.Right then
        HeadRect.Right := Band.DisplayRect.Right;

      TailRect := Band.DisplayRect;
      TailRect.Left := TailRect.Right - 5;
      TailRect.Right := TailRect.Right + 5;
      if TailRect.Left < Band.DisplayRect.Left then
        TailRect.Left := Band.DisplayRect.Left;

      for K := 0 to Groups[I].Bands.Count - 1 do
      begin
        if Band = Groups[I].Bands[K] then Continue;

        if BandInRect(Groups[I].Bands[K], HeadRect) then
          HeadRect.Left := Groups[I].Bands[K].DisplayRect.Right;

        if BandInRect(Groups[I].Bands[K], TailRect) then
          TailRect.Right := Groups[I].Bands[K].DisplayRect.Left;
      end;

      if PtInRect(HeadRect, P) then Include(Result, htBandHead);
      if PtInRect(TailRect, P) then Include(Result, htBandTail);
    end;
  end;

  if (P.X < 0) then Include(Result, htToLeft);
  if (P.X > ClientWidth) then Include(Result, htToRight);
  if (P.Y < 0) then Include(Result, htToTop);
  if (P.Y > ClientHeight) then Include(Result, htToBottom);
//  else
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
    Result := TGroup.Create(FGroupPanel, Count);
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
  I, J: Integer;
  R: TRect;
  Band: TBand;
begin
  Result := nil;

  for I := 0 to GroupList.Count - 1 do
  begin
    for J := 0 to Groups[I].Bands.Count - 1 do
    begin
      Band := Groups[I].Bands[J];
      R := Band.DisplayRect;
      if R.Left = R.Right then R.Right := R.Left + 1;
      if PtInRect(R, Point(X, Y)) then
      begin
        Result := Band;
        exit;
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

  R := ABand.DisplayRect;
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
  Result := GetUnitNumberFromXPos({CompositionBarProperty.Width + }1);
  X := GetXPosFromUnitNumber(Result);
  if X < {CompositionBarProperty.Width + }1 then
    Result := Result + 1;
end;

function TWMPlanner.GetViewMaxUnitNumber: Integer;
var
  X: Integer;
begin
  Result := GetUnitNumberFromXPos({CompositionBarProperty.Width + }TimeZone.Width);
  X := GetXPosFromUnitNumber(Result);
  if X > {CompositionBarProperty.Width + }TimeZone.Width then
    Result := Result - 1;
end;

function TWMPlanner.GetMaxUnitNumber: Integer;
begin
  with TimeZoneProperty do
    if HorzScrollMax = 0 then
      Result := Trunc((TimeZone.ClientWidth - 1) / (DelimiterIntervalWidth / DisplaySmallUnit))
    else Result := Trunc((TimeZone.ClientWidth + (HorzScrollMax - ClientWidth) - 1) / (DelimiterIntervalWidth / DisplaySmallUnit));
end;

function TWMPlanner.GetViewMinDateTime: TDateTime;
var
  U: Integer;
begin
  U := GetUnitNumberFromXPos({CompositionBarProperty.Width + }1);
  Result := GetDateTimeFromUnitNumber(U);
end;

function TWMPlanner.GetViewMaxDateTime: TDateTime;
var
  U: Integer;
begin
  U := GetUnitNumberFromXPos({CompositionBarProperty.Width + }TimeZone.Width);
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

procedure TWMPlanner.WMCreate(var Message: TWMCreate);
begin
  inherited;
end;

procedure TWMPlanner.WMDestroy(var Message: TWMDestroy);
begin
  inherited;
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
  W := 0;//FCompositionBarProperty.Width;
  H := TimeZoneProperty.Height - 1;
  if H > ClientHeight - 1 then H := ClientHeight - 1;
  FTimecodeBar.SetBounds(L, T, W, H); }

  L := 1;//CompositionBarProperty.Width + 1;
  T := 1;
  W := Msg.Width - FVertScrollWidth - 2{- CompositionBarProperty.Width - FVertScrollWidth - 2};
//  H := TimeZoneProperty.Height - 1;//Msg.Height {- FHorzScrollHeight }- 2;
  H := Msg.Height - FHorzScrollHeight - 1;
  if H > ClientHeight - 1 then H := ClientHeight - 1;

  FTimeZone.SetBounds(L, T, W, H);

  L := 1;//CompositionBarProperty.Width + 1;
  T := TimeZoneProperty.Height;
  W := Msg.Width - 2;// - FVertScrollWidth - 2{- CompositionBarProperty.Width - 2 - FVertScrollWidth};
//  H := Msg.Height - FHorzScrollHeight - 1;
  H := Msg.Height - TimeZoneProperty.Height - 1;//FHorzScrollHeight - 2;
  if H < 0 then H := 0;

  FGroupPanel.SetBounds(L, T, W, H);

  FNowhereRect := TimeZone.ClientRect;
  FNowhereRect.Left   := TimeZone.ClientWidth + 1;
  FNowhereRect.Right  := ClientWidth;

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
  FNowhereRect.Left   := FCompositionBarProperty.Width + FTimeZone.ClientWidth + 1;
  FNowhereRect.Right  := ClientWidth; }

{  L := 1;//CompositionBarProperty.Width + 1;
  T := TimeZoneProperty.Height;
  W := Msg.Width {- CompositionBarProperty.Width}{ - 2 - FVertScrollWidth;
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

  VL := FCompositionBarProperty.Width + 1;
  VT := FTimeZoneProperty.Height;
  VW := ClientWidth - FCompositionBarProperty.Width - 2;
  VH := FGroupDefaultHeight;

  AL := FCompositionBarProperty.Width + 1;
  AT := FTimeZoneProperty.Height + FGroupDefaultHeight + 2;
  AW := ClientWidth - FCompositionBarProperty.Width - 2;
  AH := ClientHeight - FTimeZoneProperty.Height - FGroupDefaultHeight - 3;//2;
  if AH < 0 then AH := 0;

  FVideoGroup.SetBounds(VL, VT, VW, VH);
//  FVideoGroup.AdjustComposition;
  FAudioGroup.SetBounds(AL, AT, AW, AH);
//  FAudioGroup.AdjustComposition;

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

  FControlBar.SetBounds(AL, AT + AH, AW, FVertScrollWidth + 1);}



{  FGroupBarVertSplitRect := Rect(0, FVideoGroup.Top + FVideoGroup.Height, FCompositionBarProperty.Width, FAudioGroup.Top);
  FGroupVertSplitRect := Rect(FCompositionBarProperty.Width + 1, FVideoGroup.Top + FVideoGroup.Height, ClientWidth, FAudioGroup.Top);
  FCompHorzSplitRect  := Rect(FCompositionBarProperty.Width - 3, FTimeZoneProperty.Height, FCompositionBarProperty.Width + 1, ClientHeight - FHorzScrollHeight);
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
{  with Message, DragRec^ do
    case DragMessage of
      dmDragMove: with ScreenToClient(Pos) do DoDragOver(Source, X, Y, Message.Result <> 0);
      dmDragEnter:
        begin
  FDragBanding := True;
  if ((Source as TDragControlObject).Control <> Self) and (FDragImage = nil) then
  begin
          with ScreenToClient(Pos) do
    DoDragEnter(Source, X, Y);
  end;


          FDragObject := TDragObject(Source);
        end;
      dmDragCancel:
        begin
          with ScreenToClient(Pos) do DoDragCancel(Target, X, Y);
          if FDragObject <> nil then FDragObject := nil;
        end;
      dmDragLeave:
        begin
  FDragBanding := False;
            DrawDragLinePrev;
            if FDragImage <> nil then FDragImage.HideDragImage;
  if ((Source as TDragControlObject).Control <> Self) and (FDragImage <> nil) then
  begin
          with ScreenToClient(Pos) do
            DoDragLeave(Source, X, Y);
  end;
          if FDragObject <> nil then FDragObject := nil;
        end;
      dmDragDrop:
        begin
          with ScreenToClient(Pos) do DoDragDrop(Target, X, Y);
          if FDragObject <> nil then FDragObject := nil;
        end;
    end }
end;

procedure TWMPlanner.CMExit(var Message: TCMExit);
begin
  inherited;
{  with TimecodeBar do
    if FTimecodeEdit <> nil then
    begin
      FTimecodeEdit.Hide;
    end; }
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
  R.Left := {CompositionBarProperty.Width + }TimeZone.Width + 1;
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
  NewSelectedBand: TBand;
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
          end;
          NewSelectedBand.Group.SelectedBand := NewSelectedBand;
        end;

        FDragBandPassible := True;
        FDragSelectPossible := False;
//        BeginDrag(False);
      end
      else
      begin
        if not (ssShift in Shift) then
        begin
        BandSeletedAll(False);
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

  GetParentForm(Self).Caption := HitTestStr;
  exit;
  if FClicked and MouseMoved{(ssLeft in Shift)} then
  begin
{    if FTrimBandPassible then DoStartTrimBand(X, Y)
    else if FTrimBanding then DoTrimBandOver(X, Y)
    else} if FDragSelectPossible then
    begin
{      if DragSelecting then
      begin
        DrawDragSelectRect;
        DragSelectRect := Rect(DragSelectRect.Left, DragSelectRect.Top, X, Y);
      end
      else }
      begin
        FDragSelecting := True;
        DragSelectRect := Rect(X, Y, X, Y);
        Screen.Cursor := crCross;
        if FDragSelectMode then
        begin
          BandSeletedAll(False);
        end;
//        DragSelectePossibleAll(False);
      end;

//      DrawDragSelectRect;

//      DragBandSelect(FDragSelectMode);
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
{      SplitPos := GetXPosFromFrameNumber(FrameNumber);

    GetCursorPos(P);
    P := FAudioGroup.ScreenToClient(P);
    if InRange(P.X, 1, FAudioGroup.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then
      Screen.Cursor := crHSplit
    else Screen.Cursor := crDefault;  }
{    if (htBandHead in HitTests) then
      Screen.Cursor := crBandHead
    else if (htBandTail in HitTests)  then
      Screen.Cursor := crBandTail
    else Screen.Cursor := crDefault; }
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
{  FMousePoint := Point(X, Y);
  if Button = mbLeft then
  begin
    FClicked := False;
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
      FCompVertSplitBar.GroupBar.Repaint;
      ViewAreaRepaint;
//      FCompVertSplitBar.Composition.Height := FNewCompHeight;
//      VideoGroupBar.AdjustComposition;
//      VideoGroup.AdjustComposition;
    end
    else if FTrimBanding then
    begin
      DoTrimBandDrop(X, Y);
      DoEndTrimBand(X, Y);
    end
    else if FTrimTransitioning then
    begin
      DoTrimTransitionDrop(X, Y);
      DoEndTrimTransition(X, Y);
    end
    else //if SelectedBand = nil then
    begin
      CheckingBandGap(X, Y);
    end;

//    if Assigned(FHorzScrollThread) and not (FHorzScrollThread.Suspended) then FHorzScrollThread.Suspend;
  end
  else if Button = mbRight then
  begin
    HitTests := GetHitTestInfoAt(X, Y);
    if (htVideoBlank in HitTests) or
       (htVideoComp in HitTests) or
       (htAudioBlank in HitTests) or
       (htAudioComp in HitTests) then
    begin
      FDragBandPassible := False;
      if (htBandHead in HitTests) or (htBandTail in HitTests) then
      begin
        FTrimBandPassible := True;
        if (htBandHead in HitTests) then
          FTrimBandType := ttHead
        else
          FTrimBandType := ttTail;
//          exit;
      end
      else if (htTransitionHead in HitTests) or (htTransitionTail in HitTests) then
      begin
        FTrimTransitionPassible := True;
      end
      else
      begin
//          FDragBandPassible := True;
        FTrimBandPassible := False;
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
            BandSeletedAll(False);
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

{        ClearBandGap;
        FDragSelectPossible := False;
        FDragBandPassible := False;
        exit;
      end;

      // Band select checking
      NewSelectedBand := GetBandAt(X, Y);
      if NewSelectedBand <> nil then
      begin
        if (NewSelectedBand.Composition.CompositionBar <> nil) and NewSelectedBand.Composition.CompositionBar.BandLock then
        begin
          BandSeletedAll(False);
          TransitionSeletedAll(False);
          FDragSelectPossible := True;
          exit;
        end;
        if not (ssShift in Shift) then
        begin
          if not NewSelectedBand.Selected then
          begin
            BandSeletedAll(False);
            TransitionSeletedAll(False);
          end;
          NewSelectedBand.Composition.SelectedBand := NewSelectedBand;
        end
        else
        begin
          if NewSelectedBand.Selected then
          begin
            NewSelectedBand.Selected := False;
          end
          else NewSelectedBand.Composition.SelectedBand := NewSelectedBand;
        end;

        ClearBandGap;
        FDragBandPassible := True;
        FDragSelectPossible := False;
  //        BeginDrag(False);
      end
      else
      begin
        BandSeletedAll(False);
        TransitionSeletedAll(False);
        FDragSelectPossible := True;
        CheckingBandGap(X, Y);
      end;
    end;
  end;
  Screen.Cursor := crDefault;  }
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
    if Cycle and Assigned(Band) then Band.Changed(False);
  end;
end;

procedure TBandAttribute.SetCycleWeeks(Value: TCycleWeeks);
begin
  if FCycleWeeks <> Value then
  begin
    FCycleWeeks := Value;
    if Cycle and Assigned(Band) then Band.Changed(False);
  end;
end;

procedure TBandAttribute.SetCycleExpireDate(Value: TDateTime);
begin
  if FCycleExpireDate <> Value then
  begin
    FCycleExpireDate := Value;
    if Cycle and Assigned(Band) then Band.Changed(False);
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
      dtDay: Result := FormatDateTime('YYYY' + DateSeparator + 'MM', IncDay(FTimeZoneProperty.DisplayStart, AUnit));
      dtHour: Result := FormatDateTime(ShortDateFormat, IncHour(FTimeZoneProperty.DisplayStart, AUnit));
      dtMinute: Result := FormatDateTime(ShortDateFormat, IncMinute(FTimeZoneProperty.DisplayStart, AUnit));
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
  //    I := TimeLine.GetFrameNumberFromXPos(TimeLine.CompositionBarProperty.Width + 1);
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
    T := Group.Top + Group.Height;// - 1;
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

procedure TGroupPanel.WMHScroll(var Message: TWMHScroll);
var
//  Key: TDBCtrlGridKey;
  SI: TScrollInfo;
  ScrollUnit: Integer;
  NewPos: Longint;
  P: TPoint;
  HotSpotX: Integer;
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

    Self.Repaint;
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
  Result := BoundsRect;
  Result.Top    := Planner.TimeZoneProperty.Height;
  Result.Bottom := Result.Bottom + Planner.TimeZoneProperty.Height;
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

procedure TGroup.DrawBand(ACanvas: TCanvas; ABand: TBand);
var
  R, T: TRect;
  I, Len: Integer;
  Flags: Longint;
  TimeString: String;
begin
  if ABand = nil then exit;
  if ABand.DisplayStart >= ABand.DisplayEnd then exit;

{  InUnit  := ABand.InUnit;
  OutUnit := ABand.OutUnit }

  R := ClientRect;//Rect(0, 0, ClientWidth, ClientHeight);
  InflateRect(R, -1, -1);
  R.Left  := Planner.GetXPosFromDateTime(ABand.DisplayStart){ - Planner.CompositionBarProperty.Width} - 1;
  R.Right := Planner.GetXPosFromDateTime(ABand.DisplayEnd){ - Planner.CompositionBarProperty.Width} - 1;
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
  InflateRect(T, -1, -1);
//  ACanvas.TextRect(T, T.Left + 1, T.Top + 1, String(ABand.BandAttribute.Caption));

  Flags := DT_SINGLELINE or DT_END_ELLIPSIS or DT_NOCLIP or DT_VCENTER or DT_LEFT;
  DrawText(ACanvas.Handle, PChar(ABand.BandAttribute.Caption), Length(ABand.BandAttribute.Caption), T, Flags);

  ACanvas.Font.Assign(Planner.BandProperty.Font);
  T.Top := T.Bottom + 2;
  T.Bottom := R.Bottom;

  case Planner.TimeZoneProperty.DisplayType of
    dtYear: TimeString := Format('%s~%s', [FormatDateTime('YYYY', ABand.DisplayStart), FormatDateTime('YYYY', ABand.DisplayEnd)]);
    dtMonth: TimeString := Format('%s~%s', [FormatDateTime('MM', ABand.DisplayStart), FormatDateTime('MM', ABand.DisplayEnd)]);
    dtDay: TimeString := Format('%s~%s', [FormatDateTime('DD', ABand.DisplayStart), FormatDateTime('DD', ABand.DisplayEnd)]);
    dtHour: TimeString := Format('%s~%s', [FormatDateTime('hh', ABand.DisplayStart), FormatDateTime('hh', ABand.DisplayEnd)]);
    dtMinute: TimeString := Format('%s~%s', [FormatDateTime('hh:mm', ABand.DisplayStart), FormatDateTime('hh:mm', ABand.DisplayEnd)]);
    else TimeString := '';
  end;

  TimeString := TimeString + #13#10 +
                SampleTimeToTimeCode(SecondsBetween(ABand.DisplayStart, ABand.DisplayEnd)) + #13#10 +
                String(ABand.BandAttribute.Title);

  Flags := DT_WORDBREAK or DT_WORD_ELLIPSIS or DT_END_ELLIPSIS or DT_EDITCONTROL or DT_LEFT;
  DrawText(ACanvas.Handle, PChar(TimeString), Length(TimeString), T, Flags);


//  ACanvas.TextOut(R.Left + 2, R.Top + 30, IntToStr(ABand.InUnit));
//  ACanvas.TextOut(R.Left + 2, R.Top + 50, IntToStr(ABand.OutUnit));
end;

procedure TGroup.DrawBand(ACanvas: TCanvas; ABand: TBand; AInUnit, AOutUnit: Integer);
var
  R, T: TRect;
  I: Integer;
  InUnit, OutUnit: Integer;
begin
  if ABand = nil then exit;
  if ABand.InUnit >= ABand.OutUnit then exit;

{  InUnit  := ABand.InUnit;
  OutUnit := ABand.OutUnit }

  R := ClientRect;//Rect(0, 0, ClientWidth, ClientHeight);
  InflateRect(R, -1, -1);
  R.Left  := Planner.GetXPosFromUnitNumber(AInUnit){ - Planner.CompositionBarProperty.Width} - 1;
  R.Right := Planner.GetXPosFromUnitNumber(AOutUnit){ - Planner.CompositionBarProperty.Width} - 1;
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
  ACanvas.TextRect(T, T.Left + 1, T.Top + 1, String(ABand.BandAttribute.Caption));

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
    for I := 0 to Bands.Count - 1 do
    begin
      Band := Bands[I];
      if InRange(Bands[I].DisplayStart, Planner.ViewMinDateTime, Planner.ViewMaxDateTime) or
         InRange(Bands[I].DisplayEnd, Planner.ViewMinDateTime, Planner.ViewMaxDateTime) then
        DrawBand(Canvas, Bands[I]);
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

{ TBand }

constructor TBand.Create(ACollection: TCollection);
begin
  inherited Create(ACollection);

  FBandType := btMain;
  FBandAttribute := TBandAttribute.Create(Self);
  FParentBand := nil;

  FInUnit := 0;
  FOutUnit := 0;
  FDuration := 0;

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

  FreeAndNil(FBandAttribute);
  inherited Destroy;
end;

procedure TBand.Assign(Source: TPersistent);
var
  Band: TBand;
begin
  if Source is TBand then
  begin
    if Assigned(Collection) then Collection.BeginUpdate;
    try
      Band := TBand(Source);
      FInUnit   := Band.InUnit;
      FOutUnit  := Band.OutUnit;
      FDuration  := Band.Duration;

      FSelected  := Band.Selected;

      FDragSourceGroup := Band.DragSourceGroup;
      FDragTargetGroup := Band.DragTargetGroup;
      FDragTargetIndex := Band.DragTargetIndex;

      FDragInUnit  := Band.DragInUnit;
      FDragOutUnit := Band.DragOutUnit;

//      if Composition <> nil then Composition.CalcBandPoint;
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

function TBand.GetFirstCycleTime(var AStart, AEnd: TDateTime): Integer;
var
  I: Integer;
  WeekDateTime: TDateTime;
begin
  Result := 0;
  with Planner do
  begin
    case FBandAttribute.CycleType of
      ctYear: Result := YearsBetween(AStart, ViewMinDateTime);
      ctMonth: Result := MonthsBetween(AStart, ViewMinDateTime);
      ctWeek:
        begin
          if (FBandAttribute.CycleWeeks = []) then
          begin
            Result := -1;
            exit;
          end
          else
          begin
            WeekDateTime := ViewMinDateTime;
            while True do
            begin
              I := DayOfTheWeek(WeekDateTime);
              if (TCycleWeek(I) in FBandAttribute.CycleWeeks) then
              begin
                Result := DaysBetween(AStart, WeekDateTime);
                AStart := IncDay(AStart, Result);
                AEnd   := IncDay(AEnd, Result);
                Result := 0;
                break;
              end
              else WeekDateTime := IncDay(WeekDateTime, 1);
            end;
          end;
//          ShowMessage(DateTimeToStr(WeekDateTime));
  //          if FBandAttribute.CycleWeeks
//            Result := WeeksBetween(AStart, ViewMinDateTime);
        end;
      ctDay: Result := DaysBetween(AStart, ViewMinDateTime);
    end;
//    ShowMessage(DateTimeToStr(AStart));
//    ShowMessage(DateTimeToStr(ViewMinDateTime));
    if AStart > ViewMinDateTime then
      Result := 0;

    case FBandAttribute.CycleType of
      ctYear:
        begin
          AStart := IncYear(AStart, Result);
          AEnd   := IncYear(AEnd, Result);
        end;
      ctMonth:
        begin
          AStart := IncMonth(AStart, Result);
          AEnd   := IncMonth(AEnd, Result);
        end;
      ctWeek:
        begin
          AStart := IncWeek(AStart, Result);
          AEnd   := IncWeek(AEnd, Result);
        end;
      ctDay:
        begin
          AStart := IncDay(AStart, Result);
          AEnd   := IncDay(AEnd, Result);
        end;
    end;

    if AStart >= IncDay(FBandAttribute.CycleExpireDate, 1) then
    begin
      Result := -1;
    end;
  end;
end;

function TBand.GetNextCycleTime(var ACycleStart, ACycleEnd: TDateTime; AStart, AEnd: TDateTime; ACount: Integer = 1): Integer;
begin
  Result := ACount;

  case FBandAttribute.CycleType of
    ctYear: ACycleStart := IncYear(AStart, ACount);
    ctMonth: ACycleStart := IncMonth(AStart, ACount);
    ctWeek,
    ctDay: ACycleStart := IncDay(AStart, ACount);
  end;

  case FBandAttribute.CycleType of
    ctYear: ACycleEnd := IncYear(AEnd, ACount);
    ctMonth: ACycleEnd := IncMonth(AEnd, ACount);
    ctWeek,
    ctDay: ACycleEnd := IncDay(AEnd, ACount);
  end;
end;

function TBand.GetBandAttribute: TBandAttribute;
begin
  Result := FBandAttribute;
end;

function TBand.GetRectFromTime(AStart, AEnd: TDateTime): TRect;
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

    Result.Left  := G.Planner.GetXPosFromDateTime(BandAttribute.StartTime);
    Result.Right := G.Planner.GetXPosFromDateTime(BandAttribute.EndTime);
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

      Result.Left  := G.Planner.GetXPosFromDateTime(BandAttribute.StartTime);
      Result.Right := G.Planner.GetXPosFromDateTime(BandAttribute.EndTime);
    end;
  end;
end;

function TBand.GetDragRect: TRect;
var
  G: TGroup;
  R: TRect;
begin
  G := DragTargetGroup;
  if Group <> nil then
  begin
    Result := G.ClientRect;
    Result.TopLeft := G.ClientToScreen(Result.TopLeft);
    Result.BottomRight := G.ClientToScreen(Result.BottomRight);

    Result.TopLeft := G.Planner.ScreenToClient(Result.TopLeft);
    Result.BottomRight := G.Planner.ScreenToClient(Result.BottomRight);

    R := G.GroupPanel.DisplayRect;
    if Result.Top < R.Top then Result.Top := R.Top - 1;
    if Result.Bottom > R.Bottom + 1 then Result.Bottom := R.Bottom + 1;

    Result.Left  := G.Planner.GetXPosFromUnitNumber(FDragInUnit);
    Result.Right := G.Planner.GetXPosFromUnitNumber(FDragOutUnit);
  end
  else //if DragSourceGroup <> nil then
  begin
    with {DragSourceGroup.}Planner do
    begin
      if (GroupCount <= 0) or (DragTargetIndex < 0) then
      begin
        Result := GroupPanel.BoundsRect;
        exit;
      end;

      G := Groups[GroupCount - 1];
      Result := G.DisplayRect;

      Result.Top    := Result.Top - (DragTargetIndex - GroupCount + 1) * 19 + (DragTargetIndex - GroupCount + 1);
      Result.Bottom := Result.Top + 19;

      R := {DragSourceGroup.}G.GroupPanel.DisplayRect;
      if Result.Top < R.Top then Result.Top := R.Top - 1;
      if Result.Bottom > R.Bottom + 1 then Result.Bottom := R.Bottom + 1;

      Result.Left  := G.Planner.GetXPosFromUnitNumber(FDragInUnit);
      Result.Right := G.Planner.GetXPosFromUnitNumber(FDragOutUnit);
    end;
  end;
end;

procedure TBand.SetBandAttribute(const Value: TBandAttribute);
begin
  FBandAttribute.Assign(Value);
  Changed(False);
end;

procedure TBand.SetDisplayStart(const Value: TDateTime);
begin
  if (FDisplayStart <> Value) then
  begin
    FDisplayStart := Value;
    Changed(False);
  end;
end;

procedure TBand.SetDisplayEnd(const Value: TDateTime);
begin
  if (FDisplayEnd <> Value) then
  begin
    FDisplayEnd := Value;
    Changed(False);
  end;
end;

procedure TBand.SetInUnit(const Value: Integer);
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
end;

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

function TBands.Add(ABandAttribute: TBandAttribute): TBand;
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

  Result.BandAttribute := ABandAttribute;
end;

{function TBands.Add(AMediaProperty: TMediaProperty): TBand;
begin
  Result := TBand(inherited Add);
  Result.DragSourceGroup   := Composition;
  Result.DragTargetGroup   := Composition;
  if Composition <> nil then
  begin
    Result.DragTargetIndex  := Composition.Index;
    if Composition is TVideoComposition then Result.BandType := ttVideo
    else if Composition is TAudioComposition then Result.BandType := ttAudio;

    Composition.CalcBandPoint;
  end
  else Result.DragTargetIndex  := -1;

  Result.MediaProperty := AMediaProperty;
end;

function TBands.Add(AMediaProperty: TMediaProperty; ABandType: TBandType): TBand;
begin
  Result := TBand(inherited Add);
  Result.DragSourceGroup   := Composition;
  Result.DragTargetGroup   := Composition;
  if Composition <> nil then
  begin
    Result.DragTargetIndex  := Composition.Index;
    if Composition is TVideoComposition then Result.BandType := ttVideo
    else if Composition is TAudioComposition then Result.BandType := ttAudio;

    Composition.CalcBandPoint;
  end
  else
  begin
    if ABandType = ttVideo then Result.DragTargetIndex := Planner.VideoCount
    else if ABandType = ttAudio then Result.DragTargetIndex := Planner.AudioCount
    else Result.DragTargetIndex  := -1;
    Result.BandType := ABandType;
  end;

  Result.MediaProperty := AMediaProperty;
end; }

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
//      if Planner.DragSelecting then Planner.DrawDragSelectRect;
      Group.Repaint;
{      if not TimeLine.DragSelecting and (TTrack(Item).TrackType = ttVideo) then
      begin
        TimeLine.FRailPainted := False;
        TimeLine.TimeZone.Repaint;
      end
      else  }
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
//      TimeLine.DrawRailNext;
//      if TimeLine.DragSelecting then TimeLine.DrawDragSelectRect;
    end;
  end;
end;

end.
