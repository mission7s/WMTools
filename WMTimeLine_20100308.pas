{
    TWMTimeLine - draws lines with scale indications
    Copyright (C) 2001  JWB Software

    This library is free software; you can redistribute it and/or
    modify it under the terms of the GNU Lesser General Public
    License as published by the Free Software Foundation; either
    version 2.1 of the License, or (at your option) any later version.

    This library is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
    Lesser General Public License for more details.

    You should have received a copy of the GNU Lesser General Public
    License along with this library; if not, write to the Free Software
    Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA

    Web:   http://people.zeelandnet.nl/famboek/scaleline/
    Email: jwbsoftware@zeelandnet.nl
}

unit WMTimeLine;

interface

uses
  Controls, Math, Classes, Windows, Messages, SysUtils, Dialogs, Graphics, Forms,
  WMUtils;

type
  TGradientOrientation = (grHrizontal, grVertical);

  TTLHeader = class;
  TTLHeaderProperty = class;
  TTLGroup = class;
  TTLVideoGroup = class;
  TTLAudioGroup = class;

  TTLTrack = class;
  TTLTracks = class;
  TTLComposition = class;
  TTLVideoComposition = class;
  TTLAudioComposition = class;

  TTLSplitThread = class;

  TWMTimeLine = class;

  TTLFrameNumberNotifyEvent = procedure(Sender: TObject; FrameNumber: Integer) of object;
  TTLVideoGroupDrawEvent = procedure(Sender: TObject; Panel: TTLVideoComposition;
    Index: Integer) of object;
  TTLAudioGroupDrawEvent = procedure(Sender: TObject; Panel: TTLAudioComposition;
    Index: Integer) of object;
  TTLScrollEvent = procedure(Sender: TObject; Message: TWMHScroll) of object;

  TTLHitTest = (htVideoBlank, htAudioBlank, htVideoComp, htAudioComp, htVideoScroll, htAudioScroll,
                htHorzScroll, htTimeLine, htRail, htSplitLine, htToLeft, htToRight, htNowhere);

  TTLHitTests = set of TTLHitTest;

  TTLViewStyle = (vsCaption, vsThumbnail);

  TWMTimeLine = class(TCustomControl)
  private
    { Private declarations }
    FSideBarWidth: Integer;

    FHeader: TTLHeader;
    FHeaderProperty: TTLHeaderProperty;
    FSplitThread: TTLSplitThread;

    FLineDC: HDC;
    FBrush: TBrush;
    FPrevBrush: HBrush;

    FLineBitmap: TBitmap;
    FLineDraw: Boolean;

    FRailBrush: TBrush;
    FRailPrevBrush: HBrush;

    FSplitDC: HDC;
    FSplitBitmap: TBitmap;

    FRailBitmap: TBitmap;
    FRailRect: TRect;
    FSplitLineRect: TRect;

    FRailDraw: Boolean;

    FRectangle: TRect;
    FRectangleDC: HDC;
    FRectangleBrush: TBrush;
    FRectanglePrevBrush: HBrush;
    FCanRectangle: Boolean;
    FIsRectangle: Boolean;

    FNowhereRect: TRect;

    FDragDC: HDC;
    FDragBrush: TBrush;
    FDragPrevBrush: HBrush;
    FDragBitmap: TBitmap;
    FDragDraw: Boolean;
    FDragObject: TDragObject;


    FSplit: Integer;
    FIsSplit: Boolean;
    FIsActive: Boolean;
    FIsClickActive: Boolean;
    FIsDrawComplete: Boolean;

    FInSplitter: Boolean;

    FFrameNumber: Integer;

    FMarkIn: Integer;
    FMarkOut: Integer;

    FMarkDC: HDC;
    FMarkCanvas: TCanvas;
    FMarkBitmap: TBitmap;
    FMarkBitmap1: TBitmap;
    FMarkBrush: TBrush;
    FMarkPrevBrush: HBrush;

//    FXScrollPos: Integer;
//    FScrollMin: Integer;
//    FScrollMax: Integer;
//    FScrollPage: Integer;

    FVideoGroup: TTLVideoGroup;
    FAudioGroup: TTLAudioGroup;

    FVideoCount: Integer;
    FVideoCompositionList: TList;

    FAudioCount: Integer;
    FAudioCompositionList: TList;

    FErase: Boolean;

//    FSplitter: TTLSplitter;

//    FSplitterThread: TTLSplitterThread;
    FIsDrawRail: Boolean;

    FSelectedTracks: TTLTracks;

    FDragTracks: TTLTracks;
    FDragOrgRect: TRect;


    FDragSourceComp: TTLComposition;
    FDragTargetComp: TTLComposition;
    FDragSourcePoint: TPoint;
    FDragTargetPoint: TPoint;
    FDraggPossible: Boolean;
    FDragHotSpotX: Integer;
    FDragPos: Integer;
    FDragFrames: Integer;
    FDragSaveHotSpotX: Integer;

    FDragImage: TDragImageList;

    FNewAppProc, FOldAppProc: TFarProc;

    FOnFrameNumberChangedEvent: TTLFrameNumberNotifyEvent;
    FOnFrameNumberSelectedEvent: TTLFrameNumberNotifyEvent;
    FOnVideoGroupDrawEvent: TTLVideoGroupDrawEvent;
    FOnAudioGroupDrawEvent: TTLAudioGroupDrawEvent;
    FOnScrollEvent: TTLScrollEvent;
    FOnSizeChangedEvent: TNotifyEvent;

    function GetHeaderProperty: TTLHeaderProperty;
    procedure SetHeaderProperty(const Value: TTLHeaderProperty);
    procedure SetSideBarWidth(const Value: Integer);
    procedure SetFrameNumber(const Value: Integer);
    procedure SetVideoCount(const Value: Integer);
    procedure SetAudioCount(const Value: Integer);
    function GetVideoComposition(Index: Integer): TTLVideoComposition;
    procedure SetVideoComposition(Index: Integer; Value: TTLVideoComposition);
    function GetAudioComposition(Index: Integer): TTLAudioComposition;
    procedure SetAudioComposition(Index: Integer; Value: TTLAudioComposition);

    function GetXScrollPos: Integer;
    function GetXScrollMin: Integer;
    function GetXScrollMax: Integer;

    function GetVVScrollPos: Integer;
    function GetVVScrollMin: Integer;
    function GetVVScrollMax: Integer;

    function GetVAScrollPos: Integer;
    function GetVAScrollMin: Integer;
    function GetVAScrollMax: Integer;

    function GetVideoSubHeight: Integer;
    function GetAudioSubHeight: Integer;

    procedure SetMarkIn(Value: Integer);
    procedure SetMarkOut(Value: Integer);

    procedure SetRectangle(Value: TRect);

    procedure IndexingVideoComp;
    procedure CreateVideoComp(ACount: Integer);

    procedure IndexingAudioComp;
    procedure CreateAudioComp(ACount: Integer);

    procedure UpdateScrollRange;

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;
    procedure CMDrag(var Message: TCMDrag); message CM_DRAG;
    procedure DoDragOver(Source: TDragObject; X, Y: Integer; CanDrop: Boolean);
    procedure DoDragDrop(Source: TObject; X, Y: Integer);

    procedure AllocateLineDC;
    procedure ReleaseLineDC;

    procedure WMCreate(var Message: TWMCreate); message WM_CREATE;
    procedure WMDestroy(var Message: TWMDestroy); message WM_DESTROY;

    procedure GradientFillRect(Orient: TGradientOrientation; Canvas: TCanvas; Rect: TRect;
                StarTColor, EndColor: TColor);
//    function GetAudioDragMinComposition: TTLComposition;
    function GetAudioGapComposition(SrcComposition, DestComposition: TTLComposition): Integer;

    function GetSelectedTracks: TTLTracks;
    procedure SetSelectedTracks(Value: TTLTracks);

  protected
    { Protected declarations }

    procedure Draw;
    procedure Paint; override;

    procedure CreateParams(var Params: TCreateParams); override;
    procedure AdjustClientRect(var Rect: TRect); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CreateWnd; override;
    procedure DestroyWindowHandle; override;
    procedure NewAppWndProc(var Message: TMessage);

    procedure DoEndDrag(Target: TObject; X, Y: Integer); override;
    function GetDragRect: TRect;
    procedure CreateDragImage(ARect: TRect);
    procedure DoStartDrag(var DragObject: TDragObject); override;
    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;

    property VideoCompositionList: TList read FVideoCompositionList;
    property AudioCompositionList: TList read FAudioCompositionList;
  public
    { Public declarations }
    function GetHitTestInfoAt(X, Y: Integer): TTLHitTests;
    function GetCompAt(X, Y: Integer): TTLComposition;
    function MoveDragComp(ATrack: TTLTrack; ACount: Integer): Boolean;
    function GetGapComp(ASrcComp, ADestComp: TTLComposition): Integer;
    function GetDragMinComp(AComp: TTLComposition): TTLComposition;
    function GetDragMaxComp(AComp: TTLComposition): TTLComposition;

    function GetCompByTrack(ATrack: TTLTrack): TTLComposition;

    function GetTrackAt(X, Y: Integer): TTLTrack;
    function TrackInRect(ATrack: TTLTrack; ARect: TRect): Boolean;

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;

    function AddVideoComp: TTLComposition;
    function InsertVideoComp(AIndex: Integer): TTLComposition;
    procedure DeleteVideoComp(AIndex: Integer);

    function AddAudioComp: TTLComposition;
    function InsertAudioComp(AIndex: Integer): TTLComposition;
    procedure DeleteAudioComp(AIndex: Integer);

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure Invalidate; override;

    procedure DrawPrev;
    procedure DrawNext;

    procedure DrawLinePrev;
    procedure DrawLineNext;
    procedure DrawRailPrev;
    procedure DrawRailNExt;
    procedure DrawRailLinePrev;
    procedure DrawRailLineNExt;

    procedure DrawRectangle;

    procedure DrawDragLinePrev;
    procedure DrawDragLineNext;

    procedure DrawMarkPrev;
    procedure DrawMarkNExt;

    function GetFrameNumberFromXPos(X: Integer): Integer;
    function GetXPosFromFrameNumber(F: Integer): Integer;
    procedure ZoomToFit;

    procedure ViewSplitter;

    procedure TrackSeletedAll(Value: Boolean);

    procedure Initialize;

    property FrameNumber: Integer read FFrameNumber write SetFrameNumber;
    property Split: Integer read FSplit write FSplit;
    property IsSplit: Boolean read FIsSplit write FIsSplit default False;
    property XScrollPos: Integer read GetXScrollPos;
    property XScrollMin: Integer read GetXScrollMin;
    property XScrollMax: Integer read GetXScrollMax;

    property VVScrollPos: Integer read GetVVScrollPos;
    property VVScrollMin: Integer read GetVVScrollMin;
    property VVScrollMax: Integer read GetVVScrollMax;

    property VAScrollPos: Integer read GetVAScrollPos;
    property VAScrollMin: Integer read GetVAScrollMin;
    property VAScrollMax: Integer read GetVAScrollMax;

    property MarkIn: Integer read FMarkIn write SetMarkIn;
    property MarkOut: Integer read FMarkOut write SetMarkOut;

    property Header: TTLHeader read FHeader;
    property VideoCompositions[Index: Integer]: TTLVideoComposition read GetVideoComposition write SetVideoComposition; default;
    property AudioCompositions[Index: Integer]: TTLAudioComposition read GetAudioComposition write SetAudioComposition;
    property VideoGroup: TTLVideoGroup read FVideoGroup;
    property AudioGroup: TTLAudioGroup read FAudioGroup;

    property IsRectangle: Boolean read FIsRectangle;
    property Rectangle: TRect read FRectangle write SetRectangle;

    property SelectedTracks: TTLTracks read GetSelectedTracks;// write SetSelectedTracks;
    property DragTracks: TTLTracks read FDragTracks;
  published
    { Published declarations }
    property Align;
    property Anchors;
    property ParentFont;
    property TabStop;
    property OnDragOver;
//    property Color;

    property SideBarWidth: Integer read FSideBarWidth write SetSideBarWidth;
    property HeaderProperty: TTLHeaderProperty read FHeaderProperty write SetHeaderProperty;
    property VideoCount: Integer read FVideoCount write SetVideoCount default 1;
    property AudioCount: Integer read FAudioCount write SetAudioCount default 1;

    property OnFrameNumberChangedEvent: TTLFrameNumberNotifyEvent read FOnFrameNumberChangedEvent write FOnFrameNumberChangedEvent;
    property OnFrameNumberSelectedEvent: TTLFrameNumberNotifyEvent read FOnFrameNumberSelectedEvent write FOnFrameNumberSelectedEvent;
    property OnVideoGroupDrawEvent: TTLVideoGroupDrawEvent read FOnVideoGroupDrawEvent write FOnVideoGroupDrawEvent;
    property OnAudioGroupDrawEvent: TTLAudioGroupDrawEvent read FOnAudioGroupDrawEvent write FOnAudioGroupDrawEvent;
    property OnScrollEvent: TTLScrollEvent read FOnScrollEvent write FOnScrollEvent;
    property OnSizeChangedEvent: TNotifyEvent read FOnSizeChangedEvent write FOnSizeChangedEvent;
  end;

  TTLHeaderProperty = class(TPersistent)
  private
    FTimeLine: TWMTimeLine;

    FHeaderHeight: Integer;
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

    FRailImage: TPicture;

    procedure SetHeaderHeight(Value: Integer);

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

    procedure SetRailImage(Value: TPicture);
  public
    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;

    procedure Assign(Source: TPersistent); override;

    property TimeLine: TWMTimeLine read FTimeLine;
  published
    property HeaderHeight: Integer read FHeaderHeight write SetHeaderHeight;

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
    property RailImage: TPicture read FRailImage write SetRailImage;
  end;

  TTLHeader = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    procedure DrawTime;
    procedure DrawRail;
    procedure Paint; override;

    procedure CreateParams(var Params: TCreateParams); override;
    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;
  public
    { Public declarations }
    property TimeLine: TWMTimeLine read FTimeLine;
  published
    { Published declarations }
  end;

  TTLGroup = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FVScrollPos: Integer;
    FVScrollMin: Integer;
    FVScrollMax: Integer;

    function GetDisplayRect: TRect;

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
    procedure AdjustComposition; virtual;
    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;

    constructor Create(ATimeLine: TWMTimeLine); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
    property VScrollPos: Integer read FVScrollPos;
    property VScrollMin: Integer read FVScrollMin;
    property VScrollMax: Integer read FVScrollMax;
  public
    { Public declarations }
    property DisplayRect: TRect read GetDisplayRect;
  published
    { Published declarations }
  end;

  TTLVideoGroup = class(TTLGroup)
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

  TTLAudioGroup = class(TTLGroup)
  private
    { Private declarations }
    FXScrollPos: Integer;
    FXScrollMin: Integer;
    FXScrollMax: Integer;
    FXScrollSaveMax: Integer;

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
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

  TTrackType = (ttVideo, ttAudio);

  TTLTrack = class(TCollectionItem)
  private
    FTrackType: TTrackType;

    // Unit is frame
    FInPoint: Integer;
    FOutPoint: Integer;
    FDuration: Integer;

    FOrgInPoint: Integer;
    FOrgOutPoint: Integer;
    FOrgDuration: Integer;

    FFileName: String;
    FSelected: Boolean;

    FDragSourceComp: TTLComposition;
    FDragTargetComp: TTLComposition;
    FDragTargetIndex: Integer;

    FDragInPoint: Integer;
    FDragOutPoint: Integer;

    function GetDisplayRect: TRect;
    function GetDragRect: TRect;

    procedure SetInPoint(const Value: Integer);
    procedure SetOutPoint(const Value: Integer);
    procedure SetDuration(const Value: Integer);

    procedure SetFileName(const Value: String);
    procedure SetSelected(const Value: Boolean);
  protected
    function GetComposition: TTLComposition;
    procedure SetIndex(Value: Integer); override;

    property DragSourceComp: TTLComposition read FDragSourceComp write FDragSourceComp;
    property DragTargetComp: TTLComposition read FDragTargetComp write FDragTargetComp;
    property DragTargetIndex: Integer read FDragTargetIndex write FDragTargetIndex;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;

    property Composition: TTLComposition read GetComposition;
    property TrackType: TTrackType read FTrackType write FTrackType;

    property InPoint: Integer read FInPoint write SetInPoint;
    property OutPoint: Integer read FOutPoint write SetOutPoint;
    property Duration: Integer read FDuration write SetDuration;

    property OrgInPoint: Integer read FOrgInPoint write FOrgInPoint;
    property OrgOutPoint: Integer read FOrgOutPoint write FOrgOutPoint;
    property OrgDuration: Integer read FOrgDuration write FOrgDuration;

    property FileName: String read FFileName write SetFileName;
    property Selected: Boolean read FSelected write SetSelected;

    property DragInPoint: Integer read FDragInPoint;
    property DragOutPoint: Integer read FDragOutPoint;

    property DisplayRect: TRect read GetDisplayRect;
    property DragRect: TRect read GetDragRect;
  end;

  TTLTrackClass = class of TTLTrack;

  TTLTracks = class(TCollection)
  private
    FComposition: TTLComposition;
    function GetTrack(Index: Integer): TTLTrack;
    procedure SetTrack(Index: Integer; Value: TTLTrack);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AComposition: TTLComposition; ATrackClass: TTLTrackClass);
    function Add: TTLTrack;
    procedure Delete(Index: Integer);

    property Composition: TTLComposition read FComposition;
    property Items[Index: Integer]: TTLTrack read GetTrack write SetTrack; Default;
  end;

  TTLComposition = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FGroup: TTLGroup;
    FIndex: Integer;

    FName: String;
    FLocking: Boolean;

    FViewStyle: TTLViewStyle;
    FSaveHeight: Integer;

    FTracks: TTLTracks;
    FSelectedTrack: TTLTrack;

    FCanvasBitmap: TBitmap;

    function GetDisplayRect: TRect;

    procedure SetName(Value: String);
    procedure SetLocking(Value: Boolean);
    procedure SetViewStyle(Value: TTLViewStyle);
    procedure SetTracks(Value: TTLTracks);
    procedure SetSelectedTrack(Value: TTLTrack);
    procedure SeletedAll(Value: Boolean);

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
    procedure DrawTrack(ACanvas: TCanvas; ATrack: TTLTrack); virtual;
    procedure Paint; override;
    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;

    constructor Create(AGroup: TTLGroup; AIndex: Integer); virtual;
    destructor Destroy; override;

    property TimeLine: TWMTimeLine read FTimeLine;
    property Group: TTLGroup read FGroup;
    property Tracks: TTLTracks read FTracks write SetTracks;
    property SelectedTrack: TTLTrack read FSelectedTrack write SetSelectedTrack;
    property CanvasBitmap: TBitmap read FCanvasBitmap;
  public
    { Public declarations }
    property Index: Integer read FIndex;
    property Name: String read FName write SetName;
    property Locking: Boolean read FLocking write SetLocking;

    property DisplayRect: TRect read GetDisplayRect;
    property ViewStyle: TTLViewStyle read FViewStyle write SetViewStyle;
  published
    { Published declarations }
  end;

  TTLVideoComposition = class(TTLComposition)
  private
    { Private declarations }
  protected
    { Protected declarations }
    procedure DrawMark(ACanvas: TCanvas); override;
    procedure Paint; override;

    constructor Create(AGroup: TTLGroup; AIndex: Integer); override;
    destructor Destroy; override;
  public
    { Public declarations }
    property TimeLine;
    property Group;
    property Tracks;
    property SelectedTrack;

    property Name: String read FName write SetName;
    property Locking: Boolean read FLocking write SetLocking;
    property ViewStyle;
  published
    { Published declarations }
  end;

  TTLAudioComposition = class(TTLComposition)
  private
    { Private declarations }
  protected
    { Protected declarations }
    procedure DrawMark(ACanvas: TCanvas); override;
    procedure Paint; override;

    constructor Create(AGroup: TTLGroup; AIndex: Integer); override;
    destructor Destroy; override;
  public
    { Public declarations }
    property TimeLine;
    property Group;
    property Tracks;
    property SelectedTrack;

    property Name: String read FName write SetName;
    property Locking: Boolean read FLocking write SetLocking;
    property ViewStyle;
  published
    { Published declarations }
  end;

  TTLSplitThread = class(TThread)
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

implementation

uses Types, ImgList;

procedure TWMTimeLine.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  R: TRect;
begin
Canvas.Brush.Color := $0097A3A5;
  R := ClientRect;
  R.Right  := R.Right - GetSystemMetrics(SM_CXVSCROLL);
  R.Bottom := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
    FrameRect(Message.DC, R, Canvas.Brush.Handle);
    R := ClientRect;
    R.Left := R.Left + 1;
    R.Right := R.Right - 1;
    R.Top := FVideoGroup.Top + FVideoGroup.Height;
    R.Bottom := FAudioGroup.Top;

    FillRect(Message.DC, R, Canvas.Brush.Handle);

    R := ClientRect;
    R.Bottom := FHeaderProperty.HeaderHeight;
    R.Left := FHeader.Width;

    FillRect(Message.DC, R, Canvas.Brush.Handle);

{    R := ClientRect;
    R.Top := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
    R.Left := FHeader.Width;

    FillRect(Message.DC, R, Canvas.Brush.Handle); }

    Message.Result := 0;
//    Draw;
//    Message.Result := 1;
//    DefaultHandler(Message);
    exit;
    exit;
{  if FErase then
  begin
//    FErase := False;
    Message.Result := 1;
  end
  else Draw;//inherited;
//  Draw;
  exit; }

  if FErase then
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

procedure TWMTimeLine.NewAppWndProc(var Message: TMessage);
var
  Form: TCustomForm;
begin
  with Message do
  begin
    case Msg of
      WM_ACTIVATE:
      begin
        case TWMActivate(Message).Active of
          WA_ACTIVE:
            begin
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WA_ACTIVE');
//              FInSplitter := False;
              FIsClickActive := False;
//              DrawRailNExt;

              FIsActive := True;
            end;
          WA_CLICKACTIVE:
            begin
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WA_CLICKACTIVE');
//              FInSplitter := False;
              FIsSplit := False;
              FIsClickActive := True;
//DrawRailPrev;
            end;
          WA_INACTIVE:
            begin
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WA_INACTIVE');
              FInSplitter := False;
//              FIsSplit := False;
//              DrawRailNExt;
              FIsActive := False;
            end;
        end;
//        if TWMActivate(Message).Active then ShowMessage('Active')
//        else ShowMessage('Deactive');
      end;
      WM_NCPAINT:
      begin
        FIsDrawComplete := False;
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('WM_PAINT');
//        FIsSplit := False;
//              DrawRailNExt;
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

procedure TWMTimeLine.DoEndDrag(Target: TObject; X, Y: Integer);
begin
  inherited DoEndDrag(Target, X, Y);
  if Assigned(FSplitThread) and not (FSplitThread.Suspended) then FSplitThread.Suspend;

  DrawDragLinePrev;
  Invalidate; // Cancel 시 잔상 처리

  FDragImage.EndDrag;
  FDragImage.Free;
  FDragImage := nil;

  FDragSourceComp := nil;
  FDragTargetComp := nil;

  FDragTracks.Clear;
end;

function TWMTimeLine.GetDragRect: TRect;
var
  I: Integer;
  R, VideoRect, AudioRect: TRect;
  Track: TTLTrack;
  Comp, VideoComp, AudioComp: TTLComposition;
  VideoDragIndex, AudioDragIndex: Integer;
begin
  Result := Rect(MaxInt, MaxInt, 0, 0);

  VideoComp := nil;
  AudioComp := nil;
  VideoDragIndex  := VideoCount - 1;
  AudioDragIndex  := AudioCount - 1;
  for I := 0 to DragTracks.Count - 1 do
  begin
    Track := DragTracks[I];
    with Track do
    begin
      Comp := DragTargetComp;
      if Comp = nil then
      begin
        if TrackType = ttVideo then
        begin
          if (VideoComp = nil) or (VideoComp <> DragSourceComp) then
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
          if (AudioComp = nil) or (AudioComp <> DragSourceComp) then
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
        R := Comp.ClientRect;
        R.TopLeft     := Comp.ClientToParent(R.TopLeft);
        R.BottomRight := Comp.ClientToParent(R.BottomRight);
      end;

      if TrackType = ttVideo then
        if R.Bottom > VideoGroup.Top + VideoGroup.Height + 1 then R.Bottom := VideoGroup.Top + VideoGroup.Height + 1;

      if TrackType = ttAudio then
        if R.Top < AudioGroup.Top - 1 then R.Top := AudioGroup.Top - 1;

      InflateRect(R, -1, -1);
      R.Left  := GetXPosFromFrameNumber(InPoint);
      R.Right := GetXPosFromFrameNumber(OutPoint);

      if Result.Left > R.Left then Result.Left := R.Left;
      if Result.Top > R.Top then Result.Top := R.Top;
      if Result.Right < R.Right then Result.Right := R.Right;
      if Result.Bottom < R.Bottom then Result.Bottom := R.Bottom;
    end;
  end;

//  if Result.Left < ClientRect.Left then Result.Left := ClientRect.Left;
  if Result.Top < HeaderProperty.HeaderHeight then Result.Top := HeaderProperty.HeaderHeight;
//  if Result.Right > ClientRect.Right - GetSystemMetrics(SM_CXVSCROLL) then Result.Right := ClientRect.Right - GetSystemMetrics(SM_CXVSCROLL);
  if Result.Bottom > ClientRect.Bottom - GetSystemMetrics(SM_CYHSCROLL) then Result.Bottom := ClientRect.Bottom - GetSystemMetrics(SM_CYHSCROLL);
end;

procedure TWMTimeLine.CreateDragImage(ARect: TRect);
var
  Bitmap: TBitmap;
  I: Integer;
  R, C, T, VideoRect, AudioRect: TRect;
  Track: TTLTrack;
  Comp, VideoComp, AudioComp: TTLComposition;
begin
  Bitmap := TBitmap.Create;
  try
    with Bitmap do
    begin
      Width  := ARect.Right - ARect.Left;
      Height := ARect.Bottom - ARect.Top;

      Canvas.Brush.Color := clBtnFace;
      Canvas.FillRect(Rect(0, 0, Width, Height));

      VideoComp := nil;
      AudioComp := nil;
      for I := 0 to DragTracks.Count - 1 do
      begin
        Track := DragTracks[I];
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
            R := Comp.ClientRect;
            R.TopLeft     := Comp.ClientToParent(R.TopLeft);
            R.BottomRight := Comp.ClientToParent(R.BottomRight);
          end;

          InflateRect(R, -1, -1);
          R.Left  := GetXPosFromFrameNumber(InPoint);
          R.Right := GetXPosFromFrameNumber(OutPoint);

          R.Left    := R.Left - ARect.Left;
          R.Top     := R.Top - ARect.Top;
          R.Right   := R.Right - ARect.Left;
          R.Bottom  := R.Bottom - ARect.Top;

          if (DragTargetComp <> nil) and (DragTargetComp.ViewStyle = vsThumbnail) then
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
          if (DragTargetComp <> nil) and (DragTargetComp.ViewStyle = vsThumbnail) then
            T.Bottom := T.Top + 15;

          Canvas.Font := Font;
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
        //  Canvas.Font.Size := 7;
          Canvas.TextRect(T, T.Left + 1, T.Top + 1, ExtractFileName(FileName));

          // 원본과 In이 동일할 경우 표시
          if Track.InPoint = Track.OrgInPoint then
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
          end;
        end;
      end;

      if FDragImage = nil then FDragImage := TImageList.CreateSize(Width, Height);
    end;
    FDragImage.AddMasked(Bitmap, clBtnFace);
  finally
    Bitmap.Free;
  end;
end;

procedure TWMTimeLine.DoStartDrag(var DragObject: TDragObject);
var
  I, J, F: Integer;
  Track, DragTrack: TTLTrack;
  R, T, O: TRect;
  Comp: TTLComposition;
  P: TPoint;
begin
  if SelectedTracks.Count <= 0 then exit;

  FDragTracks.Assign(SelectedTracks);

  FDragOrgRect := GetDragRect;
  CreateDragImage(FDragOrgRect);

  GetCursorPos(P);
  P := ScreenToClient(P);
  F := GetFrameNumberFromXPos(P.X);
  P.X := GetXPosFromFrameNumber(F);
  FDragSourceComp := GetCompAt(P.X, P.Y);
  FDragTargetComp := GetCompAt(P.X, P.Y);
  FDragImage.SetDragImage(0, P.X - FDragOrgRect.Left, P.Y - FDragOrgRect.Top);
  FDragImage.BeginDrag(Handle, P.X, P.Y);

  FDragSourcePoint := P;//Point(X, Y);
  FDragTargetPoint := P;//Point(X, Y);
//  Screen.Cursor := crDrag;
  ShowCursor(True);

    FDragHotSpotX := P.X;
    FDragPos := FDragOrgRect.Left;
    FDragFrames := 0;
    FDragSaveHotSpotX := 0;

//    DrawDragLineNext;

  if Assigned(FSplitThread) and (FSplitThread.Suspended) then FSplitThread.Resume;
end;

procedure TWMTimeLine.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
//const
//  HitTestValues: array[htVideoBlank.. htNowhere] of String = ('VideoBlank', 'AudioBlank', 'VideoComp', 'AudioComp', 'VideoScroll', 'AudioScroll',
//  'HorzScrol', 'TimeLine', 'Rail', 'SplitLine', 'Nowhere');
var

  P: TPoint;
//  B: TBitmap;
  I, XSub, HotSpotX, Gap: Integer;
  Comp, DestComp, MinComp: TTLComposition;
  Track: TTLTrack;
  HitTests: TTLHitTests;
  ReDraw: Boolean;
begin
//  FDragImage.HideDragImage;
{  FDragImage.SetDragImage(0, 2, 2);
  P := ClientToScreen(Point(X, Y));
  FDragImage.DragMove(P.X, P.Y); }
  inherited DragOver(Source, X, Y, State, Accept);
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
//  GetParentForm(Self).Caption := HitTestValues[HitTest];
  DestComp := GetCompAt(X, Y);
//  Accept := True;
//  exit;
  Accept := (FDragSourceComp <> nil) and
            (((FDragSourceComp is TTLVideoComposition) and (htVideoComp in HitTests) and (DestComp <> nil) and not (DestComp.Locking)) or
             ((FDragSourceComp is TTLAudioComposition) and (htAudioComp in HitTests) and (DestComp <> nil) and not (DestComp.Locking)) or
             ((FDragSourceComp is TTLVideoComposition) and (htVideoBlank in HitTests)) or
             ((FDragSourceComp is TTLAudioComposition) and (htAudioBlank in HitTests)) or
             (htToLeft in HitTests) or (htToRight in HitTests));
end;

procedure TWMTimeLine.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
{  with Params do
  begin
    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);
  end; }
//  Params.Style := Params.Style or WS_CLIPCHILDREN;// or WS_VSCROLL;
//  Params.ExStyle := Params.ExStyle or WS_EX_TRANSPARENT;// or WS_BORDER;
//  PanelCreate(FPanelCount);
end;

procedure TWMTimeLine.AdjustClientRect(var Rect: TRect);
var
  BevelSize: Integer;
begin
  inherited AdjustClientRect(Rect);
  UpdateScrollRange;
  VideoGroup.AdjustComposition;
  AudioGroup.AdjustComposition;
  Invalidate;
//  InflateRect(Rect, -BorderWidth, -BorderWidth);
//  BevelSize := 100;
//  if BevelOuter <> bvNone then Inc(BevelSize, BevelWidth);
//  if BevelInner <> bvNone then Inc(BevelSize, BevelWidth);
//  InflateRect(Rect, -10, -100);
//  ShowMessage(IntToStr(Rect.Top));
end;

constructor TWMTimeLine.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
//  FA := TWinControl.Create(AOwner);
//  DoubleBuffered := True;
//  Color := $00797979;
//  ControlStyle := [csClickEvents,
//    csOpaque, csReplicatable];

  ControlStyle := ControlStyle + [csOpaque];
  FVideoCompositionList := TList.Create;
  FVideoCount := 0;

  FAudioCompositionList := TList.Create;
  FAudioCount := 0;

  FSideBarWidth := 200;

  FLineDraw := False;
  FRailDraw := False;
  FDragDraw := False;

  FSplit := -1;
  FIsSplit := True;
  FErase := False;

  FIsDrawRail := False;
  FIsActive := False;
  FIsClickActive := False;
  FIsDrawComplete := False;
//  FXScrollPos := 0;

  FIsRectangle := False;
  FCanRectangle := False;

  FFrameNumber := 0;
  FInSplitter := False;
  FMarkIn := -1;
  FMarkOut := -1;

  FHeaderProperty := TTLHeaderProperty.Create(Self);

  FHeader := TTLHeader.Create(Self);
{  FHeader.Left := 0;
  FHeader.Top := 0;
  FHeader.Width := ClientWidth;
  FHeader.Height := 50; }
//  exit;
  FAudioGroup := TTLAudioGroup.Create(Self);
  FVideoGroup := TTLVideoGroup.Create(Self);

  FSplitThread := TTLSplitThread.Create(Self, 20);

  FSelectedTracks := TTLTracks.Create(nil, TTLTrack);
  FDragTracks := TTLTracks.Create(nil, TTLTrack);

//  CreateVideoComp(FVideoCount);
//  CreateAudioComp(FAudioCount);

//  FSplitter := TTLSplitter.Create(Self);

//  FSplitterThread := TTLSplitterThread.Create(Self);
//  FSplitterThread.Resume;
end;

destructor TWMTimeLine.Destroy;
var
  I: Integer;
begin
  FSelectedTracks.Clear;
  FSelectedTracks.Free;

  FDragTracks.Clear;
  FDragTracks.Free;

//  FSplitterThread.Terminate;
  for I := FVideoCompositionList.Count - 1 downto 0 do
    if Assigned(FVideoCompositionList[I]) then TTLVideoComposition(FVideoCompositionList[I]).Free;
  FVideoCompositionList.Free;

  for I := FAudioCompositionList.Count - 1  downto 0 do
    if Assigned(FAudioCompositionList[I]) then TTLAudioComposition(FAudioCompositionList[I]).Free;
  FAudioCompositionList.Free;

//  FSplitter.Free;
  FSplitThread.Terminate;
  FVideoGroup.Free;
  FAudioGroup.Free;
  FHeader.Free;
  FHeaderProperty.Free;
  inherited Destroy;
end;

procedure TWMTimeLine.Invalidate;
begin
  FIsDrawRail := False;
  inherited;
end;

function TWMTimeLine.GetHeaderProperty: TTLHeaderProperty;
begin
  Result := FHeaderProperty;
end;

procedure TWMTimeLine.SetHeaderProperty(const Value: TTLHeaderProperty);
begin
  FHeaderProperty.Assign(Value);
end;

procedure TWMTimeLine.SetSideBarWidth(const Value: Integer);
begin
  if FSideBarWidth <> Value then
  begin
    FSideBarWidth := Value;
    Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
  end;
end;

procedure TWMTimeLine.SetFrameNumber(const Value: Integer);
var
  L: Integer;
  NewPos: Integer;
begin
  if FFrameNumber <> Value then
  begin
//              FIsDrawRail := False;
//    DrawRailPrev;
    FFrameNumber := Value;
    Invalidate;
//  if Assigned(FOnScrollEvent) then
//    FOnScrollEvent(Self, Message);
//    Repaint;
//    if FIsDrawRail then DrawRailNExt;
//    L := GetXPosFromFrameNumber(Value);
//    FSplitter.Left := L;
  end;
//  DrawRail;
end;

procedure TWMTimeLine.SetVideoCount(const Value: Integer);
begin
  if Value < 1 then exit;

  if FVideoCount <> Value then
  begin
//    FVideoCount := Value;
    CreateVideoComp(Value);
    VideoGroup.AdjustComposition;
  end;
end;

procedure TWMTimeLine.SetAudioCount(const Value: Integer);
begin
  if Value < 1 then exit;

  if FAudioCount <> Value then
  begin
//    FAudioCount := Value;
    CreateAudioComp(Value);
    AudioGroup.AdjustComposition;
  end;
end;

function TWMTimeLine.AddVideoComp: TTLComposition;
begin
  with VideoCompositionList do
  begin
    Result := TTLVideoComposition.Create(VideoGroup, Count);
    Add(Result);
    FVideoCount := Count;
  end;
  VideoGroup.AdjustComposition;
end;

function TWMTimeLine.InsertVideoComp(AIndex: Integer): TTLComposition;
begin
  with VideoCompositionList do
  begin
    Result := TTLVideoComposition.Create(VideoGroup, AIndex);
    Insert(AIndex, Result);
    FVideoCount := Count;
    IndexingVideoComp;
  end;
  VideoGroup.AdjustComposition;
end;

procedure TWMTimeLine.DeleteVideoComp(AIndex: Integer);
begin
  with VideoCompositionList do
    if AIndex <= Count - 1 then
    begin
      TTLVideoComposition(VideoCompositions[AIndex]).Free;
      Delete(AIndex);
      FVideoCount := Count;
      IndexingVideoComp;
    end;
  VideoGroup.AdjustComposition;
end;

procedure TWMTimeLine.IndexingVideoComp;
var
  I: Integer;
begin
  for I := 0 to VideoCompositionList.Count - 1 do
    VideoCompositions[I].FIndex := I;
end;

procedure TWMTimeLine.CreateVideoComp(ACount: Integer);
var
  I: Integer;
begin
  if ACount <= 0 then exit;

  if VideoCompositionList.Count < ACount then
  begin
//    ShowMessage(IntToStr(FVideoCompositionList.Count));
//    ShowMessage(IntToStr(ACount));
    for I := VideoCompositionList.Count to ACount - 1 do
      AddVideoComp;
  end
  else if VideoCompositionList.Count > ACount then
  begin
    for I := VideoCompositionList.Count - 1 downto ACount do
      DeleteVideoComp(I);
  end;
end;

function TWMTimeLine.AddAudioComp: TTLComposition;
begin
  with AudioCompositionList do
  begin
    Result := TTLAudioComposition.Create(AudioGroup, Count);
    Add(Result);
    FAudioCount := Count;
  end;
  AudioGroup.AdjustComposition;
end;

function TWMTimeLine.InsertAudioComp(AIndex: Integer): TTLComposition;
begin
  with AudioCompositionList do
  begin
    Result := TTLAudioComposition.Create(AudioGroup, AIndex);
    Insert(AIndex, Result);
    FAudioCount := Count;
    IndexingAudioComp;
  end;
  AudioGroup.AdjustComposition;
end;

procedure TWMTimeLine.DeleteAudioComp(AIndex: Integer);
begin
  with AudioCompositionList do
    if AIndex <= Count - 1 then
    begin
      TTLAudioComposition(AudioCompositions[AIndex]).Free;
      Delete(AIndex);
      FAudioCount := Count;
      IndexingAudioComp;
    end;
  AudioGroup.AdjustComposition;
end;

procedure TWMTimeLine.IndexingAudioComp;
var
  I: Integer;
begin
  for I := 0 to AudioCompositionList.Count - 1 do
    AudioCompositions[I].FIndex := I;
end;

procedure TWMTimeLine.CreateAudioComp(ACount: Integer);
var
  I: Integer;
  Panel: TTLAudioComposition;
begin
  if ACount <= 0 then exit;

  if AudioCompositionList.Count < ACount then
  begin
    for I := AudioCompositionList.Count to ACount - 1 do
      AddAudioComp;
  end
  else if FAudioCompositionList.Count > ACount then
  begin
    for I := AudioCompositionList.Count - 1 downto ACount do
      DeleteAudioComp(I);
  end;
end;

function TWMTimeLine.GetVideoComposition(Index: Integer): TTLVideoComposition;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FVideoCompositionList.Count - 1 then exit;
  Result := TTLVideoComposition(FVideoCompositionList[Index]);
end;

procedure TWMTimeLine.SetVideoComposition(Index: Integer; Value: TTLVideoComposition);
begin
  VideoCompositions[Index].Assign(Value);
end;

function TWMTimeLine.GetAudioComposition(Index: Integer): TTLAudioComposition;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FAudioCompositionList.Count - 1 then exit;
  Result := TTLAudioComposition(FAudioCompositionList[Index]);
end;

procedure TWMTimeLine.SetAudioComposition(Index: Integer; Value: TTLAudioComposition);
begin
  AudioCompositions[Index].Assign(Value);
end;

function TWMTimeLine.GetXScrollPos: Integer;
begin
  Result := FAudioGroup.FXScrollPos;
end;

function TWMTimeLine.GetXScrollMin: Integer;
begin
  Result := FAudioGroup.FXScrollMin;
end;

function TWMTimeLine.GetXScrollMax: Integer;
begin
  Result := FAudioGroup.FXScrollMax;
end;

function TWMTimeLine.GetVVScrollPos: Integer;
begin
  Result := FVideoGroup.FVScrollPos;
end;

function TWMTimeLine.GetVVScrollMin: Integer;
begin
  Result := FVideoGroup.FVScrollMin;
end;

function TWMTimeLine.GetVVScrollMax: Integer;
begin
  Result := FVideoGroup.FVScrollMax;
end;

function TWMTimeLine.GetVAScrollPos: Integer;
begin
  Result := FAudioGroup.FVScrollPos;
end;

function TWMTimeLine.GetVAScrollMin: Integer;
begin
  Result := FAudioGroup.FVScrollMin;
end;

function TWMTimeLine.GetVAScrollMax: Integer;
begin
  Result := FAudioGroup.FVScrollMax;
end;

function TWMTimeLine.GetVideoSubHeight: Integer;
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

function TWMTimeLine.GetAudioSubHeight: Integer;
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

procedure TWMTimeLine.DrawPrev;
begin
  if not (csDesigning in ComponentState) then
  begin
    DrawLinePrev;
    DrawRailPrev;
//    DrawMarkPrev;
  end;
end;

procedure TWMTimeLine.DrawNext;
begin
  if not (csDesigning in ComponentState) then
  begin
//    DrawMarkNext;
    DrawRailNext;
    DrawLineNext;
  end;
end;

procedure TWMTimeLine.SetMarkIn(Value: Integer);
begin
  if FMarkIn <> Value then
  begin
//    DrawPrev;
    FMarkIn := Value;
    if FMarkIn >= FMarkOut then FMarkOut := FHeaderProperty.FFrameCount;
{    Header.DrawTime;
    VideoCompositions[0].DrawPanel;
    AudioCompositions[0].DrawPanel;
    VideoCompositions[0].DrawMark;
    AudioCompositions[0].DrawMark; }
//    DrawNext;
    Invalidate;
  end;
end;

procedure TWMTimeLine.SetMarkOut(Value: Integer);
begin
  if FMarkOut <> Value then
  begin
//    DrawPrev;
    FMarkOut := Value;
    if FMarkOut <= FMarkIn then FMarkIn := 0;
{    Header.DrawTime;
    VideoCompositions[0].DrawPanel;
    AudioCompositions[0].DrawPanel;
    VideoCompositions[0].DrawMark;
    AudioCompositions[0].DrawMark; }
//    DrawNext;
    Invalidate;
  end;
end;

procedure TWMTimeLine.SetRectangle(Value: TRect);
var
  I, J, V, InXPos, OutXPos: Integer;
  R: TRect;
  VTrack: TTLTrack;
  ATrack: TTLTrack;
begin
  if not EqualRect(FRectangle, Value) then
  begin
    FRectangle := Value;
    exit;

    if IsRectangle then
    begin
      R := FRectangle;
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

      // Video
      for I := 0 to VideoCount - 1 do
        for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
        begin
//          VideoCompositions[I].SelectedTrack := nil;
          VTrack  := VideoCompositions[I].Tracks[J];
          InXPos  := GetXPosFromFrameNumber(VTrack.InPoint);
          OutXPos := GetXPosFromFrameNumber(VTrack.OutPoint);
          if ((InRange(VideoCompositions[I].Top, R.Top, R.Bottom)) or (InRange(VideoCompositions[I].Top + VideoCompositions[I].Height, R.Top, R.Bottom))) and
             ((InRange(InXPos, R.Left, R.Right)) or (InRange(OutXPos, R.Left, R.Right))) then
            VideoCompositions[I].SelectedTrack := VTrack
          else VTrack.Selected := False;
        end;
    end;
  end;
end;

procedure TWMTimeLine.Draw;
var
  L, T, W, H: Integer;
  R: TRect;
begin
//  R := ClientRect;

  R := ClientRect;
//  R.Right  := R.Right - GetSystemMetrics(SM_CXVSCROLL);
//  R.Bottom := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
  Canvas.Brush.Color := $00797979;
  Canvas.FrameRect(R);

  R := ClientRect;
  InflateRect(R, -1, -1);
  R.Bottom := FHeaderProperty.HeaderHeight;
  R.Left := FHeader.Width;
  Canvas.Brush.Color := $0097A3A5;
  Canvas.FillRect(R);

{  R := ClientRect;
//  InflateRect(R, -1, -1);
  R.Top := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
  R.Left := FHeader.Width;
  Canvas.Brush.Color := $00797979;
  Canvas.FillRect(R); }

{  R := ClientRect;
  InflateRect(R, -1, -1);
  R.Top := FHeaderProperty.HeaderHeight + 1;
  R.Bottom := FVideoGroup.Top - 1;
  Canvas.Brush.Color := $0097A3A5;
  Canvas.FillRect(R); }

  R := ClientRect;
  R.Left := R.Left + 1;
  R.Right := R.Right - 1;
  R.Top := FVideoGroup.Top + FVideoGroup.Height;
  R.Bottom := FAudioGroup.Top;
  Canvas.Brush.Color := $0097A3A5;//$0097A3A5;
  Canvas.FillRect(R);
{
  FMarkIn := 0;
  FMarkOut := 100;
  L := GetXPosFromFrameNumber(FMarkIn);
  if L < 0 then L := 0;
  W := GetXPosFromFrameNumber(FMarkOut) - L;
  T := 0;
  H := ClientHeight;

  Canvas.Brush.Color := $00BBAEA9;
  Canvas.FillRect(Rect(L, T, W, H));  }
end;

procedure TWMTimeLine.Paint;
var
  I: Integer;
  iLine, iStep, iPos, iLength: Integer;
  TC: String;
  L, T, W, H: Integer;
  R: TRect;
begin
  inherited;
//  exit;
{  R := ClientRect;
  R.Right  := R.Right - GetSystemMetrics(SM_CXVSCROLL);
  R.Bottom := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
  Canvas.Brush.Color := $00797979;
  Canvas.FrameRect(R);

  InflateRect(R, -1, -1);
  Canvas.Brush.Color := $00797979;//$0097A3A5;
  Canvas.FillRect(R);
  exit; }
  Draw;
  with FHeaderProperty do
  begin
//    Canvas.Brush.Color := Color;
{    Canvas.Brush.Color := Color;
    Canvas.FillRect(ClientRect);

    Canvas.Pen.Color := BarColor;

    Canvas.Font := FControl.Font;

    I := 1;
    while (I <= FrameCount + 1) do
  //  for I := 0 to FFrameCount - 1 do
    begin
      iPos := (I div FrameSkip) * FrameGap;
      if ((I div FrameSkip) mod FrameStep) = 0 then
      begin
        TC := FrameToTimeCode(I, FrameRate);

        SetBkMode(Canvas.Handle, TransParent);
        Canvas.TextOut(iPos - Canvas.TextWidth(TC) div 2, 0, TC);
        Canvas.MoveTo(iPos, BarGap);
        Canvas.LineTo(iPos, BarGap + BarLarge);
      end
      else
      begin
        Canvas.MoveTo(iPos, BarGap + BarLarge - BarSmall);
        Canvas.LineTo(iPos, BarGap + BarLarge);
      end;
      Inc(I, FFrameSkip);
    end;  }

{    if not FIsSplit then
    begin
      DrawLine;
//      FIsSplit := False;
    end; }
//DrawRail;
  end;
end;

procedure TWMTimeLine.UpdateScrollRange;
var
  Pos, Min, Max: Int64;
  HorzSI: TScrollInfo;
  HorzVisible: Boolean;
  ScrollInfo: TScrollInfo;
begin
  with FHeaderProperty do
  begin
    // Audio Panel
    with FAudioGroup do
    begin
//      ShowMessage(IntToStr(FAudioGroup.ClientWidth - 2));
//      ShowMessage(IntToStr(Trunc((FFrameCount / FFrameSkip) * FFrameGap)));
      if ((FAudioGroup.ClientWidth - 2) < Trunc((FFrameCount / FFrameSkip) * FFrameGap)) then
      begin
        FXScrollMin := 0;
        FXScrollMax := Trunc((FFrameCount / FFrameSkip) * FFrameGap);// - ClientWidth + 3;
//      ShowMessage(IntToStr(FXScrollMax));
        FXScrollPos := GetScrollPos(Handle, SB_HORZ);
        with ScrollInfo do
        begin
          cbSize := sizeof(TScrollInfo);
          fMask := SIF_ALL;
          nPage := ClientWidth - 2;
          nMin := FXScrollMin;
          nMax := FXScrollMax;

          nPos := FXScrollPos;
        end;
        SetScrollInfo(Handle, SB_HORZ, ScrollInfo, true);

//        SetScrollRange(Handle, SB_HORZ, FXScrollMin, FXScrollMax, True);
        EnableScrollBar(Handle, SB_HORZ, ESB_ENABLE_BOTH);

{        if FXScrollSaveMax > 0 then
          FXScrollPos := Trunc(FXScrollPos * (FXScrollMax / FXScrollSaveMax));
        if FXScrollPos < FXScrollMin then FXScrollPos := FXScrollMin
        else if FXScrollPos > FXScrollMax then FXScrollPos := FXScrollMax;
        SetScrollPos(Handle, SB_HORZ, FXScrollPos, True);
        FXScrollSaveMax := FXScrollMax; }
      end
      else
      begin
        FXScrollPos := FXScrollMin;
        FXScrollMin := 0;
        FXScrollMax := 0;
//ShowMessage('1');
        SetScrollPos(Handle, SB_HORZ, FXScrollPos, False);
        EnableScrollBar(Handle, SB_HORZ, ESB_DISABLE_BOTH);
      end;

      if FAudioGroup.ClientHeight < GetAudioSubHeight then
      begin
        FVScrollMin := 0;
        FVScrollMax := GetAudioSubHeight;
        FVScrollPos := GetScrollPos(Handle, SB_VERT);
        with ScrollInfo do
        begin
          cbSize := sizeof(TScrollInfo);
          fMask := SIF_ALL;
          nPage := FAudioGroup.ClientHeight;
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
      if FVideoGroup.ClientHeight < GetVideoSubHeight then
      begin
        GetScrollInfo(Handle, SB_VERT, ScrollInfo);
        if (FVScrollMax = 0) or (FVScrollPos + ScrollInfo.nPage = FVScrollMax + 1) then
          FVScrollPos := GetVideoSubHeight - FVideoGroup.ClientHeight + 1
        else FVScrollPos := GetScrollPos(Handle, SB_VERT);
        FVScrollMin := 0;
        FVScrollMax := GetVideoSubHeight;
        with ScrollInfo do
        begin
          cbSize := sizeof(TScrollInfo);
          fMask := SIF_ALL;
          nPage := FVideoGroup.ClientHeight;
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
        FVScrollPos := FVScrollMax;//GetVideoSubHeight - FVideoGroup.ClientHeight + 1;
//        ShowMessage(IntToStr(GetVideoSubHeight));
        FVScrollMin := 0;
        FVScrollMax := 0;
        SetScrollPos(Handle, SB_VERT, FVScrollPos, False);
        EnableScrollBar(Handle, SB_VERT, ESB_DISABLE_BOTH);
      end;
    end;
  end;
end;

procedure TWMTimeLine.WMHScroll(var Message: TWMHScroll);
var
//  Key: TDBCtrlGridKey;
  SI: TScrollInfo;
  ScrollUnit: Integer;
  NewPos: Longint;
  P: TPoint;
  HotSpotX: Integer;
begin
{  SI.cbSize := sizeof(SI);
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

  SetScrollPos(Handle, SB_VERT, NewPos, True);
  FVScrollPos := NewPos;
  FControl.AdjustAudioCompositions;
  FControl.Invalidate;}


  with FAudioGroup, FHeaderProperty do
  begin
    if (FXScrollMin = 0) and (FXScrollMax = 0) then exit;
    
    SI.cbSize := sizeof(SI);
    SI.fMask := SIF_ALL;
    GetScrollInfo(Handle, SB_HORZ, SI);
    ScrollUnit := FFrameStep * FFrameGap;

    NewPos := FXScrollPos;
    case Message.ScrollCode of
      SB_LEFT: NewPos := FXScrollMin;
      SB_RIGHT: NewPos := FXScrollMax;
      SB_PAGELEFT: Dec(NewPos, (ClientWidth div ScrollUnit) * ScrollUnit);
      SB_PAGERIGHT: Inc(NewPos, (ClientWidth div ScrollUnit) * ScrollUnit);
      SB_LINELEFT: Dec(NewPos, ScrollUnit);
      SB_LINERIGHT: Inc(NewPos, ScrollUnit);
      SB_THUMBTRACK, SB_THUMBPOSITION: NewPos := SI.nTrackPos;
    end;
    if NewPos < FXScrollMin then NewPos := FXScrollMin;
    if NewPos > FXScrollMax - SI.nPage + 1 then NewPos := FXScrollMax - SI.nPage + 1;

    if FXScrollPos = NewPos then exit;

    SetScrollPos(Handle, SB_HORZ, NewPos, True);
// Reapint, Invalidate 모두 사용해야 끊김없는 스크롤 처리 됨
    Self.Repaint;
    Self.Invalidate;
//---
      Dec(FRectangle.Left, NewPos - FXScrollPos);
      Dec(FDragSourcePoint.X, NewPos - FXScrollPos);
    FXScrollPos := NewPos;
//      GetParentForm(Self).Caption := IntToStr(Rectangle.Left);
//    DrawRailNExt;
{    GetCursorPos(P);
    P := ScreenToClient(P);
    if FDragging then
    begin
      HotSpotX := FDragImage.GetHotSpot.X;
      FDragOrgRect := GetDragRect;
      FDragImage.EndDrag;
      FDragImage.Free;
      FDragImage := nil;

      CreateDragImage(FDragOrgRect);
      FDragImage.SetDragImage(0, HotSpotX, P.Y - FDragOrgRect.Top);
      FDragImage.BeginDrag(Handle, P.X, P.Y);
      FDragSourcePoint := P;
    end; }
    if Assigned(FOnScrollEvent) then
      FOnScrollEvent(Self, Message);
  end;
end;

procedure TWMTimeLine.WMSize(var Msg: TWMSize);
var
  A: Integer;
FullRgn, ClientRgn, ButtonRgn: THandle;
Margin, X, Y: Integer;
begin
  FErase := True;
  inherited;
  FHeader.Width := Msg.Width - GetSystemMetrics(SM_CXVSCROLL);
//  FHeader.Height := Msg.Height - GetSystemMetrics(SM_CYHSCROLL);
  FHeader.Height := FHeaderProperty.HeaderHeight;

  FNowhereRect := FHeader.ClientRect;
  FNowhereRect.Left   := FHeader.ClientWidth;
  FNowhereRect.Right  := ClientWidth;

  FVideoGroup.Width := Msg.Width - FSideBarWidth - 2;// - GetSystemMetrics(SM_CXVSCROLL);
  FAudioGroup.Width := Msg.Width - FSideBarWidth - 2;// - GetSystemMetrics(SM_CXVSCROLL);

  FVideoGroup.Height := (Msg.Height - FHeaderProperty.HeaderHeight - GetSystemMetrics(SM_CYHSCROLL) - 2) div 2;
  FAudioGroup.Height := Msg.Height - FHeaderProperty.HeaderHeight - FVideoGroup.Height - 2;// - + GetSystemMetrics(SM_CXHSCROLL);
  FVideoGroup.Left := FSideBarWidth + 1;
  FAudioGroup.Left := FSideBarWidth + 1;
  FVideoGroup.Top := FHeaderProperty.HeaderHeight;
  FAudioGroup.Top := FHeaderProperty.HeaderHeight + FVideoGroup.Height + 2;

{  FSplitter.Width := FHeaderProperty.RailImage.Width;
  FSplitter.Height := Msg.Height - FHeader.Height - GetSystemMetrics(SM_CXHSCROLL) + FHeaderProperty.RailImage.Height - 1;
  FSplitter.Top := FHeader.Height - FHeaderProperty.RailImage.Height;
//  FSplitter.Invalidate;

with FSplitter do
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
{X := X + FHeaderProperty.RailImage.Width div 2;
Y := Y; }
{ButtonRgn := CreateRectRgn(0, 0, Width, FHeaderProperty.RailImage.Height);
CombineRgn(FullRgn, FullRgn, ButtonRgn, RGN_OR);

ButtonRgn := CreateRectRgn(FHeaderProperty.RailImage.Height, FHeaderProperty.RailImage.Width div 2 - 1, FHeaderProperty.RailImage.Width div 2 - 1, Height);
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
  FHeader.Paint; }
//  if UseRightToLeftAlignment then Invalidate;

  if Assigned(FOnSizeChangedEvent) then FOnSizeChangedEvent(Self);
//    FErase := False;
end;

procedure TWMTimeLine.CMDrag(var Message: TCMDrag);
begin
  inherited;
  with Message, DragRec^ do
    case DragMessage of
      dmDragMove: with ScreenToClient(Pos) do DoDragOver(Source, X, Y, Message.Result <> 0);
      dmDragEnter:
        begin
//          if FDragImage <> nil then
          begin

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
          if FDragObject <> nil then FDragObject := nil;
        end;
      dmDragLeave:
        begin
//          if FDragImage <> nil then
          begin
//            with ScreenToClient(Pos) do
//              if Pos.X <= 0 then
            DrawDragLinePrev;
            FDragImage.HideDragImage;
//            with ScreenToClient(Pos) do FDragImage.EndDrag;
//      FDragImage.HideDragImage;// EndDrag;
//      FDragImage.Free;
//      FDragImage := nil;
          end;
          if FDragObject <> nil then FDragObject := nil;
        end;
      dmDragDrop:
        begin
          with ScreenToClient(Pos) do DoDragDrop(Target, X, Y);
          if FDragObject <> nil then FDragObject := nil;
        end;
    end
end;

procedure TWMTimeLine.DoDragOver(Source: TDragObject; X, Y: Integer; CanDrop: Boolean);
var
  I, J, K, HotSpotX, Gap: Integer;
  Comp, MaxComp, MinComp: TTLComposition;
  Track, DragTrack: TTLTrack;
  Moved: Boolean;
  MovingFrames, Dur, F: Integer;
  R, T: TRect;
  A: TPoint;

  procedure DoDragSplitterRight(ATrack: TTLTrack);
  var
    SplitPos: Integer;
    D: TRect;
    XPos: Integer;
  begin
    SplitPos := GetXPosFromFrameNumber(FrameNumber);
    D := ATrack.DragRect;

    XPos := GetXPosFromFrameNumber(GetFrameNumberFromXPos(FDragTargetPoint.X));
    if Inrange(D.Left, SplitPos - 20, SplitPos - 1) then
    begin
      FDragHotSpotX := XPos + (SplitPos - D.Left);
      FDragFrames := FrameNumber - ATrack.InPoint;
      FDragPos := SplitPos;
    end
    else if Inrange(D.Right, SplitPos - 20, SplitPos - 1) then
    begin
      FDragHotSpotX := XPos + (SplitPos - D.Right);
      FDragFrames := FrameNumber - ATrack.OutPoint;
      FDragPos := SplitPos;
    end;
  end;

  procedure DoDragSplitterLeft(ATrack: TTLTrack);
  var
    SplitPos: Integer;
    D: TRect;
    XPos: Integer;
  begin
    SplitPos := GetXPosFromFrameNumber(FrameNumber);
    D := ATrack.DragRect;

    XPos := GetXPosFromFrameNumber(GetFrameNumberFromXPos(FDragTargetPoint.X));
    if Inrange(D.Left, SplitPos + 1, SplitPos + 20) then
    begin
      FDragHotSpotX := XPos + (SplitPos - D.Left);
      FDragFrames := FrameNumber - ATrack.InPoint;
      FDragPos := SplitPos;
    end
    else if Inrange(D.Right, SplitPos + 1, SplitPos + 20) then
    begin
      FDragHotSpotX := XPos + (SplitPos - D.Right);
      FDragFrames := FrameNumber - ATrack.OutPoint;
      FDragPos := SplitPos;
    end;

    if (FDragHotSpotX <> 0) and (FDragHotSpotX <= FDragImage.GetHotSpot.X) then FDragHotSpotX := FDragImage.GetHotSpot.X + 1;
  end;

  procedure DoDragTrackRight(ATrack, BTrack: TTLTrack);
  var
    R, D: TRect;
    XPos: Integer;
  begin
    R := BTrack.DisplayRect;
    D := ATrack.DragRect;

    XPos := GetXPosFromFrameNumber(GetFrameNumberFromXPos(FDragTargetPoint.X));
    if Inrange(D.Left, R.Left - 20, R.Left - 1) then
    begin
      FDragHotSpotX := XPos + (R.Left - D.Left);
      FDragFrames := BTrack.InPoint - ATrack.InPoint;
      FDragPos := R.Left;
    end
    else if Inrange(D.Left, R.Right - 20, R.Right - 1) then
    begin
      FDragHotSpotX := XPos + (R.Right - D.Left);
      FDragFrames := BTrack.OutPoint - ATrack.InPoint;
      FDragPos := R.Right;
    end
    else if Inrange(D.Right, R.Left - 20, R.Left - 1) then
    begin
      FDragHotSpotX := XPos + (R.Left - D.Right);
      FDragFrames := BTrack.InPoint - ATrack.OutPoint;
      FDragPos := R.Left;
    end
    else if Inrange(D.Right, R.Right - 20, R.Right - 1) then
    begin
      FDragHotSpotX := XPos + (R.Right - D.Right);
      FDragFrames := BTrack.OutPoint - ATrack.OutPoint;
      FDragPos := R.Right;
    end;
  end;

  procedure DoDragTrackLeft(ATrack, BTrack: TTLTrack);
  var
    R, D: TRect;
    XPos: Integer;
  begin
    R := BTrack.DisplayRect;
    D := ATrack.DragRect;

    XPos := GetXPosFromFrameNumber(GetFrameNumberFromXPos(FDragTargetPoint.X));
    if Inrange(D.Left, R.Left + 1, R.Left + 20) then
    begin
      FDragHotSpotX := XPos + (R.Left - D.Left);
      FDragFrames := BTrack.InPoint - ATrack.InPoint;
      FDragPos := R.Left;
    end
    else if Inrange(D.Left, R.Right + 1, R.Right + 20) then
    begin
      FDragHotSpotX := XPos + (R.Right - D.Left);
      FDragFrames := BTrack.OutPoint - ATrack.InPoint;
      FDragPos := R.Right;
    end
    else if Inrange(D.Right, R.Left + 1, R.Left + 20) then
    begin
      FDragHotSpotX := XPos + (R.Left - D.Right);
      FDragFrames := BTrack.InPoint - ATrack.OutPoint;
      FDragPos := R.Left;
    end
    else if Inrange(D.Right, R.Right + 1, R.Right + 20) then
    begin
      FDragHotSpotX := XPos + (R.Right - D.Right);
      FDragFrames := BTrack.OutPoint - ATrack.OutPoint;
      FDragPos := R.Right;
    end;
  end;

begin
  Moved := False;
  if CanDrop then
  begin
//    FDragImage.BeginDrag(Handle, X, Y);
    FDragImage.ShowDragImage;
    Comp := GetCompAt(X, Y);
    if (FDragTargetComp <> Comp) then
    begin
      Gap := GetGapComp(FDragSourceComp, Comp);
      if Gap <= 0 then
      begin
        MinComp := GetDragMinComp(FDragSourceComp);
        if (MinComp <> nil) and (MinComp.Index + Gap >= 0) then
        begin
          for I := 0 to DragTracks.Count - 1 do
          begin
            Track := DragTracks[I];
            if FDragSourceComp.ClassType = Track.DragSourceComp.ClassType then
              if MoveDragComp(Track, Gap) then Moved := True;
          end;
        end;
      end
      else
      begin
        for I := 0 to DragTracks.Count - 1 do
        begin
          Track := DragTracks[I];
          if FDragSourceComp.ClassType = Track.DragSourceComp.ClassType then
            if MoveDragComp(Track, Gap) then Moved := True;
        end;
      end;
      FDragTargetComp := Comp;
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

      FDragImage.SetDragImage(0, HotSpotX, Y - FDragOrgRect.Top);
      F := GetFrameNumberFromXPos(X);
      if X <= SideBarWidth + HotSpotX then FDragImage.BeginDrag(Handle, SideBarWidth + HotSpotX + 1, Y)
      else FDragImage.BeginDrag(Handle, GetXPosFromFrameNumber(F), Y);
//      FDragHotSpotX := 0;
//      FDragSaveHotSpotX := 0;
    end;

    // 드래깅시 트랙과 근접시 자동 이동 처리
    // Left -> Right
    if (X >= SideBarWidth + FDragImage.GetHotSpot.X) and (X > FDragTargetPoint.X) then
    begin
      if (FDragHotSpotX = 0) or (X - FDragHotSpotX > HeaderProperty.FrameGap) then
      begin
        DrawDragLinePrev;
        if FDragHotSpotX > 0 then
          FDragTargetPoint := Point(FDragHotSpotX, Y);
        FDragHotSpotX := 0;
        for I := 0 to DragTracks.Count - 1 do
        begin
          Track := DragTracks[I];

          DoDragSplitterRight(Track);
          if FDragHotSpotX > 0 then break;

          for J := 0 to VideoCount - 1 do
          begin
            Comp := VideoCompositions[J];
            for K := 0 to Comp.Tracks.Count - 1 do
            begin
//              if not Comp.Tracks[K].Selected then
              DoDragTrackRight(Track, Comp.Tracks[K]);
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;
          end;

          for J := 0 to AudioCount - 1 do
          begin
            Comp := AudioCompositions[J];
            for K := 0 to Comp.Tracks.Count - 1 do
            begin
//              if not Comp.Tracks[K].Selected then
              DoDragTrackRight(Track, Comp.Tracks[K]);
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;
          end;
        end;
      end;
//      else exit;
    end
    // Right -> Left
    else if (X >= SideBarWidth + FDragImage.GetHotSpot.X) and (X < FDragTargetPoint.X) then
    begin
      if (FDragHotSpotX = 0) or (FDragHotSpotX - X > HeaderProperty.FrameGap) then
      begin
        DrawDragLinePrev;
        if FDragHotSpotX > 0 then FDragTargetPoint := Point(FDragHotSpotX, Y);
        FDragHotSpotX := 0;
        for I := 0 to DragTracks.Count - 1 do
        begin
          Track := DragTracks[I];

          DoDragSplitterLeft(Track);
          if FDragHotSpotX > 0 then break;

          for J := 0 to VideoCount - 1 do
          begin
            Comp := VideoCompositions[J];
            for K := 0 to Comp.Tracks.Count - 1 do
            begin
//              if not Comp.Tracks[K].Selected then
              DoDragTrackLeft(Track, Comp.Tracks[K]);
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;
          end;

          for J := 0 to AudioCount - 1 do
          begin
            Comp := AudioCompositions[J];
            for K := 0 to Comp.Tracks.Count - 1 do
            begin
//              if not Comp.Tracks[K].Selected then
              DoDragTrackLeft(Track, Comp.Tracks[K]);
              if FDragHotSpotX > 0 then break;
            end;
            if FDragHotSpotX > 0 then break;
          end;
        end;
      end;
//      else exit;
    end;

{    if X >= FDragImage.GetHotSpot.X then }
//    else F := 1;
    if FDragHotSpotX <= 0 then
    begin
      if X <= SideBarWidth + FDragImage.GetHotSpot.X then F := GetFrameNumberFromXPos(SideBarWidth + FDragImage.GetHotSpot.X) //FDragImage.DragMove(SideBarWidth + FDragImage.GetHotSpot.X + 1, FDragOrgRect.Top + FDragImage.GetHotSpot.Y)
      else F := GetFrameNumberFromXPos(X);//FDragImage.DragMove(GetXPosFromFrameNumber(F), FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      FDragImage.DragMove(GetXPosFromFrameNumber(F), FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      MovingFrames := F - GetFrameNumberFromXPos(FDragSourcePoint.X);
      for I := 0 to DragTracks.Count - 1 do
      begin
        DragTrack := DragTracks[I];
        DragTrack.FDragInPoint   := DragTrack.InPoint + MovingFrames;
        DragTrack.FDragOutPoint  := DragTrack.OutPoint + MovingFrames;

        if DragTrack.FDragInPoint < 0 then
        begin
          DragTrack.FDragInPoint  := 0;
          DragTrack.FDragOutPoint := DragTrack.FDragInPoint + DragTrack.Duration;
        end;
      end;
    GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(F);
//      GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(MovingFrames);
//     GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(MovingFrames);
    end
    else //if (FDragSaveHotSpotX <> FDragHotSpotX) then
    begin
      // DragMove를 2번 해줘야 맨 왼쪽의 라인이 겹치지 않음
      if FDragHotSpotX <= SideBarWidth + FDragImage.GetHotSpot.X then
      begin
        FDragImage.DragMove(SideBarWidth + FDragImage.GetHotSpot.X + 1, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
  //      FDragPos := SideBarWidth + 1;
      end
      else FDragImage.DragMove(FDragHotSpotX, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      DrawDragLineNext;
      if FDragHotSpotX <= SideBarWidth + FDragImage.GetHotSpot.X then FDragImage.DragMove(SideBarWidth + FDragImage.GetHotSpot.X + 1, FDragOrgRect.Top + FDragImage.GetHotSpot.Y)
      else FDragImage.DragMove(FDragHotSpotX, FDragOrgRect.Top + FDragImage.GetHotSpot.Y);
      for I := 0 to DragTracks.Count - 1 do
      begin
        DragTrack := DragTracks[I];
        DragTrack.FDragInPoint   := DragTrack.InPoint + FDragFrames;
        DragTrack.FDragOutPoint  := DragTrack.OutPoint + FDragFrames;

        if DragTrack.FDragInPoint < 0 then
        begin
          DragTrack.FDragInPoint  := 0;
          DragTrack.FDragOutPoint := DragTrack.FDragInPoint + DragTrack.Duration;
        end;
      end;
//      GetParentForm(Self).Caption := IntToStr(X) + ' : ' + IntToStr(FDragFrames);
//      GetParentForm(Self).Caption := IntToStr(FrameNumber) + ' : ' + IntToStr(DragTrack.FDragOutPoint) + ' : ' + IntToStr(FDragHotSpotX);
      FDragSaveHotSpotX := FDragHotSpotX;
    end;
    FDragTargetPoint := Point(X, Y);
  end
  else
  begin
    DrawDragLinePrev;
    FDragImage.HideDragImage;
  end;
//  GetParentForm(Self).Caption := IntToStr(FDragHotSpotX);
end;

procedure TWMTimeLine.DoDragDrop(Source: TObject; X, Y: Integer);
var
  I, J: Integer;
  MovingFrames, Dur: Integer;
  TargetTrack, SubTrack, DragTrack: TTLTrack;
  R: TRect;
  Comp: TTLComposition;
begin
  // 드래그한 In/Out point 계산
//  MovingFrames := GetFrameNumberFromXPos(X) - GetFrameNumberFromXPos(FDragSourcePoint.X);
  for I := 0 to DragTracks.Count - 1 do
  begin
    DragTrack := DragTracks[I];
    Dur := DragTrack.Duration;

    DragTrack.InPoint   := DragTrack.FDragInPoint;// + MovingFrames;
    DragTrack.OutPoint  := DragTrack.InPoint + Dur;
//  GetParentForm(Self).Caption := IntToStr(FrameNumber) + ' : ' + IntToStr(DragTrack.InPoint) + ' : ' + IntToStr(DragTrack.OutPoint);
  end;

  // 선택된 Video 트랙 삭제
  for I := 0 to VideoCompositionList.Count - 1 do
    for J := VideoCompositions[I].Tracks.Count - 1 downto 0 do
      if VideoCompositions[I].Tracks[J].Selected then VideoCompositions[I].Tracks.Delete(J);

  // 선택된 Audio 트랙 삭제
  for I := 0 to AudioCompositionList.Count - 1 do
    for J := AudioCompositions[I].Tracks.Count - 1 downto 0 do
      if AudioCompositions[I].Tracks[J].Selected then AudioCompositions[I].Tracks.Delete(J);

  // 드래그한 트랙 추가
  for I := 0 to DragTracks.Count - 1 do
  begin
    DragTrack := DragTracks[I];
    if (DragTrack.DragTargetComp <> nil) then
    begin
      // 드래그한 트랙에 원본 트랙이 존재할 경우 처리
      R := DragTrack.DragRect;
      for J := DragTrack.DragTargetComp.Tracks.Count - 1  downto 0 do
      begin
        TargetTrack := DragTrack.DragTargetComp.Tracks[J];
        if TrackInRect(TargetTrack, R) then
        begin
          // 드래그 트랙 영역안에 있으면 트랙 삭제
          if (DragTrack.InPoint <= TargetTrack.InPoint) and
             (DragTrack.OutPoint >= TargetTrack.OutPoint) then
             TargetTrack.Free
          // 드래그 트랙이 트랙 영역안에 있으면 분리
          else if (DragTrack.InPoint > TargetTrack.InPoint) and
                  (DragTrack.OutPoint < TargetTrack.OutPoint) then
          begin
            SubTrack := DragTrack.DragTargetComp.Tracks.Add;
            SubTrack.Assign(TargetTrack);

            TargetTrack.OutPoint := DragTrack.InPoint;
            SubTrack.InPoint := DragTrack.OutPoint;
          end
          else if (DragTrack.InPoint > TargetTrack.InPoint) and
                  (DragTrack.InPoint < TargetTrack.OutPoint) then
            TargetTrack.OutPoint := DragTrack.InPoint
          else if (DragTrack.OutPoint < TargetTrack.OutPoint) and
                  (DragTrack.OutPoint > TargetTrack.InPoint) then
            TargetTrack.InPoint := DragTrack.OutPoint;
        end;
      end;

      SubTrack := DragTrack.DragTargetComp.Tracks.Add;
      SubTrack.Assign(DragTrack);
      SubTrack.DragSourceComp   := DragTrack.DragTargetComp;
      SubTrack.DragTargetComp   := DragTrack.DragTargetComp;
      SubTrack.DragTargetIndex  := DragTrack.DragTargetComp.Index;
    end
    else
    begin
      Comp := nil;
      // 드래그한 Composition이 nil 이면 새로운 Composition 생성
      if DragTrack.TrackType = ttVideo then
        if DragTrack.DragTargetIndex > VideoCount - 1 then
          Comp := AddVideoComp
        else Comp := VideoCompositions[DragTrack.DragTargetIndex]
      else if DragTrack.TrackType = ttAudio then
        if DragTrack.DragTargetIndex > AudioCount - 1 then
          Comp := AddAudioComp
        else Comp := AudioCompositions[DragTrack.DragTargetIndex];

      if Comp <> nil then
      begin
        Comp.ViewStyle := vsCaption;
        SubTrack := Comp.Tracks.Add;
        SubTrack.Assign(DragTrack);
        SubTrack.DragSourceComp   := Comp;
        SubTrack.DragTargetComp   := Comp;
        SubTrack.DragTargetIndex  := Comp.Index;
      end;
    end;
  end;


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

procedure TWMTimeLine.AllocateLineDC;
begin
//  if FLineDC = 0 then
    FLineDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);
//      or DCX_LOCKWINDOWUPDATE);

  if FBrush = nil then
  begin
    FBrush := TBrush.Create;
    FBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FBrush.Bitmap := AllocPatternBitmap(clBlack, clGray);
//{$ENDIF}
//{$IFDEF LINUX}
    FBrush.Color := clGray;
//{$ENDIF}
  end;
  FPrevBrush := SelectObject(FLineDC, FBrush.Handle);

  FSplitDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if FRailBrush = nil then
  begin
    FRailBrush := TBrush.Create;
    FRailBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FHeaderProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FRailBrush.Color := clRed;
//{$ENDIF}
  end;
  FRailPrevBrush := SelectObject(FSplitDC, FRailBrush.Handle);

  FMarkDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if FMarkBrush = nil then
  begin
    FMarkBrush := TBrush.Create;
    FMarkBrush.Color := clBtnFace;
    FMarkBrush.Style := bsDiagCross;
//{$IFDEF MSWINDOWS}
//    FMarkBrush.Bitmap := AllocPatternBitmap(clBlack, clGray);
//{$ENDIF}
//{$IFDEF LINUX}
    FMarkBrush.Color := cl3DDkShadow;
//{$ENDIF}
  end;
  FMarkPrevBrush := SelectObject(FMarkDC, FMarkBrush.Handle);

  FRectangleDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS
    or DCX_LOCKWINDOWUPDATE);

  if FRectangleBrush = nil then
  begin
    FRectangleBrush := TBrush.Create;
//    FRectangleBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FHeaderProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FRectangleBrush.Style := bsClear;
    FRectangleBrush.Color := clGray;
//{$ENDIF}
  end;
  FRectanglePrevBrush := SelectObject(FRectangleDC, FRectangleBrush.Handle);

  FDragDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);

  if FDragBrush = nil then
  begin
    FDragBrush := TBrush.Create;
//    FRectangleBrush.Color := clBtnFace;
//{$IFDEF MSWINDOWS}
//    FRailBrush.Bitmap := FHeaderProperty.FRailImage.Bitmap;
//{$ENDIF}
//{$IFDEF LINUX}
    FDragBrush.Color := clBlack;
//{$ENDIF}
  end;
  FDragPrevBrush := SelectObject(FDragDC, FDragBrush.Handle);

  FMarkCanvas := TCanvas.Create;
  FMarkCanvas.Handle := FMarkDC;

  FLineBitmap := TBitmap.Create;
  FRailBitmap := TBitmap.Create;
  FSplitBitmap := TBitmap.Create;
  FMarkBitmap := TBitmap.Create;
  FDragBitmap := TBitmap.Create;
end;

{procedure TWMTimeLine.DrawLine;
var
  P: TPoint;
begin
//  AllocateLineDC;
  try
//  ReleaseLineDC;
//  FLineVisible := not FLineVisible;
//  P := Point(Left, Top);
//  if Align in [alLeft, alRight] then
    P.Y := 0;
    P.X := FSplit;// else
//    P.Y := Top + 2;
  with P do PatBlt(FLineDC, X, Y, 1, FHeader.Height, PATINVERT);


  finally
//  ReleaseLineDC;
  end;
end; }

procedure TWMTimeLine.DrawLinePrev;
var
  P: TPoint;
  R: TRect;
begin
  if not FLineDraw then exit;

  if FLineDC = 0 then exit;
  if FLineBitmap = nil then exit;

    P.Y := 0;
    P.X := FSplit;// else
  BitBlt(FLineDC, P.X, P.Y, 1, FHeaderProperty.HeaderHeight, FLineBitmap.Canvas.Handle, 0, 0, SRCCOPY);
{  R.Left := P.X;
  R.Top  := 1;
  R.Right := P.X+1;
  R.Bottom := Header.Height - 1;
  InvalidateRect(Header.Handle, @r, True); }
  FLineDraw := False;
end;

procedure TWMTimeLine.DrawLineNext;
var
  P: TPoint;
begin
  if FLineDraw then exit;
  if FLineDC = 0 then exit;
  if FLineBitmap = nil then exit;

    P.Y := 0;
    P.X := FSplit;// else
  FLineBitmap.Width := 1;
  FLineBitmap.Height := FHeaderProperty.HeaderHeight;
  BitBlt(FLineBitmap.Canvas.HAndle,0, 0, FLineBitmap.Width, FLineBitmap.Height, Header.Canvas.Handle, P.X, P.Y, SRCCOPY);
  with P do PatBlt(FLineDC, X, Y, 1, FHeaderProperty.HeaderHeight, PATCOPY);
  FLineDraw := True;
end;

procedure TWMTimeLine.DrawRailPrev;
var
  P: TPoint;
  X, iPos: Integer;
begin
  if not FRailDraw then exit;

  if FSplitDC = 0 then exit;
  if FRailBitmap = nil then exit;
  if FSplitBitmap = nil then exit;

    P.Y := FHeaderProperty.HeaderHeight;
    P.X := GetXPosFromFrameNumber(FrameNumber);

//    if P.X > FAudioGroup.ClientWidth - 1 then exit;
//    P.Y := Top + 2;
  with FHeaderProperty do
  begin
//  BitBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailBitmap.Canvas.Handle, 0, 0, SRCERASE);
  BitBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailBitmap.Canvas.Handle, 0, 0, SRCCOPY);
//  StretchBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailBitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCERASE);
//  StretchBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailBitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCCOPY);

//  BitBlt(FSplitDC, P.X, P.Y, 1, Height - P.Y, FSplitBitmap.Canvas.Handle, 0, 0, SRCERASE);
  BitBlt(FSplitDC, P.X, P.Y, 1, Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), FSplitBitmap.Canvas.Handle, 0, 0, SRCCOPY);
  end;
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, SRCERASE);
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATCOPY);

  FRailDraw := False;
end;

procedure TWMTimeLine.DrawRailNext;
var
  P: TPoint;
  X, iPos: Integer;
  MaskDC: HDC;
  Save: THandle;
begin
  if FRailDraw then exit;
  if FSplitDC = 0 then exit;
  if FRailBitmap = nil then exit;
  if FSplitBitmap = nil then exit;

    P.Y := FHeaderProperty.HeaderHeight;
    P.X := GetXPosFromFrameNumber(FrameNumber);

//    if P.X >= FAudioGroup.ClientWidth - 1 then exit;
//    P.Y := Top + 2;
  with FHeaderProperty do
  begin
  FRailBitmap.Width := FHeaderProperty.FRailImage.Width;
  FRailBitmap.Height := FHeaderProperty.FRailImage.Height;
  BitBlt(FRailBitmap.Canvas.HAndle,0, 0, FRailImage.Width, FRailImage.Height, Canvas.Handle, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, SRCCOPY);
//  BitBlt(FSplitDC,0, 0, FRailImage.Width, FRailImage.Height, FRailBitmap.Canvas.HAndle, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, SRCCOPY);

  Save := 0;
  MaskDC := 0;
  try
    MaskDC := CreateCompatibleDC(0);
    Save := SelectObject(MaskDC, FHeaderProperty.FRailImage.Bitmap.MaskHandle);
    FRailRect := Rect(P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, P.X + (FRailImage.Width div 2), P.Y);
    TransparentStretchBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, MaskDC, 0, 0);
{          TransparentStretchBlt(ACanvas.FHandle, Left, Top, Right - Left,
      Bottom - Top, Canvas.FHandle, 0, 0, FDIB.dsbm.bmWidth,
      FDIB.dsbm.bmHeight, MaskDC, 0, 0); }
  finally
    if Save <> 0 then SelectObject(MaskDC, Save);
    if MaskDC <> 0 then DeleteDC(MaskDC);
  end;

//  StretchBlt(FRailBitmap.Canvas.HAndle,0, 0, FRailImage.Width, FRailImage.Height, Canvas.Handle, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, SRCCOPY);
//  StretchBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCCOPY);

  FSplitBitmap.Width := 1;
  FSplitBitmap.Height := Height - P.Y;
  BitBlt(FSplitBitmap.Canvas.Handle,0, 0, 1, ClientHeight - P.Y - GetSystemMetrics(SM_CYHSCROLL), Canvas.Handle, P.X, P.Y, SRCCOPY);
//  MoveToEx(FSplitDC, P.X, P.Y, @P);
//  LineTo(FSplitDC, P.X, P.Y + Height);
    FSplitLineRect := Rect(P.X - 5, P.Y, P.X + 5, ClientHeight - GetSystemMetrics(SM_CYHSCROLL));
    if FSplitLineRect.Left < 1 then FSplitLineRect.Left := 1;
    if FSplitLineRect.Right > ClientWidth - 1 then FSplitLineRect.Right := ClientWidth - 1;
  with P do PatBlt(FSplitDC, X, Y, 1, ClientHeight - P.Y - GetSystemMetrics(SM_CYHSCROLL), PATCOPY);
//  BitBlt(FSplitDC, P.X, P.Y, 1, Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
  end;
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATCOPY);
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATINVERT);
  FRailDraw := True;
end;

procedure TWMTimeLine.DrawRailLinePrev;
var
  P: TPoint;
  X, iPos: Integer;
begin
    P.Y := FHeaderProperty.HeaderHeight;
    P.X := GetXPosFromFrameNumber(FrameNumber);
//    P.Y := Top + 2;
  with FHeaderProperty do
  begin

//  BitBlt(FSplitDC, P.X, P.Y, 1, Height - P.Y, FSplitBitmap.Canvas.Handle, 0, 0, SRCERASE);
  BitBlt(FSplitDC, P.X, P.Y, 1, Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), FSplitBitmap.Canvas.Handle, 0, 0, SRCCOPY);
  end;
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, SRCERASE);
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATCOPY);
end;

procedure TWMTimeLine.DrawRailLineNext;
var
  P: TPoint;
  X, iPos: Integer;
begin
    P.Y := FHeaderProperty.HeaderHeight;
    P.X := GetXPosFromFrameNumber(FrameNumber);
//    P.Y := Top + 2;
  with FHeaderProperty do
  begin

  FSplitBitmap.Width := 1;
  FSplitBitmap.Height := Height - P.Y;
  BitBlt(FSplitBitmap.Canvas.Handle,0, 0, 1, Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), Canvas.Handle, P.X, P.Y, SRCCOPY);
//  MoveToEx(FSplitDC, P.X, P.Y, @P);
//  LineTo(FSplitDC, P.X, P.Y + Height);
  with P do PatBlt(FSplitDC, X, Y, 1, ClientHeight - P.Y - GetSystemMetrics(SM_CYHSCROLL), PATCOPY);
//  BitBlt(FSplitDC, P.X, P.Y, 1, Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
  end;
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATCOPY);
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATINVERT);
end;

procedure TWMTimeLine.DrawRectangle;
var
  R, L: TRect;
  V: Integer;
begin
  if FRectangleDC = 0 then exit;

  R := Rectangle;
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
    if L.Top < HeaderProperty.HeaderHeight then
      L.Top := HeaderProperty.HeaderHeight;
    if L.Bottom > ClientHeight - GetSystemMetrics(SM_CYHSCROLL) then
      L.Bottom := ClientHeight - GetSystemMetrics(SM_CYHSCROLL);
    if L.Right >= ClientWidth - GetSystemMetrics(SM_CXVSCROLL) then
      L.Right := ClientWidth - GetSystemMetrics(SM_CXVSCROLL);
    if L.Left < 1 then
      L.Left := 1;

    if Top = Bottom then exit;
    if Left = Right then exit;

    // 윗줄
    if Top >= HeaderProperty.HeaderHeight then
    begin
      PatBlt(FRectangleDC, L.Left + 1, L.Top, L.Right - L.Left - 2, 1, PATINVERT);
    end;

    // 아랫줄
    if Bottom <= ClientHeight - GetSystemMetrics(SM_CYHSCROLL) then
    begin
      PatBlt(FRectangleDC, L.Left, L.Bottom - 1, L.Right - L.Left - 1, 1, PATINVERT);
    end;

    // 오른줄
    if Right < ClientWidth - GetSystemMetrics(SM_CXVSCROLL) then
    begin
      PatBlt(FRectangleDC, L.Right - 1, L.Top, 1, L.Bottom - L.Top - 1, PATINVERT);
    end;

    // 왼줄
    if Left >= 1 then
      PatBlt(FRectangleDC, L.Left, L.Top, 1, L.Bottom - L.Top - 1, PATINVERT);
  end;
end;

procedure TWMTimeLine.DrawDragLinePrev;
var
  P: TPoint;
  X, iPos: Integer;
begin
  if not FDragDraw then exit;

  if FDragDC = 0 then exit;
  if FDragBitmap = nil then exit;
  if FDragPos <= 0 then exit;
  if FDragPos > ClientWidth - GetSystemMetrics(SM_CXVSCROLL) then exit;

  P.Y := FHeaderProperty.HeaderHeight;
  P.X := FDragPos;

  BitBlt(FDragDC, P.X - (20 div 2), P.Y, 20, ClientHeight - P.Y - GetSystemMetrics(SM_CYHSCROLL), FDragBitmap.Canvas.Handle, 0, 0, SRCCOPY);

  FDragDraw := False;
end;

procedure TWMTimeLine.DrawDragLineNext;
var
  P: TPoint;
  I, J: Integer;
  Track: TTLTrack;
  R: TRect;
begin
  if FDragDraw then exit;

  if FDragDC = 0 then exit;
  if FDragBitmap = nil then exit;
  if FDragPos <= 0 then exit;
  if FDragPos > ClientWidth - GetSystemMetrics(SM_CXVSCROLL) then exit;

  P.Y := FHeaderProperty.HeaderHeight;
  P.X := FDragPos;

  FDragBitmap.Width   := 20;
  FDragBitmap.Height  := ClientHeight - GetSystemMetrics(SM_CYHSCROLL);
  BitBlt(FDragBitmap.Canvas.Handle, 0, 0, FDragBitmap.Width, FDragBitmap.Height, Canvas.Handle, P.X - (FDragBitmap.Width div 2), P.Y, SRCCOPY);

  PatBlt(FDragDC, P.X, P.Y, 1, ClientHeight - P.Y - GetSystemMetrics(SM_CYHSCROLL), PATCOPY);

  // Top line
  MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), P.Y, nil);
  LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), P.Y);

  // Video track
  for I := 0 to VideoCount - 1 do
  begin
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      R := Track.DisplayRect;

      if (R.Left = P.X) or (R.Right = P.X) then
      begin
        MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Top, nil);
        LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Top);

        MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Bottom, nil);
        LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Bottom);
      end;
    end;
  end;

  // Audio track
  for I := 0 to AudioCount - 1 do
  begin
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      R := Track.DisplayRect;

      if (R.Left = P.X) or (R.Right = P.X) then
      begin
        MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Top, nil);
        LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Top);

//        MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), R.Bottom, nil);
//        LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), R.Bottom);
      end;
    end;
  end;

  // Bottom line
  MoveToEx(FDragDC, P.X - (FDragBitmap.Width div 2), ClientHeight - GetSystemMetrics(SM_CYHSCROLL) - 1, nil);
  LineTo(FDragDC, P.X + (FDragBitmap.Width div 2), ClientHeight - GetSystemMetrics(SM_CYHSCROLL) - 1);

  FDragDraw := True;
end;

procedure TWMTimeLine.DrawMarkPrev;
var
  P: TPoint;
  X, Y: Integer;
  L, T, W, H: Integer;
begin
  if FMarkDC = 0 then exit;
  if FMarkBitmap = nil then exit;

//  if FMarkIn = 0 then exit;
//  if FMarkOut = 0 then exit;

//  FMarkIn := 0;
//  FMarkOut := 100;
  L := GetXPosFromFrameNumber(FMarkIn);
  if L < 0 then L := 0;
  W := GetXPosFromFrameNumber(FMarkOut) - L + 1;
//  if W > ClientWidth - GetSystemMetrics(SM_CXHSCROLL) then W := ClientWidth - GetSystemMetrics(SM_CXHSCROLL);
  T := 0;
  H := ClientHeight;

  if W <= 0 then exit;
  if H <= 0 then exit;

  BitBlt(FMarkDC, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCCOPY);
end;

procedure TWMTimeLine.DrawMarkNext;
var
  P: TPoint;
  X, Y: Integer;
  L, T, W, H: Integer;
  BlendFunction: TBlendFunction;
  Bitmap: TBitmap;
begin
  if FMarkDC = 0 then exit;
  if FMarkBitmap = nil then exit;

  if FMarkIn = FMarkOut then exit;
//  if FMarkIn = 0 then exit;
//  if FMarkOut = 0 then exit;

//  FMarkIn := 0;
//  FMarkOut := 100;
  L := GetXPosFromFrameNumber(FMarkIn);
  if L < 0 then L := 0;
  W := GetXPosFromFrameNumber(FMarkOut) - L + 1;
//  if W > ClientWidth - GetSystemMetrics(SM_CXHSCROLL) then W := ClientWidth - GetSystemMetrics(SM_CXHSCROLL);
  T := 0;
  H := ClientHeight -GetSystemMetrics(SM_CYHSCROLL);

  if W <= 0 then exit;
  if H <= 0 then exit;


  FMarkBitmap.Width := W;
  FMarkBitmap.Height := H;
  BitBlt(FMarkBitmap.Canvas.Handle, 0, 0, W, H, Canvas.Handle, L, T, SRCCOPY);

  Bitmap := TBitmap.Create;
  Bitmap.Width := W;
  Bitmap.Height := H;
  Bitmap.Canvas.Brush.Color := clNavy;
  Bitmap.Canvas.FillRect(Rect(0, 0, W, H));
          with BlendFunction do
          begin
    BlendOp := AC_SRC_OVER;
    BlendFlags := 0;
    AlphaFormat := AC_SRC_OVER;
    SourceConstantAlpha := $3A;

          end;
//  BitBlt(Bitmap, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCINVERT);
          Alphablend(FMarkDC, L, T, W, H,
                     Bitmap.Canvas.Handle, 0, 0, Bitmap.Width, Bitmap.Height, BlendFunction);
  Bitmap.Free;
//  FMarkCanvas.
//  AlphaBlend()
//  with P do PatBlt(FMarkDC, L, T, W, H, PATINVERT);
//  BitBlt(FMarkDC, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCCOPY);
//  BitBlt(FMarkDC, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, NOTSRCCOPY);
end;

procedure TWMTimeLine.ReleaseLineDC;
begin
  if FPrevBrush <> 0 then
    SelectObject(FLineDC, FPrevBrush);
  ReleaseDC(Handle, FLineDC);
  if FBrush <> nil then
  begin
    FBrush.Free;
    FBrush := nil;
  end;

  if FRailPrevBrush <> 0 then
    SelectObject(FSplitDC, FRailPrevBrush);
  ReleaseDC(Handle, FSplitDC);
  if FRailBrush <> nil then
  begin
    FRailBrush.Free;
    FRailBrush := nil;
  end;

  FMarkCanvas.Free;
  if FMarkPrevBrush <> 0 then
    SelectObject(FMarkDC, FMarkPrevBrush);
  ReleaseDC(Handle, FMarkDC);
  if FMarkBrush <> nil then
  begin
    FMarkBrush.Free;
    FMarkBrush := nil;
  end;

  if FRectanglePrevBrush <> 0 then
    SelectObject(FRectangleDC, FRectanglePrevBrush);
  ReleaseDC(Handle, FRectangleDC);
  if FRectangleBrush <> nil then
  begin
    FRectangleBrush.Free;
    FRectangleBrush := nil;
  end;

  if FDragPrevBrush <> 0 then
    SelectObject(FDragDC, FDragPrevBrush);
  ReleaseDC(Handle, FDragDC);
  if FDragBrush <> nil then
  begin
    FDragBrush.Free;
    FDragBrush := nil;
  end;

//  ReleaseDC(Handle, FMarkDC);

  FLineBitmap.Free;
  FRailBitmap.Free;
  FSplitBitmap.Free;
  FMarkBitmap.Free;
end;

function TWMTimeLine.GetFrameNumberFromXPos(X: Integer): Integer;
begin
  with FHeaderProperty do
  begin
    Result := Round((X - SideBarWidth + XScrollPos - 1) / (FrameGap / FrameSkip));
    if (Result < 0) then Result := 0;
  end;
end;

function TWMTimeLine.GetXPosFromFrameNumber(F: Integer): Integer;
begin
  with FHeaderProperty do
  begin
    Result := Round(F * (FrameGap / FrameSkip)) + SideBarWidth - XScrollPos + 1;
  end;
end;

procedure TWMTimeLine.ZoomToFit;
begin
  with FHeaderProperty do
  begin
//    DrawPrev;
//    FFrameCount := 100;
    FFrameGap := 7;
    FFrameStep := 15;
    FFrameSkip := Round((FFrameCount) / (FAudioGroup.ClientWidth - 2) * FFrameGap);
    if ((FAudioGroup.ClientWidth - 2) < ((FFrameCount div FFrameSkip) * FFrameGap)) then
    begin
      FFrameGap := Trunc((FAudioGroup.ClientWidth - 2) / (FFrameCount / FrameSkip));
    end;

    if FFrameSkip <= 1 then
    begin
      FFrameGap := (FAudioGroup.ClientWidth - 2) div FFrameCount;
      FFrameSkip := 1;
    end;
    UpdateScrollRange;
//    FHeader.DrawTime;
//    FControl.VideoCompositions[0].DrawPanel;
//    FControl.AudioCompositions[0].DrawPanel;
//    DrawNext;

    Invalidate;
//    FControl.UpdateScrollRange;
//    VideoCompositions[0].Paint;
//    AudioCompositions[0].Paint;
//    FHeader.Paint;
  end;
//  ShowMessage(IntToStr(GetFrameNumberFromXPos(ClientWidth - 1)));
end;

procedure TWMTimeLine.ViewSplitter;
var
  ScrollUnit: Integer;
  SplitPos, NewPos, DivPos: Integer;
begin
  with FAudioGroup, FHeaderProperty do
  begin
    SplitPos := Trunc(FFrameNumber / FrameSkip * FrameGap);
    if (FXScrollMax > 0) then //and not (InRange(SplitPos, FXScrollPos, FXScrollPos + ClientWidth - 4)) then
    begin
      ScrollUnit := FrameSkip * FrameGap;
      NewPos := SplitPos - (ClientWidth div 2);//(FFrameNumber div ScrollUnit) * ScrollUnit;
//      DivPos := ((NewPos div ClientWidth)) * ClientWidth;// + ((ClientWidth) div 2);
//      NewPos := NewPos - ((NewPos - DivPos) div 2);
//      NewPos := NewPos - (ScrollUnit div 2);
      if NewPos < FXScrollMin then NewPos := FXScrollMin;
      if NewPos > FXScrollMax then NewPos := FXScrollMax;
      SetScrollPos(Handle, SB_HORZ, NewPos, True);
      Perform(WM_HSCROLL, MakeLong(SB_THUMBPOSITION, NewPos), 0);
    end;
  end;
end;

procedure TWMTimeLine.TrackSeletedAll(Value: Boolean);
var
  I: Integer;
begin
  for I := 0 to VideoCompositionList.Count - 1 do
    VideoCompositions[I].SeletedAll(Value);

  for I := 0 to AudioCompositionList.Count - 1 do
    AudioCompositions[I].SeletedAll(Value);
end;

procedure TWMTimeLine.Initialize;
begin
  FFrameNumber := 0;
  FMarkIn := 0;
  FMarkOut := 0;
  Invalidate;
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

procedure TWMTimeLine.GradientFillRect(Orient: TGradientOrientation; Canvas: TCanvas; Rect: TRect;
                StarTColor, EndColor: TColor);
var
  Steps: Integer;
  StartR, StartG, StartB, EndR, EndG, EndB: Byte;
  CrrR, CrrG, CrrB: Double;
  IncR, IncG, incB: Double;
  I: Integer;
begin
  case Orient of
    grHrizontal: Steps := Rect.Right - Rect.Left;
    grVertical: Steps := Rect.Bottom - Rect.Top;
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
    case Orient of
      grHrizontal:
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

function TWMTimeLine.GetHitTestInfoAt(X, Y: Integer): TTLHitTests;
var
  I: Integer;
  P, C: TPoint;
  CompRect, ScrollRect: TRect;
begin
  Result := [];

  P := Point(X, Y);
  if PtInRect(FRailRect, P) then Include(Result, htRail);
  if PtInRect(FSplitLineRect, P) then Include(Result, htSplitLine);
  if PtInRect(Header.ClientRect, P) then Include(Result, htTimeLine);
  if PtInRect(FNowhereRect, P) then Include(Result, htNowhere);
  if PtInRect(VideoGroup.DisplayRect, P) then
  begin
    if P.X >= VideoGroup.DisplayRect.Right - GetSystemMetrics(SM_CXVSCROLL) then
      Include(Result, htVideoScroll)
    else
    begin
      for I := 0 to VideoCompositionList.Count - 1 do
        if PtInRect(VideoCompositions[I].DisplayRect, P) then
        begin
          Include(Result, htVideoComp);
          break;
        end;

      if not (htVideoComp in Result) then Include(Result, htVideoBlank);
    end;
  end
  else if PtInRect(AudioGroup.DisplayRect, P) then
  begin
    if P.X >= AudioGroup.DisplayRect.Right - GetSystemMetrics(SM_CXVSCROLL) then
      Include(Result, htAudioScroll)
    else if P.Y >= AudioGroup.DisplayRect.Bottom - GetSystemMetrics(SM_CYHSCROLL) then
      Include(Result, htHorzScroll)
    else
    begin
      for I := 0 to AudioCompositionList.Count - 1 do
        if PtInRect(AudioCompositions[I].DisplayRect, P) then
        begin
          Include(Result, htAudioComp);
          break;
        end;

      if not (htAudioComp in Result) then Include(Result, htAudioBlank);
    end;
  end;
  if (P.X < 0) then Include(Result, htToLeft);
  if (P.X > ClientWidth) then Include(Result, htToRight);
//  else


exit;
{    P := ClientToScreen(P);

    C := VideoGroup.ScreenToClient(P);
    CompRect := VideoGroup.ClientRect;
    if PtInRect(CompRect, C) then
    begin
      CompRect.Top := CompRect.Bottom - GetVideoSubHeight + 1;
      if PtInRect(CompRect, C) then Result := htVideoComp
      else Result := htVideoBlank;
    end
    else
    begin
      ScrollRect := CompRect;
      ScrollRect.Left := CompRect.Right + 1;
      ScrollRect.Right := CompRect.Right + GetSystemMetrics(SM_CXVSCROLL);
      if PtInRect(ScrollRect, C) then Result := htVideoScroll;
    end;

    C := AudioGroup.ScreenToClient(P);
    CompRect := AudioGroup.ClientRect;
    if PtInRect(CompRect, C) then
    begin
      CompRect.Bottom := CompRect.Top + GetAudioSubHeight + 1;
      if PtInRect(CompRect, C) then Result := htAudioComp
      else Result := htAudioBlank;
    end
    else
    begin
      ScrollRect := CompRect;
      ScrollRect.Left := CompRect.Right + 1;
      ScrollRect.Right := CompRect.Right + GetSystemMetrics(SM_CXVSCROLL);
      if PtInRect(ScrollRect, C) then Result := htAudioScroll;

      ScrollRect := CompRect;
      ScrollRect.Top := CompRect.Bottom + 1;
      ScrollRect.Bottom := CompRect.Bottom + GetSystemMetrics(SM_CYHSCROLL);
      if PtInRect(ScrollRect, C) then Result := htHorzScroll;
    end;
  end; }
end;

function TWMTimeLine.GetCompAt(X, Y: Integer): TTLComposition;
var
  P: TPoint;
  I: Integer;
  R: TRect;
  Track: TTLTrack;
begin
  Result := nil;

  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    if PtInRect(VideoCompositions[I].DisplayRect, Point(X, Y)) then
    begin
      Result := VideoCompositions[I];
      exit;
    end;
  end;

  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    if PtInRect(AudioCompositions[I].DisplayRect, Point(X, Y)) then
    begin
      Result := AudioCompositions[I];
      exit;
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

      if PtInRect(R, Point(P.X, P.Y)) then
      begin
        Result := VideoCompositions[I];
        exit;
      end;
    end;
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

      if PtInRect(R, Point(P.X, P.Y)) then
      begin
        Result := AudioCompositions[I];
        exit;
      end;
    end;
  end;
end;

function TWMTimeLine.MoveDragComp(ATrack: TTLTrack; ACount: Integer): Boolean;
var
  SourceComp, TargetComp: TTLComposition;
begin
  Result := False;
  if ATrack = nil then exit;
  if ATrack.DragSourceComp = nil then exit;

  SourceComp := ATrack.DragSourceComp;
  if SourceComp is TTLVideoComposition then
  begin
    if (SourceComp.Index >= 0) and (SourceComp.Index + ACount < VideoCount) then
    begin
      TargetComp := VideoCompositions[SourceComp.Index + ACount];
      if ATrack.DragTargetComp <> TargetComp then
      begin
        ATrack.DragTargetComp   := TargetComp;
        ATrack.DragTargetIndex  := TargetComp.Index;
        Result := True;
      end;
    end
    else
    begin
      ATrack.DragTargetComp   := nil;
      ATrack.DragTargetIndex  := -1;
      Result := True;
    end;
  end
  else if SourceComp is TTLAudioComposition then
  begin
    if (SourceComp.Index >= 0) and (SourceComp.Index + ACount < AudioCount) then
    begin
      TargetComp := AudioCompositions[SourceComp.Index + ACount];
      if ATrack.DragTargetComp <> AudioCompositions[SourceComp.Index + ACount] then
      begin
        ATrack.DragTargetComp   := TargetComp;
        ATrack.DragTargetIndex  := TargetComp.Index;
        Result := True;
      end;
    end
    else
    begin
      ATrack.DragTargetComp   := nil;
      ATrack.DragTargetIndex  := -1;
      Result := True;
    end;
  end;
end;

function TWMTimeLine.GetCompByTrack(ATrack: TTLTrack): TTLComposition;
var
  I, J: Integer;
begin
  Result := nil;

  for I := 0 to VideoCompositionList.Count - 1 do
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
      if ATrack = VideoCompositions[I].Tracks[J] then
      begin
        Result := VideoCompositions[I];
        exit;
      end;

  for I := 0 to AudioCompositionList.Count - 1 do
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
      if ATrack = AudioCompositions[I].Tracks[J] then
      begin
        Result := AudioCompositions[I];
        exit;
      end;
end;

function TWMTimeLine.GetDragMinComp(AComp: TTLComposition): TTLComposition;
var
  I: Integer;
  Track: TTLTrack;
begin
  Result := nil;
  if AComp = nil then exit;

  for I := 0 to DragTracks.Count - 1 do
  begin
    Track := DragTracks[I];
    if (Track.DragSourceComp <> nil) and (AComp.ClassType = Track.DragSourceComp.ClassType) then
    begin
      if Result = nil then Result := Track.DragSourceComp
      else if Result.Index > Track.DragSourceComp.Index then
        Result := Track.DragSourceComp;
    end;
  end;
end;

function TWMTimeLine.GetDragMaxComp(AComp: TTLComposition): TTLComposition;
var
  I: Integer;
  Track: TTLTrack;
begin
  Result := nil;
  if AComp = nil then exit;

  for I := 0 to DragTracks.Count - 1 do
  begin
    Track := DragTracks[I];
    if (Track.DragSourceComp <> nil) and (AComp.ClassType = Track.DragSourceComp.ClassType) then
    begin
      if Result = nil then Result := Track.DragSourceComp
      else if Result.Index < Track.DragSourceComp.Index then
        Result := Track.DragSourceComp;
    end;
  end;
end;

function TWMTimeLine.GetGapComp(ASrcComp, ADestComp: TTLComposition): Integer;
var
  SrcIndex, DestIndex: Integer;
begin
  Result := 0;
  if ASrcComp = nil then exit;

  SrcIndex := ASrcComp.Index;
  if ADestComp <> nil then DestIndex := ADestComp.Index
  else if (ASrcComp is TTLVideoComposition) then DestIndex := VideoCompositionList.Count
  else if (ASrcComp is TTLAudioComposition) then DestIndex := AudioCompositionList.Count;

  Result := DestIndex - SrcIndex;
end;

function TWMTimeLine.GetAudioGapComposition(SrcComposition, DestComposition: TTLComposition): Integer;
var
  SrcIndex, DestIndex: Integer;
begin
  Result := 0;
  if SrcComposition = nil then SrcIndex := 0
  else SrcIndex := AudioCompositionList.IndexOf(SrcComposition);

  if DestComposition = nil then DestIndex := AudioCompositionList.Count - 1
  else DestIndex := AudioCompositionList.IndexOf(DestComposition);

  Result := DestIndex - SrcIndex;
end;

function TWMTimeLine.GetTrackAt(X, Y: Integer): TTLTrack;
var
  P: TPoint;
  I, J: Integer;
  R: TRect;
  Track: TTLTrack;
begin
  Result := nil;

  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      if PtInRect(Track.DisplayRect, Point(X, Y)) then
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
      if PtInRect(Track.DisplayRect, Point(X, Y)) then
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

function TWMTimeLine.TrackInRect(ATrack: TTLTrack; ARect: TRect): Boolean;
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

function TWMTimeLine.GetSelectedTracks: TTLTracks;
var
  I, J: Integer;
  Track, SelectedTrack: TTLTrack;
begin
  FSelectedTracks.Clear;
  for I := 0 to VideoCompositionList.Count - 1 do
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      if Track.Selected then
      begin
        SelectedTrack := TTLTrack.Create(FSelectedTracks);
        SelectedTrack.Assign(Track);
      end;
    end;

  for I := 0 to AudioCompositionList.Count - 1 do
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      if Track.Selected then
      begin
        SelectedTrack := TTLTrack.Create(FSelectedTracks);;
        SelectedTrack.Assign(Track);
      end;
    end;
  Result := FSelectedTracks;
end;

procedure TWMTimeLine.SetSelectedTracks(Value: TTLTracks);
begin
  FSelectedTracks.Assign(Value);
end;

procedure TWMTimeLine.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  SplitPos: Integer;
  P: TPoint;
  I, J, V, InXPos, OutXPos: Integer;
  R: TRect;
  VTrack: TTLTrack;
  ATrack: TTLTrack;
  NewSelected: TTLTrack;
  HitTests: TTLHitTests;
begin
  inherited MouseDown(Button, Shift, X, Y);
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseDown');
  HitTests := GetHitTestInfoAt(X, Y);
  if Button = mbLeft then
  begin
{    SetFocus;
    SplitPos := GetXPosFromFrameNumber(FrameNumber);

    GetCursorPos(P);
    P := FAudioGroup.ScreenToClient(P);
    if InRange(P.X, 1, FAudioGroup.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then
    begin
      FInSplitter := True;

      DrawLinePrev;
      DrawRailPrev;
      FFrameNumber := GetFrameNumberFromXPos(X);
      DrawRailNext;
    end  }
    if (htSplitLine in HitTests) or
       (htRail in HitTests) then
    begin
      FInSplitter := True;

      DrawLinePrev;
//      DrawRailPrev;
//      FFrameNumber := GetFrameNumberFromXPos(X);
//      DrawRailNext;
    end
    else if (htVideoBlank in HitTests) or
            (htVideoComp in HitTests) or
            (htAudioBlank in HitTests) or
            (htAudioComp in HitTests) then
    begin
      // Track select checking
      NewSelected := GetTrackAt(X, Y);
      if NewSelected <> nil then
      begin
        if NewSelected.Composition.Locking then
        begin
          TrackSeletedAll(False);
          FCanRectangle := True;
          exit;
        end;
        if not (ssShift in Shift) then
        begin
          if not NewSelected.Selected then TrackSeletedAll(False);
          NewSelected.Composition.SelectedTrack := NewSelected;
        end
        else
        begin
          if NewSelected.Selected then
          begin
            NewSelected.Selected := False;
          end
          else NewSelected.Composition.SelectedTrack := NewSelected;
        end;
        FCanRectangle := False;

//        BeginDrag(False);
      end
      else
      begin
        TrackSeletedAll(False);
        FCanRectangle := True;
      end;
{      // Video track
      for I := 0 to VideoCount - 1 do
      begin
        NewSelected := VideoCompositions[I].GetTrackAt(X, Y);
        if NewSelected <> nil then
        begin
          if not (ssShift in Shift) then
          begin
            VideoCompositions[I].SelectedTrack := nil;
            VideoCompositions[I].SelectedTrack := NewSelected;
          end
          else
          begin
            if NewSelected.Selected then
            begin
              NewSelected.Selected := False;
            end
            else VideoCompositions[I].SelectedTrack := NewSelected;
          end;
        end
        else
        begin
          VideoCompositions[I].SelectedTrack := NewSelected;
        end;
      end; }
    end;


//    FInSplitter := True;
//  AllocateLineDC;
//      DrawLine;
  end;
end;

procedure TWMTimeLine.MouseMove(Shift: TShiftState; X, Y: Integer);
//const
//  HitTestValues: array[htVideoBlank.. htNowhere] of String = ('VideoBlank', 'AudioBlank', 'VideoComp', 'AudioComp', 'VideoScroll', 'AudioScroll',
//  'HorzScrol', 'TimeLine', 'Rail', 'SplitLine', 'Nowhere');
var
  NewSplit, F: Integer;
  NewSize, Split: Integer;
  SplitPos: Integer;
  P: TPoint;
  I, J, V: Integer;
  R, T: TRect;
  Track: TTLTrack;
  HitTests: TTLHitTests;
  NewSelected: TTLTrack;
begin
  inherited MouseMove(Shift, X, Y);
  HitTests := GetHitTestInfoAt(X, Y);

//  GetParentForm(Self).Caption := IntToStr(GetFrameNumberFromXPos(X));
//  GetParentForm(Self).Caption := HitTestValues[H];
//  GetParentForm(Self).Caption := IntToStr(X) + ': ' + IntToStr(Y);
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseMove');
//  GetParentForm(Self).Caption := IntToStr(GetFrameNumberFromXPos(X));
//    if not FIsSplit then  exit;
//  if csLoading in ComponentState then exit;


  if FInSplitter then
  begin
    if (ssLeft in Shift) then
    begin
//      if InRange(X, 1, FAudioGroup.ClientWidth - 1) then
      begin
        if X < SideBarWidth then
          F := GetFrameNumberFromXPos(SideBarWidth)
        else if X > AudioGroup.ClientWidth + SideBarWidth then
          F := GetFrameNumberFromXPos(AudioGroup.ClientWidth + SideBarWidth)
        else F := GetFrameNumberFromXPos(X);

        if FFrameNumber <> F then
        begin
        if FIsSplit then DrawRailPrev;
          FFrameNumber := F;

        if FIsSplit then DrawRailNext;
        FIsSplit := True;

        if Assigned(FOnFrameNumberChangedEvent) then FOnFrameNumberChangedEvent(Self, FFrameNumber);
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
      DrawLineNext;
      FInSplitter := False;
    end;
  end
  else
  begin
    if (ssLeft in Shift) then
    begin
      if FCanRectangle then
      begin
        if IsRectangle then
        begin
          DrawRectangle;
          Rectangle := Rect(Rectangle.Left, Rectangle.Top, X, Y);
        end
        else
        begin
          FIsRectangle := True;
          Rectangle := Rect(X, Y, X, Y);
          Screen.Cursor := crCross;
        end;

        DrawRectangle;

        // Checking selected
        R := Rectangle;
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

        for I := 0 to VideoCompositionList.Count - 1 do
        begin
          if VideoCompositions[I].Locking then Continue;
          T := VideoCompositions[I].DisplayRect;// ClientRect;
//          T.TopLeft := VideoCompositions[I].ClientToScreen(T.TopLeft);
//          T.BottomRight := VideoCompositions[I].ClientToScreen(T.BottomRight);

//          T.TopLeft := ScreenToClient(T.TopLeft);
//          T.BottomRight := ScreenToClient(T.BottomRight);

          for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
          begin
            Track := VideoCompositions[I].Tracks[J];

{            T.Left  := GetXPosFromFrameNumber(Track.InPoint);
            T.Right := GetXPosFromFrameNumber(Track.OutPoint);
            if ((InRange(R.Top, T.Top, T.Bottom) or InRange(R.Bottom, T.Top, T.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) or
                                                                                             InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) or
               ((InRange(T.Top, R.Top, R.Bottom) or InRange(T.Bottom, R.Top, R.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) or
                                                                                             InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) then
            begin
              Track.Selected := True;
            end
            else Track.Selected := False; }
            Track.Selected := TrackInRect(Track, R);
          end;
        end;

        for I := 0 to AudioCompositionList.Count - 1 do
        begin
          T := AudioCompositions[I].DisplayRect;// ClientRect;
//          T.TopLeft := AudioCompositions[I].ClientToScreen(T.TopLeft);
//          T.BottomRight := AudioCompositions[I].ClientToScreen(T.BottomRight);

//          T.TopLeft := ScreenToClient(T.TopLeft);
//          T.BottomRight := ScreenToClient(T.BottomRight);

          for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
          begin
            Track := AudioCompositions[I].Tracks[J];

{            T.Left  := GetXPosFromFrameNumber(Track.InPoint);
            T.Right := GetXPosFromFrameNumber(Track.OutPoint);
            if ((InRange(R.Top, T.Top, T.Bottom) or InRange(R.Bottom, T.Top, T.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) or
                                                                                             InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) or
               ((InRange(T.Top, R.Top, R.Bottom) or InRange(T.Bottom, R.Top, R.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) or
                                                                                             InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) then
            begin
              Track.Selected := True;
            end
            else Track.Selected := False;  }
            Track.Selected := TrackInRect(Track, R);
          end;
        end;

  {      for I := 0 to AudioCompositionList.Count - 1 do
        begin
          R := AudioCompositions[I].ClientRect;
          R.TopLeft := AudioCompositions[I].ClientToScreen(R.TopLeft);
          R.BottomRight := AudioCompositions[I].ClientToScreen(R.BottomRight);

          R.TopLeft := ScreenToClient(R.TopLeft);
          R.BottomRight := ScreenToClient(R.BottomRight);

          for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
          begin
            Track := AudioCompositions[I].Tracks[J];

            R.Left  := GetXPosFromFrameNumber(Track.InPoint);
            R.Right := GetXPosFromFrameNumber(Track.OutPoint);
            if InRange(X, R.Left, R.Right) and InRange(Y, R.Top, R.Bottom) then
            begin
              Result := Track;
              exit;
            end;
          end;
        end;



        // Video
        for I := 0 to VideoCount - 1 do
          for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
          begin
  //          VideoCompositions[I].SelectedTrack := nil;
            VTrack  := VideoCompositions[I].Tracks[J];
            InXPos  := GetXPosFromFrameNumber(VTrack.InPoint);
            OutXPos := GetXPosFromFrameNumber(VTrack.OutPoint);
            if ((InRange(VideoCompositions[I].Top, R.Top, R.Bottom)) or (InRange(VideoCompositions[I].Top + VideoCompositions[I].Height, R.Top, R.Bottom))) and
               ((InRange(InXPos, R.Left, R.Right)) or (InRange(OutXPos, R.Left, R.Right))) then
              VideoCompositions[I].SelectedTrack := VTrack
            else VTrack.Selected := False;
          end;
      end;
    end;       }
      end
      else
      begin
        NewSelected := GetTrackAt(X, Y);
        if NewSelected <> nil then
          BeginDrag(False);
//        else
//        DraggingTrack(X, Y);
      end;
    end
    else
    begin
{      SplitPos := GetXPosFromFrameNumber(FrameNumber);

      GetCursorPos(P);
      P := FAudioGroup.ScreenToClient(P);
      if InRange(P.X, 1, FAudioGroup.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then
        Screen.Cursor := crHSplit
      else Screen.Cursor := crDefault;  }
      if htSplitLine in HitTests then
        Screen.Cursor := crHSplit
      else Screen.Cursor := crDefault;
    end;
  end;

  NewSplit := X;
//  DrawLine;
//  if FSplit <> NewSplit then
  if FIsDrawComplete then
  begin
      if InRange(X, 0, ClientWidth - GetSystemMetrics(SM_CXVSCROLL) - 1) then
      begin
    if not FInSplitter then DrawLinePrev;
    FSplit := NewSplit;
  //  DrawLine;
    if not FInSplitter then DrawLineNext;
    end;
  end;

  if FInSplitter or FIsRectangle then
  begin
    if Assigned(FSplitThread) and (FSplitThread.Suspended) then FSplitThread.Resume;
//    if X > ClientWidth then
//      Perform(WM_HSCROLL, SB_LINERIGHT, 0);
      //SendMessage(Handle, SB_LINERIGHT, 0, 0);
{  end
  else
  begin
    if Assigned(FSplitThread) and not (FSplitThread.Suspended) then FSplitThread.Suspend; }
  end;

  exit;


  if not FInSplitter and (ssLeft in Shift) then
  begin
    GetCursorPos(P);
    P := ScreenToClient(P);
    if FIsRectangle then
    begin
      DrawRectangle;
      FRectangle := Rect(FRectangle.Left, FRectangle.Top, P.X, P.Y);
    end
    else
    begin
      FIsRectangle := True;
      FRectangle := Rect(P.X, P.Y, P.X, P.Y);
    end;

    DrawRectangle;
  end;

  if FInSplitter and not (ssLeft in Shift) then
  begin
    DrawLineNext;
    FInSplitter := False;
  end;

  if FInSplitter and (ssLeft in Shift) then
  begin
  if InRange(X, 1, FAudioGroup.ClientWidth - 1) then
  begin
      if FIsSplit then DrawRailPrev;
      FFrameNumber := GetFrameNumberFromXPos(X);
      if FIsSplit then DrawRailNext;
      FIsSplit := True;

    if Assigned(FOnFrameNumberChangedEvent) then
    begin
      FOnFrameNumberChangedEvent(Self, FFrameNumber);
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

  NewSplit := X;
//  DrawLine;
//  if FSplit <> NewSplit then
  if FIsDrawComplete then
  begin
  if not FInSplitter then DrawLinePrev;
  FSplit := x;
//  DrawLine;
  if not FInSplitter then DrawLineNext;
  end;

  if FInSplitter or FIsRectangle then
  begin
    if Assigned(FSplitThread) and (FSplitThread.Suspended) then FSplitThread.Resume;
//    if X > ClientWidth then
//      Perform(WM_HSCROLL, SB_LINERIGHT, 0);
      //SendMessage(Handle, SB_LINERIGHT, 0, 0);
  end
  else
  begin
    if Assigned(FSplitThread) and not (FSplitThread.Suspended) then FSplitThread.Suspend;
  end;
end;

procedure TWMTimeLine.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);

  if Button = mbLeft then
  begin
    if FIsRectangle then
    begin
      DrawRectangle;
      FCanRectangle := False;
      FIsRectangle := False;
    end;

    if FInSplitter then
    begin
      DrawLineNext;
      FInSplitter := False;
    end;

    if Assigned(FSplitThread) and not (FSplitThread.Suspended) then FSplitThread.Suspend;
  end;
  Screen.Cursor := crDefault;
end;

{ TTLHeaderProperty}

constructor TTLHeaderProperty.Create(ATimeLine: TWMTimeLine);
begin
  FTimeLine := ATimeLine;

  FHeaderHeight     := 32;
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

  FRailImage := TPicture.Create;
end;

destructor TTLHeaderProperty.Destroy;
begin
  FRailImage.Free;
  inherited;
end;

procedure TTLHeaderProperty.Assign(Source: TPersistent);
var
  TLHeaderProperty: TTLHeaderProperty;
begin
  if Source is TTLHeaderProperty then
  begin
    TLHeaderProperty := TTLHeaderProperty(Source);
    HeaderHeight := TLHeaderProperty.HeaderHeight;
    FrameCount := TLHeaderProperty.FrameCount;
    FrameRate := TLHeaderProperty.FrameRate;
    FrameStep := TLHeaderProperty.FrameStep;
    FrameGap := TLHeaderProperty.FrameGap;
    FrameSkip := TLHeaderProperty.FrameSkip;
    BarGap := TLHeaderProperty.BarGap;
    BarLarge := TLHeaderProperty.BarLarge;
    BarSmall := TLHeaderProperty.BarSmall;
    BarColor := TLHeaderProperty.BarColor;
    Color := TLHeaderProperty.Color;
    RailImage.Assign(TLHeaderProperty.RailImage);
  end
  else inherited Assign(Source);
end;

procedure TTLHeaderProperty.SetHeaderHeight(Value: Integer);
begin
  if FHeaderHeight <> Value then
  begin
    FHeaderHeight := Value;
    with TimeLine do Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
  end;
end;

procedure TTLHeaderProperty.SetFrameCount(Value: Integer);
begin
  if FFrameCount <> Value then
  begin
//    FControl.DrawPrev;
    FFrameCount := Value;
    TimeLine.UpdateScrollRange;
//    FControl.Header.DrawTime;
//    FControl.VideoCompositions[0].Paint;
   //FControl.AudioCompositions[0].Paint;
//    FControl.DrawNext;
    TimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameRate(Value: Double);
begin
  if FFrameRate <> Value then
  begin
//    FControl.DrawPrev;
    FFrameRate := Value;
    TimeLine.UpdateScrollRange;
//    FControl.Header.DrawTime;
//    FControl.VideoCompositions[0].Paint;
   //FControl.AudioCompositions[0].Paint;
//    FControl.DrawNext;
    TimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameStep(Value: Integer);
begin
  if FFrameStep  <> Value then
  begin
//    FControl.DrawPrev;
    FFrameStep  := Value;
    TimeLine.UpdateScrollRange;
//    FControl.Header.DrawTime;
//    FControl.VideoCompositions[0].Paint;
   //FControl.AudioCompositions[0].Paint;
//    FControl.DrawNext;
    TimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameGap(Value: Integer);
begin
  if FFrameGap  <> Value then
  begin
//    FControl.DrawPrev;
    FFrameGap  := Value;
    TimeLine.UpdateScrollRange;
//    FControl.Header.DrawTime;
//    FControl.VideoCompositions[0].Paint;
   //FControl.AudioCompositions[0].Paint;
//    FControl.DrawNext;
    TimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameSkip(Value: Integer);
begin
  if FFrameSkip  <> Value then
  begin
//    FControl.DrawPrev;
    FFrameSkip  := Value;
    TimeLine.UpdateScrollRange;
//    FControl.Header.DrawTime;
//    FControl.VideoCompositions[0].Paint;
   //FControl.AudioCompositions[0].Paint;
//    FControl.DrawNext;
    TimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarGap(Value: Integer);
begin
  if FBarGap  <> Value then
  begin
//    FControl.DrawPrev;
    FBarGap  := Value;
//    FControl.Header.DrawTime;
//    FControl.DrawNext;
    TimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarLarge(Value: Integer);
begin
  if FBarLarge  <> Value then
  begin
//    FControl.DrawPrev;
    FBarLarge  := Value;
//    FControl.Header.DrawTime;
//    FControl.DrawNext;
    TimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarSmall(Value: Integer);
begin
  if FBarSmall  <> Value then
  begin
//    FControl.DrawPrev;
    FBarSmall  := Value;
//    FControl.Header.DrawTime;
//    FControl.DrawNext;
    TimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarColor(Value: TColor);
begin
  if FBarColor <> Value then
  begin
//    FControl.DrawPrev;
    FBarColor := Value;
//    FControl.Header.DrawTime;
//    FControl.DrawNext;
    TimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    TimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetRailImage(Value: TPicture);
begin
//  DrawPrev;
  FRailImage.Assign(Value);
//  FControl.Header.DrawTime;
//  DrawNext;
  TimeLine.Invalidate;
end;

{ TTLHeader }

procedure TTLHeader.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  with Params do
  begin
//    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);
  end;
//  Params.ExStyle := Params.ExStyle or WS_EX_TRANSPARENT;
end; 

constructor TTLHeader.Create(ATimeLine: TWMTimeLine);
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
//  Height := AControl.HeaderProperty.Height;
//  Align := alTop;
//  inherited Create(AOwner);
//  FControl := AControl;

//  ControlStyle := [csOpaque];

//  ControlStyle := ControlStyle + [csNoStdEvents	];
//  DoubleBuffered := True;
end;

destructor TTLHeader.Destroy;
begin
  inherited Destroy;
end;

procedure TTLHeader.DrawTime;
var
  I: Integer;
  iLine, iStep, iPos, iLength: Integer;
  TC: String;
  P: TPoint;
  L, T, W, H, F: Integer;

  R: TRect;
  Bitmap, B: TBitmap;
  BlendFunction: TBlendFunction;
begin
  inherited;

//  FXScrollPos

  Bitmap := TBitmap.Create;
  Bitmap.Width := ClientWidth - TimeLine.SideBarWidth;// - GetSystemMetrics(SM_CXVSCROLL);
  Bitmap.Height := ClientHeight;
  with TimeLine.HeaderProperty, Bitmap do
  begin
  R := ClientRect;
  R.Right  := R.Right - GetSystemMetrics(SM_CXVSCROLL);
  R.Bottom := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
  Canvas.Brush.Color := $00797979;
  Canvas.FrameRect(R);

  R := ClientRect;
  R.Bottom := HeaderHeight;
  R.Right := R.Right;// - GetSystemMetrics(SM_CXVSCROLL);
  InflateRect(R, -1, -1);
    Canvas.Brush.Color := Color;
    Canvas.FillRect(R);
    TimeLine.GradientFillRect(grVertical, Canvas, Rect(R.Left, R.Top, R.Right, 10), Color, $00C3C3C3);

  if TimeLine.FMarkIn <> TimeLine.FMarkOut then
  begin
  L := TimeLine.GetXPosFromFrameNumber(TimeLine.FMarkIn) - TimeLine.SideBarWidth;
  if L < 0 then L := 0;
  W := TimeLine.GetXPosFromFrameNumber(TimeLine.FMarkOut) - TimeLine.SideBarWidth - L;
//  if W > ClientWidth - GetSystemMetrics(SM_CXHSCROLL) then W := ClientWidth - GetSystemMetrics(SM_CXHSCROLL);
  T := 0;
  H := TimeLine.HeaderProperty.HeaderHeight;

  if (W > 0) and (H > 0) then
  begin
    TimeLine.DrawLinePrev;


{  B := TBitmap.Create;
  B.Width := W;
  B.Height := H;
  B.Canvas.Brush.Color := clNavy;
  B.Canvas.FillRect(Rect(0, 0, W, H));
          with BlendFunction do
          begin
    BlendOp := AC_SRC_OVER;
    BlendFlags := 0;
    AlphaFormat := AC_SRC_OVER;
//    SourceConstantAlpha := $3A;
    SourceConstantAlpha := 25;

          end;
//  BitBlt(Bitmap, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCINVERT);
          Alphablend(Canvas.Handle, L, T, W, H,
                     B.Canvas.Handle, 0, 0, B.Width, B.Height, BlendFunction);
  B.Free;  }
  Canvas.Brush.Color := $00B9ADAD;
  Canvas.FillRect(Rect(L, T, L + W, T + H));
  end;
//  Canvas.FrameRect(Rect(L, T, L + W, T + H));
//  FMarkCanvas.
//  AlphaBlend()
//  with P do PatBlt(FMarkDC, L, T, W, H, PATINVERT);
//  BitBlt(FMarkDC, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCCOPY);
//  BitBlt(FMarkDC, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, NOTSRCCOPY);
end;
{  FControl.FMarkIn := 0;
  FControl.FMarkOut := 100;
  L := FControl.GetXPosFromFrameNumber(FControl.FMarkIn);
  if L < 0 then L := 0;
  W := FControl.GetXPosFromFrameNumber(FControl.FMarkOut) - L;
  T := 0;
  H := ClientHeight; }

//    Canvas.Brush.Color := $00BBAEA9;
//  Canvas.FillRect(Rect(L, T, W, H));

    Canvas.Pen.Color := BarColor;

    Canvas.Font := TimeLine.Font;

    iPos := TimeLine.SideBarWidth;
    I := TimeLine.GetFrameNumberFromXPos(TimeLine.SideBarWidth);

//    FScrollMax := (FFrameCount div FFrameSkip) * FFrameGap;
//    SetScrollRange(Handle, SB_HORZ, FScrollMin, FScrollMax, True);


    while (iPos <= ClientWidth - 1) do
  //  for I := 0 to FFrameCount - 1 do
    begin
      iPos := Trunc(I * (FrameGap / FrameSkip)) - TimeLine.FAudioGroup.FXScrollPos + 1;//// (I / FrameSkip) * FrameGap - FControl.FAudioGroup.FXScrollPos + 1;
      if {(I = FrameCount) or} (((I div FrameSkip) mod FrameStep) = 0) then
      begin
        TC := FrameToTimeCode(I + 1, FrameRate);

        SetBkMode(Canvas.Handle, Windows.TransParent);
//        SetBkColor(Canvas.Handle, TransParent);
        Canvas.TextOut(iPos - Canvas.TextWidth(TC) div 2 + 1, 2, TC);
        Canvas.MoveTo(iPos, BarGap);
        Canvas.LineTo(iPos, BarGap + BarLarge);
      end
      else
      begin
        Canvas.MoveTo(iPos, BarGap + BarLarge - BarSmall);
        Canvas.LineTo(iPos, BarGap + BarLarge);
      end;
      Inc(I, FrameSkip);
    end;

//    iPos := 0;
//    iPos := FControl.GetXPosFromFrameNumber(FControl.FrameNumber);
//    Canvas.Draw(iPos - (FRailImage.Width div 2), Height - FRailImage.Height, FRailImage.Graphic);
//    StretchBlt(FControl.FSplitDC, iPos - (FRailImage.Height div 2), Height - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCCOPY);
  InflateRect(R, 1, 1);
    Canvas.Brush.Color := $00797979;
  Canvas.FrameRect(R);


  if (W > 0) and (H > 0) then
  begin
  Canvas.Pen.Color := clBlack;
  if L > 0 then
  begin
    Canvas.MoveTo(L, T);
    Canvas.LineTo(L, T + H);
  end;
  if L + W < ClientWidth - 1 then
  begin
    Canvas.MoveTo(L + W, T);
    Canvas.LineTo(L + W, T + H);
  end;
  end;
  end;

  Canvas.Draw(TimeLine.SideBarWidth, 0, Bitmap);
  Bitmap.Free;

{  R := ClientRect;
  R.Left := 1;
  R.Top := TimeLine.FVideoGroup.Top + TimeLine.FVideoGroup.Height;
  R.Bottom := TimeLine.FAudioGroup.Top;
  Canvas.Brush.Color := $00797979;//$0097A3A5;
  Canvas.FillRect(R); }
end;

procedure TTLHeader.DrawRail;
var
  P: TPoint;
  A: Integer;
  MaskDC: HDC;
  Save: THandle;
begin
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add(Format('Paint Frame : %d', [FControl.FrameNumber]));


{    P.Y := 0;
    P.X := FControl.FSplit;// else
  if not FControl.FIsDrawRail then
  begin
  FControl.FLineBitmap.Width := 1;
  FControl.FLineBitmap.Height := FControl.FHeaderProperty.HeaderHeight;
  BitBlt(FControl.FLineBitmap.Canvas.HAndle,0, 0, FControl.FLineBitmap.Width, FControl.FLineBitmap.Height, FControl.Canvas.Handle, P.X, P.Y, SRCCOPY);
  end;
  with P do PatBlt(FControl.FLineDC, X, Y, 1, FControl.FHeaderProperty.HeaderHeight, PATCOPY);  }

    P.Y := TimeLine.FHeaderProperty.HeaderHeight;
    P.X := TimeLine.GetXPosFromFrameNumber(TimeLine.FrameNumber);
//    P.Y := Top + 2;
  with TimeLine.FHeaderProperty do
  begin
  if not TimeLine.FIsDrawRail then
  begin
    TimeLine.FRailBitmap.Width := FRailImage.Width;
  TimeLine.FRailBitmap.Height := FRailImage.Height;
  BitBlt(TimeLine.FRailBitmap.Canvas.HAndle,0, 0, FRailImage.Width, FRailImage.Height, TimeLine.Canvas.Handle, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, SRCCOPY);

  TimeLine.FSplitBitmap.Width := 1;
  TimeLine.FSplitBitmap.Height := TimeLine.Height - P.Y;
  BitBlt(TimeLine.FSplitBitmap.Canvas.Handle,0, 0, 1, TimeLine.Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), Canvas.Handle, P.X, P.Y, SRCCOPY);
  {if FControl.FIsClickActive then }TimeLine.FisDrawRail := True;
  end;
  Save := 0;
  MaskDC := 0;
  try
    MaskDC := CreateCompatibleDC(0);
    Save := SelectObject(MaskDC, FRailImage.Bitmap.MaskHandle);
    TimeLine.FRailRect := Rect(P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, P.X + (FRailImage.Width div 2), P.Y);
    TransparentStretchBlt(TimeLine.FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, MaskDC, 0, 0);
{          TransparentStretchBlt(ACanvas.FHandle, Left, Top, Right - Left,
      Bottom - Top, Canvas.FHandle, 0, 0, FDIB.dsbm.bmWidth,
      FDIB.dsbm.bmHeight, MaskDC, 0, 0); }
  finally
    if Save <> 0 then SelectObject(MaskDC, Save);
    if MaskDC <> 0 then DeleteDC(MaskDC);
  end;

//  BitBlt(FControl.FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, SRCCOPY);

    TimeLine.FSplitLineRect := Rect(P.X - 5, P.Y, P.X + 5, TimeLine.ClientHeight - GetSystemMetrics(SM_CYHSCROLL));
    if TimeLine.FSplitLineRect.Left < 1 then TimeLine.FSplitLineRect.Left := 1;
    if TimeLine.FSplitLineRect.Right > TimeLine.ClientWidth - 1 then TimeLine.FSplitLineRect.Right := TimeLine.ClientWidth - 1;
  with P do PatBlt(TimeLine.FSplitDC, X, Y, 1, TimeLine.ClientHeight - P.Y - GetSystemMetrics(SM_CYHSCROLL), PATCOPY);
  end;

  TimeLine.FRailDraw := True;
end;

procedure TTLHeader.Paint;
var
  I: Integer;
  iLine, iStep, iPos, iLength: Integer;
  TC: String;
  P: TPoint;
  F, NewSplit: Integer;
  R: TRect;

begin
//    GetParentForm(Self).Caption := 'Paint';
  inherited;
  R := ClientRect;
  R.Right  := TimeLine.SideBarWidth + 1;
  Canvas.Brush.Color := $00828C8E;
  Canvas.FrameRect(R);

{    Canvas.Pen.Color := $00828C8E;
    Canvas.MoveTo(R.Left, R.Top);
    Canvas.LineTo(R.Right, R.Top);
    Canvas.MoveTo(R.Left, R.Bottom - 1);
    Canvas.LineTo(R.Right, R.Bottom - 1);

    // Panel Fill Rect
    InflateRect(R, 0, -1);
    Canvas.Brush.Color := $00C2D2D4; }

  InflateRect(R, -1, -1);
  Canvas.Brush.Color := $00C2D2D4;
  Canvas.FillRect(R);

//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('Paint');
//  FControl.FIsSplit := False;

//  FXScrollPos
           DrawTime;
if TimeLine.FIsRectangle then TimeLine.DrawRectangle;
{      R := Canvas.ClipRect;
  P.X := FControl.GetXPosFromFrameNumber(FControl.FrameNumber);
  if InRange(P.X - FControl.HeaderProperty.RailImage.width div 2, R.Left, R.Right) or
     InRange(P.X + FControl.HeaderProperty.RailImage.width div 2, R.Left, R.Right) then
    begin
      FControl.FIsDrawRail := False;
    end
    else FControl.FIsDrawRail := True; }
      DrawRail;


{  GetCursorPos(P);
  P := ScreenToClient(P);

  if InRange(P.Y, ClientRect.Top, FControl.HeaderProperty.HeaderHeight - 1) then
  begin
    with FControl.HeaderProperty do
    begin
      NewSplit := FControl.GetXPosFromFrameNumber(FControl.GetFrameNumberFromXPos(P.X));
    end;
  end
  else NewSplit := P.X;

//  if FControl.FSplit <> NewSplit then
  begin
      if FControl.FSplit > 0 then
        FControl.DrawLinePrev;
  FControl.FSplit := NewSplit;
      FControl.DrawLineNext;
  end; }
//            FControl.DrawLineNext;
  TimeLine.FIsDrawComplete := True;
            exit;

{    P.Y := FControl.FHeaderProperty.HeaderHeight;
    P.X := FControl.GetXPosFromFrameNumber(FControl.FrameNumber);
//    P.Y := Top + 2;
  with FControl.FHeaderProperty do
  begin
  BitBlt(Canvas.Handle, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
  end; }
  if not (csDesigning in ComponentState) then
  begin
//  FControl.DrawMarkPrev;
//  FControl.DrawRailPrev;
{  GetCursorPos(P);
  P := ScreenToClient(P);
  FControl.FrameNumber := FControl.GetFrameNumberFromXPos(P.X); }

//  FControl.DrawRailNext;
//  FControl.DrawLinePrev;
//FControl.DrawLinePrev;
{    GetCursorPos(P);
  P := ScreenToClient(P);
  FControl.FSplit := P.X; }
//      FControl.DrawLineNext;
//  if not FControl.FIsSplit then
//  begin
{  FControl.DrawLinePrev;
  GetCursorPos(P);
  P := ScreenToClient(P);
  FControl.FSplit := P.X;
  FControl.DrawLineNext;  }
//  end
//  else
      R := Canvas.ClipRect;
  P.X := TimeLine.GetXPosFromFrameNumber(TimeLine.FrameNumber);
//  GetParentForm(Self).Caption := Format('%d, %d, %d, %d', [R.Left, R.Top, R.Right, R.Bottom]);
{  if InRange(P.X - FControl.HeaderProperty.RailImage.width div 2, R.Left, R.Right) or
     InRange(P.X + FControl.HeaderProperty.RailImage.width div 2, R.Left, R.Right) then  }
  begin
{    if (R.Left <> ClientRect.Left) or
       (R.Top <> ClientRect.Top) or
       (R.Right <> ClientRect.Right) or
       (R.Bottom <> ClientRect.Bottom) then
    begin
      FControl.DrawRailNExt;
    end;
      FControl.DrawRailPrev;  }
{    else if (R.Left = ClientRect.Left) and
       (R.Top = ClientRect.Top) and
       (R.Right = ClientRect.Right) and
       (R.Bottom = ClientRect.Bottom) then
    begin
      FControl.DrawRailNExt;
    end; }
//if not FControl.FIsSplit then FControl.DrawRailPrev;
//if not FControl.FIsSplit then  FControl.DrawRailNExt;
  end;
  P.X := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkIn);
  P.Y := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkOut);
//  GetParentForm(Self).Caption := Format('%d, %d, %d, %d', [R.Left, R.Top, R.Right, R.Bottom]);
  if InRange(P.X, R.Left, R.Right) or
     InRange(P.Y, R.Left, R.Right) then
  begin
{    if (R.Left <> ClientRect.Left) or
       (R.Top <> ClientRect.Top) or
       (R.Right <> ClientRect.Right) or
       (R.Bottom <> ClientRect.Bottom) then }
    begin
      TimeLine.DrawMarkPrev;
    end;
  TimeLine.DrawMarkNext;
  end;


  begin
    if not TimeLine.FInSplitter then
    begin
      R := Canvas.ClipRect;
  GetCursorPos(P);
  P := ScreenToClient(P);

  if InRange(P.Y, ClientRect.Top, ClientRect.Bottom) then
  begin
    with TimeLine.HeaderProperty do
    begin
      NewSplit := TimeLine.GetXPosFromFrameNumber(TimeLine.GetFrameNumberFromXPos(P.X));
    end;
  end
  else NewSplit := P.X;
//{    if FControl.FSplit <> NewSplit then} FControl.DrawLinePrev;
//    begin
//
  if InRange(NewSplit, R.Left, R.Right) then
  begin
    if (R.Left <> ClientRect.Left) or
       (R.Top <> ClientRect.Top) or
       (R.Right <> ClientRect.Right) or
       (R.Bottom <> ClientRect.Bottom) then
    begin
      TimeLine.DrawLinePrev;
    end;
//  FControl.FrameNumber := FControl.GetFrameNumberFromXPos(P.X);
  TimeLine.FSplit := NewSplit;
      TimeLine.DrawLineNext;
  end;
//  end;
    end;

{    if FControl.FInSplitter then
    begin
      GetCursorPos(P);
      P := ScreenToClient(P);
      if not (InRange(P.X, 0, ClientWidth)) or not (InRange(P.Y, 0, ClientHeight)) then
      FControl.DrawLine;
    end; }
//    FControl.DrawLine;
  end;
//  FControl.FIsSplit := True;
  GetCursorPos(P);
  P := ScreenToClient(P);
  if not InRange(P.X, 1, TimeLine.FAudioGroup.ClientWidth - 1) and (Screen.Cursor = crHSplit) then Screen.Cursor := CrDefault;
  end;
  exit;


end;

procedure TTLHeader.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  I: Integer;
  R: TRect;
begin
//  if GetParentForm(Self).Active then GetParentForm(Self).Caption := 'Active'
//  else GetParentForm(Self).Caption := 'Not Active';
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseDown1 ');
  inherited MouseDown(Button, Shift, X, Y);
      R := Canvas.ClipRect;
//    if not FControl.FIsSplit then  exit;
  if (Button = mbLeft) and (X < ClientWidth - 1) then
  begin
    SetFocus;
    TimeLine.FInSplitter := True;

    TimeLine.DrawLinePrev;
    {if FControl.FIsSplit then }TimeLine.DrawRailPrev;
    TimeLine.FFrameNumber := TimeLine.GetFrameNumberFromXPos(X);
    if Assigned(TimeLine.FOnFrameNumberChangedEvent) then
    begin
      TimeLine.FOnFrameNumberChangedEvent(TimeLine, TimeLine.FFrameNumber);
    end;

//              TForm1(GetParentForm(Self)).Memo1.Lines.Add(Format('MouseDown Frame : %d', [FControl.FrameNumber]));
//    Paint;
{    if FControl.FIsSplit then }TimeLine.DrawRailNext;
//    FControl.DrawLine;
//  AllocateLineDC;
//      DrawLine;
  end;
end;

procedure TTLHeader.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewSplit: Integer;
  F: Integer;
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
//    if not FControl.FIsSplit then  exit;
{  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseMove(Shift, P.X, P.Y);  }
  with TimeLine do
  begin
  if FInSplitter and not (ssLeft in Shift) then
  begin
    DrawLineNext;
    FInSplitter := False;
  end;

    if (ssLeft in Shift) and FInSplitter then
    begin
//  if InRange(X, 1, FAudioGroup.ClientWidth - 1) then
//  begin
//              GetParentForm(Self).Caption := 'Move';
    if Assigned(FSplitThread) then FSplitThread.Resume;
        if X < SideBarWidth then
          F := GetFrameNumberFromXPos(SideBarWidth)
        else if X > AudioGroup.ClientWidth + SideBarWidth then
          F := GetFrameNumberFromXPos(AudioGroup.ClientWidth + SideBarWidth)
        else F := GetFrameNumberFromXPos(X);
//      TimeLine.FFrameNumber := TimeLine.GetFrameNumberFromXPos(X);
//      RePaint;
    if TimeLine.FrameNumber <> F then
    begin
      TimeLine.FrameNumber := F;
      if TimeLine.FIsSplit then TimeLine.DrawRailPrev;
      if TimeLine.FIsSplit then TimeLine.DrawRailNext;
    TimeLine.FIsSplit := True;

    if Assigned(TimeLine.FOnFrameNumberChangedEvent) then
    begin
      TimeLine.FOnFrameNumberChangedEvent(TimeLine, TimeLine.FFrameNumber);
    end;
    end;
      NewSplit := GetXPosFromFrameNumber(GetFrameNumberFromXPos(X));
    FSplit := NewSplit;
//  end{
//  else ShowMessage('1')};
    end
    else if not (ssLeft in Shift) then
    begin
    Screen.Cursor := crDefault;
    if FIsDrawComplete then
    begin
    F := GetFrameNumberFromXPos(X);
    with HeaderProperty do
    begin
      NewSplit := GetXPosFromFrameNumber(GetFrameNumberFromXPos(X));
    end;
    if FSplit <> NewSplit then
    begin
    DrawLinePrev;

    FSplit := NewSplit;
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
end;

procedure TTLHeader.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  if Button = mbLeft then
//  if Assigned(FControl) then
  begin
    if TimeLine.FInSplitter then
      if InRange(X, 0, ClientWidth - 1) then
    TimeLine.DrawLineNext;
//    UpdateControlSize;
//    StopSizing;
//    ReleaseLineDC;
    TimeLine.FInSplitter := False;
    if Assigned(TimeLine.FSplitThread) then TimeLine.FSplitThread.Suspend;
  end;
end;

procedure TTLHeader.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  R: TRect;
begin
//  TForm1(GetParentForm(Self)).Memo1.Lines.Add('WM_ERASEBKGND');
{Canvas.Brush.Color := $00797979;
  R := ClientRect;
    R.Left := Width - GetSystemMetrics(SM_CXVSCROLL);

    FillRect(Message.DC, R, Canvas.Brush.Handle);  }
Canvas.Brush.Color := $00797979;
  R := ClientRect;
    R.Top := TimeLine.FVideoGroup.Top + TimeLine.FVideoGroup.Height;
    R.Bottom := TimeLine.FAudioGroup.Top;

    FillRect(Message.DC, R, Canvas.Brush.Handle);

    Message.Result := 0;

//    FControl.FIsDrawComplete := True;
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

{ TTLGroup }

constructor TTLGroup.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;

  FVScrollPos := 0;
end;

destructor TTLGroup.Destroy;
begin
  inherited Destroy;
end;

procedure TTLGroup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or WS_VSCROLL;
end;

procedure TTLGroup.Paint;
var
  R: TRect;
begin
  inherited;
  Canvas.Brush.Color := $0097A3A5;
//  Canvas.FrameRect(ClientRect);
//  Canvas.MoveTo(ClientRect);
end;

procedure TTLGroup.AdjustComposition;
begin
end;

procedure TTLGroup.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
var
  P: TPoint;
begin
  inherited DragOver(Source, X, Y, State, Accept);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.DragOver(Source, P.X, P.Y, State, Accept);
end;

function TTLGroup.GetDisplayRect: TRect;
begin
  Result := BoundsRect;
end;

procedure TTLGroup.WMVScroll(var Message: TWMVScroll);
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

  SetScrollPos(Handle, SB_VERT, NewPos, True);
  FVScrollPos := NewPos;
  AdjustComposition;
  TimeLine.Repaint;
  TimeLine.Invalidate;
end;

procedure TTLGroup.MouseDown(Button: TMouseButton; Shift: TShiftState;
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

procedure TTLGroup.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := TimeLine.ScreenToClient(P);
  TimeLine.MouseMove(Shift, P.X, P.Y);
end;

procedure TTLGroup.MouseUp(Button: TMouseButton; Shift: TShiftState;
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

procedure TTLGroup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
begin
  R := ClientRect;
{  Canvas.Pen.Color := $0097A3A5;
  Canvas.MoveTo(R.Left, R.Top);
  Canvas.LineTo(R.Right, R.Top); }

  Message.Result := 0;
end;

procedure TTLGroup.CMDrag(var Message: TCMDrag);
begin
  inherited;
  TimeLine.CMDrag(Message);
end;

{ TTLVideoGroup }

constructor TTLVideoGroup.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
end;

destructor TTLVideoGroup.Destroy;
begin
  inherited Destroy;
end;

procedure TTLVideoGroup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
end;

procedure TTLVideoGroup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
  I: Integer;
  Panel: TTLVideoComposition;
begin
  inherited;
  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if VideoCompositionList.Count > 0 then
      R.Bottom := VideoCompositions[VideoCompositionList.Count - 1].Top;

  Canvas.Brush.Color := $0097A3A5;
  Canvas.FillRect(R);
  Message.Result := 0;
end;

procedure TTLVideoGroup.Paint;
var
  R: TRect;
  I: Integer;
  Panel: TTLVideoComposition;
begin
  inherited;
{  R := ClientRect;
  InflateRect(R, -1, -1);
  Canvas.Brush.Color := $0097A3A5;
  for I := TimeLine.VideoCompositionList.Count - 1 downto 0 do
  begin
    Panel := TimeLine.VideoCompositionList[I];
    R.Bottom := Panel.Top + 1;
    Canvas.FillRect(R);

    R.Top := Panel.Top + Panel.Height - 1;
  end;  }
end;

procedure TTLVideoGroup.AdjustComposition;
var
  I: Integer;
  Panel: TTLVideoComposition;
  PanelTop, PanelHeight: Integer;
begin
  if TimeLine.VideoCompositionList.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoGroup.ClientHeight + FVideoCompositionList.Count - 1) div FVideoCompositionList.Count;
  if ClientHeight > TimeLine.GetVideoSubHeight then
    PanelTop := ClientHeight - VScrollPos - 1
  else PanelTop := TimeLine.GetVideoSubHeight - VScrollPos - 1;

  for I := 0 to TimeLine.VideoCompositionList.Count - 1 do
  begin
    Panel := TimeLine.VideoCompositions[I];
    Panel.Width := ClientWidth;
//    Panel.Height := PanelHeight;
    Panel.Left := 0;
    Panel.Top := PanelTop - Panel.Height + 1;// - I;
    PanelTop := Panel.Top;
//    Panel.Paint;
  end;
end;

{ TTLAudioGroup }

constructor TTLAudioGroup.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
end;

destructor TTLAudioGroup.Destroy;
begin
  inherited Destroy;
end;

procedure TTLAudioGroup.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or WS_HSCROLL;
end;

procedure TTLAudioGroup.Paint;
var
  R: TRect;
  I: Integer;
  Panel: TTLAudioComposition;
begin
  inherited;
{  R := ClientRect;
  InflateRect(R, -1, -1);
  Canvas.Brush.Color := $0097A3A5;
  for I := TimeLine.AudioCompositionList.Count - 1 downto 0 do
  begin
    Panel := TimeLine.AudioCompositionList[I];
    R.Top := Panel.Top + Panel.Height;
    Canvas.FillRect(R);

    R.Bottom := Panel.Top + 1;
  end; }
end;

procedure TTLAudioGroup.AdjustComposition;
var
  I: Integer;
  Panel: TTLAudioComposition;
  PanelTop, PanelHeight: Integer;
begin
  if TimeLine.AudioCompositionList.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoGroup.ClientHeight + FVideoCompositionList.Count - 1) div FVideoCompositionList.Count;
  PanelTop := -VScrollPos;

  for I := 0 to TimeLine.AudioCompositionList.Count - 1 do
  begin
    Panel := TimeLine.AudioCompositions[I];
    Panel.Width := ClientWidth;
//    Panel.Height := PanelHeight;
    Panel.Left := 0;
    Panel.Top := PanelTop;
    PanelTop := Panel.Top + Panel.Height - 1;// + I;
//    Panel.Paint;
  end;
end;

procedure TTLAudioGroup.WMHScroll(var Message: TWMHScroll);
begin
  inherited;
  TimeLine.WMHScroll(Message);
end;

procedure TTLAudioGroup.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  R: TRect;
  I: Integer;
  Panel: TTLVideoComposition;
begin
  inherited;
  R := ClientRect;
//  InflateRect(R, -1, -1);
  with TimeLine do
    if AudioCompositionList.Count > 0 then
      R.Top := AudioCompositions[AudioCompositionList.Count - 1].Top + AudioCompositions[AudioCompositionList.Count - 1].Height;

  Canvas.Brush.Color := $0097A3A5;
  Canvas.FillRect(R);
  Message.Result := 0;
end;

{ TTLTrack }

constructor TTLTrack.Create(ACollection: TCollection);
begin
  inherited Create(ACollection);

  FTrackType := ttVideo;

  FInPoint := 0;
  FOutPoint := 0;
  FDuration := 0;

  FOrgInPoint := 0;
  FOrgOutPoint := 0;
  FOrgDuration := 0;

  FSelected := False;

  FDragSourceComp   := nil;
  FDragTargetComp   := nil;
  FDragTargetIndex  := -1;
end;

destructor TTLTrack.Destroy;
begin
  inherited Destroy;
end;

procedure TTLTrack.Assign(Source: TPersistent);
begin
  if Source is TTLTrack then
  begin
    if Assigned(Collection) then Collection.BeginUpdate;
    try
      TrackType  := TTLTrack(Source).TrackType;

      InPoint   := TTLTrack(Source).InPoint;
      OutPoint  := TTLTrack(Source).OutPoint;
      Duration  := TTLTrack(Source).Duration;

      OrgInPoint   := TTLTrack(Source).OrgInPoint;
      OrgOutPoint  := TTLTrack(Source).OrgOutPoint;
      OrgDuration  := TTLTrack(Source).OrgDuration;

      FileName  := TTLTrack(Source).FileName;
      Selected  := TTLTrack(Source).Selected;

      DragSourceComp  := TTLTrack(Source).DragSourceComp;
      DragTargetComp  := TTLTrack(Source).DragTargetComp;
      DragTargetIndex := TTLTrack(Source).DragTargetIndex;

      FDragInPoint  := TTLTrack(Source).DragInPoint;
      FDragOutPoint := TTLTrack(Source).DragOutPoint;
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

function TTLTrack.GetDisplayRect: TRect;
var
  Comp: TTLComposition;
  GroupRect: TRect;
begin
  Comp := Composition;
  if Comp = nil then Comp := DragSourceComp;
  if Comp = nil then exit;

  Result := Comp.ClientRect;
  Result.TopLeft := Comp.ClientToScreen(Result.TopLeft);
  Result.BottomRight := Comp.ClientToScreen(Result.BottomRight);

  Result.TopLeft := Comp.TimeLine.ScreenToClient(Result.TopLeft);
  Result.BottomRight := Comp.TimeLine.ScreenToClient(Result.BottomRight);

  GroupRect := Comp.Group.DisplayRect;
  if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top;
  if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

  Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(InPoint);
  Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(OutPoint);
end;

function TTLTrack.GetDragRect: TRect;
var
  Comp: TTLComposition;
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
    if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top;
    if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

    Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(FDragInPoint);
    Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(FDragOutPoint);
  end
  else if DragSourceComp <> nil then
  begin
    with DragSourceComp.TimeLine do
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

        GroupRect := DragSourceComp.Group.DisplayRect;
        if Result.Top < GroupRect.Top then Result.Top := GroupRect.Top;
        if Result.Bottom > GroupRect.Bottom + 1 then Result.Bottom := GroupRect.Bottom + 1;

        Result.Left  := Comp.TimeLine.GetXPosFromFrameNumber(FDragInPoint);
        Result.Right := Comp.TimeLine.GetXPosFromFrameNumber(FDragOutPoint);
      end;
  end;
end;

procedure TTLTrack.SetInPoint(const Value: Integer);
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
    FDuration := FOutPoint - FInPoint;
    Changed(False);
  end;
end;

procedure TTLTrack.SetOutPoint(const Value: Integer);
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
    FDuration := FOutPoint - FInPoint;
    Changed(False);
  end;
end;

procedure TTLTrack.SetDuration(const Value: Integer);
begin
  if FDuration <> Value then
  begin
    FDuration := Value;
    Changed(False);
  end;
end;

procedure TTLTrack.SetFileName(const Value: String);
begin
  if FFileName <> Value then
  begin
    FFileName := Value;
    Changed(False);
  end;
end;

procedure TTLTrack.SetSelected(const Value: Boolean);
begin
  if FSelected <> Value then
  begin
    FSelected := Value;
    Changed(False);
  end;
end;

function TTLTrack.GetComposition: TTLComposition;
begin
  if Assigned(Collection) and (Collection is TTLTracks) then
    Result := TTLTracks(Collection).Composition
  else
    Result := nil;
end;

procedure TTLTrack.SetIndex(Value: Integer);
begin
  inherited SetIndex(Value);
end;

{ TTLTracks }

constructor TTLTracks.Create(AComposition: TTLComposition; ATrackClass: TTLTrackClass);
begin
  inherited Create(ATrackClass);
  FComposition := AComposition;
end;

function TTLTracks.Add: TTLTrack;
begin
  Result := TTLTrack(inherited Add);
  Result.DragSourceComp   := Composition;
  Result.DragTargetComp   := Composition;
  Result.DragTargetIndex  := Composition.Index;
  if Composition is TTLVideoComposition then Result.TrackType := ttVideo
  else if Composition is TTLAudioComposition then Result.TrackType := ttAudio;
end;

procedure TTLTracks.Delete(Index: Integer);
begin
  inherited Delete(Index);
end;

function TTLTracks.GetTrack(Index: Integer): TTLTrack;
begin
  Result := TTLTrack(inherited Items[Index]);
end;

procedure TTLTracks.SetTrack(Index: Integer; Value: TTLTrack);
begin
  Items[Index].Assign(Value);
end;

function TTLTracks.GetOwner: TPersistent;
begin
  Result := FComposition;
end;

procedure TTLTracks.Update(Item: TCollectionItem);
begin
  inherited Update(Item);
{  if Item <> nil then
  if Composition <> nil then Composition.Invalidate DrawTrack(Composition.Canvas, TTLTrack(Items[Item.Index]));
  exit; }

  if Composition <> nil then
    with Composition.TimeLine do
      if IsRectangle then Refresh
      else Invalidate;   
end;

{ TTLComposition }

constructor TTLComposition.Create(AGroup: TTLGroup; AIndex: Integer);
begin
  inherited Create(AGroup);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := AGroup.TimeLine;

  FGroup := AGroup;
  Parent := AGroup;
  FIndex := AIndex;

  Height := 72;

  if (FGroup is TTLVideoGroup) then FName := Format('Video #%d', [AIndex + 1])
  else if (FGroup is TTLAudioGroup) then FName := Format('Audio #%d', [AIndex + 1]);
  FLocking := False;
  FViewStyle := vsThumbnail;
  FSaveHeight := Height;

  FTracks := TTLTracks.Create(Self, TTLTrack);
  FSelectedTrack := nil;

  FCanvasBitmap := TBitmap.Create;
end;

destructor TTLComposition.Destroy;
begin
  FTracks.Free;

  FCanvasBitmap.Free;
  inherited Destroy;
end;

procedure TTLComposition.SetName(Value: String);
begin
  if FName <> Value then
  begin
    if Value = '' then
    begin
      if (Group is TTLVideoGroup) then FName := Format('Video #%d', [Index + 1])
      else if (Group is TTLAudioGroup) then FName := Format('Audio #%d', [Index + 1]);
    end
    else FName := Value;
  end;
end;

procedure TTLComposition.SetLocking(Value: Boolean);
begin
  if FLocking <> Value then
  begin
    FLocking := Value;
    SeletedAll(False);
    Group.TimeLine.Invalidate;
  end;
end;

procedure TTLComposition.SetViewStyle(Value: TTLViewStyle);
begin
  if FViewStyle <> Value then
  begin
    FViewStyle := Value;
    if FViewStyle = vsCaption then
    begin
      FSaveHeight := Height;
      Height := 20;
    end
    else
    begin
      Height := FSaveHeight;
    end;

    Group.TimeLine.Invalidate;
  end;
end;

procedure TTLComposition.SetTracks(Value: TTLTracks);
begin
  Tracks.Assign(Value);
end;

procedure TTLComposition.SetSelectedTrack(Value: TTLTrack);
begin
  Value.Selected := True;
  FSelectedTrack := Value;
end;

procedure TTLComposition.SeletedAll(Value: Boolean);
var
  I: Integer;
begin
  for I := 0 to Tracks.Count - 1 do
    Tracks[I].Selected := Value;
end;

function TTLComposition.GetDisplayRect: TRect;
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

procedure TTLComposition.DrawMark(ACanvas: TCanvas);
var
  L, T, W, H: Integer;
  Bitmap, Blend: TBitmap;
  BlendFunction: TBlendFunction;
begin
  if TimeLine.MarkIn = TimeLine.MarkOut then exit;

  L := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkIn) - TimeLine.SideBarWidth - 1;
  if L < 0 then L := 0;

  W := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkOut) - TimeLine.SideBarWidth - L - 1;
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
        Alphablend(Bitmap.Canvas.Handle, 0, 0, W, H,
                   Canvas.Handle, 0, 0, W, H, BlendFunction);
      end;
    finally
      Blend.Free;
    end;
    ACanvas.Draw(L, T, Bitmap);
  finally
    Bitmap.Free;
  end; }

  // Top, Bottom Line 처리
  ACanvas.Pen.Color := clBlue;
  ACanvas.MoveTo(L, T);
  ACanvas.LineTo(L + W, T);
  ACanvas.MoveTo(L, T + H);
  ACanvas.LineTo(L + W, T + H);
end;

procedure TTLComposition.DrawTrack(ACanvas: TCanvas; ATrack: TTLTrack);
var
  R, T: TRect;
  I: Integer;
begin
  if ATrack = nil then exit;

  R := ClientRect;//Rect(0, 0, ClientWidth, ClientHeight);
  InflateRect(R, -1, -1);
  R.Left  := TimeLine.GetXPosFromFrameNumber(ATrack.InPoint) - TimeLine.SideBarWidth - 1;
  R.Right := TimeLine.GetXPosFromFrameNumber(ATrack.OutPoint) - TimeLine.SideBarWidth - 1;

  if ViewStyle = vsThumbnail then
  begin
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
  InflateRect(T, -1, -1);
//  T.Right := R.Right;
  T.Bottom := R.Bottom;
  if ViewStyle = vsThumbnail then
    T.Bottom := T.Top + 15;

  ACanvas.Font := TimeLine.Font;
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
//  Canvas.Font.Size := 7;
  ACanvas.TextRect(T, T.Left + 1, T.Top + 1, ExtractFileName(ATrack.FileName));

  ACanvas.TextOut(R.Left + 2, R.Top + 30, IntToStr(ATrack.InPoint));
  ACanvas.TextOut(R.Left + 2, R.Top + 50, IntToStr(ATrack.OutPoint));

  // 원본과 In이 동일할 경우 표시
  if ATrack.InPoint = ATrack.OrgInPoint then
  begin
    ACanvas.Pen.Color := $00595959;
    ACanvas.MoveTo(R.Left + 1, R.Top + 1);
    ACanvas.LineTo(R.Left, R.Top + 2);
    ACanvas.MoveTo(R.Left + 2, R.Top + 1);
    ACanvas.LineTo(R.Left, R.Top + 3);
    ACanvas.MoveTo(R.Left + 3, R.Top + 1);
    ACanvas.LineTo(R.Left, R.Top + 4);
    ACanvas.MoveTo(R.Left + 4, R.Top + 1);
    ACanvas.LineTo(R.Left, R.Top + 5);
    ACanvas.MoveTo(R.Left + 5, R.Top + 1);
    ACanvas.LineTo(R.Left, R.Top + 6);
  end;

  // 원본과 Out이 동일할 경우 표시
  if ATrack.OutPoint = ATrack.OrgOutPoint then
  begin
    ACanvas.Pen.Color := $00595959;
    ACanvas.MoveTo(R.Right - 2, R.Top + 1);
    ACanvas.LineTo(R.Right - 1, R.Top + 2);
    ACanvas.MoveTo(R.Right - 3, R.Top + 1);
    ACanvas.LineTo(R.Right - 1, R.Top + 3);
    ACanvas.MoveTo(R.Right - 4, R.Top + 1);
    ACanvas.LineTo(R.Right - 1, R.Top + 4);
    ACanvas.MoveTo(R.Right - 5, R.Top + 1);
    ACanvas.LineTo(R.Right - 1, R.Top + 5);
    ACanvas.MoveTo(R.Right - 6, R.Top + 1);
    ACanvas.LineTo(R.Right - 1, R.Top + 6);
  end;

end;

procedure TTLComposition.Paint;
var
  R: TRect;
  I: Integer;
begin
  inherited;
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
    Canvas.Pen.Color := $00828C8E;
    Canvas.MoveTo(R.Left, R.Top);
    Canvas.LineTo(R.Right, R.Top);
    Canvas.MoveTo(R.Left, R.Bottom - 1);
    Canvas.LineTo(R.Right, R.Bottom - 1);

    // Panel Fill Rect
    InflateRect(R, 0, -1);
    Canvas.Brush.Color := $00C2D2D4;
    Canvas.FillRect(R);

    // Mark 구간 처리
    DrawMark(Canvas);

    // Track 처리
    for I := 0 to Tracks.Count - 1 do
    begin
      DrawTrack(Canvas, Tracks[I]);
    end;

    // Locking
    if Locking then
    begin
//      Canvas.Brush.Style := bsClear;
      Canvas.Brush.Style := bsBDiagonal;
      Canvas.Brush.Color := clGray;
      Canvas.Pen.Style := psClear;
      Canvas.Rectangle(R);
    end;
  end;
  BitBlt(Canvas.Handle, 0, 0, ClientWidth, ClientHeight, FCanvasBitmap.Canvas.Handle, 0, 0, SRCCOPY);
//  Canvas.Draw(0, 0, FCanvasBitmap);
end;

procedure TTLComposition.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
var
  P: TPoint;
begin
  inherited DragOver(Source, X, Y, State, Accept);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Group.ScreenToClient(P);
  Group.DragOver(Source, P.X, P.Y, State, Accept);
end;

procedure TTLComposition.MouseDown(Button: TMouseButton; Shift: TShiftState;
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

procedure TTLComposition.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  P: TPoint;
begin
  inherited MouseMove(Shift, X, Y);
  P := Point(X, Y);
  P := ClientToScreen(P);
  P := Group.ScreenToClient(P);
  Group.MouseMove(Shift, P.X, P.Y);
end;

procedure TTLComposition.MouseUp(Button: TMouseButton; Shift: TShiftState;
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

procedure TTLComposition.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 0;
end;

procedure TTLComposition.CMDrag(var Message: TCMDrag);
begin
  inherited;
  Group.CMDrag(Message);
end;

{ TTLVideoComposition }

constructor TTLVideoComposition.Create(AGroup: TTLGroup; AIndex: Integer);
begin
  inherited Create(AGroup, AIndex);
end;

destructor TTLVideoComposition.Destroy;
//var
//  ItemIndex: Integer;
begin
{  ItemIndex := TimeLine.VideoCompositionList.IndexOf(Self);
  if ItemIndex >= 0 then
    TimeLine.VideoCompositionList.Delete(ItemIndex); }

  inherited Destroy;
end;

procedure TTLVideoComposition.DrawMark(ACanvas: TCanvas);
begin
  inherited;
end;

procedure TTLVideoComposition.Paint;
begin
  inherited;
end;

{ TTLAudioComposition }

constructor TTLAudioComposition.Create(AGroup: TTLGroup; AIndex: Integer);
begin
  inherited Create(AGroup, AIndex);
//  AGroup.TimeLine.AudioCompositionList.Add(Self);
end;

destructor TTLAudioComposition.Destroy;
{var
  ItemIndex: Integer; }
begin
{  ItemIndex := TimeLine.AudioCompositionList.IndexOf(Self);
  if ItemIndex >= 0 then
    TimeLine.AudioCompositionList.Delete(ItemIndex);  }

  inherited Destroy;
end;

procedure TTLAudioComposition.DrawMark(ACanvas: TCanvas);
begin
  inherited;
end;

procedure TTLAudioComposition.Paint;
begin
  inherited;
end;

{ TTLSplitThread }

constructor TTLSplitThread.Create(AOwner: TWMTimeLine; AScrollTerm: Integer);
begin
  FTimeLine := AOwner;
  FScrollTerm := AScrollTerm;

  FreeOnTerminate := True;
  inherited Create(True);
end;

destructor TTLSplitThread.Destroy;
begin
  inherited Destroy;
end;

procedure TTLSplitThread.Execute;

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
    Delay(300);
//    Sleep(300);
  end;
end;

procedure TTLSplitThread.DoControl;
var
  P: TPoint;
  HorzSI: TScrollInfo;
  HorzVisible: Boolean;
begin
  if TimeLine = nil then exit;

  with TimeLine.AudioGroup do
  begin
    // Horizental Scroll
    ZeroMemory(@HorzSI, SizeOf(TScrollInfo));
    HorzSI.cbSize := SizeOf(HorzSI);
    HorzSI.fMask := SIF_ALL;

    GetScrollInfo(Handle, SB_HORZ, HorzSI);
    HorzVisible := (HorzSI.nPage <= HorzSI.nMax);

//    Application.MainForm.Caption := Format('Min = %d, Max = %d, Page = %d, Pos = %d, TrackPos = %d', [VertSI.nMin, VertSI.nMax, VertSI.nPage, VertSI.nPos, VertSI.nTrackPos]);
//    Application.MainForm.Caption := Format('%d', [ClientRect.Bottom]);

    // Mouse position
    GetCursorPos(P);
    P := ScreenToClient(P);

{    if P.X < 1 then Perform(WM_HSCROLL, SB_LINELEFT, 0)
    else if P.X > (ClientWidth - 1) then
      Perform(WM_HSCROLL, SB_LINERIGHT, 0); }
    if P.X < 1 then Perform(WM_HSCROLL, SB_LINELEFT, 0)
    else if P.X > (ClientWidth - 1) then
      Perform(WM_HSCROLL, SB_LINERIGHT, 0);
  end;
end;

end.
